--- matrix — animated 2×2 matrix multiplication
local U = require("noethervim-tableaux.util")
local common = require("noethervim-tableaux.presets._common")
local timers = require("noethervim-tableaux.timers")

local A = { { 1, 2 }, { 3, 4 } }
local B = { { 5, 6 }, { 7, 8 } }

local function compute(i, j)
	return A[i][1] * B[1][j] + A[i][2] * B[2][j]
end

local _step = 4

local FORMULAS = {
	"C₁₁  =  1·5  +  2·7  =  19",
	"C₁₂  =  1·6  +  2·8  =  22",
	"C₂₁  =  3·5  +  4·7  =  43",
	"C₂₂  =  3·6  +  4·8  =  50",
}

return {
	name = "matrix",
	header = function()
		local function cell(val) return string.format("%2s", val == nil and "·" or tostring(val)) end
		local c11 = _step >= 1 and compute(1, 1) or nil
		local c12 = _step >= 2 and compute(1, 2) or nil
		local c21 = _step >= 3 and compute(2, 1) or nil
		local c22 = _step >= 4 and compute(2, 2) or nil
		local lines = {
			"",
			U.center_in("matrix multiplication  —  cell by cell", U.DASH_WIDTH),
			"",
			U.center_in("┌       ┐       ┌       ┐       ┌         ┐", U.DASH_WIDTH),
			U.center_in("│ 1   2 │       │ 5   6 │       │ " .. cell(c11) .. "   " .. cell(c12) .. " │", U.DASH_WIDTH),
			U.center_in("│       │   ×   │       │   =   │         │", U.DASH_WIDTH),
			U.center_in("│ 3   4 │       │ 7   8 │       │ " .. cell(c21) .. "   " .. cell(c22) .. " │", U.DASH_WIDTH),
			U.center_in("└       ┘       └       ┘       └         ┘", U.DASH_WIDTH),
			"",
		}
		if _step >= 1 and _step <= 4 then
			lines[#lines + 1] = U.center_in(FORMULAS[_step], U.DASH_WIDTH)
		else
			lines[#lines + 1] = U.center_in("", U.DASH_WIDTH)
		end
		lines[#lines + 1] = ""
		return table.concat(lines, "\n")
	end,
	keys = common.common_keys,
	on_open = function()
		_step = 0
		timers.start("matrix", 750, function()
			_step = _step + 1
			return _step <= 4
		end)
	end,
}
