local v = require("wahrwelt.variables")
local scheme = require("wahrwelt.scheme")

hl.config({
	general = {
		gaps_workspaces = v.workspaceGaps,
		gaps_in = v.windowGapsIn,
		gaps_out = v.windowGapsOut,
		border_size = v.windowBorderSize,
		col = {
			active_border = v.activeWindowBorderColour,
			inactive_border = v.inactiveWindowBorderColour,
		},
	},
	misc = { background_color = "rgb(" .. scheme.surfaceContainer .. ")" },
})

require("wahrwelt.decoration")
require("wahrwelt.group")

local opacity = tostring(v.windowOpacity) .. " override"
hl.window_rule({ match = { fullscreen = false, class = "negative:^(com\\.mitchellh\\.ghostty|dev\\.zoroa\\.ghostty-opaque|)$" }, opacity = opacity })
hl.window_rule({
	match = { class = "kitty|btop" },
	opacity = opacity .. " " .. opacity .. " " .. opacity,
	no_blur = true,
})

hl.window_rule({ match = { class = "equibop|org\\.quickshell|imv|swappy" }, opaque = true })
hl.window_rule({
	match = { class = "krita|gimp|inkscape|darktable|resolve|kdenlive|shotcut|blender|godot" },
	opaque = true,
})

hl.workspace_rule({ workspace = "w[tv1]s[false]", gaps_out = v.singleWindowGapsOut })
hl.workspace_rule({ workspace = "f[1]s[false]", gaps_out = v.singleWindowGapsOut })

hl.layer_rule({ match = { namespace = "hyprpicker" }, animation = "fade" })
hl.layer_rule({ match = { namespace = "logout_dialog" }, animation = "fade" })
hl.layer_rule({ match = { namespace = "selection" }, animation = "fade" })
hl.layer_rule({ match = { namespace = "wayfreeze" }, animation = "fade" })

hl.layer_rule({ match = { namespace = "launcher" }, animation = "popin 80%" })
hl.layer_rule({ match = { namespace = "launcher" }, blur = true })

hl.layer_rule({ match = { namespace = "caelestia-(border-exclusion|area-picker)" }, no_anim = true })
hl.layer_rule({ match = { namespace = "caelestia-(drawers|background)" }, animation = "fade" })
