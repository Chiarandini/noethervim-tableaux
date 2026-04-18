--- truth-table — daily-rotating tautologies
local U = require("noethervim-tableaux.util")
local common = require("noethervim-tableaux.presets._common")

local TABLES = {
	{
		name = "Material Implication",
		laws = "(p → q)   ≡   (¬p ∨ q)",
		cols = { "p", "q", "p → q", "¬p ∨ q" },
		rows = {
			{ "T", "T",   "T",        "T"      },
			{ "T", "F",   "F",        "F"      },
			{ "F", "T",   "T",        "T"      },
			{ "F", "F",   "T",        "T"      },
		},
	},
	{
		name = "Contraposition",
		laws = "(p → q)   ≡   (¬q → ¬p)",
		cols = { "p", "q", "p → q", "¬q → ¬p" },
		rows = {
			{ "T", "T",   "T",        "T"       },
			{ "T", "F",   "F",        "F"       },
			{ "F", "T",   "T",        "T"       },
			{ "F", "F",   "T",        "T"       },
		},
	},
	{
		name = "De Morgan's Law",
		laws = "¬(p ∧ q)   ≡   (¬p ∨ ¬q)",
		cols = { "p", "q", "¬(p ∧ q)", "¬p ∨ ¬q" },
		rows = {
			{ "T", "T",   "F",          "F"        },
			{ "T", "F",   "T",          "T"        },
			{ "F", "T",   "T",          "T"        },
			{ "F", "F",   "T",          "T"        },
		},
	},
	{
		name = "Disjunctive Syllogism",
		laws = "((p ∨ q) ∧ ¬p)   →   q",
		cols = { "p", "q", "p ∨ q", "¬p", "(...) → q" },
		rows = {
			{ "T", "T",   "T",     "F",  "T"          },
			{ "T", "F",   "T",     "F",  "T"          },
			{ "F", "T",   "T",     "T",  "T"          },
			{ "F", "F",   "F",     "T",  "T"          },
		},
	},
}

return {
	name = "truth-table",
	header = function()
		local t = TABLES[U.day_index(#TABLES)]
		local lines = {
			"",
			U.center_in("truth table  —  " .. t.name, U.DASH_WIDTH),
			"",
			U.center_in(t.laws, U.DASH_WIDTH),
			"",
		}
		local widths = {}
		for i, col in ipairs(t.cols) do
			widths[i] = U.width_of(col)
			for _, r in ipairs(t.rows) do
				if U.width_of(r[i]) > widths[i] then widths[i] = U.width_of(r[i]) end
			end
			widths[i] = widths[i] + 2
		end
		local function format_row(vals)
			local out = ""
			for i, v in ipairs(vals) do
				local pad = math.max(0, widths[i] - U.width_of(v))
				local lp = math.floor(pad / 2)
				out = out .. string.rep(" ", lp) .. v .. string.rep(" ", pad - lp)
				if i < #vals then out = out .. " │ " end
			end
			return out
		end
		local sep = ""
		for i, w in ipairs(widths) do
			sep = sep .. string.rep("─", w)
			if i < #widths then sep = sep .. "─┼─" end
		end
		lines[#lines + 1] = U.center_in(format_row(t.cols), U.DASH_WIDTH)
		lines[#lines + 1] = U.center_in(sep, U.DASH_WIDTH)
		for _, r in ipairs(t.rows) do
			lines[#lines + 1] = U.center_in(format_row(r), U.DASH_WIDTH)
		end
		lines[#lines + 1] = ""
		lines[#lines + 1] = U.center_in("tautology  —  equivalent on every row", U.DASH_WIDTH)
		lines[#lines + 1] = ""
		return table.concat(lines, "\n")
	end,
	keys = common.common_keys,
}
