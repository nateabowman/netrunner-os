local root = os.getenv("NETRUNNER_ROOT") or (os.getenv("XDG_CONFIG_HOME") or os.getenv("HOME") .. "/.config") .. "/quickshell/netrunner"
local function nr(action) return hl.dsp.exec_cmd('"' .. root .. '/shell/scripts/nrctl" ' .. action) end
hl.bind("SUPER + Space", nr("scanner"))
hl.bind("SUPER + SHIFT + Space", nr("quickhacks"))
hl.bind("SUPER + Tab", nr("overview"))
hl.bind("SUPER + D", nr("dashboard"))
hl.bind("SUPER + X", nr("control"))
hl.bind("SUPER + A", nr("notifications"))
hl.bind("SUPER + L", nr("lock"))
hl.bind("SUPER + ALT + C", nr("session"))
hl.bind("SUPER + Return", hl.dsp.exec_cmd("kitty"))
hl.bind("SUPER + Q", hl.dsp.window.close())
hl.bind("SUPER + SHIFT + F", hl.dsp.window.float({action="toggle"}))
for i=1,9 do
    hl.bind("SUPER + " .. i, hl.dsp.focus({workspace=tostring(i)}))
    hl.bind("SUPER + SHIFT + " .. i, hl.dsp.window.move({workspace=tostring(i)}))
end
