# Decisions: LibKa0s v1.151.0 -> v1.151.1

Nothing was asked, as there was no candidate.

- **Icons line:** kept, routine.
- **Forever line:** `no.` kept, routine.
- **The redraw run inside a save** (`redrawTextRow` and `NS.FlushPanelRefresh`, `settings/OptionsSetup.lua`) stays. The green
  no longer needs it, and it still saves a second redraw a frame later. Its comments and `docs/settings-panel.md` are
  corrected.
