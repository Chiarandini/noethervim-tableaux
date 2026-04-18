--- Async weather fetch from wttr.in. The fetched condition string is cached
--- to disk so the constellation preset can render a small overlay without
--- blocking startup. The first launch shows no weather; subsequent launches
--- pick up the cached value.
local M = {}

M.cache_file = vim.fn.stdpath("cache") .. "/noethervim_tableaux_weather.txt"
M.ttl_seconds = 3600 -- consider cache fresh for 1 hour
M.stale_seconds = 6 * 3600 -- after 6h, treat as missing

--- Read the cached condition string, or nil if missing/stale.
function M.read()
	local stat = vim.uv.fs_stat(M.cache_file)
	if not stat then return nil end
	if os.time() - stat.mtime.sec > M.stale_seconds then return nil end
	local f = io.open(M.cache_file, "r")
	if not f then return nil end
	local s = f:read("*l")
	f:close()
	if not s or s == "" then return nil end
	return s
end

local _refreshing = false
--- Kick off an async refresh if the cache is stale. Pass `force = true` to
--- refresh regardless.
function M.refresh(force)
	if _refreshing then return end
	if not force then
		local stat = vim.uv.fs_stat(M.cache_file)
		if stat and os.time() - stat.mtime.sec < M.ttl_seconds then return end
	end
	if vim.fn.executable("curl") == 0 then return end
	if not vim.system then return end -- requires Neovim 0.10+
	_refreshing = true
	vim.system(
		{ "curl", "-s", "--max-time", "3", "https://wttr.in/?format=%C" },
		{ text = true },
		function(result)
			_refreshing = false
			if not result or result.code ~= 0 or not result.stdout then return end
			local s = (result.stdout or ""):gsub("^%s+", ""):gsub("%s+$", "")
			if s == "" or s:match("^Unknown") then return end
			vim.schedule(function()
				vim.fn.mkdir(vim.fn.fnamemodify(M.cache_file, ":h"), "p")
				local f = io.open(M.cache_file, "w")
				if f then f:write(s); f:close() end
			end)
		end
	)
end

--- Map a wttr.in condition string to a short symbol + label.
function M.glyph(cond)
	if not cond then return nil end
	local lc = cond:lower()
	if     lc:match("thunder")          then return "⚡", cond
	elseif lc:match("snow")             then return "❄", cond
	elseif lc:match("rain")             then return "☂", cond
	elseif lc:match("drizzle")          then return "☂", cond
	elseif lc:match("shower")           then return "☂", cond
	elseif lc:match("fog") or lc:match("mist") then return "≋", cond
	elseif lc:match("overcast")         then return "☁", cond
	elseif lc:match("cloud")            then return "☁", cond
	elseif lc:match("clear")            then return "☀", cond
	elseif lc:match("sun")              then return "☀", cond
	end
	return "·", cond
end

return M
