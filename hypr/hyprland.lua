-- Standalone profile: does not load the active desktop or OVERWATCH modules.
local root = os.getenv("NETRUNNER_ROOT") or (os.getenv("XDG_CONFIG_HOME") or os.getenv("HOME") .. "/.config") .. "/quickshell/netrunner"
package.path = root .. "/hypr/?.lua;" .. root .. "/hypr/?/init.lua;" .. package.path
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
hl.config({ general = { layout = "dwindle", gaps_in = 4, gaps_out = 10, border_size = 2 }, decoration = { rounding = 3, active_opacity = 1, inactive_opacity = 1 } })
require("netrunner.binds")
hl.on("hyprland.start", function() hl.exec_cmd('"' .. root .. '/shell/scripts/nrctl" start') end)
