---
name: things
description: Things app tasks (macOS). Use when creating, updating or reviewing to-dos, projects or checklists in Things, or when a repo's task tracker is Things.
---

# Things

The [Things MCP](https://github.com/mathiswrong/Things-MCP) connector is the interface: every read and every write goes through it.

## Checklists

- Add rows with `things_edit_extras` `appendChecklist`. The user checks rows by hand, so `checklist` (full replacement) is only for lists nobody has touched.
- `edit_extras` reads the Things URL token from the login Keychain (service `Things MCP URLs`, account `default`). On `URL_AUTH_REQUIRED`, the user stores it from Things → Settings → General → Enable Things URLs.

## Database fallback

The connector cannot read checklist rows. For those only, query the Things database read-only:

```sh
DB=$(ls -d ~/Library/Group\ Containers/*culturedcode*/ThingsData-*/Things\ Database.thingsdatabase/main.sqlite)
sqlite3 -readonly "$DB" "select title, status from TMChecklistItem where task='<todo-id>' order by \"index\""
```

`status`: 0 open, 2 canceled, 3 completed. `task` is the connector's to-do ID.
