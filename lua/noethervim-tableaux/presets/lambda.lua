--- lambda — animated β-reduction of a λ-expression
local U = require("noethervim-tableaux.util")
local common = require("noethervim-tableaux.presets._common")
local timers = require("noethervim-tableaux.timers")

local STEPS = {
	"(λx. λy. x + y)  3  4",
	"",
	"        ↓  β-reduce on x",
	"",
	"(λy. 3 + y)  4",
	"",
	"        ↓  β-reduce on y",
	"",
	"3 + 4",
	"",
	"        ↓",
	"",
	"7",
}
local _revealed = #STEPS

return {
	name = "lambda",
	header = function()
		local lines = { "", "" }
		for i = 1, #STEPS do
			if i <= _revealed then
				lines[#lines + 1] = U.center_in(STEPS[i], U.DASH_WIDTH)
			else
				lines[#lines + 1] = ""
			end
		end
		lines[#lines + 1] = ""
		lines[#lines + 1] = U.center_in("λ-calculus — β-reduction", U.DASH_WIDTH)
		lines[#lines + 1] = ""
		return table.concat(lines, "\n")
	end,
	keys = common.common_keys,
	on_open = function()
		_revealed = 1
		timers.start("lambda", 600, function()
			_revealed = _revealed + 1
			return _revealed < #STEPS
		end)
	end,
}
