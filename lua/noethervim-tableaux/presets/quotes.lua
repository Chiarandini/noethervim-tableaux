--- quotes — daily-rotating, word-wrapped mathematician quote
--- Build factory: takes config and uses config.quotes if provided, otherwise
--- falls back to the bundled default list at data/math_quotes.lua.
local U = require("noethervim-tableaux.util")
local common = require("noethervim-tableaux.presets._common")

local M = {}

function M.build(config)
	local quotes_data = config.quotes
	if not quotes_data then
		local ok, defaults = pcall(require, "noethervim-tableaux.data.math_quotes")
		if ok then quotes_data = defaults end
	end

	return {
		name = "quotes",
		header = function()
			if not quotes_data or #quotes_data == 0 then
				return "  (no quotes available — pass `quotes = {...}` to setup)"
			end
			local q = quotes_data[U.day_index(#quotes_data)]
			local inner = 60
			local text_lines = U.word_wrap('"' .. q.text .. '"', inner)
			local byline = "— " .. q.author

			local lines = { "" }
			lines[#lines + 1] = "  ╭" .. string.rep("─", inner + 2) .. "╮"
			lines[#lines + 1] = "  │ " .. string.rep(" ", inner) .. " │"
			for _, ln in ipairs(text_lines) do
				lines[#lines + 1] = "  │ " .. U.center_in(ln, inner) .. " │"
			end
			lines[#lines + 1] = "  │ " .. string.rep(" ", inner) .. " │"
			lines[#lines + 1] = "  │ " .. U.pad_right("", math.max(0, inner - U.width_of(byline)))
				.. byline .. " │"
			lines[#lines + 1] = "  │ " .. string.rep(" ", inner) .. " │"
			lines[#lines + 1] = "  ╰" .. string.rep("─", inner + 2) .. "╯"
			lines[#lines + 1] = ""
			return table.concat(lines, "\n")
		end,
		keys = common.common_keys,
	}
end

return M
