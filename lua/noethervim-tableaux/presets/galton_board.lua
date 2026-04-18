--- galton-board — animated binomial accumulation
local U = require("noethervim-tableaux.util")
local common = require("noethervim-tableaux.presets._common")
local timers = require("noethervim-tableaux.timers")

local PEGS = 8
local _counts = nil

return {
	name = "galton-board",
	header = function()
		if not _counts then
			_counts = {}
			for i = 0, PEGS do _counts[i] = 0 end
		end
		local total = 0
		for _, c in pairs(_counts) do total = total + c end
		local max = 1
		for _, c in pairs(_counts) do if c > max then max = c end end

		local lines = {
			"",
			U.center_in("Galton board  —  binomial → normal", U.DASH_WIDTH),
			"",
			U.center_in("●", U.DASH_WIDTH),
			"",
		}
		for i = 1, PEGS do
			local row = ""
			for _ = 1, i do row = row .. "·  " end
			lines[#lines + 1] = U.center_in(row:gsub("%s+$", ""), U.DASH_WIDTH)
		end
		lines[#lines + 1] = ""
		for h = 4, 1, -1 do
			local row = ""
			for i = 0, PEGS do
				local bh = (_counts[i] / max) * 8
				if bh >= h * 2 then row = row .. " █ "
				elseif bh >= h * 2 - 1 then row = row .. " ▄ "
				else row = row .. "   " end
			end
			lines[#lines + 1] = U.center_in(row, U.DASH_WIDTH)
		end
		local nums = ""
		for i = 0, PEGS do nums = nums .. string.format("%-3d", _counts[i]) end
		lines[#lines + 1] = U.center_in(nums, U.DASH_WIDTH)
		lines[#lines + 1] = ""
		lines[#lines + 1] = U.center_in(
			string.format("%d balls dropped  →  Binomial(8, ½)", total),
			U.DASH_WIDTH)
		lines[#lines + 1] = ""
		return table.concat(lines, "\n")
	end,
	keys = common.common_keys,
	on_open = function()
		_counts = {}
		for i = 0, PEGS do _counts[i] = 0 end
		math.randomseed(os.time() + vim.fn.getpid())
		timers.start("galton-board", 220, function()
			for _ = 1, 5 do
				local bin = 0
				for _ = 1, PEGS do
					if math.random(2) == 1 then bin = bin + 1 end
				end
				_counts[bin] = (_counts[bin] or 0) + 1
			end
			local total = 0
			for _, c in pairs(_counts) do total = total + c end
			return total < 400
		end)
	end,
}
