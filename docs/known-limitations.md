# Known limitations — Ka0s Aura Master

What this addon cannot do, or does differently from what a player might expect, and why. Most of it
follows from the 12.1 aura restrictions and the aura container engine (`docs/midnight-quirks.md`);
the rest are trade-offs the owner accepted, each marked where it was ruled on. Summarized in
`docs/ARCHITECTURE.md` → Known Limitations.

- **Units are player, target, focus and pet.** Party units 1–5 are deferred and tracked as a GitHub
  issue.
- **A weapon-enchant bar can come up with no name, and the fix redraws the whole container.** The
  engine names the bar after the equipped weapon once and never rewrites an unchanged enchant, so a
  name lost at login stayed blank until a `/reload`. The addon now turns each live container with
  enchant slots off and on again after every loading screen and when an equipped weapon's item data
  arrives (SP-AMX-01). That repaints the container's aura bars too, not only its enchants. A name
  whose item data has not loaded yet stays blank until it loads, when the reset runs again.
  `/am redraw` does the same flip by hand on every live container, any time (SP-AMX-02). Details:
  `docs/midnight-quirks.md` → *Weapon enchants*.
- **A profile copy or reset discards the player's own spell categories, without asking.** Profiles
  → Copy From and Reset Profile replace the profile wholesale, and `userCategories`,
  `userCategoryOrder` and `categorySpells` go with it. That is how those two acts have always
  worked and issue #10 did not change them — but it did change what is lost, from a set of
  Show/Hide states to categories the player named and filled themselves. Reviewed and **accepted by
  the owner on 2026-09-21**: the acts say what they do, and adding a confirmation to one of them and
  not the other would be worse than neither. Revisit if a player reports losing work this way.
- **The create form sits between the category picker and its spell list.** A player who only came to
  edit spells passes "Make a new category" on every visit. Accepted by the owner on 2026-09-21: the
  alternative is below the list, where sixty entries would hide it.
- **A claimed spell's `(also in N)` can be truncated away on the narrowest panel.** The claim now
  rides the entry's own row — `(X) [icon] Renewing Mist (119611) (also in 1)`, LibKa0s v1.49.0's
  entry `suffix` — with the claiming categories named in the entry's tooltip. At two columns word
  wrap is off and the client cuts the tail, and the library's truncation order is the suffix first,
  then the id, then the name's tail. The budget is real: `0.43 × 520 − 16 = 207.6px` of label at the
  icon style's 520px floor, which at LibKa0s's published rule of thumb of ~4.5px a character (its
  figure; nothing here measures a font) is about 46 characters, while a long row such as
  `Ancestral Protection Totem (207399) (also in 1)` is 47. So at the floor that row shows
  no `(also in 1)`. **Accepted**: this is the library's documented degradation and the tooltip still
  names every claiming category. A wider panel buys it back at about 8 characters per 100px.
- **Categories are created only on General → Spell categories.** Filters → Categories, where a player
  is most likely to be thinking about categories, shows them and links to their spells but offers no
  way to make one. Accepted by the owner on 2026-09-21.
- **A Text line of several pieces cannot be centered as one line.** A line is a chain of font strings
  the engine writes secret, so the chain's width is never readable, and no addon code runs when the
  engine rewrites a piece in combat. A multi-piece template set to Center is therefore STACKED: one
  centered row per field, its plain literal pieces not drawn, the rows fixed in place (an empty field
  keeps its row) and the box grown to fit them (`Style.Text.Stacked`, `Style.Text.StackHeight`;
  feedback #1). The Text section says so under Placement.
- **A Text line cannot be colored by its aura's dispel type.** No engine binding colors a font string by
  dispel type (`SetDispelTypeText`, `SetSpellName`, `SetApplicationCount` take no color;
  `SetDurationText`'s color curve runs over time), the dispel-keyed color map exists only on
  `AddDispelTypeTexture`, which takes a Texture, and addon code can neither read the type nor touch a
  button in combat. The Text section offers three opt-in stand-ins instead (Font → Dispel type,
  feedback #7): the `$dispeltype$` word colored by a `|c` escape in the engine's own text map, and a
  backdrop and an edge the engine tints (`modules/Style_Text.lua`).
- **A glowing Text container runs extra aura engines, and its ring is a copy that can part from
  its main** (text glow, glyph glow addendum 2026-10-16). The engine writes each field into one font
  string of ours, through a binding with one target, from the secure side, and in combat the button's
  strings refuse every addon call, so no addon code can copy the live, secret text. The Slug outline
  is always black and takes no color. So a container with Glow on builds `C.TEXT_GLOW_TWINS` (4) twin
  engines beside its main (`modules/Container_Twins.lua`), each with the main's unit, groups, view and
  layout, moved by Thickness × a ring direction plus X offset and Y offset and drawn under the main in the
  glow color; each twin's shadow, in the same color, is the ring's opposite point. Each twin is a
  whole engine with its own `UNIT_AURA` work, so a glowing container does five engines' work for one
  line. The owner's probe ran eight twins with no framerate drop; a perf run on the shipped four is
  still owed. A twin sorts with the same comparator as its main, so a sort tie broken differently
  would put a copy under the wrong aura; the probe never saw one. A twin's loop starts when its own
  button is dressed, so a Pulse or Bounce can run a few frames out of phase with its main. A twin
  draws without the outline and chains its pieces by that font's own padding, so its pieces keep the
  main's spacing; if the client widens an outlined string, the whole ring sits half the difference
  off center, the same on every piece (smoke TEXT-36). A twin's duration takes no curve, so under
  Pandemic-window Blink the main's time blinks off while its glow stays lit, and in the off phase a
  glow-colored ghost of the digits shows where the time was (smoke TEXT-34; the twins design note,
  Q2, keeps the spec's no-curve default over a blink curve in the glow color). Under Size to fit
  nothing clips. Under a hand-set Width and Height each twin clips at its own box, which moves with
  its text, so a twin's own copy is never cut past where the main's text is cut. Only the paired
  shadows, which draw twice the Thickness back from their twin's text, outside that twin's box, are
  cut, by up to twice the Thickness (12 px at 6): the left, down, down-left and up-left points. So
  the live trim is lopsided: with a Height of one line, the up and up-right copies stay whole above
  the line while the up-left point is cut, and below it the down-right copy stays whole while the
  down and down-left points are cut. X offset and Y offset move the twin's box with its text and its
  shadow, so they add nothing to that cut. A placeholder's copies are cut only by the element's own
  box, which does not move with them, so at an edge the preview can show less of a copy pushed past
  it, and more of the ring's far side, than a live line does. An empty field is empty on its twins
  too, so it draws no glow. Size to fit, the element size and the drag strip ignore the ring, as
  they ignore the shadow.
- **A border style other than Solid redraws a live button only when the button is rebuilt.** Its
  backdrop does arithmetic on the button's size, which reads secret once the engine has laid the button
  out, so a new texture or thickness is applied on a new button, a rebuild or a `/reload`; its color
  changes at once, and Solid redraws at once (`Style.ApplyBorder`, B2-3). The Border style tooltip says
  so.
- **A Text token can be used once, the duration tokens must sit together, and there is no caster
  token.** The engine has one binding per field (one spell name, one stack count, one dispel type, one
  duration text whose format holds every duration value); it has none for the caster
  (`modules/TextTemplate.lua`).
- **A Text animation cannot start, stop or change in combat.** Every call on an engine button's
  objects is refused in combat; loops are built and played at dress time and keep running, and a
  change made in combat applies with the deferred restyle (`docs/midnight-quirks.md`).
- **Spell-id filters apply only to buffs on units you can assist and debuffs on units you cannot**
  (Blizzard's `CanApplyIdentityCandidateFilters`). Where they do not, a container draws the view its
  Where spell lists don't apply setting picks (filter situations, 2026-10-02; at the top of the
  Categories tab since item 020): every aura once (the default), honoring
  Cast by, Duration, Maximum duration and the Blizzard, Dispel and Who cast it rows set to Hide, or only the
  Blizzard categories set to Show. Neither applies spell categories, Uncategorized or the Overrides
  lists. With "Only Blizzard categories" a container built only on spell categories shows nothing on
  a hostile target, and a `NeverSecret` aura (Sated, Exhaustion) claimed only by a spell category is
  not drawn there either, although Blizzard would apply its id. "These filters can never match
  anything" speaks for the spell-list views only: it never reads the Where spell lists don't apply settings, so a target
  or focus container it warns about can still draw every aura once where spell lists don't apply. `FilterCompiler` emits a warning per
  container where that bites (`identityWarning`, `modules/FilterCompiler.lua:418`), rendered in orange
  in the Filters section, Categories and Overrides carry a NOTE pointing to Where spell lists don't
  apply, at the top of the Categories tab, and that section says what the every view cannot honor (`docs/midnight-quirks.md`).
- **Every aura, once draws nothing extra in "Only auras without a duration" mode.** That mode is
  built from spell ids, which Blizzard drops where spell lists don't apply, so a target or focus buff
  container in it that hides a category gets a remainder group that matches nothing there (filter
  situations S1), and its other groups keep their blizzard view: Every aura, once draws exactly what
  Only my Blizzard categories set to Show draws (SI-06). Both Who cast it rows set to Hide do the same.
  Its Where spell lists don't apply section says so.
- **On a target or focus BUFF container, Uncategorized set to Show no longer rescues an unlisted
  aura.** That row's group carries an `excludeSpellIDs` of the categorized union as its only
  constraint whenever another category is Hidden, and a target's hostility is dynamic while the plan
  is compiled once — on a hostile target the engine discards the ids and the group degenerates into
  "every buff", superseding the catch-all and defeating every Hide on the tab. The compiler
  therefore emits the group only where the ids are CERTAIN (`FC.IdsMode` is `"always"`: buffs on
  the player and pet), and the same gate runs in `FC.ExplainSpell` so the Filters section never claims a
  rescue the plan does not contain. Accepted deliberately by the owner (issue #11, 2026-09-20):
  losing a niche rescue on one unit beats defeating every Hide by default. The debuff side answers
  false on every unit for the same reason, which is what keeps issue #11's CC lists from
  re-opening fix round 3's failure.
- **Three crowd-control spells are missing from the shipped `hardCC`/`ccRoot`/`ccSnare` lists.** The lists are
  derived by `tools/spell-research/research.py` from the client's own DB2 tables, and five abilities
  sit where that pipeline cannot reach: Repentance (20066), in none of the four pool sources for the
  build; Axe Toss (89766) and Seduction (6358), on a pet skill line with ClassMask 0, which the same
  test that excludes professions and mounts throws away; and Earthbind Totem (2484) and Earthgrab
  Totem, whose totems carry no mechanic and whose auras no matching name — those two now ship by
  hand (Earthbind 3600 on CC Snare, Earthgrab 64695 on CC Root, owner 2026-10-04). The KNOWN GAPS comment
  above `hardCC` (`defaults/Categories.lua:328`) records each one and why rather than papering over it. A player who
  wants any of the other three adds it by id on General → Spell categories, which is a profile-wide edit
  every container picks up.
- **"Only auras without a duration" is learned, not filtered.** The engine has no such filter; the
  addon excludes every spell it has seen carry a duration, learned from player and pet buffs while
  auras are readable (`modules/TimedSpells.lua`). A timed buff never seen out of combat shows once;
  the set only grows until `/am forgettimed`. Because only buffs are scanned, the mode narrows
  nothing on a debuff container.
- **Settings changes wait for secrecy and lockdown to lift.** The player is told once per deferral,
  and the line names the cause: "…will apply when combat ends." under lockdown, or "…will apply once
  aura information is available again (after the encounter, key or match)." when secrecy alone holds
  the change. A stretch announced as combat that secrecy still holds afterwards says so once more, on
  the next held change and never on the `PLAYER_REGEN_ENABLED` edge itself, whose order against
  `ADDON_RESTRICTION_STATE_CHANGED` is unverified. Writes that apply no container never wait: the
  master enable, visibility, lock and alpha run the visibility pass at once, and a rename and the
  session toggles queue nothing. The Blizzard-frame toggles queue nothing either, but reparenting
  waits for lockdown to lift: a toggle in combat prints the combat line, under the same
  once-per-stretch rule, and applies on `PLAYER_REGEN_ENABLED`. The notice is only for the
  player's changes. What the addon queues for itself waits just the same but prints nothing: a
  class-swap re-apply, a learned timed spell, the startup build after a reload in combat, a perf
  resume (`RequestApply(id, true)`).
- **A container deleted or switched away in combat, or while aura information is withheld (an
  encounter, key or match), draws nothing until that ends, and is torn down then.** Its frames stay
  parked in the meantime. Creating and deleting from our own surfaces are refused in combat instead;
  Reset all, like Reset Profile, takes this parked path.
- **After a profile switch, copy or reset in combat, a container whose id the new profile shares
  draws nothing until combat ends** (or, while aura information is withheld, until that ends). Its
  engine was built for the old container, so it stays parked rather than show stale auras under the
  new container's name, and the deferred apply rebuilds it. The same goes for a container a Create
  or Duplicate adds under an id the profile change just retired: while aura information is withheld
  out of combat it draws nothing until that ends.
- **The schema v3 migration can widen what an already-narrowed container draws.** A container that
  used the old three-state model's exclusive Whitelist (only Defensive cooldowns shown, say) keeps drawing
  only Defensive cooldowns after migration — every other category of its aura type becomes Hide (`E-8`,
  `docs/schema.md` → Migration path). But an aura in **no category at all** now shows too (rank 5),
  where the old exclusive Whitelist excluded it, because the two-state model has no way to express
  "only the categories I named" on its own. The fix is `Uncategorized = Hide` (batch 7, `U-1`..`U-5`,
  restored to debuffs in fix round 3) — a player who notices new, uncategorized auras appear in a
  container that used to be narrow should look at Filters → Categories and set that row to Hide. On a
  debuff container this row means only that: its Show side does not contribute a group of its own, so
  it is Hide-only in practice, exactly reproducing the retired per-container **"only these
  categories"** toggle it replaced (batch 7 fix round 2). The reason is no longer "`Cat.HARMFUL` has
  no `spells`-kind category" — it carries `hardCC`, `ccRoot` and `ccSnare` (one `softCC` until schema v12) as of issue #11 — but that
  `FC.IdsMode` is never `"always"` for a debuff container: the engine discards debuff spell ids on
  the player and pet outright, and may discard them on a `target` or `focus` the moment the unit is
  friendly, so the group that Show would contribute could arrive carrying nothing at all.
- **A change of shape rebuilds the engine.** A different group count, enchant slots appearing or
  going, toggling hide-permanent enchants, a style switch, or a growth change that moves the corner
  the engine is pinned at (Grow horizontally or vertically, its own or inherited from the container
  it follows; the engine cannot be re-anchored after its first group) retires the old engine and
  creates a new one; WoW never frees a frame, so
  each such change leaves one hidden frame for the session.
- **Preview elements are addon-owned frames**, dressed by the same `Style` code but laid out by
  `Preview.Offset`'s arithmetic rather than by the engine. Like the live buttons, they hold the
  mouse's hover unless the container is click-through or shows no tooltips (`Style.TakesHover`), and
  they take no clicks. A world unit's tooltip appears only when no mouse-enabled frame is under the
  cursor, and the aura tooltip is the engine's own `AuraButtonTooltip`, not `GameTooltip`. So only
  the hover stops that bleed; strata cannot (L-3).
- **Class colors follow the container's unit, snapshotted per apply.** After a target, focus or pet
  swap under combat lockdown or while auras are secret, a class-colored container keeps the previous
  unit's class until it re-applies. Under lockdown alone (open world, auras readable) that happens
  on `PLAYER_REGEN_ENABLED` (`ReapplyStaleClass`). While auras are secret it happens when the
  restriction lifts, since engine buttons cannot be re-dressed until then. That residual is ratified
  by the `options-ui-§17` row in `docs/ARCHITECTURE.md` → Documented deviations.
- **A user category's key is unique within the account, not across accounts.** `Cat.NewUserKey` draws
  ten base-36 characters from a Lehmer sequence seeded per client from the player GUID, the clock and
  the profiler, and then refuses any key `Cat.UserKeysInUse` finds anywhere in the account — so within
  the account uniqueness is a guarantee and it is the scan's doing, not the generator's. Across
  accounts nothing can check a key an account has never seen, so it is a very small probability rather
  than an impossibility. Keys travel: a container copy, an AceDB profile copy, and import/export when
  it exists (issue #9). The import half of #9 must therefore RE-KEY a record whose key the importing
  account already holds rather than trust that keys cannot collide.
- **Deleting a user category sweeps the stored profiles one at a time, and is recoverable rather than
  atomic.** `Cat.DeleteUserCategory` clears `filter.categories.<key>` and the spell list from every
  container of every stored profile through `Database.EachProfile`, each profile inside its own
  `pcall`, and runs the sync unconditionally afterwards. A profile whose stored table is malformed
  therefore keeps its own leaves while every other profile is cleaned. That is a real outcome and not
  a failed delete — the record, the definition, the schema row and the template key are all gone, and
  what survives is inert — so the act returns the refusing-profile count third and the panel's
  confirmation says so, leading with what went. A profile holding a record of its OWN under the key (a
  profile copy) is skipped deliberately, which is what keeps a copy's category alive when the original
  is deleted. `Cat.ForgetUnusableUserRecords` does not yet carry that count out the same way: it sums
  the leaves cleared and discards each sweep's failure count, so a profile that refuses ITS sweep
  reaches `NS.Debug` and nothing else.
- **A frame anchor needs a global name.** The picker walks up to the nearest named ancestor
  (`FP.NamedAncestor`, `modules/FramePicker.lua:34`, over LibKa0s-Widgets' `FramePickTarget`); an unnamed frame cannot be re-found after a `/reload`.
- **While unlocked, a container flush with the screen edge on its handle's side is pushed in.** The
  anchor's clamp rect takes the handle in, so the handle can never be dragged off the screen
  (`Anchors.UpdateHandle`). Since PS-AM (LibKa0s#120) the clamp follows the side the library placed
  the strip on, flipped under the block included (`handle:Side()`). A container dragged against the
  top edge that grows down can therefore sit 20px lower (the 18px strip and its 2px gap) until
  `/am lock`. A handle wider than one element (only on an element too narrow for its marks and a
  readable label, such as one icon, batch 11 T11) is centered on it, so it reaches half its overhang
  past each end and pushes a container in from either side edge by that half. Locking puts it back,
  and the stored position never changes. The strip's close mark (X, batch 8 CX-3) widens it by the X and a
  matching reserve on the other side, so the label stays centered, and a shown name label pushes the
  strip further out by the label's height plus the gap (D6); both count in the clamp, so the push
  grows with them.
- **A container attached to a named frame cannot be dragged** (issue #22, out of scope). It follows
  its frame; move it with the X/Y offsets on Layout > Position and growth, or set Attach to back to Screen. A
  screen container and one attached to another container drag, out of combat only; no drag starts in
  combat, and one under way when combat starts attaches nothing at the drop (an attached one goes back
  to its parent once combat ends).
- **An attached container can jump to the cursor when its drag starts** (issue #22). Before it moves,
  `Snap.BeginDrag` hangs its anchor from UIParent where its left and bottom edges read. Hung from a
  parent's engine that holds auras, those edges read secret, so the anchor is centered under the
  cursor instead. The cursor is on the strip, which sits outside the block (past a shown name label,
  and wider than a narrow element), so the jump is up to the distance from where you grabbed the strip
  to the anchor's center: on a 16 px bar about 28 px, or 48 px with the label shown, more than the
  bar's own height. The drop is unaffected: it attaches, or detaches at
  wherever the anchor was let go. Its rest does not read either, so no other pair, of that parent or of
  a container beside it, is picked until the cursor has moved more than 24 UIParent units (`C.SNAP_RADIUS`, DD-16R): a let-go
  right after the jump snaps back on its stored pair rather than re-pairing by the jump's offset. The detach leeway cannot measure such a parent either, so it holds
  while the cursor has moved less than 128 UIParent units from where the drag began (below).
- **A container whose engine reads secret, and whose strip does not show or read, is measured by its
  first element while you drag onto it** (issue #22, addendum A10). The snap measures every container
  by its one-element drag-handle strip, populated or in test mode alike (next entry but one), and the
  strip hangs from the container's anchor, which reads where an engine holding auras does not. Only
  when the strip is hidden or does not read does the snap fall back to `Snap.TargetRect`: the frame a
  follower would hang from (`Anchors.HangFrame`) or, where that engine reads secret, the container's
  anchor, one element where its first aura sits, with its name label. The dots and the box then sit
  on that element, and a drop near the far end of a long populated container finds nothing in range;
  drop near its start.
- **A container whose position reads secret cannot be dragged onto** (issue #22, owner report
  2026-10-03). After a reload, a container attached to another can keep reporting its position as a
  secret value after its parent has become readable again, until it is itself re-anchored. A drag's
  start now re-places every such container, parents first (`Snap.RefreshUnread`), out of combat. One
  whose parent's engine is laying out secret auras right now (in an instance, in combat) still reads
  nothing, so it is no target and a hold on it shows a lone dot, until that changes.
- **A container wider than its parent aligns backwards by thirds** (issue #22, addendum A7). The
  pair a drop picks comes from the dragged container's center over the parent's side cut in thirds,
  so the pair picked can differ from the flush edge the child rests on. For a child more than about a
  third wider than its parent the center sits past the parent's middle on the far side of the edge it
  lines up with: placed by the end pair (right edges flush), its center is over the parent's first
  third, so letting go there picks the start pair, and placed by the start pair (left edges flush) it
  picks the end pair. A child up to a third wider than its parent has its center over the middle third
  either way, and picks the middle pair. Drop it with its center over the third of the pair you want,
  or set the pair on Layout > Position and growth. Picked up and let go where it rests, it keeps its pair either way.
- **The dots mark the strips, not always the exact join** (issue #22, addenda A8, A10, A11). The
  side, its third, both dots and the leeway are measured on each container's drag-handle strip (or,
  where the strip is hidden or does not read, its block with its name label), the parent's strip with
  each edge on a side it grows toward taken out to its block's far edge (A11: the bottom growing down,
  the top growing up, the right growing right, the left growing left). The drop attaches by the
  blocks' points: `Anchors.Place` hangs the child's block on the parent's hang frame and pushes it out
  past the strips and labels between. So across a growth side the dots sit where the child lands, and
  a pair along that side's length is a pair of the block's. A strip is one element long and sits on
  its block's before side (above a block growing down), so elsewhere the child can land off the dots:
  - **Along a side, at its before-side end, up to a strip off.** For a parent growing down,
    its left and right sides run from the bottom of its block to the top of its strip, so the dot of
    a pair on the before-side end (TOPRIGHT, say) sits on the strip's corner, about 20 px (the strip
    and its gap) above the block's, and the middle pair's half that. The end pair, on the growth side,
    is the block's. Where the strip reads but the parent's engine reads secret, its block is its first
    element (the entry above but one), so its growth sides reach only that element. A child dragged
    off such a parent, its own, is measured on the parent's strip alone (the first element is not
    where it hangs), so below that parent another pair is picked only within about 24 px of the
    strip's bottom, and let go further down it snaps back; its other sides re-pair as usual. Set the
    pair on Layout > Position and growth, or drag it in test mode.
  - **Across the before side, one element off, and overlapping.** A drop above a parent growing down
    gives a free pair (BOTTOM to TOP, say) that Place sets on the child's ANCHOR, its first element,
    pushed past the parent's strip and label. The child's dot was on the bottom of its own strip, which
    sits above that first element, so on the drop the child moves up by about one element plus the
    strip gap. A follower flows like its chain root (L-6), so above a parent growing down it grows
    down too, and its further elements land over the parent: the before side suits a container that
    shows one aura at a time.
  - **Overhang.** An Icons container with no set per-row count (or one per row) has a strip that often runs wider than one element, by an amount that follows the length of its name (a row of a set count spans its whole row instead, 2026-11-17), so for a middle or end
    pair the child can land sideways of what the dots showed: by half the difference between the two
    overhangs for the middle pair, by all of it for the end pair (a 36 px icon parent whose strip runs 64
    past its block, under a 36 px icon child whose strip runs 44 past, lands 10 px or 20 px off). The
    start pair, between two containers whose strips fit their blocks, lands in line with the dots. Nudge it with X/Y on Layout > Position and growth. Joining on the strips, or
    measuring on the blocks while drawing on the strips, is a change to attach geometry for the owner to
    decide.
- **In test mode, a container attached to another hangs from that container's preview extent.** A
  previewing container's engine is disabled and keeps a stale rect, so a container attached to it is
  re-placed onto a frame of ours sized to its placeholder block (`Preview.Extent`), where it sits as
  it would beside real auras; ending test mode puts it back on the engine. Its strip sits above its
  own block, in the room its seam makes (batch 10 F1, F2), so it covers none of the parent's
  placeholders, and it is still raised above them. That raise is a frame level: a parent set to a higher strata still draws over it. Test mode ending in combat re-places nothing
  (events-frames-taint-§2): the attached container stays where it was until the first visibility
  pass after combat.
- **Any pair of anchor points is allowed, and an odd one can overlap** (batch 11 G1, G5). A
  container attached to another joins it by two absolute points, and nothing is refused: a pair that
  puts the child over its parent, or has it grow back across it, is drawn as asked ("if it looks
  weird, it's on the user"). Only a pair that is one of batch 9's nine sides under the parent's growth
  gets the seam gap, the chain's spread for the strips and labels, and the side push
  (`Anchors.AttachEdge`); any other pair is placed at its X/Y alone, so its strip and label can overlap
  its parent's. The one exception is a pair that puts the child flush outside its parent's before side
  (the side its lines start from), which is moved out past the parent's strip and label (DD-10). Picked points are absolute: flipping the chain's growth mirrors an Automatic point and
  leaves a picked one where it is.
- **Schema v11 can move a follower that was on the old default side** (batch 11 G4). A stored
  `after-start`, which schemas v9 and v10 stamped on every attachment, becomes Automatic and takes
  G3's default: a Text follower justified Center, or to the end its lines grow toward, moves to its
  parent's center or that end, and an Icons or Bars follower under a Text parent justified Center
  moves to the center. Any other side was converted to the points it sat on and does not move. Pick
  the two points on Layout > Position and growth to put one back (`docs/schema.md`, v11).
- **Nothing on screen marks where two containers join** (batch 11 G6). Batch 9's gold diamond at the
  join is gone at the owner's request. The join is named by the strip's tooltip while unlocked
  ("Joined to the *point* of '*parent*'") and by the Layout > Position and growth joins line, and
  `/am diagnostics` prints the two points and the side they make (`join=`).
- **A chain spreads out while its strips show, and closes up when they hide** (batch 10 F1, F2).
  Every strip sits above its own block (below it growing up), in its own column, so a follower
  attached below its parent sits one strip row (20px) further along while unlocked, and one more
  while its name label is on, locked or not. The container moves on screen when you lock or unlock;
  its stored offsets do not change. A lock or unlock in combat re-places nothing until combat ends.
  Test mode spreads the chain only while unlocked, since a locked addon shows no strips. A follower
  on the parent's Right (growing right; Left growing left) is pushed along the chain past the
  parent's label row while that label is on, locked or not, and past its strip row while the
  parent's strip is wider than its element (F4). The label's text width is not read (the label can
  sit on secret geometry), so the label row counts even when the name fits the parent's element,
  and whatever the follower's own alignment, so a follower at the parent's bottom end moves too even
  where nothing would meet. A follower on the other side is never pushed, since the parent's strip runs away from it. A
  strip wider than its element still runs over whatever lies beside its column in the direction its
  lines run; only a narrow element's strip can be (batch 11 T11), and an Icons row of a set count is
  as wide as its whole row, so its strip spans that (2026-11-17) and pushes no side follower.
- **A long container name is shortened on its strip.** The strip is as wide as its container's
  element (batch 11 T11), so a name that does not fit between the marks ends in "..." there, the TEST
  tag kept whole after it; the strip's tooltip title and the name label show it whole. An element
  narrower than the marks, the pads and 40 px of label (one icon, for example) keeps the strip's
  natural width instead, so its name still reads, and that strip runs past the element. An Icons
  row of a set per-row count counts as its whole row's width here (`Anchors.RowSpan`, 2026-11-17),
  so its strip spans the row and runs past nothing; only an Icons container with no set count, or
  one per row, keeps the one-icon width.
- **The strip's X turns a container off at once, with no confirmation.** One left click writes
  `container.enabled = false` (batch 8 CX-3); the tooltip and a chat line point at its Enable this container
  checkbox on the Containers page (`/am set container.enabled true`, with it selected, works too). There is
  no undo on the strip itself, and a container that others are attached to takes its followers with
  it, as unticking Enable this container does. A drag that starts on the X moves nothing.
- **The name label is not clamped to the screen.** Only the drag strip is (batch 8 NL-2). Clamping the
  label would move the container whenever the label is turned on, so a locked container flush with
  the edge on the label's side can show its label partly off screen. On a container attached to
  another the label sits on its own block's before side, as a root's does (batch 10 F3), in the room
  its seam makes; its X/Y offsets move it, and a moved label can meet a neighbor, since the seam
  makes room only for the label's own row. A long name overruns a narrow element,
  since the label does not wrap: past both edges when centered (the Bars and Text default, batch 9
  E7), otherwise away from the edge it is justified to.
- **Size to fit sizes a Text container once, not per aura** (batch 8 AS-2). The engine draws every
  element of a group at one size and aura names are secret in combat, so the size comes from the
  placeholders, the sample names and the worst-case durations. A live name longer than those is not cut
  (batch 9 TX-1, E8): under Size to fit the element's frames do not clip, so the line draws in full
  from its justify point past the box, both ways when centered. That overflow can run over an icon on
  the side it grows toward and, in a horizontal row, over the next element; the layout, the outline
  and the drag strip still use the fitted box. For the same reason a Bounce at Justify vertical Top,
  which gets no headroom, rises above the box instead of being cut there. A hand-set Width (Size to
  fit off) cuts at the box as before. A font that has not loaded yet measures nothing, so the first apply after login can
  use the stored Width and Height and the next one sizes to fit. Defaults in the Text section turns Size
  to fit on (the template's value); Text containers stored before schema v8 keep it off (D7). Size to
  fit is Text-only (batch 9 E6): a bars or icons container stores no value of its own (schema v9
  removes the one an early v8 build stamped), so one switched to Text later starts with it on.
- **`/am diagnostics` cannot always name what a container shows** (batch 8 DG-2, DG-3). While auras are
  secret it reads no aura and calls nothing on an engine button, so `shown=?` and the per-group
  frame count are all it prints. Out of combat a button's shown state can itself be secret (batch 9
  DX-1), so a group can read `shown=?` or `shown=2+1?` and a button be listed as `shown=?`; and a
  button's aura id may still be out of reach, so a shown line can carry only the name or the icon, and the `predicted:` verdict is the addon's own
  reading of its spell lists, not the engine's answer. The report appends to the console, whose
  3000-line buffer can push older trace lines out. While the addon is disabled or stood down it
  builds no container, so after a login made while off the `[Plan]` lines are predictions only,
  and once built they are from the last apply; the header says which (batch 10 F8).
- **A centered or end join on a parent several elements across moves with the parent's aura
  count.** A join on the parent's center or end side is held steady while the parent is empty only on
  an axis where the parent is exactly one element across (batch 11 T9), or across a row of a set
  per-row count, which counts as its whole row whatever it shows (2026-11-17). Where the parent is several
  across otherwise (a column of icons several columns wide, or a row with no set count, under a centered follower), its center really does move as auras come and
  go, and while its engine is empty that center is the middle of the engine's 1x1 rect, half a unit
  behind the parent's start once the lead is taken back, so the follower sits over the parent's start. Pick the start-side point on that parent to keep the follower still.
- **A container joined to the side of another closes in when that parent is empty** (ruled by the
  owner, 2026-09-26). A side join (ahead or behind: say the parent's Bottom right against the
  follower's Bottom left) is not held steady along the axis it runs on, even on a parent one element
  across (batch 11 T9 keeps it that way on purpose, pinned by `tests/test_anchors_steady.lua`). While
  the parent hangs from its engine and holds no aura, that engine is a 1x1 rect at its start corner,
  so the follower, and every container chained to it, moves in by the parent's width and can sit
  over the parent's own column and whatever hangs from it. It shows whenever the parent is empty and
  either locked or in combat (combat ends test mode, and nothing is re-placed under lockdown); test
  mode hides it, because a previewing parent is hung by its full placeholder block. A target's
  own-buffs container is empty on almost every hostile target, so a column joined to its side
  collapses onto it for the whole fight. Attach such a column to the screen (or a named frame)
  where it should sit, rather than to the side of a parent that is often empty. A side follower of
  an Icons row of a set per-row count does not close in: it sits past that whole row whatever the
  row shows (the owner, 2026-11-17), so it stays put, and leaves the row's empty width beside it.
- **While unlocked (and not in test mode), an empty chain is laid out from a prediction, and still
  collapses where that cannot be made.** The engine cannot say whether it is empty (its frame count
  is a pool that never shrinks, its size is secret), so the addon predicts it from `C_UnitAuras` and
  `GetWeaponEnchantInfo` (`modules/EmptyWatch.lua`, batch 9 HG-1). Only a parent predicted empty shows
  its one-element placeholder outline and hangs its followers from it; one that holds auras hangs
  them from its engine, past its last aura, as locked. Where the prediction is not knowable (in
  combat, while auras are secret, a secret or raising read, a flag the aura data does not carry, such
  as role or priority auras) the parent counts as not empty, so an empty chain collapses onto itself
  there (the #9 look: each empty link takes no room, so what hangs from it sits on it): lay such
  chains out in test mode. An empty link adds exactly nothing along the chain, locked, unlocked or in
  combat. The one-unit step each empty engine used to add (the owner's #19 sat 3 units above #22
  behind three empty links) is gone since 2026-09-26 (`docs/data-flow.md`, the engine lead). The
  prediction is re-read 0.2 s after an aura change (at once on a target or focus switch, so a
  switch never makes a follower jump to the emptied engine and back), so for that moment a follower can sit on the
  placeholder over a new first aura, or past an aura that just ended. It relies on `C_UnitAuras`
  reading a filter string as the engine does (smoke check CONT-23). Combat moves every follower onto its
  engine at the pull (PLAYER_REGEN_DISABLED, before lockdown) and back after it. While the strips
  show, each follower sits one strip row further along the chain (batch 10 F2), so no two strips in a
  chain overlap; locked, the seam is the follower's own spacing again, plus its label's row while its
  label is on. A lock or unlock in combat re-places nothing until combat ends.
- **With "Show the spark on auras without a duration" off, a timed bar's spark sits just inside its
  moving edge, not centered on it.** No binding can tell a region whether its aura has a duration,
  and the duration is secret, so the spark is clipped to the elapsed region, which a timeless aura
  leaves empty (`docs/midnight-quirks.md`). The spark must sit wholly on the elapsed side to be
  clipped, so it moves half its width off center. With the option on (the default) the spark is
  centered, as before. That a zero-duration bar leaves the region empty is still an in-game check
  (`docs/smoke-tests.md`, STYLE-3). Moving the spark off the fill onto the elapsed
  background also moves it onto a different backdrop — the elapsed side's background defaults to
  half-opaque and lets whatever sits behind the frame bleed through. So the bar dress
  (`modules/Style_Bars.lua`) keeps the spark additive and desaturates its art in both modes, and
  over the elapsed side it reads as the player's spark color, not the art's native gold (owner
  report 2026-09-14, batch 7 `SP-1`). Normal blending was tried for the clipped spark and painted
  the art's black matte as a box taller than the bar (feedback batch 8 `SP-1`), so the blend is
  never BLEND. Verified in-game only (`docs/smoke-tests.md`, STYLE-4).
- **A font a media addon registers after login is not primed until the next settings change.** The
  font primer (`modules/FontPrimer.lua`, issue #24) draws every container font at login, when every
  addon loaded with the client has registered its LibSharedMedia fonts. A media addon loaded on
  demand later registers its fonts too late for that: at login such a font resolves to the built-in
  fallback, which needs no priming and is what the containers draw in. Once it is registered, an
  apply that no settings write started (a learned timed spell, a class re-apply after a unit swap)
  draws in it unprimed, and that text can come up blank. Any settings write, a profile switch or a
  `/reload` primes it. Accepted in the font primer design
  (`docs/superpowers/specs/2026-09-27-font-primer-design.md`, *Risks*).
- **A font the client refuses to set can stay unprimed.** The font primer (`modules/FontPrimer.lua`,
  FP-07) counts a triple as primed only when `SetFont` accepts it. A refused triple is retried by
  every later priming and at the end of every loading screen, so a font refused only under the
  login's loading screen is primed once the screen is gone. A font the client never accepts (a file
  it cannot read) stays on the refused set for the session: the primer cannot load it, and text in it
  draws however the client draws a font it refused. `/am diagnostics` names it after `refused=`
  (`docs/debug.md`, *Bar names that do not show*).
- **On WoW Forever the spell categories are derived offline, from the game's data alone.** Retail's
  lists have been checked against the owner's combat logs; Forever's have not, because no Forever log
  exists yet. Each Forever list (`defaults/Categories_Forever.lua`, 452 ids across the 15 `spells`
  categories, build 1.60.1.70938) was derived by `tools/spell-research/forever.py` from Forever's DB2
  tables: the CC lists by mechanic, the rest by mapping each Retail entry's spell name to the same
  class's Forever spells (every rank) plus aura-effect candidates, every candidate ruled with a
  reason (owner rulings 1 and 2, 2026-11-14). So a proc, a talented override or a hand-added aura can
  carry an id the client does not report, and a spell no source proposed is missing. Issue #26
  (https://github.com/tusharsaxena/AuraMaster/issues/26) re-runs `logs.py` from Forever combat logs
  after max-level dungeons and raids; the bundle's `ANALYSIS.md`
  (`docs/spell-research/2026-11-14-forever/`) lists what that run should re-check.
- **On WoW Forever the token and flag categories are unmeasured.** Big defensives, External
  defensives, Important, Crowd control, Boss debuffs, Role debuffs, Priority and the other Blizzard
  rows ask the aura engine for a filter token or an aura field. The engine and its documentation are
  the same on both clients, but the tokens are engine strings the documentation does not list, so
  whether one ever matches anything on Forever can be seen only in game. They stay on both clients,
  each with a FOREVER smoke check (`docs/smoke-tests.md`). One the owner finds never matches is gated
  to Retail as a follow-up, with that smoke result as its evidence (design §3.4, under owner ruling 4).
- **Without LibKa0s, a WoW Forever client is treated as Retail.** The client is asked only through
  `LibKa0s-Compat-1.0` (clients-§3 keeps every `WOW_PROJECT_*` read in the library), and
  `core/Compat.lua`'s stand-in answers Retail when `libs/LibKa0s` is missing. On such an install a
  Forever client gets Retail's seed lists (Death Knight, Monk, Demon Hunter and Evoker ids included),
  Retail's cast-to-aura table and the Ka0s Default skin, so the per-client lists of clients-§5 are not
  served there. Restoring the library folder restores them (`tests/test_clients.lua`, "without
  LibKa0s either client gets Retail's seed lists and Retail's cast table").
- **A profile does not carry over between Retail and WoW Forever.** Saved variables live per client
  folder, so a profile reaches the other client only when a player copies the file by hand. A copied
  profile loads: a key the running client gates off keeps its stored Show/Hide state and spell edits
  but is never read as a category, drawn as a row or compiled (`tests/test_categories_clients.lua`,
  "a gated key in a stored profile is inert"). The spell edits name the other client's ids as
  written, so an id added on Retail stays added on Forever, and a Retail id removed from a list that
  Forever's list never held removes nothing.
- **On WoW Forever an add box's choices can list a rune's or an NPC's spell of the same name.** When
  a typed cast id lands no aura of its own and no trigger names the one it lands, the add box lists
  the aura-applying spells of the same name and lets the player pick (`CHOICES` in
  `defaults/CastToAura_Forever.lua`, `modules/CastAura.lua`). That table is generated over the whole
  Forever build, and it is not fenced the way the seed lists are, so a suggestion can be an Engraving
  rune's aura or an NPC's copy (Flash of Light offers the rune id 412020, for one). The
  panel never picks for the player, so a wrong choice is one the player made; the seed lists
  themselves hold no rune or NPC id.
- **Another Ka0s addon's skin picker can show while the preset picker is up.** On a fresh character
  Aura Master shows its preset picker first and holds its own skin picker until that closes
  (`settings/PresetPicker.lua`), but the other Ka0s addons' skin pickers queue among themselves in
  LibKa0s and know nothing of this window, so one of theirs can appear over it: since the owner's
  ruling the preset picker opens on the skin pickers' own spot (presets spec section 15.1). Both
  windows are movable. A shared first-run queue belongs to the FTUX that replaces this picker (issue #28); joining
  the library's queue now would need a LibKa0s internal or a library change, which the presets
  design's ruling 8 argues against (presets spec section 7, Claude's call).
- **Player debuffs (all)'s column is the focus and far stacks' column.** Since the owner's round-3
  feedback the presets line up a right-hand cluster, in a 1080-tall reference space (presets spec
  section 17): Player buffs (all) with Weapon enchants under it, Player debuffs (all) joined to its
  left side top to top, the focus stack and, under it, the far stack on Player debuffs' left edge,
  and the target stack 104 left of that column, every bar container 240 wide. Since round 4 the
  cluster hangs from the center line, the target column mirroring the player column, and moves left
  only where Player buffs would end nearer the right edge than 10 (presets spec section 18). Since
  the owner's 2026-11-17 SmokeTest baseline Player buffs (all) sits lower, its first bar's middle
  441 over the screen's center, so Player debuffs grows down from about 90 down at 1080 tall, and
  the focus stack grows up from its base 550 down, in one column. On 1080 and 1440-tall screens the
  two stay apart at the test-mode sample count; on a 768-tall one (UI scale off) the layout shrinks
  and the bars do not, and they meet: Focus buffs (mine) ends 4 under Player debuffs in Bars,
  unlocked, within snap range (below). The far stack stays more than twice the snap radius under the
  focus stack on every screen. In play a heavy debuff load grows Player debuffs down into the focus
  stack, and a full focus stack grows up into it. Every corner stack still ends above every side stack's base
  (`tests/test_presets_data.lua`, "presets: placement"). The target column no longer runs under a
  corner column on any ratio. The player can move any stack, or cap a container's auras. Recorded
  2026-11-15 (AM-PR16) for the owner's call.
- **The 240-wide columns do not fit a screen whose scale is under 1.** Since the owner's 2026-11-23
  ruling ("dont do dynamic resizing basis screen width"; presets restack spec section 3) a preset's
  bars are 240 wide on every screen and only the columns' places scale. Where the horizontal scale is
  under 1 (every 768-tall parent; 4:3 and 5:4 at 1080 tall) the gaps narrow and the widths do not: the
  target column runs under the call-out block (up to its whole 240 at 1024 x 768) and meets the focus
  column, the player column reaches further into the block, the focus stack ends 47 from the far stack
  unlocked (one under twice the snap radius), and a focus drag there can snap to the target column or a
  call-out. Every head stays on the screen and Player buffs (all) 10 in from the right edge. The
  measured overlaps are the recorded tables in `tests/test_presets_cluster.lua` and
  `tests/test_presets_data.lua` (`PS.fits`). The figures below for the call-out block and the focus
  stack were measured before the change; the tables hold today's. A player on such a screen can move
  a stack or narrow its bars. Recorded 2026-11-23 for the owner's call.
- **The player and target columns meet the call-out block.** The call-outs keep the screen's center
  (presets spec section 17). Since the owner's 2026-11-17 SmokeTest baseline the target column
  mirrors the player column 186 right of the center line, each column's middle 306 from it, which
  reaches 14 into the call-out column's stored 400 on either side; the whole right-hand cluster
  stays there wherever it fits with Player buffs (all) 10 in from the right edge (presets spec
  section 18), 21:9 does. On 16:9 and narrower it does not, so the whole cluster moves left until
  Player buffs is 10 in (62.8 at 1920 x 1080), and the narrower the screen, the further the target
  column reaches into the block. Measured unlocked in test mode, where the heights meet, over the
  stored line width, the target column's overlap across is: 1920 x 1080, 77 in Bars;
  1728 x 1080, 173 and 77 in Icons; 1440 x 1080, 161 and 89; 1350 x 1080, 150.5 and 98; 2520 x 1080, 14
  in Bars; 1792 x 768, 9.5 in Bars; 1365 x 768, 54 and 28; 1228 x 768, 122.5 and 96; 1024 x 768,
  114.5 and 114; 960 x 768, 107 and 103; 3360 x 1440, 19 in Bars; 2560 x 1440, 103 in Bars;
  2304 x 1440, 231 and 55; 1920 x 1440, 216 and 88; 1800 x 1440, 202.5 and 85. The player
  column's is 8 to 19 in Bars on every screen, and none in Icons since an icon row's drag strip
  spans its row instead of overhanging it (2026-11-17). Healer's call-out overlaps no further than Advanced's. In game each line
  sizes to fit its widest test-mode line (Size to fit, the template's), so the block is narrower than
  the stored width and the overlap smaller: at 1920 x 1080 at the owner's size it may clear the
  target column. On 4:3 and 5:4 the layout narrows across so the cluster keeps right of the center
  line, 10 in from it, but half the block still lies over the target column. A full target stack in
  play draws over the lowest call-out lines there. `tests/test_presets_cluster.lua` ("presets data:
  the call-out block's overlap with the target column is the recorded one") pins each figure. The
  player can move either. Recorded 2026-11-15 (AM-PR16), re-measured on AM-PR19 and on the owner's
  2026-11-17 baseline, which chose these places, for the owner's call.
- **Other containers sit within snap range of the focus stack while unlocked.** The focus stack
  stays more than twice the snap radius (24) from the far stack on every screen tested, and since
  the target column moved left of the focus column (presets spec section 17; 104 since the owner's
  2026-11-17 baseline) nothing else is in
  snap range of a focus container on a 1080 or a 1440-tall screen, locked or unlocked. On a 768-tall
  screen (UI scale off) the layout shrinks and the bars do not, so a drop that barely moves can
  attach a focus container to:
  - Weapon enchants, 1 to 2 from Focus buffs (mine) (Advanced) and Dispellable by you on focus (Healer)
    in Bars, beside the focus stack's top, on every ratio, locked or unlocked;
  - Player buffs (all), 1 to 2 from the same focus container in Bars;
  - since the owner's 2026-11-17 baseline lowered the corner group, Player debuffs (all), 4 from
    Focus buffs (mine) in Bars.

  Icons reaches nothing: since an icon row's drag strip spans its row (2026-11-17) the focus rows'
  strips no longer run on into the target rows or a call-out. `tests/test_presets_data.lua`
  ("presets data: the focus stack's snap range holds only the recorded targets") fails on a target
  outside these stacks, or on any at 1080 or 1440. A container that snaps on goes back to the screen when dragged away from every
  container, or with Attach to set back to Screen. Recorded 2026-11-15 (AM-PR13 review), re-measured
  on AM-PR16, for the owner's call.
- **Advanced (Bars)'s target stack runs off the top of a 768-tall screen in test mode.** Since the
  owner's ruling on the round-1 conflicts the side stacks grow up from a low base (presets spec
  section 15.1): the far and focus stacks from 740 and 550 down in a 1080-tall reference space, and
  since the owner's 2026-11-17 SmokeTest baseline the player and target stacks from their first
  bar's middle 153 under the screen's center, about 702 down.
  The Bars target stack is seven containers, six of them shown (Spell stealable is stored off, as in
  the owner's profile), and with their test-mode samples it is about 620 tall. On a 1080-tall parent
  it now ends 108 under the top edge locked, and 8 under it unlocked, as the preset picker opens it
  (each drag strip adds 20). On a 768-tall one (UI scale off) the base scales down with the screen
  but the bars do not, so it runs 92 above the top edge locked and 192 unlocked. Every other stack,
  in either style, stays on screen, locked or unlocked, on every screen tested
  (`tests/test_presets_data.lua`, "presets: placement", which names this one as its only exception
  and caps how far over it may run each way at those measured values, so it cannot grow unnoticed).
  A lower base still would meet more unit frames and action bars (below); splitting the stack
  changes the owner's own layout. Section 17 asks its top to line up with Player debuffs (all)'s as
  closely as its height allows, its base on the player stack's: at 1080 it ends 18 under Player
  debuffs' top locked and 62 over it unlocked (its seven strips against Player debuffs' one), and at
  768 153 over it locked and 233 unlocked; every other target stack ends under it
  (`tests/test_presets_cluster.lua`, "presets data: the target stack's base is on the far stack's
  bottom line and its test-mode top near Player debuffs' top"). Since the owner's 2026-11-17
  baseline Target special (mine), numbered 10, heads the stack and Target stealable (16), stored
  off, ends it; every member sits flush on the one before it. Recorded 2026-11-15, re-measured on
  AM-PR12, AM-PR16, AM-PR17 and the 2026-11-17 baseline, for the owner's call.
- **Tall unit frames or action bars can meet the side stacks' base.** The owner's ruling put the
  base 340 above the bottom edge at 1080 tall (presets spec section 15.1), lower than round 1's 440,
  to give the tall upward stacks room under the top edge. A setup whose player, target or focus frame
  or whose action bars stand higher than that, beside the center of the screen, now sits where a side
  stack's bottom container is; the stacks grow up, away from them, so only that first container
  shares the space. The call-out block reaches low too: since round 4 its top sits at the preset
  picker's top and it takes the largest font from 24 to 36 that ends above the bottom edge (presets
  spec section 18.3), so in test mode, unlocked, Advanced's three call-outs at the owner's 36 run
  from 90 to 790 down on a 1080-tall screen, past the side stacks' base at 740; on a 768-tall one
  (UI scale off) from 12 to 708. In play only the cooldowns that are up show, from the top line down.
  The player can move any container, or `/am preset` again after moving their frames. Recorded
  2026-11-15 (AM-PR12), re-measured on AM-PR19, for the owner's call.
- **The call-out block overlaps the preset picker.** The preset picker opens where the skin picker
  does, its center 75% of the way up (presets spec section 15.1). Since the owner's round 4 every
  preset's call-out block starts at the picker's top (90 down at 1080 tall, 12 at 768, 180 at 1440)
  and runs down behind it, which the owner accepts (presets spec section 18.3), so while the picker
  is up the lines it previews are partly under the window. `tests/test_presetpicker.lua` ("picker:
  the call-out block starts at the picker's top for every preset") pins the top and the overlap.
  The window is movable. Recorded 2026-11-15 (AM-PR12), changed on AM-PR19 by the owner's ruling.
- **The preset picker's once-per-account showing is per WoW account and per client.** Since the
  owner's round 4 a player whose profiles predate the presets sees the first-run picker exactly once
  per account (presets spec section 18.5), through `global.presets.pickerSeen`, which lives in that
  account's `WTF/Account/<account>/SavedVariables/AuraMaster.lua`. A second WoW account on the same
  Battle.net login keeps its own file, and so does WoW Forever, which keeps its own `WTF`, so each
  shows the picker once more; so does a SavedVariables file deleted or restored from before the
  close. The profile latch still offers it to a new, reset or copied profile (presets spec section
  9), whatever the account latch says. `/am reset global.presets.pickerSeen` offers it again, at
  the next login, on purpose; General's Defaults does not. Recorded 2026-11-15 (AM-PR21) for the owner's call.
- **Add mode's containers repeat the preset's numbers.** Since the owner's round 3 every preset
  container's name starts with its number in the owner's order, `[n] ` (presets spec section 17.4),
  counted within the preset being written. Add places a preset's containers next to the player's own
  and keeps that numbering, so a profile holding Simple with Simple added has two of each number, the
  second carrying the " (2)" suffix ("[01] Player buffs (all)" and "[01] Player buffs (all) (2)"), and
  a container the player made or renamed carries no number at all. Nothing renumbers a profile's
  containers after a delete, a rename or an Add: the numbers are part of the name, which the player
  can edit, and `containerOrder` keeps the creation order (`tests/test_presets_data.lua`, "presets
  data: names are numbered 1..N in the owner's order", checks Add's suffix after the name). Recorded
  2026-11-15 (AM-PR18) for the owner's call.
