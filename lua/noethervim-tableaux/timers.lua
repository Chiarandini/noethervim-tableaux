--- Animation timers. Each preset's on_open hook starts a timer that drives
--- the dashboard re-render via Snacks.dashboard.update(). All timers stop
--- when the dashboard closes or when a different preset is applied.
local M = {}

--- Live timers, keyed by preset name.
local _timers = {}

function M.stop_all()
	for name, t in pairs(_timers) do
		pcall(function()
			if not t:is_closing() then t:stop(); t:close() end
		end)
		_timers[name] = nil
	end
end

--- Start a repeating timer that triggers a dashboard re-render after each
--- tick. The `tick_fn` runs on every beat and may return `false` to stop.
function M.start(name, interval_ms, tick_fn)
	if _timers[name] then
		pcall(function() _timers[name]:stop(); _timers[name]:close() end)
	end
	local timer = vim.loop.new_timer()
	_timers[name] = timer
	timer:start(interval_ms, interval_ms, vim.schedule_wrap(function()
		local keep = tick_fn()
		if keep == false then
			pcall(function() timer:stop(); timer:close() end)
			_timers[name] = nil
			return
		end
		pcall(function() require("snacks.dashboard").update() end)
	end))
end

return M
