# Freeform intersections and trims

Baseline b71e29f accepts ordered graph cells and a single shared
isoparametric crossing. A diagonal fails even on two linear roofs.
The full rectangle assumption also enters integration and display.
The goal is a shared edge with two consistent chart pullbacks, stable
producers and measurable error through editing and exchange.

## Phases and exit checks

1. Isolate regular intersections in parameter space. Keep the existing
   ordered and isoparametric fast paths. Find open, multiple and interior
   closed sections. Refine against the two surfaces in millimetres.
   Refuse singular or unresolved sections.
2. Reuse the oriented boundary graph. Split both operands at shared
   events, retain material, assemble islands and holes, then sew. Exercise
   difference, union and intersection and a placed tool.
3. Integrate oriented trimmed domains directly. Derive a conforming
   display mesh from the same edge uses. Check volume complements,
   orientation and independence from display resolution.
4. Recompile a changed input cold and incrementally. Reopen STEP,
   verify supports, residuals and properties and check an independent
   reader. Document supported cases and remaining limits.

All phases use the independent MoonBit kernel. Existing typed operations
remain the authoring interface. Never promote a tessellation to engineering
geometry or add a second editable definition of an intersection.

## Implementation and scope

### 1. Locate and fit

[Section cells](../../cad/brep/section_cells.mbt) subdivide a scalar
numerator for planes and compatible weighted height fields. On a
single rational Bézier span the products of homogeneous basis functions
also give a numerator for cylinders, spheres and cones with positive
radius. Sign bounds reject empty cells. Edge sign variation and a
monotone direction isolate crossings. Assign a seam on a split line to
one child. Closed contours get two edges with distinct end vertices.

[Section fields](../../cad/brep/freeform.mbt) support different spline
bases and rigid placements when the second surface has a regular
transverse chart. Solve for its parameters along the chart axis.
Bracket roots, correct in UV and fit cubic spans in space. Check seven
interior parameters per span against the first lift and the second
field, subdividing above 1/16 of the 1e-7 mm sewing tolerance. Preserve
straight lines and enforce the existing STEP reader's trim capacity.

### 2. Classify and sew

[Curve events](../../cad/brep/spline_events.mbt) use control boxes,
local separating axes and a simultaneous curve/surface solve. Split
sections at events from both bounded faces. The spatial arrangement
uses oriented normals and material parity.
[Pads with a shared datum](../../cad/brep/roof_trim.mbt) reuse the same island and hole assembly
but split matching walls and floors together. Each surviving face keeps
its source owners. The cutter's retained face reverses in a difference.
An oblique cut followed by another cut exercises a previously fitted edge.

### 3. Measure the surviving material

[Trim integration](../../cad/brep/trim_integral.mbt) pulls the space
curve and its tangent back to the chart. Signed radial integration
subtracts holes and cancels overlaps. Compare Gaussian rules for area,
volume and the other moments on every interval. Complete rectangles
keep knot-cell quadrature and the structured display grid. Partial
faces use shared boundary samples and constrained chart triangulation.
[Directional bounds](../../cad/brep/trim_bounds.mbt) start with trim
extrema, exclude strictly monotone cells and check isolated candidate
cells against the retained domain. An exhausted bound remains conservative.

### 4. Replay and exchange

The [scene regressions](../../cad/scene/graph_wbtest.mbt) cover diagonal
cuts, multiple branches, a closed crown, different bases, a tilted pair,
an oblique recut, a placed pocket, two bore sizes and rejected contact.
For a crown of height 5 − 4(u − ½)² − 4(v − ½)² over 10 × 8 mm the
removed cap has volume 10π(5 − h)² mm³. Check that value at both
heights, cold and incremental equality, both Boolean complements,
STEP volume and area, and the surviving Z bounds.

Run the native release command with `exchange` and either
[trimmed-crown](../../fixtures/kernel/trimmed-crown.scene.json) or
[trimmed-pair](../../fixtures/kernel/trimmed-pair.scene.json) and a fresh
output directory. Reopen the resulting `model.step` with `import-step`.
The B-rep stores one edge shared by its two face uses. STEP carries
the space curve and supports. MoonMold recomputes both p-curves on
demand via `Body::trim_sample`. For spline edges the separate
`part-i.trims.json` report records the face indices, midpoint and worst
sample with UV in face order. These witnesses measure sampled residuals.

For example, from the repository root with a fresh output location,
run the following commands.

```sh
moon build --target native --release cmd/native_cad
cad=_build/native/release/build/cmd/native_cad/native_cad.exe
out=$(mktemp -d /Users/kq/moonsuite/reports/freeform.XXXXXX)
"$cad" exchange fixtures/kernel/trimmed-pair.scene.json "$out/exchange"
"$cad" import-step "$out/exchange/model.step" "$out/reopened"
```

The first edge of the paired sample at parameter 0.5 has u ≈ 0.67816
on one chart and u ≈ 0.71584 on the other. Both lift to the same
world point within 2e-9 mm. Copying UV between these faces would
move the shared boundary.

| Fixture | Native and reopened volume (mm³) | OCCT volume (mm³) | Peak sampled residual (mm) |
| --- | ---: | ---: | ---: |
| Weighted crown clipped at 3 mm | 212.903955737 | 212.903973229 | 3.233e-9 |
| Same crown edited to 3.25 mm | 218.878668208 | 218.878685646 | 2.411e-9 |
| Weighted crown minus bilinear saddle | 20.015635859 | 20.015635866 | 3.315e-9 |

All three STEP files transferred as one root each and passed
`BRepCheck_Analyzer` in the test-only Open CASCADE reader. Volumes
use adaptive integration. The reader is independent of the runtime.
The crown's native display mesh measured 212.860969381 mm³. The
engineering quantity above comes from the trimmed supports.

## Remaining limits

- The general transverse solver uses adaptive numerical tests. For
  unlike parameterizations, toroidal sections and multi-span quadric
  sections it has no global proof that every branch was found. Very
  close roots and folds need further work. The span tests likewise
  give sampled error evidence. The global maximum remains uncertified.
- Tangencies, branched intersections, overlapping coplanar regions
  outside the shared datum path, spline versus general swept walls
  and charts that fold along the chosen axis can fail explicitly.
  A solid must still sew and satisfy the existing topology checks.
- Authored pad boundaries retain the existing representable edge
  types. This change adds no authoring language, mesh fallback,
  manufacturing permission or external geometry dependency.

## Verification record

The all-target check completed without warnings. JS, Wasm and Wasm GC
passed 165 tests each and native passed 170. The workbench passed 305
tests and verified 230 generated modules. All 627 npm tests, six Chrome
scenarios and the separate desktop and touch geometry replay passed.
Both demos and the habitat and tower builds completed. The retained,
material, HTTP reader and brief host bridges lacked live fixtures and
remain outside this evidence.
