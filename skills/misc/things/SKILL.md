---
name: things
description: "Things: moon's to-dos, projects and checklists in the Things app (macOS). Use when creating, updating, completing or reviewing items in Things, when moon names a Things list or project, or when a repo's task tracker is Things."
---

# Things

The official Things MCP server (`things`, run by `thingscli mcp` inside Things.app) is the only interface. Its tool descriptions explain each call; this skill adds only moon's conventions.

## Rules

- Read and write Things through the `things` server alone. When it can't do something, say so and offer Things' URL scheme, Shortcuts or AppleScript, which go through the app.
- Refer to items by the IDs the server returns, and read an item before changing it, so an update starts from its current state.
- Checklists come back with their items' IDs. To add rows, use `append-checklist-items` (or `prepend-`): moon checks rows by hand, and `checklist-items` replaces the whole list.
- Use `dryRun` first for any call that changes more than the item moon named, and tell moon about the `effects` the call reports.
- To remove an item, set `trashed`; `DeleteItems` can't be undone, so it needs moon's word.
- Keep Things current: complete or update the item when the work it describes changes.
