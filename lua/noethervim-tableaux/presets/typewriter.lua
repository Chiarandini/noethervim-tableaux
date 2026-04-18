--- typewriter — animated reveal of the math glyph bar
local common = require("noethervim-tableaux.presets._common")
local timers = require("noethervim-tableaux.timers")

local GLYPHS = { "∫", "∂", "∇", "∑", "∏", "⊕", "⊗", "∞" }
local _revealed = #GLYPHS

return {
	name = "typewriter",
	header = function()
		local cells = {}
		for i = 1, #GLYPHS do
			cells[i] = (i <= _revealed) and GLYPHS[i] or " "
		end
		local cursor = (_revealed < #GLYPHS) and "▋" or " "
		return table.concat({
			"                                                                ",
			"        " .. table.concat(cells, "     ") .. "     " .. cursor .. "   ",
			"     ───────────────────────────────────────────────────────── ",
			"        commands compile · theorems prove themselves            ",
			"     ───────────────────────────────────────────────────────── ",
			"                                                                ",
		}, "\n")
	end,
	keys = common.common_keys,
	on_open = function()
		_revealed = 0
		timers.start("typewriter", 140, function()
			_revealed = _revealed + 1
			return _revealed < #GLYPHS
		end)
	end,
}
