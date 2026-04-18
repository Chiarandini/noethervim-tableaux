--- cayley — Cayley table for a small group (rotates daily)
local U = require("noethervim-tableaux.util")
local common = require("noethervim-tableaux.presets._common")

local GROUPS = {
	{
		name = "the Klein 4-group  V",
		op   = "·",
		els  = { "e", "a", "b", "c" },
		rows = {
			{ "e", "a", "b", "c" },
			{ "a", "e", "c", "b" },
			{ "b", "c", "e", "a" },
			{ "c", "b", "a", "e" },
		},
		note = "every element is its own inverse",
	},
	{
		name = "the cyclic group  Z/4",
		op   = "+",
		els  = { "0", "1", "2", "3" },
		rows = {
			{ "0", "1", "2", "3" },
			{ "1", "2", "3", "0" },
			{ "2", "3", "0", "1" },
			{ "3", "0", "1", "2" },
		},
		note = "each row a cyclic shift of the last",
	},
	{
		name = "the cyclic group  Z/5",
		op   = "+",
		els  = { "0", "1", "2", "3", "4" },
		rows = {
			{ "0", "1", "2", "3", "4" },
			{ "1", "2", "3", "4", "0" },
			{ "2", "3", "4", "0", "1" },
			{ "3", "4", "0", "1", "2" },
			{ "4", "0", "1", "2", "3" },
		},
		note = "prime order — a simple group",
	},
	{
		name = "the symmetric group  S₃",
		op   = "∘",
		els  = { "e", "r", "r²", "s", "rs", "r²s" },
		rows = {
			{ "e",   "r",   "r²",  "s",   "rs",  "r²s" },
			{ "r",   "r²",  "e",   "rs",  "r²s", "s"   },
			{ "r²",  "e",   "r",   "r²s", "s",   "rs"  },
			{ "s",   "r²s", "rs",  "e",   "r²",  "r"   },
			{ "rs",  "s",   "r²s", "r",   "e",   "r²"  },
			{ "r²s", "rs",  "s",   "r²",  "r",   "e"   },
		},
		note = "non-abelian — order matters",
	},
}

return {
	name = "cayley",
	header = function()
		local g = GROUPS[U.day_index(#GROUPS)]
		local n = #g.els
		local cw = 4
		local hdr = string.format("  %s  │", g.op)
		for _, e in ipairs(g.els) do hdr = hdr .. string.format("  %-" .. (cw - 2) .. "s", e) end
		local sep = "─────┼" .. string.rep("─", cw * n + 1)
		local lines = {
			"",
			U.center_in(g.name, U.DASH_WIDTH),
			"",
			U.center_in(hdr, U.DASH_WIDTH),
			U.center_in(sep, U.DASH_WIDTH),
		}
		for i = 1, n do
			local row = string.format("  %-" .. (cw - 2) .. "s │", g.els[i])
			for j = 1, n do row = row .. string.format("  %-" .. (cw - 2) .. "s", g.rows[i][j]) end
			lines[#lines + 1] = U.center_in(row, U.DASH_WIDTH)
		end
		lines[#lines + 1] = ""
		lines[#lines + 1] = U.center_in("— " .. g.note .. " —", U.DASH_WIDTH)
		lines[#lines + 1] = ""
		return table.concat(lines, "\n")
	end,
	keys = common.common_keys,
}
