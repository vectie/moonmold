# Exact geometry, from v23 through v29

Baseline is [v22](TOPOLOGY_REPAIR.md), commit 4c9884a. The comparison
uses [SolidCraft.mbt](https://github.com/bobzhang/solidcraft.mbt/blob/1b197968d4761364c674c164e6c174843701f52a/README.md#L99-L118)
as a reference for capabilities and differential testing. Keep an
independent MoonBit implementation.

## Decision

A designer needs to author, edit, verify and exchange the same part.
At baseline all 19 editable designs under fixtures/geometry render.
Only 15 can be exported as STEP. The other four stop in the analytic
compiler. The rib and drafted extrusion lower to rings outside its
four-sided translation case. Blend and Sweep lack boundary lowering.
This has higher priority than increasing the command count.

Compile typed feature inputs into named trimmed supports. Preserve local
producers through rebuilding and placement. Evaluate geometry once per
distinct input. Use boundary properties for engineering quantities.
Rendering, simulation, manufacturing candidates and exchange are derived
consumers. A display approximation cannot create engineering authority.
A failed revision retains the previous usable design. Do not infer a
smooth original from a polygon or a triangle index.

## Delivery phases and release checks

The numbers identify engineering milestones. Advance serialized schema
versions only when the wire contract changes.

1. **v23 · Exact geometry compilation.** Close the gaps for concave
   profiles, ribs, draft, corresponding sections, path sweeps and turns.
   Share station transport and section validation across backends. Check
   all 19 journals through regeneration, boundary, STEP, reimport and
   a second evaluation. Compare volume, area, incidence, live and cold
   builds. Test unsupported and invalid geometry separately.
2. **v24 · Rational curves and surfaces.** Evaluate weighted splines,
   derivatives, curvature and projection. Preserve coordinates through
   knot insertion, subdivision, degree elevation and fitting. Integrate
   NURBS into the boundary, tessellation, measurements and STEP. Test
   a weighted conic, a curved control net, continuity and exchange.
3. **v25 · Surface modeling.** Construct sheets from curves and control
   nets. Provide parameter-space trims, intersections, extensions,
   patches, matching, offsets, sewing and thickening. Test open versus
   closed results and reject crossed or collapsed thickness.
4. **v26 · Freeform Boolean operations.** Intersect trimmed spline and
   analytic supports, including spline pairs. Construct shared edges,
   classify material, stitch and validate union, difference and common
   solids. Check complement volumes, orientation and replay.
5. **v27 · Advanced features.** Build shell, rounds and connected
   junctions on the same geometry. Exercise variable radii and downstream
   edits, with explicit failures when the geometry cannot be verified.
6. **v28 · Continuous motion.** Resolve first contact and minimum gap
   over a joint interval, including collisions strictly between sampled
   poses. Support joint coupling, closed mechanisms, traces and linkage
   to load studies. Preserve unresolved intervals.
7. **v29 · Engineering workflows.** Carry editable sheet-metal bends
   and holes through folding and unfolding, produce frames and cut
   lists, and associate drawing views and dimensions with live models.
   Check geometry and annotations after upstream edits and reopen.

At each stage add independent analytic or external comparisons,
deterministic generated cases and minimal regression inputs. Compare
incremental work with cold compilation. Run the two MoonBit module
checks, browser, adapter and demo gates on changes to shared contracts.
Keep the capability matrix explicit, including remaining unsupported
cases. Preserve local review and never authorize physical effects.

## v23 evidence

The compiler lowers every native shape instruction explicitly. Primitive
support does not guarantee that every composition is regular. A failed
boundary carries a scoped diagnostic through preview and exchange.
The exact cache discards display density only after validation.

| Editable design | New boundary support | Volume in mm³ |
| --- | --- | ---: |
| rib | concave prism with a single wire per cap | 3780 |
| draft | ruled sides between polygon offsets | 11050.46768105 |
| blend | corresponding rings with a fixed diagonal on twisted sides | 29520 |
| rail | parallel transport with a bisecting plane at each bend | 86319.57285763 |

OpenCascade 7.4 read all four files as valid solids. Adaptive volume
integration agreed within 0.000000001 mm³. The journal test in
`adapter/design-studio.test.mjs` rebuilds the whole fixture directory
(19 designs), checks incidence and mass properties after STEP and writes
a second STEP. The station tests compare eight incremental edits with
cold builds, closed-form volumes and independent polygon calculations.
They also exercise a returning rail and a cached turn with invalid density.

The legacy polygon offset of the cubic in draft is part of the existing
construction. Its chord error relative to a smooth offset is outside
the STEP comparison. STEP headers and drawing notes identify polygon
sections. Keep the journal to edit that cubic. The turn
operation now uses analytic radial supports, so coarse rendering no
longer changes exported volume. Workbench section producers own their
cap and span faces. A polygon side index still depends on the declared
vertex order.

## v24 rational geometry

[Weighted pad](../../fixtures/kernel/weighted-pad.scene.json) is an
executable example. Change the centre control point height or the
middle row weight, preserving that weight across the row. Compile with
`moon run --target native --release cmd/native_cad -- exchange fixtures/kernel/weighted-pad.scene.json .tmp/pad`.
The `SplinePad` form in native scene v3 uses a normalized, clamped
tensor surface. A roof over an ordered XY grid closes against Z = 0.
Weights must be positive and separable. When the control hull reaches
the datum, [check clearance by subdivision](FREEFORM_TO_DELIVERY.md#check-the-roof-against-its-floor)
before closing the solid. The editable net stays in the scene. Workbench display
triangles carry no control-point identity.

- `cad/nurbs` evaluates rational basis functions through second order.
  It provides chord-length Hermite interpolation, projection,
  isoparametric curves, splitting, knot insertion and span-wise degree
  elevation. Repeated joins after elevation retain the geometry and
  may have a lower nominal continuity bound. Projection returns a
  candidate. Inversion requires checking the residual.
- The boundary supports complete tensor patches whose four sides are
  monotone lines or ordinary quadratic/cubic Beziers. Edge paths are
  shared across both neighbors. Knot-cell integration computes area
  and all ten signed moments independently of rendering. Directional
  bounds subdivide the positive-weight control hull against evaluated
  witnesses. The weighted pad's 11 mm pole produces a 3.6875 mm crown.
  If refinement runs out the remaining bound stays conservative.
- STEP reads and writes polynomial and complex rational surfaces
  with explicit knots. The sample has volume 222.9008900314767 mm³,
  unchanged after exchange. Integrating its height directly gives
  160 + 240 × 0.6 × (atan(0.5) − 0.24) / 0.512 mm³. OpenCascade 7.4
  reports a valid solid and 222.90090781097706 mm³, a difference of
  0.00001778 mm³. Keep both measurements. Test data includes an
  exact circular arc, a quarter cylinder, a saddle, nonuniform knots,
  translations and invalid poles.
- On [variable rounds](FREEFORM_TO_DELIVERY.md#keep-the-angle-at-a-rounded-corner)
  retain the spatial circle. Time the derived isoparametric and
  spherical UV curves by its angle. Check each surface independently
  against the same edge, including positions between its midpoint
  and the two ends.
- Partial trims, general rational edges and unrestricted intersections
  are outside this first solid operation. Refuse unsupported input
  before using a whole-patch integral. The native scene example is
  the authoring entry point at this stage.

## v25 sheet operations

The MoonBit kernel constructs a sheet by ruling compatible curves or
filling four compatible polynomial boundaries with a Coons patch. A
rectangular trim uses exact knot splits in u and v. A tangent strip
extends an end. Matching replaces two rows to enforce the position
and first derivative across a seam. A normal offset is exact for
planar nets. For a monotone graph the transverse station query isolates
the u parameter and returns the entire weighted section curve.

A sheet remains open geometry until a solid operation succeeds.
Native v3 `["Thicken", surface, distance]` measures positive thickness
parallel to local Z. `["Sheets", [[lower, upper], ...]]` sews ordered
pairs from low to high u. Verified positive differences in the control
heights bound the separation everywhere on matching grids. Reject
mismatched domains, open seams and crossed or collapsed material.
Curved normal offsets and general nonrectangular trimming remain
unsupported. The regression splits a curved sheet at x = 4 mm, sews
both sides and checks closed topology, volume and STEP at 0.5, 2 and
3 mm thickness. The direct and sewn variants agree in volume.

## v26 graph intersections and Booleans

`Join`, `Cut` and `Common` accept two compatible spline pads, or one
pad and an aligned plane-bounded box with the same footprint and
datum. Compare control heights over the shared basis. If their
ordering changes, isolate a candidate u or v section. Require every
control point of both section curves to agree. Split the actual
surfaces at that parameter, then prove the order of each child from
its entire control net. Stitch the surviving caps and walls with one
shared intersection curve. Preserve source owners and reverse the
tool face in a difference.

The regression covers curved shared edges and planar sections in both
directions at two parameter settings. It checks the two complement
identities, orientation, shared incidence, cold compilation and STEP.
At v26 a diagonal crossing and a mismatched footprint were negative
cases. The [freeform extension](FREEFORM_TRIMMING.md) adds regular
non-isoparametric and multiple sections, including closed loops. Keep
the ordered graph path for inputs where it proves the result.

## v27 topology-driven finishes

Native `Finish` binds a producer, a local topology reference, an
operation and a child. `Shell(d)` removes the selected face of convex
planar stock and offsets the remaining planes inward by d. Intersect
the three incident planes at each corner, check the half-spaces,
reverse the inner skin and add an opening to the rim. Collapse is a
failed feature. Existing connected edge groups continue to use their
shared miter, unequal-radius and spherical junction solvers.

`VariableRound(start, end)` follows an oriented, straight right-angle
edge with square end sections. Join two rational quarter arcs into a
ruled tensor face with tangent rails. Verify the largest setback first.
A later face offset rebuilds the sharp parent and reapplies the
finish. The height sweep checks shell volume and the integral of the
squared linear radius, tangent normals, STEP and a downstream resize.
The solver does not claim arbitrary variable-radius junctions or
shells whose inward offset changes topology.

## v28 motion evidence

The workbench range check retains the 13 static pose measurements
and adds a continuous interval report for one rigid joint and its
descendants. A slider bounds speed by its translation rate. A hinge
bounds it by the maximum radius of the moving bodies' world boxes
times radians per input unit. For a pair of moving drives add their
bounds. Intersect the endpoint distance cones before bisecting.
Never infer separation from the pose count. Preserve the unresolved
intervals and report a witnessed contact separately. A bracket before
that contact can contain an earlier hit. An exact first-contact time
is not claimed. The interactive search uses 0.001 mm and up to 96
evaluations. Context-dependent geometry without a rigid bound stays
unresolved.

The `cad/motion` API exposes witnesses, coupled slider and rotary
ratios, a planar four-bar closure with a fixed assembly branch, marker
traces and static holding torque from the point-load virtual work.
Tests cover a 0.2 mm stop missed by every legacy pose, a rotary hit,
opposite slider speeds, budget exhaustion, failed closures and a
finite-difference load comparison. The four-bar and driven-pair APIs
are kernel studies. The mate editor still represents a tree. The
torque calculation is a quasi-static input for analysis and has no
manufacturing or device authority.

## v29 workshop workflow

Open the [editable native example](../../fixtures/kernel/workshop.scene.json)
and run `moon run --target native --release cmd/native_cad -- exchange fixtures/kernel/workshop.scene.json .tmp/workshop`.
A revision changes the typed source. Export it to a fresh directory.
Keep the source with the exchange. A neutral STEP file alone cannot
restore bend intent, dimensions or stock groups.

- `BentSheet` carries a right-angle bracket, two straight lengths to
  tangent, width, inside radius, thickness, K-factor, named holes and
  a flat-state flag. Developed length adds π/2 × (R + K × thickness)
  to the two lengths. Holes use straight-leg stations. Reject holes
  crossing an edge, a bend or another hole. Folding retains the named
  cutters. The independent flat STEP is a review candidate.
- `FrameMember` uses start, end, an up vector, width, depth and wall.
  Zero wall means solid stock. Square cuts group by length, section
  and material, with occurrence ids retained.
- Root `Dimensioned` binds lengths, diameters and projected distances
  to local topology references. Recompute values from the evaluated
  body. A stale reference fails before the exchange directory opens.
  World XY and XZ SVG projections show trims and updated readings.
  `workshop.json` retains references, cut groups, bend allowance and
  flat hole coordinates. Existing scenes without these features
  retain the ordinary exchange artifacts.

For the example, two 60 mm steel members have 12 × 8 mm sections
and 1 mm walls. The 2 mm bracket has R4, K = 0.5 and developed
length 71.853981634 mm. Hole b is Ø6 at x = 59.853981634 mm.
OpenCascade read both the complete exchange and the separate pattern
as valid. Volumes agreed within 0.000000001 mm³. At K = 0.5 the
developed blank and the idealized folded geometry have equal volumes.
This equality is not expected for arbitrary neutral-axis assumptions.

These operations currently enter via the native scene contract.
Multiple bends, forming strain, corner relief, miter optimization
and general drawing layout are outside the supported workflow.
No analysis, cut list or drawing grants fabrication authority.

## Comparison after v29

All 19 v22 native inputs now pass STEP export and reimport. OpenCascade
7.4 accepted all 19 solids or assemblies. The largest absolute difference
in total volume was 0.000034083 mm³ on the 29859.702 mm³ corner fixture.
The editable-journal test regenerates native inputs from the current
workbench too. This evidence covers the fixture set. It is independent
of the scope reported by the reference project.

The [SolidCraft module inventory](https://github.com/bobzhang/solidcraft.mbt/blob/1b197968d4761364c674c164e6c174843701f52a/README.md#L99-L116)
reports guide curves, curve networks, additional freeform Boolean
supports, multiple STEP protocols and broader sheet and frame features.
Its [feature list and exclusions](https://github.com/bobzhang/solidcraft.mbt/blob/1b197968d4761364c674c164e6c174843701f52a/README.md#L292-L301)
also bound the comparison. These are upstream claims. The priorities
below follow from the number of downstream decisions each gap affects.

1. **Arbitrary trims.** A diagonal intersection should travel as one
   edge in space and as a trim on both support charts. Its incidence
   and error bound must survive an edit, volume integration and STEP.
   This enables oblique cuts, guided sweeps and more shell junctions.
2. **Editable operations in the workbench.** Give the native surface,
   linkage and workshop studies the same preview, replay and repair
   path as existing sketch operations. Include source curve deviation
   when a legacy offset uses polygon construction.
3. **Independent exchange and production examples.** Expand the
   external STEP corpus, then add connected bends, corner relief and
   frame joints. Reopen a changed bracket and compare hole locations,
   dimensions and cut groups before adding another operation.

## Verification record

The final run covered 156 tests each on JS, Wasm and Wasm GC, 161 on
native, 296 in the separate JS workbench module, 230 generated modules
and 627 adapter tests. All six serial Chrome scenarios and the separate
desktop and touch geometry replay passed with the native release binary
built first. Both demos and fresh habitat and tower builds completed.
The retained, material, HTTP reader and brief host bridges lacked live
fixtures. They are excluded from the integration claims above.
