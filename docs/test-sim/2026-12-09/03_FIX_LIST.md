# 03 — Fix list (2026-12-09)

The gaps from `02_COVERAGE.md`, ranked by priority. Each row has a stable ID. Phase 2b executes only the
rows approved, records them in `04_PLAN.md`, and leaves this file frozen.

## P1 — wrong or unsafe

### TS-1. WoW Forever's placeholders draw Retail spells (currency)

- **Closes:**
  - matrix rows 6, 7 and 8 (Forever), the Forever half of row 47, and the Forever note on row 9;
  - the clients-§5 and clients-§6 gaps in the standards check;
  - preview-mode, *Kept current*, **Currency**.
- **Evidence** (`01_INVENTORY.md` 1.4):
  - 8 of the 14 `C.PREVIEW_AURAS` ids are absent from Forever build 1.60.1.70938's `SpellName`:
    2825, 190456, 51514, 55095, 115804, 33757, 318038, 315584 (`core/Constants.lua:436-459`).
  - Two of their fallback icons, 1377132 and 462329, are no Forever spell's icon.
  - 21562 resolves to Prayer of Fortitude.
  - `C.TEXT_SAMPLE_AURAS.HELPFUL` is Ignore Pain, which Forever lacks (`core/Constants.lua:426`).
  - Retail is clean: 14 of 14 resolve on 12.1.5.70783.
- **Fix kind:** data, per client.
  - Add a Forever placeholder set: `HELPFUL`, `HARMFUL` and `ENCHANT`, each the same shape as Retail's.
    It must keep every property `tests/test_preview.lua:546` holds the debuff set to: every
    `C.DISPEL_TYPES` entry plus one untyped, one running out, one with stacks, one with no timer. The
    buff set keeps one Magic, one running out, one with stacks and one with no timer.
  - Pick the set once at file load through `NS.Compat.ForClient`. The seam loads before
    `core/Constants.lua` (`AuraMaster.toc`, core order), exactly as `defaults/Categories.lua` picks its
    seed lists (clients-§5).
  - Do the same for `C.TEXT_SAMPLE_AURAS`.
- **Candidate Forever ids**, each verified in the frozen Forever `SpellName` and, for the dispel type,
  `SpellCategories`:
  - **Buffs:** Power Word: Fortitude 1243, Power Infusion 10060 (Magic), Shield Wall 871, Well Fed
    19705, and a stacking buff to be picked against the same table.
  - **Debuffs:** Shadow Word: Pain 589 (Magic), Curse of Tongues 1714 (Curse), Devouring Plague 2944
    (Disease), Deadly Poison 2818 (Poison), Rupture 1943 (Bleed mechanic), Mortal Strike 12294
    (untyped).
  - **Enchants:** Windfury Weapon 8232, Flametongue Weapon 8024, Instant Poison 8679.
  - The literal fallback `icon` of each comes from the same build's `SpellMisc`.
- **Files:** `core/Constants.lua`; `modules/Preview.lua` and `modules/Style_Text.lua` only if they read
  the sets other than through the constant (today both read `C.PREVIEW_AURAS` and
  `C.TEXT_SAMPLE_AURAS`, `modules/Style_Text.lua:818-823`); `settings/Text.lua:303` reads the text
  sample the same way.
- **Characterization test:** `tests/test_preview_currency.lua`, a new suite. It joins `tests/run.lua`'s
  list and `docs/testing.md`.
  - It reads the `SpellName.csv.gz` of the newest `docs/spell-research/*-forever/raw/` and
    `*-retail/raw/` bundles through `io.popen("gzip -dc …")`, the way `tests/test_sample_names.lua`
    reads `git ls-files`.
  - It asserts every `spellId` of the running client's placeholder set resolves in that client's table.
  - `-- red under:` the shared Retail set on the Forever profile, where eight ids are missing.
  - A second case, under each kit profile, asserts that `Preview.AurasFor` answers that client's set
    and that the text sample is a spell the client has.
  - A falsifiable case plants a missing id and sees the scan catch it (testing-§12).
- **Smoke owed:** a new **FOREVER-16. Placeholder names and icons. Client: WoW Forever.** Its Result
  stays blank.
  - `/am test` on a buff, a debuff and an enchants-only container: every placeholder shows a Forever
    spell's name and its own icon, and none is a question mark or blank.
  - A debuff Icons container with *Dispel border* on shows each typed placeholder's edge, Bleed
    included. The Bleed edge also answers the unmeasured palette question.
  - CONT-19 and CONT-21 stay Retail rows, unchanged, and keep their sign-off.
- **Clients:** WoW Forever. Retail's set is unchanged.
- **Test churn:**
  - `tests/test_preview.lua:546` iterates whichever set is picked, so on the Forever profile it now
    reads the Forever set.
  - `tests/test_preview.lua:511` keeps reading `P.HELPFUL`.
  - `tests/test_pages_text.lua:170`, `:203` and `:662` read `TEXT_SAMPLE_AURAS` and follow the picked
    sample.
  - On Forever, Size to fit measures the Forever names, so an auto-sized Text box can change width
    there. Nothing pins that width per client.

### TS-2. Test mode draws no marker when LibKa0s is absent (anti-pattern #97)

- **Closes:** matrix row 36, and the standards-check row for *What is not a marker* and the no-Widgets
  load.
- **Evidence:**
  - Without `LibKa0s-Widgets-1.0` there is no strip (`modules/Anchors.lua:1219-1226`) and no drag strip
    (`modules/Anchors.lua:700-702`, `:732-733`).
  - `/am test` still runs through the library-absent slash stub (`settings/Slash.lua:488-520`), and the
    placeholders draw.
  - preview-mode: in "a load with no Widgets library … the header word, or a badge, remains the
    marker".
  - LibKa0s is vendored and can go missing (`tests/degraded_env.lua:3-5` names the ways).
  - The reach is low, but the rule is a MUST.
- **Fix kind:** a standard finding, fixed with a host badge.
  - While test mode draws a container's placeholders and `canDockStrip` answers false, show a small
    localized `L["TEST"]` font string on the preview extent's top edge, outside the block.
  - It lives in the container's chrome band (frame-layering-§2), ignores the parent's alpha, takes no
    mouse, and hides with the placeholders.
  - With the library present it is never built, so nothing changes for a normal install.
- **Files:** `modules/Anchors.lua` (beside `buildTestStrip`, a fallback builder);
  `modules/Container.lua:931` (the same call site); no new locale key (`TEST` exists,
  `modules/Preview.lua:260`).
- **Characterization test:** a case in `tests/test_anchors_teststrip.lua` on `tests/degraded_env.lua`.
  - Turn test mode on and run a visibility pass. Each container drawing placeholders shows a visible
    marker whose text is the localized TEST, and it is hidden again once test mode is off.
  - `-- red under:` no badge in the library-absent branch (today's `return nil`).
  - A second assertion, in the normal environment, that no badge is built while the strip is.
- **Smoke owed:** a new **DEGRADED-2. Test mode without LibKa0s. Client: Retail, then WoW Forever.**
  Rename `libs/LibKa0s` aside, `/reload`, then `/am test`: every container draws its placeholders with
  a TEST badge above them. Then `/am test off`, and put the folder back. Result blank.
- **Clients:** both.
- **Test churn:** none. The new cases are additive.

## P2 — a player-visible gap

### TS-3. The pandemic-window wash cannot be seen in test mode

- **Closes:** matrix row 12.
- **Evidence:**
  - `container.bars.pandemic` and `container.icons.pandemic` are `coverage = "engine-only"`
    (`settings/Bars.lua:220-223`, `settings/Icons.lua:132-135`).
  - The wash is created hidden and shown only by the engine (`modules/Style_Bars.lua:94-100`,
    `modules/Style_Icons.lua:57-61`).
  - A player who turns on *Highlight the pandemic window* and picks its color has nothing to judge it
    against until a fight.
- **Fix kind:** data, plus a fill path.
  - One placeholder per set carries `pandemic = true`: the running-out one, already at 4 s (Shield Wall,
    Rupture, Flametongue Weapon).
  - `Bars.FillPreview` and `Icons.FillPreview` show `am.pandemic` on that placeholder while the
    container's `pandemic` option is on, and hide it otherwise.
  - The window is invented, as the placeholder's timer already is.
- **Files:** `core/Constants.lua` (the flag on three rows per client); `modules/Style_Bars.lua`,
  `modules/Style_Icons.lua` (the fill); `settings/Bars.lua:223`, `settings/Icons.lua:135` (drop
  `coverage = "engine-only"` and its comment).
- **Characterization test:**
  - `tests/test_render_coverage.lua` becomes the pin. Once the exemptions are dropped, a fill that does
    not reach the preview fails the row. It goes red before the fill lands, because the exemption is
    gone and the preview side still does not move.
  - Plus a case in `tests/test_preview.lua`: with *pandemic* on, the flagged placeholder's wash is shown
    in `pandemicColor` and every other placeholder's is hidden; with it off, none is shown.
  - `-- red under:` FillPreview leaving the wash to the engine.
- **Smoke owed:** a new **STYLE-32. The pandemic wash on a placeholder. Client: Retail, then WoW
  Forever.** A bar and an icon container, *Highlight the pandemic window* on, `/am test`: the running-out
  placeholder carries the wash in the picked color and the others do not. Untick it and the wash goes.
  Result blank.
- **Clients:** both.
- **Test churn:** `tests/test_render_coverage.lua`'s exemption list shrinks by two, and
  `tests/test_preview.lua:546`'s composition check gains the flag.

### TS-4. A full container cannot be previewed (held state `full`)

- **Closes:** matrix row 25, and row 26's line spacing at any `perLine`.
- **Evidence:**
  - At most six placeholders ever draw (`modules/Preview.lua:160-170`, the set sizes in
    `core/Constants.lua:436-459`).
  - So a container set to wrap at `perLine` 6 or more never shows a second line in test mode.
  - A raid's worth of buffs, the container's real extent and where its followers end up cannot be seen
    before meeting them.
- **Fix kind:** a held **state** word, `/am test full`.
  - It turns test mode on, or keeps it on, with a larger placeholder count.
  - The aura type's set is repeated in order up to **16** placeholders, still capped by `maxAuras` and,
    on an enchants-only container, by its slots. It is deterministic, with no PRNG.
  - Plain `/am test` and `on` go back to the default set. `off` ends the mode.
  - The checkbox and the launcher keep driving the default set.
  - The count is session-only, beside `NS.State.testMode` in `core/State.lua`, and is reset when the
    mode ends.
- **Files:** `core/State.lua`; `modules/Preview.lua` (`placeholderCount` reads the held count;
  `SetTestMode` resets it on off); `settings/Slash.lua:390-404` (`TEST_WORDS` gains `full`; the usage
  line); `locales/enUS.lua` (the usage line and a "Test mode on, full containers" line, in the file's
  key order).
- **Characterization test:**
  - In `tests/test_slash_verbs.lua`: `/am test full` on a bar container with no cap draws 16
    placeholders. With `maxAuras` 4 it draws 4. With `perLine` 8 the extent is two lines tall.
    `/am test` afterward draws the default five.
  - `-- red under:` `full` printing the usage line and changing nothing.
  - A case in `tests/test_preview.lua` checks that the full set is the default set repeated, so it is
    the same on every toggle.
- **Smoke owed:** a new **CONT-38. A full container in test mode. Client: Retail, then WoW Forever.**
  - `/am test full` on the starter set: each container shows 16 placeholders.
  - Set a bar container's *Per line* to 8: it wraps into two columns.
  - `/am test` puts five back; `/am test off` ends it.
  - Result blank.
- **Clients:** both.
- **Test churn:** `tests/test_slash.lua:136`'s usage text and the help list (`tests/test_slash.lua:154`)
  if they pin the usage string.

## P3 — depth

### TS-5. Values at the edges: two-digit stacks and hours

- **Closes:** matrix rows 14 and 17.
- **Evidence:**
  - The largest stack drawn is 3. The longest time is 3540 s (`core/Constants.lua:436-459`).
  - Size to fit measures 99 stacks and `Style.TIME_SAMPLES` (`modules/Style_Text.lua:819-830`), but no
    placeholder ever draws them, so a player cannot see a two-digit stack in an icon's corner or the
    hour format of each time style.
- **Fix kind:** data, inside TS-4's `full` state only, so the default view is unchanged (CONT-19 keeps
  its sign-off).
  - The repeated rows past the default set alternate two edge variants: one at 12 stacks and one at
    7200 s remaining of 7200.
- **Files:** `modules/Preview.lua` (where the full set is built).
- **Characterization test:** in `tests/test_preview.lua`, the full set holds a row with stacks of 10
  or more and a row with 3600 s or more remaining, and an icon placeholder's stack text reads `12`.
  `-- red under:` a full set that only repeats.
- **Smoke owed:** a step in CONT-38: the 12-stack icon and the two-hour bar in each time format.
- **Clients:** both.
- **Depends on:** TS-4.

### TS-6. The Text running-out blink in test mode

- **Closes:** matrix row 11.
- **Evidence:** `container.text.expiringBlink` is `engine-only`, and the preview shows the color, never
  the blink (`settings/Text.lua:504-507`, `modules/Style_Text.lua:660-667`).
- **Fix kind:** a fill path. A preview-only alpha loop on the running-out placeholder's duration piece.
- **Recommendation: leave for later.** A loop on our own font string is not the engine's curve, so it
  could differ from the live blink. The color, which the preview does show, is the part a player picks.
- **Characterization test, if taken:** `tests/test_render_coverage.lua` with the exemption dropped.
- **Smoke owed, if taken:** a TEXT row.
- **Clients:** both.

### TS-7. Placeholder tooltips

- **Closes:** matrix row 40.
- **Evidence:** a placeholder has no aura, so it shows no tooltip, and *Tooltip position* cannot be
  judged in test mode (`modules/Preview.lua:125-132`).
- **Fix kind:** a fill path. On hover, while `behavior.tooltips` is on, `GameTooltip:SetSpellByID` at
  the container's `tooltipAnchor`.
- **Recommendation: leave for later.** It adds hover handling to frames that today take only hover
  passthrough (L-3), and `tooltipInCombat` cannot be shown anyway, because test mode ends in combat.
- **Characterization test, if taken:** a hover case in `tests/test_preview.lua` asserting the tooltip's
  owner and anchor.
- **Smoke owed, if taken:** a LAYOUT row.
- **Clients:** both.

## Side findings

None. No render bug or unrelated defect turned up along the way. The preview's own mechanics are sound
and pinned on both sides by `tests/test_render_coverage.lua`.

## Upstream items

None. The strip, its docking, the drag strip and the Sim major behave as their documents say, and this
addon builds no simulator. TS-2's badge is the host's duty under preview-mode. It does not concern the
library.

## Deferred carry-overs

None. This is the first `docs/test-sim/` bundle, and no release has recorded a
`## Preview and simulation data` answer yet.

## Trade-offs

- **One data set against many states.** The default sets stay as they are, signed off in CONT-19 to
  CONT-21. The larger and edge cases go behind a held state word (TS-4, TS-5) rather than into the
  default view, which would crowd the view a player uses to place a container.
- **Overflow without noise.** The full state is tuned to the default sizes: 16 bars of 220 × 18 are
  about 320 px tall, and 16 icons of 32 px are about 550 px in one line. That is enough to show a wrap
  at any `perLine` up to 8 without running off a 1080p screen.
- **Determinism.** Every set is a static table, and the full state repeats it in order, so screenshots,
  smoke rows and cases stay stable.
- **A scenario against a suite case.** No simulator is proposed. The thing the addon draws lives in an
  engine that takes only real auras, so a scenario could drive the gates and the class color but never
  the auras. Those paths keep their cases.
- **Per-client data.** TS-1 splits the sets per client at file load, as the seed lists do, rather than
  resolving names by spell name at run time. An id is checked once offline against the frozen DB2. A
  name lookup would drift with each locale.
- **Test churn.** Named per row above. The largest moves are `tests/test_render_coverage.lua`'s
  exemptions (TS-3) and the per-client branch in `tests/test_preview.lua:546` (TS-1).

## Open decisions

The run lead approves on the owner's behalf. Each decision carries a recommendation:

1. **Which rows to take now.** Recommended: TS-1 to TS-5. Leave TS-6 and TS-7 for later, with the
   reasons given in each row.
2. **The state word's spelling.** Recommended: `full` (`/am test full`). The alternative is `many`.
3. **The full state's count.** Recommended: 16, tuned to the default sizes above. The alternative is 20,
   to match the Advanced preset's container count, but it runs off a 1080p screen at the default bar
   height.
4. **Where TS-1's Forever stacking buff comes from.** Recommended: Claude picks it in Phase 2b against
   the frozen `SpellName`, and records the pick in `04_PLAN.md`.
