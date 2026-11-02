--- noethervim-tableaux
---
--- A collection of mathematical "tableaux" (dashboard scenes) for snacks.nvim's
--- dashboard. Each tableau is a self-contained header/keys preset; many are
--- animated (constellation, mandelbrot, lorenz, conway, sierpinski, lambda…).
--- Daily-rotating presets pick a fresh entry per calendar day (quotes,
--- chalkboard equation, Cayley table, Lissajous ratio, fundamental polygon…).
---
--- Setup:
---   require("noethervim-tableaux").setup({
---     quotes = require("user.data.math_quotes"),  -- override quote list
---     vault  = { path = "~/Documents/Vault/", today_cmd = ":ObsidianToday" },
---     keymaps = true,                              -- bind <space>ud / <space>uD
---   })
---
--- Commands installed:
---   :Tableau [name]      switch (no arg → picker)
---   :TableauNext         cycle forward
---   :TableauPrev         cycle backward
---   :TableauWeather      force-refresh weather cache
---
---   :Dash, :DashNext, :DashPrev — backwards-compat aliases.

local M = {}

local DEFAULT_CONFIG = {
	state_file = vim.fn.stdpath("state") .. "/user_dashboard_variant",
	keymaps    = true,
	pick_key   = "<space>ud",
	cycle_key  = "<space>uD",
	vault      = nil,  -- { path, today_cmd }
	quotes     = nil,  -- list of { text, author }; falls back to bundled defaults
	weather    = true,
}

M.config = {}

--- Lazy-built preset registry: { order, presets }.
local _registry = nil

local function registry()
	if not _registry then
		_registry = require("noethervim-tableaux.presets").build(M.config)
	end
	return _registry
end

-- Guard against the SnacksDashboardOpened → apply → SnacksDashboardOpened loop.
local _applying = false

--- The dashboard's own keys (the distribution's, or yours), read before the
--- first tableau replaces them. A tableau without keys of its own shows
--- these, so the panel stays whatever the dashboard was configured with.
local base_keys = nil

local function eval_header(h)
	if type(h) == "function" then
		local ok, result = pcall(h)
		if not ok then return "  (header failed: " .. tostring(result) .. ")" end
		return result
	end
	return h
end

local function footer_section()
	local dash = require("snacks.dashboard")
	if dash.sections.noether_footer then
		return { section = "noether_footer", padding = 1 }
	end
	return { section = "startup", padding = 1 }
end

--- Build snacks.dashboard.open opts for a concrete preset.
local function opts_for(name)
	local preset = registry().presets[name]
	if not preset then return nil end
	-- Function section so the header re-evaluates on every Snacks.dashboard.update().
	return {
		preset = { keys = preset.keys or base_keys },
		sections = {
			function() return { header = eval_header(preset.header), padding = 2 } end,
			{ section = "keys", gap = 1, padding = 1 },
			footer_section(),
		},
	}
end

--- Pick a concrete preset name to actually render. Excludes meta-variants.
local function random_concrete()
	local order, presets = registry().order, registry().presets
	local cands = {}
	for _, n in ipairs(order) do
		if n ~= "default" and n ~= "random" and presets[n] then
			cands[#cands + 1] = n
		end
	end
	if #cands == 0 then return nil end
	math.randomseed(os.time() + vim.fn.getpid())
	return cands[math.random(#cands)]
end

--- Render the named tableau. `"default"` clears the override so the distro's
--- dashboard shows on next startup. `"random"` persists "random" as the
--- choice and rerolls to a different preset on every startup / `:Tableau`.
function M.apply(name)
	local state  = require("noethervim-tableaux.state")
	local timers = require("noethervim-tableaux.timers")

	if name == "default" then
		state.write("")
		vim.notify("Tableaux: reverted to distro default (restart to see)", vim.log.levels.INFO)
		return
	end

	state.write(name)

	local render_name = name
	if name == "random" then
		render_name = random_concrete()
		if not render_name then
			vim.notify("Tableaux: no variants to roll from", vim.log.levels.WARN)
			return
		end
	end

	local preset = registry().presets[render_name]
	if not preset then
		vim.notify("Unknown tableau: " .. tostring(render_name), vim.log.levels.WARN)
		return
	end

	timers.stop_all()

	-- Fire on_open BEFORE the render so any module state the header reads is
	-- set before snacks evaluates the section.
	if preset.on_open then preset.on_open() end

	local dash_buf
	for _, b in ipairs(vim.api.nvim_list_bufs()) do
		if vim.api.nvim_buf_is_valid(b) and vim.bo[b].filetype == "snacks_dashboard" then
			dash_buf = b
			break
		end
	end

	_applying = true
	local opts = opts_for(render_name)
	if dash_buf then
		local win
		for _, w in ipairs(vim.api.nvim_list_wins()) do
			if vim.api.nvim_win_get_buf(w) == dash_buf then win = w; break end
		end
		require("snacks").dashboard.open(vim.tbl_extend("force", opts, { buf = dash_buf, win = win }))
	else
		require("snacks").dashboard.open(opts)
	end
	_applying = false
end

function M.cycle(delta)
	local order = registry().order
	local current = require("noethervim-tableaux.state").read()
	if current == "" or current == nil then current = "default" end
	local idx = 1
	for i, n in ipairs(order) do if n == current then idx = i; break end end
	idx = ((idx - 1 + delta) % #order) + 1
	M.apply(order[idx])
end

function M.pick()
	vim.ui.select(registry().order, { prompt = "Tableau:" }, function(c)
		if c then M.apply(c) end
	end)
end

function M.list() return registry().order end

-- Captured at setup time so we can restore them when the dashboard closes.
-- Snacks zeroes both options for the dashboard's window, then registers a
-- restore handler on its dashboard augroup. Our `apply()` wipes that augroup
-- (snacks's `init()` clears the augroup on every open), so the restore never
-- fires for re-renders. We restore here as a fallback.
local _initial_laststatus = nil
local _initial_showtabline = nil

-- True for one Opened event right after we pre-configure snacks's dashboard
-- at setup time. Suppresses the autocmd's own apply so we don't double-render.
local _skip_next_open = false

function M.setup(opts)
	M.config = vim.tbl_deep_extend("force", DEFAULT_CONFIG, opts or {})
	require("noethervim-tableaux.state").set_path(M.config.state_file)

	_initial_laststatus = vim.o.laststatus
	_initial_showtabline = vim.o.showtabline

	local snacks_loaded, snacks_mod = pcall(require, "snacks")
	if snacks_loaded then
		base_keys = vim.deepcopy(vim.tbl_get(snacks_mod.config, "dashboard", "preset", "keys"))
	end

	-- ── Pre-configure snacks dashboard so the FIRST render is our preset ──
	-- This avoids two problems:
	--   1. The visible flash of the distro's default header before our preset
	--      replaces it (apply() runs after snacks has already drawn).
	--   2. The augroup-clear bug: snacks's `init()` always recreates the
	--      "snacks_dashboard" augroup with `clear = true`. If we re-open via
	--      apply(), snacks's own laststatus/showtabline restore handler
	--      (registered on that augroup) gets wiped. By configuring snacks to
	--      render our preset on its first open(), we never need to re-open
	--      and snacks's restore stays intact.
	local chosen = require("noethervim-tableaux.state").read()
	local render_name = nil
	if chosen == "random" then
		render_name = random_concrete()
	elseif chosen and chosen ~= "" and registry().presets[chosen] then
		render_name = chosen
	end

	if render_name then
		local snacks_ok, snacks = pcall(require, "snacks")
		if snacks_ok and snacks.config and snacks.config.dashboard then
			local resolved = opts_for(render_name)
			if resolved then
				snacks.config.dashboard.sections = resolved.sections
				snacks.config.dashboard.preset = vim.tbl_deep_extend("force",
					snacks.config.dashboard.preset or {}, resolved.preset)
			end
		end
		-- Start any animation BEFORE snacks renders, so its first frame is
		-- already at tick 0 (not whatever upvalue value the module ended on
		-- the previous time it ran).
		local preset = registry().presets[render_name]
		if preset and preset.on_open then preset.on_open() end
		_skip_next_open = true
		if M.config.weather then
			require("noethervim-tableaux.weather").refresh()
		end
	end

	-- ── Mid-session: re-render when snacks opens the dashboard later ──
	vim.api.nvim_create_autocmd("User", {
		pattern = "SnacksDashboardOpened",
		callback = function()
			if _applying then return end
			-- Skip the one Opened that fires right after our setup pre-config.
			if _skip_next_open then
				_skip_next_open = false
				return
			end
			local chosen2 = require("noethervim-tableaux.state").read()
			if chosen2 and chosen2 ~= ""
				and (chosen2 == "random" or registry().presets[chosen2]) then
				vim.schedule(function() M.apply(chosen2) end)
			elseif M.config.weather then
				require("noethervim-tableaux.weather").refresh()
			end
		end,
	})

	vim.api.nvim_create_autocmd("User", {
		pattern = "SnacksDashboardClosed",
		callback = function()
			require("noethervim-tableaux.timers").stop_all()
			-- Snacks's own restore lives on its dashboard augroup, which our
			-- apply() wipes on re-render. Restore manually as a safety net,
			-- but only if the option was 0 AND the captured value wasn't.
			vim.schedule(function()
				if vim.o.laststatus == 0 and _initial_laststatus and _initial_laststatus ~= 0 then
					vim.o.laststatus = _initial_laststatus
				end
				if vim.o.showtabline == 0 and _initial_showtabline and _initial_showtabline ~= 0 then
					vim.o.showtabline = _initial_showtabline
				end
			end)
		end,
	})

	-- Primary commands.
	local function complete() return registry().order end
	vim.api.nvim_create_user_command("Tableau", function(ctx)
		if ctx.args == "" then M.pick() else M.apply(ctx.args) end
	end, { nargs = "?", complete = complete, desc = "Switch dashboard tableau" })

	vim.api.nvim_create_user_command("TableauNext",    function() M.cycle(1) end,  { desc = "Next tableau" })
	vim.api.nvim_create_user_command("TableauPrev",    function() M.cycle(-1) end, { desc = "Previous tableau" })
	vim.api.nvim_create_user_command("TableauWeather", function()
		require("noethervim-tableaux.weather").refresh(true)
		vim.notify("Tableaux: weather refresh queued", vim.log.levels.INFO)
	end, { desc = "Force-refresh weather cache" })

	-- Backwards-compat aliases (the muscle-memory crowd).
	vim.api.nvim_create_user_command("Dash", function(ctx)
		if ctx.args == "" then M.pick() else M.apply(ctx.args) end
	end, { nargs = "?", complete = complete, desc = "Alias for :Tableau" })
	vim.api.nvim_create_user_command("DashNext", function() M.cycle(1) end,  { desc = "Alias for :TableauNext" })
	vim.api.nvim_create_user_command("DashPrev", function() M.cycle(-1) end, { desc = "Alias for :TableauPrev" })

	if M.config.keymaps then
		vim.keymap.set("n", M.config.pick_key,  "<cmd>Tableau<cr>",
			{ desc = "pick dashboard tableau" })
		vim.keymap.set("n", M.config.cycle_key, "<cmd>TableauNext<cr>",
			{ desc = "next dashboard tableau" })
	end
end

return M
