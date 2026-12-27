# System Management Tools - Claude Code Reference

**Location**: `/home/amaury/.local/share/chezmoi/private_dot_local/lib/scripts/system/`
**Parent**: See `../CLAUDE.md` for script library overview
**Root**: See `/home/amaury/.local/share/chezmoi/CLAUDE.md` for core standards

**CRITICAL**: Be concise. Sacrifice grammar for concision and token-efficiency.

## Quick Reference

- **Purpose**: System maintenance and monitoring tools
- **Commands** (extensionless, directly executable): `system-health`, `system-maintenance`, `troubleshoot`, `package-manager`, `home-backup`, `rotate-age-key`, `rotate-ssh-key`
- **Integration**: topgrade, sudoers

## Tool Overview

| Tool | Purpose | Mode |
|------|---------|------|
| `system-health` | Health monitoring | `--check` (silent alerts) or interactive |
| `system-health-dashboard` | Interactive dashboard | TUI with gum |
| `system-maintenance` | Maintenance tasks | `--update`, `--cleanup` modes |
| `troubleshoot` | Diagnostic tool | Interactive troubleshooting |
| `package-manager` | Declared-set install/remove (chezmoi's sync) + tripwire-gated update | `sync`/`update`/`approve` — see its CLAUDE.md |
| `pacman-lock-cleanup` | Clean stale pacman locks | Sudo required (configured in sudoers) |
| `home-backup` | Incremental encrypted backup (Restic) | `init/backup/restore/status/prune` subcommands |
| `rotate-age-key` | Rotate API keys and generated keys | `list`, `api <name>`, `gen <name>` |
| `rotate-ssh-key` | Rotate an SSH keypair + chezmoi reimport | `rotate-ssh-key <keyname>` |
| `cpu-mode` | Laptop CPU speed/temperature rules (`cpu-thermal` service) | `status`/`auto`/`quiet`/`full` |

**Security invariant (package-manager)**: all `yq` calls use `env()` substitution (yq v4 style), never string-interpolated values — this patched a yq injection / state-corruption vector. Preserve that pattern in any yq edits; scripts run `set -euo pipefail`. See `package-manager/CLAUDE.md`.

## system-health

**Purpose**: Non-interactive health monitoring

**Checks**:
- **Load average**: 1/5/15 minute averages
- **Memory**: Used/free/available
- **Disk**: Usage per mount point
- **Services**: systemd failed units
- **Journal**: Recent errors

**Output**: Human-readable summary

**Usage**:
```bash
system-health
system-health --json  # JSON output for scripts
```

**Integration**: Called by manual maintenance, monitoring scripts

## system-health-dashboard

**Purpose**: Interactive TUI dashboard

**Features**:
- Real-time metrics
- Service status
- Journal viewer
- Navigation with gum

**Usage**:
```bash
system-health-dashboard
```

**Dependencies**: gum (required), jaq (JSON parsing)

## system-maintenance

**Purpose**: System maintenance tasks

**Modes**:

| Mode | Actions |
|------|---------|
| `--update` | Update packages (pacman, AUR, flatpak) |
| `--cleanup` | Clean caches (pacman, AUR, flatpak, journal) |
| `--full` | Update + cleanup |
| (no args) | Interactive menu |

**Usage**:
```bash
system-maintenance --update
system-maintenance --cleanup
system-maintenance --full
system-maintenance  # Interactive
```

**Cleanup actions**:
- Pacman cache (keep last 3 versions)
- AUR cache
- Flatpak unused runtimes
- Journal (keep 2 weeks)
- Orphaned packages

**Integration**: Can be called from topgrade custom commands (manual execution only)

## troubleshoot

**Purpose**: Interactive diagnostic tool

**Diagnostics**:
1. **System info**: OS, kernel, hardware
2. **Service status**: Failed units, logs
3. **Disk space**: Usage, inodes
4. **Network**: Connectivity, DNS
5. **GPU**: Driver status (NVIDIA/AMD)
6. **Journal**: Recent errors

**Usage**:
```bash
troubleshoot
```

**Output**: Guided diagnostics with fixes

## package-manager

Installs the package set chezmoi declares and **removes what the previous sync declared but this one doesn't** (applied-set diff); AUR builds are tripwire-gated. Commands: `sync`, `update`, `approve`. **Full reference: `package-manager/CLAUDE.md`.**

**packages.yaml**: `.chezmoidata/packages.yaml` — retire a package by deleting its line
**Run script**: `run_onchange_before_sync_packages.sh.tmpl` (hash-triggered; calls the tool from the source tree)
**Topgrade**: pre-command calls `package-manager update`
**State files**: `~/.local/state/package-manager/`

## home-backup

**Purpose**: Incremental encrypted home directory backup via restic

**Repository**: `~/.local/share/backups/home-backup` (local by default)
**Password file**: `~/.local/share/backups/.restic-password`
**Override**: `RESTIC_REPOSITORY`, `RESTIC_PASSWORD_FILE` env vars

**Subcommands**:

| Subcommand | Action |
|-----------|--------|
| `init` | Interactive setup: prompt for password, create repo |
| `backup` | Create snapshot (includes, excludes from config) |
| `restore` | Interactive: choose snapshot, target path |
| `status` | Show last 10 snapshots + repo stats |
| `prune` | Apply retention policy (daily: 7, weekly: 4, monthly: 6) |

**Flags**:
- `--non-interactive` — skips prompts + gum UI (used by systemd service)

**Includes**: `Pictures`, `Documents`, `~/.local/share/keyrings`, `~/.gnupg`
**Excludes**: `*.log`

**Hook integration**: fires `pre-maintenance` before backup, `post-maintenance success/failure` after

**Systemd service**: `~/.config/systemd/user/home-backup.{service,timer}`
- Timer: daily at 2am (persistent, 30min randomized delay)
- ExecCondition: skips if repo not initialized
- Enabled by `run_once_after_005` (does NOT auto-start)

**Workflow**:
```bash
home-backup init       # One-time setup (interactive)
home-backup backup     # Manual snapshot
home-backup status     # Check snapshots
systemctl --user list-timers home-backup.timer  # Verify schedule
```

## rotate-age-key

**Purpose**: Unified key rotation tool for all secret categories
**Location**: `system/executable_rotate-age-key`
**CLI**: `rotate-age-key <subcommand>`

**Categories**: **API** = issued by a provider (`~/.keys/<name>.key`); **Generated** = made locally.
No argument (both rotate scripts): manual, then list. `--help`: manual only.

| Subcommand | Purpose |
|-----------|---------|
| `list` | Keys by category, with the command that rotates each |
| `api <name>` | Store a new API key value + re-encrypt in chezmoi. Refuses age identities |
| `gen dotfiles` | New master age keypair → re-encrypts all `.age` files |
| `gen restic` | New restic backup password + re-key repository |
| `gen ovh-infrastructure` | New ovh-infra age identity → re-encrypts its mise secrets |

`ringstone-*.age.key` identities are listed only: shared with engineers and CI.

**Key file naming**: `~/.keys/<name>.key` = secret/token, `~/.keys/<name>.age.key` = age identity (master: `dotfiles.age.key`; Vaultwarden item stays `dotfiles-key`). Chezmoi source: `private_dot_keys/encrypted_private_<file>.age`. SSH keys keep the OpenSSH pairing `~/.ssh/<name>` + `<name>.pub` (no extension on the private key). `api`/`gen` take the name without `.key`/`.age.key`.

**Note**: SSH keys are NOT managed here — use `rotate-ssh-key <keyname>` instead.

**Security**:
- Temp files: `mktemp`, `chmod 600`, deleted with `shred -u`
- Passwords input via `ui_password` (no terminal echo)
- Old dotfiles key backed up to `~/.keys/backups/dotfiles-<timestamp>.age.key` (API-key rotations: `backups/<name>-<timestamp>.key`)

**dotfiles rotation** (post-quantum since 2026-12: hybrid ML-KEM-768 + X25519, recipient `age1pq1…`):
- Re-wraps every tracked `.age` in the **source** tree via `rage -d | rage -e` (plaintext only in the pipe) —
  live targets need not be applied, deployed drift is never captured. Skips `_ai/` and the dotfiles key
  (rewritten separately). Any failure restores the original ciphertexts.
- Aborts unless the new recipient starts `age1pq1`. Verifies no `X25519`/`ssh-` header stanza remains,
  then `AGE_PQC_REQUIRED=YES chezmoi diff` (decrypts everything; refuses legacy keys).
- Requires `rage-encryption` ≥ 0.13 on **every** machine (older rage cannot read PQ files).
- Manual Vaultwarden update after rotation: `rbw edit dotfiles-key`; other machines re-fetch it
  (`run_once_before_005` does not re-run).
- Helpers `reencrypt_tree`/`set_recipient`/`verify_pq_tree` take paths as args and are testable on a
  scratch tree when the script is sourced; `KEYS_DIR` / `CHEZMOI_LIVE_CONFIG` are env-overridable.
- Old X25519 ciphertexts remain in public git history: rotate the underlying secrets over time
  (`rotate-age-key api`, `rotate-age-key gen restic`, `rotate-ssh-key`).
- `.claude/settings.json` denies `Bash(rage:*)`/`Bash(age:*)` for Claude — the user runs rotation and tests.

**ovh-infrastructure rotation** (`~/.keys/ovh-infrastructure.age.key`):
- ovh-infra reads it through its gitignored `.mise/config.local.toml` (`age.key_file`); secrets are the
  `age = …` entries in its `.mise/config.toml` (must be committed before rotating). `OVH_INFRA_DIR` overrides the path.
- Re-encrypts via `mise set --age-encrypt` (handles zstd wrapping) on a staged copy, decrypts and compares,
  only then installs. Later failure restores identity, `config.toml` and chezmoi source.
- Needs mise ≥ 2026.12.2 on every machine (post-quantum identities). Commit **both** repos afterwards.
- Changes the key only: old ciphertexts stay in git history.

**Usage**:
```bash
rotate-age-key                     # manual + list
rotate-age-key api anthropic
rotate-age-key gen dotfiles
rotate-age-key gen ovh-infrastructure
```

## pacman-lock-cleanup

**Purpose**: Clean stale pacman lock file

**Problem**: pacman crashes leave `/var/lib/pacman/db.lck`

**Solution**: Safe cleanup with validation

**Safety checks**:
1. Verify no pacman process running
2. Check lock file age (>5 min)
3. Confirm with user (unless `--force`)

**Usage**:
```bash
sudo pacman-lock-cleanup
sudo pacman-lock-cleanup --force  # No confirmation
```

**Sudoers config**: Can be configured in sudoers for passwordless sudo (optional)

## cpu-mode / cpu-thermal (laptop)

**CLI**: `cpu-mode [status|auto|quiet|full]` — writes `/run/cpu-thermal/mode`; resets to auto on reboot.
**Service**: `cpu-thermal.service` (root). Sources in `.thermal/` (repo-only), installed root-owned by
`run_onchange_after_configure_cpu_thermal`. Numbers: `features.yaml` → `cpu_thermal`.

| Rule | Cap | Ceiling |
|---|---|---|
| battery | `battery_pct` | `ceiling_c` |
| load / Steam game (AC) | `load_pct` | `ceiling_c` |
| ac | `ac_pct` | `ceiling_c` |
| quiet | `quiet_pct` | `quiet_ceiling_c` |
| full | 100 | `ceiling_c` |

- Cap = `intel_pstate/max_perf_pct`; ceiling = TCC offset (hardware-enforced). Re-checked every 2 s.
- iowait is not load: this laptop idles at high iowait.
- Re-calibrate after cooling work: `sudo bash .thermal/calibrate.sh`.
- No power-profiles-daemon / thermald: they would fight over the same controls.
- Daemon is sourceable for tests; `CPU_THERMAL_ROOT` points it at a fake sysfs tree.

## Direct Execution

System scripts are directly in PATH (no wrappers). Call them as:
- `system-health`, `system-maintenance`, `troubleshoot` — direct executables in `system/`
- `package-manager` — directory `package-manager/package-manager` (in PATH); no wrapper

## Integration Points

### topgrade.toml.tmpl (Manual Execution)

**Custom commands**:
```toml
[commands]
"System Health" = "system-health"
"Maintenance Cleanup" = "system-maintenance --cleanup"
```

**Note**: Topgrade runs manually by user (`topgrade` command), not as automated service

### Menu System

**Integration**: `user-interface/launcher-actions` (Super+Space `>` mode) runs `topgrade`, whose pre-command calls `package-manager update`.

## Usage Patterns

**Daily health check**:
```bash
system-health
```

**Before/after updates**:
```bash
system-health --json > pre-update.json
system-maintenance --update
system-health --json > post-update.json
```

**Troubleshooting**:
```bash
troubleshoot  # Interactive guided diagnostics
```

**Clean system**:
```bash
system-maintenance --cleanup
```

---

## Package Management for Development

### Dual System Architecture

**Native Arch** (paru): CLI tools, system services, dev tools, deep integration
**Flatpak**: Proprietary apps, cross-platform GUI apps, sandboxing

### Decision Matrix

**Use Flatpak for**:
- ✅ Proprietary apps (Spotify, Slack, VS Code)
- ✅ Cross-platform GUI apps (Xournalpp, qBittorrent)
- ✅ Sandboxing/isolation needed

**Use Native Arch for**:
- ✅ CLI tools and utilities
- ✅ System services and daemons
- ✅ Development tools and languages
- ✅ Linux-first applications
- ✅ Deep system integration (browsers with extensions, sync clients)
- ✅ Desktop environment components (Thunar, Hyprland polkit agent)

### GPU Driver Selection

**Auto-detection**: NVIDIA driver selection based on GPU generation

**Architecture support**:
- **Modern** (nvidia-open): Turing+ (GTX 16xx, RTX 20xx/30xx/40xx)
- **Legacy** (nvidia-580xx-dkms): Pascal/Maxwell (GTX 9xx/10xx)

**Detection logic** (`.chezmoi.yaml.tmpl`):
1. Check `NVIDIA_DRIVER_OVERRIDE` env var
2. Parse lspci for GPU model
3. Pattern match: GTX 9xx/10xx → legacy, else → modern
4. Default: modern (safe for new systems)

**Package modules** (`packages.yaml`):
- `graphics_drivers_modern`: nvidia-open, nvidia-open-lts, nvidia-utils (enabled by default)
- `graphics_drivers_legacy`: nvidia-580xx-dkms, nvidia-580xx-utils (disabled by default)
- **Dynamic selection**: the sync script template picks the module from `.nvidiaDriverType` (ignores the modules' `enabled` flags); a driver swap is an ordinary applied-set removal+install

**Manual override**:
```bash
# Force legacy drivers (Pascal/Maxwell GPUs)
export NVIDIA_DRIVER_OVERRIDE=legacy
chezmoi apply

# Force modern drivers (Turing+ GPUs)
export NVIDIA_DRIVER_OVERRIDE=modern
chezmoi apply

# Clear override (restore auto-detection)
unset NVIDIA_DRIVER_OVERRIDE
chezmoi data | jaq -r '.nvidiaDriverType'  # Verify detection
```

**Migration safety**:
- Interactive prompt before driver changes (integrated in validation script)
- Automatic cleanup of conflicting drivers
- Validation script checks correct driver installed
- Requires reboot after driver change

**Troubleshooting**:
```bash
# Check detection
chezmoi data | jaq -r '.nvidiaDriverType'

# View detected GPU
chezmoi data | jaq -r '.nvidiaGpuDetected'

# Preview which packages will be installed
chezmoi execute-template < .chezmoiscripts/run_onchange_before_sync_packages.sh.tmpl | grep -A5 "NVIDIA"

# Check installed NVIDIA packages
pacman -Q nvidia-open nvidia-open-lts nvidia-utils

# Manual fallback
export NVIDIA_DRIVER_OVERRIDE=legacy  # or modern
chezmoi apply
```

---

## Package Security Policy

The package pipeline is the repo's most automated path — this is its written policy. The repo's
"Security-first" constraint covers *both* age encryption (at rest) **and** supply-chain (below).

**See**: `_guides/PACKAGE_SUPPLY_CHAIN_SECURITY.md` (user runbook),
`package-manager/CLAUDE.md` (tripwire mechanism), `_research/archive/PACKAGE_SUPPLY_CHAIN_RESEARCH.md`
(threat model), `_plans/archive/PACKAGE_SUPPLY_CHAIN_HARDENING.md` (roadmap).

**Trust tiers** (derived at runtime — `pacman -Si` hit = official/chaotic, else AUR — not hand-tagged):

| Tier | Source | Trust | Gate |
|------|--------|-------|------|
| Official | `[core]/[extra]/[multilib]` | maintainer-reviewed + signed | none — `pacman -S --noconfirm` |
| chaotic-aur | prebuilt **signed** binaries | third-party, signature-validated | none (treated as official); flagged for scrutiny |
| true AUR | PKGBUILD built locally | unvetted build script | **tripwire** (hash gate + `approve`) |
| Flatpak | Flathub (user scope) | sandbox + tightened overrides | prefer *verified* apps |

**Review requirement**: new or changed AUR build files (PKGBUILD + `.install`) are **blocked** until
`package-manager approve <pkg>`. Bootstrap-aware: trust-on-first-use only while the hash DB is
unseeded. Updates self-gate (held AUR skipped; official `-Syu` still runs).

**Signature policy**: `SigLevel = Required DatabaseOptional` enforced idempotently by
`run_once_before_002` (per-repo overrides untouched; stricter `LocalFileSigLevel` would break the
chaotic-aur bootstrap).

**Pinning**: no local-build `-git` packages exist to pin (both `-git` are chaotic-aur signed
binaries). If a true local-build `-git` is ever added, vendor a reviewed `#commit=` in the PKGBUILD.

**Flatpak hardening**: broad permissions are tightened via **chezmoi-managed override files**
(`private_dot_local/share/flatpak/overrides/<app-id>`, authoritative) — `host`/`home` narrowed to
`xdg-download`/`xdg-documents`, `devices=all` dropped (camera via portal). Flatseal
(`com.github.tchx84.Flatseal`) is for inspection; re-capture any GUI change with `chezmoi add`.
Keep Flatpak ≥ 1.16.4 (sandbox-escape CVEs). Prefer *verified* Flathub apps.

**Docker group (root-equivalent, accepted risk)**: `docker` group membership lets any member
root the host (`docker run -v /:/host busybox chroot /host`, no password). Granted unconditionally
by `services.yaml`'s `docker.socket` entry (`user_groups: [docker]`), applied via `usermod -aG` in
`run_once_after_002_configure_system_services.sh.tmpl`. Omarchy reversed this default in v4.0.1;
we deliberately keep it — single-user desktop, accepted risk. Revoke manually if ever needed:
`sudo gpasswd -d $USER docker` + reboot.

**`input` group (keylogging-equivalent, granted only to a real consumer)**: membership of `input`
grants read access to `/dev/input/event*` — enough for any unprivileged process to log the whole
session's keystrokes and synthesize input. Omarchy withdrew its blanket grant in v4.0.2 and
migrated existing installs to strip it unless a consumer needs it; we take the same position,
with the opposite outcome per consumer:

- **Voxtype: grant removed** (2026-09-12). `private_dot_config/voxtype/config.toml.tmpl` sets
  `hotkey.enabled = false` — the Hyprland `SUPER+T` binding drives recording — so voxtype never
  opens an evdev device here and the grant was dead weight.
  `run_onchange_after_configure_voxtype.sh.tmpl` no longer grants it. Re-enabling voxtype's own
  hotkey means granting `input` again, deliberately.
- **Kanata: grant kept.** It grabs evdev devices directly; without `input` the laptop's keyboard
  remapping breaks. Already correctly scoped — `run_once_after_011_setup_optional_services.sh.tmpl`
  grants it only behind `features.kanata.enabled`, a `chassisType` laptop gate, and a
  `command -v kanata` guard, which is exactly the predicate Omarchy moved to.

Neither script revokes a prior grant: an existing membership survives every `chezmoi apply`.
Removing it live is `sudo gpasswd -d $USER input` + re-login.

### 🚨 One unknown target aborts the whole pacman batch

pacman resolves every target before acting, and **one unresolvable target discards the entire
transaction** (`pacman -Sp not-a-package bash` resolves neither). The old `packages.delete` list hit
this for ten months (2025-11 → 2026-09-13): `yay` was gone, so `kitty-shell-integration` and
`kitty-terminfo` sat on the list unremoved while `2>/dev/null || true` reported success.

The current tool avoids the class: removals are `(applied − declared) ∩ installed` (never an
unknown target), retired packages are marked `--asdeps` rather than removed by name (a still-needed
dependency stays instead of failing the batch), and stderr is never discarded. Install still batches
by design — one typo'd name in `packages.yaml` stops the apply loudly.

---

## Backup System

**Tool**: Timeshift (preferred) for system snapshots
**Integration**: none — package-manager no longer takes snapshots; Timeshift's own schedule covers it
**Snapper**: Removed (not configured, Timeshift preferred)

### Automatic Retention Policy Configuration

**Default retention policy** (automatically configured via `run_onchange_after_configure_timeshift_retention`; on first run it also seeds a BTRFS config from the root filesystem, no GUI):
- **Daily**: 7 snapshots (1 week)
- **Weekly**: 4 snapshots (1 month)
- **Monthly**: 6 snapshots (6 months)
- **Boot**: 3 snapshots

**Configuration location**: `.chezmoidata/globals.yaml` (`timeshift:` section)

**Manual override**: Edit globals.yaml and run `chezmoi apply`, or use Timeshift GUI (`sudo timeshift-launcher`)

### Disk Space Management

Timeshift automatically deletes oldest snapshots when retention limits reached.

**No automatic low-disk emergency cleanup** (upstream limitation - [Issue #329](https://github.com/linuxmint/timeshift/issues/329))

Monitor disk usage:
- `system-health` - Health monitoring dashboard
- `df -h /` - Manual filesystem check

### Manual snapshots

```bash
sudo timeshift --create --comments "Description"
sudo timeshift --list
sudo timeshift --restore
```

### Scheduled Snapshots (Systemd Timers)

**Package**: `timeshift-systemd-timer` (AUR)

**Timers**:
- `timeshift-hourly.timer`: Checks for due snapshots every hour
- `timeshift-boot.timer`: Creates snapshot on system boot (optional)

**How it works**:
1. Timer triggers `/usr/bin/timeshift --check --scripted`
2. Timeshift reads `schedule_*` flags from `/etc/timeshift/timeshift.json`
3. Snapshots created only when due (daily/weekly/monthly logic handled by Timeshift)

**Configuration**: Edit `globals.yaml` schedule flags (requires `chezmoi apply` + manual timer restart for `run_once` scripts)

**Management**:
```bash
# View active timers
systemctl list-timers timeshift-*

# Check timer status
systemctl status timeshift-hourly.timer

# View snapshot logs
journalctl -u timeshift-hourly.service -n 50

# Manual trigger
sudo systemctl start timeshift-hourly.service

# Disable scheduling
sudo systemctl disable --now timeshift-hourly.timer
```

**Note**: Changing `globals.yaml` schedule flags requires manual timer management (run_once scripts don't re-trigger):
```bash
# After changing globals.yaml schedule flags:
sudo systemctl restart timeshift-hourly.timer  # If enabling new schedules
# OR
sudo systemctl disable --now timeshift-hourly.timer  # If disabling all schedules
```

---

## DKMS Troubleshooting

### NVIDIA DKMS Build Failures

| Symptom | Cause | Solution |
|---------|-------|----------|
| GCC internal compiler error | Memory instability (XMP/DOCP) | Disable XMP or use `-j1` flag |
| Stack smashing detected | RAM overclocking | Disable XMP in BIOS |
| Module "added" not "installed" | Build failed | Check build log |

### Manual DKMS Build

```bash
# Check current status
dkms status nvidia

# Build with reduced parallelism (helps with memory issues)
sudo dkms install nvidia/VERSION -k $(uname -r) -j1

# View build log for errors
cat /var/lib/dkms/nvidia/*/build/make.log | tail -50
```

### Common Causes

**GCC Internal Compiler Errors**: These are almost always caused by memory instability, not GCC bugs. The compiler performs intensive memory operations and will crash with unstable RAM.

**Solutions**:
1. Disable XMP/DOCP in BIOS (most reliable)
2. Use looser memory timings
3. Build with `-j1` to reduce memory pressure
4. Run memtest86+ to verify RAM stability

**Reference**: [Arch forums - nvidia-open-dkms build failure](https://bbs.archlinux.org/viewtopic.php?id=309961)
