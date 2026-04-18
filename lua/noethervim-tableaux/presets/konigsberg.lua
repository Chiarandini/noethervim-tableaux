--- konigsberg — the bridges that started graph theory
local U = require("noethervim-tableaux.util")
local common = require("noethervim-tableaux.presets._common")

return {
	name = "konigsberg",
	header = table.concat({
		"",
		U.center_in("the Bridges of Königsberg  (Euler, 1736)", U.DASH_WIDTH),
		"",
		U.center_in("                A                  ", U.DASH_WIDTH),
		U.center_in("              ╱ │ ╲                ", U.DASH_WIDTH),
		U.center_in("            2  │  2                ", U.DASH_WIDTH),
		U.center_in("           ╱   1   ╲               ", U.DASH_WIDTH),
		U.center_in("          ╱    │    ╲              ", U.DASH_WIDTH),
		U.center_in("         B ────┼──── C             ", U.DASH_WIDTH),
		U.center_in("          ╲    │    ╱              ", U.DASH_WIDTH),
		U.center_in("           1   │   1               ", U.DASH_WIDTH),
		U.center_in("            ╲  │  ╱                ", U.DASH_WIDTH),
		U.center_in("             ╲ │ ╱                 ", U.DASH_WIDTH),
		U.center_in("                D                  ", U.DASH_WIDTH),
		"",
		U.center_in("vertex degrees:   A=5    B=3    C=3    D=3   (all odd)", U.DASH_WIDTH),
		"",
		U.center_in("Eulerian walk requires 0 or 2 odd vertices  →  impossible", U.DASH_WIDTH),
		"",
		U.center_in("the first paper in graph theory", U.DASH_WIDTH),
		"",
	}, "\n"),
	keys = common.common_keys,
}
