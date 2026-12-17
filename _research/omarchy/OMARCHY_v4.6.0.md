# Omarchy v4.6.0 — Release Research

**Date researched**: 2026-12-17
**Previous version**: v4.5.0-rc3
**Commits**: 1472
**Source**: Commit log fallback

---

## Summary

v4.6.0 is a very large release (1472 commits, spanning the 4.6.0 rc cycle). Main themes: the Quickshell-based shell grows (agents panel rework, local models, dock, titlebars, display/power/camera/mic panels, region/edition settings); the boot stack is replaced (Plymouth becomes the Omarchy boot splash, SDDM becomes greetd's login screen, systemd-boot with snapshot boot plus opt-in Secure Boot, migration path from Limine); and defaults shift (Google Chrome default browser, Files replaces Nautilus, Plain default editor, Omaview replaces imv/mpv, Papers replaces Evince, Adwaita icons replace Yaru). Extensive hardware enablement (Snapdragon X laptops, Surface, ASUS Zenbook, HP, Dell XPS, Apple Silicon/T2 packages) and broad performance, memory and power tuning also land.

Note: derived from the commit log only; git diff enrichment was not performed, so file paths are mostly unknown.

## Breaking Changes

- **Bootloader moves to systemd-boot**: "Boot through systemd-boot, with snapshot boot and restore" (#19667); Update > Secure Bootloader moves a Limine machine to systemd-boot (#21127); recovery gaps closed (#21140); pre-switch snapshots deleted when the move finishes (#20386). Limine-specific boot tooling is superseded. A boot-loop on the switch is fixed in the final commit (#21674). Action: existing Limine installs migrate via a migration or the Update menu; custom Limine config no longer applies after the move.
- **Plymouth replaced by Omarchy boot splash; SDDM replaced by greetd login screen** (#20404). Plymouth/SDDM customizations no longer apply. The splash also supports systemd-boot (#20746), simpledrm and initramfs-embedded rendering.
- **Ordinary sudo**: "Use ordinary sudo: one password for ten minutes, plain update scripts" (#17000); sudo first-time lecture disabled (#20531).
- **Default apps replaced**: Nautilus replaced by Files (removed on existing machines; xdg-user-dirs and Papers kept/reinstalled); Evince replaced by Papers (#18200); imv and mpv replaced by Omaview (#19034); Yaru icon theme dropped, all themes get Adwaita icons; Moonlight no longer shipped to new installs (offered under Install > Gaming); Direct Boot removed (#19416); ghui removed (#20155); Reset Computer moved to Remove > Factory Reset (#19417); Agent removed from the Omarchy menu (#19785) and moved to Setup > Agent; `omarchy agent --local` dropped (#19794).
- **Default browser/editor changes**: Google Chrome default browser for new installs; Plain default editor; Chromium users offered a switch to Chrome after update (#20115, #20385); Chromium-family browsers moved to the system title bar (existing profiles switched, #20583).
- **Coding agents and CLI tools installed as packages instead of mise tools** (#19917); Pi shipped as a package (#19736); agent launchers for uninstalled agents removed on upgrade (#20432).
- **Hyprland default and keybinding changes**: VRR disabled by default (#21178); allow_tearing disabled (#20932); Super + P pseudo hotkey removed (#20771); Super + Shift + A restored for ChatGPT with agents on Super + Shift + Ctrl + A (#19923); Quake console bound to physical key code:49 (#17708); dictation toggle Alt + Space, push-to-talk Right Alt (#17188); agents panel on Super + Ctrl + X; fullscreen windows no longer always scanned out directly (#21211). Personal binds on these keys may conflict.
- **Boot defaults**: cpuidle.governor=teo dropped from boot defaults (#20973) after being enabled in #20730.
- **Package sources**: Apple Silicon packages now come from Omarchy instead of Asahi ALARM (#19261); T2 Mac packages from the Omarchy repository (#19168).
- **CLI reorganization**: hardware controls moved into `omarchy device` (#19229); help and examples point at `omarchy-debug` rather than `omarchy debug` (#19097).
- **Region model**: regions pick launchers, web app hotkeys and default theme (#19657); China hides AI harnesses/apps/services it cannot use (#19676).

## Features

### Boot, login and security
- **systemd-boot with snapshot boot/restore**: includes pre-built initramfs storage (#20196), dual-boot Windows with Omarchy images on XBOOTLDR (#21250), trial entry handling in BootOrder (#21261, #21188), loader.conf default fix after kernel changes (#21087).
- **Opt-in UEFI Secure Boot**: Type 1 publishing in `omarchy-boot-sync` (#21201), kernel switch insertion before `--` (#21252), docs (#21231), ukify 262 signing fix (#21084). Secure Boot and Xbox drivers backported from quattro (#21648).
- **Omarchy boot splash**: wordmark shading, HiDPI scale on simpledrm, trackpad and Tab/Shift+Tab in initramfs, `omarchy-splash-hold`, background initramfs rebuild after first boot (#21210), faster initramfs builds (#21190), Tokyo Night colors matched.
- **greetd login screen** with passwordless login: Setup > Security > Passwordless Login (#20406); login and disk passwords changed together under Update > Password (#19770); keyfile unlock of encrypted drives (#20457).
- **Full-screen fingerprint setup panel** (#20337); FocalTech match-on-chip readers detected (#11387).
- **Setup > Region** (Language, Formats, Timezone, #19358); Setup > Region > Edition switches China/global (#20924); China mirrors for ARM packages and language package managers (#20936, #19683); AliDNS and DingTalk offered in China.

### Shell, agents and apps
- **Agents panel rework** (#19693): subscriptions, pay-as-you-go, local models; local models managed in-panel, local models panel removed (#19829); recommended pill, download bars, tailnet model sharing/pairing, 30-day spend, vendor marks for local models; agent notifications with logos (#21128).
- **Local models**: curated recipe catalog (#17267), app-models.slice isolation (#20095), launchers per model, Fantasi for image/video/music models, OpenCode 2 and Qwen Code support, NVIDIA container toolkit.
- **`omarchy rollcall`**: read-only hardware check run on the machine (#20107). `omarchy agent resume` one-shot for next login (#20454); `omarchy-agent-resume` waits for network (#21296).
- **Game Vibes Studio**: live-reloading Studio app (#20810), three.js bundled, game install from a git repo, larger libraries.
- **Dock**: glassy by default (#21224), Auto Dock (#21145), visibility configurable (#20572), `omarchy refresh dock` (#20782), smaller apps button, pinned apps defaults, hidden on tiling-by-default desktops.
- **Floating titlebars everywhere** (#20529) with app icons, tile button (#20778), Omarchy icon; hyprbars app icon option skipped for older plugin; Chromium system title bar integration.
- **Window/layout**: cycle workspace layout tiling/floating/scrolling (#20769, display key #17262); floating windows cascade from centre; Proton games floated and tagged; Steam main window tiled.
- **Bar/panels**: battery history and sleep drain in power panel (#20881, #20379); camera tuning panel with relay daemon (#20304, `omarchy-camera` CLI); Shure MV7+ DSP panel and `omarchy audio mv7plus` CLI; display panel (layout map, rotation, refresh rates, Extend/Mirror, per-monitor scale); tooltips on bar indicator icons; transparent menu bar default for new installs (#20624).
- **CLI**: `omarchy network wifi/ethernet` (#20331), `omarchy bluetooth` (#20332), `omarchy device`, `omarchy keyboard toprow` (#17258).
- **Apps**: Omaview, Files, Papers, Plain, Fantasi, Checkmate, Cards, Flowtunes installed by default; Ladybird browser option; Netflix and Spotify web apps default; Notion, WeChat, Antigravity Desktop, Amp Desktop, Herdr desktop, Epic Games Launcher (under Steam, #21194) added to Install menus; Hex dictation backend; Activity Monitor launcher for btop; app icons as a pickable icon set (#18879) with Papercraft and Arcade sets.
- **GitHub sign-in** from Setup > Git with prefilled token page (#20768).
- **Auto-mounting**: Python udiskie replaced with a lightweight UDisks2 automounter (#20412).
- **Native Wayland screensaver** replaces terminal screensaver; background intros; theme loops/intros/backgrounds shipped as separate packages.
- **Anduril BlueChip theme** offered only on that machine (#20439); welcome tune on first cliamp open (#20983); lock screen shake on wrong password (#20682).
- **Plugin system**: add plugins without reloading running ones (#18198).

### Hardware enablement
- Snapdragon X1/X2/8cx/7c: many device trees, disk unlock prompts, firmware packages, hibernation and DSP/Wi-Fi handling, power tuning. Surface Pro 11 (LCD and OLED), Surface Laptop 7/8, ASUS Zenbook 14 (UX3480QA) and A16 (UX3607OA), Dell XPS 13/16 audio, HP OmniBook 3/X 14/Ultra 14, HP ZBook Ultra G3a, Acer Aspire 16 AI, Lenovo Yoga Slim 7x/IdeaPad Slim 5x, Samsung Galaxy Book2 Go/Book4 Edge, Flower Sakura, Razer keyboard theming, Raspberry Pi 4 (CMA, Bluetooth firmware, DDC).
- Task guides for agents: `agents/skills/audio-tuning.md` speaker tuning, Snapdragon power/sleep tuning.

## Bug Fixes

- **Boot loader switch loop** on reboot stopped (#21674); boot freeze after correct disk password (#20909); boot splash fixes (3s seatd stall, simpledrm handoff).
- **Weather**: units kept when wttr.in unavailable (#21397); Open-Meteo User-Agent to avoid 403 (#19133); coordinates off the globe refused.
- **OOM**: terminals kept alive when a child hits the OOM cap (#21315); clear OOM notifications.
- **World Clock crash** and update finishing when an AUR package fails (#21010, #18279).
- **Steam**: quit before removal (#21309); Proton games tagged and kept from idling (#21283).
- **Folio/Nautilus update conflict** avoided; Nautilus dependents keep update going.
- **Clipboard**: Wayland selection persists when source closes (#20762); restore decided by history (#20907); atomic reads.
- **Networking**: Wi-Fi connect nmcli autoconnect prompt, NSS lookup fallback after systemd-resolved, hardware-blocked Wi-Fi recovery reports failure, NetworkManager Limited state wait.
- **Security hardening sweep**: launchers, protocol handlers, temp files, lock files, plugin manifest scan, i18n-sync collect, refresh-config path traversal (#19965, #19962, #19961, #19960, #10413).
- **CUPS**: cups-browsed migration fixes; Ghostscript installed so driverless printers print (#18472).
- **Lock/idle**: lid-open wakes display and lock (#21163); org.freedesktop.ScreenSaver owned by idle service; no sleep/lid lock when passwordless login active.
- **Misc**: Epic Games Launcher minimize-to-tray disabled; LibreOffice Qt6 VCL backend reverted (#21208); GTK4 GL renderer forced on NVIDIA (#9814); T2 repo migration for providers (#21281); Hyprland reload skipped during theme refresh after upgrades; gvfs FUSE gateway restored after resume; HDR displays kept in SDR on fullscreen.

## Improvements

- **Performance/memory tuning**: kernel VM, split-lock, THP (madvise), network defaults (#20729, #20414); zram capped 8 GiB lzo-rle with lower swappiness (#20033, #20420); Mesa/NVIDIA shader cache caps 4 GiB; session.slice MemoryLow, swap avoidance, CPU weight; app-graphical.slice MemoryMax on >=56 GiB hosts; journal size cap; jemalloc tuning for Quickshell; CUPS socket-activated; browser kept running hidden; Memory Saver policy on 8 GiB; Btrfs fstab noatime and compress=zstd:1 (#20732).
- **Power**: NMI watchdog disabled; Intel HWP dynamic boost; intel-lpmd on Meteor/Arrow/Wildcat Lake; Wi-Fi power save on AX211; Panel Self Refresh on several laptops; nvidia-powerd Dynamic Boost; Hyprland low-latency fullscreen options.
- **Startup/CLI speed**: large series of fork reductions across bash startup, hotkeys, theme switcher, hardware setup, install, shutdown/reboot, test suite sharding.
- **Gaming**: ntsync autoload (#20585), controller udev rules, hybrid-GPU lib32 drivers, NVIDIA 32-bit libs with launchers.
- **Chromium family**: hardware video decode/encode enabled; New Tab page default; continue where left off in Chrome.
- **Notifications**: silenced on fullscreen display, consistent agent notifications, click focuses sender window.
- **Translations** updated continuously; installer and update messages translated; Serbian Latin kept native; install font chosen by language (Maple Mono NF CN for China).
- **Docs/skills**: manual updated (encryption always on, Secure Boot, Mac support chapter for Apple Silicon); creation skills split into omarchy-make-theme/plugin/app/game and omarchy-contribute.
- **CI**: qmllint enforced on shell QML; tests run on a real Omarchy install per PR; sharded runners.

## Configuration Changes

- **Hyprland defaults**: `allow_tearing` off, VRR off, system bell muted, support/donation popups off (also on login screen), animations returned to earlier feel (window open 410ms), animations disabled on CPU rendering, default touchpad gestures, Quake console on code:49, Alt + Shift + Tab backwards window cycle.
- **Bar/menu**: missing `bar.background` now defaults to none (transparent, #20654); new installs get transparent menu bar; dock glassy default set like bar background; menu bar lists Dock; Setup menu reorganized (Agent, Keyboard, Region, Git, Security).
- **Git credentials** pointed at the packaged gh (#20152); repair of credentials left on retired gh shim (#20362).
- **Shell**: mise shims placed ahead of system binaries in login shells and SSH commands (#20430); `workers=0` removed from foot.ini (#20130); remaining shell hotkeys moved to Hyprland global shortcuts (#19879).
- **Boot**: systemd-boot/XBOOTLDR layout, loader.conf, UKI built with ukify, `omarchy-boot-sync`, zstd initramfs on ARM, `20-mount-events.conf` bundled in systemd initramfs.
- **MIME/defaults**: default editor syncs XDG MIME defaults (`mimeapps.list`); Plain default editor; Chrome flags seeded from `/etc/skel` as Chromium's are.
- **Theming**: qtengine used for Qt theming (#18325); GTK moves off Yaru to Adwaita.
- **systemd**: ufw.service ordered before network-pre.target (#19889); graphical login no longer blocks on network.target (#19888); omarchy-shutdown-ramfs.timer deferred (#19957); clock resync units shipped from the settings package; omarchy-power-profiles-daemon with battery_aware migration.

## Package Changes

| Action | Package | Purpose |
|--------|---------|---------|
| Added | `linux-omarchy-nvidia-580xx` (prebuilt modules); prebuilt NVIDIA modules on linux-omarchy | Faster NVIDIA setup |
| Added | `linux-omarchy-v4l2loopback` (replaces `v4l2loopback-dkms` on linux-omarchy) | Prebuilt camera loopback |
| Added | `omarchy-themes-intros`, `omarchy-themes-loops`, `omarchy-themes-backgrounds` | Theme assets split into own packages |
| Added | `systemd-stub-omarchy` | Snapdragon UKI header holding all device trees |
| Added | Pi, coding agent CLIs as packages | Replace mise-installed tools |
| Added | Files, Papers, Plain, Omaview, Fantasi, Checkmate, Cards, Flowtunes, Omawrite | New default apps |
| Added | `cmake` | Build Omarchy apps (replaces qmake) |
| Added | `xdg-user-dirs`, `ghostscript`, `podman`, `crun` | Kept/reinstated or made base packages |
| Added | `pipewire-jack`, `gst-plugin-pipewire` (ARM), `ath12k-board-fallback`, asus-zenbook-a16-support, anduril-bluechip-support, Surface Laptop 7 15" support | Hardware support |
| Added | NVIDIA container toolkit | Local model setup on NVIDIA machines |
| Added | Google Chrome, Ladybird, Notion, WeChat, Antigravity Desktop, Amp Desktop, Herdr desktop, Epic Games Launcher | Install menus / defaults |
| Removed | `nautilus` (its own packages only) | Replaced by Files |
| Removed | `evince`, `imv`, `mpv` | Replaced by Papers / Omaview |
| Removed | Yaru icon theme | Adwaita icons |
| Removed | Python `udiskie` | Lightweight UDisks2 automounter |
| Removed | `ghui`, Tuxedo DKMS backlight driver, iA Writer fonts, .NET 9 runtime, SDDM, Plymouth | Retired/replaced |
| Removed | Moonlight (from default installs) | Offered under Install > Gaming |
| Renamed | aarch64 kernel to `linux-omarchy`; Arm hardware packages | Packaging cleanup |
| Changed | Noto CJK fonts as variable builds; Apple Silicon and T2 packages from Omarchy repo | Packaging sources |
