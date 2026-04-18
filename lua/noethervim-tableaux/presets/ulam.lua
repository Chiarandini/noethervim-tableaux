--- ulam — Ulam spiral with primes marked
local U = require("noethervim-tableaux.util")
local common = require("noethervim-tableaux.presets._common")

local function ulam_grid()
	local size = 7
	local grid = {}
	for r = 1, size do grid[r] = {}; for c = 1, size do grid[r][c] = 0 end end
	local cx, cy = 4, 4
	local dx = { 1, 0, -1, 0 }
	local dy = { 0, -1, 0, 1 }
	local x, y, dir = cx, cy, 1
	local leg, legs_done, num = 1, 0, 1
	grid[y][x] = num
	while num < size * size do
		for _ = 1, leg do
			if num >= size * size then break end
			x, y = x + dx[dir], y + dy[dir]
			num = num + 1
			if x >= 1 and x <= size and y >= 1 and y <= size then grid[y][x] = num end
		end
		dir = (dir % 4) + 1
		legs_done = legs_done + 1
		if legs_done % 2 == 0 then leg = leg + 1 end
	end
	return grid, size
end

local function is_prime(n)
	if n < 2 then return false end
	if n < 4 then return true end
	if n % 2 == 0 then return false end
	local d = 3
	while d * d <= n do
		if n % d == 0 then return false end
		d = d + 2
	end
	return true
end

return {
	name = "ulam",
	header = function()
		local grid, size = ulam_grid()
		local lines = {
			"",
			U.center_in("the Ulam spiral  —  primes on diagonals", U.DASH_WIDTH),
			"",
		}
		for r = 1, size do
			local row = ""
			for c = 1, size do
				local v = grid[r][c]
				if is_prime(v) then
					row = row .. string.format(" *%-3d", v)
				else
					row = row .. string.format("  %-3d", v)
				end
			end
			lines[#lines + 1] = U.center_in(row, U.DASH_WIDTH)
		end
		lines[#lines + 1] = ""
		lines[#lines + 1] = U.center_in("(Ulam, 1963 — doodled during a dull talk)", U.DASH_WIDTH)
		lines[#lines + 1] = ""
		return table.concat(lines, "\n")
	end,
	keys = common.common_keys,
}
