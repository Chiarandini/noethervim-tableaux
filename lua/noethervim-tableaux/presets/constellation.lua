--- constellation — time-of-day sky
---
--- One scene per time-of-day window:
---   00-05  late night        ✦ twinkling stars + crescent moon
---   05-08  dawn              fading stars + sun rising over horizon
---   08-11  morning           full sun with rays
---   11-14  midday            sun at zenith
---   14-17  afternoon         sun descending
---   17-20  dusk              sun half-set into the horizon
---   20-24  evening / night   moon rising, stars emerging
---
--- The sun's interior char pulses ☀ → ◉ → ☀ → ○ each tick.
--- At dawn/dusk/evening, accent stars fade on/off with the tick.
local U = require("noethervim-tableaux.util")
local timers = require("noethervim-tableaux.timers")

local _tick = 0

local mathematicians = {
	"Emmy Noether", "Carl Friedrich Gauss", "Leonhard Euler", "Srinivasa Ramanujan",
	"David Hilbert", "Georg Cantor", "Alan Turing", "Alexander Grothendieck",
	"Évariste Galois", "Bernhard Riemann", "Paul Erdős", "Hypatia of Alexandria",
	"Sophie Germain", "Ada Lovelace", "Henri Poincaré", "Maryam Mirzakhani",
	"Pierre de Fermat", "Kurt Gödel", "John von Neumann", "Katherine Johnson",
}

-- ── Night scene helpers ──────────────────────────────────────────────

local TWINKLE = { "·", "✦", "·", "✧", "·", "★", "·", "✦" }
local function twinkle_char(row, col, tick)
	return TWINKLE[((row * 131 + col * 17 + tick * 7) % #TWINKLE) + 1]
end

local STARS = {
	{1,  5}, {1, 22}, {1, 41}, {1, 52},
	{2, 13}, {2, 33}, {2, 47},
	{3,  8}, {3, 28}, {3, 44},
	{4, 18}, {4, 38}, {4, 55},
	{5,  3}, {5, 25}, {5, 51},
	{6, 12}, {6, 31}, {6, 48},
	{7, 21}, {7, 42},
}

local function build_night(tick, mathematician)
	local width = 60
	local rows = {}
	for r = 1, 7 do
		rows[r] = {}
		for c = 0, width - 1 do rows[r][c + 1] = " " end
	end
	for _, s in ipairs(STARS) do
		rows[s[1]][s[2] + 1] = twinkle_char(s[1], s[2], tick)
	end
	rows[2][width - 6] = "☾"
	local lines = {}
	for r = 1, 7 do lines[r] = table.concat(rows[r]) end
	table.insert(lines, 1, string.rep(" ", width))
	table.insert(lines, string.rep(" ", width))
	table.insert(lines, U.center_in("— " .. mathematician .. " —", width))
	table.insert(lines, string.rep(" ", width))
	return table.concat(lines, "\n")
end

-- ── Daytime scene builders ───────────────────────────────────────────

local function build_dawn(tick)
	local s = U.sun_char(tick)
	local st1 = U.fading_star(tick, 0, "✧")
	local st2 = U.fading_star(tick, 2, "·")
	local st3 = U.fading_star(tick, 1, "✦")
	local st4 = U.fading_star(tick, 3, "✧")
	local lines = {
		"                                                            ",
		"     " .. st1 .. "           " .. st2 .. "              " .. st3 .. "          " .. st4 .. "       ",
		"                                                            ",
		"                                                            ",
		"                        .─────.                             ",
		"                     .─'       '─.                          ",
		"  ══════════════════│     " .. s .. "     │══════════════════  ",
		"                     '─.       .─'                          ",
		"                        '─────'                             ",
		"                                                            ",
	}
	return U.finish_scene(lines, "dawn — first axiom")
end

local function build_morning(tick)
	local s = U.sun_char(tick)
	local lines = {
		"                                                            ",
		"                      \\     |     /                         ",
		"                       \\    |    /                          ",
		"                        \\   |   /                           ",
		"                         .─────.                            ",
		"                      .─'       '─.                         ",
		"             ─────── │     " .. s .. "     │ ───────           ",
		"                      '─.       .─'                         ",
		"                         '─────'                            ",
		"                        /   |   \\                           ",
		"                       /    |    \\                          ",
		"                      /     |     \\                         ",
		"                                                            ",
	}
	return U.finish_scene(lines, "morning — fresh theorems")
end

local function build_midday(tick)
	local s = U.sun_char(tick)
	local lines = {
		"                                                            ",
		"                         \\  |  /                            ",
		"                          \\ | /                             ",
		"                         .─────.                            ",
		"                      .─'       '─.                         ",
		"                     │     " .. s .. "     │                   ",
		"                      '─.       .─'                         ",
		"                         '─────'                            ",
		"                          / | \\                             ",
		"                         /  |  \\                            ",
		"                                                            ",
	}
	return U.finish_scene(lines, "midday — stay sharp")
end

local function build_afternoon(tick)
	local s = U.sun_char(tick)
	local lines = {
		"                                                            ",
		"                                   \\  |  /                  ",
		"                                    \\ | /                   ",
		"                                  .─────.                   ",
		"                               .─'       '─.                ",
		"                              │     " .. s .. "     │           ",
		"                               '─.       .─'                ",
		"                                  '─────'                   ",
		"                                    / | \\                   ",
		"                                   /  |  \\                  ",
		"                                                            ",
	}
	return U.finish_scene(lines, "afternoon — the proof is near")
end

local function build_dusk(tick)
	local s = U.sun_char(tick)
	local st1 = U.fading_star(tick, 1, "✦")
	local st2 = U.fading_star(tick, 3, "·")
	local st3 = U.fading_star(tick, 5, "✧")
	local lines = {
		"                                                            ",
		"       " .. st1 .. "                       " .. st2 .. "                 " .. st3 .. "           ",
		"                                                            ",
		"                                                            ",
		"                        .─────.                             ",
		"                     .─'       '─.                          ",
		"  ══════════════════│     " .. s .. "     │══════════════════  ",
		"                     '─.       .─'                          ",
		"                                                            ",
		"                                                            ",
	}
	return U.finish_scene(lines, "dusk — twilight over ℝ")
end

local function build_evening(tick)
	local st1 = U.fading_star(tick, 0, "✦")
	local st2 = U.fading_star(tick, 2, "✧")
	local st3 = U.fading_star(tick, 4, "·")
	local st4 = U.fading_star(tick, 6, "✦")
	local st5 = U.fading_star(tick, 3, "·")
	local st6 = U.fading_star(tick, 5, "✦")
	local st7 = U.fading_star(tick, 7, "✧")
	local st8 = U.fading_star(tick, 9, "·")
	local lines = {
		"   " .. st1 .. "          " .. st2 .. "             " .. st3 .. "             " .. st4 .. "           ",
		"                                                            ",
		"              " .. st5 .. "                         " .. st6 .. "                ",
		"                                                            ",
		"                         .─────.                            ",
		"                      .─'       '─.                         ",
		"                     │     ☾     │                          ",
		"                      '─.       .─'                         ",
		"                         '─────'                            ",
		"                                                            ",
		"  " .. st7 .. "                                              " .. st8 .. "        ",
		"                                                            ",
	}
	return U.finish_scene(lines, "evening — moon rising")
end

local function is_night(hour) return hour >= 20 or hour < 5 end

return {
	name = "constellation",
	header = function()
		local hour = tonumber(os.date("%H"))
		if is_night(hour) then
			local who = mathematicians[U.day_index(#mathematicians)]
			return build_night(_tick, who)
		elseif hour >= 5 and hour < 8 then
			return build_dawn(_tick)
		elseif hour >= 8 and hour < 11 then
			return build_morning(_tick)
		elseif hour >= 11 and hour < 14 then
			return build_midday(_tick)
		elseif hour >= 14 and hour < 17 then
			return build_afternoon(_tick)
		elseif hour >= 17 and hour < 20 then
			return build_dusk(_tick)
		else
			return build_evening(_tick)
		end
	end,
	on_open = function()
		_tick = 0
		timers.start("constellation", 900, function()
			_tick = _tick + 1
			return true
		end)
	end,
}
