# Omarchy v4.5.0-rc2 — Release Research

**Date researched**: 2026-12-17
**Previous version**: v4.5.0-rc1
**Commits**: 154
**Source**: Commit log fallback

---

## Summary

Release candidate focused on the Quickshell-based shell: notification keyboard control and toast actions, panel/bar motion rules (Style.duration), bar widget drag-off removal, and a reworked keybinding layout (Appearance menu, Quake console vs scratchpad split). Also adds ARM/Snapdragon hardware fixes, fingerprint enrollment guidance, i18n of more UI strings, the Osaka Jade to Jade Horse theme swap, and a large test-suite cleanup (2044 files changed, mostly tests/migrations pruning).

## Breaking Changes

- **Keybinding reshuffle**: Several default binds moved. Screenshot `SUPER + SHIFT + S` -> `SUPER + CTRL + ALT + C`; Google Maps `SUPER + SHIFT + ALT + S` -> `SUPER + SHIFT + S`; Calculator `SUPER + CTRL + Q` -> `SUPER + SHIFT + Q`; Network `SUPER + CTRL + W` -> `SUPER + CTRL + N`; Activity (btop) `SUPER + CTRL + T` -> `SUPER + SHIFT + T`; `SUPER + CTRL + W` now Background switcher and `SUPER + CTRL + T` now Theme menu. Nightlight toggle bind `SUPER + CTRL + N` removed from utilities. Custom binds colliding with these need review.
- **Notification binds changed**: `SUPER + comma` now runs `notifications.act` (dismiss, invoke, or focus newest by its buttons); `SUPER + CTRL + comma` is now keyboard control (`notifications.keyboard`); `SUPER + ALT + comma` is now dismiss-one (was invoke-last); silencing toggle moved to `SUPER + CTRL + ALT + comma`.
- **Scratchpad bind renamed to Quake console**: `SUPER + grave` / `SUPER + SHIFT + grave` now toggle/move to `special:qconsole` instead of `special:scratchpad`; scratchpad is kept as a separate workspace.
- **Notification panel, snooze and screen-sharing offer removed**: notification panel and its preferences deleted; snooze removed; notification engine options and IPC trimmed.
- **Osaka Jade theme replaced by Jade Horse**: `themes/osaka-jade` removed, `themes/jade-horse` added (new backgrounds, colors.toml, no neovim.lua/vscode.json). Theme name references need updating.
- **Package swap**: `power-profiles-daemon` replaced by `omarchy-power-profiles-daemon` (migration provided); `owe-lockfeed` removed from base packages.

## Features

- **Notification keyboard control**: `SUPER + CTRL + comma` drives notifications from the keyboard; `omarchy-notification-send` can add action buttons. Omarchy path: `default/hypr/bindings/utilities.lua`.
- **Notification actions**: Saved screenshots announce Open/Edit buttons; screen recordings show Open and Omacut buttons; Taildrop notifications stack into one deck; unnamed-sender toasts shown individually.
- **Bar widget drag-off removal**: drag a widget off the bar to remove it, with a "poof" cloud animation; bar surface kept full-size so drags survive empty workspaces.
- **Panel motion**: panels grow out of the bar, close faster and morph between each other; panels grow to fit late content; motion rules documented; buttons and bar icons give slightly under the pointer; next bar tooltip appears instantly while one is up; bar color fade on theme change in 250ms; dock motion eased and stopped when animations off.
- **Agents panel**: all coding agents and providers added to the agents panel and default agent; sections shown only for subscriptions.
- **Git identity prompt**: asked after first login, with GitHub sign-in.
- **Keybindings/menus**: Appearance is a top-level menu holding Style options; Calculator and Activity moved to apps tier; Super+Ctrl+T themes, Super+Ctrl+W backgrounds.
- **Fingerprint enrollment**: step-by-step guidance, verification of enrolled print, reasons for stopped verification; platforms can enable fingerprint reader with owner agreement.
- **Kernel**: switch default kernel from Update > Kernel; N1x settings dropped now that linux-omarchy 7.3-3 handles them in kernel.
- **Install media presets**: language, keyboard and timezone presettable. Stable and rc channels offered on aarch64.
- **China mirrors**: packages downloaded from Omarchy's China mirrors on installs in China.
- **Omarchy services**: connectivity check against ping.omacom.io; weather location/installer timezone via geo.omarchy.org; clock set from ntp.omarchy.org; network speed measured with Omarchy's own service.
- **herdr server**: started with the desktop session (`default/hypr/autostart.lua`) so panes inherit WAYLAND_DISPLAY; agents get mise shims.
- **Translations**: first-run, git setup, weather, input-method notifications, setup form, About box translated; many catalog updates.
- **Themes**: Jade Horse; ethereal gets roadster starlight background (upscaled); video wallpaper still frame on lock screen.
- **Tailscale**: machine list virtualized for huge tailnets.
- **Hermes app**: seeded where ARM rebuilds it.

## Bug Fixes

- **Clock**: stays still on every click, including right-click format cycle; clock/weather popups anchored under widgets.
- **Wallpaper sampling**: no re-sampling for transparent bar on unrelated state writes; bounded resource use.
- **shell.json**: never overwritten if unreadable.
- **Migrations**: kernel migration skipped without Limine tooling; unresolved FIDO2 migrations kept pending; power-profiles-daemon migration finishes without active session; browser chosen on 3.x kept through Quattro upgrade; non-ASCII background names no longer abort upgrade.
- **Hardware**: Lenovo Pro 9 N1x GPU memory reservation layout accepted; stale N1x SoundWire routes cleared; Snapdragon keyboards work at disk unlock prompt; hibernation resume device named by filesystem UUID.
- **Display**: panel-disabled laptop display re-enabled when external unplugged; Hyprland FALLBACK output ignored for external-monitor check; monitor layout preserved on re-enable.
- **Input layouts**: Omarchy `us` moved to front of a non-Latin layout list instead of duplicating (`default/hypr/input.lua`); Russian phonetic and Cherokee `us` variants excluded.
- **Misc**: titlebar plugin stays loaded after a floated workspace; browser launches again when configured one is gone; closing popup card no longer takes clicks; screensaver exit key no longer echoed; error reply bodies held to same deadline; system updates finish when mise downloads fail; fcitx5 unit inert when not installed; keybinding menu scan safe vs. mid-write files and load-time config reads; captive portal sign-in flow fixed (`default/hypr/apps/captive-portal.lua`); floating workspace exclusions refreshed for late personal rules; GPU libs installed before Lutris/Battle.net deps; first-run update offered only when something to update; Taildrop notification fixes; battery notification wording ("Fully charged").
- **Drive password**: resumed change confirms new slot before removing a key.

## Improvements

- Single authorization for `omarchy update` including AUR and boot check.
- Low battery warning sent as normal toast dismissed after 30 seconds; battery toggle labels "Stay Awake / Allow Sleep".
- Background intro frame poll stops when nothing covered.
- Gum help lines hidden in git setup flow.
- Test suite overhaul: migration tests, source-text tests, live-desktop pixel tests removed; duplicate tests merged; fixed sleeps replaced with readiness signals; shared QML harnesses; shell tests pass from symlinked checkout/agent session/packaged install; tests fail on animation durations outside Style.duration.
- Drop `[aur]` from Apple Silicon pacman template.

## Configuration Changes

- **Hyprland bindings**: see Breaking Changes. Omarchy path: `default/hypr/bindings/{applications,tiling,utilities}.lua`.
- **Workspace modes / qconsole**: Quake console and scratchpad kept separate; console split carried through centered panel. Omarchy path: `default/hypr/qconsole.lua`, `default/hypr/workspace-modes.lua`, `default/hypr/helpers.lua`.
- **Input layout handling**: Omarchy path: `default/hypr/input.lua`.
- **Autostart**: `herdr server` launched via `o.launch`. Omarchy path: `default/hypr/autostart.lua`.
- **No-animations toggle**: Omarchy path: `default/hypr/toggles/no-animations.lua`.
- **Weather hook sample**: Omarchy path: `config/omarchy/hooks/post-boot.d/weather.sample`.
- **New migrations**: `migrations/1791554699.sh`, `1792504295.sh`, `1792507034.sh`, `1792634594.sh`, `1792648436.sh`, `1792965062.sh`, `1793069744.sh`; edits to `1787494718.sh`, `1789325478.sh`.

## Package Changes

| Action | Package | Purpose |
|--------|---------|---------|
| Added | `omarchy-power-profiles-daemon` | Working power profiles on ARM laptops (stock lacks cppc_cpufreq driver) |
| Removed | `power-profiles-daemon` | Replaced by omarchy fork |
| Removed | `owe-lockfeed` | Dropped from `install/omarchy-base.packages` |
