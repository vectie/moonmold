# Geometric sketches and selectable regions

## Decision at 70b15ef

A profile path fixes the order of its vertices. That makes a rectangle
quick, but the author has to calculate where a straight side touches
two round ends. Changing either radius can destroy the tangency.
The v14 solver controls point offsets and chords. v16 adds measured
drivers, projections and end conditions. Neither describes a collection
of independent curves whose intersections determine selectable material.

The [reference comparison](https://github.com/bobzhang/solidcraft.mbt/blob/1b197968d4761364c674c164e6c174843701f52a/regions/profiles_test.mbt#L319)
uses two circles and two tangent lines. This is a useful acceptance case.
Use MoonMold's own MoonBit solvers, B-Rep and journals. Keep SolidCraft
out of the implementation and build. Prioritize sketch intent and region
identity first, followed by direct face edits, actual assembly clearance,
general edge finishing, a unified timeline and editable STEP import.

## Phases and gates

1. **Planar graph.** Intersect bounded curves, order half-edges, extract
   cells, associate voids and cancel internal partitions. Check split,
   nested, tangent and open input against areas and native volumes.
2. **Constraint solve.** Give points and geometry independent identities,
   distinguish construction curves and solve only released variables.
   Verify tangency, dimensions, rank, conflicts and changes of size.
3. **Compilation.** Carry explicit region choices through associative
   extrusion and later features. Preserve pre-v17 records, reject lost
   choices and compare cold and incremental regeneration.
4. **Interaction.** Create and edit curves and relations, pick material
   on the canvas, explain unresolved rules and preview the solid. Keep
   edits local until acceptance. Verify desktop and touch in both locales.
5. **Evidence.** Change the span of a two-hole link, check analytic area,
   removed material and solved tangencies, then save, undo, reopen and
   compare native scenes. Run the repository and browser checks and record
   the tested scope here.

## Delivered design

```text
v17 geometry action
  workplane and peer measurements → fixed coordinates
  point seeds + named entities + released variables + rules
    → local nonlinear solve → coordinates, DOF and rule diagnostics
    → bounded curves excluding guides → intersections → cells with holes
    → selected source intervals → remove internal edges → material loops
    → v16 extrusion limits → Extrude / Cut / Join → native solid and datums
       ↳ preview, apply, save and replay
       ↳ downstream features and mates
  invalid draft → edit a rule or reselect material → solve again
```

### 1. Partition the workplane

[Cell construction](../../cad/brep/cells.mbt) uses the kernel's intersection,
trim, containment and signed area operations. At a vertex, departure angle
and signed curvature order half-edges. Trace once to identify bridges,
then walk without them. A negative loop belongs to the smallest enclosing
positive loop that does not share the probe boundary. An interior click
excludes shared edges and holes. Material selection cancels paired edges
before the kernel reconstructs wires. Tests cover partial circles, tangent
junctions, an open bridge, nested regions and a split plate.

Keys sort entity, curve span, split ordinal and split count. They survive
point motion that preserves this partition and input reordering. Missing
or repeated choices stop regeneration. A key is local to this sketch.
It cannot prove design intent after arbitrary intersection reordering.
Review the highlighted material after a topology change.

### 2. Solve dimensions and geometry

The [MoonBit solver](../../cad/sketch/solve.mbt) uses stable integer point
and entity references. Points can be shared. Release U, V, circle radius
or signed arc rise to make those quantities unknowns. Other inputs remain
fixed. Construction geometry participates in equations only.

| Inputs | Constraints |
| --- | --- |
| Two points | Distance, horizontal, vertical, coincident |
| One entity | Line length, radius, diameter |
| Two entities | Equal line lengths or radii, signed angle, parallel, perpendicular, collinear, concentric |
| Tangencies | Circle centre left or right of a directed line, external or internal round contact |
| Points and entities | Midpoint, point on curve, signed offset, symmetry about a line |

The 21 [rule kinds](../../cad/sketch/rules.mbt) use mm and signed degrees.
Tangency, point incidence and offset use supporting lines and circles.
Only bounded strokes produce regions. Cubic Bézier handles are points.
The axis-aligned oval is four explicit cubic approximations. Neither
supports arbitrary curve tangency or a general spline constraint.

A numerical Jacobian and the [row projection](../../cad/sketch/project.mbt)
shared with the path solver give an update and local rank. Backtracking
accepts a lower squared residual. DOF counts released variables minus
rank. A rule is redundant when all its rows are dependent at convergence.
A failed solve gives the rule with the largest remaining residual when
available. It does not establish global infeasibility or a minimal set of
conflicting rules. The local solve uses the authored seed, at most 48
iterations and up to 96 each of points, entities, variables and rules.

### 3. Compile the selected material

[Region compilation](../../ui/rabbita-moonmold/browser/workbench_design_parametric/region_compiler.mbt)
keeps one solved view per section and reuses it across changes to material
selection or depth. The accepted section retains its view for recovery.
A coordinate driven by geometry cannot also be released. The result
publishes solved points and end datums without inventing chords between
unrelated points. Canvas samples serve only display and interaction.

The existing geometry action carries an optional drawing with a typed
plan and selected keys. Earlier designs retain their edition until a
drawing requires v17. Unknown fields, stale selections, retired identities
and downgraded journals cannot become accepted revisions. The saved
source records the authored inputs. Meshes and analyses stay derived.

### 4. Edit and recover

Follow the [workbench walkthrough](../EDITABLE_DESIGN.md#select-sketch-regions).
The link preset uses ordinary entities and rules. The editor also supports
free point placement, point snapping, dragging, numeric entry, construction
curves and local undo. Mirror copies use a constant U axis. Offset copies
support lines and circles. Split, trim and extend operate on lines, using
the other line's support as the boundary. Copies capture the solved
geometry. Add a relation to keep them linked.

Region features support straight, zero-draft extrusions with a sketch
profile, including existing end limits and Boolean operations. Whole-path
offsets, corner treatments, ribs, lofts, sweeps and revolutions stay in
the path editor. Overlapping spans and ambiguous or degenerate boundaries
can require editing the sketch. There is no automatic repair or mesh
fallback.

### 5. Check the engineering result

The [saved link](../../fixtures/geometry/link.design.json) has outer radii
15 and 10 mm, concentric bores of radii 5 and 4 mm and a thickness of 6 mm.
For centre distance d, the tangent segments and circular sectors give net
area `25√(d² − 25) + 121.5π + 125 asin(5/d)` in mm², with asin in radians.

| Centre distance | Chosen cells | DOF | Net area | Solid volume |
| --- | --- | --- | --- | --- |
| 80 mm | 3 of 5 | 0 | 2385.611 mm² | 14313.666 mm³ |
| 100 mm | 3 of 5 | 0 | 2884.829 mm² | 17308.975 mm³ |

[Kernel tests](../../cad/sketch/solve_test.mbt) exercise all rule kinds,
independent area and volume checks and stable region choices. The
[compiler tests](../../ui/rabbita-moonmold/browser/workbench_design_parametric/region_compile_wbtest.mbt)
compare incremental and cold results, geometry edits, recovery, two
disjoint rings and a face-limited cut. The
[browser trial](../../ui/rabbita-moonmold/browser/tests_parametric_browser_test/regions.mbt)
covers desktop English and touch Chinese. Run it with
`MOONMOLD_GEOMETRY_TRIAL=1 node --test tests/parametric-browser.test.mjs`
after building the native CAD command in release mode.

#### Verification record

- Root formatting, interfaces and checks passed. Wasm, Wasm GC and JS
  passed 111 tests each. Native passed 114.
- The UI workspace passed 241 JS test entries. Four optional host bridges
  reported missing fixtures and did not exercise a live host. All 230
  generated modules verified, the UI built and 621 Node tests passed.
- All six browser cases passed across runs, plus the geometry trial.
  During disk exhaustion and concurrent builds the first run failed
  detailed assembly loading and a geometry reopen timed out. Both passed
  when run separately after clearing the local UI debug build cache.
  The desktop design after redo and the scene after offline reopen were
  each byte-identical to the corresponding original download.
- Both demo builds accepted repeat input without changes. Fresh outputs
  applied three habitat objects and four tower objects.
