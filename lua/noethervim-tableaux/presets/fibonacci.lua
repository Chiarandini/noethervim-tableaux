--- fibonacci — animated terms + golden ratio convergence
local U = require("noethervim-tableaux.util")
local common = require("noethervim-tableaux.presets._common")
local timers = require("noethervim-tableaux.timers")

local TOTAL = 14
local _revealed = TOTAL

return {
	name = "fibonacci",
	header = function()
		local seq = { 1, 1 }
		for i = 3, TOTAL do seq[i] = seq[i - 1] + seq[i - 2] end
		local visible = {}
		for i = 1, math.min(_revealed, #seq) do visible[i] = tostring(seq[i]) end
		local seq_text = table.concat(visible, ", ")
		local lines = {
			"",
			U.center_in("Fibonacci  —  approaching the golden ratio", U.DASH_WIDTH),
			"",
			U.center_in(seq_text, U.DASH_WIDTH),
			"",
			"",
		}
		if _revealed >= 2 then
			local r = seq[_revealed] / seq[_revealed - 1]
			lines[#lines + 1] = U.center_in(
				string.format("F(%d) / F(%d)  ≈  %.10f", _revealed, _revealed - 1, r),
				U.DASH_WIDTH)
		else
			lines[#lines + 1] = ""
		end
		lines[#lines + 1] = ""
		lines[#lines + 1] = U.center_in("           φ  =  1.6180339887...", U.DASH_WIDTH)
		lines[#lines + 1] = ""
		lines[#lines + 1] = ""
		lines[#lines + 1] = U.center_in("— Liber Abaci, c. 1202 —", U.DASH_WIDTH)
		lines[#lines + 1] = ""
		return table.concat(lines, "\n")
	end,
	keys = common.common_keys,
	on_open = function()
		_revealed = 1
		timers.start("fibonacci", 380, function()
			_revealed = _revealed + 1
			return _revealed < TOTAL
		end)
	end,
}
