--- vault — obsidian-crystal header with shimmer + notes-first launch keys
---
--- Build factory: requires `config.vault = { path, today_cmd }` to wire
--- the launch keys to a real Obsidian vault. If absent, falls back to
--- generic launch keys.
local U = require("noethervim-tableaux.util")
local common = require("noethervim-tableaux.presets._common")
local timers = require("noethervim-tableaux.timers")

local M = {}

local _tick = 0

function M.build(config)
	local v = config.vault or {}
	local path = v.path
	local today_cmd = v.today_cmd or ":ObsidianToday"

	local keys
	if path then
		local expanded = "vim.fn.expand('" .. path .. "')"
		keys = {
			{ icon = " ", key = "v", desc = "Grep Vault",
				action = ":lua Snacks.picker.grep({ cwd = " .. expanded .. " })" },
			{ icon = " ", key = "n", desc = "Find Note",
				action = ":lua Snacks.picker.files({ cwd = " .. expanded .. " })" },
			{ icon = " ", key = "d", desc = "Today's Note",      action = today_cmd },
			{ icon = " ", key = "f", desc = "Find File",         action = ":lua Snacks.picker.files()" },
			{ icon = " ", key = "o", desc = "Old Files",         action = ":lua Snacks.picker.recent()" },
			{ icon = " ", key = "r", desc = "Restore Session",   action = ":lua require('persistence').load({ last = true })" },
			{ icon = " ", key = "c", desc = "Config",            action = ":e $MYVIMRC" },
			{ icon = " ", key = "q", desc = "Quit",              action = ":qa" },
		}
	else
		keys = common.common_keys
	end

	return {
		name = "vault",
		header = function()
			local d1 = U.fading_star(_tick, 0, "·")
			local d2 = U.fading_star(_tick, 2, "·")
			local d3 = U.fading_star(_tick, 4, "✦")
			local d4 = U.fading_star(_tick, 6, "·")
			return table.concat({
				"                                                            ",
				"                             ╱╲                             ",
				"                           ╱    ╲                           ",
				"                         ╱        ╲                         ",
				"                       ╱     " .. d1 .. "      ╲                       ",
				"                      │   " .. d3 .. "     " .. d2 .. "   │                      ",
				"                       ╲            ╱                       ",
				"                         ╲   " .. d4 .. "    ╱                         ",
				"                           ╲    ╱                           ",
				"                             ╲╱                             ",
				"                                                            ",
				"                     the obsidian vault                     ",
				"                                                            ",
			}, "\n")
		end,
		keys = keys,
		on_open = function()
			_tick = 0
			timers.start("vault", 900, function()
				_tick = _tick + 1
				return true
			end)
		end,
	}
end

return M
