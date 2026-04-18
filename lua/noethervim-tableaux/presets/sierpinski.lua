--- sierpinski — Pascal's triangle mod 2, building row by row
local U = require("noethervim-tableaux.util")
local common = require("noethervim-tableaux.presets._common")
local timers = require("noethervim-tableaux.timers")

local TOTAL = 16
local _tick = TOTAL

return {
	name = "sierpinski",
	header = function()
		local visible = math.min(_tick + 1, TOTAL)
		local max_w = 2 * (TOTAL - 1) + 1
		local lines = { "", "" }
		for r = 0, visible - 1 do
			local cells = {}
			for c = 0, r do
				local rb, cb = r, c
				local on = true
				while cb > 0 do
					if cb % 2 > rb % 2 then on = false; break end
					rb = math.floor(rb / 2); cb = math.floor(cb / 2)
				end
				cells[#cells + 1] = on and "▲" or " "
			end
			local row = table.concat(cells, " ")
			local w = U.width_of(row)
			local pad = math.max(0, math.floor((max_w - w) / 2))
			lines[#lines + 1] = string.rep(" ", pad) .. row
		end
		for _ = visible, TOTAL - 1 do lines[#lines + 1] = "" end
		lines[#lines + 1] = ""
		lines[#lines + 1] = U.center_in("Sierpiński  —  Pascal's triangle mod 2", U.DASH_WIDTH)
		lines[#lines + 1] = ""
		return table.concat(lines, "\n")
	end,
	keys = common.common_keys,
	on_open = function()
		_tick = 0
		timers.start("sierpinski", 220, function()
			_tick = _tick + 1
			return _tick < TOTAL
		end)
	end,
}
