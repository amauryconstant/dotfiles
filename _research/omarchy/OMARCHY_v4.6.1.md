# Omarchy v4.6.1 — Release Research

**Date researched**: 2026-12-17
**Previous version**: v4.6.0-rc2
**Commits**: 148
**Source**: Commit log fallback

---

## Summary

Stabilization release folding in 4.6.0 rc3/final backports from the quattro branch. Main themes: opt-in UEFI Secure Boot and systemd-boot switching (Limine to systemd-boot migration, trial-entry/BootOrder recovery, Windows dual boot on XBOOTLDR), a large batch of hardware quirks (T2 Mac, Snapdragon X2, ASUS, HP, Surface, AMD GFX6-8), and desktop polish (glassy dock, agent notifications, Epic Games Launcher, lid handling). Diff stat v4.6.0-rc2..v4.6.1: 1167 files changed (many are theme preview PNGs and translations); 14 new migrations in the range 1796291500 to 1796627673.

## Breaking Changes

- **Hyprland VRR disabled by default**: VRR no longer enabled by default (#21178); the former "fullscreen-only VRR" comment/setting was removed from the default Hyprland config. Users relying on VRR must set it themselves.
- **Lid switch bindings changed**: `switch:off:*` lid binds now call `omarchy-system-lid-open` instead of `omarchy-hyprland-monitor-clamshell`; new `omarchy-system-lid-close` bound for `gpio-keys` on device-tree laptops. Custom lid binds referencing the old command need review.
- **LibreOffice Qt6 VCL backend reverted**: `SAL_USE_VCLPLUGIN=qt6` env removed from default Hyprland envs (#21208).
- **Steam idle inhibit rules restructured**: `idle_inhibit = "fullscreen"` removed from `steam_app_*` and `steam-game` tag rules; now applied via a `game` tag, with `steam_proton` windows tagged `game` (#21283).

## Features

- **Secure Boot (opt-in)**: Type 1 publishing in `omarchy-boot-sync` (#21201), kernel switches inserted before `--` (#21252), `omarchy-boot-secure` package/command added, docs/manual updated (#21231), reboot to UEFI settings when Secure Boot is off in User Mode (#22344), Secure Boot note for Epic Games install (#22392).
- **Update > Secure Bootloader**: moves a Limine machine to systemd-boot (#21127); recovery gaps closed (#21140); boot loader switch no longer loops on reboots (#21663).
- **Windows dual boot on systemd-boot**: Omarchy images on an XBOOTLDR partition (#21250).
- **Auto Dock**: glassy shelf shown only once the workspace has a window (#21145); dock glassy by default, configured like the bar background (#21224); optional blurred backdrop replaces mist (#21098).
- **Epic Games Launcher**: offered under Steam (#21194), real logo in menus (#21209), minimize-to-tray disabled by default (#21212), menu rows named "Epic Games" (#21217).
- **Agent notifications**: consistent "ready again", title/description, agent logos (#21128); notification click focuses the sender's raised window (#21125); Cursor editor renamed "Grok Build" with Grok mark (#21307).
- **Game Vibes Studio**: scales to larger game libraries with live agent visibility (#21083); blank slate with no models (#21198); resumed sessions keep original cwd (#21067); `omarchy-make-game` skill persists in-progress state (#21082).
- **Proton games**: games launched outside Steam are tagged and kept from idling (#21283).
- **Lid open**: wakes display and lock screen (#21163); lid close/open bound on device-tree laptops' gpio-keys switch (#19313).
- **Command completion**: completes a command's arguments beside its subcommands, and alias routes (#17714).
- **Apple Silicon**: packages taken from Omarchy instead of Asahi ALARM (#19261); GPU support enabled in btop (#21186).
- **Xbox drivers**: xpadneo Bluetooth controller support (#21648).
- **cliamp**: plays Omarchy welcome tune the first time it opens (#20983).
- **Claude extension**: installed on Claude sign-in without a password (#20984).
- **Papercraft and Arcade icons**: added for default/optional apps, local models and desktop AI apps (#21094, #21092).
- **Hardware support**: HP OmniBook Ultra 14 speakers/mics (#21328); ASUS ProArt P16 (N1x) speaker amp tuning (#16663) and USB4 dock room (#16667); N1x GPU PCI ID 10de:2e03 (#16354); Surface Pro 11 OLED Panel Self Refresh (#20477).

## Bug Fixes

- **Boot/UEFI**: drop dangling BootOrder entries (#22162); keep trial entry in BootOrder and finalize on stale BootCurrent (#21261, #21188); fix stale loader.conf default after kernel downgrade (#21087); require GPT in `omarchy-boot-switch` (#22225); fix boot-sync signing with ukify 262 (#21084); guard Btrfs fstab migration against empty writes (#22158).
- **NVIDIA**: clean leftover unowned DKMS modules in migration 1796247972 (#22145); keep locally patched nvidia-open-dkms when lockdown is off (#21751); skip NVIDIA DRM devices in `omarchy-splash-hold` (#21280); prebuilt `linux-omarchy-nvidia-580xx` modules (#21228); Surface Laptop Ultra NVIDIA stack kept off without carveout memmap (#15888).
- **AMD**: linear buffers offered on GFX6-8 to stop Chromium crashes (#21834); GPU memory cap raised only where no discrete AMD card shares it (#22049); OpenRazer matched to kernel by dependency (#21132).
- **Splash**: stop at once on fresh installs (#21114); empty ICU data library in initramfs (#21144); strip symbol table from ICU stub (#22042); faster initramfs builds (#21190); background rebuild of pre-built initramfs after first boot (#21210); wait for a connected native display before leaving firmware splash (#21279); KEYMAP-only console gets XKB layout while hooks wait on .pacnew (#21290).
- **Hardware quirks**: Zenbook A16 NVMe held at PCIe Gen3 (#22132); Adreno X2 AQE microcode in Snapdragon X2 initramfs (#21429); Snapdragon camera sensors bind before WirePlumber (#21271); HP OmniBook 3 16-ct0 disk unlock prompt (#22129); HP OmniBook 5 14-he0 USB/PCIe wakeup (#21582); Vivobook S 14 S3407QA own device tree (#21989); MacBookPro16,1 early apple-gmux/i915 with force_igd (#20856, #21199); T2 Mac fan curve linear 55-80 C (#22208), quieter under bursty loads (#21316), T2 repo migration fix (#21281).
- **Updates**: `omarchy update` finishes when an AUR package fails (#18279, #21010); sudo re-authentication when update authorization expires (#21879); wkd-sync paused during updates and stray pubring.kbx repaired (#21719); keep installed AUR Grok Build during CLI migration (#21036).
- **Desktop**: World Clock crash/avatar hiding (#21000); terminals survive child OOM cap (#21315); fullscreen windows no longer all scanned out directly (#21211); weather units accurate when wttr.in unavailable (#21397); media skip OSD follows player through quick skips and waits for play (#21837, #21832); clock resync on network up (#15019); theme previews captured at desktop scale (#22648); jq silenced in theme set without Hyprland signature (#21965).
- **Misc**: SDDM autologin configs carried over to greetd (#21746); Dropbox/Tailscale removal commands made executable (#21859); Steam quit before removal (#21309); drive mount retried until UDisks2 allows (#21151); T3 Code downloads retried on GitHub 618 (#21032); `omarchy-agent-resume` keeps KillMode=process and waits for network (#21296); agent dispatchers kept out of package tree (#21109); rollcall counts audio behind PipeWire DSP filter (#22081); browser restarted after 1Password install (#20979); Herdr install/toasts keep active icon set (#21101).

## Improvements

- **UI polish**: menu icons centred by ink (#21214); titlebar buttons faceless (#21091); unframed Activity Monitor/Foot titlebar icons (#21081, #21079); agents panel delete button ringed X and keyboard-selectable (#21078, #21191); agents icon lit only when a plan's own window nearly out (#20987); muted MV7+ icon foreground (#21069); bar mist for speckle behind widgets (#21089); snapshot menu readability (#21207).
- **Cursor hiding**: default Hyprland config sets `cursor.inactive_timeout` to 2 s while typing (restored afterwards if it was 0).
- **Antigravity CLI**: alternate-screen rendering enabled by default (#21095).
- **Local models**: host `ram_gib` checked against free RAM for discrete-GPU offers (#21126).
- **Review tooling**: flags blocking Hyprland startup commands (#21184) and migrations that can wait forever (#21133); running checks gathered under `omarchy-runs-*` (#20985); Greptile can read installer/package repos (#21048).
- **Docs/copy**: encryption wording (#21029, #21096, #21104); Mac manual points to omarchy.org (#21033); Urdu hint (#21097); many translation updates.
- **Tests**: boot backend isolated in snapshot/factory-reset tests (#21992); mock `sudo -n` fix (#21985); state lock in thumbnail counter tests (#21711).

## Configuration Changes

- **Hyprland lid binds**: `omarchy-hyprland-monitor-clamshell` replaced by `omarchy-system-lid-open` for Lid Switch, Apple SMC, and cros_ec_buttons; new `switch:on/off:gpio-keys` binds to `omarchy-system-lid-close`/`-open`. Omarchy path: `default/hypr/` (bindings).
- **Hyprland window rules**: `steam_proton` tagged `game`; `{ tag = "game" }` gets `idle_inhibit = "fullscreen"`; old `steam_app_*` and `steam-game` idle rules removed. Omarchy path: `default/hypr/`.
- **Hyprland env**: `SAL_USE_VCLPLUGIN=qt6` removed. Omarchy path: `default/hypr/`.
- **Hyprland monitors**: default VRR removed.
- **Migrations**: 14 new files under `migrations/` (1796291500 through 1796627673), covering NVIDIA DKMS cleanup, T2 repo, systemd-boot switch, Btrfs fstab guard, Grok Build.

## Package Changes

| Action | Package | Purpose |
|--------|---------|---------|
| Added | `omarchy-boot-secure` | Opt-in Secure Boot tooling |
| Added | `amdsmi` | AMD GPU monitoring |
| Added | `rocminfo` | ROCm GPU info |
| Added | `rocm-smi-lib` | ROCm SMI library |
| Added | `linux-omarchy-nvidia-580xx` | Prebuilt NVIDIA 580xx modules |
| Added | `linux-omarchy-xpadneo`, `xpadneo` | Xbox controllers over Bluetooth |
