--- catalan — Dyck paths in rotating notation
local U = require("noethervim-tableaux.util")
local common = require("noethervim-tableaux.presets._common")

local function dyck_words(n)
	if n == 0 then return { "" } end
	local result = {}
	for k = 0, n - 1 do
		for _, a in ipairs(dyck_words(k)) do
			for _, b in ipairs(dyck_words(n - 1 - k)) do
				result[#result + 1] = "(" .. a .. ")" .. b
			end
		end
	end
	return result
end

local NOTATIONS = {
	{ name = "matched parentheses", up = "(", down = ")" },
	{ name = "U / D moves",         up = "U", down = "D" },
	{ name = "up / down arrows",    up = "↑", down = "↓" },
}

return {
	name = "catalan",
	header = function()
		local n = 3
		local words = dyck_words(n)
		local notation = NOTATIONS[U.day_index(#NOTATIONS)]
		local lines = {
			"",
			U.center_in("Catalan numbers  —  counting Dyck paths", U.DASH_WIDTH),
			"",
			U.center_in(string.format("C_%d  =  %d        notation: %s",
				n, #words, notation.name), U.DASH_WIDTH),
			"",
		}
		for _, w in ipairs(words) do
			local parts = {}
			for i = 1, #w do
				local ch = w:sub(i, i)
				parts[#parts + 1] = (ch == "(") and notation.up or notation.down
			end
			lines[#lines + 1] = U.center_in(table.concat(parts, "  "), U.DASH_WIDTH)
		end
		lines[#lines + 1] = ""
		lines[#lines + 1] = U.center_in("1, 1, 2, 5, 14, 42, 132, 429, 1430, ...", U.DASH_WIDTH)
		lines[#lines + 1] = ""
		lines[#lines + 1] = U.center_in("C_n  =  (1 / (n+1)) · ( 2n choose n )", U.DASH_WIDTH)
		lines[#lines + 1] = ""
		return table.concat(lines, "\n")
	end,
	keys = common.common_keys,
}
