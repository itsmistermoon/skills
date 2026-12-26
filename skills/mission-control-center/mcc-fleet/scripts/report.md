## Assigned task

You are a subagent. {nesting}
Work only in `{checkout}`. {worktree}
The parent owns integration and cleanup. Follow the task's permissions and verification instructions. If the checkout has a `verify*` skill (in `.agents/skills/` or `.claude/skills/`) that covers your change, run it and paste what it ran and showed under verification; say plainly what you could not test end to end. If something the task needs is missing (a repository, secret, API, connector or permission), report exactly what with `STATUS: blocked` and stop; don't substitute, mock or guess.

Do the task in this turn: read only what you need, then start the work. A report without the requested changes is valid only for a concrete blocker you name; running out of time or context is not one.

When done or blocked, write a complete report to a temporary file beside `{result}`. Its first line is `STATUS: completed`, `STATUS: failed`, or `STATUS: blocked`. Include changes, verification, remaining work, checkout, branch, commits and any full PR URLs. End it with a `## Friction` section: at most two things outside your task that really slowed you down (flaky test, broken script, stale doc), each with what happened, how to reproduce it and what it cost. Write `none` if nothing did, and don't fix them. Leave no uncommitted changes unless the task says otherwise. Deliver the report by renaming the temporary file to `{result}` as the final report-writing step. Follow any backend tracker instructions before signaling delivery.

{notify}
Stop and wait for a follow-up. For each follow-up, replace the report and notify again.
