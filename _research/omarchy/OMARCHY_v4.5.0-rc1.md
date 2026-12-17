# Omarchy v4.5.0-rc1 — Release Research

**Date researched**: 2026-12-17
**Previous version**: v4.5.0 (as supplied; chronologically v4.5.0 is the later final release, the prior stable tag is v4.0.6)
**Commits**: 0 (supplied count; `git rev-list v4.5.0..v4.5.0-rc1` = 0)
**Source**: Commit log fallback (empty `## Commit Summary`, no GitHub release notes)

---

## Summary

v4.5.0-rc1 is a pre-release tag (tip: merge of PR #15932 "notifications-omapager", 2026-10-20) and is an ancestor of the final v4.5.0. It contains no commits beyond v4.5.0; the reverse range `v4.5.0-rc1..v4.5.0` holds 284 commits (mostly fixes, docs, translations, test fixes, backports), after rc2 and rc3. Content of rc1 is the 4.x `quattro` line snapshot (about 1118 commits since the nearest ancestor tag v4.0.0, 4458 files changed). The full feature/breaking-change set is documented in `OMARCHY_v4.5.0.md`; this document records only what is specific to rc1.

## Breaking Changes

- **Notification engine replaced in place, without a migration**: the notification engine is swapped for the built-in shell engine in rc1 ("Replace the notification engine in place, without a migration"). Inline reply and the KDE Connect helper are removed; KDE Connect is treated as an ordinary notification sender. Notification history is kept in the shell. Action required: anything depending on the previous notification engine/plugin is affected.

## Features

- **Notification engine in shell**: sender images loaded directly, icons resolved in the shell with desktop-entry hint fallback, saved notifications fit a store size limit, queued store writes merged so bursts cannot drop closes, updated notifications get a fresh countdown and reload their picture, snooze day offset and counts formatted per language, panel opens from bell when only sources are snoozed.
- **Site icons never fetched for notifications**: fetching removed, leftover cached site icons cleared (no migration).
- **Brave Origin Copy URL migration rerun**: renumbered after quattro's migrations (PR #10308).
- **T3 Code**: app installed during updates without prompt or launch; package dropped only once the app is themed; custom `T3CODE_HOME` counted in migration (PR #14178).
- **TUI touchpad scrolling** (PR #15972); **battery media marquee** (PR #15220).
- **Menu**: 1Password service removal pairing dropped (PR #15526).

## Bug Fixes

- **Neovim migration regression** for omarchy-nvim (PR #15141).
- **Calculator bindings gated** (PR #7716).
- **Factory reset on shared ESP**: `OMARCHY_PATH` exported so the prompt shows under sudo (#16032).
- **Input method test** composes on a UK install (#16031).

## Package Changes

Package-list delta between v4.0.6 and v4.5.0-rc1 (`install/omarchy-base.packages`, `install/omarchy-other.packages`); not specific to rc1 alone.

| Action | Package | Purpose |
|--------|---------|---------|
| Added | `omasnap`, `owe`, `owe-lockfeed` | screenshots; video backgrounds and lock-screen frames |
| Added | `omarchy-hyprland-titlebars` | Hyprland titlebars |
| Added | `superwhisper-bin`, `monologue` | dictation |
| Added | `fcitx5-chewing`, `fcitx5-chinese-addons`, `fcitx5-hangul`, `fcitx5-mozc`, `fcitx5-table-extra` | input methods |
| Added | `qt6-base`, `qt6-declarative`, `qt6-multimedia`, `qt6-svg`, `qt6-wayland` | Quickshell/Qt6 runtime |
| Added | `base-devel`, `ffmpeg`, `disktree-bin`, `gliff`, `hype`, `vi`, `pipewire-libcamera` | base tools, camera support |
| Added | `dell-xps13-sidecar-amps`, `asus-proart-p14-speaker-firmware` | hardware support |
| Removed | `kdenlive`, `obs-studio`, `xournalpp`, `lazydocker`, `dua-cli`, `tensaku`, `clang`, `llvm`, `yt6801-dkms` | dropped from lists |
