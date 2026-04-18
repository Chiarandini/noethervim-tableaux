--- Persists the user's chosen tableau across restarts.
local M = {}

local _path = nil

function M.set_path(p) _path = p end

function M.read()
	if not _path then return nil end
	local f = io.open(_path, "r")
	if not f then return nil end
	local name = f:read("*l")
	f:close()
	return name
end

function M.write(name)
	if not _path then return end
	vim.fn.mkdir(vim.fn.fnamemodify(_path, ":h"), "p")
	local f = io.open(_path, "w")
	if not f then return end
	f:write(name or "")
	f:close()
end

return M
