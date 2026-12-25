# Candidates: LibKa0s v1.141.0 -> v1.142.0

v1.142.0 is the library's settings coverage pass: new player settings on four widgets, each defaulting to today's
draw (CHANGELOG `## v1.142.0`).

**Class A (delivered on the copy):** the new minors load here, but nothing in Aura Master draws a call-out, waypoint
arrow, toast or feed, so nothing a player sees changes.

**Class B (host change):** none. Every new surface sits under a major this addon does not look up.

**Class C (whole-module, not consumed):** recorded as candidates for the addon's next settings coverage pass, per the
run's instruction, not offered here:

- `LibKa0s-Callout-1.0` 9 / CalloutSettings 8: `alpha`, `tagScale`, `fade` (`docs/api/Callout/version-9.1.1.8-docs.md`).
- `LibKa0s-WaypointArrow-1.0` 6 / WaypointArrowSettings 4: `alpha` (`docs/api/WaypointArrow/version-6.4.1-docs.md`).
- `LibKa0s-Toast-1.0` 6: `d.alpha`, `d.channel`, `SetAlpha` (`docs/api/Toast/version-6-docs.md`).
- `LibKa0s-Feed-1.0` 6 / FeedModel 10 / FeedInput 4: `layout.alpha` (`docs/api/Feed/version-6.10.9.3.4.4-docs.md`).

Aura Master has none of these surfaces today, so each new setting is moot until the addon adopts the module. Blast
radius if adopted: whole-module, and it would replace nothing the addon owns.
