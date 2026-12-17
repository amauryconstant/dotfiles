# Omarchy Integration Backlog

Living actionable backlog. Updated by `/omarchy-changes`.
Last updated: 2026-12-17 (through v4.6.1). Trimmed to outstanding work 2026-09-21.

**Legend**: `[ ]` pending · `[x]` done · `[SKIPPED]` out of scope · `[REOPENED]` was skipped, premise no longer holds

**Closed work lives in `_plans/archive/OMARCHY_COMPLETED.md`** — every completed item
(with its full implementation notes), every done sub-task of the items still open
here, and the whole skipped/out-of-scope list. **Read it before adding an item**:
most of Omarchy's surface is already decided, and re-adding a settled item is the
main failure mode when this plan is rewritten.

> **v4.0.0 context**: Omarchy "Quattro" replaced its entire desktop shell (Waybar, Walker, Mako, SwayOSD, hyprlock, hypridle, swaybg, polkit-gnome) with a single Quickshell process, converted all Hyprland config to Lua, rewrote the theme schema from ANSI-indexed to 24-key semantic, and moved its internals from a git checkout into Arch packages. The shell replacement itself was skipped at the time (we then ran Waybar + Wofi + hyprlock/hypridle) — **that premise expired on 2026-08-31**, when our own Quickshell tree became the deployed shell and Waybar/Wofi/swaync/wlogout became the fallback stack, mutually exclusive by `.chezmoiignore`. Omarchy's shell QML is now comparison material. Three sub-currents were relevant from the start: **Hyprland Lua config for 0.56**, **the semantic colorset + template-rendered app themes**, and a batch of **script-level bug fixes that also exist verbatim in our ported scripts**.
>
> **v4.0.2 / v4.0.3 context**: Two security-hardening point releases. v4.0.2 is almost entirely privilege- and injection-path closure: world-writable browser-policy directories, the blanket `input` group grant removed as an unprivileged-keylogging path, SSH password auth disabled once a key is authorized, automatic CUPS printer discovery withdrawn, `SigLevel = Optional TrustAll` dropped, and a notification `<img>` stripping regex that could be *tricked into building* a live image tag. v4.0.3 adds fail-closed passwordless-sudo expiry, root-owned atomic `system-sleep` hook installs, Kitty remote control down to `socket-only`, a capability-scoped plugin boundary in their shell, and a large AI-agent expansion. Three land on us: **the `input` group we grant in two lifecycle scripts** (confirmed live via `id -nG`), **`Text` elements in our own Quickshell tree rendering foreign strings without an explicit `textFormat`** (Qt's `AutoText` default self-promotes to rich text), and **`mise upgrade.auto_prune`**, still `true` here, which lets `mise up` delete the install dir a running session executes from.
>
> **v4.0.1 context**: A security-focused patch backporting fixes from the post-Quattro `quattro` branch — four CVE-class fixes (FIDO2 authfile symlink/ownership, USB/monitor device names executed as Hyprland Lua, theme-install code execution, video-title command forging) plus hardening, and one default-behavior reversal: sudoless Docker group membership is no longer granted automatically. Our divergence from that reversal is a recorded, accepted risk (see the archive).
>
> **v4.0.4 context**: A kernel-packaging release — Omarchy replaces the stock Arch `linux` kernel with its own `linux-omarchy` package, retires the Dell XPS Panther Lake `linux-ptl` special case, and rewrites Limine's `BOOT_ORDER`. All of that is Omarchy/OPR/Limine scope and skipped. The one transferable current is the *second* change: **matching kernel headers for the running kernel become a base-system guarantee**, stripped out of every individual DKMS installer, backed by a new `verify_kernel_headers` acceptance check. Both halves land on us — our `linux-headers` sit inside the disabled `graphics_drivers_legacy` module (P3), and we have no running-kernel/reboot-required signal at all, a gap confirmed live on this machine (P2).

>
> **v4.0.5 / v4.0.6 / v4.5.0 context**: Two stabilization patches and the large `quattro` merge (1402 commits, 4426 files). Almost all of it is Omarchy-internal and skipped: the signed-OPR / pacman-priority work, `omarchy-power-profiles-daemon`, the plugin and agents-panel expansion, Omasnap/OWE/Elsewhen/Superwhisper, per-monitor workspaces (we run hyprsplit), titlebar floating mode, ARM/Snapdragon/N1x hardware. Three currents transfer. First, **audits that came back clean**: the lock service's stale `locked` property binding (v4.0.6 `currentlyLocked()`) is already designed around in our `lock/LockScreen.qml`; the hybrid-NVIDIA `LIBVA_DRIVER_NAME`/`__GLX_VENDOR_LIBRARY_NAME` gating (v4.0.5) is already desktop-only in `uwsm/env.tmpl`; the Qt 6.12 type-name shadowing fix (`Color` -> `Commons.Color`) does not apply because none of our singletons is named like a Qt type, and Qt 6.12.0 is what runs here. Second, **a boot-robustness fix** (`systemd.tty.term.console=dumb`, P3). Third, **small refinements** to already-tracked items (LUKS keymap, FUSE-on-resume, low-battery toast, Alt+Tab backwards, Chromium flags, `dua-cli`).

> **v4.5.0 rcs / v4.6.0 / v4.6.1 context**: Two rc cycles and two finals (the rc tags are ancestors of their finals; `v4.5.0-rc1` and `v4.6.0-rc1` are essentially empty, so rc content is folded into the finals). v4.6.0 (1472 commits) is overwhelmingly Omarchy-internal and skipped: the **boot-stack replacement** (systemd-boot with snapshot boot, opt-in Secure Boot, `omarchy-splash` replacing Plymouth, greetd replacing SDDM, Limine migration), the **default-app swaps** (Files, Papers, Plain, Omaview, Chrome), the agents/local-models panels, dock and floating titlebars, region/China edition, and the large hardware-enablement wave (Snapdragon, Surface, ASUS, HP, Dell, T2/Apple Silicon). v4.6.1 is a stabilization pass over the same. **No P1 arrives.** Audits that came back clean: VRR-off and `allow_tearing`-off are already our posture (`conf/general.lua` has `allow_tearing = false`, nothing sets `vrr`); our `ClockWidget.qml` / `LockContent.qml` use Quickshell's native `SystemClock` (minute precision), not a hand-rolled `Timer`, so the rc3 DST-fold log flood does not apply; the lid-bind rewrite (`omarchy-system-lid-open`) is theirs, our `lid-toggle` already owns the binds; the `SAL_USE_VCLPLUGIN=qt6` revert is moot (never set). The transferable currents are small: **desktop memory/sysctl tuning** (P3), **idle-inhibit by game tag** (P3), **hide the cursor while typing** (P3), **notifications silenced under a fullscreen window** (P3), and refinements to the weather, lid, mise-shim, Chromium-flag, udiskie and battery-toast items.

---

## P1 — High Priority

### Blanket `input` group grant (v4.0.2)

**What**: Membership of `input` lets any unprivileged process read `/dev/input/event*` — keylog the whole session and synthesize input. Omarchy deleted `install/hardware/input-group.sh`, dropped it from `install/hardware/all.sh`, and migrated existing installs to strip the membership unless `xpadneo-dkms` or `ydotool` is installed. We granted it in two places: `run_onchange_after_configure_voxtype` and `run_once_after_011_setup_optional_services` (kanata, laptop-gated). **Confirmed live 2026-09-12**: `id -nG` reports `input`. The source-side work is done (see the archive); only the live membership is left.
**Target files**: none — this is a one-off system change
**Effort**: Low

- [ ] Live membership still needs a one-off `sudo gpasswd -d $USER input` plus a re-login — an apply alone changes nothing

---

### Hyprland Lua config is the forward path (v4.0.0)

**What**: Omarchy converted all Hyprland configuration from `.conf` to Lua for Hyprland 0.56 (`hyprland.lua` sourcing a bootstrap, `hl.monitor{}`, `hl.env()`, `hl.unbind()`, `o.bind()` action tables, `omarchy_default_bindings = false` escape hatches, `.luarc.json` shipped alongside). Our repo has already done this migration, entry point included *(cutover 2026-09-01)*.
**Target files**: `.chezmoiignore`, `private_dot_config/hypr/conf/**`, `private_dot_config/hypr/conf/bindings/**`, `.chezmoiscripts/run_once_after_007_validate_hyprland_config.sh.tmpl`
**Effort**: Medium
**Blocked on**: nothing. **Routed around 2026-09-01, not resolved upstream** — see below.

> **Correction (2026-09-01): Waybar was never the real blocker, and the cutover did not wait for it.**
> PR #5013 (`fix(hyprland/workspaces): adapt dispatch commands for Lua IPC protocol`) is still in no
> tagged release (merged 2026-05-04; Arch `extra` still ships `waybar 0.15.0-2`; no 0.16.0 exists),
> and that no longer matters. The Quickshell bar does workspace clicks in Lua mode natively
> (`HyprlandWorkspace.activate()` branches on `Hyprland.usingLua`), and since 2026-08-31 exactly
> one of the two bars deploys. Waybar remains a **degraded** fallback under Lua — it renders fine
> off `socket2`, but its workspace clicks are dead.
>
> The blocker that actually held the cutover was **internal and previously unscoped**: 30
> `hyprctl dispatch <legacy string>` sites across 11 of our own scripts and configs, every one of
> which Lua mode breaks with no fallback. All converted 2026-09-01; inventory, verified argument
> shapes and conversion notes in `_research/HYPRLAND_LUA_AUDIT.md`.

**Cutover runbook**: `_guides/HYPRLAND_LUA_CUTOVER.md` — cutover/rollback steps, hyprsplit coupling risk. Audit findings/verified prerequisites: `_research/HYPRLAND_LUA_AUDIT.md`. The `.chezmoiignore` hold on `hyprland.lua` was deleted 2026-09-01; the 21 `.conf`/`.lua` pairs were diffed and reconciled (4 findings, all fixed — see archive).

`Hyprland --verify-config` exists ("Do not run Hyprland, only print if the config has any errors"). Rendering to a temp path is still the recipe `mise run lint:hypr-lua` uses (it renders the template rather than reading the deployed file), and it resolves the rest of the tree through `package.path` against the deployed `~/.config/hypr`:

```sh
TMP=$(mktemp -d)
chezmoi execute-template < private_dot_config/hypr/hyprland.lua.tmpl > "$TMP/hyprland.lua"
Hyprland --verify-config -c "$TMP/hyprland.lua"
```

Proves the tree parses and every `require` resolves; does **not** prove dispatcher arguments are correct — the 0.56.2 stub types every dispatcher as `fun(...)`. The technique that *does* prove them, used for the 2026-09-01 conversion: run a **nested** Hyprland (`Hyprland -c <tmp>/hyprland.lua`, which nests as a Wayland client) off a minimal Lua entry point, then fire each `hl.dsp.*` form at it with `hyprctl -i` / `HYPRLAND_INSTANCE_SIGNATURE` and check the reply for an `error:` prefix.

- [ ] Gate the retirement of the `.conf` set behind an explicit user go-ahead — keep both until the Lua path is confirmed across a reboot and a `hyprctl reload`
- [ ] Extend `run_once_after_007_validate_hyprland_config` to validate whichever entry point is authoritative — use the `Hyprland --verify-config -c <path>` recipe above
- [ ] Review omarchy's helper surface (`hl.unbind`, `hl.monitor{ transform = }`, `hl.env`) against our `conf/helpers.lua` — adopt `unbind` if we ever need to drop an inherited default

**Not doing**: `waybar-git`. It would be the first locally-built `-git` package in the repo and needs a vendored `#commit=<sha>` pin per `_guides/PACKAGE_SUPPLY_CHAIN_SECURITY.md`.

---

## P2 — Medium Priority

### Notification popup/history race in our own shell (v4.0.1)

**What**: Omarchy fixed race conditions in notification popup and history handling in its own Quickshell shell. Reopened here on 2026-09-12 when the "their internals" skip expired — we own notifications now (`features.quickshell_notifications`, swaync masked). The shape to check for is the one this tree already documents as its sharpest notification trap: a popup timeout must never call `expire()` or `dismiss()`, because both destroy the `Notification` and remove it from `trackedNotifications` — the history the centre exists to show. Popup lifetime is a separate list with its own timers in `Notifications.qml`.
**Target files**: `private_dot_config/quickshell/dotfiles/Notifications.qml`, `notifications/NotificationPopups.qml`
**Effort**: Low
**Adapt from**: `shell/plugins/notifications/` in the omarchy checkout

- [x] Audited 2026-09-13 — **structurally already correct, and the file's own header documents both traps.** `Notifications.qml` sets `tracked = true` explicitly on every notification; the popup timeout removes the entry from its own `popups` list and calls neither `expire()` nor `dismiss()`; and `transient` is implemented by *filtering* `trackedNotifications` rather than by leaving it untracked, which is the corollary the rules require
- [x] The race class itself is designed out: hide deadlines are held **by notification id and ticked by one shared Timer**, not by a `Timer` inside each popup delegate. The delegates' model is a JS array that Qt rebuilds wholesale, so per-delegate timers would restart on every change and pin the oldest toast up — which is the shape of the upstream bug
- [x] Confirmed live 2026-09-13: five `notify-send -t 1500` toasts, popups left to expire, unread count on the bell went 66 → 71. Every popup that timed out kept its history entry, which is the behaviour the upstream fix restores

---

### `mise up` can prune the version it is running from (v4.0.3)

**What**: `mise up` deletes superseded installs, including the directory a live session is currently executing from. Omarchy set `mise settings set upgrade.auto_prune false` globally plus a migration for existing installs. **Confirmed live 2026-09-12**: `mise settings get upgrade.auto_prune` returns `true` here, and `private_dot_config/mise/config.toml` already has a `[settings]` block to put it in.
**Target files**: `private_dot_config/mise/config.toml`
**Effort**: Low

- [x] Added `upgrade.auto_prune = false` to the existing `[settings]` block, with a comment naming the failure it prevents *(done 2026-09-12)*
- [ ] Confirm with `mise settings get upgrade.auto_prune` after apply
- [ ] Prune deliberately instead (`mise prune`) when disk space actually matters

---

### Running-kernel modules / DKMS header mismatch check (v4.0.4)

**What**: Omarchy added an acceptance check asserting that `/usr/lib/modules/$(uname -r)/pkgbase` names the supported kernel, that `<kernel>-headers` is installed, and that `.../build/include/config/kernel.release` equals the running release. What it really catches is the state where a kernel upgrade has landed but the machine has not rebooted — DKMS then builds against a kernel that is not running, and module loads fail.
**Confirmed live here (2026-09-17)**: `linux` is `7.2.6.arch2-1` while `uname -r` reports `7.2.4-arch1-2`, and `/usr/lib/modules/7.2.4-arch1-2/` no longer exists — the upgrade deleted it. Any module not already resident cannot load until reboot. Nothing in the repo surfaces this: `system-health --check` covers disk, failed user units and load average only, and no reboot-required signal exists anywhere in `lib/scripts/` or Waybar.
**Target files**: `private_dot_local/lib/scripts/system/executable_system-health`
**Effort**: Low
**Adapt from**: `test/acceptance.d/system-test.sh` → `verify_kernel_headers`

- [ ] Add to the `--check` branch: `notify-send` when `/usr/lib/modules/$(uname -r)` is missing or its `pkgbase` package version no longer matches the running release (kernel upgraded, reboot pending)
- [ ] Add the same as a `--brief` line (running vs installed kernel), so it is visible on demand and not only from the timer
- [ ] Assert `<kernel>-headers` + `build/include/config/kernel.release` **only when `dkms` is installed** — headers are deliberately absent on the pre-built `nvidia-open` path (see the P3 item below), so an unconditional assertion would fire permanently
- [ ] Keep it advisory: never block, never auto-reboot — `--check` runs unattended from `system-health-check.timer`

---

### Drop the `kms` hook when proprietary NVIDIA handles early KMS (v4.0.0)

**What**: On NVIDIA-only machines the `kms` mkinitcpio hook pulls nouveau and ~100MB of firmware into every initramfs for no benefit, because the proprietary driver already handles early KMS via its own modules. Implemented and verified against both rendered branches; `hasIntegratedGpu` decides it at apply time (this machine is hybrid, so the hook stays here).
**Target files**: `.chezmoiscripts/run_once_after_006_configure_boot_system.sh.tmpl`, `.chezmoidata/boot.yaml`
**Effort**: Medium

- [ ] Rebuild UKIs and reboot-test on a real NVIDIA-only machine (none available so far) — Plymouth must still theme the LUKS prompt, and UKI size should measurably drop

---

### Ghostty CSI-u `Shift+Return` encoding (v3.8.3, v4.0.0)

**What**: Omarchy moved all shipped terminals to CSI-u encoding so TUIs can distinguish `Shift+Enter` (`CSI 13;2u`) and `Alt+Shift+Enter` (`CSI 13;4u`) from plain `Enter` / `Alt+Enter`. Our Ghostty config still sends the ambiguous legacy sequence: `keybind = shift+enter=text:\x1b\r`, which is indistinguishable from `Alt+Return`. Claude Code, Codex and other TUIs use `Shift+Enter` for newline-without-submit.
**Target files**: `private_dot_config/ghostty/config.tmpl`
**Effort**: Low
**Conflict**: Existing `shift+enter=text:\x1b\r` binding must be replaced, not appended.

- [ ] Replace `keybind = shift+enter=text:\x1b\r` with `keybind = shift+enter=csi:13;2u`
- [ ] Add `keybind = alt+shift+enter=csi:13;4u`
- [ ] Verify Claude Code / opencode still insert a newline on `Shift+Enter` after the change (some TUIs only understand the legacy sequence — roll back if so)

---

### External monitor brightness via DDC/CI (v4.0.0)

**What**: Brightness keys and OSD drive the focused *external* display over DDC/CI; laptop panels keep using the kernel backlight. Implemented as `desktop/executable_brightness-set`, with `ddcutil`, the `i2c-dev` module/group plumbing and the `XF86MonBrightness*` rebind all in place.
**Target files**: `private_dot_local/lib/scripts/desktop/executable_brightness-set`, `private_dot_config/hypr/conf/bindings/media-keys.conf` + `.lua`
**Effort**: Medium

- [ ] Manual test on the real desktop with an external DDC/CI-capable monitor (not available so far)

---

### SSH keepalive and reconnect resilience (v4.0.0)

**What**: Dropped SSH connections leave the terminal in a broken state (leftover mouse tracking, alternate screen) and the drop is only noticed whenever TCP eventually gives up. Omarchy adds client keepalives so the drop surfaces in ~45s, plus a reconnect wrapper that resets the terminal. Our `private_dot_ssh/private_config.tmpl` has no `ServerAliveInterval` at all.
**Target files**: `private_dot_ssh/private_config.tmpl`, `private_dot_config/zsh/dot_zshrc.d/` (new `ssh-reconnect.zsh`)
**Effort**: Low
**Adapt from**: `install/config/ssh-keepalive.sh`, `default/bash/fns/ssh-reconnect`

- [ ] Add `ServerAliveInterval 15` + `ServerAliveCountMax 3` under `Host *` in the SSH config
- [ ] Add a reconnect wrapper that runs `tput rmcup; printf '\e[?1000l\e[?1002l\e[?1003l\e[?1006l'` on exit before retrying
- [ ] Verify it does not fight the existing `fip`/`dip`/`lip` background forwards (those use `-f -N`)

---

### Semantic `colors.toml` + template-rendered app themes (v3.3.0, v3.3.1, v4.0.0, v4.0.1)

**What**: v4.0.0 replaced the ANSI-indexed `color0`–`color15` schema with a **24-key semantic colorset** (`mode`, `accent`, `selection`, `muted`, four `*background`, four `*foreground`, named + `bright_*` colors) and renders every app theme from `default/themed/*.tpl` at theme-set time — btop, neovim, VS Code, Helix, Chromium, foot, ghostty, kitty, alacritty, `hyprland.lua`, `shell.toml`. Per-theme `btop.theme` files are dropped entirely. Placeholders are `{{ key }}`, `{{ key_strip }}` (no `#`), `{{ key_rgb }}`, plus `{{ mix background foreground 15% }}` and gradient helpers. User templates at `~/.config/omarchy/themed/*.tpl` render first and suppress the built-in; a hand-written per-theme file still wins over the template.
This directly parallels our 24-semantic-variable architecture (`colors.sh` with `BG_*`/`FG_*`/`ACCENT_*`), but we still hand-maintain ~20 config files per theme across 8 themes. v4.0.1 sharpened it further: for themes installed via `omarchy theme install <url>`, staging now copies **only** `colors.toml`, `light.mode`, images, and `backgrounds/*` — the four terminal configs, `*.lua`, and `vscode.json` are dropped and generated from `default/themed/*.tpl` instead, closing a code-execution path where a downloaded theme's Lua/config ran at theme-set time. That reframes "hand-written wins over template" as a **trust boundary**, not just a maintenance escape hatch.
**Target files**: `private_dot_config/themes/`, `private_dot_config/themes/CLAUDE.md`, theme generation scripts
**Effort**: High

- [ ] Map our 24 `colors.sh` semantic variables onto omarchy's 24-key colorset — confirm the sets are genuinely isomorphic before committing to the pattern
- [ ] Prototype template rendering for the two lowest-risk targets first (`btop.theme`, `bat.conf`) and diff generated vs hand-written output byte-for-byte across all 8 themes
- [ ] Adopt the "hand-written per-theme file wins over the template" precedence rule — several of our themes have deliberate manual tuning that must not be flattened
- [ ] Decide whether generation runs at chezmoi apply time (template) or theme-switch time (script); the chezmoi route avoids a second templating engine
- [ ] Keep the existing hand-written files in place until the generated set is validated — do not delete on the same change
- [ ] If we ever add "install theme from an external source": make generation mandatory (not just default) for anything not repo-owned or self-authored — this is the security boundary v4.0.1 added, not just a maintenance nicety

---

### Weather in the bar, with pinnable location (v3.8.0, v4.0.0, v4.5.0-rc2, v4.6.0)

**What**: A `custom/weather` module polls a weather script and shows current conditions in the bar, with a notification binding for the full report. v4.0.0 adds a **forecast panel and a location that can be pinned to a chosen place instead of IP geolocation** — worth building in from the start rather than retrofitting, since IP geolocation is wrong on VPN/Tailscale. The CSS block and config comment are present in the fallback Waybar files, which no longer deploy — this is a Quickshell widget now.
**Target files**: new `private_dot_config/quickshell/dotfiles/bar/widgets/WeatherWidget.qml` + a popover payload under `bar/popovers/`, new `private_dot_local/lib/scripts/desktop/executable_weather-status`
**Effort**: Medium
**Adapt from**: `default/waybar/weather.sh`, `bin/omarchy-weather-location`, `bin/omarchy-weather-status`

- [ ] Implement weather script using `wttr.in` or `open-meteo.com` (local units, icon + temp output)
- [ ] Support a pinned location from a config file, falling back to IP geolocation only when unset
- [ ] Draw it as a `BarWidget` (icon + label), with the forecast as a `BarPopover` payload beside the other seven — no new chrome
- [ ] Add `Super+Ctrl+Alt+W` binding to show the full weather notification
- [ ] Poll on a 60s `Timer` and cache the response, so a shell restart does not re-hit the API
- [ ] Robustness lessons from v4.6.0: keep the configured units when the primary provider is down (#21397); send a descriptive `User-Agent` to Open-Meteo to avoid a 403 (#19133); refuse coordinates off the globe (|lat| > 90, |lon| > 180) from the pinned-location file

---

### Lid / clamshell display handling (v3.6.0, v4.0.0, v4.0.1, v4.6.0, v4.6.1)

**What**: Internal display auto-toggles via Hyprland `bindl` on `switch:on:Lid Switch` / `switch:off:Lid Switch`, with idempotent scale recovery on clamshell transitions. Laptop-gated. Implemented as `desktop/executable_lid-toggle` + `conf/bindings/hardware.conf.tmpl`/`.lua.tmpl`, including the v4.0.1 output-name validation fix.
**Target files**: `private_dot_config/hypr/conf/bindings/hardware.conf.tmpl` + `.lua.tmpl`, `private_dot_local/lib/scripts/desktop/executable_lid-toggle`
**Effort**: Medium

- [ ] Manual end-to-end test: real lid close/open cycle on hardware (not yet done — functional logic verified with mocked `hyprctl`/`jaq` output instead)
- [ ] v4.6.0/v4.6.1: lid-open now also wakes the display and the lock screen (#21163); sleep/lid lock is skipped under passwordless login. Check that `lid-toggle open` leaves DPMS on and the Quickshell lock screen visible after a suspend-on-lid resume
- [ ] Omarchy moved to logind-driven clamshell (#20692) and bound extra switch devices (`gpio-keys`, Apple SMC, `cros_ec_buttons`); only worth mirroring if `hyprctl devices` here lists a second lid switch name

---

### `mise activate bash --shims` in uwsm/env (v3.4.2, v4.6.0)

**What**: The `--shims` flag ensures mise-managed tools are available in non-interactive Wayland session environments (e.g. apps launched from Hyprland that don't spawn a login shell). File created and set.
**Target files**: `private_dot_config/uwsm/env`
**Effort**: Low
**Note**: v4.0.0 moves this to a package-owned `/usr/share/uwsm/env.d/10-omarchy` — not applicable to us; `~/.config/uwsm/env` remains the right home for our copy.

- [ ] Verify mise-managed tools (e.g. node, ruby) are visible to Wayland-launched apps
- [ ] v4.6.0 (#20430) puts mise shims *ahead* of system binaries in login shells and SSH commands, so a system `node`/`python` cannot shadow the pinned one; check `PATH` order in our `uwsm/env` and the zsh login path (`command -v node` should resolve to a mise shim from both a Wayland-launched app and an `ssh host cmd`)

---

### LocalSend minimum window size rule (v3.4.2)

**What**: LocalSend opens with a small default window. A `windowrulev2` with `minsize` fixes this. Rule added to `windowrules.conf`.
**Target files**: `private_dot_config/hypr/conf/windowrules.conf` + `.lua`
**Effort**: Low

- [ ] Confirm localsend class name: `hyprctl clients | grep -A5 -i localsend`
- [ ] Mirror the rule into `windowrules.lua` (dual-source drift risk — see P1 Lua item)

---

### Audio switch `wpctl set-default` fix (v3.6.0, v4.0.0)

**What**: `pactl set-default-sink` doesn't persist via WirePlumber; `wpctl set-default <id>` does (already switched). v4.0.0 additionally makes output/source switching **preserve playback** and adds recovery when audio services get stuck.
**Target files**: `private_dot_local/lib/scripts/desktop/executable_audio-switch`
**Effort**: Low
**Adapt from**: `bin/omarchy-restart-audio`, `bin/omarchy-audio-sink-availability`

- [ ] Test: switch audio device, close session, reopen — sink should persist
- [ ] Consider moving existing streams to the new sink so playback survives the switch (v4.0.0 behaviour)

---

## P3 — Low Priority / Evaluate

### Kernel headers owned by `base`, not by the NVIDIA legacy module (v4.0.4)

**What**: Omarchy made matching kernel headers a base-system guarantee and stripped `linux-headers` from every individual DKMS installer (`omarchy-pkg-add linux-headers <driver>` → `omarchy-pkg-add <driver>`), so DKMS scripts install only their driver. Our `packages.yaml` has the inverse coupling: `dkms`, `linux-headers` and `linux-lts-headers` live **only** inside `graphics_drivers_legacy` (`enabled: false` here), while `base` carries `linux` + `linux-lts`. On the modern `nvidia-open` (pre-built) path none of the three are installed — verified: `pacman -Q dkms linux-headers linux-lts-headers` all report "not found" — and `package-manager sync --prune` would remove them if they ever appeared. Correct today and a real disk saving, but it means the first DKMS package added for any *other* reason (`v4l2loopback` for a virtual camera, `ddcci-dkms`, VirtualBox) fails to build with no obvious cause.
**Target files**: `.chezmoidata/packages.yaml`
**Effort**: Low

- [ ] Decide the policy explicitly: keep headers driver-coupled (status quo, saves disk) or promote `dkms` + `linux-headers` + `linux-lts-headers` into `base` so any future DKMS package builds unattended
- [ ] If any non-NVIDIA DKMS package is ever added, move the three into `base` in that same change rather than duplicating them into a second module
- [ ] Keep `linux-lts-headers` paired with `linux-lts` either way — both kernels are installed, so a single-kernel header set would silently skip module builds for the fallback kernel

---

### Apps launched in their own systemd scopes with oomd (v4.0.0)

**What**: Apps launched into per-app systemd scopes rather than the compositor's cgroup, with a `systemd-oomd` drop-in on `app.slice`, so a runaway app gets killed instead of the whole Hyprland session. Genuinely valuable — an OOM today takes the session down with it.
**Target files**: `private_dot_config/systemd/user/app.slice.d/10-oomd.conf` (new), `.chezmoiscripts/`
**Effort**: Medium
**Adapt from**: `default/systemd/user/app.slice.d/10-oomd.conf`, `etc/systemd/oomd.conf.d/10-omarchy.conf`

- [ ] Check whether uwsm already places launched apps in `app.slice` scopes (it largely does — confirm with `systemd-cgls`)
- [ ] Add an `app.slice.d/10-oomd.conf` user drop-in enabling `ManagedOOMMemoryPressure=kill`
- [ ] Verify `systemd-oomd` is running and confirm the session survives a deliberate memory hog

---

### zram swap tuning and desktop memory/sysctl defaults (v4.0.0, v4.6.0)

**What**: zram left at kernel defaults makes large machines reach for the hibernation swapfile earlier than necessary. Omarchy ships a `zram-generator.conf.d` drop-in. We configure hibernation (`boot.hibernation.enabled`) but do not tune zram. v4.6.0 widens this into a memory-and-latency tuning set (#20729, #20414, #20033, #20420): zram capped at 8 GiB with `lzo-rle` and a lower swappiness, a `sysctl.d` drop-in (`kernel.split_lock_mitigate=0` with a `-` prefix so unsupported CPUs ignore it, `vm.stat_interval=10`, `net.ipv4.tcp_slow_start_after_idle=0`, `net.ipv4.tcp_notsent_lowat=131072`, 16 MiB `rmem_max`/`wmem_max`/`tcp_wmem`), THP set to `madvise`, a journald size cap, an NMI-watchdog-off drop-in, and Btrfs `noatime,compress=zstd:1` fstab options. **Checked here 2026-12-17: none of it exists** — no `sysctl.d`, `zram`, `swappiness` or `SystemMaxUse` appears anywhere under `.chezmoiscripts/` or `.chezmoidata/`. Hibernation sizing (script 005) is the constraint that makes zram changes non-trivial.
**Target files**: `.chezmoiscripts/run_once_after_006_configure_boot_system.sh.tmpl`, `.chezmoidata/boot.yaml`
**Effort**: Medium
**Adapt from**: `default/systemd/zram-generator.conf.d/90-omarchy.conf`, `etc/tmpfiles.d/omarchy-zswap.conf`, `etc/sysctl.d/99-omarchy-desktop.conf`, `etc/sysctl.d/99-omarchy-nmi-watchdog.conf`

- [ ] Check current zram size (`zramctl`) and whether `zram-generator` is even installed
- [ ] If adopting: size zram relative to RAM and confirm it does not conflict with the hibernation resume offset already configured in script 005
- [ ] Take the sysctl set as one lifecycle-script-written drop-in (`/etc/sysctl.d/99-dotfiles-desktop.conf`), item by item: the network buffer values only help bulk transfers over fast links, `split_lock_mitigate=0` trades a safety net for game latency, `nmi_watchdog=0` saves laptop power but removes a hard-lockup detector — decide each, do not import the file wholesale
- [ ] Btrfs `noatime` + `compress=zstd:1`: check `findmnt -t btrfs` first; Timeshift snapshots and our existing fstab are the interaction to verify before touching mount options
- [ ] Journald cap (`SystemMaxUse=`) is the cheapest, safest member of the set — consider it alone first

---

### Power profile remembered per power source (v3.4.0, v3.5.1, v3.8.3, v4.0.0, v4.5.0)

**What**: Power profile switches automatically on AC plug/unplug, applied at boot too (udev rules only fire on state changes). v3.8.3 fixes the udev rule failing on wakeup by dropping a fixed `--unit=` transient unit name that collided with a still-running unit from a prior trigger. v4.0.0 fixes a plug/unplug race and makes an **explicit** profile choice remembered *per power source* across reboots. Our setup only has manual switching via `menu-setup`. v4.5.0 swaps `power-profiles-daemon` for its own fork (ARM `cppc_cpufreq` — not ours) but also stops polling `powerprofilesctl`: the shell tracks the profile over D-Bus. Our `bar/popovers/PowerPopover.qml` is the place to check for the same polling-vs-signal choice.
**Target files**: Systemd udev rule or hook, `private_dot_local/lib/scripts/user-interface/executable_menu-setup.tmpl`
**Effort**: Medium
**Adapt from**: `bin/omarchy-ac-present`, `bin/omarchy-powerprofiles-init`, `bin/omarchy-powerprofiles-set`

- [ ] Add a boot-time autostart that applies the correct profile based on current AC state (fixes "stuck on balanced at boot")
- [ ] If adding udev rules: use `systemd-run --no-block --collect` **without** a fixed `--unit=` name (v3.8.3 fix)
- [ ] Persist the last explicit choice keyed by power source so a manual override is not clobbered by the next plug event
- [ ] Mostly a laptop concern — gate on `chassisType`

---

### Keyboard-driven region picker (v4.0.0)

**What**: In the region-select overlay, `RETURN` captures the highlighted window, `CTRL+RETURN` the whole display, `TAB`/arrows move the selection — no mouse needed. Implemented as **transient Hyprland binds registered on `layer.opened` for the `selection` namespace and removed on `layer.closed`**, which is the genuinely reusable trick here. **Scoped down 2026-08-30** to just binding the existing `region`/`windows` screenshot modes; the overlay itself was not built.
**Target files**: `private_dot_config/hypr/conf/bindings/screenshots.lua`, `private_dot_local/lib/scripts/media/executable_screenshot`
**Effort**: Medium
**Adapt from**: `default/hypr/bindings/utilities.lua`, `bin/omarchy-capture-region`

- [ ] The full transient-bind (`layer.opened`/`layer.closed` on `selection` namespace) mouse-free overlay remains unimplemented — revisit if wanted later
- [ ] Rotated-monitor handling in the region picker still untouched (applies to both `screenshot` and `screenrecord`)

---

### Screen recording notification thumbnail + open (v3.4.2, v3.5.0, v3.6.0, v4.0.0)

**What**: After stopping a recording, generate a thumbnail via `ffmpeg` and send a desktop notification with an open action (done). v3.5.0 fixes webcam overlay crop (N/A here); v3.6.0 adds single-pass audio normalization (`loudnorm=I=-14:TP=-1.5:LRA=11`, only when an audio stream is present); v4.0.0 fixes the region picker on rotated monitors and restricts webcam enumeration to real video capture devices.
**Target files**: `private_dot_local/lib/scripts/desktop/executable_screenrecord`
**Effort**: Medium
**Adapt from**: `bin/omarchy-capture-screenrecording` (renamed from `omarchy-cmd-screenrecord` in v3.7.0)

- [ ] Audio normalization pass (`loudnorm=I=-14:TP=-1.5:LRA=11`) — separate sub-feature
- [ ] Rotated-monitor handling in the region picker — separate sub-feature (also noted under the keyboard-region-picker item above)

---

### Video transcode / GIF utilities (v3.7.0, v3.8.0, v4.0.0)

**What**: v3.7.0 adds a `transcode-video-gif` shell function; v3.8.0 expands to `omarchy-transcode` covering video (mp4, gif), audio and pictures. v4.0.0 ships **Omacut**, a dedicated ffmpeg-based video trimmer — the trim operation is the piece our screen-recording workflow actually lacks.
**Target files**: `private_dot_local/lib/scripts/media/` or `private_dot_config/zsh/dot_zshrc.d/`
**Effort**: Low
**Adapt from**: `bin/omarchy-transcode`

- [ ] Implement `video-to-gif` using `ffmpeg` (palette generation + dither for quality GIFs)
- [ ] Consider a minimal `video-trim START END` helper (`-ss`/`-to` with stream copy) for cutting screen recordings
- [ ] Skip the full audio/picture transcode menu unless a need appears

---

### `udiskie` automount for removable drives (v4.0.0, v4.6.0)

**What**: Automounting of removable drives, added as a default in v4.0.0. We have no automount today — USB sticks require manual mounting.
**Target files**: `.chezmoidata/packages.yaml`, `private_dot_config/hypr/conf/autostart.conf` + `.lua`
**Effort**: Low

- [ ] Add `udiskie` to `packages.yaml`
- [ ] Autostart `udiskie --tray --notify` (or `--no-tray`) from Hyprland autostart
- [ ] Confirm it does not conflict with Thunar's own `gvfs`-based mounting
- [ ] v4.6.0 dropped Python `udiskie` for a lightweight UDisks2 automounter (#20412) and retries a mount until UDisks2 allows it (#21151). Not a reason to drop the idea here, only to note that `udiskie` pulls a Python dependency; the `udisks2` service itself is the real requirement

---

### Bluetooth power state persisted across reboots (v4.0.0)

**What**: Bluetooth power state persisted by making an rfkill soft block the state systemd restores at boot — so Bluetooth-off actually stays off. We use `blueman` + `bluetui`.
**Target files**: `private_dot_local/lib/scripts/desktop/`, `.chezmoiscripts/`
**Effort**: Low
**Adapt from**: `bin/omarchy-bluetooth-power`

- [ ] Check whether Bluetooth currently comes back on after a reboot when turned off
- [ ] If so: set the state via `rfkill block bluetooth` rather than `bluetoothctl power off` so systemd restores it

---

### Docker multi-arch builds by default (v4.0.0)

**What**: `qemu-user-static-binfmt` plus a `daemon.json` enabling multi-arch builds, so `docker buildx build --platform linux/arm64` works without per-session setup. We have `docker-buildx` already.
**Target files**: `.chezmoidata/packages.yaml`, `.chezmoiscripts/run_once_after_002_configure_system_services.sh.tmpl`
**Effort**: Low

- [ ] Add `qemu-user-static-binfmt` to `packages.yaml`
- [ ] Confirm binfmt handlers register at boot (`ls /proc/sys/fs/binfmt_misc/`)
- [ ] Only worth doing if cross-arch images are actually built here

---

### Chromium-based browsers pinned to gnome-libsecret (v4.0.0, v4.0.5, v4.6.0)

**What**: Chromium password-store backend autodetection can silently fail and log you out. Omarchy pins `--password-store=gnome-libsecret`. We have `gnome-keyring` installed; primary browser is Firefox, so this only matters for Chromium usage.
**Target files**: `private_dot_config/chromium-flags.conf` (new)
**Effort**: Low

- [ ] Only act if Chromium is in regular use
- [ ] Add `--password-store=gnome-libsecret` to a managed `chromium-flags.conf`
- [ ] v4.0.5 also appends `--no-default-browser-check` to the same file, to stop browsers nagging to become default — add it alongside
- [ ] v4.6.0 enables hardware video decode/encode for the Chromium family (#20376); if we ship a `chromium-flags.conf`, evaluate `--enable-features=AcceleratedVideoDecodeLinuxGL,AcceleratedVideoEncoder` against this NVIDIA setup (VA-API on proprietary NVIDIA is the unreliable part — test, do not assume)

---

### Hyprland reload paused during pacman transactions (v4.0.0)

**What**: ALPM hooks pause Hyprland config reload for the duration of a pacman transaction, avoiding reloads against a half-updated tree (which can leave the session with an error bar or a broken config).
**Target files**: `.chezmoiscripts/`, `/etc/pacman.d/hooks/` via a lifecycle script
**Effort**: Medium
**Adapt from**: `default/libalpm/hooks/10-omarchy-hyprland-reload-pause.hook`, `default/libalpm/hooks/90-omarchy-hyprland-reload-resume.hook`

- [ ] Assess whether we actually trigger Hyprland reloads during pacman transactions (we may not — this could be a non-problem here)
- [ ] If yes: add PreTransaction/PostTransaction hooks writing/removing a pause flag that our reload path checks

---

### AI crash diagnosis from systemd-coredump (v4.0.0)

**What**: A systemd user service streams the `systemd-coredump` journal, raises a "Process crashed" toast, and clicking it briefs the default coding agent with a `diagnose-crash` skill. Novel and cheap; we already have an AI stack (`llama-swap`, `menu-ai`, Claude Code).
**Target files**: `private_dot_config/systemd/user/`, `private_dot_local/lib/scripts/ai/`
**Effort**: Medium
**Adapt from**: `bin/omarchy-crash-watch`, `default/systemd/user/omarchy-crash-watch.service`, `default/agents/skills/diagnose-crash/`

- [ ] Implement a `journalctl -f -u systemd-coredump -o json` follower that emits `notify-send` on new coredumps
- [ ] Add an action that pipes `coredumpctl info` output into the agent
- [ ] Keep it opt-in via `features.yaml` — a chatty crash watcher is worse than none

---

### Coding-agent usage widget for the bar (v4.0.0)

**What**: A bar widget showing Claude Code / Codex / Fireworks usage stats. Directly applicable — we run Claude Code. Omarchy's own QML is readable at `shell/plugins/agents/` in the checkout.
**Target files**: new `private_dot_config/quickshell/dotfiles/bar/widgets/AgentUsageWidget.qml`, `private_dot_local/lib/scripts/ai/`
**Effort**: Medium
**Adapt from**: `bin/omarchy-agent-usage-claude`, `bin/omarchy-agent-usage-codex`

- [ ] Check what usage data Claude Code exposes locally (config/state dir) vs requiring an API call
- [ ] Implement it as a `BarWidget` with a sane poll interval (usage data changes slowly — 5 min, not 60s)
- [ ] Only add if the data source is local; do not poll a paid API from the bar

---

### Tailscale exit-node picker (v4.0.0)

**What**: A Tailscale connection control and exit-node picker with Mullvad nodes grouped by country. We have `tailscale` installed and a `network` script category.
**Target files**: `private_dot_local/lib/scripts/network/`, `private_dot_config/quickshell/dotfiles/bar/popovers/NetworkPopover.qml`
**Effort**: Medium
**Adapt from**: `bin/omarchy-install-service-tailscale`

- [ ] Implement the exit-node picker over `tailscale exit-node list` (or `tailscale status --json`), fed to `desktop/quickshell-menu --json` like every other picker caller
- [ ] Group by country in the picker labels
- [ ] Optionally surface connection state in `bar/popovers/NetworkPopover.qml`

---

### Text scaling as a single knob (v4.0.0)

**What**: `omarchy display text size` (9–20px) moves the shell font, GTK `text-scaling-factor`, and terminal point size together. We set fonts via `gsettings.yaml` + `globals.guiFont`/`terminalFont` at apply time, with no runtime adjustment.
**Target files**: `private_dot_local/lib/scripts/desktop/`, `.chezmoidata/gsettings.yaml`
**Effort**: Medium
**Adapt from**: `bin/omarchy-display-text-size`

- [ ] Evaluate whether runtime text scaling is wanted at all, or whether the apply-time `gsettings.yaml` values are sufficient
- [ ] If pursuing: note `gsettings.extra_settings` already exists as the extension point for `text-scaling-factor`
- [ ] Terminal point size would need to be a Ghostty config write + reload, which weakens the "one knob" story

---

### Fine and coarse window resize tiers (v4.0.0)

**What**: Separate fine (±25px) and coarse (±100px) resizing tiers. Our `window-resizing.conf` has a single ±20px step on `SUPER CTRL + arrows`, which is slow for large changes on a 4K display.
**Target files**: `private_dot_config/hypr/conf/bindings/window-resizing.conf` + `.lua`
**Effort**: Low

- [ ] Consider raising the base step from 20 to ~50 on the 4K monitor
- [ ] A coarse tier would need a new modifier combination — weigh against the no-new-keybindings preference

---

### `dua-cli` as a `dust` replacement (v4.0.0, v4.5.0)

**What**: Omarchy replaced `dust` with `dua-cli`, then dropped `dua-cli` again in v4.5.0 for `disktree-bin` (a disk-usage TUI) — the premise is shakier than it was. We have `dust` in `terminal_tools` and `alias du='dust'`. `dua` adds an interactive TUI mode (`dua i`) with deletion; `dust` is display-only.
**Target files**: `.chezmoidata/packages.yaml`, `private_dot_config/zsh/dot_zshrc.d/aliases.zsh`
**Effort**: Low

- [ ] Evaluate `dua i` against the current `dust` workflow — the interactive delete is the only real differentiator
- [ ] If adopting, keep `dust` alongside rather than swapping the `du` alias out from under muscle memory

---

### Lighter Nerd Font variant (v4.0.0)

**What**: `ttf-jetbrains-mono-nerd-basic` replaces the full Nerd Font, saving ~200MB. We ship `ttf-firacode-nerd` and use `GeistMono Nerd Font` as `terminalFont`.
**Target files**: `.chezmoidata/packages.yaml`
**Effort**: Low

- [ ] Check installed size of our Nerd Font packages and whether a `-basic` variant exists for them
- [ ] Only act if the saving is real and no glyphs in use are dropped (verify with `fc-list` against the icons in our Waybar/Starship configs)

---

### `imv` trash-on-delete (v4.0.0, v4.6.0)

**What**: `imv` deletions go to trash instead of being unlinked, and `Ctrl+E` opens the image in the annotator. We have `imv` installed but no managed config.
**Target files**: `private_dot_config/imv/config` (new)
**Effort**: Low
**Note**: v4.6.0 retires `imv` and `mpv` upstream in favour of its own Omaview app; irrelevant to us, `imv` stays ours.

- [ ] Create a managed `imv` config binding delete to `gio trash` rather than `rm`
- [ ] Add `Ctrl+E` → open in `satty`

---

### Caps Lock toggle via both Shift keys (v4.0.0)

**What**: Pressing both Shift keys together toggles Caps Lock. We already run `kanata` (see `kanata-layer` scripts), which is the natural place for this.
**Target files**: kanata config
**Effort**: Low

- [ ] Evaluate against the existing kanata layer setup — this may already be covered or deliberately omitted

---

### LUKS prompt keymap in the initramfs (v3.8.3, v4.0.0, v4.0.6)

**What**: `FILES+=(/etc/vconsole.conf)` in the mkinitcpio drop-in so the console keymap is present in the initramfs, fixing a LUKS passphrase prompt that ignores the configured keyboard layout. **Currently a no-op for us**: `kb_layout = us` and the console default is `us`, so the prompt already accepts the right characters. Becomes relevant the moment a non-US layout (e.g. `fr`) is configured. v4.0.6 adds the inverse hazard: since Arch plymouth 26.134.222-3 the plymouth hook copies `/etc/vconsole.conf` into the initramfs by itself, which makes the passphrase untypeable when the first layout has no Latin letters (ru, ua, gr, ara, ir, ...). Omarchy's answer is a mkinitcpio drop-in wrapping `add_file` to refuse `vconsole.conf` unless `FILES` lists it and the first `XKBLAYOUT` is non-Latin. Our script 006 installs Plymouth, so the same trap exists the day a non-Latin first layout is set.
**Target files**: `.chezmoiscripts/run_once_after_006_configure_boot_system.sh.tmpl`
**Effort**: Low
**Adapt from**: `etc/mkinitcpio.conf.d/omarchy_vconsole.conf` (v4.0.6)

- [ ] Defer while `kb_layout = us`
- [ ] Same trigger, opposite direction: with a non-Latin first layout, keep `/etc/vconsole.conf` out of the initramfs (the plymouth hook adds it unasked) and keep a Latin console keymap for the LUKS prompt
- [ ] If a non-US layout is ever adopted: append `FILES+=(/etc/vconsole.conf)` to the mkinitcpio drop-in and rebuild UKIs, then reboot-test the LUKS prompt before relying on it

---

### Theme-install input hardening (v4.0.0, v4.0.1)

**What**: v4.0.0 closed three theme-install code-execution paths: `colors.toml` values reaching GNU `sed`'s `e` flag, an unescaped VS Code theme name, and unvalidated keyboard RGB values. v4.0.1 went further than input validation: for non-first-party themes, executable files (`*.lua`, terminal configs, `vscode.json`) are no longer staged at all — they're generated from templates instead. That's a stronger boundary than sanitizing values, and directly informs the P2 template-rendering item above. Our themes are repo-owned and chezmoi-managed (low risk today), but `colors.sh` is `source`d by scripts — arbitrary shell in a theme file executes.
**Target files**: `private_dot_config/themes/CLAUDE.md`, theme generation/apply scripts
**Effort**: Low

- [ ] Document the trust boundary in `themes/CLAUDE.md`: theme files are executed, therefore repo-owned only
- [ ] If template generation lands: validate color values against `^#[0-9a-fA-F]{6}$` before substitution, and never pass theme-derived values through `sed` expressions
- [ ] Prefer "don't stage executable theme files at all" over "sanitize values" if external theme import is ever added — matches the v4.0.1 approach, stronger than input validation alone
- [ ] Never add an "import theme from URL" feature without this in place

---

### Idle lock display-off improvement (v3.8.0)

**What**: Powers off the display 3 seconds after locking if hyprlock is still running, and re-enables it on wake.
**Target files**: `private_dot_config/hypr/hypridle.conf.tmpl`, `private_dot_local/lib/scripts/desktop/executable_immediate-lock`
**Effort**: Low
**Adapt from**: `bin/omarchy-system-lock`, `bin/omarchy-system-wake`

- [ ] Check the current hypridle config for a DPMS timeout after lock
- [ ] If absent: add a 3-second post-lock `hyprctl dispatch dpms off`
- [ ] Ensure the display wakes correctly on resume

---

### Middle-click paste (GTK primary selection) (v3.8.0)

**What**: `gsettings set org.gnome.desktop.interface gtk-enable-primary-paste true` enables middle-click paste in GTK apps and Chromium. Not applied in our setup — and `gsettings.extra_settings` already exists as the extension point.
**Target files**: `.chezmoidata/gsettings.yaml`
**Effort**: Low

- [ ] Add to `gsettings.extra_settings`: `{schema: "org.gnome.desktop.interface", key: "gtk-enable-primary-paste", value: "true"}`
- [ ] Verify `run_onchange_after_configure_gsettings` picks it up and it takes effect in Thunar

---

### FUSE filesystem hang on suspend fix (v3.5.0, v4.0.3, v4.5.0)

**What**: A `system-sleep` hook lazy-unmounts `gvfsd-fuse` filesystems before suspend/hibernate and restarts `gvfs-daemon.service` on wake.
**Target files**: `/etc/systemd/system-sleep/` via a lifecycle script
**Effort**: Medium
**Adapt from**: `default/systemd/system-sleep/unmount-fuse`

- [ ] v4.5.0 re-confirms the restore half ("gvfs FUSE restored after resume") — implement both halves or neither
- [ ] Evaluate if gvfsd-fuse is relevant here (used by Thunar/GNOME Keyring)
- [ ] If yes: create `run_once_after_setup_fuse_suspend_hook.sh.tmpl`
- [ ] Hook: lazy-unmount gvfsd-fuse mounts before sleep; restart `gvfs-daemon.service` on wake
- [ ] If it lands, install it the v4.0.3 way: staged `mktemp` + `install -o root -g root` + `mv -Tf` onto a validated path, never `cp -p` into place — a half-written root-owned sleep hook runs on the next suspend
- [ ] Read `SYSTEMD_SLEEP_ACTION` rather than the positional `$2` (v4.0.3 fix), and abort on a symlinked state marker

---

### Voxtype `pause_media` verification (v3.6.0)

**What**: `pause_media = true` under `[audio]` pauses MPRIS players while dictating. Added and chezmoi-managed.
**Target files**: `private_dot_config/voxtype/config.toml`
**Effort**: Low

- [ ] `voxtype setup systemd` may overwrite parts of the config — verify the approach survives a re-run

---

### ALT+TAB window cycling (v1.7.0, v4.5.0)

**What**: `Alt+Tab` cycles between windows on the active workspace including floating.
**Target files**: `private_dot_config/hypr/conf/bindings/focus-navigation.conf`
**Effort**: Low
**Note**: v4.5.0 adds `Alt+Shift+Tab` cycling backwards (#8576), so any adoption should ship both directions. May conflict with application-level Alt+Tab if Hyprland intercepts it globally. Also sits against the no-new-keybindings preference.

- [ ] Evaluate whether a global `Alt+Tab` intercept is desirable given application usage

---

### Battery notification persistence (v1.10.0, v4.5.0, v4.5.0-rc2)

**What**: Omarchy tested battery notification persistence at 30 seconds; v4.5.0 ships it as a 30s low-battery toast in its own notification engine. Our notifications are ours now: `Config.qml.tmpl` has `notifTimeoutMs: 5000` / `notifTimeoutLowMs: 3000`, so a low-battery warning vanishes in 3s. (The old `swaync/` target is retired.)
**Target files**: `private_dot_config/quickshell/dotfiles/Config.qml.tmpl`, the low-battery sender under `private_dot_local/lib/scripts/`
**Effort**: Low

- [ ] Find the low-battery notification sender and confirm it is `critical` urgency; decide whether it should bypass the 3s low-urgency timeout (a critical toast that sticks until dismissed is closer to Omarchy's 30s)
- [ ] rc2 clarifies the shape: a *normal* toast auto-dismissed at 30s, not a sticky critical one; "Fully charged" wording for the 100% notice

---

### Kernel cmdline `systemd.tty.term.console=dumb` against the Plymouth black screen (v4.0.5, v4.0.6, v4.5.0)

**What**: About 1 in 10 Omarchy boots ended on a black screen under Plymouth; the fix is `systemd.tty.term.console=dumb` on the kernel command line, which skips systemd's console-size query. v4.0.6 hardened the migration for configs that drop the parameter. We boot Plymouth too (script 006 adds `splash quiet` to `/etc/kernel/cmdline`) but have never measured a black screen here, so this is a defensive parameter, not a known fix.
**Target files**: `.chezmoiscripts/run_once_after_006_configure_boot_system.sh.tmpl`, `.chezmoidata/boot.yaml`
**Effort**: Low
**Adapt from**: `etc/limine-entry-tool.d/omarchy-defaults.conf`, `migrations/1791581004.sh`

- [ ] Only act if an intermittent black screen at boot has actually been seen; if so, append the parameter to `/etc/kernel/cmdline`, rebuild UKIs, reboot-test
- [ ] Parse the cmdline as systemd does (last assignment wins) when checking for it — a plain `grep` misses quoted values

---

### Captive-portal detection and sign-in (v4.5.0, v4.5.0-rc2)

**What**: The network panel detects a captive portal and offers a sign-in action. We have `bar/popovers/NetworkPopover.qml` but nothing that notices a Wi-Fi network held behind a login page. Laptop-relevant only.
**Target files**: `private_dot_config/quickshell/dotfiles/bar/popovers/NetworkPopover.qml`, `private_dot_local/lib/scripts/network/`
**Effort**: Medium
**Adapt from**: the network panel under `shell/plugins/panels/` in the v4.5.0 tag (ping.omacom.io probe — use a neutral endpoint such as NetworkManager's own connectivity check instead)

- [ ] Prefer NetworkManager's connectivity state (`nmcli networking connectivity` = `portal`) over polling a third-party URL
- [ ] Surface it as one popover row that opens the portal URL in the browser; no new chrome
- [ ] Gate on `chassisType` laptop
- [ ] rc2 fixed their sign-in flow in `default/hypr/apps/captive-portal.lua` (a dedicated window rule for the portal browser) — if we open the portal in a window, float it so it is not tiled into a workspace

---

### Keyboard backlight on Ctrl+brightness keys (v4.5.0)

**What**: `Ctrl` + the brightness keys drive the keyboard backlight; the shell handles the key and steps the level. Our `Backlight.qml` singleton and `brightness-set` cover the display only. Laptop-gated, and only meaningful if the machine has a `kbd_backlight` LED.
**Target files**: `private_dot_config/quickshell/dotfiles/Backlight.qml`, `private_dot_local/lib/scripts/desktop/executable_brightness-set`, `private_dot_config/hypr/conf/bindings/media-keys.lua`
**Effort**: Medium

- [ ] Check `ls /sys/class/leds/*kbd_backlight*` on the laptop first — nothing to do without one
- [ ] If present: extend `brightness-set` with a `--kbd` path over `brightnessctl -d '*kbd_backlight*'` and show it on the existing OSD

---

### End-of-options `--` on operands passed to commands (v4.0.5)

**What**: Omarchy audited its `omarchy-pkg-*`, `cmd-present`, `hw-match` helpers so a package or command name beginning with `-` is a literal operand, not a flag (the `--` marker). The same class sits in our `private_dot_local/lib/scripts/` wherever a user- or data-supplied name reaches `pacman`, `grep`, `rm`, `ln` or `systemctl` unquoted-by-convention (package names from `packages.yaml` are repo-owned and low risk; menu-picker and clipboard-derived strings are the interesting ones).
**Target files**: `private_dot_local/lib/scripts/`
**Effort**: Low
**Adapt from**: `bin/omarchy-pkg-add`, `bin/omarchy-pkg-present`, `bin/omarchy-cmd-present` (v4.0.5)

- [ ] Grep our scripts for variables fed from picker output, notification payloads, window titles or clipboard into command arguments; add `--` where the command supports it
- [ ] Do not blanket-edit: `--` is wrong for commands that take options after operands

---

### Idle inhibit for games via a `game` tag (v4.6.0, v4.6.1)

**What**: Omarchy removed per-class `idle_inhibit = "fullscreen"` from its `steam_app_*` and `steam-game` rules and applies it to a `game` tag instead; `steam_proton` windows (and Proton games launched outside Steam, #21283) get the tag, so one rule covers every launcher. Ours is the older shape and is commented out: `conf/windowrules.conf` has `# windowrule = match:class steam_app_, idle_inhibit fullscreen` (no live rule), so a fullscreen game does not stop the idle lock/DPMS timeout. Only matters if games are run here.
**Target files**: `private_dot_config/hypr/conf/windowrules.conf` + `.lua`
**Effort**: Low
**Adapt from**: `default/hypr/apps/games.lua`, `default/hypr/apps/steam.lua` (v4.6.0/v4.6.1)

- [ ] Only act if games are played on this machine
- [ ] Tag `steam_app_.*`, `gamescope` and Proton windows as `game`, then one `{ tag = "game" }` rule with `idle_inhibit = fullscreen`; write it in the Lua file, mirror into `.conf` only while the pair still exists
- [ ] Do not copy the rest of the games rule set (float Proton windows, tile Steam's main window): that is a layout preference, not a defect

---

### Hide the cursor while typing (v4.6.1)

**What**: Omarchy's default Hyprland config sets `cursor.inactive_timeout` to 2 s (restoring it afterwards if the user had 0), so the pointer disappears while typing. `grep -rn inactive_timeout private_dot_config/hypr/` finds nothing here. Pairs with `hide_on_key_press`, which is the more direct setting for the same annoyance.
**Target files**: `private_dot_config/hypr/conf/general.lua` (or the `cursor` block wherever it lives)
**Effort**: Low

- [ ] Check which `cursor = { ... }` block exists in `conf/*.lua`, and add `inactive_timeout = 2` (or `hide_on_key_press = true`) to it
- [ ] Verify Hyprland 0.56 still accepts the key via `Hyprland --verify-config`; the Lua key name is the check, not the `.conf` name

---

### Notifications silenced under a fullscreen window (v4.6.0)

**What**: Omarchy's notification engine holds toasts back while a fullscreen window is focused (#20587), so a movie or game is not covered by popups; they land in history instead. Our `Notifications.qml` has a `dnd` flag and filters `transient` under it, but nothing keys off fullscreen. Because we own the shell, this is a policy decision rather than a port.
**Target files**: `private_dot_config/quickshell/dotfiles/Notifications.qml`, `notifications/NotificationPopups.qml`
**Effort**: Medium
**Adapt from**: `shell/plugins/notifications/` in the omarchy checkout (v4.6.0 tag)

- [ ] Decide the policy first: suppress the *popup* only (keep the tracked history entry, never `expire()`/`dismiss()` — the file's own header documents why), and let `critical` urgency through
- [ ] Read fullscreen state from the Hyprland singleton (`activeToplevel`/workspace `hasFullscreen`) rather than polling `hyprctl`
- [ ] Verify with five `notify-send` toasts against a fullscreen window: unread count rises, no popup shows

---

### Notification action buttons on captures (v4.5.0-rc2, v4.5.0-rc3)

**What**: Saved screenshots announce Open/Edit buttons; screen recordings show Open and "Cut" (trim) buttons; a yt-dlp download toast offers Open and Cut. Our screenrecord toast already has an open action; screenshots do not. Edit would be `satty`, which we already ship. Related keyboard-driven toast control (`Super+Ctrl+comma`) is a binding change and sits against the no-new-keybindings preference.
**Target files**: `private_dot_local/lib/scripts/media/executable_screenshot`, `private_dot_local/lib/scripts/desktop/executable_screenrecord`
**Effort**: Low
**Adapt from**: `bin/omarchy-capture-screenrecording`, `bin/omarchy-notification-send`

- [ ] Add `--action` buttons to the screenshot notification: Open (xdg-open) and Edit (`satty -f`)
- [ ] Reuse the existing action handling in the screenrecord script; a Cut button only if the `video-trim` helper from the transcode item lands
- [ ] Confirm our Quickshell popups render notification actions at all before adding any

---

### HDR fullscreen stays SDR, `no_donation_nag` (v4.5.0-rc3)

**What**: Two Hyprland defaults: `render = { cm_auto_hdr = 0 }` keeps an HDR display in SDR when a window goes fullscreen (#17157), and `no_donation_nag = true` silences the support popup (#17153). Neither key appears under `private_dot_config/hypr/`.
**Target files**: `private_dot_config/hypr/conf/general.lua`, `private_dot_config/hypr/conf/env.lua` (or the file that carries `ecosystem`/`render`)
**Effort**: Low

- [ ] `cm_auto_hdr` only matters on an HDR-capable monitor driven in HDR mode; check with `hyprctl monitors` before adding it
- [ ] `no_donation_nag` is cosmetic; add it only if the popup has actually appeared

---

### Switch `mise` to the packaged `mise-bin` (v4.0.1)

**What**: Omarchy switched from a source-built `mise` install to the `mise-bin` package (packaged binary distribution) — faster installs/updates, no build step. We install plain `mise` in `packages.yaml` (`developer.mise.enabled` gates whether the toolchain is set up, not which package resolves).
**Target files**: `.chezmoidata/packages.yaml`
**Effort**: Low

- [ ] Check whether our `mise` package currently builds from source or already resolves to a binary release
- [ ] If from-source: switch to `mise-bin` for faster installs, same binary/CLI

---

## Completed / Skipped

Moved to `_plans/archive/OMARCHY_COMPLETED.md` (2026-09-21). Consult it before
adding an item here — it also records the `[REOPENED]` `herdr` multiplexer
evaluation and the accepted-risk decision on sudoless Docker.

---

## Version Coverage

| Version | Research doc | Reviewed |
|---------|-------------|---------|
| v1.2.0 | `_research/omarchy/OMARCHY_v1.2.0.md` | 2026-02-21 |
| v1.3.0 | `_research/omarchy/OMARCHY_v1.3.0.md` | 2026-02-21 |
| v1.3.1 | `_research/omarchy/OMARCHY_v1.3.1.md` | 2026-02-21 |
| v1.3.2 | `_research/omarchy/OMARCHY_v1.3.2.md` | 2026-02-21 |
| v1.4.0 | `_research/omarchy/OMARCHY_v1.4.0.md` | 2026-02-21 |
| v1.4.1 | `_research/omarchy/OMARCHY_v1.4.1.md` | 2026-02-21 |
| v1.5.0 | `_research/omarchy/OMARCHY_v1.5.0.md` | 2026-02-21 |
| v1.5.1 | `_research/omarchy/OMARCHY_v1.5.1.md` | 2026-02-21 |
| v1.5.2 | `_research/omarchy/OMARCHY_v1.5.2.md` | 2026-02-21 |
| v1.6.0 | `_research/omarchy/OMARCHY_v1.6.0.md` | 2026-02-21 |
| v1.6.1 | `_research/omarchy/OMARCHY_v1.6.1.md` | 2026-02-21 |
| v1.6.2 | `_research/omarchy/OMARCHY_v1.6.2.md` | 2026-02-21 |
| v1.7.0 | `_research/omarchy/OMARCHY_v1.7.0.md` | 2026-02-21 |
| v1.8.0 | `_research/omarchy/OMARCHY_v1.8.0.md` | 2026-02-21 |
| v1.9.0 | `_research/omarchy/OMARCHY_v1.9.0.md` | 2026-02-21 |
| v1.10.0 | `_research/omarchy/OMARCHY_v1.10.0.md` | 2026-02-21 |
| v1.11.0 | `_research/omarchy/OMARCHY_v1.11.0.md` | 2026-02-21 |
| v1.12.0 | `_research/omarchy/OMARCHY_v1.12.0.md` | 2026-02-21 |
| v1.12.1 | `_research/omarchy/OMARCHY_v1.12.1.md` | 2026-02-21 |
| v1.13.0 | `_research/omarchy/OMARCHY_v1.13.0.md` | 2026-02-21 |
| v2.0.0 | `_research/omarchy/OMARCHY_v2.0.0.md` | 2026-02-21 |
| v2.0.1 | `_research/omarchy/OMARCHY_v2.0.1.md` | 2026-02-21 |
| v2.0.2 | `_research/omarchy/OMARCHY_v2.0.2.md` | 2026-02-21 |
| v2.0.3 | `_research/omarchy/OMARCHY_v2.0.3.md` | 2026-02-21 |
| v2.0.4 | `_research/omarchy/OMARCHY_v2.0.4.md` | 2026-02-21 |
| v2.0.5 | `_research/omarchy/OMARCHY_v2.0.5.md` | 2026-02-21 |
| v2.1.0 | `_research/omarchy/OMARCHY_v2.1.0.md` | 2026-02-21 |
| v2.1.1 | `_research/omarchy/OMARCHY_v2.1.1.md` | 2026-02-21 |
| v2.1.2 | `_research/omarchy/OMARCHY_v2.1.2.md` | 2026-02-21 |
| v3.0.0 | `_research/omarchy/OMARCHY_v3.0.0.md` | 2026-02-21 |
| v3.0.1 | `_research/omarchy/OMARCHY_v3.0.1.md` | 2026-02-21 |
| v3.0.2 | `_research/omarchy/OMARCHY_v3.0.2.md` | 2026-02-21 |
| v3.1.0 | `_research/omarchy/OMARCHY_v3.1.0.md` | 2026-02-21 |
| v3.1.1 | `_research/omarchy/OMARCHY_v3.1.1.md` | 2026-02-21 |
| v3.1.2 | `_research/omarchy/OMARCHY_v3.1.2.md` | 2026-02-21 |
| v3.1.3 | `_research/omarchy/OMARCHY_v3.1.3.md` | 2026-02-21 |
| v3.1.4 | `_research/omarchy/OMARCHY_v3.1.4.md` | 2026-02-21 |
| v3.1.5 | `_research/omarchy/OMARCHY_v3.1.5.md` | 2026-02-21 |
| v3.1.6 | `_research/omarchy/OMARCHY_v3.1.6.md` | 2026-02-21 |
| v3.1.7 | `_research/omarchy/OMARCHY_v3.1.7.md` | 2026-02-21 |
| v3.2.0 | `_research/omarchy/OMARCHY_v3.2.0.md` | 2026-02-21 |
| v3.2.1 | `_research/omarchy/OMARCHY_v3.2.1.md` | 2026-02-21 |
| v3.2.2 | `_research/omarchy/OMARCHY_v3.2.2.md` | 2026-02-21 |
| v3.2.3 | `_research/omarchy/OMARCHY_v3.2.3.md` | 2026-02-21 |
| v3.3.0 | `_research/omarchy/OMARCHY_v3.3.0.md` | 2026-02-21 |
| v3.3.1 | `_research/omarchy/OMARCHY_v3.3.1.md` | 2026-02-21 |
| v3.3.2 | `_research/omarchy/OMARCHY_v3.3.2.md` | 2026-02-21 |
| v3.3.3 | `_research/omarchy/OMARCHY_v3.3.3.md` | 2026-02-21 |
| v3.4.0 | `_research/omarchy/OMARCHY_v3.4.0.md` | 2026-03-05 |
| v3.4.1 | `_research/omarchy/OMARCHY_v3.4.1.md` | 2026-03-05 |
| v3.4.2 | `_research/omarchy/OMARCHY_v3.4.2.md` | 2026-03-12 |
| v3.5.0 | `_research/omarchy/OMARCHY_v3.5.0.md` | 2026-05-04 |
| v3.5.1 | `_research/omarchy/OMARCHY_v3.5.1.md` | 2026-05-04 |
| v3.6.0 | `_research/omarchy/OMARCHY_v3.6.0.md` | 2026-05-04 |
| v3.7.0 | `_research/omarchy/OMARCHY_v3.7.0.md` | 2026-05-13 |
| v3.7.1 | `_research/omarchy/OMARCHY_v3.7.1.md` | 2026-05-13 |
| v3.8.0 | `_research/omarchy/OMARCHY_v3.8.0.md` | 2026-05-13 |
| v3.8.1 | `_research/omarchy/OMARCHY_v3.8.1.md` | 2026-06-08 |
| v3.8.2 | `_research/omarchy/OMARCHY_v3.8.2.md` | 2026-06-08 |
| v3.8.3 | `_research/omarchy/OMARCHY_v3.8.3.md` | 2026-08-24 |
| v3.8.4 | `_research/omarchy/OMARCHY_v3.8.4.md` | 2026-08-24 |
| v4.0.0 | `_research/omarchy/OMARCHY_v4.0.0.md` | 2026-08-24 |
| v4.0.1 | `_research/omarchy/OMARCHY_v4.0.1.md` | 2026-08-30 |
| v4.0.2 | `_research/omarchy/OMARCHY_v4.0.2.md` | 2026-09-12 |
| v4.0.3 | `_research/omarchy/OMARCHY_v4.0.3.md` | 2026-09-12 |
| v4.0.4 | `_research/omarchy/OMARCHY_v4.0.4.md` | 2026-09-17 |
| v4.0.5 | `_research/omarchy/OMARCHY_v4.0.5.md` | 2026-11-05 |
| v4.0.6 | `_research/omarchy/OMARCHY_v4.0.6.md` | 2026-11-05 |
| v4.5.0-rc1 | `_research/omarchy/OMARCHY_v4.5.0-rc1.md` | 2026-12-17 |
| v4.5.0-rc2 | `_research/omarchy/OMARCHY_v4.5.0-rc2.md` | 2026-12-17 |
| v4.5.0-rc3 | `_research/omarchy/OMARCHY_v4.5.0-rc3.md` | 2026-12-17 |
| v4.5.0 | `_research/omarchy/OMARCHY_v4.5.0.md` | 2026-11-05 |
| v4.6.0-rc1 | `_research/omarchy/OMARCHY_v4.6.0-rc1.md` | 2026-12-17 |
| v4.6.0-rc2 | `_research/omarchy/OMARCHY_v4.6.0-rc2.md` | 2026-12-17 |
| v4.6.0 | `_research/omarchy/OMARCHY_v4.6.0.md` | 2026-12-17 |
| v4.6.1 | `_research/omarchy/OMARCHY_v4.6.1.md` | 2026-12-17 |
