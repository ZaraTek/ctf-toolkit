-- Global CTF hotkeys. Save as ~/.hammerspoon/ctf.lua and add require("ctf") to init.lua
local mods = {"ctrl", "alt", "cmd"}
local bin = os.getenv("HOME") .. "/.local/bin/ctf"

local function run(args, label)
  -- A login + interactive shell picks up the PATH that finds python3 and claude.
  local cmd = {"-lic", 'exec "$0" "$@"', bin}
  for _, a in ipairs(args) do cmd[#cmd + 1] = a end
  hs.task.new("/bin/zsh", function(code, out, err)
    local msg = (code == 0 and out or err):gsub("^%s+", ""):sub(1, 400)
    hs.notify.new({title = code == 0 and label or label .. " failed", informativeText = msg}):send()
  end, cmd):start()
end

hs.hotkey.bind(mods, "S", function() run({"shot"}, "Screenshot") end)
hs.hotkey.bind(mods, "P", function() run({"pull"}, "Kali logs") end)

hs.hotkey.bind(mods, "C", function()
  local app = hs.application.frontmostApplication()
  local args = {"clip"}
  if app and app:bundleID() == "com.google.Chrome" then args[2] = "--chrome" end
  -- Wait until the hotkey is released, then copy the selection and save it.
  hs.timer.waitUntil(function() return next(hs.eventtap.checkKeyboardModifiers()) == nil end, function()
    hs.eventtap.keyStroke({"cmd"}, "c", 0, app)
    hs.timer.doAfter(0.3, function() run(args, "Clip") end)
  end, 0.05)
end)

local function prompt(title, sub, label)
  local prev = hs.window.focusedWindow()
  hs.focus()
  local button, text = hs.dialog.textPrompt(title, "", "", "OK", "Cancel")
  if prev then prev:focus() end
  if button == "OK" and text ~= "" then run({sub, "--", text}, label) end
end
hs.hotkey.bind(mods, "A", function() prompt("Ask about this challenge", "ask", "Claude") end)
hs.hotkey.bind(mods, "N", function() prompt("Quick note", "note", "Note") end)
