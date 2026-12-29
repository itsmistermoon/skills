-- Shared by the scripts. Rex runs them with `rex do`,
-- so they need nothing but rex.
local lib = {}
math.randomseed(os.time() + math.floor(os.clock() * 1e6))

lib.windows = package.config:sub(1, 1) == "\\"
lib.sep = lib.windows and "\\" or "/"
lib.dir = debug.getinfo(1, "S").source:gsub("^@", ""):match("^(.*[/\\])")

-- Rex tells every agent to name its session when its first task arrives.
-- The session and its tabs belong to the user, and tab labels are how agents
-- find each other, so every launch prompt says this.
lib.rule = "Don't rename the Rex session or your tab."

-- Agent sandboxes usually let programs write to /tmp.
lib.root = (lib.windows and os.getenv("TEMP") or "/tmp") .. lib.sep .. "rex-fleet"

function lib.path(...)
  return table.concat({ lib.root, ... }, lib.sep)
end

-- Lua can't make folders, so ask the OS.
function lib.mkdir(path)
  local argv = lib.windows and { "cmd", "/c", "if", "not", "exist", path, "mkdir", path } or { "mkdir", "-p", path }
  assert(assert(rex.exec(argv)).ok, "can't make " .. path)
end

function lib.read(path)
  local f = assert(io.open(path))
  local text = f:read("*a")
  f:close()
  return text
end

function lib.write(path, text)
  local f = assert(io.open(path, "w"))
  assert(f:write(text))
  assert(f:close())
end

function lib.call(method, args)
  return assert(rex.call(method, args))
end

-- Git runs on the machine running this script, like the task files.
function lib.worktree(cwd)
  local opts = { timeout = 2, env = { GIT_DIR = false, GIT_WORK_TREE = false, GIT_COMMON_DIR = false } }
  local r = rex.exec({ "git", "-C", cwd, "rev-parse", "--absolute-git-dir", "--path-format=absolute", "--git-common-dir", "--show-toplevel" }, opts)
  if not r or not r.ok then return end
  local gitdir, common, root = r.stdout:gsub("\r\n", "\n"):match("^([^\n]+)\n([^\n]+)\n([^\n]+)\n$")
  if not root or gitdir == common then return end
  local branch = rex.exec({ "git", "-C", cwd, "symbolic-ref", "--quiet", "--short", "HEAD" }, opts)
  return {
    path = root,
    branch = branch and branch.ok and branch.stdout:gsub("[\r\n]+$", "")
      or (branch and branch.code == 1 and "detached HEAD" or "unknown"),
  }
end

-- The agent running this script.
function lib.me()
  local session, block = os.getenv("REX_SESSION"), os.getenv("REX_BLOCK")
  -- Agent shells (Claude Code, Codex) keep REX_BLOCK but drop REX_SESSION: ask Rex for the session that holds the block.
  if session == "" then session = nil end
  if not session and block then
    local r = rex.exec({ "rex", "whoami", "--json" })
    session = r and r.ok and r.stdout:match('"session_id"%s*:%s*"([^"]+)"')
  end
  return assert(session, "run this inside a Rex terminal"), block
end

-- A script must attach to a session before it can act on it.
function lib.attach(session)
  lib.call("session.attach", { session_id = session })
end

-- Every block in a session, with its tab and pane labels.
function lib.blocks(session)
  lib.attach(session)
  local out = {}
  for _, window in ipairs(lib.call("session.view", { session_id = session }).windows) do
    local blocks = {}
    for _, layer in ipairs(window.layers) do
      for _, block in ipairs(layer.blocks) do blocks[#blocks + 1] = block end
    end
    for _, block in ipairs(blocks) do
      out[#out + 1] = { id = block.block_id, tab = window.label or "", pane = block.label or "", split = #blocks > 1 }
    end
  end
  return out
end

-- An agent goes by its pane's label in a split tab, and by its tab's label
-- otherwise. Rex labels an unnamed pane "shell".
function lib.name(block)
  if block.split and block.pane ~= "shell" then return block.pane end
  return block.tab
end

-- Paste one line into a terminal, then press Enter. A paste event lets the
-- program tell the text from the Enter that submits it.
function lib.paste_line(session, block, text)
  lib.call("block.event", { session_id = session, block_id = block, event = { type = "paste", payload = { text = text } } })
  for _, action in ipairs({ "press", "release" }) do
    lib.call("block.event", { session_id = session, block_id = block, event = { type = "key", payload = {
      key = "enter", mods = "", consumed_mods = "", text = "\r", unshifted_codepoint = 13, composing = false, action = action,
    } } })
  end
end

-- True when the terminal's input holds text someone is typing. The input
-- starts at the last line with a prompt mark (❯ Claude Code and shells,
-- › Codex) and runs to Claude's box border (─) or, for Codex, the first blank
-- line: a person may leave the prompt line empty and type below it.
-- No prompt mark on screen means nothing to protect.
local function visible(raw)
  -- VT keeps styling: a placeholder (Codex "Ask Codex to do anything") is dim text, not input.
  return (raw:gsub("\27%[2m.-\27%[[02]*m", ""):gsub("\27%[[%d;?]*[%a@]", ""):gsub("\194\160", " "))
end

function lib.input_has_text(screen)
  local lines = {}
  for raw in (screen .. "\n"):gmatch("(.-)\r?\n") do lines[#lines + 1] = visible(raw) end
  -- OpenCode draws its input as a box of ┃ rows closed by ╹▀▀▀; the row above the
  -- border is the status line (Build · model). Typed text sits two columns after ┃;
  -- text further right is the sidebar beside the box, not input.
  local border
  for i, line in ipairs(lines) do
    if line:match("^%s*╹▀") then border = i end
  end
  if border then
    for i = border - 2, 1, -1 do
      local row = lines[i]:match("^%s*┃(.*)$")
      if not row then break end
      local lead = row:match("^(%s*)%S")
      if lead and #lead <= 3 then return true end
    end
    return false
  end
  local at, mark
  for i, line in ipairs(lines) do
    if line:match("^%s*❯") then at, mark = i, "❯" elseif line:match("^%s*›") then at, mark = i, "›" end
  end
  if not at then return false end
  if lines[at]:match("^%s*" .. mark .. "(.*)$"):match("%S") then return true end
  for i = at + 1, #lines do
    local line = lines[i]
    if line:match("^%s*─") then return false end
    if mark == "›" and not line:match("%S") then return false end
    if line:match("%S") then return true end
  end
  return false
end

function lib.input_pending(session, block)
  local r = rex.exec({ "rex", "capture", "-s", session, "-b", block, "--format=vt" })
  if not (r and r.ok) then return true end
  return lib.input_has_text(r.stdout)
end

-- OpenCode panes run opencode-inbox/tui.js, which takes messages from a folder
-- and never touches the prompt. Returns false when the pane has no live inbox;
-- the caller then pastes. Once taken, a message is never pasted: that would
-- deliver it twice.
function lib.send_inbox(block, text)
  local dir = lib.path("inbox", (tostring(block):gsub("^block:", "")))
  local function exists(path)
    local f = io.open(path)
    if f then f:close() end
    return f ~= nil
  end
  local alive = io.open(dir .. "/alive")
  if not alive then return false end
  local beat = tonumber(alive:read("*l") or "") or 0
  alive:close()
  if os.time() - beat > 5 then return false end
  local id = string.format("%d%06d", os.time(), math.random(0, 999999))
  local path = dir .. "/" .. id
  lib.write(path .. ".tmp", text)
  assert(os.rename(path .. ".tmp", path .. ".msg"))
  for _ = 1, 20 do
    rex.exec({ "sleep", "0.25" })
    if exists(path .. ".seen") then
      os.remove(path .. ".seen")
      print("entregado al panel " .. tostring(block) .. " (visto)")
      return true
    end
  end
  if os.rename(path .. ".msg", path .. ".withdrawn") then
    os.remove(path .. ".withdrawn")
    return false
  end
  print("entregado al panel " .. tostring(block) .. " (en cola: lo leerá al terminar el paso en curso)")
  return true
end

-- The pid of the program in front in a pane, if it is the one named.
local function foreground(session, block, name)
  local r = rex.exec({ "rex", "block", "call", "-s", session, "-b", block, "process" })
  local front = r and r.ok and (r.stdout or ""):match('"foreground"%s*:%s*(%b{})')
  return front and front:match('"name"%s*:%s*"([^"]*)"') == name and front:match('"pid"%s*:%s*(%d+)') or nil
end

-- A tag that finds one message in a transcript.
local function message_id()
  return string.format("msg:%d%06d", os.time(), math.random(0, 999999))
end

-- Claude Code listens on a local socket that its own cross-session messages
-- use, and starts or joins a turn without touching the prompt. The format is
-- undocumented, so any failure before the message is handed over returns false
-- and the caller pastes. The transcript shows when Claude has read it.
function lib.send_claude(session, block, text)
  local pid = foreground(session, block, "claude")
  if not pid then return false end
  local home = os.getenv("HOME")
  local f = io.open(home .. "/.claude/sessions/" .. pid .. ".json")
  if not f then return false end
  local info = f:read("*a")
  f:close()
  local socket, chat = info:match('"messagingSocketPath"%s*:%s*"([^"]+)"'), info:match('"sessionId"%s*:%s*"([%w-]+)"')
  if not socket or not chat then return false end
  local id = message_id()
  local content = (text .. " [" .. id .. "]"):gsub('[%c"\\]', function(c) return string.format("\\u%04x", c:byte()) end)
  local sent = rex.exec({ "sh", "-c", 'printf "%s\\n" "$1" | nc -U -w 1 "$2"', "sh",
    '{"type":"user","message":{"role":"user","content":"' .. content .. '"}}', socket })
  if not (sent and sent.ok) then return false end
  for _ = 1, 20 do
    local seen = rex.exec({ "sh", "-c", 'grep -hF "$1" "$HOME"/.claude/projects/*/"$2".jsonl | grep -qE \'"type":"(user|attachment)"\'', "sh", id, chat })
    if seen and seen.ok then
      print("entregado al panel " .. tostring(block) .. " (visto)")
      return true
    end
    rex.exec({ "sleep", "0.25" })
  end
  print("entregado al panel " .. tostring(block) .. " (en cola: lo leerá al terminar el paso en curso)")
  return true
end

-- Codex has a message queue per thread. A pane's thread is the transcript its
-- process holds open. Codex looks at the queue every 10 s or so when idle, and
-- when the turn ends if busy; after Esc it waits for the person's next message.
function lib.send_codex(session, block, text)
  local pid = foreground(session, block, "codex")
  if not pid then return false end
  local open = rex.exec({ "lsof", "-nP", "-Fn", "-p", pid })
  local transcript, thread
  for path, uuid in ((open or {}).stdout or ""):gmatch("n(/[^\n]*/rollout%-[^\n]-%-(%x+%-%x+%-%x+%-%x+%-%x+)%.jsonl)") do
    if transcript and transcript ~= path then return false end -- several threads: can't tell which one is shown
    transcript, thread = path, uuid
  end
  if not thread then return false end
  local id = message_id()
  local queued = rex.exec({ "codex", "queue", "--thread", thread, "--message=" .. text .. " [" .. id .. "]" })
  if not (queued and queued.ok) then return false end
  for _ = 1, 24 do
    local seen = rex.exec({ "sh", "-c", 'grep -F "$1" "$2" | grep -q \'"role":"user"\'', "sh", id, transcript })
    if seen and seen.ok then
      print("entregado al panel " .. tostring(block) .. " (visto)")
      return true
    end
    rex.exec({ "sleep", "0.5" })
  end
  print("entregado al panel " .. tostring(block) .. " (en cola: lo leerá al terminar el turno)")
  return true
end

-- Mensajes y alarmas comparten la misma espera y comprobación de entrada.
function lib.send_guarded(session, block, text, tries)
  if lib.send_inbox(block, text) or lib.send_claude(session, block, text) or lib.send_codex(session, block, text) then return end
  tries = tonumber(tries or 20)
  local function quiet()
    if lib.input_pending(session, block) then return false end
    rex.exec({ "sleep", "2" })
    return not lib.input_pending(session, block)
  end
  while not quiet() do
    if tries <= 0 then
      local path = os.tmpname() .. "-send.txt"
      lib.write(path, text .. "\n")
      error("entrada ocupada en " .. tostring(block) .. "; mensaje guardado en " .. path .. ". Reintenta más tarde.")
    end
    tries = tries - 1
    rex.exec({ "sleep", "3" })
  end
  lib.paste_line(session, block, text)
  rex.exec({ "sleep", "1" })
  if lib.input_pending(session, block) then
    error("la entrada de " .. tostring(block) .. " no quedó vacía tras enviar; revisa con rex capture")
  end
  print("enviado al panel " .. tostring(block))
end

-- Single quotes keep every character literal in POSIX shells.
function lib.quote(s)
  return "'" .. s:gsub("'", "'\\''") .. "'"
end

-- The command that sends a message to a terminal, for pasting into prompts.
function lib.send_command(session, block, message)
  return "rex do " .. lib.quote(lib.dir .. "send.lua") .. " session=" .. lib.quote(session)
    .. " block=" .. lib.quote(block) .. " message=" .. lib.quote(message)
end

-- reply: optional command template with {from}, used when the sender's name is
-- one of the comma-separated roles (a backend command that resolves the
-- sender's pane live, e.g. "fleet hail {from} '<reply>'").
function lib.header(from_session, from_block, reply, roles)
  local from
  for _, block in ipairs(lib.blocks(from_session)) do
    if block.id == from_block then from = lib.name(block) end
  end
  local listed = false
  for role in tostring(roles or ""):gmatch("[^,]+") do
    if role == from then listed = true end
  end
  if reply and listed then
    reply = tostring(reply):gsub("{from}", function() return from end)
  else
    reply = lib.send_command(from_session, from_block, "<reply>")
  end
  return "[from " .. from .. ", who can't see this screen. Reply: " .. reply .. "] "
end

return lib
