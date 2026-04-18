--- collatz — animated 3n+1 trajectory (seed rotates daily)
local U = require("noethervim-tableaux.util")
local common = require("noethervim-tableaux.presets._common")
local timers = require("noethervim-tableaux.timers")

local SEEDS = { 6, 7, 9, 11, 12, 15, 18, 21, 25 }

local function trajectory(start)
	local seq = { start }
	local n, safety = start, 300
	while n > 1 and safety > 0 do
		if n % 2 == 0 then n = n / 2 else n = 3 * n + 1 end
		seq[#seq + 1] = n
		safety = safety - 1
	end
	return seq
end

local _revealed = nil
local _seq = nil

local function refresh_sequence()
	_seq = trajectory(SEEDS[U.day_index(#SEEDS)])
end

return {
	name = "collatz",
	header = function()
		if not _seq then refresh_sequence() end
		local seq = _seq or { 0 }
		local revealed = math.min(_revealed or #seq, #seq)
		local parts = {}
		for i = 1, revealed do parts[#parts + 1] = tostring(seq[i]) end
		local wrapped = U.word_wrap(table.concat(parts, "  →  "), 50)
		local seed = SEEDS[U.day_index(#SEEDS)]
		local lines = {
			"",
			U.center_in("3n + 1  —  start at " .. seed, U.DASH_WIDTH),
			"",
		}
		for _, w in ipairs(wrapped) do
			lines[#lines + 1] = U.center_in(w, U.DASH_WIDTH)
		end
		for _ = #wrapped, 3 do lines[#lines + 1] = "" end
		lines[#lines + 1] = ""
		if revealed >= #seq then
			lines[#lines + 1] = U.center_in("⇒ every trajectory ends at 1  (conjecturally)", U.DASH_WIDTH)
		else
			lines[#lines + 1] = ""
		end
		lines[#lines + 1] = ""
		lines[#lines + 1] = U.center_in("— the Collatz conjecture —", U.DASH_WIDTH)
		lines[#lines + 1] = ""
		return table.concat(lines, "\n")
	end,
	keys = common.common_keys,
	on_open = function()
		refresh_sequence()
		_revealed = 1
		timers.start("collatz", 400, function()
			_revealed = _revealed + 1
			return _revealed < #(_seq or {})
		end)
	end,
}
