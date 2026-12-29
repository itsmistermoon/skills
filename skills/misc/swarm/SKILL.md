---
name: swarm
description: "Swarm research for a hard problem: dozens of cheap web seekers (GPT Luna) scour papers, issues and forgotten posts in parallel, Opus synthesizes, then experiments test the best ideas. Use when the user asks for a swarm ('enjambre'), or wants a problem researched exhaustively before building."
---

# Swarm

Four roles, each in its own context:

- **Requester:** the agent the user asked, you. Writes the brief, launches the conductor, and receives only the result of the experiments.
- **Conductor:** a separate agent that runs the swarm and splits the experiments among parallel subagents, following [conductor.md](references/conductor.md).
- **Seekers:** many GPT Luna agents, one per angle, with web search only.
- **Synthesizer:** a fresh Opus that reads every finding and ranks the ideas.

If your task names you the conductor, go to [conductor.md](references/conductor.md) now; the rest of this file is for the requester.

A swarm spends real quota (see Cost). When the user has not asked for one, propose it with its size and wait for a yes. A question a few searches can answer goes to the `web-search` skill.

## 1. Brief

Create the run folder `.mcc/swarm/<date>-<slug>/` in the main checkout of the repo the problem belongs to, and confirm git ignores it. Write `brief.md`, the only thing the other roles know about the problem: what it is, what a useful answer lets the user decide or build, constraints, what was already tried and how it failed, how success is measured, and the swarm's size (50 angles is full; 12 to 20 suits a narrower problem).

The brief leaves this machine as web queries. Describe the problem generically: replace client, company, person, repo and host names, and leave out credentials and internal data.

**Done when:** a stranger could judge from the brief whether an idea helps, and nothing in it identifies the user or a client.

## 2. Launch the conductor

Write a task file with the absolute run folder, what the experiments may touch (machine, repo, tools, accounts), and this line:

> You are the conductor of a swarm. Read `<skill>/references/conductor.md` and follow it for the run folder `<absolute path>`.

Launch it as an Opus subagent and follow it through `mcc-fleet`; in moon's fleet, `fleet sa swarm-<slug> --claude --model opus --depth 1 --task <file>` (`--depth 1` lets it split the experiments among subagents). Without a fleet, use the host's own subagents.

**Done when:** the conductor is running and its watch is set. Continue with other work.

## 3. Receive

Read the conductor's report and nothing else from the run folder: the findings and the synthesis stay out of your context. For a follow-up, message the conductor, which still holds the detail.

Tell the user the recommendation and the experiment behind it, then what was refuted and what stayed untested. Call an idea without a verdict a hypothesis. Relay any experiment waiting for their go.

## Cost

Measured on 2026-12-28 with 12 angles: 84 s, 1.5M tokens (mostly cached) and about 1 % of the Codex five-hour window; the synthesis took 6 minutes and about 6 % of the Claude one. The conductor and its experiments come on top. Check `quota-axi` before a full swarm.
