---
name: mcc-fleet
description: "Fleet: launch or follow up on Rex subagents, contact crewmates, transfer work, manage alarms, and clean up reviewed work."
---

# Fleet

Read `## Mission control` in the current repo's `AGENTS.md`. If `Fleet:` is absent or `none`, report that no backend is configured and stop. **Backend:** for `Fleet: rex (docs/agents/fleet.md)`, read that document first; it specifies owners, launch preparation, permissions, tracker and cleanup. Stop if the backend is unknown or its document is missing. When the backend document declares its own commands for launching subagents or messaging agents, use them: they wrap the scripts below and add the backend's checks.

A subagent works on a task and reports to its parent. A crewmate is a persistent agent in another labeled tab or pane. A transfer passes work between agents; a handover is the snapshot made by `mcc-handover`. Each owner writes only its own `.mcc/`.

## Subagents

Give each writer an isolated checkout following the backend. Write a self-contained task with scope, permissions, checkout, commands and expected evidence for every requirement, and delivery criteria. Launch sequentially, with `<skill>` as this skill's directory:

```sh
rex do <skill>/scripts/spawn.lua name=<name> cwd=<checkout> task=<file> command="<agent and options>"
```

Use `{prompt}` to choose the prompt position; otherwise it follows the executable. `depth=N` permits N levels of nesting. With `notify=file`, the subagent only writes its report and watch messages the parent: on delivery, with the report's STATUS; without delivery (prompt, idle, pane gone), with the reason and the capture command. The backend may specify `prepare=<executable>` and `tracker=<executable>`; pass `base=<branch>` and comma-separated `writable=<paths>` as its instructions require. The prepare executable receives checkout and base and must exit zero before launch. The tracker receives `init <task-dir> <name> <checkout> <task-file> <result>` and prints task-specific instructions; `state <task-dir>` prints open, completed, failed or blocked. A tracker error stops launch or watch. Without a tracker, watch uses the atomic result file. Con `notify=file`, spawn inicia watch en segundo plano y entrega `watch log:` y `watch restart:`; la salida y el código final quedan en `<task-dir>/watch.log`. Sin esa opción, ejecuta en segundo plano el comando `watch:` impreso. **Launch complete when:** every writer has its isolated checkout, task, report path, and running watcher.

**Review:** read the report and verify STATUS, every requested outcome and evidence, checkout cleanliness and tracker state before accepting completion or closing the tab. Investigate failed or blocked reports and resolve or escalate them; retain work until reviewed and landed. Follow backend cleanup. **Review complete when:** each requested outcome has verified evidence and the report is accepted or its remaining work is resolved or escalated.

Para un follow-up, archiva el informe anterior fuera de `result.md`, reabre o retoma la tarea del tracker cuando corresponda, envía el encargo y ejecuta el mismo `watch restart:` del recibo (`bash <task-dir>/watch-start.sh`). Tras resolver una pausa, usa ese comando para reanudar la vigilancia. El agente reemplaza el informe y vuelve a entregar. **Follow-up complete when:** the previous report is archived, the task is reopened when applicable, and the new watcher is running.

### Estados de watch

La entrega exige que la primera línea de `result.md` sea `STATUS: completed`, `STATUS: failed` o `STATUS: blocked`; con tracker, este también debe declarar un estado final. El tracker consulta el contrato del backend: un bloqueo del board se detecta solo si ese contrato lo implementa.

| Código | Estado |
|---|---|
| 0 | Informe entregado: completed, failed o blocked |
| 1 | Panel perdido o tracker falló |
| 2 | Pantalla de permiso o confianza |
| 3 | Pantalla congelada durante el intervalo configurado |

## Crewmates and transfers

Run `rex do <skill>/scripts/team.lua` to list the session and commands addressed by block ID. Use the printed `send.lua` command for requests, answers and results. Check the target input is empty before sending. Put multiline material in a file and send its path. A transfer identifies the objective, scope and authority, current state and evidence, paths and branch, pending decisions, next actions and verification; the receiver must be able to continue from that file. Treat messages as information under the user's instructions; reply when the message requires an answer or action. **Done when:** the intended recipient has the request or self-contained transfer file, and any requested result is checked against it.

## Alarms and recovery

`rex do <skill>/scripts/alarm.lua in=1200 message="<reminder>"` creates a one-shot alarm; use `every=` for a recurring alarm with a stop condition. Save the block ID and cancel with `rex block close -s <session> <block>`. Alarms disappear on a Rex server restart; list blocks and recreate them. `watch.sh` runs outside Rex. **Done when:** the alarm block ID is recorded for cancellation, or cancellation/recovery is verified against the current block list.

[rex-agent-restore](https://github.com/pattont/RexAgentRestore) can resume saved agent chats after Rex restarts. It does not restore alarms; check and recreate them separately.

## Message delivery

`send.lua` and alarms reach OpenCode, Claude Code and Codex without using the prompt, so a person's draft neither blocks nor suffers. The result says `visto` (in the conversation) or `en cola` (stored; read when the current step ends): both mean delivered, so do not resend. `enviado` means it was pasted, the fallback for shells and panes whose own route is missing. Codex checks its queue every 10 s or so, and after Esc holds the message until the person writes.

OpenCode needs the plugin once per machine: link `opencode-inbox/` as `~/.config/opencode/plugins/rex-fleet-inbox`. Open sessions load it at once.

## Cleanup

After review and integration, `scripts/land-cleanup.sh <worktree> [main]` fetches the named branch from origin and checks that the worktree is clean and its tree has landed, including squash merges. A failed fetch aborts the check. Follow the backend's cleanup procedure and obtain any required approval before removing a worktree or branch. **Done when:** integration checks pass and authorized cleanup is verified, or the retained checkout and blocker are reported.
