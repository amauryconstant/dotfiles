# Quickshell Desktop Shell

**Location**: `private_dot_config/quickshell/dotfiles/` → `~/.config/quickshell/dotfiles/`
**Parent**: See `../CLAUDE.md` for XDG config overview
**Syntax, tooling, traps**: `.claude/rules/quickshell-qml.md` · **Geometry, accent, contrast, theming**:
`.claude/rules/quickshell-design.md` · **Measurements behind both**: `_research/archive/QUICKSHELL_RULE_EVIDENCE.md`
**Nothing is left to remove**: `_plans/archive/QUICKSHELL_TOOL_RETIREMENT.md` closed 2026-10-19; no Quickshell plan is open
**Nothing is left to build** — the build closed 2026-09-13, 21 of 23 surfaces shipped and the other
two are recorded refusals. The three that had shipped THINNER than their entry described (§9
keybindings, §12 session prompt, §13 colour temperature) were finished the same day, along with
the meters payload's missing temperature
**History, not roadmaps**: `_plans/archive/QUICKSHELL_SHELL.md` (the build record),
`_plans/archive/QUICKSHELL_OPEN_WORK.md` (the contrast rulings and what closing them found),
`_research/archive/QUICKSHELL_SURFACE_INVENTORY.md` (what each surface is made of),
`_research/archive/QUICKSHELL_DESIGN_AUDIT.md` (every measurement and ruling)

**CRITICAL**: Be concise. Sacrifice grammar for concision and token-efficiency.

## Quick Reference

- **Status**: Phases 2, 2.5, 3, 4, 5 and 5.5 complete, then realigned 2026-09-08 against the
  **rewritten fourteen-page design** (`Shell-00-Index` … `Shell-13-Accessibility`; the nine-file
  set every older note cites no longer exists). Floating bar (40 tall, inset 4, reserving 44),
  volume/brightness OSD, launcher, power menu, notification server + centre, and Hyprland on the
  Lua entry point. **2026-09-09**: the shared picker chrome, the dmenu substrate and clipboard
  history. **2026-09-10**: the seven bar popovers (page 06), an eighth on 2026-09-13. Page 10's *native nested* menu is
  designed and **not built**. **2026-09-12**: supervision (the shell is a systemd user unit),
  then the two surfaces page 12 had deferred on it — the polkit dialog (§21) and the lock
  screen (§22). Every surface in the fourteen-page design now exists or is a recorded refusal
- 🚨 **It runs as `quickshell.service`, and nothing else may launch it.**
  `desktop/quickshell-restart` is the reload path — it wraps `systemctl --user restart` in a
  refusal while the session lock is live, because restarting then drops the `ext-session-lock`
  client while the compositor still holds the lock; `chezmoi apply` does not reload anything, and
  the file watcher is off in the unit on purpose. `quickshell -c dotfiles kill` is a restart, not
  a stop (`Restart=always`, 2s). Quickshell re-execs itself on a crash *signal*
  (`src/crash/handler.cpp`), so the unit is there for what that cannot reach — `_exit()` on a lost
  Wayland connection, a crash inside 10s of launch, `SIGKILL`, a QML tree that will not load. The
  budget is 5 restarts per 60s, then `failed`; `SUPER+B` (`desktop/quickshell-toggle`) clears it
  and starts again, which is the only route back once the bar, the launcher **and the notification
  daemon** are all gone with it. See `.claude/rules/quickshell-qml.md`
- 🚨 **The shell owns the polkit agent** (`polkit/PolkitDialog.qml`, surface §21, added
  2026-09-12 on top of that supervision — the inventory deferred it until a crash-recovery story
  existed, because a crashed agent leaves the session with NONE and every privileged action then
  fails with no prompt). A session may have exactly one agent and **constructing `PolkitAgent`
  registers it**, so the dialog sits behind `Loader { active: Config.polkitOwned }`
  (a constant `true` since polkit-gnome was retired 2026-10-15). It is an **interrupt**: no toggle, no IPC target, no keybinding — its visibility is the
  agent's `isActive` and nothing else. Escape cancels, Return submits, Tab cycles identities when
  polkit offers more than one (the branch §21 called out as assumed away). Cancel (neutral) and
  Authenticate (primary) are `ActionButton`s too: until 2026-10-06 the dialog was keyboard-only
- 🚨 **The shell draws the lock screen on both chassis** (`lock/LockScreen.qml` +
  `lock/LockContent.qml`, surface §22, added 2026-09-12) and is the ONLY locker since hyprlock was
  retired 2026-10-19 (`Config.lockOwned` is a constant `true`; the `quickshell_lock` flag is gone). On
  the two-monitor NVIDIA desktop it froze a few seconds after appearing (2026-10-14: Quickshell's
  main thread stops, Hyprland stays alive) until 2026-10-19, when a gdb stack in the `desk`
  sandbox showed why: the render thread wedged in the packaged egl-wayland2's unbounded frame wait
  (`QWaylandGLContext::swapBuffers` → `wl_display_dispatch_queue`) with the main thread waiting on
  it. **`quickshell.service` therefore starts through `desktop/egl-wayland2-patched`**, and
  `Config.detach` strips the variable it sets so launched apps keep the packaged library. If the
  patched build is missing the shell still starts, on the packaged library, and the lock may
  freeze again (the build script warns). Record: `_research/FIREFOX_NVIDIA_EGL_DEADLOCK.md`.
  🚨 **There is no fallback locker.** `desktop/immediate-lock` asks the running shell over IPC; with
  the shell down, hung or out of restart budget it only reports "Screen NOT locked"
  (`hyprctl notify`, because this shell is the notification daemon) and exits 1, and
  lock-before-suspend then sleeps unlocked after logind's 5 s inhibit delay. TTY recovery:
  `XDG_RUNTIME_DIR=/run/user/$(id -u) systemctl --user reset-failed quickshell.service && systemctl --user restart quickshell.service`
  — the stranded-lock recovery then takes the lock back. PAM is util-linux's `/etc/pam.d/login`
  (hyprlock's file was only `auth include login`; Quickshell calls `pam_authenticate` alone) — no
  root write and no installer script. The `lock` IPC target answers `"disabled"` when the lock is
  not constructed (smoke render, desk), so that stays distinguishable from a broken wiring
  — **Background is the WALLPAPER**, read per output from `awww query` and dimmed by
  `Config.lockDimOpacity` (0.7, the knob for legible text over an arbitrary image). Not a blurred
  desktop screenshot, which is what hyprlock drew here (`path = screenshot`, `blur_passes = 3`):
  that puts window shapes and colours in front of whoever is at the machine, and a wallpaper is
  already public. Not flat black either — **black is what the failsafe looks like**, and a lock
  indistinguishable from a crashed one teaches the user to read a real fault as normal
- **The SDDM greeter mirrors the lock screen** (`.boot/sddm/Main.qml`, rendered by
  `.boot/render.sh`; palette `.boot/colors.sh`, a fixed near-black one — boot is before the session,
  so it cannot follow `themes/current`). Geometry (`lock*`, `fontDisplay`, `fontTitle`, `pad*`, `gap`,
  `radiusPanel`, `hairline`) is read out of `Config.qml.tmpl` by `render.sh`, so a size change flows
  through on the next apply; a LAYOUT change in `lock/LockContent.qml` has to be copied into `Main.qml`
  by hand. rEFInd and Plymouth share the palette
- 🚨 **A stranded lock is recovered; a LIVE one must not be touched.** `ext-session-lock` outlives
  its client, so a shell that restarts while locked comes back holding nothing while the
  compositor still holds the failsafe. `misc:allow_session_lock_restore` lets the fresh client
  re-acquire it, driven by `desktop/session-lock-stranded`. That probe is *two* conditions on
  purpose — the compositor is locked **and** `immediate-lock`'s lock file is free. Asking only
  the first took a second lock on top of a running hyprlock on 2026-09-12, which is the same
  displacement the `flock` was added to prevent
- 🚨 **Colours are SEMANTIC ROLES, all the way down.** `themes/*/colors.sh` was renamed on
  2026-09-09: 18 role keys (`GROUND_*`, `FILL_INERT`, `INK_*`, `SIGNAL_*`, `IDENTITY_1..5`),
  six module-named ones deleted for having no consumer. `Theme.qml` is therefore no longer a
  translation layer — it reads the key of the same name and adds only the **derived** tier.
  the CSS-named files (`waybar.css`, `wofi.css`, `swaync.css.tmpl`, all retired) carried their own
  variables and were never involved. See `.claude/rules/quickshell-qml.md`
- 🚨 **The second ink is OFFERED, not guaranteed.** `Theme.inkSecondary` falls back to
  `inkPrimary` wherever it fails 4.5:1 on `groundBase` — rose-pine-dawn (4.02) and both
  Solarized sets. One derivation instead of hand-editing two palettes; design page 01 states
  the rule, `mise run lint:theme-contrast` prints which themes withdraw it
- 🚨 **BOTH Phase 5.5 surfaces ship OFF**: `Config.dockEnabled` and `Config.overviewEnabled`
  are both `false`. Built, tried in daily use 2026-09-02, and declined — the bar's launcher
  chip and `SUPER+D` already covered launching, and the carousel was not wanted. The dock is
  hidden via `visible:`; the overview sits behind a `Loader` in `shell.qml`, so with the flag
  off there is no window, no screencopy and no carousel bindings at all. Re-enabling the
  overview needs the `SUPER+grave` binding restored to `hypr/conf.d/quickshell.{lua,conf}`
  too — those are plain files, so a single line in them cannot be template-gated. The
  `overview` IPC target stays registered either way and answers `"disabled"`, so a broken
  wiring still looks different from a switched-off feature
- **No feature flags** gate the shell, notifications or polkit since Waybar, swaync and
  polkit-gnome were retired (2026-10-15). `quickshell.service` is enabled by `services.yaml`
  and its `ConditionPathExists` only guards a broken apply
- **Notifications are always the shell's** since swaync was retired (2026-10-15):
  `Config.notificationsOwned` is a constant `true`, and there is no second gate
- **Launch**: `quickshell -c dotfiles`, from `hypr/conf.d/quickshell.{lua,conf}`
- 🚨 **`PowerMenu.qml` (log out) and `lock/LockScreen.qml` (cursor warp) hold the tree's only `hyprctl dispatch` calls.** Under the Lua config
  provider it must be `hl.dsp.exit()`, never the legacy `exit` — it was the 30th call site the
  cutover audit had missed, because it postdates that inventory
- **Toggle**: `desktop/quickshell-toggle [bar|launcher|power|notifications|overview|clipboard|keybindings]`
  — `SUPER+B` (bar), `SUPER+D` (launcher), `SUPER+SHIFT+Q` (power menu), `SUPER+SHIFT+N`
  (notifications), `SUPER+C` (clipboard), `SUPER+grave` (overview). One script for all of them:
  IPC only reaches a *running* instance, so every binding needs the same launch-then-retry dance
- 🚨 **The menu picker is NOT on IPC — it is a SOCKET**, `$XDG_RUNTIME_DIR/quickshell-menu.sock`,
  served by `MenuServer.qml` and called by `desktop/quickshell-menu`. A dmenu call has to BLOCK
  until the user chooses, and an IPC handler returns immediately (and `ipc call` exits 0 even
  for a target that does not exist). One connection is one menu
- 🚨 **The primary keys are plain binds in `hypr/conf.d/quickshell.{lua,conf}`.** The old Wofi
  `SUPER+D` and wlogout `SUPER+SHIFT+Q` were gated off from 2026-09-01 and deleted with their tools
  on 2026-10-15 — duplicate binds *stack* in Hyprland, so never re-add one beside these.
  **Wofi was retired 2026-10-19: there is no fallback renderer.** `SUPER+C` was taken the same way
  on 2026-09-09 and `SUPER+SHIFT+C` retired (deletion is Shift+Delete inside the surface). With the
  shell unreachable — first-boot setup, a shell restart — `quickshell-menu` and `quickshell-toggle`
  report via `hyprctl notify` and exit 1 (callers read that as cancelled) instead of hanging
- 🚨 **`chezmoi apply` does not reliably reload the running shell.** The log will still say
  *"Configuration Loaded"* while the live generation is the pre-apply one — chezmoi replaces
  files by rename, which a per-file watch does not survive, and the watcher compares content
  rather than mtime so `touch` does nothing either. Finish an apply with
  `quickshell-restart`, and verify with
  `quickshell -c dotfiles ipc show`, never by looking at the deployed files
- **Lint**: `mise run lint:qml` · **Format**: `mise run format:qml`

## Departures from the design, and why

The fourteen-page design is the input, not a specification to apply blindly. Each row below is a
decision; each is also commented at its site. Everything **not** listed here follows the design.

| Design says | Here | Why |
|---|---|---|
| **09** five session tiles, no hibernate | six, hibernate kept | Hibernate does real work on this laptop, and the design's own rule — *a control that would do nothing is removed* — endorses keeping one that works |
| **05** two prefix modes (`:` `=`) | three: `>` lists actions (SUPER+Space) | The old ten-category menu tree was retired 2026-10-23; capture and maintenance actions are launcher rows fed by `user-interface/launcher-actions`, so a menu change never edits the shell. Opened by `quickshell-toggle launcher actions` → `toggleActions` |
| **05/10/11** list surfaces 340 wide, list capped at `popMaxH` | 520 wide (`launcherWidth`), list capped at `launcherMaxHeight` 560, 10 results | **2026-10-23**: 340 was cramped once `>` actions put two-line rows and a footer hint in it. The three list surfaces share one chrome, so the menu picker and clipboard grew with the launcher. Popovers keep 340/420 |
| **09** nothing pre-selected | Lock pre-selected | Already safe: an accidental Return locks, which is recoverable. It is also wlogout's model, which this menu replaced without smuggling in a behaviour change |
| **09** 88px tiles | 124px | 88 was drawn for a five-tile row; we have six. Cosmetic, no defect |
| **08** OSD fill on `fillInert` over a `groundRaised` track | fill `signalFocus`, track `groundRaised` | The design's pair measures ≈**1.3:1**, under its own 3:1 graphic floor |
| **01** text on an accent fill is a fixed `GROUND_BASE` | `Theme.action` + `inkOnAction`, the accent SOLVED per theme | Raw `signalFocus` carries text at 3.47 at best (rose-pine-dawn) and is 1.81 against a card in gruvbox-light. Solving the fill instead keeps `GROUND_BASE` as the label and clears 4.5 in all 8. See `.claude/rules/quickshell-qml.md` |
| **07** timestamp in `inkSecondary` | `inkPrimary` | Page 01's tier table binds `groundFloat` as carrying the primary ink only. Foundation beats surface |
| **02** three density columns | default 13 only | The only thing that could select a column is the system menu, which is not built. Two unreachable columns are dead configuration |
| **04** a named width-breakpoint overflow order (date, title, meter readout, tray, workspaces) | fitted from measured widths per bar: tray drops its on-screen-only icons, media title shrinks (`mediaMaxW` → `mediaMinW`), date drops, media goes icon-only | **2026-12-27**: a 1280px output drew the right zone through the clock. No breakpoints to invent; 🚨 the inputs in `Bar.qml` must stay independent of the answer (never read `gTray`/`gSound`). The window title takes what the left zone leaves. Meter readout and workspace collapse are not built. Limit: with every step used, an expanded tray can still reach the clock below 1280 (seen at 960) |
| **07** inline reply | not built | Needs `x-kde-reply` plumbing; out of the agreed scope |
| **12** the lock returns when "the lock process can be supervised independently of the rest of the shell" | in-shell, recovered rather than isolated | Hyprland's failsafe is **opaque**, so a crashed locker is ugly and never insecure. `Restart=always` plus `allow_session_lock_restore` plus `session-lock-stranded` turns that into ~2s of failsafe and then a prompt, and there is no fallback for a shell that cannot come back at all (hyprlock retired 2026-10-19; `immediate-lock` only reports it). A second always-running instance buys isolation the failure mode does not need |
| **12** the lock draws nothing behind its content | the dimmed wallpaper | The page's own mock is a near-black card, which is also exactly what Hyprland's failsafe renders — so the drawn design makes a crashed locker and a working one look alike. The wallpaper is public, costs one `awww query`, and leaks nothing the page forbids |
| **12** the lock's failure line in `signal-error` | `fgOnScrim` | Measured on the scrim: 3.87 (latte), 3.84 (gruvbox-light), under the 4.5 text owes. Page 12 requires the colour be "paired with words, never colour alone", so the words carry it. Row in `lint:theme-contrast` |
| **12** the field at 220x34, the date at the meta step | 360x56, clock `lockClockSize` (72), date `fontDisplay` | **Revised 2026-09-13**, the first time the lock was typed into. The density scale is calibrated for a 40px bar and 340px panels; the lock is the one FULL-SCREEN surface, so page 12's numbers are right against the scale and wrong against the surface. Was `fontMeta` on the same reasoning that page 02 fixes what a role is worth — true, and beside the point when the ground is 1920x1080 |
| — | dock and overview kept, dormant and untouched | Neither has a page in the new set; both already `false` and declined in daily use |

Rulings, contradictions and every measurement behind these: `_research/archive/QUICKSHELL_DESIGN_AUDIT.md`
Part 5 (§5.6 is page 12's). Archived 2026-09-13 — still the evidence, no longer a backlog.

## Layout

```
dotfiles/
├── shell.qml              # ShellRoot: IPC handlers + Variants over screens + the OSD
├── qmldir                 # declares the six singletons (required by qmllint)
├── Theme.qml              # semantic roles + derived materials, from colors.sh at runtime
├── Config.qml.tmpl        # geometry, type, motion, fonts, chassis, scriptsDir, glyph ramps
├── Backlight.qml          # sysfs backlight, shared by the bar widget and the OSD
├── Meters.qml             # CPU + memory from /proc, for the bar's one load readout
├── Notifications.qml      # NotificationServer + DND + popups + grouping + restart persistence
├── MenuServer.qml         # the dmenu SOCKET — one connection is one blocking menu call
├── osd/Osd.qml            # volume + brightness overlay, follows the focused monitor
├── launcher/
│   ├── PickerSurface.qml  # the chrome all three list surfaces share (see below)
│   └── Launcher.qml       # app launcher + `:` run and `=` calc (design page 05)
├── menu/MenuPicker.qml    # what every `show_menu` call in this repo now draws
├── clipboard/ClipboardPicker.qml  # cliphist history (design page 11)
├── polkit/PolkitDialog.qml        # the authentication dialog (design page 12) — an INTERRUPT
├── lock/
│   ├── LockScreen.qml     # WlSessionLock, PAM, stranded-lock recovery — draws nothing
│   └── LockContent.qml    # clock, date, one field, one line (design page 12)
├── keybindings/KeybindingsSheet.qml  # the keybindings DOCUMENT (surface §9) — not a chooser
├── power/PowerMenu.qml    # power / session menu (design page 09)
├── dock/Dock.qml          # auto-hiding dock, one PER SCREEN — DORMANT, no page in the current design
├── overview/
│   ├── Overview.qml       # workspace carousel — DORMANT, no page in the current design
│   └── WorkspaceCard.qml  # one card, used at all three carousel scales
├── notifications/
│   ├── NotificationCard.qml     # THE card — shared by the centre and the popups
│   ├── NotificationPopups.qml   # toast stack, one window PER SCREEN
│   └── NotificationCentre.qml   # the 340-wide panel (design page 07)
├── bar/popovers/*.qml     # the eight payloads — one per bar widget that owns one
└── bar/
    ├── BarPopover.qml     # the shared popover chrome: header, body slot, footer, anchoring, grabs
    ├── PopoverRow.qml     # the 34 row shared by every list-shaped payload
    ├── PopoverSlider.qml  # the only control in the shell that takes both drag and the wheel
    ├── ActionButton.qml   # the one push button; emphasis primary / secondary / neutral
    ├── Bar.qml            # PanelWindow, one per screen, three zones, grouped right side
    ├── BarWidget.qml      # the chip, the accent rule, tooltip, click/scroll plumbing
    ├── BarTooltip.qml     # PopupWindow hover tooltip
    ├── BarSeparator.qml   # 1x16 hairline, hides with the group it precedes
    ├── WaybarJsonSource.qml  # Process + SplitParser for Waybar-JSON scripts
    └── widgets/*.qml      # one per bar widget
```

`shell.qml` owns no widget. Widgets are added to a zone in `Bar.qml`, in
`waybar/config.tmpl`'s `modules-right` order, inside one of the six separator-delimited
groups (tray · network+bluetooth · backlight+battery · audio+media · kanata+ergodox+idle+voxtype ·
notification).

A widget sets `icon`, `label` and — only for a real state — `iconColor` on `BarWidget`. It
does **not** declare its own `Text`, write a radius, or pick a rest colour: geometry and the
accent rule both live one level up. See `.claude/rules/quickshell-design.md`.

## The three list surfaces — `launcher/PickerSurface.qml`

Design page 11 says the clipboard is *"deliberately the launcher's shape, because it is the same
interaction and a second layout would be a second thing to learn"*. So there is one chrome —
window, scrim-dismiss, panel, header with query field and counter, scrolling list, footer,
keyboard model — and three consumers: `Launcher`, `MenuPicker`, `ClipboardPicker`.

🚨 **Consumers supply DATA, not a delegate.** A `property Component delegate` does not survive
qmllint: it cannot know the component is a delegate, so the `index`/`modelData` required
properties that `pragma ComponentBehavior: Bound` forces read as unsatisfiable, and **every use
site fails the build** — including `shell.qml`, which is where the error surfaces rather than in
the file that caused it. The three row shapes were the same shape anyway, so one built-in
delegate reads a small row contract:

| Field | Effect |
|---|---|
| `title` | required |
| `subtitle` | its absence is what makes a row `rowH` 34 instead of `launcherRowHeight` 48 — page 10's menu row and page 05's launcher row, decided by the data |
| `glyph` / `iconSource` | leading glyph, or a themed icon which wins over it |
| `mono` | title in `terminalFont` — content that will be pasted verbatim |
| `elideMiddle` | for a path, whose identifying half is its tail |
| `subtitleError` | subtitle in `signalError`, for a failure reported in place |
| `badge` | short right-aligned meta text. **One trailing slot**: the `↵` mark takes it over while the row is selected, so a badge and the mark can never collide, and the title column has one thing to anchor against |
| `glyphColor` / `glyphBackground` | the glyph in a colour the ROW supplies, on a round ground of its own. The one place a non-`Theme` colour is drawn in this tree: a theme-picker row is a **sample of another palette**, so the colour is content. Ignored when `iconSource` is set, and the ground carries a `Theme.edge` hairline or a light sample vanishes on a light panel |
| `header` | a section label instead of a row — `menuSectionHeight` 24, no tint, no hit target, and `moveSelection` steps straight over it. A section is a ROW, not a parallel list: a separate model would need re-indexing against the filtered rows on every keystroke |

🚨 **A `current` marker belongs in `badge`, never in a `subtitle`.** A subtitle is what decides
row height, so marking one row that way makes it 48 against its neighbours' 34 and the list steps.

**Esc is configurable**: `escapeClears` (default true) is the launcher's two-step Esc. `MenuPicker`
sets it false — there the query is incidental and Esc means the blocked caller gets nothing.

**Shift+Delete, not Delete**, for `removed`. The query field always holds focus, so a bare Delete
mid-query would destroy a row while the user meant to edit text. Page 11 draws "del"; this is one
modifier further and the footer says so.

## The dmenu substrate — `MenuServer.qml` + `desktop/quickshell-menu`

Scripts that ask the user to pick from a list route through `show_menu()` in
`user-interface/menu-helpers.sh` or call `quickshell-menu` directly; all reach the shell (Wofi retired 2026-10-19).

🚨 **A socket, not IPC.** A dmenu call is request/response and **blocking** — the script must not
return until the user has chosen. `quickshell ipc call` cannot do that: a handler returns
immediately, and `ipc call` exits 0 even when the target does not exist, so a caller could not
even tell. `SocketServer` gives blocking, cancellation, concurrent callers and a clean
"shell is down" signal for free. Protocol is one line each way: `{"prompt":…,"items":[…]}` in, the
chosen item out, nothing at all on cancel.

Four things that each broke it once, all now load-bearing in the wrapper:

| Trap | What happens |
|---|---|
| `nc -N` | half-closes the write side; QLocalSocket has **no half-close**, so Qt reports `PeerClosedError` and drops the connection before the shell can answer. Every call returned empty |
| `$(…)` strips the trailing newline | `SplitParser` emits nothing without one, so the request is never parsed and nc waits **forever** — there is no timeout in this path |
| `[ -S "$socket" ]` as the reachability test | a killed shell leaves its socket file behind (quickshell deletes a stale one only when it next starts, `socket.cpp:170`), so the file test passes against a dead shell and the caller reads the empty answer as a cancellation. Test the **connection**: nc's exit status |
| a second request while one is open | refused immediately rather than queued. A menu that appears minutes later, attached to a script that has moved on, is worse than a refusal |

**With nothing matching, Return answers with the TYPED TEXT.** That is dmenu's contract, not a
nicety: a script can ask for free text by handing the picker an empty list.

### Navigation — `--breadcrumb` and `--back` (design page 10)

Page 10 asks for the navigation model to live in the shell. It does **not** ask for the *tree* to,
and the tree stays in the `menu-*` scripts — moving their menu
content into QML would put every future menu change inside the shell for no gain.

Two optional request fields carry the model instead:

| Field | Drawn / does |
|---|---|
| `breadcrumb` | prepended to the prompt as `Setup › Displays`, so a submenu says what it is under |
| `back` | answered on **Left** or **Backspace**, and the footer gains `← back` |

🚨 **`back` is a payload, not a new verb.** It is the string the script's own `󰁍 Back` case arm
already matches, so a submenu opts in with two extra arguments to `show_menu` and changes nothing
else. A caller that sends neither field gets exactly the surface it got before.

🚨 **Both keys fire only while the query is EMPTY.** The query field always holds focus, so a bare
Left is caret movement and a bare Backspace is deleting a character — which is what the user meant
both times. Esc is deliberately *not* rebound either: leaving a submenu and abandoning the whole
menu are different intents, and the caller can tell them apart because back answers with a payload
while cancel answers with nothing.

🚨 **The Back rows stay.** The fields were ignored on the Wofi fallback path (retired), which is why
the rows were kept; they are still the payload each script dispatches through its existing arm.

### Rich items — `quickshell-menu --json`

An item may be an **object** instead of a string, which is how a caller reaches the row contract
above rather than packing glyph, state and payload into one label:

```json
{"prompt": "Select Theme", "items": [
  {"header": true, "title": "LIGHT"},
  {"title": "Rose Pine Dawn", "badge": "current", "payload": "rose-pine-dawn",
   "glyph": "", "iconSource": "file:///home/…/themes/rose-pine-dawn/icon.png"}]}
```

`iconSource` is any URL `QtQuick.Image` accepts and **wins over `glyph`**, which stays the
fallback for a missing file.
`theme-menu` uses it for the per-theme brand marks vendored in `themes/<name>/icon.png` — see
`themes/CLAUDE.md` for their provenance.

`MenuServer.normalise()` turns both shapes into one row: a plain string becomes
`{title: s, payload: s}`, so every `show_menu()` caller, its `case` statement and
the empty-list free-text prompt are untouched.

🚨 **`payload` is what the caller is answered with, and it is NOT in the search haystack** —
`MenuPicker` matches on `title` and `subtitle` only. That is the whole point: before this,
`theme-menu` shipped its slug through the picker as a visible `|rose-pine-dawn` suffix that the
user read and the fuzzy match hit.

`theme-menu` is the only caller using the JSON form today.

## Clipboard — `clipboard/ClipboardPicker.qml`

**Fronts `cliphist`; does not replace it.** `media/clipboard-store` is a five-layer secret filter
(the `CLIPBOARD_STATE=sensitive` hint, password-manager windows, browser auth pages, terminal `ssh`/`sudo`/`gpg`/`pass` titles, then a
`gitleaks stdin` scan) already wired to `wl-paste --watch`. That is page 11's sensitive-source
policy, implemented better than the page states it.

Return copies and closes; it **never pastes** — a shell that synthesises keystrokes into whatever
happens to be focused will eventually type into the wrong window. Two departures from page 11,
both forced by what cliphist stores: no age and no source application (it records neither, and
inventing "2m · Neovim" would be a lie in `inkSecondary`), and no thumbnail yet — the dimensions
and format cliphist already prints in its `[[ binary data … ]]` preview are what tell two
screenshots apart.

## Popovers (design page 06)

Eight payloads on one chrome: **audio, network, bluetooth, calendar, media, meters, power,
nightlight**,
each anchored under the bar widget that owns it. They are what removed the last four
shell-outs from the bar — `pavucontrol`, `nmtui`, `blueman-manager` and `btop` all moved from
the click to the footer, where the design puts the "escape hatch".

🚨 **`grabFocus` cannot be used.** A popup parented to a **layer-shell** window cannot be an
*xdg_popup* (measured log in `_research/archive/QUICKSHELL_RULE_EVIDENCE.md`), and the popup silently
sets itself back to invisible. So the click-outside dismissal that flag exists for
is simply unavailable here, and the design's two open modes are built from what is:

| Mode | Grab | Close signal | Ring |
|---|---|---|---|
| **Pointer** (a click on the widget) | none — the keyboard stays with the application, which is exactly what page 03 demands | losing the pointer, with `Config.popHideDelayMs` (260) of slack for the crossing | no |
| **Keyboard** (the `popovers` submap) | `HyprlandFocusGrab`, verified to deliver keys to a focused `Item` and to signal `cleared` on an outside click | Esc, `cleared`, or the same key again | yes |

The keyboard grab **takes the keyboard from the focused application** for as long as it is up.
That is the trap page 03 describes, and it is why the ring is mandatory in that mode and absent
in the other.

🚨 **`anchor.updateAnchor()` on every open.** The anchor rect is computed only when a popup is
*first* shown and does not follow its item (`popupanchor.hpp`). Bar widgets move — the window
title changes width, a workspace appears — so without it a reopened popover lands where its
widget used to be.

🚨 **`signal closed` is taken.** `PopupWindow` already carries one, and overriding it is a
*runtime* warning (`Duplicate signal name: invalid override`) that qmllint does not report. The
chrome's is `dismissed`.

**The coordinator is one string on `Bar`.** A `Bar` is created per screen by the `Variants` in
`shell.qml`, so `openPopover` is per-output for free: two screens may each show one, and an
output vanishing takes its bar, its popovers and its coordinator with it. `Bar.togglePopover(id,
keyboard)` closes whatever is open before opening the next.

**Widgets raise, `Bar` decides.** Each of the eight declares `popoverRequested` (raised on right
click, and on left click where the widget has no act — see Click grammar) and `Bar` relays
it — the same shape `LauncherWidget` and `NotificationWidget` already had. `Bar` also binds
`popoverOpen` back onto the widget, which keeps its chip lit and **suppresses its tooltip**: a
tooltip hanging over the popover it opened describes the widget twice and covers the payload.

🚨 **The ↵ mark follows the CURSOR, not `selected`.** `PopoverRow` means something different by
`selected` than the launcher does: *this is the current device / the active route*, which Return
would not change. A ↵ on a row that does nothing is a lie about the key.

Departures from page 06, each measured:

| Design | Here | Why |
|---|---|---|
| Slider fill `fill-inert` on a `ground-raised` track — "the one legal use of that tier" | fill `signalFocus` | The pair measures **1.15–1.3** (worst rose-pine-dawn) against page 13's own 3:1 graphic floor. Same ruling the OSD already took; both pairs are lint rows |
| Thumb hairline `accent-border` | `Theme.edge` | That key was deleted from all 8 colorsets on 2026-09-09 for having no consumer, and page 13 lists it as *compositor decoration measured only so nobody re-adopts it* |
| Meters payload includes temperature | CPU, memory, **temperature**, uptime — added 2026-09-13 | The blocker was that a temperature is not a percentage until something names the ceiling. The DRIVER names it: `temp1_crit` (or `temp1_max`) beside `temp1_input`, resolved by matching `name` over coretemp / k10temp / zenpower, because hwmon numbering is not stable across boots and `FileView` cannot glob. 🚨 It does **not** join `Meters.highest` — idle is 52 of a 100 °C ceiling while load and memory sit far below, so it would pin the bar's one number to the thermometer for the session |
| Power payload includes a profile control | absent | `power-profiles-daemon` is not installed, and `PowerProfiles.profile` answers "Balanced" anyway with no daemon — the row would state a profile that is not real. Page 03: a control that would do nothing is removed |
| Meter fill takes the warn/error ramp | the band is a **word** (`warn` / `critical`), the fill goes `signalError` only at critical | `signalWarn` is 2.05 in rose-pine-dawn and banned as a graphic here; a band nobody can see is not a band |

**Escape hatches**, all clickable, all closing the popover: `pavucontrol` (added to
`packages.yaml` — it was never installed, so `AudioWidget`'s old click did nothing),
`nm-connection-editor` (replacing `nmtui` in a terminal), `blueman`, `btop`, `battery-status`.
The calendar's footer carries today's date instead, because it launches nothing.

**Keyboard**: `SUPER+P` enters the `popovers` submap in `hypr/conf.d/quickshell.{lua,conf}`;
`a n b c m e w t` pick audio / network / bluetooth / calendar / media / meters / power /
nightlight, Esc leaves. 🚨 `t` is the reliable route to the night-light popover: the widget it
anchors to is a MODE INDICATOR and is only on the bar while the filter is on.
One top-level key rather than eight, and every key goes through
`quickshell-toggle popover <id>` for the same reason every other binding does: IPC only reaches a
running instance.

## Click grammar (2026-10-01)

One rule for every widget and every panel row, so a button means the same thing everywhere.
The tray already followed it (`activate` / menu / `secondaryActivate`); the rest of the bar was
brought in line.

| Button | Bar widget | Panel row |
|---|---|---|
| Left | the widget's act; the panel only where there is no act | the row's act |
| Right | the panel (where none exists, the widget keeps its old secondary) | the row's context menu |
| Middle | a secondary act, where one exists | — |
| Scroll | a continuous value | — |

| Widget | Left | Right | Middle | Scroll |
|---|---|---|---|---|
| Audio | mute (panel when PipeWire is down) | panel | next sink | volume |
| Microphone (muted only) | unmute, via `mic-mute` | audio panel | — | — |
| Media | play/pause | panel | next | player volume |
| Network | panel | Wi-Fi radio on/off (panel under a hard rfkill block) | — | — |
| Bluetooth | panel | adapter power | — | — |
| Night light (on only) | off, via `nightlight-toggle` | panel | — | — |
| Clock, Battery, Meters | panel | panel | — | — |

**The exceptions are the notification bell**, kept as it was by the user's choice (left centre,
right DND, middle clear all): the centre is what the bell is for; **and Network and Bluetooth**,
inverted by the user's choice (left panel, right radio): the selector is what those chips are
clicked for. Idle, Kanata, Recording,
Voxtype, Launcher, Tray and Workspaces have no panel and are unchanged.
The tray draws only relevant icons (2026-12-27): unread (`NeedsAttention`, a notification in
history, or `Config.trayTooltipRules`; for `trayTooltipDecides` apps the tooltip alone) or a window on a visible workspace. `Config.trayHidden`
(nm-applet, blueman) never counts. The arrow glyph shows the rest in place on click; on a narrow
output it also takes the on-screen ones, never the unread.

`BarWidget.clickHint` puts the widget's share of the rule on the tooltip's last line. Set it
wherever left and right differ; the three panel-only widgets leave it empty.

🚨 **Two old rulings reversed by this, on purpose.** Bluetooth "off is absence": the widget now
stays while the adapter is off, with `Config.bluetoothOffGlyph`, because right click (or the
panel's power row) is the way back on. Night light "a chip that both opens a surface and acts is the shape a user cannot
undo by looking": the left/right split is what resolves it.

**`bar/ContextMenu.qml` is an `Item` overlaid on its host, never a window** — a popup parented to
a popover parented to a layer surface stacks the grab failures above. Hosts: `BarPopover` (as
`rowMenu`, so rows set `menu: root.rowMenu`) and `NotificationCentre`. Rows own their actions
(`PopoverRow.menuActions`, `[{ label, glyph, run, destructive }]`); the host owns the one menu.
Its catcher swallows any click outside the panel, closing the menu and nothing else. Keyboard:
Menu or Shift+F10 opens the cursor row's menu, and while it is up it owns every key, so Esc
closes the menu before the popover. Destructive items (Forget) take `signalError` on the glyph
only. Verb glyphs are `Config.menuGlyphs`.

What the menus offer: network rows Connect/Disconnect, Forget (known only), Edit; Bluetooth rows
Connect/Disconnect, Forget, Open blueman; audio devices Set as output, Mute/Unmute. Network and
Bluetooth panels lead with their radio switch row. The audio readout (`42%` / `muted`) is a mute
toggle. The media progress bar is a `PopoverSlider` where `canSeek`, and the title row raises
the player where `canRaise`.

**Notification centre**: left click on a card runs the sender's `default` action, which
Freedesktop names `default` and Slack uses to open the thread. With no such action it dismisses.
Right click lists every action plus Dismiss. `default` is dropped from the buttons there so it
is not offered twice. Popups are unchanged: a click hides the toast.

## Widget → source

| Widget | Backed by |
|---|---|
| Launcher | none — a chip that raises `launcherRequested`; `shell.qml` owns the window |
| Workspaces, WindowTitle | `Quickshell.Hyprland` |
| Audio, Media, Tray | `Pipewire`, `Mpris`, `SystemTray` |
| Network, Bluetooth, Battery | `Networking`, `Bluetooth`, `UPower` — laptop only |
| Backlight | the `Backlight` singleton (sysfs via `FileView`), writes through `desktop/brightness-set` — laptop only |
| Meters | the `Meters` singleton (`/proc/stat` + `/proc/meminfo` via `FileView` on a 2s timer) — **new**, Waybar had no cpu/memory module here |
| Kanata, Voxtype, Idle, NightLight, Recording | existing scripts, via `WaybarJsonSource` |
| Ergodox (layer) | `desktop/ergodox-layer` via `WaybarJsonSource`; empty text (board unplugged) hides it. Same parent-PID guard as `kanata-layer` |
| Microphone | `Pipewire.defaultAudioSource` — draws only when the source is muted; clicks through `desktop/mic-mute` so the ThinkPad LED stays in step |
| Notification | the `Notifications` singleton — Phase 4 cut the last `swaync-client` call out of the tree |

## Mode indicators (surface §5)

Six widgets share the `gStatus` group in `bar/Bar.qml`: Recording, Idle, Voxtype, Microphone,
Kanata, NightLight. Each draws only while its state is active, so at rest the group is empty and the
separator before it collapses with it.

🚨 **The order is fixed, and it is a ranking, not an arrangement.** Surface §5 asks that "the
strongest relaxation of normal behaviour wins the indicator", so the group runs strongest first:
the screen is being captured > the machine will not lock or sleep > the microphone is live > the
microphone is muted > the keys are remapped > the colours are shifted. Live outranks muted
because dictation is something happening to the room and muted is something not happening; the
two are mutually exclusive in practice, so the pair never draws twice. Omarchy's
`shell/plugins/bar/widgets/Indicators.qml` instead reorders itself, putting the most recently
activated nearest the clock; that is rejected here because these appear and disappear on their
own, and a set that also *reorders* itself has to be re-read from scratch every time any one of
them changes.

**The glyph is the whole carrier.** No mode indicator takes a colour, because only `signalError`
clears 3:1 in all eight colorsets and none of these states is a fault — `IdleWidget`'s
hypridle-is-down case is the single exception, and it is genuinely an error. Colouring a state
that merely departs from normal would make it *less* visible, not more.

**Two of the five were added on 2026-09-12** and neither state was drawn anywhere before:

- **NightLight** reads `nightlight-toggle`'s own `$XDG_RUNTIME_DIR/nightlight-on` marker through
  `desktop/nightlight-indicator`. 🚨 Its glyph is `md-weather_sunset` (U+F059A), **not** omarchy's
  U+F050E, which is a moon-and-sun with a slash through it: that reads as *disabled*, which is
  fine for them (their indicator draws in both states) and backwards here. It also has to stay
  clear of `BacklightWidget`'s ramp, which is the moon-phase series sitting a few chips to its
  left.
- **Recording** reads `/tmp/screenrecord_$USER.pid` through `desktop/recording-indicator`, and
  clicking it runs `desktop/screenrecord` — the same toggle the keybinding runs, so there is no
  second code path that could disagree about state. This is also the reachable stop affordance
  surface §15 asks for.
  - 🚨 **The elapsed time ticks in QML from a start epoch the script reports once**, not by
    re-running the script every second. That epoch is the PID file's *mtime*, so a shell restart
    mid-recording still shows the true elapsed time; a timestamp captured when the widget first
    noticed would restart at zero. The label is `monoLabel` because it changes width every second
    and a proportional face would reflow the bar as it counts.

**They are read on demand, not polled**, so the toggles have to say when they have flipped
something: `quickshell -c dotfiles ipc call indicators refresh`. `nightlight-toggle` does it from
an `EXIT` trap (it has three exit paths including an early one) and `screenrecord` does it on both
start and stop. That call **replaced `pkill -RTMIN+8 waybar`**, which `screenrecord` had been
firing on every start and stop since long before the bar changed — no module in either bar had
ever listened to it. A 30s timer remains as the safety net, the same arrangement `IdleWidget` has
with `idle-toggle`.

The `indicators` IPC target is deliberately separate from `idle`: two scripts already call `idle`
by name, and a target that silently grew to mean "everything" would be a worse lie than one extra
handler.

## Capture (surface §15)

🚨 **There is no QML region selector here, and there will not be one.** §15 requires the surface to
stay out of its own capture, and Quickshell has no mechanism for that — no `excludeFromCapture` on
`PanelWindow`, `WlrLayershell` or `ProxyWindowBase`, anywhere in the source. Omarchy, on the same
stack, reached the same place: its only capture QML is a bar indicator, with region select and
recording left in shell scripts driving `slurp`. Ours stay in `media/screenshot`,
`media/capture-region.sh`, `media/capture-qr`, `media/capture-text-extraction` and
`desktop/screenrecord`, on `wayfreeze` + `slurp` + `grim` + `gpu-screen-recorder`.

What the shell owns is the two halves that *are* surfaces: the recording indicator with its stop
affordance (see Mode indicators above) and `media/capture-menu`, a picker over the same eight
scripts the Print-key chords run. No capture path has a second implementation.

`CTRL ALT SHIFT + Print` opens the menu. That chord previously ran the **identical**
`screenrecord --with-audio` command as `ALT SHIFT + Print` while being labelled "Fullscreen
recording" — `screenrecord` has no fullscreen flag, so the two bindings did the same thing.

## OSD (Phase 3)

`osd/Osd.qml`, one window, instantiated once in `shell.qml`. **Nothing triggers it** — no
keybinding, no IPC, no script change: it watches `Pipewire.defaultAudioSink` and the
`Backlight` singleton, so it fires whatever changed the value (media key, bar scroll, another
app). Three things in it are load-bearing:

- `mask: Region {}` — an empty input region. Without it the window eats every click in its
  200×96 patch while up, and it has nothing interactive to justify that
- an `armed` flag on a 1s timer — Pipewire's first binding and the first sysfs read both land
  after launch and would flash the OSD on every login
- `screen:` matched by **name** against `Hyprland.focusedMonitor` — `HyprlandMonitor` has no
  `screen` property; both sides expose `name`

**Fixed 200 × 96** (was 320 × 56): a readout that resizes as the number crosses 100 draws the eye
to the wrong thing. A 28px glyph beside a 20px number, over a 152 × 6 track. The number carries
**no percent sign** — the bar under it already says what the scale is — and it is **not clamped**
at 100 while the bar is, because clamping the number would hide a real state. There is **no
fade-in**, only a `motionSlow` fade-out: a readout you have to wait for has already failed.

🚨 **The fill stays `signalFocus` on a `groundRaised` track**, against design page 08, which puts
the fill on `fillInert` over `groundRaised`. That pair measures about **1.3:1** in Mocha — the
design contradicts its own 3:1 graphic floor there. Both candidate pairs are rows in
`lint:theme-contrast` so the comparison is on record.

Sits at `Config.osdMargin` (160) from the bottom, clearing voxtype's own OSD (a 72-tall card
at bottomMargin 72) so a dictation card and a volume key cannot overlap. On a desktop with a
DDC monitor there is no sysfs backlight, so the brightness half simply never fires.

**Two scripts are reused, not ported**: `kanata-layer` and `idle-indicator` already emit Waybar's
custom-module JSON. Voxtype reads `voxtype status --follow --format json` directly — the
`voxtype-waybar-status` wrapper it used went with voxtype 1.0's on-demand loading.
(`swaync-client -swb` was a third until Phase 4; the bell now reads an in-process singleton.)

## Launcher and power menu (Phase 5)

Two `PanelWindow`s in `shell.qml`, each a **single window that follows the focused monitor**
(same name-matching as the OSD) rather than one per screen: a modal you summoned belongs where
you are looking.

Both differ from every other window in this tree on two points:

- `WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive` — they must receive keys the
  instant they map, without a click first. The bar and the OSD are both `None`
- **no `mask`** — the opposite of the OSD's `mask: Region {}`. These *want* the whole surface,
  so a click anywhere outside the panel dismisses them

`toggle()` returns the state actually reached (`"shown"`/`"hidden"`), the same contract
`bar.toggle()` has, so `quickshell-toggle` can report what happened rather than what was asked.

**The bar's launcher chip does not shell out.** It raises `launcherRequested` on
`LauncherWidget`, relayed by `Bar.qml` to `shell.qml`, which owns the window. Going out through
`quickshell-toggle` would spawn a process for the shell to talk to itself.

### Launcher

`DesktopEntries.applications` + `TextInput` + a ranking function compressed from Omarchy's
`services/AppSearch.js` (prefix > substring > keyword/comment > acronym). Launches through
`execDetached(Config.detach.concat(entry.command))`, never `entry.execute()`. Icons are `IconImage` on `Quickshell.iconPath(icon, true)`, falling back to
`Config.windowGlyphFallback` when the theme has none — same contract the workspace pills have.

**340 wide** (was 760), with popover chrome: a hairline-separated header carrying the glyph, the
query, an accent caret and a right-aligned match count, and a permanent footer carrying the keys
on the left and the prefix hint on the right.

**Three modes.** Apps, plus `:` **run in a terminal** (`Config.terminal`, from `globals.yaml`) and
`=` **calculate** through `qalc` — Return copies the result and launches nothing. `libqalculate`
is in `packages.yaml` for exactly this; without it the mode reports nothing rather than pretending
to work. The five-prefix set an older mockup drew (`>` `:` emoji, `/` files, `?` help) is not
built, and neither is the web-search fallback row.

🚨 **Esc CLEARS the query; a second Esc closes.** The one surface where Esc is not a single-step
close. The function is `clearOrClose()` and **must not** be called `escape()` — that is an illegal
method name in QML and the engine rejects the whole file at load time, which qmllint does not
catch.

**Zero matches** is two lines, never one: the fact in `inkPrimary`, the exit in `inkSecondary`,
and the list area keeps its height so the surface does not jump as the query narrows.

**There is no "Starting…" state.** `DesktopEntry.execute()` reports nothing on success and gives
no completion signal, so a spinner or a fixed delay would be theatre. A spawn that *throws* is
real: the row keeps the failure text, its siblings go inert at `Theme.disabledOpacity`, and the
launcher refuses to close — the one place Return does not dismiss it.

### Power menu

A front-end over the **exact** commands `wlogout/layout` ran, `session-save` included. Two
deliberate departures from design page 09:

- **Six tiles, not five.** Hibernate exists here and does real work on the laptop. Same rule
  the bar's eleven widgets follow: do not delete a function to match the drawing
- **wlogout's mnemonics** (`l u e h r s`), not the canvas's `l s e r p` — muscle memory, and
  the canvas's set collides on `s`

🚨 **It keeps wlogout's activation model: one activation fires, no confirmation step**, because
the wrapper it replaces has none. Adding one would be a behaviour change smuggled in as a
redesign. What protects you is the *selection*: Lock is selected on open, so Return alone can
never power anything off. Design page 09 asks for **nothing** pre-selected; ours is already safe
and is the model this menu was written to replace without smuggling in a behaviour change.

🚨 **The tiles ground on `groundBase`, not `groundRaised`.** The power-off tile draws
`signalError` as a glyph and a border, and that pair measures **2.81** on `groundRaised` in
solarized-dark — under the 3:1 a graphic owes. On `groundBase` it is 3.25 at worst and clears
everywhere. The tiles sit on the scrim anyway, so the raised tier bought nothing.

🚨 **The scrim is `Theme.scrim`, never a background token.** It was `groundBase` at 86%, which is
the documented defect one tier over: that token measures 0.71–0.96 luminance in all four light
colorsets, so the wash rendered near-white. Everything drawn directly on the scrim — the identity
line, the mnemonic row — takes `Theme.fgOnScrim`.

## Dock and workspace overview (Phase 5.5)

Both optional, both genuinely new — nothing here did either job, and Omarchy has no dock to
read from. 🚨 **Both are DORMANT and have no page in the current design set**, so nothing below
was realigned on 2026-09-08 — they still use the token names the rest of the tree moved off,
via the mechanical rename only. Four things the now-deleted `Composites` artboards settled that
the plan's prose transcription had wrong or missing; see Amendment E.

### Dock — `dock/Dock.qml`

One per screen, like the bar and unlike every modal here: a dock is furniture, not something
you summon. Geometry was measured off the old `comp-a` artboard and sits **outside** the scale
(`Config.dock*`), the same way `powerTileRadius` does — the dock is a peer of the bar, not
something nested in it. Amendment A's transcription had the padding (14, not `padTight`), the
tile radius (12, not `radiusTile`) and the gap (10, not `gap`) all wrong.

🚨 **Three input traps, all silent** — an unmasked layer-shell window swallows every click, hover
needs a `HoverHandler` not a `MouseArea`, and the reveal mask is the union of the hot edge and the
panel's live rect. Full account in `.claude/rules/quickshell-qml.md`; the dock sets
`exclusiveZone: 0` and a `mask`.

Plus a `Config.dockHideDelayMs` grace period, so a momentary hover loss cannot retract it.

**The running-indicator dot is kept against the artboard**, which drew none. A static mockup
of one moment is weak evidence that a *state* indicator does not exist, Amendment A specifies
it, and without it the dock is a strictly worse `SUPER+D`. Running → `workspace.activate()`;
not running → `execDetached(Config.detach.concat(entry.command))`.

`Config.dockApps` holds **desktop-entry ids**, deliberately not interpolated from
`globals.yaml` `applications`: that file holds binary and MIME names, so `ghostty` and
`org.xfce.thunar` would both resolve to null. `DesktopEntries.heuristicLookup()` does not close
the gap either — it falls back to `StartupWMClass`, which is `com.mitchellh.ghostty` for the
one and absent for the other.

### Overview — `overview/Overview.qml`

Structurally the launcher again: focused monitor, `WlrKeyboardFocus.Exclusive`, no mask,
click-out dismisses, `toggle()` returning the state reached.

**Windows are live `ScreencopyView` captures**, falling back to the app glyph and title when
there is no content. Phase 5.5 first shipped *without* them, on the reading that the artboard
draws chrome rather than screenshots — which read the mockup right and the requirement wrong.

🚨 Two silent conditions: the view must sit in a **rendered** window or no recording context is
created, and `captureFrame()` from `Component.onCompleted` is too early. `live: true` avoids
the timing, scoped to an explicit `active` property — a window's `visible` does **not** reach
its content item, so binding capture to `root.visible` would capture forever.

Hyprland does capture windows on **inactive** workspaces over `hyprland-toplevel-export-v1`,
verified — which is what makes a workspace overview possible at all.

🚨 **The projection divides by `monitor.scale` first.** `HyprlandMonitor.width`/`height` are
copied verbatim from the `hyprctl monitors` JSON (`ipc/monitor.cpp:41`), so they are
**physical** pixels while window `at`/`size` are **logical**. Missed, a scale-1.25 display
draws every window 25% oversized — and a scale-1 laptop hides it completely.

Cards take the **monitor's** aspect, not the artboard's: the old `comp-b` drew three aspect
ratios (0.81 / 0.68 / 0.59), none of which is a screen, so its cards cannot host a truthful
layout. The note's falloff curve carries over unchanged (scale 1.0 / 0.69 / 0.46, opacity
1 / .6 / .35).

**Two drawn behaviours are out, both because they need a raw `Hyprland.dispatch()`** — exactly
what the Phase 2 cutover removed: dragging a window between workspaces (there is no
`toplevel` move invokable at all) and the dashed "+" card that creates a workspace.

A slot's height comes from the **monitor**, never from the carousel `Row`: sizing a child off
the positioner that sizes itself from its children is a binding loop.

🚨 **The scrim is `Theme.scrim`, a shade rather than a token**, because `GROUND_FLOAT` is
0.71–0.96 luminance in every light theme and an 86% scrim over it renders near-white. Anything
drawn on it then needs `Theme.fgOnScrim`: the scrim is dark in all 8 themes, so a light theme's
own `fgPrimary` measures 1.81 there.

## Notifications (Phase 4)

`Notifications.qml` owns the server; `notifications/` draws it. The centre is the launcher and
power menu again structurally — focused monitor, exclusive keyboard focus, no mask, click-out
dismisses — but anchored top-right under the bar rather than centred, where the toasts it
archives were.

**The popups are the exception to "one window that follows the focus"**: one per screen. A
notification arrives on its own schedule, so "wherever you were looking when it fired" is the
wrong answer. Routing honours `x-canonical-monitor`, the hint `ui_notify_focused`
(`core/gum-ui.sh`) has always sent; anything unhinted lands on the focused monitor.

Four things are load-bearing, all documented in `.claude/rules/quickshell-qml.md`:

- a popup timing out must **not** `expire()`/`dismiss()` — that would empty the history
- constructing `NotificationServer` is what claims the bus name, hence the `Loader`
- `transient` cannot be implemented with `tracked = false` (the server deletes immediately)
- `keepOnReload` survives a reload only; a restart restores from `notifications.json` (see below)

**Card rules, both easy to "improve" wrongly**: no severity stripe (every card keeps an
identical silhouette), and every string on a card is `inkPrimary` — the ground is
`groundFloat`, which design page 01's own tier table says carries the primary ink *only*, so
hierarchy comes from size, weight and mono-vs-sans, never from dimming. Page 07 draws the
timestamp in `inkSecondary`; the foundation page wins. The one non-`inkPrimary` foreground on a
card is Dismiss's **outline** — a graphic at 3:1, not text, and page 13 rules it `inkSecondary`
explicitly (it was 2.18 as the retired muted token). The sender's actions are the card's only
colour: the first is a `Theme.action` fill, the rest `Theme.action` outlines, Dismiss neutral
(`bar/ActionButton.qml`). The primary used to be `groundRaised` — 1.00 against the card in five
themes, read as disabled.

**Timeouts are 5s normal, 3s low, critical never** — shorter than the swaync config they replaced
(10s/5s), because an expired popup is not always gone: it moves to the centre, which is the whole
difference between dismissing and ignoring. The stack shows **three** cards and a `+N more`
count; history is bounded at **100**, oldest dropped first. Bell gestures are swaync's — left
opens, right toggles DND, middle clears.

🚨 **History expires, by what the notification needs** (`Notifications.keeps/ephemeral/ttl`).
*Needs attention* = Critical, has actions, or `resident`: never expires, listed first, and the
only thing the bell counts. Everything else is *Recent* and leaves history by itself: an
**ephemeral** one (Low urgency, or a sender timeout ≤ `notifEphemeralMaxMs`, i.e. the ~70
`notify-send -t 2000` status pings in this repo) when its popup hides, else after
`notifEphemeralTtlMs` (5 min); the rest `notifHistoryTtlMs` (30 min) after arrival, swept by a 30 s
Timer that skips anything still on screen. The snapshot persists `keep` and `expireTimeout`,
because a restored entry has no actions left to recompute the verdict from.

🚨 **Severity moved off the title colour.** It is now the glyph chip: a `signalError` tint AND a
different glyph, plus the card's border. `signalError` as TEXT measures **2.81** at worst and is
banned in every theme, so the old title colour was unreadable exactly when it mattered. There is
no severity *title* either — it repeats what the glyph and body already say.

**Grouping collapses at THREE, not two.** Two messages from one app are two things to read;
hiding one behind a count saves a card and costs the message, so a pair is expanded back in place.

**An image payload replaces the glyph chip** with a 38px thumbnail in the same slot, decoded *at*
that size — a screenshot notification that stalls the shell for a 4K decode is worse than no
thumbnail — and falls back to the glyph on a failed decode.

🚨 **The card classifies the identity string itself, because a failed icon lookup renders a
MAGENTA CHECKERBOARD rather than failing.** `image` and `appIcon` each carry any of three things —
a decoded pixmap, a theme icon name, or a bare path — and quickshell wraps the last two as
`image://icon/<it>` alike. `iconimageprovider.cpp`'s `missingPixmap` then *succeeds* with a
checkerboard, so `status === Image.Ready` is not a resolution test. `NotificationCard`'s
`rawIdentity`/`imageSource`/`iconSource` unwrap the prefix, send a path to the thumbnail as
`file://` and check every name through `Quickshell.iconPath(name, true)`, which does answer `""`.
Live cases: timeshift's `notify-send -i gtk-dialog-info` (a legacy GTK stock name no current
theme carries) and a screenshot tool's `-i /tmp/…png`, both of which drew the checkerboard.

🚨 **`notify-send` reports ITS OWN name as `appName`.** So timeshift, the pacman hooks and every
script in this repo arrived labelled `NOTIFY-SEND` — and grouped into one stack, since the key
was `appName`. The `desktop-entry` hint is the sender's real identity; `Notifications.appLabel()`
resolves it through `DesktopEntries` for the label (off the **model**, never `byId()`), and
`appKey()` is `desktopEntry || appName` for grouping. The same entry is the second chance for the
icon when the name a sender passed resolves to nothing.

🚨 **DND and the undismissed queue now survive a RESTART**, in
`~/.local/state/quickshell/notifications.json` via `FileView` (which creates the parent directory
on write). They are the only two things in this shell that persist: one the user set deliberately,
the other is their unread mail. **A restored entry is a SNAPSHOT, not a live `Notification`** —
the sending process is gone, so its actions cannot be invoked and none are offered; only Dismiss
is. Its `actions` is an empty array rather than absent, so the card needs no special case.

## Deviations from Waybar, and why

Not oversights — each replaces something that was broken or useless:

| Module | Change |
|---|---|
| Clock | `format-alt` dropped. It turned the bar text into a calendar block; the calendar is in the tooltip instead, where Waybar's own default also puts it |
| Battery | No power profile. `power-profiles-daemon` is neither installed nor in `packages.yaml`, so Waybar's `on-click: powerprofilesctl` launched a binary that does not exist. Click runs `battery-status` instead |
| Backlight | **New, not ported.** Waybar's was gated on `exec-if: which light`, and `light` is not installed, so it never rendered |
| Network | No bandwidth counters — the native module does not expose them. Event-driven rather than Waybar's 5s poll |
| Media | `playerctld` is filtered out alongside the browsers: Quickshell lists every player, so the proxy would double-count the player it proxies |

## Gotchas

The full list is `.claude/rules/quickshell-qml.md` ("Runtime behaviours that bite") — it loads
whenever you work in this tree. The ones that cost the most time, all silent and plausible on
screen: `UPowerDevice.percentage` is 0..1; Pipewire volume needs a `PwObjectTracker`; a Nerd Font
glyph literal can be authored as `""`; `escape()` is an illegal method name; truncation is by
pixels, never by character count.
