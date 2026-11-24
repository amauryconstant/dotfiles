---
paths:
  - "private_dot_config/hypr/**"
  - "private_dot_config/themes/*/hyprland.lua"
  - "private_dot_config/hyprdynamicmonitors/**"
---

# Hyprland Lua Configuration Reference

**Location**: `private_dot_config/hypr/`
**Lua files**: themes, module configs, binding modules, HyprDynamicMonitors profiles
**LSP config**: `private_dot_config/hypr/dot_luarc.json` (LuaJIT + Hyprland stubs)

**See**: Root `CLAUDE.md` for core standards
**See**: `private_dot_config/hypr/CLAUDE.md` for Hyprland overview

---

## Lua File Categories

| Pattern | Purpose |
|---------|---------|
| `hypr/hyprland.lua.tmpl` | Entry point — `package.path` + `require` order. **Live since the 2026-09-01 cutover**; no longer `.chezmoiignore`d |
| `hypr/conf/*.lua` | Module configs, loaded via `require` (not `source` — that's the `.conf` path) |
| `hypr/conf/bindings/*.lua` | Binding modules, loaded by `require_all.files()` |
| `hypr/conf/{helpers,require_all}.lua` | Lua-layer infrastructure, no `.conf` twin |
| `hypr/conf.d/*.lua` | Drop-in overrides (e.g. voxtype submap) |
| `themes/*/hyprland.lua` | Per-theme border-color override |
| `hyprdynamicmonitors/hyprconfigs/*.lua` | Monitor profiles |
| Neovim `*.lua` | Editor config — unrelated to Hyprland |

---

## Hyprland Lua Globals

`.luarc.json` declares `hl`, `hs`, `o` in `diagnostics.globals`. What they actually are:

| Name | Reality |
|------|---------|
| `hl` | Hyprland's own API global — stubbed at `/usr/share/hypr/stubs/hl.meta.lua` |
| `o` | **Ours** — the ergonomic helper layer defined in `conf/helpers.lua` (`o.bind`, `o.window`, `o.exec_on_start`) |
| `hs` | hyprsplit — **not** actually a global; each consumer does its own `local hs = require("hyprsplit")`. The `.luarc.json` entry is legacy |

`o.bind(keys, description, dispatcher, opts)` wraps `hl.bind`: it folds `description` into
`opts.description` and auto-wraps a plain string dispatcher in `hl.dsp.exec_cmd`.

`hs` is **not** a global — it is hyprsplit, pulled in per-module with `local hs = require("hyprsplit")`
(`conf/plugins.lua`, `conf/bindings/workspace-management.lua`). `dot_luarc.json` still lists it in
`diagnostics.globals`, so a stray bare `hs` goes unflagged.

**LuaJIT runtime**: Hyprland uses LuaJIT (not standard Lua 5.x). LuaJIT is mostly compatible with Lua 5.1 + some 5.2 features.

---

## Theme Lua Pattern

Each theme's `hyprland.lua` is an **override module** — it calls `hl.config()` for effect. It does
**not** return a table; a `return {}` file loads and silently does nothing.

See: `private_dot_config/themes/rose-pine-moon/hyprland.lua`

```lua
hl.config({
	general = {
		col = {
			active_border = "rgba(c4a7e7ee)", -- iris (accent-border semantic)
			inactive_border = "rgba(6e6a86aa)", -- muted (fg-muted semantic)
		},
	},
})
```

Loaded by `hyprland.lua.tmpl` via `require_all.if_exists(config .. "/themes/current/hyprland.lua", ...)`,
**after** `conf.general` — order matters, it overrides structural defaults.

**Semantic mapping**: `active_border` → `accent-border`, `inactive_border` → `fg-muted`.

### 🚨 Color format — 8 hex digits, not 10

Hyprland takes **8** hex digits (`rrggbb` + `aa`). A 10-digit `0xff<rrggbb><aa>` is **silently
truncated to the last 8**, dropping the leading `ff` and shifting every channel — no parse error,
just wrong colors. Rose-pine dawn/moon shipped this bug in both `.conf` and `.lua`; verified live
with `hyprctl getoption general:col.active_border` returning `907aa9ee`.

Always use `rgba(rrggbbaa)`. Verify a live value with `hyprctl getoption general:col.active_border`.

---

## HyprDynamicMonitors Lua Profiles

Profiles are **scripts of `hl.monitor()` calls**, not returned tables.

See: `private_dot_config/hyprdynamicmonitors/hyprconfigs/desktop-dual.lua`

```lua
hl.monitor({ output = "", mode = "3840x2160@144", position = "0x0", scale = 1.25 })
hl.monitor({ output = "", mode = "2560x1440@60", position = "3072x144", scale = 1, transform = 1 })
```

`output = ""` is Hyprland's "any output" wildcard, mirroring `monitor=,...` in the `.conf` twin.

**Port-agnostic matching happens in `config.toml`, not in the profile** — profile *selection* keys
off EDID `description` strings under `[[profiles.*.conditions.required_monitors]]`. There are no
glob port patterns (`DP-*`) anywhere. Rendered output goes to `~/.config/hypr/monitors.lua`
(`[general] destination`).

---

## Validation

All wired into mise (`.mise/config.toml`), covering `private_dot_config/{hypr,themes,dotfiles,hyprdynamicmonitors}`:

| Task | What it does |
|------|--------------|
| `mise run lint:lua` | `stylua --check` on `*.lua`; `depends` on `lint:lua-tmpl`, so this one command covers every stylua check |
| `mise run lint:lua-tmpl` | renders each `*.lua.tmpl` and checks it (see below) |
| `mise run format:lua` | `stylua` apply — **`*.lua` only, by design** |
| `mise run lint:hypr-lua` | whole-tree parse check via `Hyprland --verify-config` — needs the Hyprland binary + deployed tree, see below |

### Formatting

No `.stylua.toml` exists, so stylua uses its defaults: **tabs**, 120-col. Match that when
hand-editing any covered Lua file (`hypr/`, `themes/*/hyprland.lua`, `dotfiles/`,
`hyprdynamicmonitors/hyprconfigs/`) — 2-space indent fails `--check`.

### Templates (`*.lua.tmpl`)

`find -name '*.lua'` does not match `*.lua.tmpl`, and stylua cannot read a template directly (Go
template actions aren't valid Lua). `.mise/tasks/lint/lua-tmpl-file.sh` renders one first:
`chezmoi execute-template … | stylua --check --stdin-filepath <name minus .tmpl> -`.
`lua-staged.sh` dispatches staged `.tmpl` files to it, so pre-commit covers them too.

**Check-only, never formatted in place** — rendering discards the template actions, so there is
nothing for stylua to write back to.

**Limitation**: only the branch that renders *for the current machine* is checked. Render the other
with `--override-data` — see `.claude/rules/chezmoi-chassis.md`.

Adding this check immediately caught four previously-invisible defects: `hyprland.lua.tmpl` on
2-space indent with aligned trailing comments; two over-120-col lines in `applications.lua.tmpl`;
and missing whitespace control in `monitor.lua.tmpl` (`{{ else }}` → `{{- else -}}`, `{{ end }}` →
`{{- end }}`) that emitted stray blank lines in *both* rendered branches.

### Whole-tree parse check

`mise run lint:hypr-lua` wraps `Hyprland --verify-config` ("Do not run Hyprland, only print if the
config has any errors"). The entry point is a template (`hyprland.lua.tmpl`), so the task renders
it to a temp path; `package.path` resolves the rest of the tree against the deployed
`~/.config/hypr` (cutover history: `_guides/archive/HYPRLAND_LUA_CUTOVER.md`):

```bash
TMP=$(mktemp -d)
chezmoi execute-template --source "$(git rev-parse --show-toplevel)" \
 < private_dot_config/hypr/hyprland.lua.tmpl > "$TMP/hyprland.lua"
Hyprland --verify-config -c "$TMP/hyprland.lua"
```

Proves the tree parses and every `require` resolves. Does **not** prove dispatcher arguments are
right — the stub types every dispatcher as `fun(...): HL.Dispatcher` (untyped varargs), so a wrong
argument passes LuaLS, stylua and `--verify-config` alike, and only shows up at runtime.

`--source` is load-bearing: without it `execute-template` renders against the *global* chezmoi
source dir, which silently lints the wrong tree from a worktree or second clone.

Part of `mise run lint`, but unlike the other tasks it needs the `Hyprland` binary *and* a deployed
`~/.config/hypr` for `package.path` to resolve, so `lint` fails on a machine without them.

### Proving a dispatcher's arguments: a nested Hyprland

`mise run hypr:probe -- 'hl.dsp.…'` does all of the below in one step — nested instance, dispatch,
reply and exit code printed, instance and its socket dir removed on exit (verified on a good call,
`exit 0 / ok`, and a bad one, `exit 7 / error: … nil value`). The manual procedure follows for
reference.
To see a whole config (bindings, rules, the shell) run, use the `desk` skill instead: same nested approach, rendered from source, with screenshots.

The gap above is real and it is where a dead `dpms on` hides. The check that closes it is a
**nested Hyprland in Lua mode** — it nests as a Wayland client inside the running session, so it
costs nothing and cannot touch the live compositor:

```sh
TMP=$(mktemp -d)
printf 'hl.config({})\npackage.path = os.getenv("HOME") .. "/.config/hypr/?.lua;" .. package.path\n' > "$TMP/hyprland.lua"
Hyprland -c "$TMP/hyprland.lua" &
# then, against the NEW instance signature under $XDG_RUNTIME_DIR/hypr:
HYPRLAND_INSTANCE_SIGNATURE=<new> hyprctl -j status          # => configProvider: "lua"
HYPRLAND_INSTANCE_SIGNATURE=<new> hyprctl dispatch 'hl.dsp.…'
```

A **minimal** entry point, not the real tree — the real one drags in plugins, monitors and
autostart. `hl.config({})` plus `package.path` is enough to select the Lua provider.

🚨 **Read the reply text, not just the exit code.** A bad call returns
`error: … <message>` and exit 7, but a call that succeeds *without doing anything* returns
`info: …` and exit 0. So `ok` alone proves the argument shape parsed, never that the dispatcher
had an effect — confirm the effect in `hyprctl clients -j` / `workspaces -j`. This is how the
2026-09-01 conversion was validated; the resulting per-dispatcher notes are in
`_research/archive/HYPRLAND_LUA_AUDIT.md`.

🚨 **`hyprctl monitors` reports `.width`/`.height` in PHYSICAL pixels; window geometry is
LOGICAL.** Anything computing a window size from a monitor must divide by `.scale` first. Missed,
a "50%" renders as the whole monitor — and a scale-1 laptop hides it while a scale-1.25 desktop
does not.

---

## Common Lua Issues in This Repo

**`Undefined global 'o'` while editing a source file**: expected. The globals *are* declared, but
the source-tree file is named `dot_luarc.json` (chezmoi naming) and LuaLS looks for `.luarc.json`,
so it never loads it under `private_dot_config/hypr/`. The **deployed** `~/.config/hypr/.luarc.json`
works fine. Deliberately not duplicated as a second file — ignore the diagnostic, or edit via
`chezmoi edit`.

**LuaJIT vs Lua 5.4**: Avoid `<const>`, `<close>`, `table.move` with 5 args (5.4 features). Use `require` style imports only.

**Stubs location**: `/usr/share/hypr/stubs` — referenced in `.luarc.json`. If missing, install `hyprland` package.

**Template-bearing Lua must be `.lua.tmpl`**: a `.lua` file containing `{{ ... }}` deploys raw template
text and throws at config load. Validate with:

```bash
chezmoi execute-template < file.lua.tmpl | luajit -bl - >/dev/null   # renders AND parses as Lua
```

**Module cache**: `require()` caches in `package.loaded`, so `hyprland.lua.tmpl` clears our roots and
passes `{ reload = true }` to `require_all`. Without it, edits do nothing after `hyprctl reload`.
