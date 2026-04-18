--- pi — animated continued-fraction convergents of π
local U = require("noethervim-tableaux.util")
local common = require("noethervim-tableaux.presets._common")
local timers = require("noethervim-tableaux.timers")

local CONVERGENTS = {
	{ num = 3,        den = 1,      val = "3.000000000" },
	{ num = 22,       den = 7,      val = "3.142857143" },
	{ num = 333,      den = 106,    val = "3.141509434" },
	{ num = 355,      den = 113,    val = "3.141592920" },
	{ num = 103993,   den = 33102,  val = "3.141592653" },
	{ num = 104348,   den = 33215,  val = "3.141592654" },
}
local PI_TRUE = "3.141592653589793"
local _revealed = #CONVERGENTS

return {
	name = "pi",
	header = function()
		local revealed = math.min(_revealed, #CONVERGENTS)
		local lines = {
			"",
			U.center_in("π  in continued fractions    [3; 7, 15, 1, 292, 1, 1, ...]", U.DASH_WIDTH),
			"",
			U.center_in("convergent             decimal", U.DASH_WIDTH),
			U.center_in("─────────────          ──────────────", U.DASH_WIDTH),
		}
		for i = 1, revealed do
			local c = CONVERGENTS[i]
			local frac = string.format("%d / %d", c.num, c.den)
			local pad = math.max(0, 14 - U.width_of(frac))
			lines[#lines + 1] = U.center_in(frac .. string.rep(" ", pad) .. "         " .. c.val, U.DASH_WIDTH)
		end
		for _ = revealed, #CONVERGENTS - 1 do lines[#lines + 1] = "" end
		lines[#lines + 1] = ""
		lines[#lines + 1] = U.center_in("                  π  =  " .. PI_TRUE, U.DASH_WIDTH)
		lines[#lines + 1] = ""
		if revealed >= #CONVERGENTS then
			lines[#lines + 1] = U.center_in("rapid convergence  —  Diophantine approximation", U.DASH_WIDTH)
		else
			lines[#lines + 1] = ""
		end
		lines[#lines + 1] = ""
		return table.concat(lines, "\n")
	end,
	keys = common.common_keys,
	on_open = function()
		_revealed = 1
		timers.start("pi", 700, function()
			_revealed = _revealed + 1
			return _revealed <= #CONVERGENTS
		end)
	end,
}
