--- cantor — animated middle-thirds removal
local U = require("noethervim-tableaux.util")
local common = require("noethervim-tableaux.presets._common")
local timers = require("noethervim-tableaux.timers")

local WIDTH = 54
local MAX = 5
local _revealed = MAX

local function intervals(iter)
	if iter == 0 then return { { 0, WIDTH } } end
	local prev = intervals(iter - 1)
	local result = {}
	for _, seg in ipairs(prev) do
		local len = seg[2] - seg[1]
		local third = math.floor(len / 3)
		if third >= 1 then
			result[#result + 1] = { seg[1], seg[1] + third }
			result[#result + 1] = { seg[2] - third, seg[2] }
		else
			result[#result + 1] = seg
		end
	end
	return result
end

local function line_at(iter)
	local segs = intervals(iter)
	local cells = {}
	for i = 1, WIDTH do cells[i] = " " end
	for _, seg in ipairs(segs) do
		for i = seg[1] + 1, seg[2] do cells[i] = "█" end
	end
	return table.concat(cells)
end

return {
	name = "cantor",
	header = function()
		local lines = {
			"",
			U.center_in("the Cantor set  —  remove the middle third", U.DASH_WIDTH),
			"",
		}
		for i = 0, _revealed do
			lines[#lines + 1] = U.center_in(line_at(i) .. "   iter " .. i, U.DASH_WIDTH)
		end
		for _ = _revealed + 1, MAX do lines[#lines + 1] = "" end
		lines[#lines + 1] = ""
		lines[#lines + 1] = U.center_in("measure  →  0       cardinality  =  c  (continuum)", U.DASH_WIDTH)
		lines[#lines + 1] = ""
		return table.concat(lines, "\n")
	end,
	keys = common.common_keys,
	on_open = function()
		_revealed = 0
		timers.start("cantor", 700, function()
			_revealed = _revealed + 1
			return _revealed <= MAX
		end)
	end,
}
