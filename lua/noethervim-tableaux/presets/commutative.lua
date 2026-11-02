--- commutative — a category-theory diagram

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
}
