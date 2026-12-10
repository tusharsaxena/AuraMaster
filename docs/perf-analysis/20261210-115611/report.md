# Report — 20261210-115611

What the client printed, copied from the debug console by the player on 2026-12-10 after
`/am perf finish` and `/am perf report`. The report, the run log and the dump line are unedited, and
the `HH:MM:SS | [Tag]` prefixes are kept: they are the capture's timestamps. The JSON record the
summary was built from is beside it in [`dump.json`](dump.json).

Debug logging was on during this run, so the run log carries the addon's own `[Event]`,
`[Lifecycle]`, `[State]` and `[Apply]` lines between the `[Perf]` ones.

## The report

The `/am perf report` summary. Neither bucket that fired declares a parent, so the report printed no
`(buckets nest: … — do not sum)` footer.

```
11:56:11 | [Perf] capture: 2026-12-10 11:54  (AuraMaster, schema 2, v1.1.0)
11:56:11 | [Perf] who:       Traxex-, level 48 Hunter Hunter
11:56:11 | [Perf] where:     Desolace
11:56:11 | [Perf] group:     solo
11:56:11 | [Perf] active:       23.4s    2984 frames   127.8 fps    7.83 ms/frame
11:56:11 | [Perf] suspended:    30.0s    4368 frames   145.8 fps    6.86 ms/frame
11:56:11 | [Perf] delta:                                                   +0.97 ms/frame
11:56:11 | [Perf]
11:56:11 | [Perf] bucket            calls   total ms       ms/s    max ms
11:56:11 | [Perf] unitSwap              5       0.08      0.004     0.018
11:56:11 | [Perf] visibilityPass        2       0.37      0.016     0.205
```

## The run log

Every other line in the buffer, in order. This is the capture's provenance (`performance-§7`): both
arms combat-gated, arm B recorded with the addon suspended, and no `/reload` or loading screen
between the arms.

```
11:54:27 | [Perf] run started — 2026-12-10 11:54
11:54:27 | [Perf] who:       Traxex-, level 48 Hunter Hunter
11:54:27 | [Perf] where:     Desolace
11:54:27 | [Perf] group:     solo
11:54:27 | [Perf] perf run STARTED — 2026-12-10 11:54
11:54:33 | [Perf] experiment A armed (addon active) — waiting for combat
11:54:54 | [Event] PLAYER_REGEN_DISABLED secret=false lockdown=false queued=0
11:54:54 | [Event] ADDON_RESTRICTION_STATE_CHANGED secret=false lockdown=false queued=0 type=0 active=1
11:54:54 | [Perf] Experiment A RECORDING — combat started
11:55:18 | [Event] ADDON_RESTRICTION_STATE_CHANGED secret=false lockdown=false queued=0 type=0 active=0
11:55:18 | [Event] PLAYER_REGEN_ENABLED secret=false lockdown=false queued=0
11:55:18 | [Perf] Experiment A ENDED — 23.4s, 2984 frames, 127.8 fps
11:55:33 | [Event] PLAYER_REGEN_DISABLED secret=false lockdown=false queued=0
11:55:33 | [Event] ADDON_RESTRICTION_STATE_CHANGED secret=false lockdown=false queued=0 type=0 active=1
11:55:34 | [Perf] addon SUSPENDED — inert
11:55:34 | [Lifecycle] stood down: added perf (holds: perf)
11:55:34 | [State] stand-down: hiding held until combat ends (holds: perf)
11:55:34 | [Perf] experiment B armed (addon SUSPENDED) — waiting for combat
11:55:34 | [Perf] Experiment B RECORDING — combat started
11:56:04 | [State] stand-down finished after combat: Blizzard frames and anchors restored (holds: perf)
11:56:04 | [Perf] Experiment B ENDED — 30.0s, 4368 frames, 145.8 fps
11:56:09 | [Perf] run finished — A 23.4s / 2984 frames, B 30.0s / 4368 frames
11:56:09 | [Lifecycle] stood up: released perf (holds: none)
11:56:09 | [Perf] addon RESUMED — events and frames restored
11:56:09 | [Perf] perf run FINISHED — saved; `Report` or `Dump` in the panel to read it, `/reload` to flush it to SavedVariables
11:56:09 | [Apply] applied 3 container(s)
```

## The dump line

The same line as [`dump.json`](dump.json), as it appeared in the console.

```
11:56:11 | [Perf] {"addon":"AuraMaster","buckets":{"unitSwap":{"calls":5,"maxMs":0.0177,"totalMs":0.0839},"visibilityPass":{"calls":2,"maxMs":0.2048,"totalMs":0.3650}},"context":{"character":"Traxex","class":"Hunter","group":"solo","level":48,"realm":"","spec":"Hunter","subZone":"","zone":"Desolace"},"fps":{"active":{"avgFps":127.7835,"frames":2984,"msPerFrame":7.8257,"seconds":23.3520},"deltaMsPerFrame":0.9672,"suspended":{"avgFps":145.8041,"frames":4368,"msPerFrame":6.8585,"seconds":29.9580}},"interface":16001,"label":"2026-12-10 11:54","schema":2,"source":"ingame","timestamp":1796883971,"version":"1.1.0"}
```
