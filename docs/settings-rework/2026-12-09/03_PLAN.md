# 03 — Plan: Ka0s Aura Master settings rework, Phase 2b (2026-12-09)

Phase 2b of `/dev-copilot:wow-settings-rework`, run from `02_PROPOSAL.md` as `APPROVAL.md` approves
it (approve-amended). The proposal files are frozen from approval on; only the ledger below moves.
The work lands on `feat/2026-12-09-addon-polish`, the run's branch, not on a branch of its own (the
run plan's fences). Commit subjects start `SR: `.

## The approved layout

`02_PROPOSAL.md` section 2, with Q1 (a), Q2 (a) and Q3 (a):

- **General:** `[ Master controls ][ Presets ][ Spell categories ][ Dispel colors ][ Skin ]`.
  `hideBlizzardBuffs` and `hideBlizzardDebuffs` are `MasterControls{ extra }`, after Test mode and
  before the reset pair, the first carrying `startsLine`. The Blizzard frames tab is gone; Presets'
  `before` names Spell categories.
- **Containers → General:** Enable this container leads alone (`solo`), then *Name and what it shows*:
  Name, Unit, Aura type, Style.
- **Layout → Label:** Show name label, then Font, then *Placement* (Justify, X offset, Y offset).
- **Bar style:** `[ Bar ][ Name text ][ Time text ][ Stack text ][ Icon ][ Pandemic ]`. Bar holds
  Size, Fill, Background, Border, then Spark. Icon's subsections are *Size and position* and *Border*.
- **Icon style:** strip unchanged; the Border tab's rows carry no subsection.
- **Text style:** `[ General ][ Text ][ Icon ][ Pandemic ][ Animation ]`; Font renamed Text. Icon's
  subsections as on Bar style.

## The owner's answers

- Q1 (a), Q2 (a), Q3 (a), as `APPROVAL.md` rules them.
- Amendment 1: S-1 folded in. `locales/enUS.lua`'s *Change it later on General > Presets.* becomes
  *Change it later on the General page > Presets.* (options-ui-§21).
- Amendment 2: PANEL-2 and PANEL-20 are rewritten under T-8, naming the General strip after Q1.
- Amendment 3: S-3 and S-4 stay out of this rework (below).
- Amendment 4: each new strip-order case also pins where the moved rows land, with a `-- red under:`
  comment.

## Claude's calls

- **The library-absent load keeps the two Blizzard-frame rows.** T-2 accepted losing them there. The
  rows are the host's own, not composed, so `settings/General.lua` registers them directly in the
  Master controls group when the hollow composer emitted none. `/am set hideBlizzardBuffs` keeps
  working on such a load and every degraded case that used the row as its host-row example stands.
  `tests/test_optionssetup.lua`'s composed-row count no longer counts rows the host hands
  `MasterControls` as extras. The standard does not say whether an extra survives a library-absent
  load (options-ui-§1 against options-ui-§15's hand-written-row clause), so this is recorded as
  standard gap G-4 in the run's gap file for the owner to rule on.
- **An extra keeps its own `effect`.** The master-row loop wrote `masterEffect[row.path]` over every
  row; it now keeps a row's declared effect when the map has none, so the two extras stay
  `effect = "none"`.
- **The picker footer's character budget moves from 45 to 48.** The S-1 wording is 46 characters.
  At the case's own 5.5 px per character that is about 253 px of the 284 px line; 48 is about 264 px.
- **The Filters tab case's per-page check uses Icon style.** It proved that each page keeps its own
  General tab, using Bar style; Bar style opens on Bar now.

## Side findings left alone

- **S-3** (builder-drawn Filters headings, options-ui-§7): owed as a GitHub issue on this repo,
  `state:untriaged`, severity low. This run makes no GitHub writes, so under the run lead's ruling it
  is recorded instead as a row in the run's side-findings file
  (`Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/plan-data/side-findings/AuraMaster.md`),
  with its evidence at `settings/Filters.lua:965`, `:985` and `:992`.
- **S-4** (the Containers Defaults tooltip addendum): recorded as standard gap G-3; no code change.
- **G-1, G-2:** standard gaps, as `02_PROPOSAL.md` records them.
- **G-4:** the library-absent extras, above.

## Ledger

| Step | What | Status | Commit |
|---|---|---|---|
| 1 | Plan (this file) | done | e15ded3 |
| 2 | Rows: Bars, Icons, Text, Layout, General, Containers | done | e15ded3 |
| 3 | Hooks: Presets `before`; no `afterGroup` anchor moved | done | e15ded3 |
| 4 | Duplicates: none | n/a | |
| 5 | Words: locale keys, `(Text style > Text)`, S-1 footer | done | e15ded3 |
| 6 | Tests: layout cases, strip-order cases, case inventory, badge | done | e15ded3 |
| 7 | Docs: settings-panel, smoke-tests, module-map, common-tasks, midnight-quirks, README | done | 0f937ad |
| 8 | Gate | done | each commit: luacheck 0/0, Retail and Forever runs green, spell-research pytest green |
| 9 | Side finding S-3 recorded (amendment 3) | done | SR: 03_PLAN records S-3 as a side finding |

## Smoke rows owed

Rewritten, owing a new sign-off: PANEL-2, PANEL-5, SETLAYOUT-1, SETLAYOUT-2, SETLAYOUT-5. New:
SETLAYOUT-10. Every other row that named a moved tab had its step path updated and keeps what it
recorded (`docs/smoke-tests.md` → *Pending sign-off*).
