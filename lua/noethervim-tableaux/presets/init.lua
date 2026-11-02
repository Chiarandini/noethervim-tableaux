--- Preset registry. Builds the full set of tableaux from the configured
--- options and exposes them as { order, presets }.
---
--- Each preset module either:
---   • returns a static `preset` table directly, OR
---   • returns a module with `M.build(config)` that returns a preset table.
---
--- A preset table has shape:
---   { name = string, header = (string|fun()), keys?: table, on_open?: fun() }
---
--- Without `keys`, the tableau shows the dashboard's own keys.

local M = {}

--- Canonical display order (also drives `:TableauNext` / `:TableauPrev`).
--- "default" reverts to the distro dashboard; "random" rerolls each open.
M.order = {
	"default", "random",
	-- branding & launchpads
	"noether", "math", "vault",
	-- daily-rotating content
	"quotes", "chalkboard",
	-- live scenes
	"constellation",
	-- structure
	"commutative",
	-- animated reveals
	"typewriter",
	"sieve", "sierpinski", "lambda",
	"collatz", "conway", "matrix",
	"fibonacci", "mandelbrot", "knight", "pi",
	"random-walk", "lorenz", "turing",
	-- daily-rotating math
	"cayley", "ulam", "partitions",
	"truth-table", "catalan",
	-- geometry / topology / probability
	"galton-board", "lissajous",
	"konigsberg", "cantor", "fundamental-polygon",
}

--- Map from display name (with hyphens) → Lua module name (with underscores).
local function module_for(name)
	return "noethervim-tableaux.presets." .. (name:gsub("-", "_"))
end

--- Build the registry once, given the resolved plugin config.
function M.build(config)
	local presets = {}
	for _, name in ipairs(M.order) do
		if name ~= "default" and name ~= "random" then
			local ok, mod = pcall(require, module_for(name))
			if ok then
				if type(mod) == "table" and type(mod.build) == "function" then
					presets[name] = mod.build(config)
				else
					presets[name] = mod
				end
			else
				vim.schedule(function()
					vim.notify("noethervim-tableaux: failed to load preset '" .. name
						.. "': " .. tostring(mod), vim.log.levels.WARN)
				end)
			end
		end
	end
	return { order = M.order, presets = presets }
end

return M
