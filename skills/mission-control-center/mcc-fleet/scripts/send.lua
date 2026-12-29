-- Send a one-line message to another agent's Rex terminal.
--
-- OpenCode, Claude Code and Codex panes receive it without touching their prompt
-- (lib.send_inbox, lib.send_claude, lib.send_codex), and it prints whether the agent has read
-- it or will when its current step ends. Other panes get it pasted, once their
-- prompt is empty.
--
--   rex do <skill>/scripts/send.lua session=SESSION block=BLOCK message='MESSAGE' [reply='CMD {from}' roles=a,b]
--
-- BLOCK is the block ID of the other agent's terminal. team.lua prints this
-- command, filled in, for each agent in your session.
-- The message arrives as
--   [from <your name>, who can't see this screen. Reply: <command>] MESSAGE
-- so the other agent knows who wrote and how to answer, even if it has never
-- (When the other terminal's prompt holds typed text, send.lua waits up to
-- wait=N tries of 3 s, default 20, then fails and saves the message.)
-- heard of this skill. With reply= and roles=, a sender named in roles gets
-- that command (with {from} replaced by its name) instead of send.lua's. Without "can't see this screen", agents tend to answer
-- in their own pane, where nobody reads it.
local lib = dofile(debug.getinfo(1, "S").source:gsub("^@", ""):match("^(.*[/\\])") .. "lib.lua")
local session, block = rex.args.session, rex.args.block
local message = tostring(assert(rex.args.message, "usage: send.lua session=SESSION block=BLOCK message='MESSAGE'"))
-- A newline would submit half the message.
assert(not message:find("[\r\n]"), "the message must be one line; put longer text in a file and send its path")

local from_session, from_block = lib.me()
-- A subagent's watch runs in its parent's block, so it names the subagent it speaks for.
local header = rex.args.subagent and "[subagent " .. tostring(rex.args.subagent) .. "] "
  or lib.header(from_session, from_block, rex.args.reply, rex.args.roles)
lib.attach(session)
lib.send_guarded(session, block, header .. message, rex.args.wait)
