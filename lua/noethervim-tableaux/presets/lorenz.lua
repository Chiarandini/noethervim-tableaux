--- lorenz — animated butterfly attractor in the X-Z plane
local U = require("noethervim-tableaux.util")
local common = require("noethervim-tableaux.presets._common")
local timers = require("noethervim-tableaux.timers")

local W, H = 50, 16
local X_MIN, X_MAX = -25.0, 25.0
local Z_MIN, Z_MAX = 0.0, 50.0
local DT = 0.01
local STEPS_PER_TICK = 30
local _state = nil
local _canvas = nil

local function init()
	_state = { x = 0.1, y = 0.0, z = 0.0 }
	_canvas = {}
	for r = 1, H do
		_canvas[r] = {}
		for c = 1, W do _canvas[r][c] = " " end
	end
end

local function step()
	if not _state or not _canvas then return end
	local s = _state
	local sigma, rho, beta = 10.0, 28.0, 8.0 / 3.0
	local dx = sigma * (s.y - s.x)
	local dy = s.x * (rho - s.z) - s.y
	local dz = s.x * s.y - beta * s.z
	s.x = s.x + dx * DT
	s.y = s.y + dy * DT
	s.z = s.z + dz * DT
	local cx = math.floor((s.x - X_MIN) / (X_MAX - X_MIN) * (W - 1)) + 1
	local cy = H - math.floor((s.z - Z_MIN) / (Z_MAX - Z_MIN) * (H - 1))
	if cx >= 1 and cx <= W and cy >= 1 and cy <= H then
		_canvas[cy][cx] = "·"
	end
end

return {
	name = "lorenz",
	header = function()
		if not _canvas then init() end
		local lines = {
			"",
			U.center_in("the Lorenz attractor  —  butterfly chaos", U.DASH_WIDTH),
			"",
		}
		for r = 1, H do
			local row = _canvas and _canvas[r] or {}
			lines[#lines + 1] = U.center_in(table.concat(row), U.DASH_WIDTH)
		end
		lines[#lines + 1] = ""
		lines[#lines + 1] = U.center_in("dx/dt = σ(y−x)   dy/dt = x(ρ−z) − y   dz/dt = xy − βz", U.DASH_WIDTH)
		lines[#lines + 1] = ""
		return table.concat(lines, "\n")
	end,
	keys = common.common_keys,
	on_open = function()
		init()
		timers.start("lorenz", 120, function()
			for _ = 1, STEPS_PER_TICK do step() end
			return true
		end)
	end,
}
