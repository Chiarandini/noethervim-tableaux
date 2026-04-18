--- lissajous — animated parametric curve, ratio rotates daily
local U = require("noethervim-tableaux.util")
local common = require("noethervim-tableaux.presets._common")
local timers = require("noethervim-tableaux.timers")

local W, H = 50, 16
local RATIOS = {
	{ a = 1, b = 1, name = "1 : 1  (line / ellipse)" },
	{ a = 1, b = 2, name = "1 : 2  (figure-eight)" },
	{ a = 2, b = 3, name = "2 : 3  (3-lobe)" },
	{ a = 3, b = 4, name = "3 : 4  (pretzel)" },
	{ a = 5, b = 4, name = "5 : 4  (multi-loop)" },
}
local _canvas, _t = nil, 0

local function init()
	_canvas = {}
	for r = 1, H do
		_canvas[r] = {}
		for c = 1, W do _canvas[r][c] = " " end
	end
	_t = 0
end

return {
	name = "lissajous",
	header = function()
		if not _canvas then init() end
		local r = RATIOS[U.day_index(#RATIOS)]
		local lines = {
			"",
			U.center_in("Lissajous figure  —  ratio  " .. r.name, U.DASH_WIDTH),
			"",
		}
		for i = 1, H do
			local row = _canvas and _canvas[i] or {}
			lines[#lines + 1] = U.center_in(table.concat(row), U.DASH_WIDTH)
		end
		lines[#lines + 1] = ""
		lines[#lines + 1] = U.center_in("x = sin(a·t + π/2)     y = sin(b·t)", U.DASH_WIDTH)
		lines[#lines + 1] = ""
		return table.concat(lines, "\n")
	end,
	keys = common.common_keys,
	on_open = function()
		init()
		local r = RATIOS[U.day_index(#RATIOS)]
		timers.start("lissajous", 90, function()
			if not _canvas then return false end
			for _ = 1, 6 do
				_t = _t + 0.04
				local x = math.sin(r.a * _t + math.pi / 2)
				local y = math.sin(r.b * _t)
				local cx = math.floor((x + 1) / 2 * (W - 1)) + 1
				local cy = math.floor((y + 1) / 2 * (H - 1)) + 1
				if cx >= 1 and cx <= W and cy >= 1 and cy <= H then
					_canvas[cy][cx] = "·"
				end
			end
			return _t < 60
		end)
	end,
}
