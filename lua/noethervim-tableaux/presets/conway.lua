--- conway — animated Game of Life (glider)
local U = require("noethervim-tableaux.util")
local common = require("noethervim-tableaux.presets._common")
local timers = require("noethervim-tableaux.timers")

local ROWS, COLS = 9, 20
local _tick = 0
local _cache = nil

local function seed_grid()
	local g = {}
	for r = 1, ROWS do g[r] = {}; for c = 1, COLS do g[r][c] = 0 end end
	g[2][3] = 1
	g[3][4] = 1
	g[4][2], g[4][3], g[4][4] = 1, 1, 1
	return g
end

local function step(grid)
	local new = {}
	for r = 1, ROWS do
		new[r] = {}
		for c = 1, COLS do
			local n = 0
			for dr = -1, 1 do
				for dc = -1, 1 do
					if not (dr == 0 and dc == 0) then
						local rr, cc = r + dr, c + dc
						if rr >= 1 and rr <= ROWS and cc >= 1 and cc <= COLS
							and grid[rr][cc] == 1 then
							n = n + 1
						end
					end
				end
			end
			local alive = grid[r][c] == 1
			new[r][c] = ((alive and (n == 2 or n == 3)) or (not alive and n == 3)) and 1 or 0
		end
	end
	return new
end

local function frame(gen)
	if not _cache then _cache = { [0] = seed_grid() } end
	if _cache[gen] then return _cache[gen] end
	_cache[gen] = step(frame(gen - 1))
	return _cache[gen]
end

return {
	name = "conway",
	header = function()
		local grid = frame(_tick)
		local lines = {
			"",
			U.center_in("Conway's Game of Life  —  glider", U.DASH_WIDTH),
			"",
		}
		for r = 1, ROWS do
			local row = ""
			for c = 1, COLS do
				row = row .. (grid[r][c] == 1 and " ●" or " ·")
			end
			lines[#lines + 1] = U.center_in(row, U.DASH_WIDTH)
		end
		lines[#lines + 1] = ""
		lines[#lines + 1] = U.center_in("generation " .. _tick, U.DASH_WIDTH)
		lines[#lines + 1] = ""
		return table.concat(lines, "\n")
	end,
	keys = common.common_keys,
	on_open = function()
		_tick = 0
		_cache = { [0] = seed_grid() }
		timers.start("conway", 480, function()
			_tick = _tick + 1
			-- Reset once the glider has flown off-grid (~gen 30).
			if _tick > 30 then
				_cache = { [0] = seed_grid() }
				_tick = 0
			end
			return true
		end)
	end,
}
