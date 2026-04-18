--- Shared keys + tiny helpers used by individual preset files.
local M = {}

--- The default 8-key launch panel that most tableaux share.
M.common_keys = {
	{ icon = " ", key = "i", desc = "New File (insert)",  action = ":ene | startinsert" },
	{ icon = " ", key = "e", desc = "New File (normal)",  action = ":ene" },
	{ icon = " ", key = "f", desc = "Find File",          action = ":lua Snacks.picker.files()" },
	{ icon = " ", key = "o", desc = "Old Files",          action = ":lua Snacks.picker.recent()" },
	{ icon = " ", key = "r", desc = "Restore Session",    action = ":lua require('persistence').load({ last = true })" },
	{ icon = " ", key = "s", desc = "Sessions",           action = ":lua require('mini.sessions').select()" },
	{ icon = " ", key = "c", desc = "Config",             action = ":e $MYVIMRC" },
	{ icon = " ", key = "q", desc = "Quit",               action = ":qa" },
}

return M
