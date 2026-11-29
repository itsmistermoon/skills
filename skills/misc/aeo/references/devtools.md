# Developer products

Run when the product is an SDK, API or developer tool: coding agents are buyers too.

1. Ask coding agents (Claude Code, Codex, Cursor) the discovery prompts a developer would ask; record as in measurement.md with `engine` set to the agent.
2. Give an agent a real task (install the SDK, authenticate, make a first call) with only the public docs, in a clean sandbox. **Run the result**; generated code that was never executed proves nothing.
3. Record where the agent stalls: outdated examples, deprecated calls, wrong package versions, setup steps behind JavaScript or login.
4. Fix the docs, then rerun the same task. Repeat after every major release.
