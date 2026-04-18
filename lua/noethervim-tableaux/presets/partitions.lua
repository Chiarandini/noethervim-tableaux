--- partitions — Young-diagram partitions of n (n rotates daily)
local U = require("noethervim-tableaux.util")
local common = require("noethervim-tableaux.presets._common")

local function partitions_of(n, max)
	max = max or n
	if n == 0 then return { {} } end
	local result = {}
	for k = math.min(n, max), 1, -1 do
		for _, sub in ipairs(partitions_of(n - k, k)) do
			local p = { k }
			for _, x in ipairs(sub) do p[#p + 1] = x end
			result[#result + 1] = p
		end
	end
	return result
end

return {
	name = "partitions",
	header = function()
		local sizes = { 4, 5, 6 }
		local n = sizes[U.day_index(#sizes)]
		local parts = partitions_of(n)
		local lines = {
			"",
			U.center_in(string.format("partitions of  n = %d     ( p(%d) = %d )", n, n, #parts), U.DASH_WIDTH),
			"",
		}
		for _, part in ipairs(parts) do
			local diagram = ""
			for i, k in ipairs(part) do
				diagram = diagram .. string.rep("●", k)
				if i < #part then diagram = diagram .. "  " end
			end
			local label = "(" .. table.concat(part, " + ") .. ")"
			local pad = math.max(0, 22 - U.width_of(diagram))
			local row = diagram .. string.rep(" ", pad) .. "   " .. label
			lines[#lines + 1] = U.center_in(row, U.DASH_WIDTH)
		end
		lines[#lines + 1] = ""
		lines[#lines + 1] = U.center_in("— integer partitions, ordered weakly decreasing —", U.DASH_WIDTH)
		lines[#lines + 1] = ""
		return table.concat(lines, "\n")
	end,
	keys = common.common_keys,
}
