--- mandelbrot — animated escape-time render, max iter grows per tick
local U = require("noethervim-tableaux.util")
local common = require("noethervim-tableaux.presets._common")
local timers = require("noethervim-tableaux.timers")

local W, H = 50, 18
local X_MIN, X_MAX = -2.0, 0.6
local Y_MIN, Y_MAX = -1.0, 1.0
local RAMP = " .,-:;+*=%#@"
local _tick = 12

local function escape_iter(cx, cy, max_iter)
	local zx, zy = 0.0, 0.0
	for i = 0, max_iter do
		if zx * zx + zy * zy > 4.0 then return i end
		local zx2 = zx * zx - zy * zy + cx
		zy = 2 * zx * zy + cy
		zx = zx2
	end
	return max_iter + 1
end

return {
	name = "mandelbrot",
	header = function()
		local max_iter = math.min(6 + _tick * 4, 60)
		local lines = {
			"",
			U.center_in("the Mandelbrot set  —  detail emerging", U.DASH_WIDTH),
			"",
		}
		for r = 0, H - 1 do
			local row = ""
			for c = 0, W - 1 do
				local cx = X_MIN + (X_MAX - X_MIN) * (c / (W - 1))
				local cy = Y_MIN + (Y_MAX - Y_MIN) * (r / (H - 1))
				local n = escape_iter(cx, cy, max_iter)
				if n > max_iter then
					row = row .. " "
				else
					local idx = math.min(#RAMP,
						math.floor((n / max_iter) * (#RAMP - 1)) + 1)
					row = row .. RAMP:sub(idx, idx)
				end
			end
			lines[#lines + 1] = U.center_in(row, U.DASH_WIDTH)
		end
		lines[#lines + 1] = ""
		lines[#lines + 1] = U.center_in("max iterations:  " .. max_iter, U.DASH_WIDTH)
		lines[#lines + 1] = ""
		return table.concat(lines, "\n")
	end,
	keys = common.common_keys,
	on_open = function()
		_tick = 0
		timers.start("mandelbrot", 600, function()
			_tick = _tick + 1
			return _tick < 12
		end)
	end,
}
