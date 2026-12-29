-- luajit tests/inbox.lua: native delivery picks a route, and never pastes a message already taken.
local on_sleep, process = function() end, '{"foreground":{"pid":1,"name":"zsh"}}'
rex = { exec = function(argv)
  if argv[1] == "sleep" then on_sleep() elseif argv[1] == "rex" then return { ok = true, stdout = process } end
  return { ok = true, stdout = "" }
end }
local lib = dofile(arg[0]:match("^(.*/)") .. "../scripts/lib.lua")
lib.root = os.tmpname() .. "-fleet"
local dir = lib.root .. "/inbox/b1"
os.execute("mkdir -p " .. dir)
local function ls(ext)
  local p = io.popen("ls " .. dir .. " | grep '" .. ext .. "$'"); local out = p:read("*l"); p:close(); return out
end
local function beat(age) lib.write(dir .. "/alive", tostring(os.time() - age)) end
local function step(from, to) return function()
  local file = ls("." .. from)
  if file then os.rename(dir .. "/" .. file, dir .. "/" .. file:gsub(from .. "$", to)) end
end end
local bad = 0
local function check(label, ok) print(ok and "ok " or "MAL", label); if not ok then bad = bad + 1 end end

check("sin plugin: se pega", lib.send_inbox("block:b1", "x") == false)
beat(60); check("plugin muerto: se pega", lib.send_inbox("block:b1", "x") == false and not ls("msg"))
beat(0); check("nadie lo toma: se retira y se pega", lib.send_inbox("block:b1", "x") == false and not ls("msg") and not ls("withdrawn"))
beat(0); on_sleep = step("msg", "seen"); check("visto: no se pega", lib.send_inbox("block:b1", "x") == true and not ls("seen"))
beat(0); on_sleep = step("msg", "taken"); check("tomado sin leer: en cola, no se pega", lib.send_inbox("block:b1", "x") == true and ls("taken") ~= nil)
check("panel sin Claude: se pega", lib.send_claude("s", "block:b1", "x") == false)
process = '{"foreground":{"pid":999999999,"name":"claude"}}'
check("Claude sin socket: se pega", lib.send_claude("s", "block:b1", "x") == false)
os.execute("rm -rf " .. lib.root)
os.exit(bad)
