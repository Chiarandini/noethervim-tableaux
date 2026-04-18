--- Shared helpers used by every preset.
local M = {}

--- Width of the dashboard "scene" content. Snacks centers each line of the
--- header independently, so padding all lines to a common width keeps blocks
--- visually aligned after centering.
M.DASH_WIDTH = 60

function M.width_of(s) return vim.fn.strdisplaywidth(s) end

function M.pad_right(s, width)
	return s .. string.rep(" ", math.max(0, width - M.width_of(s)))
end

function M.center_in(s, width)
	local w = M.width_of(s)
	local left = math.max(0, math.floor((width - w) / 2))
	return string.rep(" ", left) .. s .. string.rep(" ", math.max(0, width - w - left))
end

--- Word-wrap a string into lines no wider than `width` display cells.
function M.word_wrap(text, width)
	local lines = {}
	local line = ""
	for word in text:gmatch("%S+") do
		if line == "" then
			line = word
		elseif M.width_of(line) + 1 + M.width_of(word) <= width then
			line = line .. " " .. word
		else
			lines[#lines + 1] = line
			line = word
		end
	end
	if line ~= "" then lines[#lines + 1] = line end
	return lines
end

--- Stable per-day index into a 1..n list. Same all day, changes at midnight.
function M.day_index(n)
	local t = os.date("*t")
	return ((t.year * 1000 + t.yday) % n) + 1
end

-- ── Sky / scene helpers (used by the constellation preset and vault) ─────

local SUN_PULSE = { "☀", "◉", "☀", "○" }
function M.sun_char(tick)
	return SUN_PULSE[(tick % #SUN_PULSE) + 1]
end

--- A star that fades on/off with `tick` — for soft twinkle effects at
--- liminal hours (dawn, dusk, evening) and inside the vault gem.
function M.fading_star(tick, seed, glyph)
	local phase = (tick + seed) % 4
	if phase == 2 or phase == 3 then return " " end
	return glyph or "✧"
end

--- Wrap a scene's body lines with a trailing tagline + optional weather line,
--- then concat into a single header string.
function M.finish_scene(lines, tagline, weather_label)
	lines[#lines + 1] = ""
	lines[#lines + 1] = M.center_in(tagline, M.DASH_WIDTH)
	if weather_label then
		lines[#lines + 1] = M.center_in(weather_label, M.DASH_WIDTH)
	end
	lines[#lines + 1] = ""
	return table.concat(lines, "\n")
end

return M
