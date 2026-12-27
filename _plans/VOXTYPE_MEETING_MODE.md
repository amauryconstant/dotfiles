# Voxtype Meeting Mode — Integration Plan

**Status**: Hypothetical, not scheduled (2026-12-27). Meeting mode is off
(`[meeting] enabled = false` in `private_dot_config/voxtype/config.toml.tmpl`) and unbound.
**Goal**: record a call, get a speaker-labelled transcript and optionally a summary, without
transcripts leaving the machine unless chosen.

Facts below come from upstream `docs/MEETING_MODE.md` at v1.4.3; nothing here was run.
Recheck against the installed version first, especially on 2.x.

---

## Decide first

| Question | Options | Trade-off |
|---|---|---|
| Summaries | none / agent (Claude) / local | see below |
| Which machine | desktop / both | laptop: Cohere on CPU, continuous for up to hours; time a real call |
| Keep audio | `retain_audio` off (default) / on | on: playback, re-transcribe; ~30 MB/h of other people's voices |
| Call detection | off (default outside Omarchy) / on | on: a prompt per call; browser calls need the tab in front |

### Summary options

| Option | Setup | Privacy |
|---|---|---|
| Transcript only | `[meeting.summary] auto = false`, allow nothing | stays local |
| Claude | `voxtype meeting assistant allow claude`, per machine; keep `auto = false` | title, speaker names, transcript and notes go to the account's cloud. Once allowed, **every** meeting is summarized at stop unless `auto = false` |
| llama-swap | `[meeting.summary] backend = "openai"`, `openai_url` on loopback (`_research/LOCAL_LLM_BACKEND_INDEX.md`) | stays local; allow no agent for good measure, or set `[meeting.assistant] local_only = true` |
| Ollama | not installed; upstream's default local model | stays local; a second LLM server to maintain |

`voxtype meeting assistant status` found `claude` and `pi`; neither has consent yet. Consent lives
in `~/.local/state/voxtype/`, outside chezmoi.

## Consent

Recording laws differ; some require everyone's agreement. `[meeting] announce_recording = true`
(or `meeting start --announce`) says so into the call: a courtesy, not consent.
`voxtype meeting notice --ack` silences the reminders.

## Phases

1. **Manual recording** — `enabled = true`; bind `SUPER+CTRL+M` to
   `~/.local/lib/scripts/desktop/voice-meeting toggle` (kept in the repo; check its subcommands
   still match). Restore the rows in `hypr/conf/bindings/README.md` and `voice.*`.
2. **Live view** — ships in the packaged QML tree, served by
   `qs -p /usr/share/voxtype/quickshell`. Check how it opens beside our shell (the OSD runs as a
   separate `qs`), and that it follows no theme of ours. Do **not** run
   `voxtype setup quickshell`: the per-user copy shadows upgrades.
3. **Audio quality** — `[meeting.audio] echo_cancel = "auto"` starts PipeWire's canceller on
   speakers only. Test with the Bluetooth drop-in (`private_dot_config/wireplumber/CLAUDE.md`):
   headset output, separate mic.
4. **Speakers** — `[meeting.diarization] backend = "hybrid"` (mic is always you, remote voices
   clustered). Needs an ONNX build with `ml-diarization` and an ECAPA-TDNN download; falls back
   to `simple`. `my_name = {{ .firstname | quote }}` from chezmoi data.
5. **Call detection** — `[meeting.detect] enabled = true`. Firefox calls are recognised by
   Hyprland window title; our Quickshell notification server already sets
   `actionsSupported: true`, so **Record** should work. `on_call_end = "ask"` while testing.
6. **Calendar titles** — `voxtype meeting calendar set-ics -` (link is a secret: never in a
   template) or `[meeting.calendar] command`.
7. **Bar** — `VoxtypeWidget.qml` shows dictation only. A recording meeting must be visible:
   read `voxtype status --follow --extended --format json`.

## Open questions

- Does meeting mode use `[cohere]` as configured, and what does `language` do for mixed
  FR/EN calls? (`auto` needs voxtype ≥ 1.4.4 and a 2.0 model.)
- Does detection catch Google Meet in our Firefox profiles?
- Retention: nothing is pruned automatically as far as the docs say; `meeting delete` by hand,
  or a timer.
- Should `~/.local/share/voxtype/meetings/` be in, or excluded from, `home-backup`?
