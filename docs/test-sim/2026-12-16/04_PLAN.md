# 04 — Plan (2026-12-16)

Phase 2b of `/dev-copilot:wow-test-sim-mode-data` over this bundle's `03_FIX_LIST.md`. Files 01 to 03
are frozen from approval on; only the ledger below moves.

## Approval

The fix list was approved on 2026-12-16 by the owner's pre-release request ("update test/sim mode data
(we'll be releasing changes soon) for all addons that support it"), carried by the run lead of the
pre-release pass, as `03_FIX_LIST.md`'s *Owner approval* records. The work lands on the run's branch,
`feat/2026-12-16-pre-release`, not on a `feat/<date>-test-sim` branch of its own (the command lets an
existing branch the run was started on take precedence).

## The approved rows

| ID | Priority | Title | Clients |
|---|---|---|---|
| TS2-1 | P1 | Test mode's placeholders fade in through the library's fader | Retail, WoW Forever |
| TS2-2 | P3 | The stand-up fade seen in test mode: smoke rows and doc lines | Retail, WoW Forever |
| TS2-3 | P3 | A case for test mode held across a stand-down and stand-up | Retail, WoW Forever |

## The open decisions, answered

`03_FIX_LIST.md` decided all four itself (*Open decisions, decided*), and the approval carried them
unchanged: TS2-1 to TS2-3 now, the rest deferred; TS2-1's hide at once, recorded as a documented
deviation; the smoke IDs FADE-10 and FADE-11; no new state word.

## Claude's calls

- **The holder is built lazily, hidden, on the first preview** (`holderOf` in `modules/Preview.lua`),
  as the extent is, and kept: WoW never frees a frame. It covers the anchor (`SetAllPoints`) and takes
  no mouse, so the placeholders' hover rule (L-3) is theirs alone.
- **A stand-up with test mode held fades once, not twice.** When the anchor is itself fading in (its
  fader's `IsFading()` reads `"in"` as `Preview.Show` runs in the same visibility pass), the holder is
  shown at once: the anchor's fade is the one the player sees, and a second ramp on the holder would
  square it. TS2-3's case pins this.
- **The hide finishes the holder's fader before the plain `Hide`**, so a fade-in cut short by
  `/am test off` leaves no fade running on a hidden frame and the next start fades from nothing.
- **The layering note moves with the parent.** The placeholders are now children of the holder, so
  they sit at L+2 with the live buttons, and the holder at L+1 with the engine;
  `core/Constants.lua`'s tier table says so. No level is set, so no `LAYERS` entry is added.
- **The cases read the holder's alpha from its fader** (`W.FaderOf(holder):Alpha()`): the holder is
  built inside the switch, after any alpha recorder could be put on it.
- **`docs/data-flow.md`'s `modules/Preview.lua` citation moves** from line 264 to `Preview.Show`'s new
  line, with one clause on the holder; `tests/test_docs.lua` checks it.

- **TS2-3's falsifiability was shown in a scratch copy**, never in the repo: with `ApplyAnchorShown`'s
  stand-up planted as a bare `self.anchor:Show()`, the case failed on "the anchor fades in" (with the
  two existing anchor cases), and passed again on the real tree. It pins today's behavior, so it
  passed on its first run, as `03_FIX_LIST.md` expected.

## Left for later

From `03_FIX_LIST.md`, unchanged: TS2-4 (the currency suite's frozen Retail build, a seed-contract
matter for `/dev-copilot:validate-seeds`), TS-6 (the Text running-out blink in test mode) and TS-7
(placeholder tooltips), each for the reason that file gives.

## Ledger

| ID | Status | Commit | Smoke owed |
|---|---|---|---|
| TS2-1 | Done | 992ec4b | FADE-10 |
| TS2-2 | Done | 0188acd | FADE-11 |
| TS2-3 | Done | (this commit) | FADE-11 (TS2-2) |
