--- chalkboard — graduate-math equation + theorem name, rotates daily
local U = require("noethervim-tableaux.util")
local common = require("noethervim-tableaux.presets._common")

local ENTRIES = {
	{ eq = "π(x) ~ x / ln x",                              name = "Prime Number Theorem" },
	{ eq = "Re(s) = 1/2   for every nontrivial ζ(s) = 0",  name = "Riemann Hypothesis" },
	{ eq = "∫_∂M ω = ∫_M dω",                              name = "Stokes' Theorem" },
	{ eq = "f(a) = 1/(2πi) · ∮_γ f(z)/(z - a) dz",         name = "Cauchy Integral Formula" },
	{ eq = "Nat(h^A, F) ≅ F(A)",                           name = "Yoneda Lemma" },
	{ eq = "∫_M K dA + ∮_∂M κ_g ds = 2π·χ(M)",             name = "Gauss-Bonnet Theorem" },
	{ eq = "ind(D) = ∫_M ch(σ(D)) · Td(TM)",               name = "Atiyah-Singer Index" },
	{ eq = "H^k(M;ℝ) ≅ H_{n-k}(M;ℝ)",                      name = "Poincaré Duality" },
	{ eq = "ord_{s=1} L(E, s) = rank E(ℚ)",                name = "Birch-Swinnerton-Dyer" },
	{ eq = "Ω^k = dΩ^{k-1} ⊕ δΩ^{k+1} ⊕ ℋ^k",              name = "Hodge Decomposition" },
	{ eq = "p(n) ~ (1 / 4n√3) · exp(π √(2n/3))",           name = "Hardy-Ramanujan Formula" },
	{ eq = "∑_{d|n} μ(d) = [n = 1]",                       name = "Möbius Inversion" },
	{ eq = "Every symmetry of the action yields a conservation law", name = "Noether's Theorem" },
	{ eq = "π_1(S^1) ≅ ℤ",                                 name = "Fundamental Group of S¹" },
	{ eq = "L(1, χ) ≠ 0                   (χ nontrivial)", name = "Dirichlet's Theorem" },
	{ eq = "dim ker T − dim coker T = ind T",              name = "Fredholm Index" },
	{ eq = "Gal(E/F) → intermediate fields  (1-1, order-reversing)", name = "Galois Correspondence" },
	{ eq = "ζ(2k) = (-1)^{k+1} B_{2k} (2π)^{2k} / 2(2k)!", name = "Euler's ζ Values" },
	{ eq = "∂_t u = Δu",                                   name = "Heat Equation" },
	{ eq = "Spec A  ≅  { prime ideals of A }",             name = "Affine Schemes" },
}

return {
	name = "chalkboard",
	header = function()
		local e = ENTRIES[U.day_index(#ENTRIES)]
		local inner = 54
		local eq_lines = U.word_wrap(e.eq, inner)
		local lines = { "" }
		lines[#lines + 1] = "  ╔" .. string.rep("═", inner + 2) .. "╗"
		lines[#lines + 1] = "  ║ " .. string.rep(" ", inner) .. " ║"
		for _, ln in ipairs(eq_lines) do
			lines[#lines + 1] = "  ║ " .. U.center_in(ln, inner) .. " ║"
		end
		lines[#lines + 1] = "  ║ " .. string.rep(" ", inner) .. " ║"
		lines[#lines + 1] = "  ║ " .. U.center_in("— " .. e.name .. " —", inner) .. " ║"
		lines[#lines + 1] = "  ║ " .. string.rep(" ", inner) .. " ║"
		lines[#lines + 1] = "  ╚" .. string.rep("═", inner + 2) .. "╝"
		lines[#lines + 1] = ""
		return table.concat(lines, "\n")
	end,
	keys = common.common_keys,
}
