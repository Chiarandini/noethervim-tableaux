# Future tableau ideas

Variants discussed in conversation but not yet implemented. Roughly grouped
by what makes them interesting to draw, plus a quick note on the rendering
challenge or insight each one carries.

## Topology / knot theory

- **trefoil** — the 3-crossing knot. Tricky in plain ASCII because the
  over/under crossings need indication; previous attempts with `╳` look
  like a lattice rather than a knot. Possible approach: borrow Celtic-knot
  style gaps in line-drawing chars, or a deliberately stylized 3-leaf
  silhouette with a footnote.
- **mobius** — flat Möbius strip. Same difficulty: ASCII flattens 3D,
  but a labelled rectangle with edge identification (a / a⁻¹) reads as
  Möbius once the viewer knows the convention.
- **klein-bottle** — same family as Möbius. A silhouette + the immersion
  warning ("self-intersection is not part of the surface").
- **petersen** — graph theory. Outer pentagon + inner pentagram + 5
  spokes = 10 vertices, 15 edges. Geometric layout in ASCII is a fight
  because of pentagon angles; a schematic two-column "outer / inner"
  layout reads cleanly but loses the icon factor.

## Geometry

- **polyhedron** — rotating Platonic solid (tetrahedron, cube, …). Wireframe
  rotation in ASCII is genuinely hard without sub-cell shading. Possible
  middle-ground: cycle through 4-6 hardcoded projection frames.
- **koch** — Koch snowflake iterations. Equilateral triangle → bumpy edges
  → fractal silhouette. The 60° angles fight ASCII rectangular cells, but
  the frozen iterations 0–3 could be hardcoded.
- **penrose** — a fragment of Penrose tiling (kite + dart). Beautiful
  if rendered with care; tile boundaries need diagonal characters.
- **hilbert** — Hilbert space-filling curve, iterations 1 → 4. The path is
  hard to draw connectedly with box-drawing chars at small sizes; iteration 4
  on a 16×16 grid gets close.

## Number theory

- **prime-gap** — visualize gaps between consecutive primes 2–200 as
  bar heights or color-mapped cells. Shows the irregular distribution.
- **zeta** — Riemann ζ on the critical strip. Show first ~5 nontrivial
  zeros at heights 14.13, 21.02, 25.01, 30.42, 32.94 with the critical
  line drawn in. Static would suffice; animated could plot |ζ(½ + it)|
  as it sweeps up the line.
- **basel** — animated partial sums Σ 1/n² → π²/6. Companion to the `pi`
  preset; shows polynomial-rate convergence.
- **euler-product** — animated terms of ζ(s) = Π (1 - 1/pˢ)⁻¹, primes
  appearing one by one. Connects analysis to number theory.

## Logic / proof theory

- **proof-tree** — a small natural-deduction proof building line by line
  (e.g. modus ponens, hypothetical syllogism, or a short propositional
  derivation).
- **sequent-calculus** — a sequent calculus rule application chain.

## Computation

- **turing-counter** — a richer Turing machine that counts up in binary
  (0 → 1 → 10 → 11 → 100 → …) over many cells. Companion to the simple
  `turing` preset.
- **lambda-eval** — evaluate Church numerals: SUCC applied to 2 reduces
  to the Church numeral 3, animated.
- **grover** — schematic Grover-search-style amplitude amplification
  (animated bars approaching the target amplitude).

## Probability / dynamics

- **galton-board-balls** — actually animate balls falling through the
  Galton-board pegs (rather than just the histogram filling up).
- **brownian** — single 2D Brownian path traced over time on a canvas.
- **markov-chain** — small state-transition diagram with the chain
  walking through states; stationary distribution converging.
- **double-pendulum** — chaotic trajectory traced like Lorenz but in 2D
  configuration space.

## Algebra

- **galois** — Galois lattice for a small extension (Q(√2, √3)/Q has 5
  intermediate fields and a Klein-4 Galois group; cleanly diagrammable).
- **young-tableaux** — actual standard Young tableaux for small shapes,
  daily-rotating shape (1×3, 2×2, 2+1, 3+1, etc.). Companion to
  `partitions`.
- **lattice** — a Hasse diagram for a small partially ordered set
  (divisors of 12, subsets of {1,2,3}, …).

## Aesthetic / fun

- **digital-clock** — large 7-segment ASCII clock showing current time,
  ticking each second. Subtle, useful, less mathematical.
- **fractal-tree** — recursive binary tree growing from a trunk; each
  tick reveals another level of branching.
- **harmonic** — partial sums of 1 + ½ + ⅓ + ¼ + … crawling slowly
  past 5, then 10 — visceral demonstration of (slow!) divergence.

## Implementation notes

- Several of these (knot, polyhedron, Penrose, Hilbert) really want
  sub-character resolution. Consider building a "canvas" abstraction
  using the 2×4 Braille glyphs (`⠀…⣿`) for higher-resolution scenes.
  That would also dramatically improve `mandelbrot`, `lissajous`, and
  `lorenz`.
- For animated reveal-style presets (`fibonacci`, `pi`, `lambda`,
  `collatz`, `sieve`), there's an obvious factory pattern that could
  collapse a lot of boilerplate. Worth doing once we cross 40 presets.
