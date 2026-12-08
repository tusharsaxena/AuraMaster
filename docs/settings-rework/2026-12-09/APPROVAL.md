# Approval: Ka0s Aura Master settings rework (2026-12-09)

**Decision: approve-amended.**

The run lead's delegate wrote this approval on the owner's behalf, under the owner ruling in the
run plan (`Ka0sAddonsCommonTasks/docs/2026-12-09-ADDON_POLISH/00_PLAN.md`). It answers
`02_PROPOSAL.md` as written. The proposal files are not changed.

## What was checked

- The proposal's diagnosis was checked against the code. Bar style has seven groups
  (`settings/Bars.lua:27-28`: General, Icon, Background and border, Name text, Time text, Stack text,
  Pandemic). General → Blizzard frames is one line of two checkboxes (`settings/General.lua:139-154`).
  `container.name` and `container.enabled` sit unheaded together (`settings/Containers.lua:56-75`).
  Layout → Label's Justify and offsets carry no subgroup (`settings/Layout.lua:559-582`). The Bar
  style and Text style Icon tabs restate their tab (`settings/Bars.lua:174-187`), and so do Icon
  style's Border tab and Text style's Font tab (`settings/Icons.lua:28`, `settings/Text.lua:52`).
- The rules it cites were checked against the standard (v2.128.0): options-ui-§7 (no subsection
  restates its tab, one unheaded leading master switch), options-ui-§13 (at least two lines per tab,
  six tabs at most with a rail, and the U-07 first-tab rule, which binds a tab holding the entry's
  switch, identity and acts), options-ui-§15 (`MasterControls{ extra }`, at most two addon-wide,
  player-facing switches, appended after the last canonical row with `startsLine`) and options-ui-§16
  (one *Bar* tab per status-bar surface, the block order, a text tab named *Text*).
- The library was checked for the moves: `MasterControls` appends the host's extras
  (`libs/LibKa0s/OptionsComposeMaster.lua:171`), and a composed block takes `subgroup` from the
  spec, so a block without one draws no heading (`libs/LibKa0s/OptionsCompose.lua:292`, `:319`).

## The owner's four questions

- **Does it make settings easier to find?** Yes. The bar's whole look is on one tab, as in the
  standard, where it used to be split across two (D-1). The two Blizzard-frame switches move to the
  tab a player opens first. The Font tab that also held Glow and Dispel type gets a name that covers
  them. Layout → Label reads Show / Font / Placement, like every other text tab.
- **Does it keep every schema path?** Yes. Only `group`, `subgroup`, `solo`, `startsLine` and
  declaration order change, plus the locale keys that name a moved tab. No path, default, range or
  choice set moves, and no profile migrates. Per-page Defaults keep their blast radius, because no
  row changes `page`.
- **Does it break the standard or muscle memory for no gain?** It breaks nothing in the standard.
  It clears two SHOULD breaches (the seven-tab rail strip and the one-line tab) and several MUST
  breaches under options-ui-§7 (restated headings, an unheaded non-master row). The muscle-memory
  cost is real but contained. Background and border were a tab and are now the next two subsections
  on the first tab. The Blizzard-frame switches move one tab left. Font is renamed Text in the same
  place in its strip. Each move answers a cited rule.
- **Is it churn for its own sake?** No. Every move is tied to a finding with a rule behind it.
  Things that were already fine stay: the landing page, Profiles, Filters, Layout's first three tabs,
  the Text tabs on Bar style, Icon style's strip. The proposal also declines one change it could have
  made (folding Icon style's Border tab, T-5) and says why.

## Rulings on the open decisions

- **Q1 → (a), fold Blizzard frames into Master controls as its two extras.** Both rows are
  addon-wide, player-facing switches a player looks for next to *Enable*. That is two extras, the
  ceiling. Neither is a performance or simulator knob. T-2 is accepted: on a load without LibKa0s
  the rows stop drawing, as every composed row does, and the stored values still apply.
- **Q2 → (a), Enable this container leads alone (`solo`) and Name joins the renamed subsection
  *Name and what it shows*.** options-ui-§7 allows exactly one unheaded setting row, and that row is
  the master switch.
- **Q3 → (a), *Bar*.** options-ui-§16 names the tab. U-07's *General* is for a first tab that holds
  the entry's switch, identity and acts, and Bar style's first tab holds none of those: it holds the
  bar's look. The inconsistency with Icon style and Text style (T-3) is accepted, because each name
  says what its tab holds. G-2 stays recorded as a standard gap so the two rules get reconciled
  upstream.

## Amendments

1. **Fold side finding S-1 into Phase 2b.** Rewrite `locales/enUS.lua:899` (drawn by
   `settings/PresetPicker.lua:673`) from *Change it later on General > Presets.* to the
   options-ui-§21 form, *Change it later on the General page > Presets.* It is one player-facing
   string, the locale pass already touches it, and it names a page this rework changes. The
   unused-key case in `tests/test_locale.lua` covers the old key.
2. **Do not count S-2 as separate work.** PANEL-2 and PANEL-20 are rewritten under T-8 anyway. The
   new step paths must name the General strip as it will be after Q1: Master controls, Presets,
   Spell categories, Dispel colors, Skin.
3. **Keep S-3 and S-4 out of this rework.** Moving S-3's builder-drawn Filters headings onto the rows
   is an options-ui-§7 fix with no visible change, so it is not a layout move. File it as a GitHub
   issue on this repo, as `state:untriaged` with severity low, so it is not lost. S-4 stays a
   recorded standard gap (G-3), with no code change.
4. **Make each new strip-order case also pin the moved-row placement.** For each changed page, the
   Phase 2b case asserts the tab list. It must also assert that a moved row lands where the proposal
   puts it: `hideBlizzardBuffs` after the Test mode row and before the reset pair, carrying
   `startsLine`; `container.enabled` before `container.name`, carrying `solo`; Bar style's Spark rows
   after its Border block; and the Icon style Border rows with no `subgroup`. Each case needs a
   `-- red under:` comment that names the reorder it catches.

## Everything else

Everything else in `02_PROPOSAL.md` is approved as written: the layouts in section 2, the locale
key list, the Phase 2b scope and the gate. Phase 2b may proceed.
