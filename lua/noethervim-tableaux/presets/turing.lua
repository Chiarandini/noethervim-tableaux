--- turing — animated TM incrementing 0111 → 1000, then auto-restart
local U = require("noethervim-tableaux.util")
local common = require("noethervim-tableaux.presets._common")
local timers = require("noethervim-tableaux.timers")

local function init_state()
	return {
		tape       = { ".", ".", "0", "1", "1", "1", ".", ".", "." },
		head       = 6,
		state      = "inc",
		step       = 0,
		halted     = false,
		post_halt  = 0,
	}
end

local _tm = nil

local function step_tm(s)
	if s.halted then return end
	s.step = s.step + 1
	local cell = s.tape[s.head]
	if cell == "1" then
		s.tape[s.head] = "0"
		s.head = math.max(1, s.head - 1)
	else
		s.tape[s.head] = "1"
		s.state = "halt"
		s.halted = true
	end
end

return {
	name = "turing",
	header = function()
		if not _tm then _tm = init_state() end
		local s = _tm
		local cell_w = 3
		local tape_row = ""
		for i = 1, #s.tape do
			tape_row = tape_row .. " " .. s.tape[i] .. " "
		end
		local pointer_row = string.rep(" ", (s.head - 1) * cell_w) .. " ▲ "
		local lines = {
			"",
			U.center_in("a Turing machine  —  incrementing  0111 → 1000", U.DASH_WIDTH),
			"",
			U.center_in(tape_row, U.DASH_WIDTH),
			U.center_in(pointer_row, U.DASH_WIDTH),
			"",
			U.center_in(string.format("state:  %s        step:  %d", s.state, s.step), U.DASH_WIDTH),
			"",
		}
		if s.halted then
			local result = table.concat(s.tape):gsub("%.", "")
			lines[#lines + 1] = U.center_in("halted  —  result: " .. result, U.DASH_WIDTH)
		else
			lines[#lines + 1] = U.center_in("rule:  if 1, write 0, move left;  if 0, write 1, halt", U.DASH_WIDTH)
		end
		lines[#lines + 1] = ""
		return table.concat(lines, "\n")
	end,
	keys = common.common_keys,
	on_open = function()
		_tm = init_state()
		timers.start("turing", 700, function()
			if _tm and _tm.halted then
				_tm.post_halt = _tm.post_halt + 1
				if _tm.post_halt >= 5 then _tm = init_state() end
			elseif _tm then
				step_tm(_tm)
			end
			return true
		end)
	end,
}
