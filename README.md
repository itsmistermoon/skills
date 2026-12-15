# skills

moon's agent skills and plugins, versioned here and installed from this repo's marketplace (`itsmistermoon-skills`). They run in Claude Code and OpenCode.

## Groups

Each group is a folder under [`skills/`](skills/) with its own `README.md` that lists its skills.

- **[branding](skills/branding/README.md)**: Imaquinaria brand identity and logo construction.
- **[misc](skills/misc/README.md)**: general-purpose skills (web search, AEO, prompts, viral hooks, bookmarks, Things, moon's writing voice).
- **[mission-control-center](skills/mission-control-center/README.md)**: `mcc` session memory, task tracker, away mode, fleet coordination and situation reports for agent work in a repo.
- **[wiki-radiant](skills/wiki-radiant/README.md)**: personal knowledge base (ingest, query, lint).

## Plugins

Listed in [`.claude-plugin/marketplace.json`](.claude-plugin/marketplace.json):

- **mission-control-center** and **wiki-radiant**: the skills of those groups.
- **telegram**: Telegram channel with forum-topic routing by repo, shared by Claude Code and OpenCode sessions (one poller, leader takeover). Source and setup: [itsmistermoon/telegram-channel](https://github.com/itsmistermoon/telegram-channel); this marketplace installs it from there.

## Development

See [`AGENTS.md`](AGENTS.md). Run `scripts/check` before each push; the repo has no CI.
