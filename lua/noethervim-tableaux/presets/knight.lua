--- knight — animated knight's tour (Beverly 1848 semi-magic)
local U = require("noethervim-tableaux.util")
local common = require("noethervim-tableaux.presets._common")
local timers = require("noethervim-tableaux.timers")

local TOUR = {
	{  1, 48, 31, 50, 33, 16, 63, 18 },
	{ 30, 51, 46,  3, 62, 19, 14, 35 },
	{ 47,  2, 49, 32, 15, 34, 17, 64 },
	{ 52, 29,  4, 45, 20, 61, 36, 13 },
	{  5, 44, 25, 56,  9, 40, 21, 60 },
	{ 28, 53,  8, 41, 24, 57, 12, 37 },
	{ 43,  6, 55, 26, 39, 10, 59, 22 },
	{ 54, 27, 42,  7, 58, 23, 38, 11 },
}
local _step = 64

return {
	name = "knight",
	header = function()
		local lines = {
			"",
			U.center_in("knight's tour  —  visiting every square (Beverly, 1848)", U.DASH_WIDTH),
			"",
		}
		for r = 1, 8 do
			local row = ""
			for c = 1, 8 do
				local v = TOUR[r][c]
				if v == _step then
					row = row .. string.format(" [%2d]", v)
				elseif v < _step then
					row = row .. string.format("  %2d ", v)
				else
					row = row .. "   · "
				end
			end
			lines[#lines + 1] = U.center_in(row, U.DASH_WIDTH)
		end
		lines[#lines + 1] = ""
		if _step < 64 then
			lines[#lines + 1] = U.center_in(string.format("step  %d / 64", _step), U.DASH_WIDTH)
		else
			lines[#lines + 1] = U.center_in("complete  —  rows & columns each sum to 260", U.DASH_WIDTH)
		end
		lines[#lines + 1] = ""
		return table.concat(lines, "\n")
	end,
	keys = common.common_keys,
	on_open = function()
		_step = 0
		timers.start("knight", 220, function()
			_step = _step + 1
			return _step < 64
		end)
	end,
}
