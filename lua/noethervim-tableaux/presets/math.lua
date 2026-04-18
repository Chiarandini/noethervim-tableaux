--- math — compact math glyph bar
local common = require("noethervim-tableaux.presets._common")

return {
	name = "math",
	header = table.concat({
		"                                                     ",
		"        ∫     ∂     ∇     ∑     ∏     ⊕     ⊗     ∞  ",
		"     ─────────────────────────────────────────────── ",
		"       commands compile · theorems prove themselves  ",
		"     ─────────────────────────────────────────────── ",
		"                                                     ",
	}, "\n"),
	keys = common.common_keys,
}
