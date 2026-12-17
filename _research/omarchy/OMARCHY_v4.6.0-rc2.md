# Omarchy v4.6.0-rc2 — Release Research

**Date researched**: 2026-12-17
**Previous version**: v4.6.0-rc1
**Commits**: 261
**Source**: Commit log fallback (enriched from `git diff v4.6.0-rc1..v4.6.0-rc2`, 1724 files changed)

---

## Summary

Large release candidate centred on replacing Plymouth and SDDM with an Omarchy boot splash (`omarchy-splash`) and a greetd-based login screen, plus a reworked Quickshell dock/titlebar/bar layer (floating titlebars everywhere, dock visibility modes, transparent bar by default). Also a broad wave of power, memory, kernel (sysctl/NVMe/cpuidle) and gaming tuning, browser changes (Chromium system title bar, hidden default browser, hardware video decode), region/China edition support, and per-device hardware fixes.

## Breaking Changes

- **Plymouth replaced by Omarchy boot splash** (#20404): `omarchy-plymouth-*` scripts and `omarchy-refresh-plymouth` removed; new `omarchy-theme-set-splash`, `omarchy-theme-set-splash-colors`, `omarchy-theme-set-splash-icon`, `omarchy-update-boot-splash`. Per-theme `unlock.png` / `preview-unlock.png` assets deleted from all themes. Plymouth theming no longer applies; initramfs/boot hooks change.
- **SDDM replaced by greetd login screen** (#20404): `sddm` removed from packages; `greetd`, `seatd`, `sway`, `wlroots0.20` added. `omarchy-refresh-sddm` and `omarchy-system-sddm-recover` removed; `omarchy-system-sddm-wait-drm` renamed to `omarchy-system-wait-drm`. Display-manager config and any SDDM customisations no longer apply.
- **udiskie removed** (#20412): replaced by a lightweight UDisks2 automounter (`udiskie` -> `udisks2`). Any udiskie config/autostart is obsolete.
- **Default pseudo-window hotkey removed** (#20771): `Super + P` no longer bound (`default/hypr/bindings/tiling.lua`).
- **Workspace layout cycle order changed** (#20769): cycles tiling, floating, scrolling. `default/hypr/workspace-modes.lua` heavily rewritten (+206 lines changed).
- **Hyprland `allow_tearing` disabled by default** (#20932); a `misc.startup_hold_layer`/`cursor.hide_at_startup` pair added (guarded by `hl.get_config` for older running Hyprland).
- **cpuidle TEO governor** enabled (#20730) then dropped from boot defaults (#20973) within the same RC.
- **Dell XPS 13 DX13260 packages removed** (`dell-xps13-sidecar-amps`, `linux-firmware-cirrus-dx13260`) after audio workarounds retired (#20466).
- **Learn menu entries removed**: Arch, Neovim, Bash, Tmux (#20383).
- **Dock default changes**: dock moved off a bottom bar and hidden by default on tiling-by-default desktops (#20981); Hype and Monologue removed from default dock (#20816); pinned apps updated (#20567).
- **.NET 9 runtime removed** (#20447) because it failed `omarchy update`.
- **Sudo first-time lecture disabled** (#20531).

## Features

- **Boot splash**: `omarchy-splash` on systemd-boot (#20746), HiDPI scaling on simpledrm (#20925), immediate draw when UKI omits kms (#20616), trackpad support and Tab/Shift+Tab shortcuts in initramfs (#20550), wait for readiness before switch_root (#20555), five-band shaded wordmark (#20821), Tokyo Night colors matched (#20580), shutdown/reboot fade to logo screen (#20574, #20489), compositor-to-Plymouth-free display handoff (#20593). Omarchy path: `bin/omarchy-theme-set-splash*`, `docs/boot-splash.md`.
- **Dock**: visibility selectable (#20572), tiling toggle folded into visibility with Dock listed under Menu Bar (#20796), `omarchy refresh dock` (#20782), dock on every workspace (#20529), smaller apps button (#20759), wider reveal area (#20889), kept under fullscreen windows (#20779).
- **Floating titlebars**: app icons only, themed Omarchy icon (#20726); tile button on floating titlebars (#20778); titlebars draw button icons (#20791); agent logo in terminal titlebar (#20764); launcher icon for HEY/Zoom (#20761); Chromium browsers get Omarchy titlebar on system title bar (#20557).
- **Region/China edition**: switch editions under Setup > Region > Edition (#20924); ARM packages from China mirrors (#20936); Maple Mono NF CN default for China installs (#20944), install font by language (#20956); Agents provider picker filtered for China (#20476).
- **Power panel**: battery history (#20881), sleep drain, battery health, charge limit (#20379).
- **Setup additions**: Passwordless Login in Setup > Security (#20406); GitHub sign-in from Setup > Git with prefilled token page (#20768); `omarchy agent resume` one-shot for next login (#20454).
- **Game Vibes** is a live-reloading Studio app (#20810); Ladybird added to browser install/remove/default menus (#20537).
- **Themes**: Anduril BlueChip theme (machine-specific, own unlock screen) (#20439, #20449); Razer laptop keyboard matches theme (#20440). Omarchy path: `themes/anduril-bluechip/`.
- **Agents panel**: progressive CLI install status (#20467); usage via `agy` CLI with weekly quotas (#20916); mouse remove/submit buttons (#20561).
- **Clipboard**: persist Wayland selection after source closes (#20762); restore decided by history (#20907); mouse actions (#20560).
- **Gaming**: ntsync module autoload (#20585), controller udev rules in non-Steam installers (#20586), low-latency fullscreen display options (#20584), game window tagging with typing-safe touchpad (#20938), Proton games float (#20792), Steam main window tiled / native games fullscreen (#20552). Omarchy path: `default/hypr/apps/games.lua`, `default/hypr/apps/steam.lua`.
- **Hardware**: nvidia-powerd Dynamic Boost (#20937); intel-lpmd on Meteor Lake, Arrow Lake-U, Wildcat Lake (#20393, #20397); Intel HWP dynamic boost (#20377); Panel Self Refresh on Anduril BlueChip (#20423); Zenbook 14 UX3480QA speaker tuning and power/PSCI deep sleep (#20541, #20434); Zenbook A16 s2idle re-enabled (#20416); Snapdragon tuning guide (#20443).
- **Lock screen**: field shakes on wrong password (#20682); keyfile unlock of encrypted drives before password prompt (#20457).
- **Misc**: notifications silenced on fullscreen display (#20587); OOM kill notifications (#20446); Razer packages for openrazer.

## Bug Fixes

- Boot freeze after correct disk password (#20909); installer flicker on Intel laptops (#20901); splash stop stalled 3s by lingering seatd (#20959); trackpad in splash initramfs (#20550).
- Fingerprint polkit prompt shows only the reason (#20972); Cancel pill on polkit prompt (#20559).
- Stale agent launchers left by 4.6 upgrade removed (#20432); Image Viewer launcher removal even when modified (#20402).
- Git credentials pointing at retired gh shim repaired (#20362).
- Stopped deleted worktree's shell on restart (#20895).
- Hyprland reload skipped during theme refresh after package upgrades (#20702); shell IPC routed after channel switch (#20703).
- Notification helper recovers session D-Bus socket (#20718); `org.freedesktop.ScreenSaver` owned by idle service (#20606).
- Swapfile hibernation magic uses host page size (#20686); Qualcomm device trees refreshed by `omarchy-boot-rebuild` (#20698); N1x UCM profile on HP OmniBook X 14 (#17664); Snapdragon laptop only when UEFI boot (#17977); kmscon fbdev fallback on Snapdragon msm DRM.
- Bluetooth off blocks only `hci*` rfkill (#20378); clamshell via logind events (#20692).
- Monotonic clocks for sleep-lock deadlines (#20625); sleep/lid lock skipped when passwordless login active (#20448).
- Mouse interaction fixes across shell panels (#20558, #20562, #20563); partial shell palettes reset on reload (#20368).
- `omarchy-upload-log` uses `command -v` (#20352 merge); game stutter from agent usage refresh (#19831).
- Serbian Latin layout handled in installer/unlock/desktop (#20818); `default/hypr/input.lua` `is_non_latin` helper.
- Intel i915 fullscreen VRR freeze, hence tearing left off (`default/hypr/looknfeel.lua`).
- Dell XPS 13 audio workarounds retired (#20466); v4l2loopback migration to `linux-omarchy-v4l2loopback` for linux-omarchy kernels (#20526).

## Improvements

- Memory: Quickshell jemalloc tuning (#20242, #20409); lazy loading of overlays/widgets (#20410); zram/swappiness tuning for 8 GiB (#20420); browser Memory Saver on 8 GiB (#20421); default browser kept running hidden, including 8 GB machines (#20910, #20928); `app-graphical.slice` MemoryMax cap on >=56 GiB hosts (#20437); `session.slice` MemoryLow and tighter oomd (#20426); THP madvise and journal cap (#20414).
- Power: NMI watchdog disabled (#20392); Wi-Fi power save on Intel AX211 (#20394); balanced profile keeps balance_performance on battery (#20384); CUPS socket-activated (#20422); battery_aware migration holds power-profiles-daemon (#20499).
- Boot/install speed: LUKS re-key (#20908), hardware setup and hybrid NVIDIA UKI builds (#20931), reflinked boot image imports instead of whole-filesystem syncfs (#20238).
- Browsers: hardware video decode/encode in Chromium family (#20376); New Tab start page default (#20971); continue-where-you-left-off default (#20942); Chromium title bar queued for next login (#20642), existing profiles switched (#20583); Chrome offer at login after update (#20385) with "Don't Switch" label.
- Bar: transparent menu bar default for new installs (#20624); `bar.background` defaults to none (#20654); clear bar starts clear (#20536), text lifted/soft mist for legibility (#20591, #20671); battery percentage alignment (#20799, #20820); tooltips on indicator icons (#19205).
- Shell: shared desktop still wallpaper cache with lock (#20543); still held over shell restart (#20786); overlays open on focused monitor (#20622); floating windows cascade from centre (#20801); focus follows mouse on floating workspaces (#20770); qmllint enforced in CI (#20549).
- Terminal: titles set to program name (#20735); mise shims ahead of system binaries in login shells/SSH (#20430); mise hook-env cache (#20395); herdr tabs named by directory (#20806).
- Btrfs fstab mounts switched to noatime and compress=zstd:1 (#20732).
- LibreOffice uses Qt6 VCL backend (#20391).
- First-run: invite to try a different theme (#20943); Passwordless/sudo indicators only while active (#20941).
- Translations updated repeatedly.

## Configuration Changes

- **Kernel sysctl drop-in**: new `etc/sysctl.d/99-omarchy-desktop.conf` sets `kernel.split_lock_mitigate=0` (ignored via `-` prefix on unsupported CPUs), `vm.stat_interval=10`, `net.ipv4.tcp_slow_start_after_idle=0`, `net.ipv4.tcp_notsent_lowat=131072`, `net.core.rmem_max`/`wmem_max=16777216`, `net.ipv4.tcp_wmem="4096 16384 16777216"`; `vm.compaction_proactiveness` deliberately left at kernel default. Omarchy path: `etc/sysctl.d/99-omarchy-desktop.conf`.
- **NMI watchdog**: new `etc/sysctl.d/99-omarchy-nmi-watchdog.conf`.
- **NVMe APST**: new `etc/udev/rules.d/60-omarchy-nvme-tuning.rules` (wake latency cap).
- **Hyprland looknfeel**: `monitorAdded` animation disabled; `misc.startup_hold_layer = "overlay:omarchy-background"` and `cursor.hide_at_startup = true` (guarded); VRR `vrr = 2`; `direct_scanout = 1`; tearing remains off. Omarchy path: `default/hypr/looknfeel.lua`.
- **Hyprland env**: `SAL_USE_VCLPLUGIN=qt6`. Omarchy path: `default/hypr/envs.lua`.
- **Hyprland input**: Serbian Latin not treated as non-Latin; `grp:alts_toggle` added for multi-layout selection with a non-Latin/Serbian layout. Omarchy path: `default/hypr/input.lua`, `default/hypr/keyboard.lua`.
- **Hyprland apps/rules**: new `default/hypr/apps/games.lua`; changes to `apps/steam.lua`, `apps/game-vibes.lua`, `apps/omarchy-shell.lua`, `autostart.lua`, `helpers.lua`; `bindings/tiling.lua` loses the Super+P binding; `config/hypr/monitors.lua` edited.
- **Mesa/NVIDIA shader cache** cap raised to 4 GiB (#20731).
- **Boot defaults**: `cpuidle.governor=teo` dropped (#20973).
- **Shell env bootstrap**: `default/bash/env-bootstrap` changed (mise shim ordering).
- **Theme**: `themes/tokyo-night/colors.toml` gains splash colors; per-theme unlock PNGs removed.
- **Migrations**: ~50 new files under `migrations/` (e.g. 1795743653 to 1795972629); two earlier removed (1787666837, 1791265613).

## Package Changes

| Action | Package | Purpose |
|--------|---------|---------|
| Removed | `sddm` | Replaced by greetd login |
| Added | `greetd` | Login screen/display manager |
| Added | `seatd` | Seat management for greeter/splash |
| Added | `sway` | Compositor for greeter |
| Added | `wlroots0.20` | wlroots dependency |
| Added | `adwaita-cursors` | Cursor theme |
| Added | `maplemono-nf-cn-basic` | China-region font |
| Removed | `udiskie` | Replaced by custom UDisks2 automounter |
| Added | `udisks2` | Automount backend |
| Removed | `dell-xps13-sidecar-amps` | Dell DX13260 workaround retired |
| Removed | `linux-firmware-cirrus-dx13260` | Dell DX13260 workaround retired |
| Added | `linux-omarchy-openrazer`, `openrazer-driver` | Razer keyboard support |
| Renamed | `v4l2loopback-dkms` -> `linux-omarchy-v4l2loopback` | On linux-omarchy kernels (migration) |
