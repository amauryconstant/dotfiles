# Omarchy v4.5.0-rc3 — Release Research

**Date researched**: 2026-12-17
**Previous version**: v4.5.0-rc2
**Commits**: 28
**Source**: Commit log fallback

---

## Summary

Release candidate focused on a sudo model change (ordinary sudo with a 10-minute timestamp instead of the custom sudo wrapper), monitor scaling and HDR handling, and bar/clock robustness. Also adds Apple Silicon fixes (shell setup, rc channel) and assorted installer, locale and toast fixes.

## Breaking Changes

- **Ordinary sudo replaces the update sudo wrapper**: `default/omarchy/sudo-no-update/sudo` is deleted and `etc/sudoers.d/omarchy-sudo-timeout` (`Defaults timestamp_timeout=10`) is added. One password prompt is valid for ten minutes; update scripts (`omarchy-update`, `omarchy-channel-set`, `omarchy-refresh-pacman`, `omarchy-update-stay-awake`, `omarchy-update-aur-pkgs`, `omarchy-remove-dev-env`, `omarchy-security-functions`) were simplified. Several sudo-boundary tests were removed. Action required: any local reliance on the removed wrapper or its sudo-boundary behavior no longer applies.

## Features

- **Omarchy shell setup on Apple Silicon**: Migration copies `default/bashrc` to `~/.bashrc` when the existing one does not source `default/bash/rc` (symlinked or already-Omarchy bashrcs are left alone). Previous file is backed up to a unique `~/.bashrc.bak.XXXXXX`. Omarchy path: `migrations/1793315076.sh`.
- **rc channel on Apple Silicon**: Adds `default/pacman/aarch64-apple/pacman-rc.conf` and `mirrorlist-rc`; `pacman-edge.conf` adjusted.
- **Per-monitor scaling persistence**: Monitor scaling is saved per monitor. Omarchy path: `bin/omarchy-hyprland-monitor-scaling`.
- **GDK_SCALE from lowest monitor scale**: Same script.
- **Toast buttons**: yt-dlp download toast offers Open and Cut buttons; screen recording toast's Omacut button is labeled "Cut" (new i18n keys in `default/i18n/*/cli.json`). Omarchy path: `bin/omarchy-capture-screenrecording`, `bin/omarchy-chromium-ytdlp-host`.
- **Omasnap scroll capture**: Can see the screen behind its overlay. Omarchy path: `default/hypr/apps/screenshot-selection.lua`.
- **Installer timezone picker**: Always searchable by typing. Omarchy path: `install/provisioning/setup-form.sh`.
- **WallClock plugin**: New clock component scheduling ticks. Omarchy path: `shell/plugins/panels/clock/WallClock.qml`.

## Bug Fixes

- **Clock DST flood**: Clock ticks scheduled from epoch time so the DST fold cannot flood the log (#16684). Omarchy path: `shell/plugins/panels/clock/`.
- **Locale generation**: Adds only the chosen locale rather than rebuilding all (#16414). Omarchy path: `bin/omarchy-locale-generate`.
- **Factory reset**: Preserves GUM environment records during elevation (#13316). Omarchy path: `bin/omarchy-system-factory-reset`.
- **sshd**: Started and port opened only once a key is authorized (#14667). Omarchy path: `bin/omarchy-setup-security-sshd`.
- **omarchy-bar put**: Carried past a timing-out shell (#13468). Omarchy path: `bin/omarchy-bar`.
- **X11 root cursor**: Restored on desktop reveal to avoid transparent cursor over XWayland apps (#14561, #14580). Omarchy path: `default/hypr/startup-cursor.lua`.
- **AUR builds**: mise's GOROOT kept out of AUR package builds (#16388). Omarchy path: `bin/omarchy-update-aur-pkgs`.
- **mise shims**: Built without network lookups (#16174). Omarchy path: `install/user/mise.sh`.
- **Tray icons**: Aligned with bar widget icons (#16089). Omarchy path: `shell/plugins/bar/widgets/Tray.qml`.
- **Monitor removal**: Workspaces reconciled after the removed monitor's teardown, not inside it (#16750). Omarchy path: `default/hypr/monitor-workspaces.lua`.
- **HDR fullscreen**: HDR displays stay in SDR when a window goes fullscreen (#17157).
- **T3 Code**: Mount file created before the mounter runs (#16962). Omarchy path: `bin/omarchy-install-ai-t3-code`.
- **Hidden bar**: No longer catches clicks over fullscreen windows; tests which windows take the bar's input. Omarchy path: `shell/plugins/bar/Bar.qml`, `BarModel.js`.
- **Bar widget entries**: Restored on enable when a `plugins[]` record lingers (#12540). Omarchy path: `shell/services/PluginRegistry.qml`.
- **OWE intro errors**: Kept out of the terminal after a theme switch. Omarchy path: `bin/omarchy-theme-set`.
- **OS Age**: Counted from install, not root image build (#16828, #16850). Omarchy path: `etc/fastfetch/config.jsonc`.
- **bashrc.bak**: Earlier `~/.bashrc.bak` preserved by the Apple Silicon migration.

## Improvements

- **Hyprland support popup disabled** (#17153).
- Docs updated for the sudo change: `docs/passwordless-sudo.md`, `docs/update-process.md`.

## Configuration Changes

- **Hyprland env**: `no_donation_nag = true` added. Omarchy path: `default/hypr/envs.lua`.
- **Hyprland render**: `render = { cm_auto_hdr = 0 }` added. Omarchy path: `default/hypr/looknfeel.lua`.
- **Sudoers**: `Defaults timestamp_timeout=10`. Omarchy path: `etc/sudoers.d/omarchy-sudo-timeout`.
- **GDK_SCALE**: Derived from lowest monitor scale. Omarchy path: `bin/omarchy-hyprland-monitor-scaling`.

## Package Changes

| Action | Package | Purpose |
|--------|---------|---------|
| Added | `xorg-xsetroot` | Restore X11 root cursor (migration `1793512402.sh`; in `install/omarchy-base.packages`) |
