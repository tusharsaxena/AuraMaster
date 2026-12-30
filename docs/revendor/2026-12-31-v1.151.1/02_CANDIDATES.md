# Candidates: LibKa0s v1.151.0 -> v1.151.1

None. The release adds one thing:

- **`row.saveBox = false`** (OptionsWidgets 51) keeps the plain box on a text row inside a draft editor whose own Save stores
  everything, and is for nothing else (options-ui-§36). This addon has no such editor: `container.name`,
  `container.attach.frame` and `container.text.template` each store on their own.

Delivered by the copy alone:

- The green two seconds last over a page drawn again after the save, not only inside it.
- A page's Defaults keeps the unsaved text typed for another container.
- A refresh that changes nothing makes no garbage in a save box.
- A save that is refused after its box was released keeps the text.
