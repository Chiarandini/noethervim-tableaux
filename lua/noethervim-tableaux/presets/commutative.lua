--- commutative — a category-theory diagram
local common = require("noethervim-tableaux.presets._common")

return {
	name = "commutative",
	header = table.concat({
		"                                                         ",
		"                           f                             ",
		"              A  ─────────────────►  B                   ",
		"              │                       │                   ",
		"              │                       │                   ",
		"           g  │                       │  h                ",
		"              │                       │                   ",
		"              ▼                       ▼                   ",
		"              C  ─────────────────►  D                   ",
		"                           k                             ",
		"                                                         ",
		"                      h ∘ f = k ∘ g                      ",
		"                                                         ",
	}, "\n"),
	keys = common.common_keys,
}
