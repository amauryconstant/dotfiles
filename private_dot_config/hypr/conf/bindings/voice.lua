-- ============================================================================
-- Voice STT - Speech-to-Text Dictation (voxtype)
-- ============================================================================
-- Push-to-talk: hold combo, speak, release to transcribe (text pasted at the cursor).
--
-- SUPER+T      → Cohere   push-to-talk (DEFAULT — English; French has its own bind)
-- SUPER+SHIFT+T → cancel dictation
-- SUPER+ALT+T  → Cohere push-to-talk, forced French (default is English)
-- SUPER+CTRL+V → paste the last dictation again (`voxtype history`)
--
-- binddr (stop on key release) → o.bind(..., { release = true }).
-- NOTE: no submap is used. Modifier interference is handled by voxtype's own
-- `wait_for_modifier_release` (see ../../../voxtype/config.toml.tmpl); a submap
-- would stay latched for the whole transcription (voxtype has no post-recording
-- hook), killing every other keybinding for 1-10s after each dictation.
-- ============================================================================

-- Cohere — default engine, push-to-talk (English, daily driver)
-- `voxtype record start` talks to a daemon that is always running: the model is
-- loaded on demand and unloaded at idle by voxtype itself (cohere.on_demand_loading),
-- so no wrapper is needed to restart a stopped daemon.
o.bind("SUPER + T", "Start voice dictation (Cohere)", "voxtype record start")
o.bind("SUPER + T", "Stop voice dictation (Cohere)", "voxtype record stop", { release = true })

-- Cancel: discard the recording/transcription instead of pasting it
o.bind("SUPER + SHIFT + T", "Cancel voice dictation", "voxtype record cancel")

-- French until the model can auto-detect the language
o.bind("SUPER + ALT + T", "Start voice dictation (French)", "voxtype record start --language fr")
o.bind("SUPER + ALT + T", "Stop voice dictation (French)", "voxtype record stop", { release = true })

-- Runs the output hooks itself, so cliphist skips it like a fresh dictation
o.bind("SUPER + CTRL + V", "Paste the last dictation", "voxtype paste-last")
