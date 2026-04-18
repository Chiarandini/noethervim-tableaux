--- random-walk — animated CLT histogram
local U = require("noethervim-tableaux.util")
local common = require("noethervim-tableaux.presets._common")
local timers = require("noethervim-tableaux.timers")

local BINS = 41   -- positions -20..+20
local HEIGHT = 9
local BATCH = 150
local MAX_TICKS = 30
local TIP = { "▁", "▂", "▃", "▄", "▅", "▆", "▇" }

local _walks = nil
local _tick = MAX_TICKS

local function simulate()
	math.randomseed(os.time() + vim.fn.getpid())
	local positions = {}
	for i = 1, BATCH * MAX_TICKS do
		local pos = 0
		for _ = 1, 50 do
			pos = pos + (math.random(2) == 1 and -1 or 1)
		end
		positions[i] = pos
	end
	return positions
end

return {
	name = "random-walk",
	header = function()
		if not _walks then _walks = simulate() end
		local revealed = math.min(_tick * BATCH, #_walks)
		local bins = {}
		for b = -20, 20 do bins[b] = 0 end
		for i = 1, revealed do
			local p = _walks[i]
			if p < -20 then p = -20 elseif p > 20 then p = 20 end
			bins[p] = bins[p] + 1
		end
		local max = 0
		for _, v in pairs(bins) do if v > max then max = v end end

		local lines = {
			"",
			U.center_in("random walks  →  central limit theorem", U.DASH_WIDTH),
			"",
		}
		for canvas_row = 1, HEIGHT do
			local row = ""
			local cell_level = HEIGHT - canvas_row + 1
			for b = -20, 20 do
				local h = max > 0 and (bins[b] / max) * HEIGHT or 0
				if h >= cell_level then
					row = row .. "█"
				elseif h > cell_level - 1 then
					local frac = h - (cell_level - 1)
					local idx = math.min(7, math.max(1, math.ceil(frac * 7)))
					row = row .. TIP[idx]
				else
					row = row .. " "
				end
			end
			lines[#lines + 1] = U.center_in(row, U.DASH_WIDTH)
		end
		lines[#lines + 1] = U.center_in(string.rep("─", BINS), U.DASH_WIDTH)
		lines[#lines + 1] = U.center_in("-20            0            +20", U.DASH_WIDTH)
		lines[#lines + 1] = ""
		lines[#lines + 1] = U.center_in(
			string.format("%d walks  ·  50 steps each  →  N(0, 50)", revealed),
			U.DASH_WIDTH)
		lines[#lines + 1] = ""
		return table.concat(lines, "\n")
	end,
	keys = common.common_keys,
	on_open = function()
		_walks = nil
		_tick = 1
		timers.start("random-walk", 250, function()
			_tick = _tick + 1
			return _tick <= MAX_TICKS
		end)
	end,
}
