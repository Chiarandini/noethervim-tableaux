--- fundamental-polygon — closed surfaces by edge identification
local U = require("noethervim-tableaux.util")
local common = require("noethervim-tableaux.presets._common")

local SURFACES = {
	{
		name  = "Torus  T²",
		top   = "──── a ────►",
		bot   = "──── a ────►",
		ltop  = "▲", lbot = "▲", rtop = "▲", rbot = "▲",
		left  = "b", right = "b",
		facts = "π₁(T²) = ℤ × ℤ        χ = 0       genus 1       orientable",
	},
	{
		name  = "Klein bottle  K",
		top   = "──── a ────►",
		bot   = "──── a ────►",
		ltop  = "▲", lbot = "▲", rtop = "▼", rbot = "▼",
		left  = "b", right = "b",
		facts = "π₁(K) = ⟨a,b | abab⁻¹⟩       χ = 0     non-orientable",
	},
	{
		name  = "Real projective plane  RP²",
		top   = "──── a ────►",
		bot   = "◄─── a ────",
		ltop  = "▲", lbot = "▲", rtop = "▼", rbot = "▼",
		left  = "a", right = "a",
		facts = "π₁(RP²) = ℤ/2          χ = 1         non-orientable",
	},
	{
		name  = "Cylinder  S¹ × I",
		top   = "──── a ────►",
		bot   = "──── a ────►",
		ltop  = " ", lbot = " ", rtop = " ", rbot = " ",
		left  = " ", right = " ",
		facts = "π₁(S¹ × I) = ℤ         χ = 0          orientable, with boundary",
	},
}

return {
	name = "fundamental-polygon",
	header = function()
		local s = SURFACES[U.day_index(#SURFACES)]
		return table.concat({
			"",
			U.center_in("fundamental polygon  —  " .. s.name, U.DASH_WIDTH),
			"",
			U.center_in("       " .. s.top .. "       ", U.DASH_WIDTH),
			U.center_in("      " .. s.ltop .. "             " .. s.rtop .. "      ", U.DASH_WIDTH),
			U.center_in("      │             │      ", U.DASH_WIDTH),
			U.center_in("    " .. s.left .. " │             │ " .. s.right .. "    ", U.DASH_WIDTH),
			U.center_in("      │             │      ", U.DASH_WIDTH),
			U.center_in("      " .. s.lbot .. "             " .. s.rbot .. "      ", U.DASH_WIDTH),
			U.center_in("       " .. s.bot .. "       ", U.DASH_WIDTH),
			"",
			U.center_in("identify edges by label and arrow direction", U.DASH_WIDTH),
			"",
			U.center_in(s.facts, U.DASH_WIDTH),
			"",
		}, "\n")
	end,
	keys = common.common_keys,
}
