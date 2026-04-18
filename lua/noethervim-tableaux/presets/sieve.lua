--- sieve — animated Sieve of Eratosthenes (1..36)
local U = require("noethervim-tableaux.util")
local common = require("noethervim-tableaux.presets._common")
local timers = require("noethervim-tableaux.timers")

local PRIMES = { 2, 3, 5, 7 }
local N = 36
local _passes = #PRIMES

return {
	name = "sieve",
	header = function()
		local composite = {}
		for i = 1, math.min(_passes, #PRIMES) do
			local p = PRIMES[i]
			for k = 2 * p, N, p do composite[k] = true end
		end
		local lines = {
			"",
			U.center_in("the primes reveal themselves", U.DASH_WIDTH),
			"",
		}
		for row = 0, 5 do
			local parts = {}
			for col = 1, 6 do
				local i = row * 6 + col
				if i == 1 or composite[i] then
					parts[#parts + 1] = "   ·"
				else
					parts[#parts + 1] = string.format("%4d", i)
				end
			end
			lines[#lines + 1] = U.center_in(table.concat(parts, "  "), U.DASH_WIDTH)
		end
		lines[#lines + 1] = ""
		if _passes >= #PRIMES then
			lines[#lines + 1] = U.center_in("11 primes  ≤  36", U.DASH_WIDTH)
		else
			lines[#lines + 1] = U.center_in(
				"next: cross out multiples of " .. tostring(PRIMES[_passes + 1]),
				U.DASH_WIDTH)
		end
		lines[#lines + 1] = ""
		lines[#lines + 1] = U.center_in("Sieve of Eratosthenes", U.DASH_WIDTH)
		lines[#lines + 1] = ""
		return table.concat(lines, "\n")
	end,
	keys = common.common_keys,
	on_open = function()
		_passes = 0
		timers.start("sieve", 850, function()
			_passes = _passes + 1
			return _passes <= #PRIMES
		end)
	end,
}
