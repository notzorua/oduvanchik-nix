local scheme = require("wahrwelt.scheme")

local M = {
	blurEnabled = true,
	blurSpecialWs = false,
	blurPopups = true,
	blurInputMethods = true,
	blurSize = 8,
	blurPasses = 2,
	blurXray = false,

	shadowEnabled = true,
	shadowRange = 20,
	shadowRenderPower = 3,

	workspaceGaps = 20,
	windowGapsIn = 5,
	windowGapsOut = 6,
	singleWindowGapsOut = 3,

	windowOpacity = 1.0,
	windowRounding = 12,
	windowBorderSize = 2,

}

M.shadowColour = "rgba(" .. scheme.surface .. "d4)"
M.activeWindowBorderColour = "rgba(" .. scheme.primary .. "e6)"
M.inactiveWindowBorderColour = "rgba(" .. scheme.onSurfaceVariant .. "11)"

return M
