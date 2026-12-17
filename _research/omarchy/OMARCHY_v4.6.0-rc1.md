# Omarchy v4.6.0-rc1 — Release Research

**Date researched**: 2026-12-17
**Previous version**: v4.6.0
**Commits**: 0
**Source**: Commit log fallback

---

## Summary

v4.6.0-rc1 is a pre-release candidate tag (commit `309b74a`, dated 2026-11-27) that predates the final v4.6.0 tag (2026-12-04). The supplied "previous version" v4.6.0 is a descendant of this tag, so the range v4.6.0..v4.6.0-rc1 holds 0 commits and the commit summary was empty. GitHub published no release notes for it. Its content is the first v4.6.0 release candidate, with changes accumulating after v4.5.0 (the tag order is v4.5.0, v4.6.0-rc1, v4.6.0-rc2, v4.6.0, v4.6.1). Changes that arrived afterwards, through rc2, rc3 and final, are covered by the v4.6.0 research.

## Breaking Changes

*None*

## Configuration Changes

- **Reverse diff only**: `git diff v4.6.0..v4.6.0-rc1` touches 2220 files (41477 insertions, 91050 deletions). This shows what v4.6.0 added or changed after rc1, not what rc1 introduced. Examples include per-theme `unlock.png` and `preview-unlock.png` assets (absent in rc1) and a `themes/tokyo-night/colors.toml` change of 3 lines.

## Improvements

- **Post-rc1 changes (in v4.6.0, not in rc1)**: 372 commits sit between rc1 and v4.6.0. Examples from the log: Auto Dock, a glassy dock shelf (#21145, #21224); Secure Boot and boot-loader fixes (#21252, #21261, #21674); Windows dual-boot on systemd-boot with an XBOOTLDR partition (#21250); HP OmniBook Ultra 14 audio (#21328); T2 Mac fan curve and repo migration fixes (#21316, #21281); prebuilt `linux-omarchy-nvidia-580xx` modules (#21228); agent notification consistency (#21128). None of these are part of rc1.
