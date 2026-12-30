# From freeform construction to engineering delivery

> The [native workbench](NATIVE_WORKBENCH.md) is now the shipping interface.
> The interface and AI trials below refer to the previous client.
> The native kernel and exchange checks remain reproducible independently.

Start at [b07a503](FREEFORM_TRIMMING.md). A user should be able to create
a grip, hollow it, cut it, change its spine and deliver the revised
assembly without rebuilding the design in another application.
[SolidCraft.mbt](https://github.com/bobzhang/solidcraft.mbt/blob/1b197968d4761364c674c164e6c174843701f52a/README.md#L98-L125)
is a reference for comparison. MoonMold owns its independent MoonBit
implementation. Neither feature names nor passing counts establish parity.

## Native construction phases

The [workbench walkthrough](NATIVE_WORKBENCH.md#edit-a-surface) describes
the current controls. Use this sequence to reproduce the native work
independently of the historical client evidence below.

| Phase | Delivered operation | Acceptance case |
| --- | --- | --- |
| 1 · Edit the construction | [Station displacements and homogeneous refinement](../../cad/nurbs/edit.mbt) | Move endpoints and internal stations of a nonuniform rational curve. Check support, position and both derivatives. Reverse the move. Sample a rational surface after insertion and elevation in both directions. |
| 2 · Pick and revise | [Native selectors](../../cmd/workbench/handles.mbt) share the PNG viewport. [Source edits](../../cmd/workbench/surface.mbt) keep the feature, operands, trims and placement. | Add a 3 × 4 net to an existing part, lift a pole by 4 mm and refine. The 10 × 9 × 6 mm pad gains 30 mm³. Compare STEP and scene rebuilds after each edit. |
| 3 · Interpolate and thicken | Move both authored curves at a Gordon crossing. Switch between an untrimmed pad and a fitted normal skin. | Move the centre of a 10 × 8 × 6 mm flat network up 4 mm. Measure 555 mm³. Reopen the inclined ramp at 160 mm³ for vertical thickness and 200 mm³ for normal thickness. Preserve rectangular trims on a separate independent XYZ and weight edit. |
| 4 · Follow a moving boundary | [Review changed regions](../../cmd/workbench/regions.mbt) before accepting a changed graph pair. | Revise hill and basin independently. Change a column weight, reduce three regions to one, restore the three and explicitly reselect the two missing supports. Test incomplete submissions, cancellation and undo. |
| 5 · Deliver | [Verify the native package](../../scripts/verify_native.mbtx) with both building plans and the [editable crown](../../fixtures/kernel/gordon-crown.scene.json). | Rebuild from saved source. Compare derived files byte for byte. Check exact volume on build, cold replay and STEP import. |

For phase 1, raise the degree to at least five and isolate the adjacent
spans at the nearest station or intervening knot. Translate the three
Euclidean controls nearest the crossing on each side. This adds the
translation times the local weight to the homogeneous numerator at
those controls. The denominator stays fixed. The first two derivatives
of the displacement vanish at each end. The spline representation can
change while the rest of the curve stays in place.

For phase 3, the natural cubic cardinal at the middle station integrates
to 5/8 on the unit interval. A symmetric quintic station displacement
integrates to 1/2. Gordon interpolation adds two families and subtracts
their common crossing interpolant. Its mean change per millimetre lifted
is 2 × (5/8) × (1/2) − (5/8)² = 15/64. The packaged 80 × 60 example
begins with a 24 mm cubic rise and adds a 12 mm station displacement.
Its analytic volume is 4,800 × (10 + 24 × 25/64 + 12 × 15/64) =
106,500 mm³. Check the boundary volume independently of the render mesh.

The [kernel tests](../../cad/nurbs/edit_wbtest.mbt) and
[interaction tests](../../cmd/workbench/surface_wbtest.mbt) establish
these cases. The next phases cover intersecting open sheets. Keep
the larger release gates open for unresolved cases.

### Follow an intersection on two open sheets

Start with the [crossing pair](../../fixtures/kernel/crossing.sheet-pair.json)
and follow the [native walkthrough](NATIVE_WORKBENCH.md#intersect-open-sheets).
Each input has its own coordinates and a finite active boundary.
Both can change. Each output is a surface with area and no volume.

1. **Trace once.** [Divide the active faces](../../cad/brep/open_divide.mbt)
   using events from both rims. Retain the shared spatial edge.
   Use the common chart when a regular projection exists, including
   at an isolated saddle. Otherwise use the spatial section routines.
   Check the lifted image of each directed parameter curve against
   the section. The two parameter speeds can differ.
2. **Walk each chart.** Insert the section twice in each UV graph
   with opposite directions. Split the original boundaries at events.
   Follow the left-hand cell around each vertex and assign holes to
   enclosing regions. Verify loops and conserve physical surface area
   separately on each input. A dangling branch cannot define both cuts.
3. **Bind the choice.** Keep original rim intervals, nesting, incident
   side, hole count and partition size. A region may move past the
   previous pick. An unresolved key needs another choice. A numbered
   button is meaningful only for the revision that rendered it.
   [Test](../../cad/brep/open_divide_wbtest.mbt) moving branches,
   rational speeds, a punctured face, a closed interior section,
   a four-way junction, exchange of operands and loss of the split.
4. **Revise and deliver.** The [scene contract](../NATIVE_SCENE.md#open-sheet-pairs)
   saves both source recipes. Either selected piece can become a normal
   skin. [Check STEP reopening](../../cad/scene/open_pair_wbtest.mbt)
   on both, and [test undo, repair and reopening the pair](../../cmd/workbench/study_wbtest.mbt).

**Independent measurement.** With y between −10 and 10, set
f = 1 − y²/100. Sheet A has z = 2f and sheet B has x = 1 + 3.2f.
Integrate each side of A with widths 10 ± (1 + 3.2f) and area factor
√(1 + (0.04y)²). For B use widths 10 ± 2f and factor √(1 + (0.064y)²).
The [package test](../../scripts/verify_native.mbtx) integrates all
four strips independently, compares areas within 10⁻⁵ mm² and replays
one choice from each chart through the sheet reader.

### Follow a partial intersection

[Shorten the curved wall](NATIVE_WORKBENCH.md#shorten-a-cutter) to the
middle 60% of its U interval. One spatial curve is a boundary on the
wall and an imprint on the roof. A section can also leave both sheets
connected. The area and incidence on each support decide the result.

1. **Trace and classify.** Keep the spatial curve and both parameter
   curves. [Walk the directed edges](../../cad/brep/open_divide.mbt)
   on each support. At a free endpoint, return along the opposite use.
   If both uses occur on the same walk, retain the seam as an imprint
   and exclude it from material boundaries. Do this before pairing
   periodic rims. Rebuild rim stations using only separating edges.
2. **Check connectivity.** The [kernel cases](../../cad/brep/open_divide_wbtest.mbt)
   include an isolated segment, a chain, a shortened cutter, a single
   axial cut on a sleeve, and one or two links from a hole to a rim.
   A hole interrupts the right branch of a two-cut arch. The plate has
   areas 1.2, 1.588 and 1.188 mm². The arch retains two regions and
   two imprints. Compare the seam indices to the spatial branch at
   x = 0.4 mm. A single axial cut leaves the whole cylinder with a
   1 mm outward skin of 168π mm³ within 0.05 mm³.
3. **Edit and repair.** Use the parent intervals to change the extent
   of either original surface, including one moved after trimming.
   [Workbench tests](../../cmd/workbench/study_wbtest.mbt) restore
   the original wall, invalidate only the obsolete choice, undo, redo,
   shrink and reopen. Invalid intervals leave the revision intact.
   In the unpacked workbench, narrow B again to 0.35–0.65. Both
   selections resolve. A1 still measures 410.424252 mm² and B2
   measures 72.075998 mm². The recipe contains only one trim.
4. **Verify the delivery.** [Integrate the strips independently](../../scripts/verify_native.mbtx)
   on −6 ≤ y ≤ 6 for B and −10 ≤ y ≤ 10 for A. Expect 101.313905
   and 144.460291 mm² on B, and 410.424252 mm² with four original
   edges on A. With outward distance d, the parabolic roof's normal
   turns through 2 atan(0.4). Its volume is area × d + 20 atan(0.4) d².
   At d = 0.25 mm the integral gives 103.081696 mm³. The packaged
   0.001 mm fit measured 103.058945 mm³ after STEP import, with no
   boundary, nonmanifold or misoriented edges.

An imprint records the contact in the source pair. It does not create
a crack, kerf or zero-thickness wall in the downstream solid.

### Distinguish contact from a cut

Follow the [native examples](NATIVE_WORKBENCH.md#inspect-surface-contact).
Classify each part of the common set by its effect on the two sheets.
Keep the two input recipes, even if they occupy the same space. Only
transverse sections enter the directed walk. Returning a touch alone
leaves a selectable whole on each side.

1. **Find isolated points.** Carry the stationary points certified by
   the existing [section field](../../cad/brep/section_cells.mbt) into
   the open pair. Discard points outside either active domain. Verify
   that swapping inputs reverses the local separation normal. With
   gap (u − 0.8) ((u − 0.3)² + (v − 0.6)²), punching out the point
   (0.3, 0.6) leaves the crossing at u = 0.8 intact.
2. **Classify repeated lines.** In a shared regular projection, the
   homogeneous gap has a positive denominator. For each direction
   [isolate the roots](../../cad/brep/sheet_meeting.mbt) of every
   coefficient spline on every knot span. Between events all their
   signs are fixed. Use intervals where the nonzero coefficients
   agree in sign. At a common zero, a sign change gives a crossing
   and equal signs give a contact. A mixed hull needs a different
   proof. Check the normals and both lifted images. The gap
   (u − 0.75)(u − 0.25)² has one of each kind. Cut only at 0.75.
   A trim through a contact line can leave two separate intervals.
3. **Follow a curved tangent.** For a gap reducible to A(u)v² −
   2B(u)v + C(u), verify B² = AC using the complete Bernstein
   products and require a strict sign for A. The [repeated branch](../../cad/brep/tangent_graph.mbt)
   is v = B/A. Clip it before rational composition with the support.
   In the [grazing example](../../fixtures/kernel/grazing.sheet-pair.json),
   x = 20u − 10, y = 20v − 10 and z = 4uv ± 6(v − u² + u − ½)².
   At u = ½ the common curve passes through (0, −5, 0.5) mm. Swap
   and reverse coordinates. Check both parameter images against
   the spatial edge over the full interval.
4. **Measure shared material.** Compare oriented homogeneous nets
   after basis alignment. Restrict unequal graph footprints to their
   common rectangle. Resolve fully zero knot spans separately.
   [Overlay the active loops](../../cad/brep/overlap_region.mbt) in
   the common chart, restore orientation under reflection and
   integrate each island on the actual curved support. A 14 × 16 mm
   overlap shrinks to 12 × 16 after a 2 mm move. Two square openings
   of area 4 mm² with a shared 2 mm² remove 6 mm² together.
   In the unpacked workbench, reopen that pair and check 186 mm²
   of shared material. Each sheet still has 396 mm². A 1 mm skin
   of B alone returned 396 mm³ from STEP with all three topology
   error counts zero.
5. **Revise and reopen.** [Kernel tests](../../cad/brep/sheet_meeting_wbtest.mbt)
   cover the changes of dimension, normal orientation, hole clipping,
   reordered inputs and a partial coincident span. [Workbench checks](../../cmd/workbench/study_wbtest.mbt)
   switch a 20 mm tangent to a 16 mm tangent, restore, then cross
   twice. The plate has areas 120, 160 and 120 mm². Undo, thicken
   by 1 mm and reopen STEP. The volume is 400 mm³ with no open,
   nonmanifold or reversed edges. [Packaged replay](../../scripts/verify_native.mbtx)
   checks the point, curve midpoints and shared area, then evaluates
   each saved sheet through a new process.

**Limits.** The additional contact data belongs to open-sheet
division. The solid Boolean contact rules and the stand-alone
`sheet_intersection` contract have their own acceptance criteria.
The repeated graph needs a common projection, one polynomial span
in the dependent direction and a nonvanishing quadratic coefficient.
General singular loci and partial coincident knot strips crossed by
additional trim loops are outside these checks.

### Reuse a shared sheet

The [weighted pair](../../fixtures/kernel/retimed.sheet-pair.json)
has the same outline and the same UV openings on both diagrams. A
common sheet must keep only the material present on both surfaces.

1. **Verify the support.** Orient both nets and compare the complete
   patches. Where direct alignment fails, reuse the [chart substitutions](../../cad/brep/chart_transfer.mbt)
   with a coincidence tolerance of 10⁻¹¹ mm throughout the fit. The
   [regressions](../../cad/brep/retime_overlap_wbtest.mbt) include
   a turned saddle with coupled U and V coordinates, inserted knots,
   and a perturbed interior with unchanged corners and centre.
2. **Transfer boundaries.** Clip each emitting trim to its own
   window. Lift the retained paths into space and verify their
   [inverse curves](../../cad/brep/overlap_region.mbt) on the other
   window. Intersect the active regions, integrate on the support
   and check both parameter curves of each resulting edge. Swap
   the sheets and repeat.
3. **Save a construction.** The [Shared recipe](../NATIVE_SCENE.md)
   retains both parents and the expected hole count. A change in
   extent rebuilds the patch. A strip crossing a hole can have two
   disconnected islands. In that case the report keeps both areas
   and withholds the single-sheet recipe.
4. **Check a physical result.** In the [workbench](NATIVE_WORKBENCH.md#use-the-shared-sheet)
   the square openings span 0.4–0.6. The second net maps each
   coordinate t to rt/(1−t+rt), with r = 2 for U and ½ for V.
   On a 20 mm square this makes one opening 4 mm wide and the other
   25/7 mm wide. They overlap by a 4/7 mm square. Expect
   400 − 16 − (625 − 16)/49 = 371.571429 mm² and one eight-edge
   opening. [Replay the saved recipe](../../scripts/verify_native.mbtx)
   through a separate process. Move B by 2 mm along X. The two
   holes now remove 16 + 625/49 mm² from 360 mm². A 1 mm skin
   reopened from STEP at 331.244898 mm³ with zero boundary edges,
   nonmanifold edges or orientation errors.

**Limits.** Shared output currently requires a single nonperiodic
region. It follows the entire common area. Individual generated
hole numbers do not track named source features. Unverified maps,
arbitrary changes of chart boundary and periodic island selection
remain open.

### Keep several regions on the same sheet

Use the [two moving cuts](../../fixtures/kernel/strips.sheet-pair.json)
to test the following phases. The flat sheet spans −10 to 10 mm in X and
Y. Its intersection with z = (x² − 16)/10 lies at x = ±4 mm.

| Phase | Operation | Evidence |
| --- | --- | --- |
| 1. Identify neighbours | [Index directed uses](../../cad/brep/open_keep.mbt) before flattening the division into a report. Traverse only shared edges. | Two opposite quadrants of a saddle stay separate. Adjacent quadrants and an L-shaped selection each form one component. |
| 2. Recover boundaries | Drop interior sections, walk the remaining loops and recover contiguous intervals of the original rational edges. | The left and middle regions make a 14 × 20 mm rectangle with four edges. Keep an existing named hole and restore it in a separate edit. Selecting all regions returns the original boundaries. |
| 3. Rebuild choices | [Save references](../../cad/scene/sheet_plan.mbt) to each selected region. Resolve the entire side before publishing any of its results. | Translating the cutter 1 mm in X grows the left and middle area from 280 to 300 mm². Undo restores 280. A lost reference leaves the partition available for reselection. |
| 4. Deliver components | Save one open sheet or a set, or explicitly thicken each component in one scene revision. | [Reopen STEP](../../cmd/workbench/study_wbtest.mbt) at 0.25 mm thickness. Expect 70 mm³ for the rectangle and 30 mm³ apiece for the two detached outer strips. [Replay both selections](../../scripts/verify_native.mbtx) through the packaged reader. |

### Follow a cut through a periodic seam

Keep the same physical material when a cut crosses a parameter seam.
The [workbench examples](NATIVE_WORKBENCH.md#cut-a-closed-sleeve)
start from a complete turn of a 10 mm radius, 8 mm high sleeve.

1. **Trace on regular patches.** [Divide the cover](../../cad/brep/wrap_divide.mbt)
   into bounded charts and lift their parameter curves back into one
   continuous coordinate system. Use the signed distances of homogeneous
   rail controls for [a transverse plane across a ruled net](../../cad/brep/ruling_section.mbt)
   when every ruling hits inside the plane. Otherwise use the ordinary
   surface intersector. Verify the spatial and UV images on both sides.
2. **Walk across the seam.** Compare endpoints modulo one turn, translate
   whole directed curves and recover the original rim. For a bounded
   sector, rejoin the support in homogeneous coordinates at the old
   meridian. A named hole crossing that meridian stays with its sector.
   With y = 2 mm, the smaller sector has area 80(π − 2 asin(0.2)) mm².
   Move the plane through y = 0 to −2. The same key now owns the larger
   sector. A sloping axial plane through the centre divides both U and V
   versions into equal areas.
3. **Pair winding rims.** [Match opposite turns](../../cad/brep/winding_band.mbt)
   on a common meridian. In the chart display two connectors close the
   boundary. Neither connector produces a radial wall. For z = 3 + 0.12x
   integrate over the turn. The cosine term cancels. The lower and upper
   areas are 60π and 100π mm², and the 1 mm outward skin volumes are
   63π and 105π mm³ within 0.05 mm³ of the fitted result.
4. **Replay and deliver.** [Kernel checks](../../cad/brep/wrap_divide_wbtest.mbt)
   cover both solids, the tilted cut, seam motion and a restored hole.
   [Workbench tests](../../cmd/workbench/study_wbtest.mbt) move the
   cutter, undo, reopen the pair and compare volume after STEP import.
   [Package checks](../../scripts/verify_native.mbtx) inspect both
   saved selections through independent command invocations. Taper
   the upper radius to 6 mm and cut at z = 3 mm to check varying
   ruling directions. The new radius is 8.5 mm. Compare the two
   frustum areas using π(R + r) times the slant height. Compare the
   disc to π × 8.5² and the remainder to 900 mm² minus that disc.

### Cut a perforated band twice

Use the [two-window sleeve](../../fixtures/kernel/perforated.sheet-pair.json)
and the [workbench procedure](NATIVE_WORKBENCH.md#cut-a-closed-sleeve).
Keep the selected surface as a nested construction. A tessellation or
saved list of vertices cannot reproduce the earlier cut after a revision.

1. **Recover the walk.** Follow directed edges through a full turn.
   Choose a meridian outside the ranges traversed backwards by either
   rim. Rotate the walk at that crossing. Sorting by U would reorder
   a fold. A [supplied section](../../cad/brep/band_chain_wbtest.mbt)
   doubles back across U = 0. Both sides measure 80π mm² and can be
   thickened independently. This case tests the partition given a
   section. Automatic discovery of such folds is a separate check.
2. **Preserve material.** Clip physical rims and named openings
   together on each [regular chart](../../cad/brep/periodic_sheet.mbt).
   Use both ends of retained intervals to join the cut, including a
   crossing at an existing knot. Keep the seam out of the wall list.
   Test the same opening at U = 0 and U = 1, swap parameters, fill
   the opening, and reject an opening that touches the cut or lies
   outside the selected material.
3. **Cut again.** Intersect the radius 10 mm sleeve with z = 6 + 0.05x.
   Retain the lower piece and translate the plane down 4 mm. The bottom
   opening stays below the second cut. The middle strip loses a window
   of height 0.8 mm spanning the start of a rational quarter circle.
   With t = 4 × 0.03 and w = √½, the removed angle is
   4 atan(tw / (1 − t + tw)). Subtract 8 times this angle from 80π
   to obtain 248.520433 mm². Raise only the second cut by 0.25 mm.
   The selected area decreases by 5π mm². The kernel also tests
   opposite slopes.
4. **Reopen and exchange.** [Replay the pair and its selected recipe](../../scripts/verify_native.mbtx)
   in separate native processes. At the original 4 mm spacing, thicken
   outward by 1 mm. The exact volume is 1.05 times the numerical area
   in mm². Compare the fitted body within 0.05 mm³. STEP reimport gave
   260.929984 mm³ with no open, nonmanifold or reversed mesh edges.
   [Exercise both sides](../../cmd/workbench/study_wbtest.mbt) and
   verify undo, redo and failure without changing either input.

For a manual repeat in the unpacked workbench, fill the seam opening
on the second pair and replace it at the same UV coordinates. Fill
and replace it once more with the suggested fresh name. Cut A2 again
by translating B up 0.8 mm. The two areas were 50.265482 mm² and
198.254950 mm². Their sum agrees with the earlier middle strip. Only
the latter carries the new window. Its 1 mm outward skin measured
208.154541 mm³ on STEP reimport, within 0.05 mm³ of the radial integral.

### Join winding rims through multiple crossings

The [folded sleeve](../../fixtures/kernel/folded-band.sheet-pair.json)
has two disjoint rims. Each turns back for 0.65 of a period. The
returns are half a turn apart, so no regular meridian crosses both
rims just once. The previous kernel rejected this input. The physical
sheet should be independent of where a chart is cut.

1. **Construct.** Store [two directed UV walks](../../cad/brep/band_recipe.mbt)
   on the original support. Keep rational poles, weights and knots.
   Reject open walks, wrong winding and intersections with translated
   copies. Test both the authored band and the middle of three regions
   cut from a full sleeve by the same two walks.
2. **Connect.** Prefer the previous single crossing when available.
   Otherwise split the walks between projected events. Order the hits
   by height, leaving each walk in traversal order. [Connect the rims](../../cad/brep/winding_band.mbt)
   across the widest consecutive pair facing the retained strip.
   Suppress both copies of the connector when adding thickness.
   At a direction reversal include the join itself as an extremum.
   Keep auxiliary cuts clear of nearly coincident support knots.
3. **Revise.** [Edit either rim](NATIVE_WORKBENCH.md#edit-a-folded-band)
   and check both charts and the spatial preview. Save the pair,
   undo, redo and reopen. Reject invalid input without altering the
   applied selection. [Test](../../cad/brep/folded_band_wbtest.mbt)
   a second cut, a named opening in the returning strip, filling the
   opening and swapping U and V. Six shifts of weighted quadratic
   returns on both axes check the same area.
4. **Measure and exchange.** The sleeve has radius 10 mm and height
   8 mm. A half revolution maps the lower profile to the upper one
   before the 0.55 height shift. The return contributions cancel,
   giving 160π × 0.55 = 88π mm². Raising the upper rim by 0.05
   gives 96π mm². [Package verification](../../scripts/verify_native.mbtx)
   selects both pieces, rebuilds the single sheet and measures it again.

For a separate check of the two areas at Z = 4 mm, put t = 4u − floor(4u).
Use the unwrapped angle θ(u) = floor(4u)π/2 + 2 atan2(t/√2, 1−t+t/√2).
Sum height × signed angle increment along the lower rim to get I.
The lower area is 80(π − I) and the upper area is 88π minus that result.
Moving the start through 49 positions, including three that previously
created microscopic knot spans, gave a maximum absolute error below
2 × 10⁻¹² mm² on either piece. All 18 earlier sheet-pair reports matched
the outputs from `551bf18` byte for byte.

With a 0.25 mm outward skin the radial reference volume is area ×
0.25 × 1.0125. Open CASCADE 7.9.3 read one valid solid in each STEP
file. The fitted offsets used 0.001 mm tolerance. Both volumes fell
within the existing 0.05 mm³ test allowance.

| Revision | Open area (mm²) | Radial reference (mm³) | STEP (mm³) |
| --- | ---: | ---: | ---: |
| Raised upper rim | 301.592895 | 76.340701 | 76.323438 |
| Original height with 0.06 × 0.06 UV window | 274.570467 | 69.500649 | 69.484967 |

**Change the support.** Repeat the two cuts with the upper radius
reduced to 6 mm, then with a quadratic profile through the original
ends and a middle control at radius 13 mm, Z = 4 mm. Use middle
weights 1 and 0.82. For each of these three supports, compare both
seam directions against an independent integral. For every horizontal
run, multiply its signed angle span by the integral of r × speed
along the profile between the run and mid-height. The vertical edges
contribute no angle. On the weighted profile this gives 178.468818
and 155.312122 mm². These two values are checked in the package test.

For outward distance h, the volume element uses (r + h nᵣ) × speed ×
(1 + h κ), with radial unit normal component nᵣ and meridian curvature
κ positive on the convex arc. Integrating from 0 to 0.25 mm gives
85.954990 mm³. The exported fitted skin imported as one valid solid.
Adaptive and Gauss–Kronrod integration agreed at 85.927671 mm³.
Preserving knot spacing at the seam also changed the fixed quadrature
estimate from 86.032624 to 85.925324 mm³. The adaptive result agreed
to six decimal places before and after this change. Use the converged
result when checking the 0.05 mm³ allowance.

**Change the axis and lose rotational symmetry.** The
[elliptic sleeve](../../fixtures/kernel/elliptic-band.sheet-pair.json)
has coordinates (10 cos θ + 3.2v(1 − v), 7 sin θ, 8v) before
transposition. The normal points inward after transposition. In
the B chart, lower the first rim by 0.05. The two reference areas
become 127.413056 and 132.306207 mm². Integrate the area density
√(64(100 sin² θ + 49 cos² θ) + (22.4 cos θ (1 − 2v))²) on each
strip, reversing the angular bounds for a return.

An offset introduces internal knots along the centreline. At the
chart cut a polynomial trace with equally spaced spans could meet a
rational copy with its original unequal spans. Preserve those knot
stations on both sides. The [workbench test](../../cmd/workbench/winding_editor_wbtest.mbt)
edits the rim, sews the 0.25 mm skin and reopens both source and STEP.
Integration of the inward normal layers gives 63.978230 mm³. Open
CASCADE read one valid solid and measured 63.989043 mm³.

**Edit after exchange.** Write the four solids again with the Open
CASCADE STEP writer, then import each into MoonMold. Use `recover-sheet`
with the original scene and the rewritten file. The four maps contain
28, 32, 28 and 28 distinct face pairs. The window has four wall faces.
With the original recipe present, `restore-sheet` can fill `slot`
after those correspondences have been checked. Its open area returns
to 276.460154 mm². Re-exporting produces one valid 28-face solid with
volume 69.963152 mm³. STEP alone does not carry the authoring history.

**Still open.** These cases start with supplied winding curves or
traced sections. They do not establish automatic discovery of every
intersection between two freeform supports. Each rim winds once.
A strip that returns to its starting point after several turns uses
the closed outline below.

### Cut a spiral across multiple turns

A cutter can meet the same side of a strip more than once. The user
needs to choose which stretch to keep and get the same stretch back
after editing. The [example](../../fixtures/kernel/spiral.sheet-pair.json)
uses the existing sheet-pair contract. Earlier builds rejected its
outer loop as leaving the support.

1. **Draw on a continuous surface.** [Enter four points](NATIVE_WORKBENCH.md#draw-a-spiral)
   or supply rational edges in `Bound`. Keep an unwrapped coordinate
   on the closed axis. [Compare each loop](../../cad/brep/sector_cover.mbt)
   against every integer translation whose range overlaps it. Reject
   contact with a copy, crossing or nested openings and holes between
   coils. The named window in the [kernel test](../../cad/brep/spiral_sector_wbtest.mbt)
   is stored several periods away from the turn it cuts.
2. **Split and select.** Clip the strip into regular half turns for
   tracing. Shift artificial boundaries off generators contained in
   the cutting plane. Keep the ranks of repeated intervals along the
   authored edges in the selection key. At Z = 4 mm either half can
   be cut again at its own midpoint. With the starting coordinate moved
   from −0.125 to 0.125, Y = 0 divides the strip into five pieces of
   area 4π, 8π, 8π, 8π and 4π mm². The middle three join to 24π mm².
3. **Check the measure independently.** Two rails a quarter period apart
   on this rational circle differ in angle by π/2 at every height.
   Radius 10 mm and axial extent 6.4 mm give 32π mm², including when
   the weighted rails reverse direction. Swapping U and V preserves
   area. Two supplied helical traces between the natural rims of
   the full sleeve enclose complementary areas of 40π and 120π mm².
4. **Revise and deliver.** The [workbench test](../../cmd/workbench/sector_editor_wbtest.mbt)
   removes the outline, recreates it, doubles the width, undoes and
   redoes the edit, then reopens the pair and thickens it. A 0.25 mm
   outward skin multiplies the area by 0.25 + 0.25²/20 for volume.
   The [native package check](../../scripts/verify_native.mbtx) reloads
   each selected half independently and compares its area with 16π.

**Change the cutter.** For 16 starts and six advances (−3, −1, 0.75,
1, 2, 4), all 192 pieces from horizontal cuts agreed with 16π
to within 3.1 × 10⁻⁹ mm² per half. A start at a quadrant can put
a clip boundary within a few ulps of a knot. Bound the directions
on a slightly wider interval in that case. Keep the original root
box and residual test. The earlier algorithm rejected 25 of 96 pairs.

Now use the bilinear cutter z = 4 + cxy/100 with c = ±0.1 and ±0.2.
Rotation by π about the line y = 0, z = 4 exchanges the halves, so
their areas must remain equal. The earlier tile solver produced 516
cubic spans. The [local parameter solver](#follow-a-section-through-a-reversal)
produces 260 degree-six spans in the four checks. A cubic UV curve
on a bilinear tool lifts to a degree-six spatial curve. For either
representation multiply Bernstein polynomials and divide each
residual coefficient by the corresponding positive coefficient of
W². Bound the radial distance by the largest absolute coefficient
ratio for x² + y² − 100 divided by 10. Use z − 4 − cxy/100 for height.
The current bounds are below 8.51 × 10⁻⁸ and 1.16 × 10⁻¹⁵ mm.
Displacing a single Z pole by 0.0001 mm at c = −0.2 failed the
unchanged 0.000001 mm vertical limit.

**Check after exchange.** Thicken at 0.001 mm fit. Export each STEP,
read and rewrite it with Open CASCADE 7.9.3, then import the rewrite
with MoonMold. Every file contained one valid solid. Use the source
scene and `recover-sheet` to count distinct face pairs.

| Selection | Area (mm²) | Adaptive volume in Open CASCADE (mm³) | Reimport (mm³) | Matched faces |
| --- | ---: | ---: | ---: | ---: |
| Both halves with `port` | 99.408173 | 25.156974 | 25.156974 | 32/32 |
| Three axial pieces | 75.398224 | 19.080860 | 19.080860 | 22/22 |
| Weighted reversing rails | 100.530965 | 25.441146 | 25.441146 | 26/26 |
| A1 on the c = 0.2 saddle | 50.265482 | 12.720573 | 12.720573 | 15/15 |

The STEP and import columns measure the same fitted boundary. Against
the ideal cylinder formula the largest volume difference is 0.005755 mm³
on the weighted part, within the 0.05 mm³ test allowance.

A normal offset can add knots after chart selection. On the axial
part a microscopic interval at a new knot lost its tangent after the
external rewrite. Use the existing station at a coincident artificial
cut. Repeating the rewrite then preserved all 22 faces. Restoring
`port` against its rewritten file and original scene returned
100.530965 mm² and a valid 26-face solid of 25.441146 mm³.

**Scope.** These are simple projected outlines on a support closed
in one direction. Supplied helical traces test region construction.
Automatic discovery of arbitrary winding intersections between two
freeform supports, singular sets and general patch overlap remain open.
See [contact classification](#distinguish-contact-from-a-cut).

### Find winding cuts from the rails

**Design question.** A sleeve and the two rails that define a cutter
should determine the strip. Asking for a third drawing of the cut
makes the designer maintain the same relationship twice. In the
[reference pair](../../fixtures/kernel/twisted-rule.sheet-pair.json)
there are no supplied intersections. The previous chart solver
reported `Unresolved transverse spline chart`.

1. **Construct.** Use a translated, closed rational profile and a ruled
   sheet. The workbench constructs a special case from a radius, height,
   overhang and signed turn count. The two cubic rails have rational
   quarter circles in plan and linear rise in each quadrant's parameter.
   Their pitch varies slightly with angle. Save the original typed
   surfaces and region choices in the existing sheet-pair format.
2. **Find sections.** For generator D, profile C(u) and rails A(s), B(s),
   solve det(A−C, B−C, D) = 0. Clear positive denominators. Partition
   each rail span at zeros of the determinant for each profile control.
   Zero or one sign change in the profile Bernstein coefficients
   excludes or isolates a root on the open interval. Solve for both
   transverse parameters, accounting for unequal rail weights. Differentiate
   the same relation at both endpoints. Refine the resulting cubic Hermite
   UV paths until the rational difference hull bounds the
   spatial discrepancy over the entire interval at 10⁻⁷ mm.
3. **Cut both sheets.** Join only with agreement in both parameter
   domains. Carry the integer phase and clip both curves at the same
   stations. Integrate folded ruled faces using their known UV wires.
   A cut that stops inside a sheet can leave a mark without splitting it.
4. **Revise.** Set both radii to 8 mm. Check the retained area falls
   from 80π to 64π mm². Undo and redo. Move a rail pole independently.
   Restore the dimensional form only if regeneration reproduces both
   original recipes exactly. Repeat with a sheared elliptical cylinder,
   swapped arguments, reverse turns and unequal weights. Compare the
   spatial edge to both surface evaluations at 38 stations per seam.
5. **Deliver.** Reopen a selection, thicken, measure, exchange STEP and
   check the rewritten file against the saved design. Keep the model
   editable independently of its exchange file.

**Independent area check.** Each horizontal section of the default
sleeve has two opposite cut points. Each half therefore has area
π × 10 × 8 mm². Each cutter quadrant rises 1 mm. With normalized
quadrant parameter t and angular speed
ω = √2 / (1 − (2 − √2)t(1 − t)), its area density in physical radius r
is √(1 + (ωr)²). The package check integrates in radius analytically
and applies Simpson's rule over t. The centre spans −10 to 10 mm
and the outer pieces each span 4 mm.

**Exchange measurements.** Keep one strip and fit a 0.25 mm outward
skin at 0.001 mm tolerance. Read, rewrite and measure with Open
CASCADE 7.9.3, then import the rewrite in MoonMold. Each reader
found one solid. Face counts compare distinct source and STEP faces.

| Input in mm | Open CASCADE adaptive volume (mm³) | Reimport (mm³) | Faces matched |
| --- | ---: | ---: | ---: |
| A1, R10 H8, two turns | 63.602865 | 63.602865 | 26/26 |
| A2, R8 H12, −3 turns | 76.562341 | 76.562341 | 34/34 |
| Same solid after moving the first rail's middle pole up 0.04 | 76.512825 | 76.512825 | 34/34 |
| A1, R10 H8, two turns through a window | 63.389736 | 63.389736 | 30/30 |

For the first two, the ideal half-annulus volume is
πH(Rd + d²/2) at thickness d. Errors on the fitted solids are
below 0.015 mm³. For the edited part the two readers compare the
same STEP boundary. The half-annulus formula no longer applies.

**Window check.** At (0.25, 0.5) in A, a 0.06 × 0.06 rectangular opening
cuts the later turn. The three remaining intersection arcs separate A
into two strips of 250.485318 mm² each. Only one of those arcs
separates B. The others end inside B and remain imprints. Filling the
opening restores two complete cuts.

**Independent trace check.** The review archive includes a standalone
MoonBit de Boor evaluator. It compares 1,025 points on each spatial
edge to both UV lifts. Across 19 inputs, 39,975 comparisons per
support, maximum errors were 8.60 × 10⁻⁸ mm on A and 5.73 × 10⁻¹⁴ mm
on B, rounded up. This is a sampled check alongside the interval test.

The asymmetric stress case translates four cubic Bézier quadrants
by (2, 0, 8) mm, uses nonuniform knots and scales one rail's weights
by 1.2. Direct integration of |C′ × D| gives 437.918057 mm²,
equal to the sum of the two strips to six decimals. Each UV trace
has 1,885 poles. The original implementation took 87.48 s while
other tests ran. See the [repeat measurement](#vary-the-two-rims)
after indexing the trims.

### Vary the two rims

**Starting case.** Change the upper endpoint radius from 10 to 6 mm in
the [two-turn sleeve](../../fixtures/kernel/tapered-cut.sheet-pair.json).
The earlier solver reported `Unresolved spline cell or tangency`.
The design still has two transverse cuts. Keep the two source surfaces
and their selection keys editable.

1. **Locate each cut.** Use a pair of closed rational curves P(u), Q(u)
   on a shared basis. On each pair of spans solve
   det(A−P, B−P, Q−P) = 0. After clearing weights, combine the lower
   and upper Bernstein controls of degree p into degree 2p. For a
   pure translation with matching weights, keep the degree p equation.
   Partition at coefficient zeros, isolate a single crossing, and
   differentiate the intersection using the local direction Q−P.
   Convert both physical fractions and derivatives back to UV. Apply
   the same full-span 10⁻⁷ mm check as for the cylinder.
2. **Check dense trims.** Split at coordinate extrema and build a
   temporary tree of UV bounds in wire order. Shift query boxes for
   other turns. Include endpoints and tolerance-sized gaps. Only skip
   adjacent rational spans when their control hulls prove separation.
   Check surviving pairs with the original curve tests.
3. **Measure.** At fixed rail station, write a ruling as P + f(Q−P).
   Terms from the derivative of f along the rail drop out of the
   cross product. Integrate the norm of the linear normal vector
   analytically in physical fraction f and retain adaptive quadrature
   along the trim. Changing the top profile weight from 1 to 1.6
   moves the parameter at mid-height from 0.5 to 1/2.6 while preserving
   the area. Each strip has area π(R+r)√(H²+(R−r)²)/2, or
   224.794071 mm². The three blade regions still sum to the original
   cutter area.
4. **Edit and exchange.** Measure overhang from the wider rim.
   Reverse both the taper and the winding, retain one strip, undo,
   redo and reopen the pair. An independent rail edit must disable
   regeneration until undone. Check the exported skin with a second
   STEP reader and match the faces after rewriting it.

**Measurements.** On the asymmetric input above, the packaged CLI at
`16d8998` took 62.36 s. The new package took 1.33 s while compiling
tests and 1.05, 1.10 and 1.03 s in three repeats. These local timings
include reading the input and writing the complete division. All
three repeats produced the same bytes. Against the earlier version
the JSON structure and region keys agreed, with maximum absolute
numeric change 2.73 × 10⁻¹². Across the 22 earlier sheet-pair fixtures,
18 reports matched byte for byte. Only areas changed on the other
four, by less than 5 × 10⁻¹³ mm².

The review data covers 11 inputs including a rotated asymmetric top,
different scales on the two axes and three nonuniform weight laws.
Independent de Boor evaluation at 22,550 stations per support gave
maximum discrepancies below 9.10 × 10⁻⁸ mm on the sleeve and
3.15 × 10⁻¹⁴ mm on the cutter. Against a separate 512 × 512 Simpson
integration per cubic span, or the analytic frustum area, the largest
partition sum discrepancy was below 1.1 × 10⁻⁸ mm².

A packaged workbench run retained A1 through 32 edits. With base
radius 10 and height 8 mm, it combined each upper radius in
{4, 6, 10, 12} mm with one to four turns in each direction. The
largest error against the half-frustum formula was below
1.8 × 10⁻¹² mm². A zero upper radius left the pair unchanged.

For the 10 to 6 mm sleeve and its 6 to 10 mm reverse winding, keep
A1 and fit a 0.25 mm outer skin at 0.001 mm tolerance. Open CASCADE
7.9.3 measured 56.974411 mm³ in each valid solid. After rewriting
and reimporting, the volumes agreed to six decimals and 26/26 faces
matched in each case. The ideal normal sweep gives
area × d × (1 + dH/((R+r)√(H²+(R−r)²))) = 56.983916 mm³.
The measured difference of 0.009505 mm³ includes the fitted offset.

**Ruled solver boundary.** Before clipping, each supported branch
traverses the full rail parameter. Both sheets need a single linear
span across their respective rails. For curved sections see
[Bend both surfaces](#bend-both-surfaces).
Ambiguous roots, parallel rulings, unresolved joins and failed
residual checks defer to the chart solver. Arbitrary double curvature,
branch birth inside a span, tangency and coincident patches remain
outside this construction.

### Bend both surfaces

**Starting case.** On `73eb9bf` a [barrel](../../fixtures/kernel/barrel.sheet-pair.json)
cut with the same two rails failed with `Unresolved transverse spline chart`.
Changing one control radius had removed the linear ruling. The user
should still be able to retain a strip and edit either surface.

1. **Construct.** Set the sleeve radius to
   R(t) = (1−t)R₀ + tR₁ + 4bt(1−t). Bulge b is the displacement at
   half height. Evaluate the interior extremum as well as both end
   radii before adding the overhang. A signed bow bends each cross
   section of the cutter by a second quadratic. Both inputs remain
   ordinary `Turn`, `Rule` or `Net` recipes. Reconstruct controls only
   when regeneration reproduces the original geometry exactly.
2. **Isolate.** Retain the direct determinant solver for two ruled
   sheets. For rational tensor spans, consider A(u,v) = B(s,r).
   Reject disjoint control hulls. Bound directions of Aᵤ, Aᵥ and Bᵣ
   by weighted control differences. A strict common determinant
   sign for all triples excludes two solutions at a fixed s by
   integrating each derivative along a coordinate segment. It also
   excludes a closed component inside that cell. Subdivide when
   the cones are too wide to decide.
3. **Trace.** Find all intersections of a boundary curve with the
   opposite patch on the eight faces of the parameter box. A missed
   Newton iteration requires subdivision. Use the implicit derivative
   to distinguish entries, exits and corners. Join with agreement in
   both parameter domains. A branch may begin or end partway along
   the cutter at a physical rim. Rescale its full interval before
   clipping. Retain the true turn count across a periodic seam.
4. **Bound and measure.** Substitute the two cubic UV paths into their
   rational tensor cells. Bisect until the difference control hull
   bounds the entire span at 10⁻⁷ mm. Integrate folded sheets from
   the known UV wires. Split the inner and outer quadrature at
   support knots. Keep the closed-form integral for linear rulings.
5. **Deliver.** Retain A1, reopen the pair, reverse the motion and
   vary both radii, bulge and bow. Check undo and redo against the
   saved source. Thicken the original selections by 0.25 mm at a
   fit tolerance of 0.001 mm. Compare the import to an independent
   STEP rewrite and the ideal normal sweep.

**Independent checks.** With both rim radii 10 mm, height 8 mm and
bulge 2 mm, let x = 2t−1. The profile is r = 12−2x² and z = 4+4x.
A straight cutter leaves two strips, each with area
2π(21√2 + 25 asinh(1)) = 325.046923 mm². With bow d the cutter
section in its rotating frame is (Lq, d(1−q²)), where L is the rail
radius and −1 ≤ q ≤ 1. Solve its squared distance to the axis for r².
The two angles are π ± 2 asin(|d|(1−q²)/r). Independently integrate
each angle times r along the profile.

| Profile and cutter | Smaller area (mm²) | Larger area (mm²) |
| --- | ---: | ---: |
| Barrel, straight | 325.046923 | 325.046923 |
| Waist, straight | 251.897055 | 251.897055 |
| Barrel, bow 0.5 | 321.828636 | 328.265210 |
| Radii 9 to 7, height 12, overhang 3, bulge −1.5, bow −0.55, −1 turn | 270.242646 | 288.395087 |

The eight strip areas agreed with that calculation within
3.83 × 10⁻⁷ mm². For the barrel, the ideal outward sweep on A1
measures 83.836546 mm³ with a straight cutter and 84.665161 mm³ with
bow 0.5. The actual fitted skins measured 83.816941 and 84.645377
mm³ in Open CASCADE 7.9.3. Each was a valid solid. After rewriting,
MoonMold matched 26/26 faces on each solid, and the reimported
volumes agreed with the external reader to six decimals.

The independent review covers 20 runs including repeated saved
inputs, partial crossings, nonuniform weights, a rotated and
translated pair, knot insertion on both surfaces and an asymmetric
cutter with varying cross-section heights. At 41,000 stations the maximum
edge discrepancies were below 9.28 × 10⁻⁸ mm on A and
5 × 10⁻¹⁴ mm on B. Independent integration of each complete surface
agreed with the partition sums within 2.65 × 10⁻¹⁰ mm². All 23
earlier sheet-pair fixtures gave byte-identical CLI reports.

**Change only the number of turns.** Use radii 10.1 and 8.75, height
16.5, bulge 1.325, overhang 2.55 and bow −0.35 mm. The maximum
radius is 10.1 + 3.95² / (16 × 1.325) mm. Winding changes the phase
at each height, leaving the angular widths unchanged. For one through
four turns in both directions, all sixteen strip areas agreed with
539.704212923 and 549.286848771 mm² to within 8.52 × 10⁻⁷ mm².
Reversing direction alone changed each area by less than 4 × 10⁻¹² mm².
The additional eight runs checked 16,400 positions on the two seams.

**Remaining boundary.** This path needs one periodic support and an
open tool, a regular graph over the chosen tool coordinate in each
accepted cell, and isolated transverse boundary roots. A tangency
to a split plane, singular station, contact patch or unresolved
join returns control to the general chart solver. Do not infer
support for arbitrary closed interior components or two periodic
surfaces from these tests.

### Follow a section through a reversal

**Starting point.** On `b4c9c23` the [window](../../fixtures/kernel/window.sheet-pair.json)
and [short tool](../../fixtures/kernel/return.sheet-pair.json) failed with
`Open interior spline section`. The [cross pipe](../../fixtures/kernel/pipe.sheet-pair.json)
failed with `Unresolved spline cell or tangency`. The window remains
a regular intersection where it turns back. A change of parameter
should leave both the region and its physical edge intact.

1. **Choose a local coordinate.** Keep the efficient ruled and
   fixed-station paths for the cases they resolve. On both periodic
   supports or a failed fixed-station solve, consider all four
   three-column minors of the intersection Jacobian. In a
   [pair of tensor cells](../../cad/brep/patch_trace.mbt), a strict
   determinant sign over the other three derivative cones lets one
   parameter advance. Exchange the patches or transpose a patch
   locally. Map every endpoint, interior pole and corner back to its
   two original parameter domains.
2. **Find the curve without an exterior seed.** Exclude disjoint
   hulls. When no coordinate is certified, subdivide the direction
   with the largest physical span. Check the proposed interface
   against the opposite patch first. At a tangent midpoint try the
   two trisection stations. Unresolved cells fail this method. Each
   accepted graph must meet the cell boundary, even when its whole
   connected component lies inside both input sheets.
3. **Join in both domains.** [Pair interval ends](../../cad/brep/patch_join.mbt)
   by agreement in all four parameters to 10⁻¹⁰. Account for whole
   turns on each closed support independently. Walk open chains from
   physical rims, then walk the remaining cycles. Split each cycle
   into two edges. Use the summed lengths of the two parameter chords
   to advance one shared knot sequence. Neither UV coordinate needs
   to advance monotonically. After clipping, substitute the joined
   cubics into both original tensor cells and check the full rational
   difference bound at 10⁻⁷ mm.
4. **Keep the correct material.** Distinguish an imprint from a
   separating wire on each side. For a hole on a winding band, move
   a containment probe off the artificial meridian. Reopen a selected
   region from its original sheet pair and thicken the window.
5. **Check independently.** Run the [kernel tests](../../cad/brep/patch_join_wbtest.mbt)
   and [package checks](../../scripts/verify_native.mbtx). The latter
   integrate the physical widths using the formulas below. Check the
   number and area of every region on both sides, including repeated
   areas and imprints.

#### Independent dimensions

In a frame rotated so its X axis is (0.8, 0.6, 0), the sleeve has
radius 10 and height 8 mm. The tool is x = 9.5 + h²/8, h = z − 4.
The intersection has y = ±√(100 − x²), |h| ≤ 2. Integrate the width
20 acos(x/10) over height on the sleeve. On the tool multiply the
distance between Y limits by √(1 + h²/16). For the short tool use
the interval [0.7, √(100 − x²)] only while nonempty. On the sleeve
the two endpoints are interior, so the trace leaves its area intact.

For the second pipe of radius 2 mm along X, y = 2 sin(t).
The vertical chord on the first pipe has length 4 cos(t) in one
quadrant. Its surface element adds the factor 10 / √(100 − y²)
to dy. The material between the two cuts on the second pipe spans
2√(100 − y²) axially. Integrate against 2 dt around the full turn.

| Input | Components of the intersection | Areas on A (mm²) | Areas on B (mm²) |
| --- | --- | --- | --- |
| Window | One closed loop | 19.931858, 482.722967 | 20.280989, 53.177799 |
| Short tool | One open arc | 502.654825 | 7.253592, 23.048158 |
| Cross pipe | Two closed loops | 12.630165 twice, 477.394494 | 51.531705 twice, 248.794967 |

These numbers come from the independent integrals. The package
checks each reported region to 0.000002 mm².

#### Rebuild and exchange

Move the window tool 0.2 mm outward along its radial axis. The
selected 19.931858 mm² window shrinks to 11.943986 mm². Reopen
the pair and move it back by 0.1 mm to get 15.935381 mm².
A full millimetre outward from the original removes the crossing
and the workbench refuses that edit. Shifting the transverse pipe
0.5 mm along Z preserves the two window areas and the middle length.
The [walkthrough](NATIVE_WORKBENCH.md#cut-a-window-or-cross-two-pipes)
starts with the typed inputs. The 24 earlier sheet-pair fixtures
retained byte-identical division reports.

Thicken each selected region by 0.25 mm at a 0.001 mm fit. Open
CASCADE 7.9.3 read one valid solid before and after each STEP
rewrite. Both its adaptive measurement and MoonMold's reimport
agree on the following fitted volumes. Match the rewritten faces
to the source using `recover-sheet`.

| Selection | Volume (mm³) | Matched faces |
| --- | ---: | ---: |
| Window A1 | 5.044694 | 4/4 |
| Short tool B2 | 1.864857 | 4/4 |
| Cross pipe B2 | 66.031465 | 13/13 |

The [noncircular pair](../../fixtures/kernel/variable-pipes.sheet-pair.json)
uses two 9 × 3 rational nets. Both close around one parameter.
Changing the transverse size along the bore makes the two windows
different, 14.727269 and 11.396648 mm². A rigid rotation and translation
changed every area by less than 10⁻¹¹ mm². On `b4c9c23` both versions
failed at the spline section tolerance.

Retain A3 and B2. On B move pole (3, 2) up 0.3 mm. The two
windows change to 14.872612 and 11.532692 mm². This changes only
the middle of three controls spanning a quadrant join. Their
one-sided tangents no longer agree there. A 0.25 mm normal offset
at 0.001 mm fit was refused, with no change to the saved pair.
Apply the same displacement to poles (2, 2) and (4, 2). The two
windows now measure 14.957420 and 11.611682 mm². The same offset
succeeds on B2. Open CASCADE found one valid 12-face solid before
and after the three-pole edit, with fitted volumes of 68.471124
and 69.586639 mm³ respectively.

For 20 inputs and nine saved selections and edits, independently evaluate
each spatial seam and both parameter paths with de Boor's algorithm.
At 83,025 stations the largest discrepancy was below 9.13 × 10⁻⁸ mm.
Independent quadrature on each complete support agreed with the sum
of its regions within 6.62 × 10⁻¹¹ mm². The sampled checks complement
the kernel's bound over each whole joined span.

### Keep the window when a knot touches its edge

On `a3ea8c0`, refining the cutting sheet at the bottom of the
[window](../../fixtures/kernel/window.sheet-pair.json) gave
`Open interior spline section`. Knot insertion leaves the geometry
unchanged. Both saved regions must survive a change of basis.

1. **Reproduce the edit.** Insert U knots 0.25 and 0.75 at heights
   2 and 6 mm. Insert V knots 0.5 ± √9.75/8 at the two width extrema.
   The [5 × 4 control net](../../fixtures/kernel/window-knots.sheet-pair.json)
   has four contacts with internal knot lines. The two surface
   normals remain independent along the entire intersection.
2. **Distinguish a turn from a crossing.** In a local graph, a
   boundary curve can touch the opposite surface. Solve for the two
   tangential coordinates and zero normal velocity. Re-evaluate
   the original curve and patch at the candidate. The position
   residual must be at most 10⁻¹⁴ mm. A failed solve leaves the
   cell for subdivision.
3. **Exclude another root.** In [patch_touch.mbt](../../cad/brep/patch_touch.mbt),
   form the tensor polynomial H = W₁W₂(A − B). Its controls are
   the pairwise pole differences times both weights. A chord joining
   two zeros lies in the kernel of the mean derivative along that
   chord. Project onto the tangent plane and bound all three minors
   of this two-row matrix with Bernstein differences. The patch
   minor must exclude zero. In the resulting cone of possible chord
   directions, require strict one-sided second derivative of the
   normal component of H. Starting from zero value and zero slope
   it cannot return to zero on that chord. The numerical test uses
   floating-point bounds. Retain strict crossing tests for choosing
   new subdivision planes.
4. **Keep one arc.** Differentiate the four-parameter intersection
   twice. Its acceleration points into one cell. Split the arc at
   the turn in that cell and record only the matching point in its
   neighbour. Set the confirmed stationary component of both tangent
   handles to zero. A second boundary may report the same event,
   including at a periodic seam. Check both lifted curves after
   joining with the existing 10⁻⁷ mm limit.
5. **Reopen the saved keys.** The [package check](../../scripts/verify_native.mbtx)
   carries both original selections into the refined pair. Compare
   the two opening areas with width integrals and require no repairs.
   The [boundary test](../../cad/brep/patch_crossing_wbtest.mbt)
   uses x = 2t/(1 + t), z = (x − 1/4)²(x − 3/4). It needs a touch
   at t = 1/7 and a separate crossing at t = 3/5. The [pipe test](../../cad/brep/patch_join_wbtest.mbt)
   places turns on a second sheet's seam and between its meridians.

#### Independent replay

Reparameterize either coordinate by x = mt/(1 + (m − 1)t).
Map each knot x to x/(m − (m − 1)x). For control i of degree p,
multiply its weight by the product of 1 + (m − 1)t over the next
p transformed knots. Apply both factors at each tensor control.
This keeps the Euclidean controls and the physical patch unchanged.
Use U factors 0.5, 1.5, 2 and 3 with V factors 0.5 and 2. Also
exchange the operands and transpose the net on the unweighted and
(2, 2) cases. Translate the original cutter radially by ±0.01 and
±0.2 mm to move the turns off the knots.

Across those 17 cases, independent de Boor evaluation at 34,850
stations found a maximum spatial discrepancy below 8.85 × 10⁻⁸ mm.
Check each opening by integrating its width over height. The
largest difference from the area reported for the opening was
7.35 × 10⁻⁷ mm². Separately, the area of each full support and
the sum of its pieces differed by at most 6.03 × 10⁻¹¹ mm².
All 28 prior sheet pairs retained identical division reports.

#### Follow the straight edge on a weighted wall

Thicken A1 and B1 separately by 0.25 mm with a 0.001 mm fit.
The B1 wall of the weighted window exposed an exchange error.
The two ends of a straight generator had weights 3.33638408844
and 1. Its linear UV segment covered the correct interval at the
wrong speed. The internal reimport and face matching succeeded.
Open CASCADE rejected the solid with a measured 7.79 × 10⁻⁶ mm
gap at an edge tolerance of 10⁻⁷ mm.

For a single degree-one span with endpoint weights a and b, the
fraction of distance travelled at parameter t is bt/((1−t)a+tb).
The inverse uses the same endpoints with the weights exchanged.
In the [STEP writer](../../cad/scene/step_pcurve.mbt), restrict
the span to the directed edge before swapping. Retain the straight
3D line. Check [both directions and subintervals](../../cad/scene/step_sheet_pcurve_wbtest.mbt).
On the same weighted solid the maximum discrepancy sampled at
4,097 stations per edge use fell below 8.77 × 10⁻¹³ mm on export
and 1.12 × 10⁻¹¹ mm after external rewriting.

Open CASCADE read one valid solid before and after rewriting
each of six STEP files. All 24 faces matched their sources.
Volumes below are measured on the reopened fitted offsets.

| Cutter | A1 (mm²) | B1 (mm²) | A1 solid (mm³) | B1 solid (mm³) |
| --- | ---: | ---: | ---: | ---: |
| Four tangent knots | 19.931858 | 20.280990 | 5.04469422 | 5.21276937 |
| Same shape with weights (2, 2) | 19.931858 | 20.280990 | 5.04469417 | 5.21741981 |
| Moved outward by 0.2 mm | 11.943986 | 12.072930 | 3.02134233 | 3.10581164 |

Changing the basis can change the fitted offset. For the original
window the ideal B1 volume is 5.21541762 mm³. In the cutter width
integral replace the arc element g = √(1 + h²/16) by
gd + d²/(8g²) for outward distance d. Both weighted and unweighted
fits differ from the ideal by less than 0.00265 mm³. Check position
separately. For each rewritten solid, evaluate both recovered skins
on a grid of 32 subdivisions per nonempty knot interval. Compare
the second point with the first plus the exact normal times 0.25 mm.
Use the radial unit vector on A and (−0.8, −0.6, h/4)/g on B.
Across 235,526 positions the largest sampled error was 0.000692 mm.
The grid includes the untrimmed portions of the supports. It gives
no maximum-error guarantee between stations.

**Limits.** This handles isolated quadratic turns at knot lines
on otherwise transverse sheet pairs along the winding path.
Higher-order contact, an arc lying on a knot, singular surface
intersections, coincident patches, an ambiguous join or exhausted
subdivision can still require a different intersection method.
Each support in this intersection may close in one parameter.
[Double closure](#close-a-surface-in-both-directions) supports
construction, local openings and exchange. The intersection
algorithm here still tracks only one winding coordinate per sheet.

### Keep a window at fourth-order contact

Change the cutter to x = 9.5 + h⁴/32 with h = z − 4.
Its degree-four radial controls are 17.5, 1.5, 17.5, 1.5 and 17.5
at heights 0, 2, 4, 6 and 8. The width still spans −4 to 4.
The unsplit cutter gives A1 = 22.190919 and B1 = 22.792587 mm².
Inserting V = 0.5 + √9.75/8 used to yield `Open interior spline section`.
The two sheets still cross. Only the contact between the section
and the inserted parameter line has changed the tracing problem.

1. **Identify the contact.** Keep the regular and quadratic paths.
   On an unresolved boundary box, expand the homogeneous difference
   between a surface and an edge in three local parameters. Project
   onto the tangent plane to recover the surface path one coefficient
   at a time. For each candidate order m ≥ 3, solve for a
   zero of the normal coefficient of order m − 1. Check position and
   all lower coefficients before using the first nonzero term.
2. **Separate events.** Substitute the polynomial path back into the
   original difference. Keep the entire residual above order m.
   Bound the two surface derivative columns and the residual divided
   by the mth power of the increment over the candidate box and path.
   Require strict diagonal dominance after scaling each column in a
   local basis. This is a floating-point test with explicit residual
   tolerances. A nearby separate crossing must survive. The saddle
   tests move the contact to t = 1/3 by changing the rational weights.
3. **Route and fit.** Use the sign of the leading term and the chart
   direction. Odd order switches sides. Even order gives two arms
   inside one cell and a point on its neighbour. A cubic Hermite fit
   to t⁴ overshoots the turn at every scale. Shorten the shared tangent
   in both parameter planes and check the complete lifted spans again
   against 10⁻⁷ mm. Check interior stationary points too.
4. **Rebuild and exchange.** Compare keys and areas before and after
   inserting one or both width knots. Run the serialized
   [quartic window](../../fixtures/kernel/quartic-window.sheet-pair.json)
   in the native verifier. Integrate cylinder arc length and cutter
   width times √(1 + h⁶/64) independently over height. Compare all
   four pieces within 0.000002 mm². Move the cutter, undo, thicken
   the retained patches and check the STEP round trip.

**Packaged checks.** Nine variants cover zero, one and two width
knots, two rational speed changes, reversal, transposition and two
translations. At 18,450 stations the largest sampled error against
either original surface was 9.14 × 10⁻⁸ mm. Independent integration
gave a maximum window area difference of 5.77 × 10⁻⁷ mm².
Translation and positive reparameterization kept both selections.
Reversing one parameter or swapping U and V changes the orientation
of the cutter. The A1 key then needs repair. B1 still resolves.

On the original, outward-shifted and reweighted pairs, thicken each
small region by 0.25 mm with a 0.001 mm fit tolerance. Open CASCADE
read and rewrote all six solids. Each had four faces, twelve directed
edge uses and both parameter curves per edge. All four face mappings
survived every rewrite. Across 2,205,862 sampled skin points the
largest difference from the ideal normal offset was 0.000531 mm
rounded up. This measures the approximation separately from exchange.

### Derive the contact order from the patches

For x = 9.5 + (h/2)^m / 2, a width knot at V = 0.5 + √9.75/8
meets the window at order m. The [degree-ten case](../../fixtures/kernel/degree-ten-window.sheet-pair.json)
used to lose the entire window. Its regions should still measure
23.965434 mm² and 25.229910 mm² after refinement.

1. **Determine the search range.** A straight edge against a
   biquartic can have order 16. For example the Y equation can
   force 2v − 1 = (2u − 1)⁴ / 2 while the height is (2v − 1)⁴.
   On a regular patch of bidegree (p, q), two generic plane
   sections have bidegree (p, q) and meet in at most 2pq isolated
   points. Substituting a degree-r edge into the implicit surface
   gives a search bound of 2pqr for isolated intersections. This
   bound cannot classify a shared component. Extend the series
   by one coefficient per candidate, reusing the products at the
   same seed. Recompute the full residual for isolation.
2. **Keep the parameter contract.** Balance rational endpoint
   weights by a positive fractional linear substitution. Compute
   the edge expansion in twice the parameter increment to account
   for the factors of two in repeated differences. Convert stations
   back before joining. Clamp the edge step before computing both
   UV corrections. Check position in mm separately from homogeneous
   residuals. A gap of 2⁻³⁰ mm above the plane must give no events.
   Moving the same profile below it must give two simple crossings.
3. **Try another direction.** When a regular chart proves too steep
   to fit, discard its provisional arcs and corners together. Try
   another independent parameter or split the patch. Preserve a
   stationary handle only in the coordinates that limited the
   opposite tangent. Recheck both full lifts before accepting.
4. **Rebuild.** Check both region keys after multiplying row i's
   weights by 2ⁱ and by 2⁻ⁱ. Moving B by (0.16, 0.12, 0) mm should
   give areas 17.611149 and 18.003682 mm². Independently integrate
   the arc width and cutter area, including both exterior pieces.
   Follow the saved selection through undo, redo and STEP exchange.

### Fit and reopen the two window patches

1. **Check both supports.** A1 lies on a cylinder. B1 comes from
   a degree-ten cutter whose control points span more than a metre
   for an opening only a few millimetres wide. Both should produce
   a 0.25 mm normal skin at a 0.001 mm fit tolerance. Fit the
   underlying sheets before trimming. Keep the editable source,
   fitted geometry and exchange results separate.
2. **Locate the offset error.** Preserve successful grids. When the
   grid budget runs out, retry directional refinement. An error
   along an edge implicates its varying parameter. If all edges
   pass but an interior sample fails, split both directions. Check
   each new cell on the original 5 × 5 grid and retain the limits
   of 12 rounds and 4,096 grid points per attempt. Failure of a
   curvature or fold check cannot authorize an unchecked skin.
3. **Verify the transfer.** Reweighting row i by 2ⁱ changes the
   spacing of the seam samples. External STEP rewriting rounded
   the near-stationary cubic at the cylinder rim. The old reader
   checked its extrema against 10⁻¹¹ in normalized UV, then applied
   10⁻¹² to the same extrema when lifting. Use the former bound
   consistently for edge matching. Leave modelling trims at 10⁻¹².
   Substitute the supplied poles into the surface without clipping
   and compare the whole lifted curve with the supplied 3D edge.
   Test a rounded rim, an excursion beyond the chart and a wrong
   interior curve whose endpoints agree.
4. **Measure the wall independently of its speed.** On a complete
   single-span ruling, positive weights carry the parameter
   monotonically between two rail points P and Q. Integrate at
   (1 − r)P + rQ using the tangent (1 − r)P′ + rQ′ and the side
   Q − P. Reversing the parameter axes reverses the cross product.
   Keep the original knots along the rails, both Gaussian rules,
   the area check and all ten moment checks. Trimmed faces keep
   their original parameterization. Test known planar flux and
   twisted walls in both directions with relative weight factors
   of 1,024 and 1/1,024.
5. **Reuse boundary parameters.** A lifted rail can have hundreds
   of spans. At each original sewing sample, try the rational edge
   parameter on the support boundary, including a reversed subrange.
   Accept only a match in model space. Retain the general projection
   for internal trims, different speeds and points off the surface.

### Window checks and limits

The degree-ten window closes before and after inserting one or
two width knots, reversing or transposing the cutter, changing its
parameter speed in either direction and translating radially by
±0.2 mm. Across these nine inputs the largest difference from the
integrated opening areas was below 0.0000005 mm². Seven revisions
preserving the orientation retained both saved keys. In the native
workbench, moving the cutter out by 0.2 mm, undoing and redoing
restored each serialized selection. Moving it out by 1 mm removed
the intersection and left the prior state intact.

An independent spline evaluator checked 38,950 stations on 19 pairs,
including orders 6, 8, 12 and 14. The maximum separation from either
support was below 0.000000096 mm. Summing each pair of regions agreed
with integration over the full support within 0.000000019 mm².
These samples do not prove a bound between stations. At a64d979
the rotated order-14 window closed without the additional knot
and the meridian-aligned example closed with it. Combining rotation
and the knot produced an open interior section.

To vary the scale independently, use x = 9.5 + K(h/4)¹⁴ mm,
−4 ≤ h ≤ 4, and rotate the cutter's radial axis to (0.8, 0.6, 0).
Keep the positive width knot. K = 4, 32, 128, 512, 2,048 and
4,096 mm all closed with two seams and two regions per support.
K = 8,192 mm reproduced the failure. These discrete checks do
not establish a cutoff. A second test keeps K = 2ᵐ⁻¹ mm and
inserts a full multiplicity m knot at h = 0. For even m the
interior radial controls then all equal 9.5 mm. Order 10 closed
while 12 and 14 failed. [All three cases now close](#close-a-turn-at-a-knot-corner).

For the original, shifted and double-speed degree-ten windows, Open
CASCADE 7.9.3 read and rewrote the A1 solids. All six checks found
one valid solid, four faces, twelve directed edge uses and no missing
parameter curves. The largest measured gap was below 4.1 × 10⁻¹¹ mm.
All three B1 files parsed but transferred zero solids. The cubic
parameter curves on a (10, 3) support produce degree 39 edges and
(39, 1) walls. This reader reports a maximum degree of 25 for both
curves and surfaces.

MoonMold recovered all four source faces on each rewritten A1 and
each original B1. On 447,462 pairs of stations from the six reopened
supports the maximum distance from the ideal normal displacement
was 0.000799884 mm rounded up. The original plugs measured 6.065599
and 6.687148 mm³. After the 0.2 mm move the volumes were 4.455036
and 4.737488 mm³. Reweighting changes the sample distribution used
to fit the offset. B1 then measured 6.686951 mm³. Check fit error
against the normal law separately from replay of the fitted solid.

The reweighted B1 **build** took 158.51 seconds with Euclidean
ruling integration and 28.55 seconds after also checking the known
boundary parameters. The STEP exports matched byte for byte.
These are individual wall-clock measurements on the same Mac.
Import originally took 300.82 seconds on this part. The reader
missed the reflected parameter on a reversed boundary rail.
The native volume differed from the exported model by less than
10⁻¹² mm³.

The [degree-limited exchange test](#send-a-high-degree-window-to-a-second-kernel)
covers both the edge and its incident wall. Require a valid
independent transfer, rewrite and four recovered face keys.
Parsing the file alone cannot pass this test.

### Close a turn at a knot corner

1. **Reproduce without changing the surface.** Cut the radius-10
   cylinder with the [rotated degree-fourteen net](../../fixtures/kernel/degree-fourteen-window.sheet-pair.json).
   In local coordinates x = 9.5 + 2ᵐ⁻¹(h/4)ᵐ, h = z − 4,
   −4 ≤ y,h ≤ 4 mm. Split at y = √9.75 and again at h = 0.
   The curve turns on the first line and crosses the second. The
   sheets remain transverse. The old “Open interior spline section”
   came from a fallback after the first trace failed.
2. **Solve the shared station once.** Find the two transverse end
   sections first. At a stationary corner use their known endpoint
   on each incident rail. Hold its parameter fixed and solve the
   tangential coefficients successively up to the degree bound.
   Check the physical gap, all lower residual coefficients and
   isolation on the cell before accepting the turn. Replay events
   in the original traversal order to preserve vertex choice.
   At the steepest turn the controls cancel down to 9.5 mm.
   Subdivision left a 2.79 × 10⁻¹³ mm difference. Include the
   original control box diagonal in the roundoff estimate, retaining
   the 10⁻¹² mm cap. Joining tolerances are unchanged. A separate
   crossing at half span must survive in both directions. A gap of
   2 × 10⁻¹² mm must still fail the contact test.
3. **Edit and measure.** For each of m = 12 and 14 run the unsplit,
   width-only and doubly split pairs, restore both selections,
   change parameter speed in each direction, reverse, transpose
   and move the tool. Each of the 20 reports has two seams and two
   regions per support. Compare keys only for unchanged orientation.
   All 31 earlier fixture reports matched a64d979 byte for byte.

   | Degree | A1 / B1 in mm² | After a radial move of +0.2 mm |
   | --- | --- | --- |
   | 12 | 24.189009 / 25.614232 | 17.927124 / 18.383402 |
   | 14 | 24.352449 / 25.916318 | 18.158123 / 18.672375 |

   Independent integration gave a maximum opening area difference
   below 5.53 × 10⁻⁷ mm². At 41,000 sampled stations an independent
   spline evaluator found a maximum separation below 9.57 × 10⁻⁸ mm.
   The sum of regions differed from the independently integrated
   support area by less than 3.94 × 10⁻⁸ mm². The packaged check
   uses 4,096 Simpson intervals for the large cutter's exterior.
4. **Deliver the selected face.** Thicken the degree-fourteen A1 by
   0.25 mm at 0.001 mm tolerance. Open CASCADE 7.9.3 transferred
   one valid solid before and after rewrite, with four faces, twelve
   directed edge uses and all parameter curves present. The largest
   sampled gap was below 5.41 × 10⁻¹² mm. MoonMold reopened the
   rewritten solid at 6.163554 mm³ and mapped source faces 0,1,2,3
   to 0,3,2,1. Repeat with the height knot and the 0.2 mm move.
   The solid shrinks to 4.593418 mm³ with the same face mapping.
   Both independent reads still give one valid solid and a maximum
   sampled gap below 5.64 × 10⁻¹² mm. Use adaptive volume integration
   for comparison. Fixed quadrature gave only 4.501580 mm³ on this
   curved boundary. Preserve the pair as the editable source.

On the separate double-speed **degree-ten B1** test, STEP can
reverse the control points and reflect the knots while retaining
an increasing edge parameter. Try both r and 1 − r on matching
rails in either direction. Require the same spatial check on each
point and fall back to projection if neither matches. Import of
the identical file took 8.29 seconds, face recovery 9.68 seconds.
The manifest, both skin nets and all four mappings matched the
earlier run exactly. These single timings measure native replay.
The original degree-39 representation exceeds this external reader's
limit. Use the separate copy below when exchanging with that reader.

### Send a high-degree window to a second kernel

The [editable B1 plug](../../fixtures/kernel/degree-ten-plug.scene.json)
has a cubic trim on a (10, 3) patch. Its exact lift has degree
3 × (10 + 3) = 39. On the degree-fourteen tool the same operation
gives 51. A reader capped at 25 can parse both files and still fail
to transfer the body. Keep both the editable recipe and the ordinary
STEP export unchanged.

1. **Make the choice explicit.** From the applied scene choose
   **Compatible STEP · ZIP** or run the [native command](../NATIVE_SCENE.md#degree-limited-sheet-exchange).
   Return the original scene, a separately identified STEP copy and a
   report. Reuse the accepted body in the workbench. Defer reduction to
   download so that moving a point does not build a second solid.
2. **Reduce a complete strip.** For each direction over degree 25,
   express each span in local homogeneous coordinates and interpolate
   a degree-ten candidate. Keep both end poles and their weights.
   Split every row at the same parameter if any weight is invalid or
   the common-basis test fails. Share the resulting knot sequence and
   use the wall rails for the corresponding spatial edges. Verify
   incidence and positive volume before writing.
3. **Check the interior.** Elevate the candidate to the original
   degree on each span. Let (pᵢ,wᵢ) and (qᵢ,zᵢ) be corresponding
   Euclidean points and positive weights. For a candidate point Q,
   the difference multiplied by the original denominator is
   Σ Bᵢ [wᵢ(pᵢ − qᵢ) + (wᵢ − zᵢ)(qᵢ − Q)]. The basis functions Bᵢ
   are nonnegative. With D the candidate control box diagonal, take
   the maximum of ‖pᵢ − qᵢ‖ + D |wᵢ − zᵢ| / wᵢ. This includes all
   rows and the space between them. Require at most 10⁻⁹ mm per
   direction. Add the two estimates when both axes change. The
   calculation uses floating point and excludes upstream normal fit
   error and downstream text conversion.
4. **Keep both representations of each trim.** Invert the original
   spatial edge on its source support before checking the reduced
   edge against the lifted parameter curve. Inverting the reduced
   degree directly loses the integral trim degree. Require a verified
   parameter curve of degree at most 25 on each incident sheet.
   Decline the copy when any correspondence is unresolved.
5. **Check the receiver.** Transfer and rewrite with Open CASCADE
   7.9.3, transfer the rewritten file again, then import and recover
   it against the original scene. Compare a complete tensor strip
   one interval at a time when the transverse bases agree. Still
   require the oriented perimeter and a unique face assignment.

| B1 | Highest spatial degree, original → copy | Reduction estimate in mm | Reopened volume in mm³ |
| --- | --- | ---: | ---: |
| Degree ten | 39 → 10 | 6.94 × 10⁻¹⁰ | 6.6871479354 |
| Moved radially by 0.2 mm | 39 → 10 | 4.85 × 10⁻¹⁰ | 4.7374883215 |
| Double parameter speed | 39 → 10 | 2.58 × 10⁻¹³ | 6.6869511603 |
| Degree fourteen | 51 → 14 | 4.57 × 10⁻¹⁰ | 6.9043177507 |

For all four copies the independent reader found one valid solid,
four faces, twelve directed edge uses and no missing parameter
curves before and after rewrite. The maximum gap at 4,097 stations
per use was below 2.99 × 10⁻¹⁰ mm. All four source faces mapped
uniquely, in the order 0,3,2,1. Volume differed from the original
by less than 4 × 10⁻¹¹ mm³. A separate de Boor evaluator compared
the two ruled walls at a 9 × 9 grid per original span against both
versions. The maximum of 246,726 sampled distances was below
3.82 × 10⁻¹¹ mm. Sampling is separate from the control-net estimate.

The equal-partition comparison reduced recovery of the degree-51
case from 72.28 to 8.86 seconds in individual runs on the same Mac.
It retained the original mapping. The general partition comparison
remains available when the number of spans changes.

**A stale file.** Recover the moved scene against the original
plug's rewritten STEP. The previous run was stopped after 8 min
53 s without a result. Profiling showed it subdividing internal
knots. After direct and grid matching fail, test vertices and
edge midpoints against the other body's bounds in both directions
with a margin of four geometric tolerances. An outlying trim point
ruled out this pairing in 19.22 s on the same Mac. No face map was
written. This check can only reject a match. If it finds no such
point, recovery still checks the subdivided geometry.

The quadratic [window](../../fixtures/kernel/window.sheet-pair.json)
also exposed a construction failure before recovery. A computed
cell crossing landed just before a knot of the trim. Merging the
two events at the earlier value left a fragment of the preceding
polynomial in the next span. Keep the exact knot when the two
events agree within the existing 10⁻¹² parameter tolerance. Rebuild
both the plug and the surrounding wall before and after the
0.2 mm radial edit. Their fitted volumes change from 5.212769 and
13.542275 to 3.105812 and 15.649233 mm³. The test uses the same
selection keys across the edit in the packaged replay.

Two further checks rotated the ordinary and double-speed plugs
about X with cosine 0.8 and sine 0.6, then translated them by
(120, −36, 70) mm. Both retained the four mappings. Each component
of the reopened centroid differed from the transformed value by
less than 6 × 10⁻¹² mm. These are placed single solids.

**Changing both directions.** Build a (26, 27) tensor sheet with
u = i/26, v = j/27, poles (10u, 8v, 1.2(u(1 − u) + v(1 − v)) + 0.4uv)
and weights 1 + 0.08uv. Lift pole (13, 14) by 0.15 mm without moving
any boundary pole. Thicken by 0.25 mm at 0.001 mm tolerance. Each
revision transferred before and after rewrite as one valid solid,
six faces and 24 directed uses, with all parameter curves present.
Volume changed from 20.2727055420 to 20.2778123514 mm³. Each scene
recovered its own six faces. Comparing the revised source with the
earlier file rejected the match. The packaged verifier rebuilds
the revised panel and the original degree-ten plug.

## Execution order

| Release | Phases | Acceptance evidence |
| --- | --- | --- |
| v31 Construction | 1. compatible curves and multi-section interpolation. 2. Gordon networks, guides, G0/G1/G2 matching. 3. spatial spline paths, transport, twist and scale. 4. editable closed lofts and sweeps, workbench and AI. | Grip with changing cross section, guide and spine. Inspect rail and station residuals, derivatives, volume and seam incidence. Change a station, replay and reopen STEP. |
| v32 Thickness | 1. signed normal offset. 2. trim and sew lateral faces. 3. inward and outward shells with selected openings and intersecting offsets. 4. check remaining wall thickness and self-contact. | A 10 × 8 projected ramp rising 7.5 mm has area 100 mm². Normal thickness 2 gives 200 mm³. Preserve the old directional operation at 160 mm³. Repeat on the clipped crown and a curved housing. |
| v33 Composition | 1. general surface contacts, swept walls, folded charts and overlapping trims. 2. variable edge blends and multi-edge transitions. 3. holes, threads, ribs and face replacement, deletion and healing. 4. dependency-aware reorder, suppression and reference repair. | Cut a housing, add ribs, round the new edges, resize and restore. Resolve or explicitly repair every dependent pick. |
| v34 Compiler and validation | 1. expand spatial and constrained sketches, rational curves and linked references. 2. shared IR and local invalidation. 3. configuration tables, variants and batch rebuild. 4. parameter mutations and independent differential checks across accepted and rejected inputs. | Compare cold, warm and reopened bodies by topology, placements, moments, dimensions and provenance. Verify unchanged producers are reused. |
| v35 Exchange | 1. general rational edges and p-curves. 2. periodic seams and imported assembly hierarchy. 3. repair and direct editing. 4. third-party corpus in both directions. | Reopen external AP203/214/242 parts and assemblies. Preserve units, placements and rational geometry. Verify another reader independently. |
| v36 Workshop and motion | 1. connected bends, hems, relief and linked flats. 2. curved members, end trims and joint plates. 3. interacting drives, traces, contact and interference. | Change a cabinet and its frame, unfold, verify clearances throughout travel and compare stock groups and hole positions. |
| v37 Drawings | 1. visibility and hidden lines. 2. associative sections, details and dimensions. 3. BOM, title blocks, tables and vector delivery. | Regenerate a drawing package after a configuration change. Check projected geometry, quantities, dimensions and SVG, DXF and PDF output. |

## Release gates

A capability stays open until it can be created and changed, checked
against independent quantities, replayed and exchanged where applicable.
Use the same typed operations for interactive and AI input. Retain
localized preview, repair and cancellation paths. Keep the model as
authority. Display, simulation and manufacturing candidates remain
derived siblings. Do not silently polygonize or substitute a prior body.
Track numeric limits and unresolved cases beside the evidence. Run the
repository checks and both demos for compiler changes. For workbench
paths, verify the packaged native tools and their script-free forms.

### What can a designer rely on today?

The left column gives a repeatable acceptance case for each release.
The right column gives a specific edit or delivery that can still
fail or require another tool. A passing case applies only to the
stated geometry and operation.

| Passing case | Remaining limit |
| --- | --- |
| v31 · [Locate contacts on two turning sheets](#distinguish-an-isolated-touch-from-a-cut). [Follow both turns](#follow-both-turning-surfaces). [Cut different footprints](#cut-different-natural-footprints). [Compare curved projected rims](#compare-curved-projected-rims). [Cut a rational height field](#cut-a-rational-height-field). [Transfer a cut between curved grids](#transfer-a-cut-between-curved-grids). [Follow a shared arc](#follow-a-shared-arc). [Rebuild a guided part](#v31-construction-record), [follow a partial intersection](#follow-a-partial-intersection), [distinguish contact from a cut](#distinguish-contact-from-a-cut), [reuse a shared sheet](#reuse-a-shared-sheet) and [cut a perforated band twice](#cut-a-perforated-band-twice). [Carry a singular seam between two sheets](#carry-a-singular-seam-between-two-sheets). [Check the roof against its floor](#check-the-roof-against-its-floor). [Cut a variable-width cusp](#cut-a-variable-width-cusp). [Cut an asymmetric cusp](#cut-an-asymmetric-cusp). [Follow a returning branch](#follow-a-returning-branch). [Separate tangent lobes](#separate-tangent-lobes). [Separate branches with equal curvature](#separate-branches-with-equal-curvature). [Keep the region between two contacts](#keep-the-region-between-two-contacts). [Follow a curved ridge](#follow-a-curved-ridge). [Separate arms on a rational ridge](#separate-arms-on-a-rational-ridge). [Follow a third transverse branch](#a-third-transverse-branch). [Join winding rims through multiple crossings](#join-winding-rims-through-multiple-crossings). [Cut a spiral across multiple turns](#cut-a-spiral-across-multiple-turns). [Find winding cuts from the rails](#find-winding-cuts-from-the-rails). [Vary the two rims](#vary-the-two-rims). [Bend both surfaces](#bend-both-surfaces). [Trace returning arcs, closed windows and crossing pipes](#follow-a-section-through-a-reversal). [Keep a selection at four tangent knots](#keep-the-window-when-a-knot-touches-its-edge). [Keep a window at fourth-order contact](#keep-a-window-at-fourth-order-contact). [Derive the contact order from the patches](#derive-the-contact-order-from-the-patches). [Close a turn at a knot corner](#close-a-turn-at-a-knot-corner). [Close both parameters](#close-a-surface-in-both-directions). [Pierce a winding band](#cut-through-both-parameter-seams). [Divide two closed sheets](#divide-a-sheet-with-two-periods). [Keep a cut beside a tangent curve](#separate-mixed-stationary-branches). [Pass the cut through the contact](#follow-a-cut-through-a-tangent-curve). | Resolve contacts beyond the isolated orders tested here and coincident arcs outside a common knot partition, general singular loci, overlap outside the verified chart substitutions and ambiguous multi-branch cuts on doubly closed supports. |
| v32 · [Open both ends](#open-both-ends), change the signed offset, restore the edited solid and [detect contact inside a hollow grip](#first-contact-inside-a-hollow-handle). [Fit and reopen both window patches](#fit-and-reopen-the-two-window-patches). | Isolate all self-contacts on folded, overhanging walls. |
| v33 · [Rebuild a variable corner](#revising-a-rounded-corner-after-a-cut), [round a loop](#roll-a-ball-around-a-spatial-intersection), [an open chain](#round-an-open-chain-to-its-end-faces), [vary the radius](#vary-the-ball-radius) and [stop on a curved wall](#stop-a-round-on-a-curved-wall). [Repair a split round beneath a cut](#repair-a-split-spatial-round). [Replay dependent rounds](#replay-dependent-rounds), [repair two cutters](#repair-rounds-inside-cutters) and [check six STEP solids](#independent-open-round-measurements) with adaptive integration. | Resolve branches, multiple cap seams and distant interference along the path. External fixed integration and dense Boolean partitioning remain unreliable on small rounds. |
| v34 · [Review failures and edit linked sizes](#review-a-whole-size-table). [Bind shared guides](#author-a-size-in-the-native-table), [author a guided loft](#author-a-guided-loft), [constrain a sweep path](#edit-a-path-sweep), [draw a section](#draw-and-revise-a-section), [drive its dimensions](#drive-the-section-and-path-together), [link stations](#solve-linked-sections-together) and [carry multiple passages](#carry-through-passages-between-sections). [Insert a section without refitting](#insert-a-section-without-refitting). [Edit one wall](#change-one-wall-without-refitting-its-neighbours) or [move a blind floor](#stop-a-passage-at-a-planar-floor). [Edit the radius stations](#edit-the-radius-stations). | The table uses existing named producers. Material islands inside holes and splitting or merging passages remain open. |
| v35 · [Recover a repeated curve after a second STEP writer](#recover-a-repeated-curve-after-a-second-step-writer). [Find the original faces through an internal knot](#recovering-a-join-inside-a-face). All 64 comparisons survived a second writer. [Match circular STEP edges to variable rounds and spherical caps](#keep-the-angle-at-a-rounded-corner) across 27 dimensional changes. [Exchange degree-39 and degree-51 window walls as checked copies](#send-a-high-degree-window-to-a-second-kernel). [Move one occurrence of an independently authored periodic part](#move-one-occurrence-of-a-closed-spline-part). [Reopen a one-face ring](#close-a-surface-in-both-directions). | [External exchange](#remaining-exchange-limits) still needs trimmed periodic walls, general cyclic bases, independently authored freeform blends and more assembly encodings. |
| v36 · [Unfold parallel bends and measure first contact](#v36-workshop-and-motion-record) on a prescribed drive. | Unfold a closed hem or solve a linkage with independent inputs. |
| v37 · [Resolve flat points and higher-order cuts](V37.md#flat-points-and-grazing-sections). [Reissue a linked size](V37.md#revision-delivery). [Share a crest and track an oblique cusp](V37.md#one-stroke-along-a-shared-crest). [Follow turning trims and steep outlines](V37.md#turning-trims-and-steep-outlines). [Locate two bore axes and control a sleeve](V37.md#ordered-datums-position-and-runout). [Draw partially shared rims](#draw-partially-shared-rims). [Draw two panels that touch and share a cut](#draw-the-shared-cut-in-an-assembly). [Section a wall after contact](#distinguish-an-isolated-touch-from-a-cut). [Section a closed oval](#follow-both-turning-surfaces). [Section a mixed pair](#cut-different-natural-footprints). [Section a bowed pair](#compare-curved-projected-rims). [Section the transformed pair](#cut-a-rational-height-field). [Draw both end regions](#draw-both-end-regions). [Follow a shared arc](#follow-a-shared-arc). [Follow a higher-order contact](#follow-a-higher-order-contact). [Separate multiple cuts and a pinched strip](#separate-multiple-cuts-and-a-pinched-strip). [Split two crossing cuts](#split-two-crossing-cuts). [Follow a cut through a tangent curve](#follow-a-cut-through-a-tangent-curve). [Separate mixed stationary branches](#separate-mixed-stationary-branches). [Intersect high degree profiles](#intersect-high-degree-profiles). [Reuse geometry across sightlines](#reuse-geometry-across-sightlines). [Section a ring along a seam](#close-a-surface-in-both-directions). [Compare sections before and after piercing a winding band](#cut-the-diagonal-band-at-y--0). [Rebuild after a size change](#a-second-size-change-and-a-deleted-detail), [repair a missing detail](#repair-a-missing-drawing-detail), [cut an inclined section](#cut-an-inclined-section), [check shared cuts and dimension limits](#shared-cuts-and-dimension-limits), [resolve hidden lines through a bore](#visibility-on-trimmed-boundaries), [tilt a ring](#visibility-through-an-inclined-ring), [follow a fold on a weighted surface](#visibility-on-folded-spline-faces), [clip a fold at an opening](#clip-a-fold-at-an-opening), [separate two close silhouettes](#separate-two-close-silhouettes), [section a trimmed solid](#section-a-trimmed-solid), [cut through a floor or saddle](#cut-through-a-floor-or-saddle), [follow a stationary line](#follow-a-stationary-line) and [cut through a cusp](#cut-through-a-cusp). [Carry a singular seam between two sheets](#carry-a-singular-seam-between-two-sheets). [Cut a variable-width cusp](#cut-a-variable-width-cusp). [Cut an asymmetric cusp](#cut-an-asymmetric-cusp). [Follow a returning branch](#follow-a-returning-branch). [Separate tangent lobes](#separate-tangent-lobes). [Separate branches with equal curvature](#separate-branches-with-equal-curvature). [Keep the region between two contacts](#keep-the-region-between-two-contacts). [Follow a curved ridge](#follow-a-curved-ridge). [Separate arms on a rational ridge](#separate-arms-on-a-rational-ridge). [Follow a third transverse branch](#a-third-transverse-branch). [Retain two isolated quartic contacts](#isolated-quartic-contacts). [Control form and orientation on an editable face](#geometric-controls-on-freeform-parts). | Recover a [sub-resolution gap](V37.md#independent-coefficient-check) from a rounded height net after discarding the original graphs. |

## Close a surface in both directions

Preserve one editable support. A seam splits the parameter domain
for computation. It removes no material. The same rule drives the
solver, shell construction, STEP reader and drawing checks below.

| Phase | Change | Acceptance |
| --- | --- | --- |
| 1 · Create | [Revolve a closed profile](NATIVE_WORKBENCH.md#revolve-an-editable-ring) with the existing `Sewn` and `Turn` operations. | Create radii 13 and 4 mm, move the last pole and check the first, undo and insert a knot. Keep one input profile. Reject overlapping radii and keep the last valid scene. |
| 2 · Place openings | [Find cuts outside the trim projections](../../cad/brep/closed_sheet.mbt) on each parameter circle. | The [port](../../fixtures/kernel/double-port.scene.json) spans U = 0.95…1.05 and V = 0.94…1.06. Keep one named wire. Check the surface map after exchanging U and V, widening the port to 60% of U and attempting a duplicate at (−1, +1) turns. |
| 3 · Make material | Fit one offset, cut both layers at identical stations and join only real rims. | A solid ring has four faces. Both signs of a 0.5 mm skin have eight faces in two shells. The port joins them into one shell with 12 faces. Restoring it after a second writer gives the same STEP bytes as the sealed outward skin. |
| 4 · Exchange | Check both seam rows with proportional weights and all eight directed half edges of a [one-face solid](../../fixtures/kernel/occt-double.step). | Transpose and reverse the support. Reject damage to either seam or the p-curve. Reopen a scaled solid and a two-instance assembly. Preserve shared part identity and both placements. |
| 5 · Draw | Intersect the boundary on the join and away from it. | Require opposite signs for the two rings in a central section. An axial cut gives two positive disks. Check the same plane after a pole edit. Require zero sampled sections and views. |

### Measurements

For the native solid, 2π²Rr² gives 4105.755431 mm³ and 4π²Rr gives
2052.877715 mm². The skins below use a 0.005 mm fit tolerance. Their
reference volumes come from integrating the delivered surfaces. An
ideal concentric torus gives different volumes.

| Shape | Native volume (mm³) | After Open CASCADE 7.9.3 rewrite and native read (mm³) | Faces |
| --- | ---: | ---: | ---: |
| Solid | 4105.755430853 | 4105.755430854 | 4 |
| Outward | 1089.627702717 | 1089.627702715 | 8 |
| Inward | 962.878031250 | 962.878031251 | 8 |
| Pierced outward | 1073.956000939 | 1073.956000936 | 12 |
| Two openings | 1065.861788637 | 1065.861788635 | 16 |

For the last row duplicate the port, name it `vent` and add (0.5, 0.5)
to each UV pole. Recover the 16 faces after exchange. Restoring only
`vent` reproduces the single-port STEP byte for byte.

Check the area before thickening. The rational quarter-circle angle
at t is atan2(t² + m, (1 − t)² + m), with m = √2 t(1 − t).
Use t = 0.20 and 0.24 for the two half angles α and β. Integrate
4(13 + 4 cos v) over the opening. The outer port removes
16α(13β + 4 sin β) = 29.141247265073 mm². The inner vent covers
the same UV area yet removes only 16α(13β − 4 sin β) =
15.655293563983 mm². Both cuts together leave 2008.081174597530 mm².

The independent inputs use a NURBS conversion of a ring centred at
(23, −12, 8) with unit axis (0, −0.6, 0.8). Scaling world X by 1.5
gives 6158.633146 mm³. In a separate assembly, rotating a second
occurrence a quarter turn about Z and shifting by (65, 14, −4)
puts its centre at (77, 37, 4). All three external inputs and all
five native builds reopened after a second writer. The second kernel
reported valid solids, complete p-curves and sampled edge-to-surface
gaps below 0.00000000001 mm. Sampling does not bound the maximum
between stations. The external kernel is only a test instrument.

Use a boundary section with normal (0, −0.6, 0.8) and offset
13.6 mm on the imported ring. The areas are 289π and −81π mm².
For the new Z-axis ring use Z = 0 and then Z = 2 mm. Expect 208π
and 52π√12 mm² respectively. Y = 0 produces two disks of area
16π each. After moving pole 9 from X = 17 to X = 18 the Z = 0
section grows to 243π mm². The inner loop remains −81π mm².

### Change a closed net without revolving a profile

Open the [raised ring](../../fixtures/kernel/raised-ring.scene.json).
Its 9 × 9 rational net moves each radial section vertically by 3 sin θ,
where θ is the angle around Z. This translates every vertical column
of the solid without changing its height. The volume stays 416π² mm³.
The surface area increases from 2052.877715 to 2066.772294 mm².
The plane X = 0 crosses two disks of radius 4 at (0, 13, 3) and
(0, −13, −3). The boundary drawing reports 100.530964898 mm²,
within 0.00000002 mm² of 32π.

Select pole (3, 3) using one-based indices. Change Z from 7 to 8 mm
and the weight from 1 to 1.25. The other poles keep their coordinates
and weights. The result measures 4154.732263 mm³ both natively and
by independent Gauss–Kronrod integration of the STEP file. Rebuilding
the saved scene reproduced the STEP bytes. Undo restored the input.

Using this original net in place of the port's `Turn` also yields
one solid with 12 faces. All 12 matched after a second writer.
Volume before and after the rewrite was 1081.898965631 and
1081.898965629 mm³ respectively.

### Replay the port

From the checkout with the packaged programs on PATH, use fresh
output names. The source remains necessary for feature recovery.

```sh
moonmold-native-cad import-step fixtures/kernel/occt-double.step ring
moonmold build fixtures/kernel/double-port.scene.json open-ring
moonmold-native-cad restore-sheet fixtures/kernel/double-port.scene.json open-ring/model.step port restored.scene.json
moonmold build restored.scene.json sealed-ring
```

## Cut through both parameter seams

An opening can leave no clear meridian on a closed skin. Rotating
the chart seam will never solve this for a winding band. Keep the
authored UV curves and their names, even when the displayed result
requires several disconnected regions in the same chart.

1. **Decide what is inside.** Compare a disk with its translated
   copies in both directions. For a band, require a common primitive
   displacement (p, q). Choose integers a and b with ap + bq = 1.
   The coordinates (au + bv, −qu + pv) turn this displacement into
   (1, 0) and preserve area and orientation. Build the two rims there
   and transform the poles back. Reject a doubled winding, a transverse
   overlap and a hole that crosses a rim. A hole may cross the segment
   used to close the planar containment walk.
2. **Cut once.** Keep the previous layout where both pairs of cuts
   are clear. Otherwise choose U first and exclude the actual crossing
   heights when placing the V cuts. Split the rational curves in the
   original plane. Map each piece into its half-period window, classify
   a corner and walk the perimeter to close the retained regions.
   Test every edge against the parent and repeat with U and V swapped.
3. **Build and edit.** Align the original and fitted grids before
   lifting the clipped edges. Use the same exact knot for a half-turn
   cut within rounding error of a new offset knot. Sew matching chart
   edges and build walls only on named rims. Exchange a 0.5 mm skin
   with a 0.005 mm offset tolerance, recover its faces from a second
   writer and remove the named opening from the source recipe.
4. **Check the result.** Use complementary areas on the exact support,
   solid topology after exchange and a second build after restoration.
   Check the section and projected visibility separately.

### Reproduce the two cuts

Use fresh output paths with the extracted native programs on PATH.

```sh
moonmold build fixtures/kernel/diagonal-belt.scene.json pierced
moonmold-native-cad restore-sheet fixtures/kernel/diagonal-belt.scene.json pierced/model.step port filled.scene.json
moonmold build filled.scene.json filled
moonmold build fixtures/kernel/spiral-port.scene.json slotted
moonmold-native-cad restore-sheet fixtures/kernel/spiral-port.scene.json slotted/model.step slot whole.scene.json
moonmold build whole.scene.json whole
```

The support has major radius 13 mm and minor radius 4 mm. Its area
is 208π² mm². The spiral covers 1.5 turns in U and 1.1 in V. Its
complement occupies six connected regions, the slotted sheet eight.
Their areas sum to the analytic area within 10⁻⁸ mm². The same check
holds for paired bands with (0, 1), (1, 1), (2, 1) and (3, −2).

| Recipe | Area (mm²) | Solid faces | Edges | Volume (mm³) |
| --- | ---: | ---: | ---: | ---: |
| Diagonal band | 513.219429 | 24 | 52 | 272.406926 |
| Same band with port | 484.078182 | 28 | 64 | 256.735224 |
| Two turns by one | 513.219429 | 32 | 68 | 272.406926 |
| Complement of two turns by one | 1539.658287 | 32 | 68 | 817.220777 |
| Spiral opening | 1896.061185 | 30 | 68 | 1006.316190 |
| Spiral island | 156.816530 | 26 | 52 | 83.311512 |
| Staggered openings | 1850.419434 | 20 | 56 | 982.488971 |
| Pierced diagonal on the raised control net | 486.496596 | 28 | 64 | 258.786464 |

The last row substitutes the support of
[the raised ring](../../fixtures/kernel/raised-ring.scene.json) for
the full turn, keeping the same UV curves. Open CASCADE 7.9.3 accepted
each solid before and after rewriting the STEP. MoonMold recovered all
220 faces in the eight rewritten files one to one. All 984 directed
uses of edges had surface curves after rewriting. The largest gap
observed at 4097 stations per use was below 2.2 × 10⁻¹¹ mm. Sampling
does not bound the error between stations.
Restoring each named opening from its rewritten file and original
recipe reproduced the corresponding unpierced STEP byte for byte.
As a negative control, interchange the rewritten files for the
pierced turn and the raised net. Each has 28 faces and 64 edges.
Restoration rejected both mismatches without writing a scene.
The volumes measure the fitted skins. Area conservation is tested on
the original rational surface.

### Cut the diagonal band at Y = 0

The ideal section has two quarter annuli of radii 4 and 4.5 mm.
The port takes out the central portion of one. A quarter-circle
parameter of 0.24 subtends β = 2 atan(0.24 / (0.76√2 + 0.24)).
The two ideal areas are 4.25π/2 and 4.25(π/2 − β) mm². The measured
section changes from two loops and 6.672948 mm² to three loops and
5.138336 mm². The removed area differs from 4.25β by less than
0.000057 mm². Both drawings use boundary sections and boundary
visibility in all four views. The check in
[`verify_native.mbtx`](../../scripts/verify_native.mbtx) requires three
loops and limits the pierced area's deviation from ideal to 0.005 mm².

An outline of the aligned sheet can be an exact conic in a cubic
basis. Recover the middle homogeneous control from both ends and
check agreement before using the quadratic implicit equation. Test
the tangency to a reversed degree-six trim and three close transverse
crossings of actual cubics separately.

In the packaged workbench, open the pierced band. The twelve
numbered paths on its port include adjacent rims whose endpoints
almost coincide in projection. Keep the two edges selectable by
their own indices. Check the layout at 390 and 1440 pixels and
compare the exported STEP with the command-line build.

## Divide a sheet with two periods

**Design goal.** Move a cutting surface, keep the intended material
on either parent and deliver a solid. The two inputs and the selected
region keys remain the editable model. The UV drawing, projected fill
and exchange copy can all be regenerated.

### Implementation and acceptance plan

1. **Trace on both supports.** Carry the origins of the two half-period
   windows in each direction. Join patch endpoints only when both UV
   images agree modulo their respective periods. Translate the tangent
   handles with the endpoints. Check both lifts over every joined span.
   Exercise a plane, a [saddle cutting a raised control net](../../fixtures/kernel/raised-saddle.sheet-pair.json)
   and [two translated rings](../../fixtures/kernel/ring-pair.sheet-pair.json).
2. **Separate regions.** A lifted loop ends an integer pair (p, q)
   away from its start. A single primitive winding opens the handle
   without separating material. For disjoint parallel windings, change
   to an integer basis with transverse coordinate pV − qU and pair
   consecutive opposite rims, including across the last period. Test
   (1, 0), (0, 1), (1, 1), (2, 1) and (3, −2). A disk can also leave
   a punctured exterior with no physical outer rim. Keep the artificial
   diagram links out of solid walls.
3. **Preserve intent.** Select by parent rims, winding, nesting and side.
   A new winding invalidates the old key. Recombining all pieces returns
   the original support and its openings. Check a slot on both seams and
   the [pierced band](../../fixtures/kernel/pierced.sheet-pair.json).
   A plane tangent along a smooth interior knot gets a contact curve
   when the sign of the control rows and the one-sided derivatives
   establish contact along the entire ring.
4. **Edit and replay.** Use the same v2 pair in the native workbench
   and the command line. Show the seam copies in both directions,
   including the end of an imprint. Save, reopen, edit the separation,
   undo, and check both selected areas. Keep the terminal point of
   each linear rim in the editor so that its two turns survive.
5. **Thicken and exchange.** Rebuild a selected band at 0.5 mm thickness
   and 0.005 mm offset tolerance. Check the spatial edge against both
   parameter curves at common times. A curve can cover the right
   interval at the wrong speed. Bound the homogeneous difference on
   each common span before accepting a linear parameterization.
   Check the STEP solid in a second kernel and recover the source faces
   after rewriting.

### Independent checks

For the two rings R = 13 mm and r = 4 mm. At axial separation g the
common plane is z = g/2. The two circles have radii R ± √(r² − g²/4).
Integrating r(R + r cos θ) over the smaller zone gives
2πRr(π − 2 asin(g/(2r))). The whole surface has area 208π² mm².
At g = 4 mm, the two areas on each parent are 684.292572 and
1368.585144 mm². At g = 2 mm, each smaller zone becomes 861.324624 mm².
The packaged check reuses both original keys. The area comparison
allows 0.000002 mm². The two sides have opposite orientations.

Recut the saved 861.324624 mm² zone with a plane through the axis.
Each half has area 430.662312 mm². Using the original choice with
the axial plane in place of the translated ring must request repair.
On a fresh full ring, a plane y = 15 mm instead leaves a disk of
106.361257 mm² and an exterior of 1946.516458 mm². Thicken the
exterior and inspect the aperture from positive Y. Moving the camera
to negative Y leaves the STEP file byte-identical.

The exchange run covered ten solids. Four came from both parents
before and after changing g. The other six were equatorial, axial,
inclined, pierced diagonal, raised saddle and side-window results.
Open CASCADE 7.9.3 reported one valid solid per file before and after
rewriting. All 166 source faces matched uniquely. Sampling 4097
parameters per edge use gave a maximum edge-to-face difference of
5.33 × 10⁻¹¹ mm. The maximum absolute volume difference against
adaptive integration was 9.73 × 10⁻⁷ mm³ or less. These are measured
differences for the exported geometry. The offset fitting tolerance
is a separate 0.005 mm.

For sheet A, intersect the thickened small zone with y = 0. The
nominal section has two annular sectors of total area
(4.5² − 4²)(π − 2 asin(g/8)). Use boundary sections and boundary
visibility in the drawing plan. Both reports had two loops and zero
sampled views or parts. The change in fitted area follows the edit.

| g (mm) | Nominal (mm²) | Fitted section (mm²) | Difference (mm²) |
| ---: | ---: | ---: | ---: |
| 4 | 8.901179 | 8.894089 | −0.007090 |
| 2 | 11.203987 | 11.196043 | −0.007943 |

Keep drawing generation separate from interactive region selection.
The [visibility measurements](#reuse-geometry-across-sightlines)
include the time to produce all three sheets after the edit.

```sh
moon test --target native cad/brep/closed_divide_wbtest.mbt
moonmold-native-cad sheet-divide fixtures/kernel/ring-pair.sheet-pair.json zones.json
moonmold serve 8080 fixtures/kernel/ring-pair.sheet-pair.json
```

**Remaining work.** Resolve general singular and coincident loci and
ambiguous families of parallel cuts. Verify an independently written
trimmed, doubly periodic support represented as a single STEP face.
The current examples exchange separate regions as separate faces.

## Reuse geometry across sightlines

Changing the separation of two closed sheets used to make the
second drawing take several minutes. The section itself has only two
loops. Profiling the native export showed repeated inversions of
the same trim points while classifying hidden lines. The unit of reuse
is a face in one orthographic view. A new model or view starts fresh.

1. **Establish the result.** Select the smaller region of sheet A at
   g = 4 mm, thicken by 0.5 mm, then replay its key at g = 2 mm.
   Save both drawing plans. Run the same plans through the original
   and revised native programs and compare the entire output folders.
2. **Reuse trim coordinates.** Index the UV pullback by oriented wire,
   edge and exact curve parameter. Refine each query independently.
   The same station can participate in opposite crossing decisions
   on either side of a curved hole.
3. **Reuse subdivision.** Share the first three splits and the test for
   at most one hit along the view direction. A face retains at most
   85 cells. Deeper cells expire with the ray. Each ray still has its
   own source exclusions, search budget, depth and trim acceptance.
4. **Reject impossible contacts.** Bound positive-weight control points
   relative to a local origin. Skip a rational span only if its hull
   misses one of the two sightline slabs. Keep knot contacts and test
   all surviving roots against the original geometry.
5. **Reuse extrema.** Projected curves already split at X and Y extrema.
   Bound these monotone pieces by their endpoints in either direction.
   Unrestricted trim intersections still use analytic extrema. Carry
   the unchanged side's bounds through each subdivision.
6. **Check a different surface against a formula.** The ring comparison
   alone missed a pre-existing error in a [stationary crossing](#follow-a-stationary-line).
   For two cubic rims with the same strictly monotone image coordinate,
   use the original weighted height difference before shortening either
   curve. Repeat the independent profile, fold and section checks on
   the unpacked program.

Elapsed seconds for one native macOS arm64 run per input through step 5
include writing the PDF, SVG, DXF and JSON files. System load varied.
These are observations for the two plans, without a timing threshold.

| Cumulative change | g = 4 mm | g = 2 mm |
| --- | ---: | ---: |
| Original `350cbc2` | 64.02 | 281.36 |
| Trim coordinates | 59.25 | 98.84 |
| Shared cells | 23.13 | 41.92 |
| Control hulls | 19.95 | 33.69 |
| Monotone intervals | 15.09 | 23.72 |

All 18 files matched the original bytes at every stage. For the edited
plan, user plus system CPU time fell from 254.01 to 22.90 seconds.
Peak resident memory was about 161 MiB in both runs.

After correcting the stationary crossing, repeat both plans with the
original executable and the final unpacked package. Each run starts a
new process and writes to a fresh folder. Both executables produced
the same 18 files byte for byte. The two loops and the fitted section
areas above were unchanged. Other tests ran concurrently.

| g (mm) | Original elapsed (s) | Final elapsed (s) | Original CPU (s) | Final CPU (s) |
| ---: | ---: | ---: | ---: | ---: |
| 4 | 68.82 | 13.70 | 67.29 | 13.53 |
| 2 | 290.51 | 22.01 | 266.11 | 21.75 |

Run the [native package check](NATIVE_WORKBENCH.md#build-and-verify)
to generate `ring-pair-a0.json` and `edited-a0.json` in the check
directory. The verifier derives both plans from the same selection on
[`ring-pair.sheet-pair.json`](../../fixtures/kernel/ring-pair.sheet-pair.json).
It requires four boundary views, no sampled parts or views and two
positive sectors, each within 0.005 mm² of the nominal area above
divided by two. In plan, the lower rims at z = g/2 must be hidden.
A fitted outer rim at z ≈ 4.5g/8 must be visible.

Also check the two visibility changes on the inner rim of the
offset surface in the assembly view. With r = √(x² + y²) the
nominal torus normal dotted with the unit direction (1, −1, 1)/√3
is `((r − 13)(x − y)/r + z) / (4.5 √3)`. Its magnitude should
be below 0.001 at both changes. The fitted skin gives peak values
of 0.000527 at g = 4 mm and 0.000321 at g = 2 mm, rounded up.
Using the independent outline test for contacts on the same shell
displaced these points and gave magnitudes above 0.08. Both
drawings still passed the original area and plan checks.

```sh
moon test --target native cad/brep/hidden_lines_wbtest.mbt
for name in ring-pair-a0 edited-a0
do
  "$run/package/bin/moonmold-native-cad" drawings "$run/checks/$name.json" "$run/$name"
  diff -qr "$run/checks/$name" "$run/$name"
done
```

The bounds accelerate classification of known contours. Close pairs of
outlines also need a way to locate the changes of visibility.

## Follow a shared arc

Open the [two sheets](../../fixtures/kernel/shared-arc.sheet-pair.json)
and the [drawing](../../fixtures/kernel/shared-arc.drawings.json).
Two cuts meet at x = 3 mm, follow one another for 3.5 mm, then
separate. Which edges separate material? At `afe9a56` the pair
failed with “Unresolved spline cell or tangency”.

Let u = x/10, v = y/8 and a = 0.36 + 0.1u. The height above the
3 mm plane is g(v − a)(v − a − d). Between L and R, d is zero.
Outside that interval d is 0.2 times the squared distance to the
nearest end of the interval, divided by the squared width of the
corresponding outer strip. Thus the two faces touch along an arc
of positive length. The whole central strip has the sign of g
away from the arc.

### Construction and acceptance

1. **Find the cut and the contact.** On each longitudinal knot
   interval, use an interior slice to propose root multiplicities.
   At a junction the end slice only gives their sum.
   [Compare the full homogeneous product](../../cad/brep/branch_factors.mbt)
   against every coefficient. For adjacent rational graphs, divide
   out endpoint powers of u and 1 − u from the local gap before
   proving its sign on the open interval.
2. **Rebuild editable edges.** [Join the spans](../../cad/brep/branch_span.mbt)
   with the same order and side through ordinary knots. At a split
   or merge, balance the incoming and outgoing orders at the same
   point. An even shared order leaves a tangent edge. An odd order
   carries the cut. For the example check four arms, one tangency,
   three regions on each sheet and two independently retained wedges.
   Change both stations and the column weights. Reversing g changes
   the material side and requires reselecting the regions.
3. **Draw the section and silhouette.** Each wedge projects to
   16/3 times its strip width in normalized coordinates, in mm².
   The shared arc contributes no area and no edge to the section.
   In the front and rear views the turn lies at v = a + d/2 with
   z = 3 − gd²/4. Its height is extremal even where d vanishes.
   Check one continuous rational outline across the knots and
   repeat with an independent plate blocking x = 2 to 7 mm.
4. **Exchange and revise.** Reopen the part directly, then through
   a second STEP writer. At a merge on a knot the pure power gap
   has one nonzero end control. Fit that gap, the two line controls
   and the gain with the knot fixed. Check all the original ordinates
   and repeat the product test. Rebuild the drawings from each
   imported body. [Run the cases](NATIVE_WORKBENCH.md#build-and-verify).
5. **Give the retained regions thickness.** For each positive case
   build a 0.25 mm normal skin at 0.001 mm fitting tolerance from
   each retained recipe. The two ends have no shared area. Expect
   two separate five-face, nine-edge solids per support. Reopen
   both at once. For the flat pair their combined volume is one
   quarter of the projected wedge area in these units.

| Contact x (mm) | Column speed | g = 5, one loop (mm²) | g = −5, two loops (mm²) |
| --- | ---: | ---: | ---: |
| 3 to 6.5 | 1 | 76.5333333 | 3.4666667 |
| 2.7 to 7.3 | 0.8 | 77.12 | 2.88 |
| 3.6 to 5.9 | 1.25 | 75.8933333 | 4.1066667 |

The [independent verifier](../../scripts/verify_shared_arc.mbtx)
constructs the input from end heights and slopes. It integrates the
curved wedges at two resolutions and integrates the cubic volume by
two-point Gaussian quadrature on each strip. It evaluates the saved
rational edges and both parameter curves by de Boor recursion. Check
the four arms and the visible or hidden outline on each drawing.

### Independent measurements

All six cases reopened both directly and after Open CASCADE 7.9.3
rewrote the STEP file. Each of the twelve external reads gave one
valid six-face solid. All 288 directed uses had a parameter curve.
At 4,097 samples per use the largest measured edge gap was below
1.01 × 10⁻¹² mm. Section areas changed by at most 2.76 × 10⁻¹² mm².
Native and reopened volumes agreed with the source integral within
3.9 × 10⁻¹² mm³.

The fixed Open CASCADE volume calculation differed by up to
0.02014 mm³ on these multi-span parts. The adaptive calculation
at requested precisions 10⁻⁶, 10⁻⁹ and 10⁻¹² agreed with the exact
integral within 5.7 × 10⁻¹³ mm³. The Gauss–Kronrod calculation
at 10⁻¹² still differed by up to 9.3 × 10⁻⁷ mm³. Use the known
integral on each span when assessing this case.

The six thickened pairs also opened in the second kernel, each as
two valid solids. The largest sampled edge gap was below 3 × 10⁻⁹ mm.
After the second writer the twelve volumes differed from their native
values by less than 4.2 × 10⁻¹³ mm³. In case 0 the planar pair totals
0.8666667 mm³ and the two fitted skins total 0.8524580 mm³. Selecting
all regions, undoing, redoing and undoing again in the packaged
workbench restored the two original picks. The STEP downloads for
both supports matched cold exports of their saved scenes byte for byte.

Across the six roofs and both import paths, 18 PDFs passed qpdf.
All 54 SVGs parsed. On 51,894 corresponding line segments the DXF
and SVG endpoints differed by at most 0.001 mm after reflecting
the vertical coordinate. At four pixels per millimetre, the 477 × 334
pixel section crop changed by at most eight pixels after import.
The earlier cubic and quartic examples retained identical drawing
data and page renders across all 24 native and direct reread sets.

### Move a cutter through a junction

Use the [sheet pair](../../fixtures/kernel/shared-arc.sheet-pair.json).
Leave V at 0 to 1. Shorten only B in U. The arms that end inside
A do not separate the roof, since material can pass around their
ends. Count the regions separately on each support.

| U on B | A regions | B regions | Cuts | Tangencies |
| --- | ---: | ---: | ---: | ---: |
| 0.05 to 0.89 | 1 | 3 | 4 | 1 |
| 0.18 to 0.46 | 1 | 2 | 2 | 1 |
| 0.3 to 0.65 | 1 | 1 | 0 | 1 |
| 0.15 to 0.3 | 1 | 3 | 2 | 0 |
| 0 to 0.8 | 2 | 3 | 4 | 1 |

For the first case the first normalized interior knot was
0.2976190476190477 on one support and 0.2976190476190476 on
the other. Inserting both into both bases created a sliver.
When each interior knot has full multiplicity, the adjacent
Bezier spans can change parameter length independently. Check
all projected poles and proportional weights before using one
[temporary common basis](../../cad/brep/parallel_chart.mbt).
Return both parameter curves on the original supports. For the
fourth case the common chart ends at the merge. Use the unequal
end counts to test a single strip without inventing an arc.

The [window tests](../../cad/brep/branch_window_wbtest.mbt) cover
eleven cuts at three speeds. A separate case moves the two full
knots from 0.3 and 0.65 to 0.18 and 0.86 on B. Check both endpoint
parameters and both traces. Moving a simple knot can change the
point set and does not qualify for this substitution.

### What the proof covers

The [regressions](../../cad/brep/branch_span_wbtest.mbt) include an
odd shared order, a fourth-order shared arc, an unaffected third cut,
transposed sheets and extra knots. The branches must be ordered inside
each strip and admit positive rational graph controls. Interior changes
of order within a strip, unrelated surface charts and arbitrary singular
loci still need other methods. The endpoint power recovery applies
to a line and a simple curve exhausting a constant-gain field.

The [single-turn proof](../../cad/brep/spline_view.mbt) allows multiple
longitudinal spans on a complete support with a strictly monotone
longitudinal image coordinate. A quadratic transverse profile has a
unique interior turn when its two successive height differences have
opposite signs throughout. Check the proposed graph against each
actual projected determinant. Other faces can still hide the outline.
Trimmed faces retain their existing rim intersections and depth samples.

## Transfer a cut between curved grids

Open the [saddle and roof](../../fixtures/kernel/saddle-arc.sheet-pair.json).
At `3024e52` the native command stopped with “Unresolved spline cell
or tangency”. A change to the grid on the lower face should leave the
two retained wedges in the same places in space.

In the preceding shared arc example, add UV to both heights, where
U = x/10 and V = y/8. On the second face let F = s(1−s)t(1−t),
U = s + 0.7F and V = t − 0.45F. Neither family of interior lines on
that face follows the first grid. The contact still starts at x = 3 mm
and ends at x = 6.5 mm. Its height is now 3 + U(0.36 + 0.1U) mm.

### Implementation and acceptance

1. **Find a shared projection.** Orient the supports, then require
   matching projected corners, straight projected rims and a one-to-one
   projection of each sheet. Keep the original UV coordinates for both
   editable recipes. Test the pair tilted 39 degrees about Y, with the
   operands exchanged and a reversed grid.
2. **Recover the physical height.** [Propose a polynomial](../../cad/brep/graph_transfer.mbt)
   of total degree one through four in two coordinates on the projection
   plane. On each rational cell compare ZW^(d−1) with the homogeneous
   polynomial in X, Y and W. Bound the residual coefficient by coefficient
   against W^d. Insert knots on the other grid and reconstruct the height
   using its weights. Repeat the proof on every assembled cell. Reject a
   bump between samples and a transfer that loses degree.
3. **Separate and edit.** Fit the spatial endpoint derivatives in each
   UV chart. When both arms bend to the same side, try a parabola with
   curvature halfway between theirs. Verify opposite signs on every
   span, including interior joins. A later meeting disqualifies this
   separator. Check four cuts, one tangency and three regions on each
   side with the [kernel tests](../../cad/brep/graph_transfer_wbtest.mbt).
4. **Reopen the picks.** [Run the packaged check](NATIVE_WORKBENCH.md#build-and-verify).
   Change both end stations, the roof weights and the direction of the
   grid distortion. Evaluate the spatial edge and both stored parameter
   curves independently. Rebuild each retained recipe separately and
   integrate the two wedges in physical coordinates on each support.

The substitution is available when one verified height fits the
other grid with its existing degrees and weights. The bound on each
height is 5 × 10⁻¹³ mm in the chosen unit direction. It does not
bound the movement of an ill-conditioned root. Curved projected rims,
overhangs and general rational height functions still require other
methods. The [rational extension](#cut-a-rational-height-field) also
allows a nonconstant denominator and a separate gap basis.
Only open-face division uses this substitution to resolve
branches. Regular tracing and inspection of isolated contacts retain
the original charts. In the [independent loop test](../../cad/brep/independent_sections_wbtest.mbt),
keep two curves at 0.2, no curves at 0.17 and an unresolved critical
contact at 8/45.

### Measured results

The native check varies the weights and both stations. The two
selected regions on each side reopened individually in all three
cases. Their combined areas agreed with numerical integration to
within 3.35 × 10⁻⁸ mm². The two quadrature resolutions agreed within
10⁻⁷ mm².

| Contact x (mm) | Roof weight ratio | Grid | Roof area (mm²) | Saddle area (mm²) |
| --- | ---: | --- | ---: | ---: |
| 3 to 6.5 | 0.8 | original | 3.48910385 | 3.48286969 |
| 2.7 to 7.3 | 1.25 | mirrored | 2.89923942 | 2.89308530 |
| 3.6 to 5.9 | 1 | original | 4.13180605 | 4.12531653 |

For the first case select all on B, undo, redo and undo. Thicken
the two retained wedges by 0.25 mm at a 0.001 mm fitting tolerance.
Repeat on A. Each scene exported the same STEP bytes after cold replay.
Open CASCADE 7.9.3 validated both pairs before and after rewriting.
For 4,097 stations on each directed edge use the largest measured gap
was below 6.12 × 10⁻¹² mm. All four solids reopened with five faces
and nine edges each. The largest volume change on reread was below
1.05 × 10⁻¹³ mm³. These values check exchange of the fitted solids.
The offset fitting tolerance still applies.

### Draw both end regions

1. Rebuild the two solids together from each pair of selections.
   Use their [trimmed world bounds](../../cad/brep/hidden_lines.mbt)
   to exclude spatial intersections between disjoint bodies. Testing
   a trim against the entire support of its neighbour used to report
   overlap. Keep projected edge events and depth tests, since a
   disjoint foreground object can still hide the rear one.
2. Retain the original knot on a reversed image interval. The roof
   example mapped 0.06250000000000017 to 0.06250000000000022. That
   split a single polynomial interval across two spans. Compare
   high-degree fitted trims at equal projected stations when the
   lower-degree tests do not apply.
3. A contour traced inside the parameter square can touch its outer
   edge. Verify the whole rim segment and a one-to-one projection
   before omitting a spatial crossing search there. Keep the end
   stations and intersect interior trims as before. In the
   [visibility tests](../../cad/brep/hidden_lines_wbtest.mbt) compare
   each saddle wedge with its appearance in the pair from above,
   front and rear.
4. Section both pairs at y = 3.88 mm. Regenerate the parts list,
   projections, individual details and sections from each new STEP
   read. Check five sheets, ten boundary views and two single-loop
   sections per pair. Compare the two areas in ascending order
   because a STEP reader may assign new object names.

| Pair | Smaller section (mm²) | Larger section (mm²) |
| --- | ---: | ---: |
| Roof | 0.1725640015 | 0.4602709365 |
| Saddle | 0.1736400227 | 0.4636018149 |

After an Open CASCADE rewrite the largest measured change was
2.21 × 10⁻¹¹ mm². Repeat with the [two rewritten pairs](NATIVE_WORKBENCH.md#build-and-verify)
in the shared exchange directory. These drawing cases use the first station pair.
The results do not certify arbitrary intersections between folded
skins, nor contours along interior trim curves.

## Cut a rational height field

The [perspective pair](../../fixtures/kernel/perspective-arc.sheet-pair.json)
changes the actual control points and weights of both sheets. Apply
p ↦ p/D to the [saddle pair](#transfer-a-cut-between-curved-grids),
with D = 1 + hU + kV, U = x/10 and V = y/8. The first example uses
h = 0.2 and k = 0.1. The saddle term UV becomes U′V′/(1 − hU′ − kV′)
in the new projected coordinates. A polynomial height no longer fits.
The native command at `6203e82` reported an unresolved cell or tangency.

### Construction and checks

1. **Recover height.** In an injective projection with matching domains
   and straight projected rims, [fit P/Q](../../cad/brep/graph_transfer.mbt)
   in two physical coordinates. Normalize Q at the origin. Eliminate
   the surplus equations with Givens rotations. Try total degree d up
   to four for P, with degree at most d − 1 for Q. For homogeneous
   cell coordinates X, Y, Z, W, homogenize P to d and Q to d − 1.
   Compare each coefficient of ZQ − P with 5 × 10⁻¹³ times the
   corresponding coefficient of WQ. Require all WQ coefficients to
   be finite and positive. A zero numerator cannot hide a pole.
2. **Preserve the authored grid.** Try the compact transfer first.
   If the original degrees or weights cannot carry the other height,
   [assemble the scalar gap](../../cad/brep/section_cells.mbt)
   (ZQ − P)/(WQ) across the original knot intervals. Use a single
   scale for all cells. Change the sign for exchanged operands and lift
   the factored curves on the unchanged support. Verify the directed
   parameter images on both inputs. The [valley tests](../../cad/brep/graph_transfer_wbtest.mbt)
   use z = 2 + (V − 0.3 − 0.1U)²/(1 + 0.2Uᵐ + 0.1Vᵐ) for m = 2, 3.
   Against a bilinear plane with two inserted knots the result is
   one contact from x = 0 to 10 mm and no separating edge.
3. **Trace the branches.** After a fractional parameter change and
   a projective map the normalized rim weights can have the form
   wⱼ = rʲ(1 + jδ). Undo initial knot insertion and solve
   r² − 2w₁r + w₂ = 0. Check the last weight before proposing a
   speed. [Verify the product](../../cad/brep/branch_factors.mbt) on
   the entire strip. Exercise reversal, a 39° rotation, and exchanging
   the operands. Keep the existing independent inspection contract.
4. **Measure the selected regions.** [Run the packaged example](NATIVE_WORKBENCH.md#build-and-verify).
   Apply the inverse projective transformation at 49 stations on
   each branch. Compare both parameter curves with the preimage.
   For the original graph let N = (−zₓ, −zᵧ, 1). Integrate the
   length of (N + ∇D (p · N))/D³ over each original wedge. Compare
   the combined area with the two individually replayed recipes.
5. **Revise and deliver.** Replace the pair twice in the workbench.
   Undo both edits and redo both. Check the serialized pair and both
   selected sheet sets at every step. On the first pair thicken the
   two end regions together by 0.25 mm at 0.001 mm tolerance on each
   support in turn. Reopen both exports directly and after a second
   STEP writer. Compare the four sections at y = 3.4 mm.

### Measurements

| Original U limits | Weight ratio | h, k | Selected roof (mm²) | Selected saddle (mm²) |
| --- | ---: | --- | ---: | ---: |
| 0.30 to 0.65 | 0.8 | 0.2, 0.1 | 2.35640558 | 2.35240595 |
| 0.27 to 0.73 | 1.25 | −0.12, 0.15 | 2.84517592 | 2.84064407 |
| 0.36 to 0.59 | 1 | 0.2, 0.1 | 2.79373388 | 2.78955244 |

The largest difference from the area integrals was below 2.57 × 10⁻⁸
mm². All seven workbench states retained both end regions on both
surfaces. A cold rebuild of each first-case scene produced identical
STEP bytes. Open CASCADE 7.9.3 validated all four solids before and
after rewriting. The largest single-body volume change on reread was
below 2.15 × 10⁻¹³ mm³. The two roof sections measured 0.22861467
and 0.25037081 mm². The saddle sections measured 0.22970532 and
0.25228157 mm². The largest area change over both STEP paths was
below 5.41 × 10⁻¹¹ mm². Across six five-page drawings, the SVG
and DXF endpoints agreed for all 467,616 line pairs after reversing
the page Y axis. These comparisons measure replay of the fitted
solids. The original offset tolerance still applies.

The proof bounds height residuals on the verified cells. It gives
no universal bound on the displacement of an ill-conditioned root.
Overhangs, mismatched projected rims, unsupported rational degrees and
singular sets outside the verified branch factorizations remain open.

## Compare curved projected rims

Open the [bowed roof and saddle](../../fixtures/kernel/bowed-arc.sheet-pair.json).
The same two regions at either end should remain selectable when
both long sides bow by 0.64 mm. At `1c7db59` the packaged command
stopped with “Unresolved spline cell or tangency”. Reproduce the
changes with the [native workbench](NATIVE_WORKBENCH.md#build-and-verify)
and [verification program](../../scripts/verify_shared_arc.mbtx)
using `--bowed`.

### Construction and acceptance

1. **Change the footprint.** Start with the [saddle](#transfer-a-cut-between-curved-grids).
   Write f(u) = u(1−u). Keep the heights and use x = 10U,
   y = 8(V + B f(U)). On the second face let U = s + e f(s) and
   V = t + (2e/3 + 0.16 f(s)) f(t). The long boundaries now
   have different speeds even at their ends. The second height
   3 + UV is cubic in physical coordinates.
2. **Compare all four sides.** Require corresponding corners and
   [one-to-one projections](../../cad/brep/independent_sections.mbt).
   For a curved side, measure progress perpendicular to the adjacent
   projected chord. Require strict progress of the control points on
   each span. Split the two profiles at the union of their projected
   knot positions. Compare the complete homogeneous difference after
   [matching speeds](../../cad/brep/profile_events.mbt) or bound both
   profiles against one local graph. The first check bounds the gap
   by 10⁻¹² mm. The second requires residuals below 5 × 10⁻¹³ mm
   on each side, up to degree six and eight levels of subdivision.
   Exhaust both partitions. The [negative case](../../cad/brep/projected_rims_wbtest.mbt)
   agrees at both ends and the midpoint yet drifts by over 10⁻⁶ mm
   at the first quarter.
3. **Recover the cut.** Keep direct interpolation for polynomial
   planes and quadrics. For higher powers and rational heights use
   QR over the whole square. Extrapolating a cubic from one triangle
   lost a repeated root in the final cell. Keep the existing
   coefficient checks. Compare each spatial branch with both UV
   traces. Reverse a grid, exchange operands, tilt the pair and test
   four curved sides. For a transverse cut at x = 5 mm, check the
   endpoints at y = 0.64 and 8.64 mm in the untilted frame.
4. **Shorten the roof.** Limit its first parameter to the interval
   below and its second to [0.1, 0.9], or remove that rectangle for
   the hole. Keep the saddle whole. At a trimmed junction a quadratic
   and a cubic may share a tangent. Require separation over every span
   before treating them as two arms. A test with a second crossing at
   0.5 rejects a decision based only on the initial bend.
5. **Edit and deliver.** Replace the source twice, undo both changes
   and redo them. Check the two retained keys per face at every step.
   Rebuild the regions separately. Thicken each pair along its normals
   by 0.25 mm at 0.001 mm fitting tolerance. Compare the boundary
   sections at y = 4.2 mm before and after both STEP writers.

| Roof window | Roof / saddle regions | Crossing branches | Contact x intervals (mm) |
| --- | --- | --- | --- |
| Full | 3 / 3 | 4 | 3–6.5 |
| Keep [0.2, 0.8] | 3 / 1 | 4 imprints on the saddle | 3–6.5 |
| Keep [0.35, 0.57] | 1 / 1 | 0 | 3.5–5.7 |
| Remove [0.4, 0.5] | 3 / 3 | 4 | 3–4 and 5–6.5 |

### Area and section checks

The shear preserves projected area. For independent integration,
replace the x derivative of height by zₓ − 0.8B(1−2U)zᵧ.
Compare 96 and 192 subdivisions. The largest difference between the
finer integral and the rebuilt pair of faces was below 2.7 × 10⁻⁸ mm².

| B | e | Contact x interval (mm) | Roof area (mm²) | Saddle area (mm²) |
| --- | --- | --- | --- | --- |
| 0.32 | −0.27 | 3–6.5 | 3.48982392 | 3.48567009 |
| −0.24 | 0.27 | 2.7–7.3 | 2.90001057 | 2.89199770 |
| 0.32 | −0.27 | 3.6–5.9 | 4.13287636 | 4.12839833 |

The fourth pair applies p ↦ p/(1 + 0.12x/10 + 0.05y/8) to the
first bowed pair. Now both families of weights vary. Along the
first parameter, the projected bend contributes a quadratic term
to the weights even though U is affine between knots. Try the
[identity speed independently](../../cad/brep/branch_factors.mbt)
on either axis. The unchanged full product test accepts the
combination (1, 0.8). Recover the four crossings and the intervening
contact. Undo both maps to compare the 3D edges and both UV traces
with the original construction. The two roof wedges total 2.74268346
mm² and the saddle wedges total 2.73945585 mm².

### Delivery of the first pair

The native workbench restored both selections through all seven
source states. Selecting all regions in each of the three windows,
undoing twice and redoing twice reproduced the counts above. The
workbench STEP downloads matched a cold export byte for byte.
Open CASCADE 7.9.3 validated all four solids before and after
rewriting. At 4,097 stations per coedge the largest measured gap
was below 1.04 × 10⁻⁹ mm. Individual volumes on reread differed
by less than 1.71 × 10⁻¹³ mm³.

At y = 4.2 mm the roof sections measured 0.10192615 and 0.51069537
mm², the saddle sections 0.10495519 and 0.51296364 mm². The largest
change after either STEP path was below 5.5 × 10⁻¹² mm². The page
four section crops matched at four pixels per millimetre. Across
six five-page drawings the 523,141 corresponding SVG and DXF lines
agreed to 0.001 mm per coordinate after reversing the page Y axis.
These are replay checks on the fitted geometry. The original offset
tolerance still applies.

Check the unmodified straight pair as well. Applying the same QR
fit to its quadric changed the trims enough to lose a projected
contact in the front view. With direct interpolation restored, all
484 files of the original shared arc run and the 124 files of the
perspective run matched the previous release.

### Section the combined pair

The fourth pair exposed a different front view failure. From
x = 1.41668 mm the ray towards −Y encountered a fold of the full
saddle beneath a different part. The right wedge retains no material
there. Following the untrimmed fold exhausted the subdivision budget.
Before tracing another body, [intersect the forward ray](../../cad/brep/hidden_lines.mbt)
with its three coordinate intervals, padded by the modelling tolerance.
The parameter ranges must intersect at the same forward distance.
Keep projected crossings and test every possible occluder as before.
The [ray cases](../../cad/brep/hidden_lines_wbtest.mbt) include an
oblique miss, a grazing hit and a ray starting inside the box.

On page 3 the parts separate in the front view but overlap in the
right view. Open CASCADE validated both pairs of thickened wedges
before and after rewriting. With the second writer the largest
single-body volume change on reread was below 3.23 × 10⁻¹³ mm³.
At y = 3.85 mm, the roof sections measured 0.19627647 and
0.32359236 mm², the saddle sections 0.19850789 and 0.32495783 mm².
The largest area change across both import paths was below
9.2 × 10⁻¹¹ mm². All 511,912 SVG and DXF line pairs in these six
drawings had matching coordinates. The page four section crops
matched after both STEP paths at four pixels per millimetre.

The comparison applies to matching projected supports. The windows
are editable trims on those supports. When the supports themselves
end at different stations, use the following construction.

## Cut different natural footprints

Open the [partial pair](../../fixtures/kernel/partial-arc.sheet-pair.json).
The roof ends first on the right. The saddle ends first on the left.
Only the right cuts enclose a new region on the roof. The left cuts
stop inside that sheet and leave two open imprints. The saddle has
the opposite result. The contact between x = 3 and 6.5 mm stays
connected and creates no extra region. Keep the small panel on each
sheet and change either boundary without redrawing the cut.

### Implementation and acceptance plan

1. **Find a usable projection.** Check the original domains before
   subdividing. Periodic charts keep their winding and seam handling.
   For two open sheets preserve the matching-grid and
   matching-boundary paths. For different supports try each as the
   target. Require a one-to-one projection of that target and verify
   its rational height on every knot cell. The numerator has total
   degree at most four and the positive denominator has degree at
   most three, below the numerator's degree bound. Check homogeneous
   coefficients to 5 × 10⁻¹³ mm. Trace in the other sheet's own
   parameters so its projection may fold.
2. **Restrict the result.** Exclude distant knot strips by disjoint
   projected control hulls. Factor the transferred gap or trace the
   regular field. Intersect the projected branches with all four
   natural sides of the target, refine both parameters and classify
   the intervals. Apply any additional face trims, then recover both
   parameter curves on the original supports. A mathematical extension
   of the height cannot supply material outside the target.
3. **Edit the two regions.** Run the [native check](NATIVE_WORKBENCH.md)
   with `--partial`. Change the roof and saddle ranges together as in
   the table. Undo twice and redo twice. At all seven states compare
   the pair and both individual sheet downloads with the corresponding
   cold builds. Replay each selection with `sheet-face`.
4. **Deliver the pair.** Thicken each original selection by 0.25 mm at
   a fit tolerance of 0.001 mm. Compare the two individual workbench
   exports with cold exports. Reopen the combined STEP directly and
   after a second writer using `--partial --rewritten DIRECTORY`.
   Regenerate both oblique sections and check each connected region.

| Roof U | Saddle U | Right roof area (mm²) | Left saddle area (mm²) |
| --- | --- | ---: | ---: |
| 0.10–0.79 | 0.19–0.93 | 0.120181749 | 0.206465438 |
| 0.08–0.87 | 0.12–0.95 | 0.466794276 | 0.537682090 |
| 0.14–0.82 | 0.23–0.98 | 0.215253316 | 0.097006775 |

The roof retains all of V. The saddle uses V from 0.07 to 0.92.
For a saddle start station s, the first physical abscissa is
10(s − 0.27s(1 − s)) mm. The first pair therefore starts its left
cuts at x = 1.48447 mm and ends the right cuts at x = 7.9 mm.
The [verifier](../../scripts/verify_shared_arc.mbtx) evaluates each
of the four cuts and the contact at 49 stations, including both UV
curves. It integrates the two retained strips independently at 96
and 192 subdivisions. The largest difference from the rebuilt surface
areas was below 2.1 × 10⁻⁸ mm². All selections replayed without repair.

Now place a second trim on the first roof in its local coordinates.
The window from 0.2 to 0.9 ends the cuts at x = 2.38 and 7.21 mm.
It leaves three regions on the roof and only imprints on the saddle.
A window from 0.35 to 0.57 retains just the contact from 3.415 to
4.933 mm. Opening a hole from 0.4 to 0.5 removes the contact from
3.76 to 4.45 mm while keeping both original end panels.

The [kernel cases](../../cad/brep/partial_chart_wbtest.mbt) rotate
the pair, reverse the grid and swap the operands. Shortening the
saddle can leave four cuts, two cuts or just contact. Moving the rim
past all branches leaves none. The [folded pair](../../fixtures/kernel/folded-saddle.sheet-pair.json)
turns back with
x = 10(2u − 1)² mm. It meets a shorter saddle at u = 0.25 and 0.8.
Both operand orders recover x = 2.5 and 3.6 mm from y = 1.6 to
6.4 mm. Starting inversion only at the centre lost the second line.

Keep the central strip of the saddle. Its area is 5.291256797 mm².
Changing the two roots of the height difference to (0.30, 0.85)
widens the strip to 3.3 mm. With (0.28, 0.81) it narrows to 1.908 mm.
The [folded saddle verifier](../../scripts/verify_folded_saddle.mbtx)
checks both orders and integrates √(1 + (x² + y²)/6400) on the
physical rectangle of each strip. The largest difference from
the six rebuilt areas was below 3.1 × 10⁻⁹ mm². The original order
also retained its selection through two edits, two undos and two
redos in the packaged workbench.

### Independent exchange and drawing checks

The individual STEP exports matched the cold exports byte for byte.
Open CASCADE validated both individual solids and the combined pair
before and after rewriting the pair. The ten faces had 36 oriented
edge uses. Sampling 4,097 points per use gave a maximum edge to
surface gap below 9.1 × 10⁻¹⁰ mm. Adaptive volume integration on the
pair gave 0.081085185626 mm³. This measures the fitted solids.

| Plane in mm | Roof sections (mm²) | Saddle section (mm²) |
| --- | --- | ---: |
| y − 0.10x = 3.25 | 0.191940165 | 0.135545431 |
| y − 0.12x = 3.18 | 0.005262356 and 0.098523976 | 0.072240731 |

On page 4 the second inclination cuts the roof twice. Follow the
small triangle at the left of section A–A. Across both import paths
the largest change in an individual section was below 6 × 10⁻¹⁰ mm².
All ten views per drawing and both part sections used the boundaries.
The six five-page sets had 303,745 matching SVG and DXF line pairs.
At four pixels per millimetre the page 4 section crop matched exactly
for the split case. At the first inclination one channel of one pixel
changed by one level on each import.

**Limits.** This height-field path requires a verified target, resolvable
branches and recoverable UV curves. Two arbitrary overhangs, a branch
running along a natural side and general singular or coincident patches
remain open. Use `Sheet::divide` for contact arcs. The simpler
`sheet_intersection` result only carries curves and point events and
cannot distinguish an arc of contact from a cutting edge.

## Follow both turning surfaces

Open the [oval](../../fixtures/kernel/turning-oval.sheet-pair.json).
One cut reaches the natural boundary. A second cut closes entirely
inside both surfaces. Each sheet has three regions. Keep the disk on
each sheet. Although its rim is common, its area depends on the chosen
support. The [two open cuts](../../fixtures/kernel/turning-cuts.sheet-pair.json)
instead bound a strip. The [narrow lens](../../fixtures/kernel/turning-lens.sheet-pair.json)
crosses angular knots on two 270° walls. All three use the existing
sheet-pair contract.

### Phase 1. Find the same branch on both patches

The first two examples have x = 10(2u − 1)², y = 8t and
z = 3 + 4u + 0.08xt on A. B adds a quadratic or linear height
difference in its own parameters. Matching x allows both s = u
and s = 1 − u. Solving on only one arm loses a cut. The old
intersection query rejected this pair without a common projection.
Division had a separate spatial solver, which could handle some
of these cases but failed on the narrow lens.

Keep shared projections and verified height fields where available.
For two open supports, reuse the [patch solver](../../cad/brep/patch_trace.mbt).
Discard separated hulls. Try each of the four parameters as a local
independent coordinate. Use the derivative cones to certify a graph
before counting its exits. Subdivide unresolved pairs, staggering
the second grid to avoid repeatedly creating the same corner. Stop
at depth 64 or after 32,000 candidate pairs. Division can still try
its independent spatial solver.

### Phase 2. Carry both parameter curves through trimming

Fit cubic spans on a shared interval, with a 2 × 10⁻⁹ mm bound on
the difference of the two lifts during fitting. Check the composed
curves again after joining and clipping. Keep the original UVs and
apply the active loops on both sheets. Only periodic axes translate
across seams. A closed component uses two arcs, so the oval example
has three seams. Regression tests also cover reversed input, unrelated
knot grids and weights, skew patches, a cut along a subdivision plane
and openings that clip different portions of the same branch.

### Phase 3. Change the design and replay both sides

Run the [native check](NATIVE_WORKBENCH.md#build-and-verify) with
[`verify_turning_pair.mbtx`](../../scripts/verify_turning_pair.mbtx).
It checks the span endpoints against the surface equations. Integrate
the analytic area element over the parameter ellipse or between the
two roots. For the barrels use radius R = 4 + 1.2t(1 − t), centre
spacing d, angular width 2 acos(d / 2R) and height 8t. Compare 384
and 768 subdivisions independently of the fitted trims.

| Design | Kept A (mm²) | Kept B (mm²) |
| --- | ---: | ---: |
| Original disk | 5.729347856 | 5.734031503 |
| Wider vertical radius | 6.591801430 | 6.593465067 |
| Moved and reduced | 2.859540965 | 2.861565529 |
| Strip | 19.419206847 | 17.488987151 |
| Lens at d = 8.35 mm | 8.404755507 | 8.404755507 |
| Lens at d = 8.599999 mm | 0.00003364749 | 0.00003364749 |

All 22 selected recipes rebuilt without repair. The largest absolute
difference from integration was below 1.8 × 10⁻⁷ mm². At the smallest
lens the analytic area was 0.00003364097 mm², a relative difference
of about 0.0194%. Its 0.000001 mm overlap describes this example only.
Two sequences in the packaged workbench each checked both downloads at
seven states, including two undos and two redos.

### Phase 4. Exchange and section the thickened disk

Thicken A by 0.25 mm at tolerance 0.001 mm. Integrating the normal
offset Jacobian over the original parameter disk gives an ideal
volume of 1.43972268460 mm³. The fitted solid is about 0.0423%
larger. Evaluating its bicubic surface against the ideal offset at
1,024 angles and 257 radii gave a maximum sampled distance of
0.000774 mm. This is a sampling check. It does not certify the
maximum error between samples.

The workbench and CLI
produced identical STEP records apart from the solid name. Open
CASCADE 7.9.3 accepted one valid four-face solid before and after
rewriting STEP. All 12 coedges had parameter curves. At 4,097
stations per coedge the largest measured gap was below
1.5 × 10⁻¹¹ mm. Adaptive integration gave 1.44033173623 mm³ on
both files. Fixed integration gave 1.439287548 mm³ and missed the
adaptive result by about 0.07%.

| Source | Volume (mm³) | A–A at y = 3.92 mm (mm²) |
| --- | ---: | ---: |
| Native | 1.44033173623215 | 1.092267778420 |
| STEP read | 1.44033173623215 | 1.092267778443 |
| Second writer and read | 1.44033173623193 | 1.092267778445 |

Each section had one loop. Visibility and sections used boundaries
throughout. Across the three three-page sets, 848,187 SVG and DXF
line pairs agreed at the exported precision. The page 2 section
crops matched pixel for pixel at four pixels per millimetre.

**Limits.** The local graph test requires a transverse direction.
At d = 8.6 mm the two barrels [touch at one point](#distinguish-an-isolated-touch-from-a-cut).
A bound between lifts alone cannot bound displacement along a shallow
intersection. General tangencies, singular loci, coincident patches
and ambiguous multi-branch joins remain open. The exchange and
drawing evidence applies to the original thickened disk. These
drawings are for review only.

## Distinguish an isolated touch from a cut

Start with [two touching walls](../../fixtures/kernel/turning-touch.sheet-pair.json).
Each surface spans 270°. One retimes the height with rational weights.
At 8.6 mm centre spacing the old solver stopped at an unresolved cell.
The two surfaces meet at (4.3, 0, 4) mm. The marker is at (1/3, 1/2)
on A and (1/3, 5/11) on B. The normal towards A is (−1, 0, 0).
Reversing the operands reverses the normal.

| Centre spacing (mm) | Inspection | Division |
| ---: | --- | --- |
| 8.600001 | No intersection | No shared cut to apply |
| 8.6 | One point | Both walls stay whole |
| 8.599999 | One closed curve in two arcs | Two regions on each wall |

### Phase 1. Locate the contact in the two original charts

Keep the shared projection, verified height and regular patch paths.
When no parameter gives a transverse graph, solve for two tangential
position components and two parallel-normal conditions. Express the
second surface's tangent vectors in the first frame. Eliminating the
first parameter update leaves two equations involving the difference
of the second fundamental forms. Check the spatial gap independently
of the step size. At convergence the local gap must be at most
10⁻¹³ mm. This numerical acceptance threshold is specific to the
solver. It does not establish the smallest detectable clearance.

### Phase 2. Exclude another crossing before accepting a point

The [four-parameter test](../../cad/brep/paired_touch.mbt) shares
[Bernstein derivative bounds](../../cad/brep/patch_touch.mbt) with
curve–surface contact. Multiply the position difference by both
positive denominators. A chord to a second root must annihilate
the two averaged tangential derivatives. Use their two-by-two
minors to enclose a basis for all such displacements. Bound the
remaining normal second derivative on that plane. Two eigenvalues
of the same strict sign exclude another root within this cell and
determine which way the contact normal points.

Subdivide when the test is inconclusive. Resolve other cells even
after finding a contact. Check the active UV loops on both sheets,
re-evaluate the original surfaces, and merge duplicate reports from
the angular knot only when normal directions agree. The point adds
no edge to the partition. The [kernel tests](../../cad/brep/paired_touch_wbtest.mbt)
include internal and external contact, skew tangent grids after a
rigid transform, two contact points at different heights, a hole
covering just one point, a saddle and a line of contact.

### Phase 3. Edit, undo and replay each selected face

Run the [native verifier](../../scripts/verify_turning_pair.mbtx) as
described in the [workbench guide](NATIVE_WORKBENCH.md#build-and-verify).
Keep both intact walls, then move B along X by −0.001 mm. Both
selections require review because their regions have split. Undo
restores the original downloads. Redo recovers the lens. The
packaged forms showed the correct point in both UV diagrams and
the point count in English and Chinese. An outward move from contact
to a gap was rejected without changing the document.

On the [mixed pair](../../fixtures/kernel/turning-mixed.sheet-pair.json)
a point and a separate open cut coexist on the same pair of patches.
The two sheets still have two regions each. The contact is on the
arm s = u at (u,t) = (cx,cy). On the other arm u = 1 − s, solve
(s − cx)² + (rx / ry)²(t − cy)² = 2 − 4s. Integrate from parameter
zero to this root on each indicated arm. Each edit moves the point
and the cut together. Replaying the two selected recipes preserves
the areas below. The largest difference from independent integration
over these six panels was below 2 × 10⁻⁹ mm².

| Centre in UV | Kept A (mm²) | Kept B (mm²) |
| --- | ---: | ---: |
| (0.245, 0.49) | 83.636941580 | 82.394993338 |
| (0.21, 0.53) | 83.257607389 | 82.180724508 |
| (0.265, 0.41) | 84.216821582 | 83.041613116 |

### Phase 4. Compare the ideal offset with the delivered solid

The uncut wall area is 158.916787029 mm² on both supports. Keep
A and thicken it by 0.25 mm at a 0.001 mm fit tolerance. The
ideal mid-height section is three quarters of an annulus with
radii 4.3 and 4.55 mm. For the ideal volume integrate the radius
and meridian speed of each parallel surface through the thickness.
This separates modelling error from exchange error.

| Source | Volume (mm³) | Section at z = 4 mm (mm²) |
| --- | ---: | ---: |
| Ideal normal offset | 41.098778832 | 5.213080310 |
| Fitted B-rep | 41.094689664 | 5.212548826 |
| STEP read | 41.094689664 | 5.212548826 |
| Second writer and read | 41.094689664 | 5.212548826 |

Open CASCADE 7.9.3 accepted one six-face solid before and after
rewriting the file. All 24 coedges had parameter curves. At 4,097
stations per coedge the largest measured gap was below 6.3 × 10⁻¹² mm.
Adaptive volume integration agreed with the fitted model. Fixed-order
integration returned 41.174732888 mm³. All three sections used
boundary curves and closed once. The nine pages had 33,978 matching
SVG and DXF line pairs. At four pixels per millimetre the page 2
section crops matched exactly.

### Phase 5. Check both panels in one assembly

On the original mixed pair give A a thickness of +0.08 mm and
B a thickness of −0.08 mm, each at 0.001 mm tolerance. Keep
their two `Divide` recipes in one scene. The second writer
preserved two valid solids with twelve faces total. The original
volumes of 6.745919247 and 6.552624415 mm³ survived both reads to
within 10⁻¹⁰ mm³. The second writer changed both occurrence names.
Integrating the ideal offsets separately gives 6.743505007 and
6.549129230 mm³. Evaluating the fitted surfaces at 769 × 385
parameter positions per face gave maximum sampled distances of
0.000259 and 0.000290 mm, rounded up. On the single barrel above,
the same grid gave less than 0.000065 mm.

The two B-reps each yielded one closed section at y = 3.92 mm.
Areas were 0.834948472 and 0.820139753 mm². Both direct and
rewritten STEP reads agreed within 3 × 10⁻¹¹ mm².

### Draw the shared cut in an assembly

At `cad309e` the v6 drawing stopped during the isometric view.
Two other problems became visible once this first one was fixed.
The front contour ended just short of a neighbouring surface and
the second STEP writer reversed one copy of the common edge.

1. **Identify the cut in space.** Four of the 144 cross-body
   edge/support tests failed. The same cut belongs to the skin
   and the narrow side wall of each panel. Compare the complete
   rational edges in both directions, span by span. Form the
   Bernstein controls of the spatial difference over the product
   of the positive denominators. For this pair the largest control
   displacement over 123 spans was below 1.92 × 10⁻⁹ mm. The
   [visibility test](../../cad/brep/hidden_lines.mbt) uses the
   image straightness tolerance of 6.25 × 10⁻⁹ mm.
2. **Split where visibility can change.** Each copy still receives
   its self-intersections, crossings with other projected curves
   and ray tests. The shared interval provides no isolated depth
   event against its own supporting faces. In the
   [regression](../../cad/brep/shared_view_wbtest.mbt) a third part
   hides only the middle of the common edge in either body order.
   Two paths with five equal samples and a different interior
   remain independent.
3. **Separate near misses.** At the final curve/surface subdivision,
   test the separating axes with a coordinate-scaled rounding
   allowance. A gap smaller than the Newton stopping tolerance can
   still have a strict separating plane. Keep unresolved contacts
   as errors. Reuse the projection check across contour fragments
   on the same face. When a bounding box cannot certify all pairs
   of tangent directions, test those pairs individually.
4. **Replay the drawing.** Use the [delivery command](NATIVE_WORKBENCH.md#build-and-verify)
   for the original recipes and STEP import. Repeat with the second
   writer. Check page 2 for the two closed sections and page 3 for
   the three assembly views. Pages 4 and 5 show the individual parts.
   The isometric, plan, front and right assembly views must each
   contain both visible and hidden intervals.

Each drawing used ten boundary views and two boundary sections.
For each projected interval, find the closest endpoint pair on the
other drawing with the same part, edge or contour kind and hidden
state, allowing reversal. Take the smaller of that endpoint error
and the interval's own projected chord length. Repeat in the other
direction. This measures displaced stops and short extra splits.
It does not bound deviations inside the curves.

| Assembly view | Original intervals | STEP read | Second writer | Largest of the two comparisons (mm) |
| --- | ---: | ---: | ---: | ---: |
| Isometric | 48 | 47 | 49 | 0.00003094 |
| Plan | 33 | 33 | 32 | 0.00000013 |
| Front | 83 | 82 | 84 | 0.00000028 |
| Right | 40 | 40 | 41 | 0.00000448 |

The partial-rim update adds a hidden stop in the original plan,
part plan and locator and removes a short split in the second
writer's isometric view. Relative to `22a8f79`, the largest
affected projected chord was 3.06 × 10⁻⁷ mm or less. All three
PDFs and their 15 SVG and 15 DXF sheets remained byte-identical.

All three five-page PDFs passed structural checks. The 1,138,225
SVG and DXF line pairs had equal exported endpoints after the Y
axis conversion. At four pixels per millimetre the assembly section
crops agreed exactly. Both reads differed from the original by
1,435 pixels in the isometric crop and 1,674 in the orthographic
crop. The volumes, section areas and paper comparisons measure
different properties. Keep the analytic models for engineering use.

That case has complete shared rational trims with corresponding
spans. The [independently edited panels](#draw-partially-shared-rims)
below exercise unequal knot partitions and partial coincidence.

**Limits.** The isolation test needs regular surface frames and
strictly definite relative normal curvature. A flat direction, a
higher-order touch, a line of tangency or a point on an active trim
requires separate analysis. General coincident patches and singular
junctions remain open. No construction release follows from these
drawings.

## Draw partially shared rims

A designer can shorten one panel, add a station or reopen the
assembly through another STEP writer. Those edits can move the
end of a common edge or its knot positions. The common portion
should remain drawable and a screen above it should hide exactly
the same material.

### Phase 1. Establish an independent reference

Use the [assembly verifier](../../scripts/verify_trim_overlap.mbtx).
The left panel has −4 ≤ x₀ ≤ 0 and slope m = 0. The right one
has 0 ≤ x₀ ≤ 4 and m = 0.2. Both are cut out of wider surfaces.
The model in millimetres is

    y = 8t
    x = x₀ + f(y)       f(y) = y(8 − y)/32
    z = m x₀

A single interior knot k in each quadratic row gives the four
lateral displacements (0, k, 1 − k, 0). The two panels share
x = f(y), z = 0 over the intersection of their Y intervals.
Thicken each downwards by 0.1 mm with fit tolerance 0.001 mm.
Put a 4 × 2 × 1 mm block at (−2, 3, 3). In plan each rim must
be visible until y = 3, hidden to y = 5 and visible again.
All three objects must be present in the y = 4 section.

| Edit | Left Y (mm) | Right Y (mm) | Left and right knots | Shared Y (mm) |
| --- | --- | --- | --- | --- |
| staggered | 0–7 | 2–8 | 0.36, 0.57 | 2–7 |
| refined | 0–8 | 0–8 | 0.28, 0.65 | 0–8 |
| nested | 0–8 | 2–6 | 0.48, 0.61 | 2–6 |
| shifted | 0–6.5 | 1–8 | 0.45, 0.22 | 1–6.5 |
| ends | 0–7 | 2–8 | 0.25, 0.875 | 2–7 |
| screen | 0–8 | 0–8 | 0.375, 0.625 | 0–8 |
| section | 0–8 | 2–6 | 0.5, 0.5 | 2–6 |
| meeting | 0–6.5 | 1–8 | 0.125, 0.8125 | 1–6.5 |

The last four repeat the same supports and trims with knots
at the other panel's crop ends, the screen edges or the section.
They preserve the designed surfaces. The fitted offsets may
change within their own tolerance.

At `22a8f79` the staggered assembly stopped at an unresolved
spline trim contact in the isometric view. Even inserting one
knot on a single panel broke the two-body visibility test.

### Phase 2. Locate and verify common intervals

[Compare the spatial spans](../../cad/brep/view_overlap.mbt)
before taking any image intersections. Keep both directed edge
addresses. Each pair of overlapping control boxes supplies candidate
ends by projecting the endpoints from either span onto the other.
Restrict both spans there. The Bernstein controls of their rational
difference must bound the complete displacement by 6.25 × 10⁻⁹ mm.
If speeds differ, try a positive projective change of parameter
based on the initial speed ratio and repeat the same bound.
Union the verified intervals in each edge's original parameter.

A STEP reader may represent one rim by a trace of cubics and
the other by a degree-six rational spline. Convert the cubics
to a piecewise cubic spline with equal parameter widths before
clipping. The shortened first and last pieces then keep their
original timing. The model and its topology stay unchanged.

In `meeting`, the reversed STEP edge has a knot at
0.21428571428571436. Subtracting its normalized address from one
gave 0.2142857142857144. The resulting tiny extra span spoiled
the separating plane at the end of the overlap. Recover the knot
when its original directed address equals the requested split.
A distinct split even 10⁻¹² away keeps both spans in the test.

### Phase 3. Preserve independent visibility changes

Keep both ends of each common interval. Avoid intersecting two
copies of that interval. Intersect every other projected pair and
test the remaining tails for changes in depth. A tail may continue
on the support outside its active trim. Verify its complete lift.
When it departs from a corner, seek a plane through the corner
with the remaining curve and surface controls on opposite sides.
This also resolves the straight edge touching a coplanar end cap
in the refined assembly. If neither test succeeds, retain the
ordinary curve/surface solve and its failure diagnostics.

The [kernel tests](../../cad/brep/shared_view_wbtest.mbt) move
the screen beyond the shared portion and check both body orders.
They also follow a curve that leaves the sheet after the first
quarter of its domain and crosses it again at 5/8. Reversal must
report that crossing at 3/8. A line directed inside an adjacent
end cap must fail the corner separation test.

### Phase 4. Measure the solid and the paper separately

At y = 4 the exact section areas in mm² are 0.4, 0.4√1.04 and 4.
The left volume is 0.4 times its Y length. On the right set
L² = 1.04 + 0.04 f′(y)². The surface is ruled along a fixed
direction. Integrating its parallel area element through the
thickness gives an ideal volume of

    ∫ 4 (0.1 L + 0.005 × 0.013 / L²) dy

Compare 128 and 256 Simpson panels, then compare the fitted model
with this independent value. Check STEP changes against the fitted
model. See the [native replay](NATIVE_WORKBENCH.md#draw-partially-shared-rims)
for the inputs and file layout.

| Edit | Ideal right volume (mm³) | Fitted right volume (mm³) | Right section (mm²) |
| --- | ---: | ---: | ---: |
| staggered | 2.449763659 | 2.449763465 | 0.407921544 |
| refined | 3.266677858 | 3.266677402 | 0.407921482 |
| nested | 1.632849459 | 1.632849239 | 0.407921518 |
| shifted | 2.858129007 | 2.858127920 | 0.407921285 |
| ends | 2.449763659 | 2.449762007 | 0.407921066 |
| screen | 3.266677858 | 3.266677472 | 0.407921506 |
| section | 1.632849459 | 1.632849342 | 0.407921561 |
| meeting | 2.858129007 | 2.858127711 | 0.407921217 |

Open CASCADE 7.9.3 read and rewrote all eight files. Each of the
16 checks found three valid solids, 18 faces and 72 coedges
with p-curves. The largest measured edge/lift gap was below
3.04 × 10⁻¹² mm. Both STEP paths preserved the fitted volume
and section of each part within 10⁻⁸ mm³ and 10⁻⁸ mm².

### Phase 5. Check every view after edits and exchange

The staggered assembly exposed a second defect. After a rewrite,
the left panel's underside showed through its top from y = 2.88
to 7 mm. The shared edge and section were correct. The projected
rims differed by about 8 × 10⁻¹⁴ mm and the sightline solve
stepped outside the support. At an original parameter boundary,
[check the proposed rim point](../../cad/brep/view_rays.mbt).
Require a projected residual below 10⁻¹² mm, positive depth
beyond model tolerance and a point inside the retained domain.

A second writer also hid 4.079 mm of the right panel's front
silhouette in `meeting`. The solver had already proved that
the fold was isolated on 0 ≤ v ≤ 0.8125. A Newton iteration
on the parent patch converged to that same double root with a
depth error of 1.79 × 10⁻⁷ mm. Apply the exclusion to a proposed
hit even if its parent extends beyond the isolated region. Keep
subdividing the rest of the patch to find other occluders.

Match each interval once by component, edge or contour, visibility
and both projected endpoints in either order. Require the same
view direction, a 10⁻⁷ mm endpoint tolerance and no extra or
missing intervals. Across 208 comparisons (eight assemblies ×
two returns × 13 views), all 3,946 intervals matched. The largest
measured projected endpoint shift was below 2.33 × 10⁻⁸ mm.
These checks measure transitions. They do not bound curve interiors.

The native package produced 24 six-page PDFs. The section page
matched the original raster at 4 pixels/mm on both returns in
every case. Other pages can differ in line segmentation, rendering
and part names. The 202,592 SVG and DXF line pairs across 144 pages
agreed to 0.001 mm per endpoint coordinate at printed precision.

Rotate all eight scenes about Z with cosine 0.6 and sine 0.8,
then translate by (5, −7, 4) mm. The plan checks still pass after
transforming back. In the workbench insert a V knot at 0.5 on the
staggered left panel, then raise its U degree. Both saved scenes,
their STEP exports and both independent rewrites passed the original
13-view check. Undo twice and redo twice restored the corresponding
scene files byte for byte.

This covers partial common rims whose individual spans admit the
verified parameter maps. [Split a span at its turns](V37.md#follow-the-same-edge-twice)
before matching a point with multiple visits. General surface
overlap still needs separate analysis. For a trim shared with
a silhouette, [check the crest](V37.md#one-stroke-along-a-shared-crest).
The drawing confers no manufacturing authority.

## Follow a higher-order contact

Compare the [cubic](../../fixtures/kernel/contact-cubic.drawings.json) and
[quartic](../../fixtures/kernel/contact-quartic.drawings.json) drawings.
The two intersection curves have the same tangent and curvature at
the narrowest point. The cubic crosses there. The quartic returns
on the same side. At `441f6eb` both sheet pairs failed to divide.

### Construction and verification phases

1. **Construct the contact.** Write x = 10u, y = 8v, a = 0.38 + 0.04u
   and b = a + (u − t)ⁿ. Set the pad height to
   `3 + g(v − a)³(v − b)` mm. The plane at 3 mm cuts both graphs.
   Keep the original poles, weights and operation in the scene.
2. **Recover the two curves.** When simple fits fail, take the
   (m−1)st transverse derivative at each endpoint of multiplicity m.
   The resulting simple root determines successive Taylor coefficients
   by implicit differentiation. Work in the actual knot cell. Match
   endpoints of equal multiplicity using [two-sided Hermite interpolation](../../cad/brep/branch_hermite.mbt).
   Fit each rational denominator independently, with degree at most
   eight. Interior slices rank proposals without assigning identities
   by height. When the roots nearly merge, reconstruct the simple
   ordinate from the sum of all roots in the physical chart first.
   Verify the complete homogeneous product on every original cell.
3. **Choose the material side.** Count vanishing differences of the
   cross-multiplied gap at the shared derivative root. Split both
   curves once. Reverse their material sides only for odd order.
   A common tangent cannot order arms that bend to the same side.
   Compare their rational gap against the directed control polygon
   in outgoing coordinates. Check every paired span and every knot
   when validating a loop. Reject a second unresolved contact.
4. **Resolve the silhouette.** The derivative in v is
   `g(v − a)²(4v − a − 3b)`. Only (a + 3b)/4 turns. When the
   projection has a strictly monotone longitudinal coordinate and
   one verified turn on the entire tensor patch, that extremum is
   unique along each profile. The face cannot hide its own fold.
   Continue testing other faces and bodies. A screen at x = 4 to
   6 mm hides the middle interval of the inverted quartic.
5. **Revise and exchange.** Move t from 0.5 to 0.57 and 0.46 while
   changing column speed from 1 to 0.8 and 1.25. Check each p-curve,
   the two selected wedges on each support and the rebuilt face
   areas. Invert g from 5 to −5 and require selection repair.
   [Reopen the STEP files and regenerate the drawings](NATIVE_WORKBENCH.md#build-and-verify).

### Independent measurements

The wedge areas are `80 t^(n+1)/(n+1)` and `80 (1−t)^(n+1)/(n+1)` mm².
Their sum gives the section for negative g. Subtract it from
80 mm² for positive g. The drawing verifier integrates the original
power coefficients for volume and uses independent quadrature for
the curved area.

| x (mm) | Cubic, g = 5 / −5 (mm²) | Quartic, g = 5 / −5 (mm²) |
| --- | --- | --- |
| 5 | 77.5 / 2.5 | 79 / 1 |
| 5.7 | 77.2050396 / 2.7949604 | 78.8020792 / 1.1979208 |
| 4.6 | 77.4038976 / 2.5961024 | 78.9357952 / 1.0642048 |

### Recover a rounded contact

A cubic or quartic gap can lose its repeated root after a second
STEP writer rounds the height controls. In the special case of an
m-fold line and a simple branch of degree n exhausting the field,
the Bernstein ordinates of `C(u−t)^n` form a geometric progression
with ratio `−(1−t)/t`. Infer the ratio from the two end gaps.
Use [one least-squares correction](../../cad/brep/branch_power.mbt)
for the two line ordinates, initial gap, ratio and gain.

At the walls use the same Bernstein station solver for both
single and multiple spans of degree three or higher. For t = 0.57
the weighted quartic had an open section after an independent STEP
rewrite. Evaluating the rim in powers put its left endpoint
0.00073 mm away from the corresponding endpoint of the roof.

Every coefficient must match within the measured variation of
the leading transverse coefficient, bounded between 10⁻¹⁴ and
10⁻¹² in model units. Run the full product test again. A separate
regression shifts a precisely constructed curve by ±4 × 10⁻¹³ in
the normalized chart. The power fit must refuse both perturbations.

For silhouettes, transverse differentiation removes one copy of
the line. Restore the projective factors and the final degree
elevation in both directions before fitting the image determinant.
Verify its full homogeneous product, including the longitudinal
multiplier. Reopening a solid with the correct volume alone would
miss a lost contour.

The [kernel regressions](../../cad/brep/branch_contact_wbtest.mbt)
also cover degree-five and degree-six separation, an inserted knot
in each direction, a common curved centreline and three rational
branches with independent speeds exchanging just two positions.
These examples require a common graph direction. Arbitrary rational
permutations and unresolved stationary gaps remain open. The one-turn
proof for these higher orders requires the full single-span patch.
For a contact that lasts over a knot interval, see
[the shared arc](#follow-a-shared-arc).

### Replay and comparison

Open [both cubic sheets](../../fixtures/kernel/contact-cubic.sheet-pair.json)
or [both quartic sheets](../../fixtures/kernel/contact-quartic.sheet-pair.json)
to inspect the picks. For both series the native package rebuilt
six edits, read back the STEP files directly and repeated the cuts
after Open CASCADE 7.9.3 rewrote each file. All 24 external reads
reported one valid six-face solid and 24 directed edge uses with
parameter curves. Sampling 4,097 points per use gave a maximum gap
below 7.3 × 10⁻¹⁵ mm. The largest section difference was
3.29 × 10⁻⁸ mm² or less. Native and independent volumes agreed
with integration of the source polynomial within 3.6 × 10⁻¹² mm³.

The rim solver also affects decimal rounding in older drawings.
Across 26 previous cases and their direct STEP readbacks, every
non-numeric drawing field and array length matched `441f6eb`.
Numeric changes were below 1.34 × 10⁻¹¹. At 1,020 pixels on the
long side, 155 of 156 rendered pages matched exactly. Two pixels
on sheet 3 of the fourth reimported mixed roof differed. A paper
coordinate there rounded to 289.188 instead of 289.187 mm.

## Separate multiple cuts and a pinched strip

Open page 3 of a drawing for the [three-way crossing](../../fixtures/kernel/triple.drawings.json)
or the [pinched strip](../../fixtures/kernel/pinch.drawings.json).
In both designs two regions can touch at a point and still need
separate selections. At `eea7226` both sheet pairs failed to divide
and neither solid produced a boundary section.

### Construction and verification phases

1. **Keep the editable surface.** Use x = 10u, y = 8v and a
   horizontal section at z = 3 mm. Set t to 0.50, 0.57 or 0.46.
   Weight column j by ρʲ with ρ equal to 1, 0.8 or 1.25 respectively.
   The formulas below use physical fractions u and v. A change in
   column speed changes the parameter trace on the support.
2. **Match branches.** When only some roots exchange positions,
   sorting every slice forwards or backwards loses their identity.
   For a line, project its initial tangent to the other end. For
   a quadratic, compare the middle poles inferred from both ends.
   Work on the actual end knot spans and undo their parameter
   scaling. Pair within each multiplicity. Verify every candidate
   against all homogeneous coefficients before using its topology.
3. **Split and orient.** Solve each pair of odd factors once.
   At a shared station, check every incident branch at the
   retained parameter. Split once and count the transverse
   crossings. Each odd count flips the material side. A resolved
   quadratic contact splits the curve and preserves that side.
   For adjacent single-span trims with the same monotone coordinate,
   a strictly signed Bernstein gap after the two vanishing leading
   controls separates the returning arms along the full span.
4. **Edit and rebuild.** Keep the two side selections through a
   position and weight edit. Invert the height and require repair
   on both supports. Rebuild each selected face, compare the curved
   area with independent quadrature, and test the two elevations,
   section and volume again after STEP exchange.

### Three curves at one point

Set a = 0.4 + 0.05u, w = v − a and d = (u − t)/2. Use the height
`3 + g w³(w² − d²)` with g = 5 or −5. The three cuts at w = 0,
w = d and w = −d meet at x = 10t. Each has two transverse encounters
there. The [sheet pair](../../fixtures/kernel/triple.sheet-pair.json)
has six arms and six regions per sheet. Its two selected wedges
on the plane measure 20t² and 20(1−t)² mm². The section has three
loops. Combining the top sector with both lower wedges gives 46 mm²
for positive gain. The complement measures 34 mm².

Differentiation gives `g w²(5w² − 3d²)`. The middle inflection
adds no contour. The two folds at w = ±√0.6 |d| each split once.
The lower fold is visible from the front for positive gain and
the upper fold from the rear for negative gain. In the simple-root
variant `3 + 5w(w² − d²)` the previous subdivision produced 203
pieces. The [regression](../../cad/brep/branch_meeting_wbtest.mbt)
checks four arms at w = ±|d|/√3.

### A strip narrowing to a point

Set a = 0.38 + 0.04u, b = a + (u − t)². The height
`3 + g(v − a)³(v − b)` makes the two cuts meet without switching
order. The [sheet pair](../../fixtures/kernel/pinch.sheet-pair.json)
keeps two distinct wedges. Their total planar area is
`80(t³ + (1−t)³)/3` mm². This is the section for negative gain.
The single fold at (a + 3b)/4 is then visible in both elevations.

| Cases | x (mm) | Three-way section, g = 5 / −5 (mm²) | Pinched section, g = 5 / −5 (mm²) |
| --- | ---: | ---: | ---: |
| 0 and 3 | 5 | 46 / 34 | 73.333333 / 6.666667 |
| 1 and 4 | 5.7 | 46 / 34 | 72.941333 / 7.058667 |
| 2 and 5 | 4.6 | 46 / 34 | 73.205333 / 6.794667 |

The [package checks](NATIVE_WORKBENCH.md#build-and-verify) regenerated
all twelve cases from MoonMold STEP and from Open CASCADE 7.9.3
rewrites. Each independent read found one valid six-face solid and
24 directed edge uses with parameter curves. Across 4,097 samples
per use, the largest spatial gap was below 1.5 × 10⁻¹⁴ mm.
Rewritten section areas differed from the editable originals by
less than 1.3 × 10⁻¹¹ mm². Imported volumes agreed with the analytic
integrals within 2.3 × 10⁻¹² mm³. These are fixture measurements.

The kernel tests also split a four-way crossing and recover the
0.144 mm² triangular region exposed when three crossings move apart.
The solver still needs a common graph direction. For higher orders
see [the crossing and returning cuts](#follow-a-higher-order-contact).
Extended coincidence, unresolved near contacts and arbitrary
permutations of rational branches remain outside this result.

## Split two crossing cuts

The [crossed roof](../../fixtures/kernel/junction.drawings.json)
meets the plane z = 3 mm along two curves. The top and the plane
each have four selectable regions. The two material regions share
one point. Joining their wires there would produce a figure eight.

1. **Start from an editable part.** Write x = 10u, y = 8v,
   a = 0.15 + 0.55u and b = 0.65 + δ − 0.45u. Set the roof height
   to `3 + g(v−a)³(v−b)³` mm over the unit square. The roots coincide
   at t = 0.5 + δ along u. At revision `0c30297` the centred example
   failed sheet division, sectioning and silhouette extraction.
2. **Recover the curves.** Equal orders lose their labels at the
   meeting. Try both endpoint matchings and, for a pair of equal
   orders, a single switch between consecutive interpolation rows.
   Reuse the rows across attempts. Compare the complete homogeneous
   product on each knot interval before using a proposed pairing.
   Try lower degrees first. Within one degree, check polynomial
   endpoint fits before using a rational interpolant. Multiplying
   the common denominator by u can add a degree to the parameter
   trace and many more poles to the spatial curve.
3. **Follow material.** For two odd factors solve A₁B₂ − B₁A₂ = 0
   in the shared parameter, then split both lifted curves there.
   Reverse the material side after each transverse intersection.
   The two sectors touching only at a vertex remain distinct.
   Selecting adjacent sectors removes their common edge.
4. **Check independent quantities.** At z = 3 mm the left and
   right regions measure 40t² and 40(1−t)² mm². For negative g
   both belong to the section. For positive g subtract their sum
   from 80 mm². The derivative in v has even roots at a and b.
   Only (a+b)/2 produces a turning contour. Verify both elevations
   and repeat after exporting and importing the solid.

| Case pair | δ | Column speed | Junction x (mm) | Section for g = 5 (mm²) | Section for g = −5 (mm²) |
| --- | ---: | ---: | ---: | ---: | ---: |
| 0 and 3 | 0 | 1 | 5 | 60 | 20 |
| 1 and 4 | 0.07 | 0.8 | 5.7 | 59.608 | 20.392 |
| 2 and 5 | −0.04 | 1.25 | 4.6 | 59.872 | 20.128 |

Use the [sheet pair](../../fixtures/kernel/junction.sheet-pair.json)
to select the left and right regions on both supports. Retain the
selection when moving the junction. Reversing the height changes
the material side. Both selections must then request repair.
The [native verifier](../../scripts/verify_branch_factors.mbtx)
evaluates each seam and its two parameter traces at 21 stations.
It integrates the curved areas independently on either side
of the junction and rebuilds each selected face. It checks the
two closed wires, four arms, projected contour and volume on
the editable part and on each imported solid.

All six files reopened in Open CASCADE 7.9.3 as one valid solid
per file. The 24 directed edge uses on the six faces all had
parameter curves. Sampling each use at 4,097 parameters before
and after the second writer gave a maximum gap below
2.3 × 10⁻¹⁴ mm. Recutting the rewritten solids in MoonMold changed
the area by at most 2.1 × 10⁻¹² mm². Imported volumes agreed with
the integral within 3.1 × 10⁻¹² mm³. These are measurements on
the six fixtures. The sample maximum does not bound the gap
between stations.

The [kernel tests](../../cad/brep/branch_junction_wbtest.mbt)
also cover exchanged axes, inserted knots, independent rational
denominators and a linear and quadratic pair meeting twice.
The latter has six seam pieces and five regions on each sheet.
The closed lens and two end regions together measure 5 mm².
For more than two incident branches or a quadratic tangency, use
the [multiple-cut checks](#separate-multiple-cuts-and-a-pinched-strip).

## Separate mixed stationary branches

Open the [mixed drawing](../../fixtures/kernel/mixed.drawings.json)
and cut at z = 3 mm. The tool grazes the surface along one curve
and crosses it along another. Both have zero first derivative.
Splitting at both creates an extra region. Discarding both loses
the only cut. The [sheet pair](../../fixtures/kernel/mixed.sheet-pair.json)
uses the same surface and remembers the upper region on both sheets.
At `703002c` the first operation stopped at an unresolved spline cell
and the second at an unresolved trim contact.

1. **Construct the test independently.** Use physical fractions
   `u = x/10`, `v = y/8` over a 10 by 8 mm plate. Set
   `a = 0.10 + 0.44u − 0.36u²`, `b = 0.72 + δ − 0.42u + 0.39u²`,
   and `z = 3 + g(v−a)²(v−b)³`. Expand in monomials to build the
   editable net. Multiplying column j by weight ρʲ changes the speed
   to `v = ρt/(1−t+ρt)`. Physical size stays fixed.
2. **Recover candidate curves.** In each chart, isolate successive
   derivative zeros along a transverse slice. Match the order of
   roots from end to end. Try a polynomial through alternate stations
   first. For a rational candidate of degree d, solve
   `B(u) = v A(u)` at 2d + 1 stations with A(0) = 1.
   Apply the inverse change of parameter before lifting.
3. **Check the entire net.** Require positive denominators, interior
   paths and strict ordering of the odd curves used to cut the
   material. Compare rational graphs in Bernstein form.
   Rebuild `P = ∏(Aᵢv−Bᵢ)^mᵢ`, including the
   projective factor and inserted knots. On every U span compare
   all coefficients of `Fⱼ P₀ − Pⱼ F₀` for the original homogeneous
   field F. Bound the residual by 10⁻¹² times the product of the
   signed pivot magnitude and the lower weight bound. Require F₀
   to stay strictly on one side of zero. This excludes an untracked
   zero of the common multiplier. A test edits a pole between
   stations without changing any of the five sampled slices.
   The complete check must reject that candidate.
4. **Apply each curve once.** Start with the sign at v = 0 and
   reverse it only at odd orders. Preserve both parameter traces.
   The double root a is a contact. The triple root b splits each
   sheet in two. For front and back views the derivative instead
   has factors `(v−a)(v−b)²(5v−3a−2b)`. The two turning folds are
   a and `(3a+2b)/5`. Adding b to the outlines draws a false line.
5. **Replay edits through delivery.** For positive g, integrate the
   strip above b to get `80(0.36−δ)` mm². Inverting the height keeps
   the complement and invalidates the old side on **both** sheets.
   Integrate each monomial for the volume. Compare both measures
   against the editable part and a fresh STEP import. Verify the
   six faces, twelve edges, closed oriented mesh, both viewing
   directions and zero sampled sections or views.

| Case | δ | g | ρ | Saved rim | Section in both drawings (mm²) | Volume (mm³) |
| --- | ---: | ---: | ---: | --- | ---: | ---: |
| Original | 0 | 5 | 1 | Kept | 28.8 | 240.612888 |
| Move crossing | 0.04 | 5 | 1 | Kept | 25.6 | 240.197733 |
| Move and reweight | −0.06 | 5 | 0.8 | Kept | 33.6 | 241.423517 |
| Reweight alone | 0 | 5 | 1.25 | Kept | 28.8 | 240.612888 |
| Reverse height | −0.02 | −5 | 1 | Repair both | 49.6 | 239.145308 |

The [native replay](../../scripts/verify_branch_factors.mbtx) checks
the two parameter traces and the spatial contact against the analytic
surface at 21 stations. It repeats the section and outline checks
after STEP import. It also reopens each selected region with
`sheet-face`. For the curved strip above b, integrate
`sqrt(1 + z_x² + z_y²)` over the projected area with 128 and 256
subdivisions in each direction. The original and reweighted strips
both measure 28.887428 mm². Moving the crossing gives 25.648113
and 33.792079 mm² for cases 1 and 2 respectively.
For positive gain only a is visible from the front. Both folds are
hidden from the back. With reversed gain only the intermediate fold
is visible from the back. Each drawing remains a review copy.

The [kernel tests](../../cad/brep/branch_factors_wbtest.mbt) also
cover distinct rational denominators, inserted knots, exchanged axes
and three branches enclosing a 42.4 mm² band. On two twisted sheets
the parameter traces agree in either operand order. An opening from
x = 4.7 to 5.3 mm splits just the tangent curve. Two even branches
leave both sheets whole. Multiplying the gap by u − 0.37 must fail
the pivot check even though every column identity still holds.
This route requires graphs spanning one parameter direction.
The mixed case includes at least one repeated root. The solver
also tests complete sets of simple roots for isolated meetings.
It tries degrees up to eight. Graphs
leaving the patch and unverified factorizations fall through to the
other solvers. If those fail the operation remains unresolved.

## Follow a cut through a tangent curve

Slide the crossing b past the contact a. At their meeting point,
the section still has a single cutting edge. In elevation, a and
the intermediate fold c exchange visibility. That transition can
be invisible at normal drawing scale.

1. **Move the meeting point.** Use the same degree-five height as
   above with `a = 0.15 + 0.55u`, `b = 0.65 + δ − 0.45u` and g = 5.
   The curves meet at `u = 0.5 + δ`. The area above b is
   `80(0.575 − δ)` mm². Keep both selected rims during the edit.
2. **Preserve the cut.** Read each slice in either direction.
   A single root at the meeting point has the sum of the orders
   of the colliding factors. Assign that station to both candidates
   and repeat the full product check. An even factor can pass an
   odd one without changing which side of the odd curve contains
   material. With [two odd factors](#split-two-crossing-cuts),
   split both curves before assigning the material side.
3. **Preserve the image vertex.** In elevation the height difference
   between a and c is proportional to `(b−a)⁵`. Solving for that zero
   from the rounded image coordinates alone gave 4.98647 mm for the
   first transition. Instead solve `AᵢBⱼ − AⱼBᵢ = 0` on the chart,
   split the lifted folds at the common station and retain the
   parameter range of each piece.
4. **Account for occlusion.** On a complete single span with
   separable weights and a strictly increasing image coordinate
   depending only on u, each fold projects to a graph. With exactly
   two turning folds, height is strictly monotone between them.
   Only the shared vertices can be contacts between these two
   outlines. Keep all comparisons with trims and other parts.
   A foreground screen covering x = 1 to 3 mm leaves the intervals
   0–1, 3–5 and 5–10 mm visible in the centred case.

5. **Regenerate after moving the crossing.** Start from the
   [centred drawing](../../fixtures/kernel/meeting.drawings.json)
   and [selected sheets](../../fixtures/kernel/meeting.sheet-pair.json).
   The [package check](../../scripts/verify_branch_factors.mbtx)
   rebuilds both regions and reopens all three solids through STEP.
   In the front view, a is visible on the left and c on the right.
   Both are hidden in the reverse view. Check the four intervals
   in each view of both the editable and imported part.

| Case | δ | ρ | Meeting x (mm) | Section (mm²) | Selected curved area (mm²) | Volume (mm³) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 5 | 0 | 1 | 5.0 | 46.0 | 46.241853 | 241.680438 |
| 6 | 0.07 | 0.8 | 5.7 | 40.4 | 40.521650 | 240.719217 |
| 7 | −0.04 | 1.25 | 4.6 | 49.2 | 49.547326 | 242.318554 |

The [encounter tests](../../cad/brep/branch_encounter_wbtest.mbt)
check moving the crossing, the full contact curves on both supports,
the four contour pieces and the screen at three parameter speeds.
The shortcut for projected contacts requires the stated monotonicity
and two folds. General folded charts still need image intersections.

## Recover a repeated curve after a second STEP writer

The eight nominal solids in the two preceding examples survived
native STEP exchange. Open CASCADE 7.9.3 also read each as one valid
solid with six faces, 24 directed edge uses and a parameter curve
on every use. After writing the models again with STEPControl_Writer
in AsIs mode, MoonMold still opened all eight. The first attempt to
cut those copies at 3 mm failed on every one.

1. **Measure the discrepancy.** The writer rounded heights by up
   to about 5 × 10⁻¹³ mm in the interior rows. This can split a
   sampled double root into two simple roots or remove it from a
   slice. Keep the received poles and their weights unchanged.
2. **Recover candidates from the ends.** If interior fits fail,
   try a line through the end roots. On one span also try a
   quadratic. For multiplicity m let H be the (m − 1)st derivative
   of the signed numerator with respect to v. Its zero is simple.
   Use `−Hᵤ/Hᵥ` for the endpoint slopes, transform the slopes to the
   trial chart and average the two estimates of the middle pole.
   A zero denominator rules out this proposal.
3. **Verify in model units.** On each knot interval try a constant
   multiplier using the largest magnitude control of the product
   at the start of the interval. Elevate to the source degree and
   check every coefficient against 10⁻¹² times the corresponding
   weight. This avoids amplifying the first column's rounding error.
   Keep the strict pivot and the full cross-product check for a
   varying multiplier. A 4 × 10⁻¹² mm edit of one interior pole
   rejects the same quadratic candidate.
4. **Reopen and recut.** Supply the independent copies to the
   [native verifier](../../scripts/verify_branch_factors.mbtx)
   with `--rewritten`. It compares each volume with the integral,
   checks topology, re-evaluates the cut and the four view intervals
   on each passing pair, and rejects sampled views. The reference
   remains the editable design. The second writer is used only
   for the independent exchange check.

The native macOS arm64 package regenerated all eight drawings
from the independent STEP copies. The maximum absolute section
area change from the editable drawing was below 7 × 10⁻¹³ mm².
Volumes differed from the analytic integrals by less than
6 × 10⁻¹² mm³. Sampling each directed edge in the second reader
at 4,097 parameters gave a largest spatial discrepancy below
1.6 × 10⁻¹⁴ mm across the original and rewritten files.

This check establishes agreement within the stated geometric
tolerance. Unresolved multiple roots at the ends, unknown parameter
changes and arbitrary changes in knot structure remain outside it.

## Intersect high degree profiles

Two roofs can be separated by several millimetres in depth and still
project to the same pen stroke. In the front elevation the rear roof
should disappear wherever its height falls below the front roof.
The designer needs the exact order of the intervals even if the
difference is too small to judge on paper.

1. **Construct a pair with known crossings.** In each roof let
   `X = t + s t (1 − t)`, `x = 10 X` and `h = 2 + 3 X + 0.4 X³` in mm.
   Use independent values of s. Add
   `g (t − 0.2)(t − 0.5)(t − 0.8)(1 + 0.5 t^(m−3))` to the rear
   height of degree m. At y = 0, 4, 8 the quadratic control heights
   are h − 0.5, h + 0.5, h − 0.5. The maximum is h at local y = 4.
   Move the rear roof 12 mm in Y. Multiplying row weights by ρⁱ
   changes its curve parameter u to `t = ρu / (1 − u + ρu)`.
   The last factor of the added height stays positive. The three
   zeros in t give all the visibility changes in physical X.
2. **Isolate the shared image range.** A fitted topological edge
   can meet its own surface within modelling tolerance. Keep that
   contact when classifying its shell. Across components use the
   independent projection of the edge. View-dependent high-degree
   contours also use the precise projection. Split the projection at its
   knots and turns in either coordinate. Keep the high-degree
   derivative and the signed line and ellipse equations in Bernstein
   form. Recover each exact authored knot when reversing a span.
3. **Find intersections on that range.** Orient both curves along
   the longer common image coordinate. Where a projective change of
   parameter aligns that coordinate throughout, solve the weighted
   height difference directly. For unrelated parameters try a local
   height polynomial of degree at most six. Check the substitution
   against every Bernstein coefficient of both curves. Bisect when
   needed and require the test to hold on **both** children. Accept
   an overlap only over the entire shared range and retain both ends.
4. **Separate the other pairs.** If A(t) = B(s), then A(t) − B(t)
   must be a chord of B. With positive weights, all directed chords
   lie in the cone spanned by the directed control edges. Exclude a
   pair when all gap controls lie strictly to one side of every edge.
   For two rising spans subdivide at a common X + Y station, and
   for two falling spans use X − Y. On these monotone spans the
   station change equals |ΔX| + |ΔY|. A vertical tangent can make X
   alone round to the endpoint while the Y interval is still large.
   Opposite slopes meet at most once and use the ordinary bounded
   curve test.
   Check candidate points on both original curves before classifying
   the intervals in depth. An unresolved search reports a failure.

Run from the repository root with a [native package](NATIVE_WORKBENCH.md#build-and-verify)
and a fresh output directory.

```sh
moon test --target native cad/brep/profile_events_wbtest.mbt
moon run --target native scripts/verify_high_profiles.mbtx "$run/package/bin" "$run/high"
```

The [drawing check](../../scripts/verify_high_profiles.mbtx) builds
its pole rows independently using the coefficients C(i,k)/C(n,k) of
each power tᵏ. In `high/0/drawings.json`, find `assembly-front` under
`visibility.views`. Filter its intervals to entries with a contour and
read `from_mm` and `to_mm` in increasing X. The front contour stays
visible from 0 to 10 mm.

| Case | Front and rear degrees | Rear ρ | Crossing positions in mm | Rear intervals from the left |
| --- | --- | ---: | --- | --- |
| 0 | 6 and 7 | 1 | 1.504, 4.225, 7.504 | hidden, visible, hidden, visible |
| 6 | 13 and 15 | 1.03 | 1.376, 4.025, 7.376 | visible, hidden, visible, hidden |

The native program at `5c7c16a` rejected all nine plans with
`Unresolved coincident spline trims`. The revised package returned
five front-view contour intervals for each of the eight crossing
pairs. The largest absolute X error at an interval end was
1.031 × 10⁻⁸ mm against a limit of 10⁻⁷ mm. All nine used boundary
visibility with zero sampled views and parts. Replaying from the
extracted package reproduced all 117 output files byte for byte.
The degree 32 test covers a projected
turning point separately. The paired drawings reach degree 15.

### Distinguish a shared curve from four narrow lobes

For case 8 omit the rear height correction. Transform both profiles
by `(x, h) → (x + 0.5 h, h + 0.25 x) / (1 + 0.07 x)`, multiplying the
corresponding weights by the denominator. The projected X range now
runs from 1 to 12.7/1.7 mm. The curves coincide throughout even though
their independent parameters advance at different rates. From the
front, the entire rear contour is hidden. Looking from behind reverses
the two roles in the kernel test.

In a separate negative control add a multiple of
`t (t − ¼) (t − ½) (t − ¾) (t − 1)` to a polynomial profile with
linear X. All five equally spaced stations agree with the other
curve. The kernel keeps the five contacts and all four intervening
lobes. Checking only the stations would discard the lobes.

An additional regression comes from the edited ring pair. The plan
view used to exhaust the precision of an X-only split. To isolate
this case, compare `(10(1 − u³), 2 − 2u)` and `(10(1 − v⁴), 2 − v)`
on the unit interval. The two projected arcs meet at the tip and
at u = 1/16, v = 1/8. Retain both X stations, 10 and 10 − 10/4096 mm.

These checks start with available contours. See the
[oblique singularity](V37.md#a-cusp-seen-at-an-angle) and the
[extended trim contact](V37.md#one-stroke-along-a-shared-crest)
for separate analytic and STEP checks.
The [steep pair](V37.md#move-a-screen-in-front-of-two-roofs)
also permits reversed controls on a proved monotone interval.
The comparison still requires a residual below 5 × 10⁻¹³ mm per
profile within eight subdivisions along any path. Poorly conditioned
shared arcs can still exhaust the intersection budget.

## Author a guided loft

The native workbench could open an existing linked assembly. The
missing operation was earlier in the workflow. A designer starting
with an empty scene had to supply a producer, rational profiles,
compatible guide curves and a configuration document by hand.
The [workbench walkthrough](NATIVE_WORKBENCH.md#start-a-guided-loft)
starts at the first profile.

### Phase plan and acceptance

1. **Create.** Use a named `Freeform(Through(...))` in a v3 scene.
   Start with two to eight rectangular or elliptical sections and
   four interpolating rails. Keep exact quadratic arcs, including
   the middle weight √½. Save, reopen and check the solid.
2. **Edit.** Select the same section and seam from a projected point
   or the number fields. Move a shared vertex, transform one contour
   or bend one rail at the parameter midpoint of a span. Apply
   displacements in the feature frame. Keep the incident edges in
   agreement with the guide. Rebuild before committing a revision.
3. **Refine.** Split unequal contours at their combined edge stops.
   Take the new row directly from the wall isocurves. Reuse the
   original rail curves. An inserted point must lie on the bent
   guide even where adjacent source vertices share an X coordinate.
   Reject a repeated station, an endpoint, zero scale or a warped cap
   without replacing the last good scene.
4. **Link.** Start a separate configuration table at the current
   source. Attach a rail to a directed edge on another part by its
   persistent references. Verify rebuild, save, reopen, release and
   return to the original scene. A row export is a snapshot.
5. **Exchange.** Compare a dimensional calculation with native scene
   and STEP replays. Check the exported bodies in an independent
   reader and test the extracted workbench with scripting disabled.

### Measured cases

Start with a 10 × 8 × 12 mm box-shaped loft at t = 0, ½ and 1.
The smooth station displacement integrates to half its support.
Each edit in the first three rows starts from 960 mm³.

| Edit | Expected volume in mm³ | Check |
| --- | ---: | --- |
| Increase middle width by 2 | 1,056 | 2 × 8 × 12 / 2 added |
| Move one middle corner out by 2 | 1,008 | Half as much area added |
| Bend one rail out by 2 at t = ¼ | 984 | Half the height affected |
| Insert a section at the bent point | 984 | Local vertex (12, 0, 3) preserved |
| Taper an ellipse with semiaxes 5 and 4 to half size over 12 mm | 140π | Shift the top by 3 and insert at t = 0.375 |
| Attach the rectangular loft to a 60 × 40 × 20 box | 49,600 | 48,000 + 10 × 8 × 20 |

The triangle-to-quadrilateral case produces six corresponding
edges per row. Its volume changed by less than 10⁻⁸ mm³. The
workbench cases use a 10⁻⁶ mm³ replay tolerance. Tests live in
[`construction_test.mbt`](../../cad/brep/construction_test.mbt)
and [`loft_wbtest.mbt`](../../cmd/workbench/loft_wbtest.mbt).

Open CASCADE read the bent, refined, tapered, rotated and linked
exports as valid shapes. All coedges had face curves. The largest
observed gap was below 1.5 × 10⁻¹⁴ mm. For the bent part, fixed
quadrature gave 982.7485 mm³. Adaptive integration and Gauss–Kronrod
both gave 984 mm³ before and after insertion. Scaling the new ellipse
section in X by 105% and rotating by 10° gave 445.772567 mm³.
Undo and redo reproduced the corresponding STEP bytes. Reopening
the linked table reproduced its row report and STEP bytes.

The extracted macOS arm64 build also generated the two initial
profiles at every section count from 2 through 8. With a 10 × 8 mm
base, 12 mm height, 50% top scale and 3 mm shift, the independent
reader returned 14 valid solids. Each rectangle gave 560 mm³ and
each ellipse 140π mm³ to within 10⁻⁶ mm³. The desktop and 390 px
views were checked with scripting disabled. A nonplanar cap returned
HTTP 422, preserved the part identifier in the localized message
and left the saved scene byte-identical.

### Scope

The workbench seeds two preset profiles and accepts
[drawn sections](#draw-and-revise-a-section). It can edit the seams
of an independent through loft. For a centreline see [path sweeps](#edit-a-path-sweep).
Insertion samples the current walls
and rebuilds the interpolant. The checks above do not establish
pointwise invariance for every rational network. A new section
belongs to the scene and is shared by all sizes built from it.
Self-contact on arbitrary folded walls remains a separate gate.

## Edit a path sweep

The original native editor treated a sweep as a finished part. The
design problem is to preserve three distinct things through an edit.
The sketch or spline determines the path. Profiles and optional guide
curves describe the section in its moving XY frame. The resulting
walls supply positions for the preview and the boundary for exchange.
The [workbench exercise](NATIVE_WORKBENCH.md#sweep-a-profile-along-a-path)
starts with a rectangle and ends with a dimensioned family.

### Phase plan

1. **Keep the source.** Open an existing `Spine`, `GuidedSpine` or
   `SpatialSweep`. Preserve placement, feature name and enclosing
   operations. Insert a contour in local XY before transport. Project
   the actual wall isocurves and their seams through the occurrence
   frame. Moving the camera cannot change the source.
2. **Author and edit.** Choose 2–8 sections and 3–8 path points.
   Move a weighted pole, insert a knot, raise the degree or solve
   a spatial sketch. Independently edit section vertices, local
   scales, total twist, initial direction and fit tolerance. Only
   guided sweeps have a separate editable rail at each profile seam.
3. **Keep equations live.** Expose point IDs, free coordinates,
   remaining degrees of freedom and redundant rows. Add an axis
   offset, length, angle, coincidence, midpoint, line or plane
   relation. Change a driving value or remove the rule. Reuse the
   same dimensional operation for configuration rows. A conflict
   must leave the previous version and history available.
4. **Carry rational geometry.** Test the full path for a straight
   or circular trajectory with zero twist. Use a homogeneous
   product on the common knot intervals where the identities hold.
   Retain adaptive fitting for general paths. Validate span clearance
   and wall contacts on the resulting tensor surfaces.
5. **Exchange and measure.** Independently measure a bend, compare
   coincident guide and sketch constructions, and reopen an edited
   path at two sizes. Test both the 3D edges and their parameters on
   incident faces. Compare a packaged build, a cold rebuild and STEP
   reimport of the [quarter bend](../../fixtures/kernel/quarter-bend.scene.json).

### Where the geometry changed

For a circular path P with centre C and radius R, the moving radial
axis is (P − C) / R and the binormal is constant. Resolve the initial
section in those two directions. The result is affine in P for each
local point. Multiplying the homogeneous Bernstein polynomials gives
the wall without refitting, including when a profile changes along
the arc. The [transport implementation](../../cad/brep/rational_transport.mbt)
checks the plane and every coefficient of the squared-radius identity
on each interval. Ordered control pairs establish forward motion.
An unrecognized path continues through the adaptive fitter. Clearance
uses the actual degree of each wall. The former four-row assumption
was specific to cubic interpolation.

A 4 × 2 mm rectangle centred on a radius 20 mm quarter bend sweeps
8 × 20 × π/2 = 80π mm³. The independent reader gave the following
volumes in mm³.

| Revision | Earlier cubic fit | Rational transport |
| --- | ---: | ---: |
| Requested fit 0.01 mm | 251.311152076 | 251.327412287 |
| Requested fit 0.001 mm | 251.325828506 | 251.327412287 |
| Add section at t = 0.375 | 251.326218790 | 251.327412287 |

The [kernel test](../../cad/brep/construction_test.mbt) also varies
the section on a rational path with an extra knot at 0.36. It checks
the radial position at 33 path parameters and three positions on a
wall before and after adding a section.

### Where a matching volume was insufficient

Extending a straight sweep from 24 to 30 mm with the middle pole
still at 12 mm preserves a straight boundary with nonlinear speed.
The initial STEP gave 240 mm³ but failed the independent reader's
validity check. Maximum edge-to-face disagreement was 0.000211 mm.
The [STEP writer](../../cad/scene/step_pcurve.mbt) compares the
homogeneous numerator on each knot span with the line multiplied
by the denominator. A nonuniform isocurve needs a UV curve at the
line's own speed. The measured maximum fell to 1.05 × 10⁻⁹ mm or
less at both 30 and 36 mm. The reader accepted both solids and
reported 240 and 288 mm³. The regression exercises both chart
directions and reversed edges.

### Coverage and limits

The native workbench generated 36 tapered, twisted solids. The
matrix crossed three path types with a rectangle or ellipse and
six equal section and path point counts from 3 to 8. Every solid
used a 6 × 4 mm first section, 70% final scale, 30 mm height,
8 mm X shift and 30° twist. Open CASCADE read 36 valid solids.
Corresponding guided and constrained control-pole volumes agreed
within 10⁻⁹ mm³. Interpolating through the points prescribes a
different path and parameter speed.

The seeded quadratic has X displacement 8t² and Z displacement
30t. With a centred rectangle the ideal volume is the integral
of 24(1 − 0.3t)² √(900 + 256t²) over [0, 1], about 545.465938 mm³.
The fitted rectangular examples on this path were within 0.025 mm³.
Twist, arbitrary spatial paths and unrecognized conics retain
sampled fit checks. This is evidence for those examples, without
a global error bound. Sketch edits preserve the original point IDs
and rail type. Changing the number of path sketch points after creation
and general folded-wall contact remain
open. STEP carries geometry. Keep the scene or table for editing.

## Draw and revise a section

A profile has three jobs. It carries design coordinates, supplies
the cross sections for interpolation and names the seams that later
features can reference. Adding control to an edge should leave its
identity intact. Splitting a wall deliberately adds a new identity.
The [workbench exercise](NATIVE_WORKBENCH.md#draw-a-section) covers
both operations.

### Phase plan and checks

1. **Draw.** Share one [draft](../../cmd/workbench/outline.mbt) between
   loft and sweep creation. Accept exact millimetres and snapped
   clicks. Tie the image and its form to the same revision. Keep
   sketch undo separate until acceptance. Close a concave loop in
   either order and refuse a bow tie without changing the saved model.
2. **Validate.** Share [monotone pieces and intersection checks](../../cad/brep/sheet_loops.mbt)
   with trim loops. A section uses physical coordinates without a UV
   rim. Integrate signed area on the original rational spans, recentered
   at the seam. Reverse a clockwise new contour about its first point.
   Preserve existing guide order when revising. A tilted section uses
   a local frame. Unchanged poles return to their original coordinates.
3. **Edit.** Keep the section curves, their knots and weights in the
   existing construction. Share a vertex between incident edges.
   Change an interior pole independently. Insert a knot or elevate
   degree without creating a new face. Exercise the [same operations](../../cmd/workbench/outline_wbtest.mbt)
   under a dimensioned spatial path.
4. **Split.** Split the selected edge at the same parameter on every
   section. For a guided wall, use the longitudinal isocurve before
   transport for the added guide. In the 984 mm³ example above, split
   edge 2 at 0.25. Halfway through the first station interval the new
   rail passes through (11.5, 2, 3) mm. A chord would miss by 1.5 mm.
5. **Deliver.** Rebuild, cold replay and reimport each fixture with
   the [packaged tools](../../scripts/verify_native.mbtx). Check face
   and edge counts, manifold incidence, volume and the lineage of
   every edge on a transverse cut. Reopen the drawing plans and
   compare the report, SVG, DXF and PDF output.

### Independent quantities

The [round end](../../fixtures/kernel/round-end.scene.json) replaces
a 4 mm side of a 10 × 4 rectangle with a circular arc. A 180° arc
needs two positive-weight quadratic spans but still supplies one
edge. Its 12 mm loft encloses 12(40 + 2π) = 555.398223686 mm³.
Insertion and elevation retained six faces. Splitting at the arc
midpoint gave seven. The two sections at Z = 6 mm had four and five
edges respectively, both with area 46.283185301 mm².

For a signed angle θ in radians, r² = 4 / sin²(θ/2). The volume is
12[40 + r²(θ − sin θ)/2]. Exercise −135°, −90°, 45°, 90°, 135°,
180°, 225° and 270° for a loft and each of the three sweep drivers.
Use three identical profiles and straight paths with four points.
Open CASCADE 7.9.3 read all 32 solids as valid. The largest absolute
volume differences were below 2 × 10⁻¹⁰ mm³ for adaptive integration
and 1.5 × 10⁻⁷ mm³ for Gauss–Kronrod. These numbers describe that
matrix. They do not bound the error of an arbitrary spline fit.

The [arch](../../fixtures/kernel/arch-path.scene.json) starts as an
8 × 4 rectangle. Raise the bottom edge to degree two. Moving its
middle pole down 3 mm adds 8 × 3 × ∫₀¹ 2t(1−t) dt = 8 mm².
Splitting at t = 0.375 leaves the area at 40 mm². Change path
rule 2 from 12 to 18 mm. The resulting volumes are 480 and 720 mm³.
The independent reader also measured 336 and 504 mm³ on a six-edge
concave profile with area 28 mm² at the same lengths.

The [palm grip](../../fixtures/kernel/palm-grip.scene.json) combines
three circular edges of −32°, 145° and 180° with a rational cubic.
It has five sections, 36° twist, 72% final scale, a 90 mm rise and
18 mm lateral shift. Moving only the first interior pole of edge 3
at the middle section from (1.72, 4.3) to (2, 6) kept weight 1.25.
Only its two coordinates changed in the scene. The following volumes
come from independent integration on the fitted STEP bodies. Areas
come from native boundary sections.

| Revision | Volume in mm³ | Area at Z = 45 mm in mm² |
| --- | ---: | ---: |
| A | 6951.263486838 | 76.280952399 |
| B | 7047.253274122 | 80.852815659 |

Undo reproduced A and redo reproduced B. The extracted application
reproduced B again after loading A. All ten drawing plans in this
exercise rebuilt byte for byte. Each used boundary visibility and
boundary cuts.

The native importer and Open CASCADE also read the same 43 STEP
files, including the 32 angles above. Their face and edge counts
agreed on every solid. Native import reported no boundary edges,
nonmanifold edges or orientation errors. The maximum difference
between imported volume and independent adaptive integration was
below 1.8 × 10⁻¹⁰ mm³. The largest sampled gap between an edge and
its parameter curve on a face was below 1.05 × 10⁻⁹ mm. These were
MoonMold exports. The [external assembly check](#move-one-occurrence-of-a-closed-spline-part)
starts in another kernel.

### Remaining section limits

Each draft edits one closed planar loop. Circular input persists as
rational geometry. [Attach a section plan](#drive-the-section-and-path-together)
to preserve a radius, tangent or equality relation. The
[passage operator](#carry-through-passages-between-sections)
maintains correspondence independently for each wire. Positional wall
names cannot safely be renumbered beneath consuming features, so
splitting is available on independent constructions. The split
examples do not establish invariance under every guided refit.

## Drive the section and path together

Changing a path length should leave the intended width, alignments
and radii available to edit. A reviewer should be able to see what
moved and compare two sizes without modifying the source. Follow
[the workbench exercise](NATIVE_WORKBENCH.md#drive-a-section-by-dimensions)
or use the [scene contract](../NATIVE_SCENE.md#section-constraints-in-v3).

### Implementation phases

1. **Name the inputs.** Use the exact station parameter and the
   ordered seams of a single planar loop. Keep the original source,
   explicit free coordinates and dimensional relations. Test that
   an inserted section at 0.375 leaves the last plan at 1.
2. **Solve before building walls.** Reuse the
   [planar solver](../../cad/sketch/sections.mbt). Recognize circular
   arcs by knots, poles and weights. Update adjacent endpoints and
   guide stations together. Keep other rational curves editable.
   Check an upright plane and a weighted quadratic. Reject duplicate
   stations and a reference to an absent station.
3. **Revise a draft.** [Choose movable coordinates](../../cmd/workbench/profile_rules.mbt),
   add an alignment and change a length. Check degrees of freedom
   and redundant equations. A conflict must leave the revision and
   geometry untouched. Accept, undo and reopen on a loft, guided
   sweep and spatial sketch sweep. [Regression cases](../../cmd/workbench/profile_rules_wbtest.mbt)
   include a semicircle, signed angle, taper and tangent side.
4. **Drive a family.** [Apply numeric overrides](../../cad/scene/configurations.mbt)
   to a named producer before solving. In the [package checks](../../scripts/verify_native.mbtx),
   an absent station fails between two valid sizes. The invalid row
   supplies no scene. The subsequent row still builds. In the packaged
   workbench an invalid width also disabled STEP download. Undo
   restored identical table bytes.
5. **Regenerate delivery.** On the 10 × 4 × 12 mm sweep start a
   drawing, set the section normal to +Z and fraction to 0.5. Apply,
   switch to the wide row, reopen drawings and apply the preview.
   The section moved from 6 to 9 mm and its area from 40 to 48 mm².
   Compare the 480 and 864 mm³ STEP solids. Reopening the saved
   table in an extracted package produced identical wide STEP bytes.

### Independent measurements

For the [sweep](../../fixtures/kernel/driven-sweep.scene.json), the stored
rectangles are 8 mm wide. The solver moves the two right corners to
10 mm on both profiles. Override the widths independently with a and
b from {6.25, 10, 16.5} mm and the path end h from {9, 12, 18, 24} mm.
The quadratic middle pole remains at 6 mm. Thus z(t) = 12t + (h − 12)t².
The width varies linearly in t. Integrating 4(a + (b − a)t) z′(t)
gives 4[ah + (b − a)(2h/3 − 2)] mm³. For a = 10, b = 12 and h = 18,
this gives 800 mm³. Assuming a uniform path speed would give 792 mm³.
Insert a section at t = 0.375 before lengthening that path. The
same 800 mm³ result survives. On the half-height drawing cut,
z = 9 implies t = √2.5 − 1. The measured 44.649110641 mm²
matches the area 40 + 8t.

For the [round end](../../fixtures/kernel/driven-arc.scene.json) use
the same radius r at both ends from {2, 2.001, 2.1, 2.5, 2.8, 3, 4,
6.25, 10, 16} mm. With d = √(r² − 4), the minor segment on a 4 mm
chord adds r² atan2(2,d) − 2d mm² to the rectangle. Multiply by
12 mm. At 2.5 mm the volume is 513.547141350 mm³. At 1 mm the
fixed chord cannot fit the circle. The draft retained its valid arc.

Open CASCADE 7.9.3 read all 46 exported solids as valid. Both adaptive
and Gauss–Kronrod integration at requested tolerance 10⁻¹² agreed
with the formulas within 9.1 × 10⁻⁹ mm³ for the sweeps and
3.5 × 10⁻¹³ mm³ for the round ends. The largest sampled edge to
face gap was under 1.06 × 10⁻⁹ mm. On native STEP import all 46
solids had six faces, twelve edges and zero open, nonmanifold or
misoriented edges. Volume error was below 9.1 × 10⁻⁹ mm³. These
measurements cover straight paths and the given rational arcs.

Replaying the two sizes, the taper with its extra section and
the 2.5 mm arc from their drawing plans reproduced the four PDFs,
eight SVGs, eight DXFs and drawing reports byte for byte. Each PDF
passed qpdf, the two-dimensional cuts rendered in Poppler, the
SVGs parsed as XML and the DXF group pairs ended at EOF.

### Limits of this solve

Stations solve independently until the designer
[links them](#solve-linked-sections-together). Each
[passage](#carry-through-passages-between-sections) has its own
solution. External guides can translate constrained through profiles
when the final solve retains the complete driving curves.
The allowed free variables are vertex X, vertex Y and circular
rise. A constraint on an arbitrary curve can reference its endpoint.
Tangency uses supporting lines and circles. Refinement can take an
arc outside the recognized representation. An incompatible edit
fails until its dependent rules are removed. Keep the source or
configuration table for further constraint edits.

## Change one wall without refitting its neighbours

Each contour owns its shape. Two contours can share a path, an
orientation and a pair of end planes without needing the same
interpolation conditions. Try the [offset passage](../../fixtures/kernel/offset-passage.scene.json)
in the [native workbench](NATIVE_WORKBENCH.md#insert-a-reference-section).

### Implementation phases

1. **Separate inputs from displayed sections.** Show the sorted
   union of driver locations and removable marks. Sample missing
   rows on the local walls. Retain authored curves, solver seeds
   and guide knots on untouched loops. A direct profile edit adds
   only changed rows to the interpolation. Constraint changes hold
   the explicit intermediate sections fixed on the affected loop.
   A location inherited from another loop alone is never an anchor.
2. **Preserve old files.** Keep the shared-grid `Passages` fit on
   replay, table overrides, linked guides and reference insertion.
   Encode new independently editable groups as `IndependentPassages`.
   Include the fit choice in compiler equality and invalidation.
   The workbench warns before an older sweep changes fit. Keep
   the old source for undo. Recheck clearances on that transition.
3. **Share orientation.** In an independent group, fit each ring's
   seams on their own union of knots. For spatial paths integrate
   tangent rotations on path spans independently of the profiles.
   Refine using the difference between one step and two half steps.
   Evaluate both loops from those same anchors. Test a 36° twist
   with three outer and five inner rows at common parameters.
4. **Check the whole boundary.** Separate spans within each ring.
   Test overlapping cells across different ring grids in three
   dimensions and check both caps. In the
   [contact regression](../../cad/scene/ring_fit_wbtest.mbt)
   a 2 × 2 duct inside a radius 3 cylinder shifts on a private
   guide at 0.69. A displacement of 0.7 mm preserves 24(9π − 4)
   mm³. A displacement of 2.4 mm crosses the wall even though both
   end profiles still fit.
5. **Control rational degree.** An isocurve of the fitted network
   may already contain the denominator shared by the family. Build
   that denominator first from the lower-degree rows and compare
   the normalized weights after knot alignment and elevation.
   Reuse requires relative agreement within 4 × 10⁻¹⁵ and a pole
   displacement bound of 10⁻¹² mm. Different weight functions
   retain their own factors. The [network tests](../../cad/nurbs/gordon_wbtest.mbt)
   insert and edit ten sections in each of two families and check
   every driving curve. Their transverse degrees stay at 6 and 9.

### Independent passage delivery

The original 35° sweep has three drivers on each contour. Place
references at 0.175, 0.375 and 0.82. Keep each new bore centre at
(0, 0) in the local plane and apply the scales in order. The
[first saved edit](../../fixtures/kernel/independent-passage.scene.json)
keeps 0.175 and 0.82 as removable marks.

| Operation on bore1 | Bore drivers | Outside drivers | Volume in mm³ | STEP bytes |
| --- | ---: | ---: | ---: | ---: |
| Add the three references | 3 | 3 | 1466.681875 | 294004 |
| 90% at 0.375 | 4 | 3 | 1470.445391 | 341217 |
| 92% at 0.82 | 5 | 3 | 1476.351357 | 370187 |
| 95% at 0.175 | 6 | 3 | 1478.346308 | 379522 |

Open CASCADE 7.9.3 read one valid solid with eight faces and all
36 coedges carrying parameter curves at each step. The volumes use
adaptive integration. The packaged STEP importer reproduced each
volume within 10⁻⁶ mm³, with eight faces and 18 edges. The four
outer STEP surfaces, including their
control points, were byte-identical throughout. At Z = 15.883686 mm
the first edit changed material area from 47.077879 to 46.925276 mm².
The complete outer drawing loop was identical, with area 52.167838 mm².
The [package check](../../scripts/verify_native.mbtx) compares the
entire loop as well as the net area. Setting the centre to (6, 0)
at 0.375 after the third edit failed the clearance check and retained
the accepted source and STEP.

Repeat with both sources in independent mode at −60°, 0°, 35° and
85°, using 0.005, 0.01 and 0.02 mm fitting tolerances. In all 12
pairs the four outer surfaces compared byte for byte while the
volume changed. The external reader found 24 valid solids with no
missing parameter curves. Compare within each pair. Changing the
fit tolerance itself can change volume.

An initial implementation changed five out of 33 STEP files rebuilt
from the 0482278 package. For example, applying independent fits on
load changed the old edited sweep from 1469.810506 to 1469.787839 mm³.
The final runtime preserves all 33 on replay, byte for byte. This
comparison covers the saved examples. A deliberate first edit that
switches a shared fit to independent fits can still change the
outside. Changing the path, a common orientation or all contours
together also affects other walls. Different rational denominators
can still raise the degree.

## Insert a section without refitting

Inspecting a location on a wall should leave the delivered part
unchanged. In 4a8b4ad inserting a section at t = 0.375 on the
[offset passage](../../fixtures/kernel/offset-passage.scene.json)
changed the volume from 1466.681875 to 1466.648998 mm³. Both
solids were valid. The extra interpolation condition changed the
transport fit. A validity test alone missed the regression.

### Implementation and acceptance

1. **Keep the drivers.** Save a sorted list of reference parameters
   alongside the original construction. Reject duplicate locations,
   end points, existing driver positions and nested lists. Compute
   every local profile from the same driver curves. Check that
   insertion order has no effect on the saved scene.
2. **Reuse the compiled shape.** Validate the parameters and return
   the child's instruction. The workbench carries one accepted exact
   program forward. Retain the body, volume and mesh only for the
   same exact root in the same position. Refresh occurrence metadata,
   editors and engineering STEP. Verify zero executed instructions
   for a reference edit, one for moving an existing part, and cold
   equivalence after reordering, renaming and changing display roles.
3. **Make the references editable.** Draw the section on the fitted
   wall. Edit the corresponding local profile before transport.
   Check that moving the path updates references and that removing
   the last one restores the original source. Exercise a constrained
   sweep, a sleeve, a guide link and a size table. Check a real
   profile change, undo, redo and reopen in the packaged workbench.
4. **Compare deliveries.** Follow the [workbench example](NATIVE_WORKBENCH.md#insert-a-reference-section).
   The package check compares STEP, GLB, STL, 3MF, PNG, drawing JSON,
   PDF and two sheets each of SVG and DXF byte for byte. Keep the new
   parameters in the scene and the drawing plan so the next edit
   survives a restart.

### Replay results and limits

The packaged workbench exported identical STEP after each of 32
successive insertions on the offset passage. Separate builds from
all 32 saved scenes reproduced STEP, three mesh formats and PNG.
The original and marked STEP had the same SHA-256 digest of
`98cdde088d818bb3b041bb19dc87def2394fefce717fc6046049c1fa7351210b`.
Open CASCADE 7.9.3 read one valid solid with eight faces, 18 edges
and all 36 coedges carrying parameter curves. Adaptive integration
gave 1466.681875 mm³ in both cases.

For five local HTTP trials on this part the median insert including
redirect fell from 1.572 to 0.175 s. Median STEP retrieval fell from
0.909 to 0.005 s. Each accepted revision already has its checked
STEP. A selected size still exports its own result. Background test
load varied, so these figures only describe this run.

In 0482278 editing a profile turned all reference rows on every
loop into drivers. With marks at 0.175, 0.375 and 0.82,
centring bore1 at (0, 0) and scaling both axes to 90% at 0.375
gave 1469.810506 mm³. The material area at Z = 15.883686 mm changed
from 47.077879 to 46.940101 mm². The outer area also moved by about
0.000206 mm² during the shared refit. This is the baseline for
[independent contour edits](#change-one-wall-without-refitting-its-neighbours).

## Carry through passages between sections

Start with a duct whose outer shape, slot and round-ended channel
can change independently. A designer needs to change one opening
without selecting generated faces, realigning a second sweep path
or replacing the source with an imported solid. Use the
[workbench exercise](NATIVE_WORKBENCH.md#draw-through-passages)
and keep the [editable source](../NATIVE_SCENE.md#through-passages-in-v3).

### Implementation phases

1. **Name the contours.** Keep one path and a common display list.
   Resolve each contour's rational edges, optional guides, section
   constraints and links independently. Use the passage key for
   wall names and configuration addresses. Removing the first
   opening must preserve the second key and its dimensions.
2. **Construct the boundary.** Gather the guide breaks in each
   fitting group before transport. Each ring wraps onto itself. Use
   opposite orientation for the void walls and their end wires.
   Check both end planes and containment, including a new opening
   that completely surrounds an earlier one. Subdivide wall cells
   to check clearance between stations. Stitch one boundary with
   two caps. Reject unresolved contact before publishing a body.
3. **Edit the result.** Reuse the profile editor with dashed
   reference contours. Insert a station on every wire from its
   local wall isocurves. Transform a whole station about one centre
   or adjust a single loop. On failure retain the accepted body
   and the sketch. Undo a fill and recover the original opening.
4. **Connect the drivers.** Address a slot via `loft:bore1`.
   Change a passage width and path length in one size. Bind two
   directed assembly edges to a constrained through loft or its
   inner guides. Solve again and compare the entire driven curves.
   The [assembly test](../../cad/scene/guide_link_wbtest.mbt)
   moves the slot between three positions while retaining 528 mm³.
5. **Verify the delivery.** Build the two checked-in scenes with
   the [native verifier](../../scripts/verify_native.mbtx). Compare
   source replay, cold rebuild and STEP import. Count faces, edges
   and topology errors. Rebuild drawings separately from their plans.

### Two holes and a bent path

The [two-hole loft](../../fixtures/kernel/twin-passages.scene.json)
is 20 × 16 × 12 mm. One channel is 6 mm deep with widths a and b.
The guided width uses a symmetric transition, so its mean is
(a + b) / 2. The other removes a 4 × 4 mm square and a semicircle
of radius 2 mm. The independent volume in mm³ is
**12 × (320 − 3(a + b) − 16 − 2π)**.

| Check | Observed |
| --- | --- |
| Widths 4 and 6 mm | 3212.601776 mm³, 14 faces, 36 edges |
| Section at Z = 6 mm | 320 − 30 − 22.283185 = 267.716815 mm² |
| Both widths 4 mm | 3284.601776 mm³, the same second hole |
| Integer widths 2 through 8 at both ends | 49 valid single solids in Open CASCADE, maximum adaptive volume deviation below 5.1 × 10⁻⁹ mm³ |
| Reimport those 49 STEP files in MoonMold | 14 faces and 36 edges each, no open or nonmanifold edges and no orientation errors |
| First width 10 mm, last 4 mm | Interference blocks that size's STEP. Undo restores the previous bytes. |

The [bent passage](../../fixtures/kernel/bent-passage.scene.json)
uses two rational semicircles inside a tapering ellipse. The
independent STEP reader reports eight faces, 18 edges and
1496.824296 mm³ with adaptive integration. The horizontal drawing
cut at Z = 15.941176 mm retains 48.876036 mm². Twist 35°, move
the middle bore to (0.5, −0.5) mm and increase its radius to
1.25 mm. The fitted solid measures 1466.681875 mm³. A
[reference at 0.375](#insert-a-section-without-refitting) preserves
the entire STEP file. After a driver change remeasure the fitted
surfaces. The fit tolerance is specified in millimetres.

An unbounded inner source reaches both caps. For a blind passage,
keep the complete source and apply the following limit.

## Stop a passage at a planar floor

The [workbench exercise](NATIVE_WORKBENCH.md#stop-a-passage-inside-the-part)
changes which end opens while holding the floor still. Store one
[parameter and one side](../NATIVE_SCENE.md#blind-passages-in-v3).
An opening measured by depth from its own end would move the floor
when reversed. Referencing a generated face index would lose the
selection when that same operation changes the topology.

### Implementation and acceptance phases

1. **Author the opening.** Put `Blind` around a single inner driver
   in `IndependentPassages`. Keep its profiles, section constraints,
   guides, links and reference stations. Include each termination
   in the compiler instruction. Restoring a through passage on an
   independent fit must reproduce the input scene.
2. **Construct the floor.** On a sweep, insert the parameter in
   that contour's transport grid before fitting. A generic iso-curve
   through a fitted span can miss the path's actual normal plane.
   Split the rational walls at the parameter. Sew the retained
   portion to the selected end and a planar floor facing the void.
   Keep the opposite end closed over that hole. Preserve the whole
   wall for future edits. The [sweep test](../../cmd/workbench/blind_wbtest.mbt)
   checks each floor pole against the spine tangent.
3. **Check material.** Associate each end and floor with its own
   wall ranges. Only attached rows can claim contact. Other cells
   must clear the plane or miss its bounded face. On a cylinder of
   radius 4 and length 10, remove coaxial holes of radii 2 and 1
   from opposite ends to depths 5 and 2.5 mm. Expect 137.5π mm³.
   Deepen the smaller one to 4 mm for 136π mm³. The
   [opposed bore test](../../cad/scene/blind_wbtest.mbt) rejects
   depths of 5 and 6 mm, including contact hidden inside a larger
   floor where the two circular side walls never meet.
4. **Edit and deliver.** Check the actual opening, floor and
   construction rows together. Drive the position from a size
   row. Reject positions at either endpoint without replacing the
   source. Exercise undo, cold replay, STEP readback and sections
   on both sides of the floor in the [native package](../../scripts/verify_native.mbtx).

On the [twisted bore](../../fixtures/kernel/blind-passage.scene.json),
the floor parameter is 0.375. The following cuts are horizontal
at z = 7.941843 and 15.883686 mm. The fractions in the drawing plan
refer to the projected extent of the body, independently of the
path parameter.

| Opening | STEP volume, mm³ | Lower area, mm² (loops) | Upper area, mm² (loops) |
| --- | ---: | ---: | ---: |
| Start | 1551.438715 | 52.544799 (2) | 52.167838 (1) |
| End | 1510.587619 | 56.893043 (1) | 47.079209 (2) |

Open CASCADE 7.9.3 read the workbench STEP at t = 0.05, 0.175,
0.25, 0.375, 0.5, 0.63, 0.82 and 0.95 from both sides. All 16
contained one valid solid, nine faces and 36 coedges with p-curves.
The maximum measured curve gap was below 1.07 × 10⁻⁹ mm.
Adaptive volume decreased monotonically for the first opening and
increased for the second. The 34 examples packaged with 0d245ed
still exported byte-identical STEP.

**Independent two-hole check.** Set both slot widths on the
[two-hole loft](../../fixtures/kernel/twin-passages.scene.json)
to 4 mm. For each contour try through and both directions at
t = 0.2, 0.5, 0.8. If the retained fractions of slot and round
passage are p and q, the material volume is
3840 − 12 × (24p + (16 + 2π)q) mm³. Use 1 for a through cut,
t for a start opening and 1 − t for an end opening. All 49 STEP
files produced one valid solid with 36 edges, 14 faces plus one
per floor, and no missing p-curves. Maximum absolute deviation of
Open CASCADE adaptive volume from the formula was below
3.2 × 10⁻⁹ mm³. Reimport all 49 lofts and 16 sweeps with
`moonmold-native-cad import-step`. Each restored the expected
face and edge counts without boundary edges, nonmanifold edges
or orientation errors. Compare the loft volumes with the formula
and the sweep volumes with the independent adaptive integral.

**Limits.** The full profile family must fit. Only planar floors
are accepted. Tolerance-based transport can change the selected
bore slightly when its floor moves. Do not assume a constant sum
of the two volumes across different fits. Conservative separation
can reject clearances it cannot bound. Keep one connected material
region. Cross-loop equations, islands and branching or merging
passages remain open.

## Solve linked sections together

When the end of a handle must stay 20% wider than its start, a single
rule should preserve the proportion through a size change. If the
user fixes the other end instead, the same relation should work in
reverse. Try the [linked sweep](../../fixtures/kernel/linked-sections.scene.json)
or the [round end](../../fixtures/kernel/linked-radii.scene.json).

### Implementation and acceptance phases

1. **Reference existing geometry.** Retain exact station parameters
   and directed seam indices. [Declare a coupling](../NATIVE_SCENE.md#coupled-sections-in-v3)
   on local X, Y, chord length, straight length, radius or signed
   turn. A station can act as a fixed reference with no local plan.
   Reject a missing station or seam. Check insertion before a link.
2. **Solve the equations together.** [Assemble the released variables](../../cad/sketch/coupling.mbt)
   and evaluate local and cross-section residuals in the same
   iteration. Carry only the active equations into the Jacobian.
   Build walls after convergence. Update incident edges and rails
   together. Check a three-row cycle, a redundant equation and a
   conflicting equation in [the workbench tests](../../cmd/workbench/coupled_wbtest.mbt).
3. **Make revision reversible.** [Link, change or remove](NATIVE_WORKBENCH.md#link-two-sections)
   a relation. A second fixed width can conflict with the link.
   Let the user explicitly replace a single matching dimension.
   Preserve the accepted shape and version on failure. Show local
   freedom in the draft and total freedom after application.
4. **Configure the family.** Expose scale and offset, or a signed
   angle. Keep the original path and local dimensions addressable.
   [Check a bad row between two valid rows](../../scripts/verify_native.mbtx).
   Restore the same table bytes after undo. Test an impossible arc
   and a change from 2.5 to 16 mm radius on a fixed 4 mm chord.
5. **Measure the result.** Regenerate the drawings and compare native
   STEP readback with an independent reader and exact integrals. Check
   direction as well as boundary closure. Keep source, measurements
   and exchange files separately for replay.

### Direction and reference checks

Release X at the two right corners on each of two 10 × 4 mm rows.
Keep each right edge vertical. With the end 4 mm wider, the
minimum displacement gives widths 8 and 12 mm. One degree of
freedom remains. Set the end to 14 mm and the start becomes 10 mm.
This works on a guided loft, a guided sweep and a sketch path.
Insert at t = 0.375. The bare spine gives width 11.5 mm. On the
edited guides, the station displacement has zero first and second
derivatives at the ends. The width is 10 + 4t³(10 − 15t + 6t²),
or 11.100830078125 mm. Changing the offset to 2 mm moves the start
to 12 mm while the inserted row and the end stay put.

For the circular case the local rise determines the side of the chord.
A small radius residual near a semicircle can hide a large rise error.
Before the fix, a 6.25 mm setting even produced a closed 480 mm³ solid
whose two ends bulged in opposite directions. Propagate known radii
across the links in either order and seed each free rise analytically.
Keep its original sign in the iteration. Check both link orders on a
three-row chain. Validate every equation after initialization.

### Measurements on the linked family

All widths, heights and radii below are in mm. The STEP files came
from the native workbench. Open CASCADE 7.9.3 read all 100 as valid
single solids. The errors below are upper bounds on the observed
absolute volume differences in mm³ for both adaptive and Gauss–Kronrod
integration at requested tolerance 10⁻¹².

| Cases | Variables | Independent check | Maximum observed error below |
| --- | --- | --- | ---: |
| 81 widths | Start a ∈ {6.25, 10, 14}, scale k ∈ {0.625, 1, 1.5}, offset d ∈ {−2, 0, 2}, height h ∈ {9, 12, 18} | Use b = ka + d in 4[ah + (b − a)(2h/3 − 2)] | 5.84 × 10⁻⁹ |
| 9 turns | θ ∈ {−65, −45, −20, −5, 0, 2, 10, 15, 20} degrees | See the signed area integral below | 2.57 × 10⁻⁹ |
| 10 radii | Both ends share the [round-end series](#drive-the-section-and-path-together) | Integrate the same signed circular segment at both ends | 3.5 × 10⁻¹³ |

For the turn series, keep the bottom edge length at 10 mm in both
sections. Release Y at its end in the second section and keep the right
edge vertical. Put x = 10(cos θ − 1) and y = 5 sin θ. At station t the
trapezoid has area (10 + tx)(4 − ty). Multiply its integral from 0 to 1
by 12 to obtain 12(40 + 2x − 5y − xy/3). The 10° case gives
424.787028624 mm³. The native importer recovered six faces and twelve
edges on all 100 cases. Each had zero boundary, nonmanifold and
misoriented edges. All volume differences were below 5.84 × 10⁻⁹ mm³.

For the half-height sections the base and changed width family gave
44 and 45.947331922 mm². The signed 10° turn gave 35.387926944 mm².
The linked 2.5 mm arcs gave 42.795595110 mm². Rebuilding the four
drawing plans with the extracted package reproduced the reports,
PDFs, SVGs and DXFs byte for byte. These cases cover straight path
axes, including nonlinear path speed. They do not establish bounds
for twisted sweeps, multiple wires or arbitrary curve curvature.

### Link the chords of a twisted grip

On the [five-section grip](../../fixtures/kernel/palm-grip.scene.json)
release vertex 3 in X at t = 0.5 and 0.75. Link the chord of cubic
edge 3 at t = 0 to the same chord at 0.5 with scale 0.9. Link that
chord to 0.75 with the same scale. The root chord is 12 mm. The
other two become 10.8 and 9.72 mm. Increase the first scale to 0.95.
The new widths are 11.4 and 10.26 mm. The workbench observed the
released X coordinates at 6.24 and 5.52 mm. The first interior
weight remained 1.25 on all five profiles.

Compare sequential edits with [applying both links to the untouched
grip](../../scripts/verify_native.mbtx). The independent STEP reader
measured 7006.748841147 and 7096.059426115 mm³ after the interactive
edits. The two volumes from the fresh family differed by less than
5 × 10⁻⁹ mm³. At Z = 46.050098488 mm the enlarged grip's drawing
section measured 79.661125027 mm². This compares two rebuilds of
one 36° twisted sweep, including its fitted walls. It does not
establish an analytic error bound for the fit.

## Open both ends

1. **Keep the stock editable.** Pick both end faces from the feature
   catalogue. Apply the existing `ThroughShell` finish beneath any
   placement. Preserve the original face keys during thickness edits.
   [Restore and reapply](../../cmd/workbench/sleeve_wbtest.mbt) the
   1.5 mm inward wall on the curved grip. Compare the entire source
   and the STEP volume to the saved model.
2. **Recognize the cylinder.** A cubic fit can change a rational
   circle. Derive the centre and radius from the first surface jet.
   Check every transverse span against the common circle, then verify
   that all longitudinal rows translate along its axis with proportional
   weights. Scale the radial component of every pole by (R − d) / R.
   Reject a collapsed bore. Other walls keep the checked parallel fit.
3. **Change the path under the finish.** Run the [tube exercise](NATIVE_WORKBENCH.md#hollow-a-sweep-or-loft).
   Refuse a 5 mm inward wall without a revision. Move the endpoint
   from 24 to 30 mm while keeping the middle pole at 12. Remove the
   finish. Undo must restore the longer tube with identical STEP bytes.
4. **Rebuild separately.** Check the [straight tube](../../fixtures/kernel/straight-tube.scene.json)
   after packaging, cold replay and STEP import. Expect 16 faces and
   32 edges on one closed solid. The independent Open CASCADE reader
   found no missing p-curves. All five exports passed its solid check.

| State | Volume from radii and length, mm³ | Independent integration, mm³ |
| --- | ---: | ---: |
| Solid, radius 5 | 600π | 1884.955592154 |
| Inward 1 | 216π | 678.584013175 |
| Outward 1 | 264π | 829.380460548 |
| Outward 1, length 30 | 330π | 1036.725575685 |
| Solid at length 30 | 750π | 2356.194490192 |

For the curved grip, change only X of the second path pole from 0
to 3 mm. The independent volumes were 11503.270916083 and
11495.992530153 mm³. Both solids retained 16 faces and 32 edges
after STEP import. The edited scene's cold render and all three
mesh exports reproduced the packaged build byte for byte.

### Regenerate two tube sections

Use v6 drawing plans with boundary visibility and boundary sections.
Cut at Z = 12 mm and at Y = 5 mm. The first plane crosses both the
outer circle and the bore. The second passes through the centreline.
The sign of each loop matters. The bore subtracts from the outer
circle while both longitudinal strips add material.

| Revision | Tube | Transverse area, mm² | Longitudinal area, mm² |
| --- | --- | ---: | ---: |
| A | 1 mm inward over 24 mm | 9π | 48 |
| B | 1 mm outward over 30 mm | 11π | 60 |

The [package check](../../scripts/verify_native.mbtx) verifies both
cuts of revision A. Repeating the check manually for B gave
34.557519184 and 60 mm². Each of the four reports used zero sampled
views. Reopening each plan reproduced the report, its three SVG and
DXF sheets and the review PDF byte for byte.

The workbench operation covers paired openings on eligible named
lofts and sweeps. Single openings, arbitrary face sets and a complete
self-contact test for folded offsets remain outside this result.

## Priorities after the v37 pass

The comparison is against the [published MoonBit port](https://github.com/bobzhang/solidcraft.mbt#readme).
Its inventory separates supported cases from refused ones. It also
distinguishes an engine operation from a browser control. Apply the
same distinction here. Rank the next work by the cost of a wrong
result, the frequency of a revision and the difficulty of recovery.

The [command inventory](https://github.com/bobzhang/solidcraft.mbt/blob/edfc37e11690c4ac3712737f400b9a7467e2028f/PARITY.md#L279-L308)
at commit `edfc37e` lists 20 surface commands in the browser, four in the
engine alone and nine absent. Compare a user's next edit in each
application. The SolidCraft column records published scope. MoonMold
observations refer to the paths exercised in this repository.

| Task | SolidCraft.mbt | MoonMold | Consequence |
| --- | --- | --- | --- |
| Change only the middle contour | Surface Loft can use lines from separate sketches. The page omits rails and centrelines. | Guided loft accepts independent outlines or previous sketch references, seam choices and draggable guide points. Path loft carries these sections around a spline with twist. A [through loft](#follow-an-edge-on-another-part) follows directed edges of other parts. [Pick and rebind](#edit-guides-and-configurations-in-the-workbench) a named edge in the workbench. | Resolve split guides and support independently oriented planes. |
| Meet another surface smoothly | Match, blend, trim and stitch have page controls. [Continuity analysis](https://github.com/bobzhang/solidcraft.mbt/blob/927a2c7d66e1cba9c787db80b0d489b7da8a7e2b/PARITY.md#L498) is available on the page. | Pick trims on independent open sheets or [link to solid faces](#following-a-cut-on-a-solid). Edit either G0/G1/G2 condition manually or by AI. Inspect gap, angle and curvature. [Named intervals](#following-a-trim-through-a-split) follow a split or merge, including [changes to a bend](#changing-the-bend-and-the-partition-together). | Transfer a changed interval between independent charts. Solve shared corners. |
| Change a crossing height | Surface from Net is marked engine-only. | Drag the centre crossing or revise any of nine heights numerically. Inspect points and curves of contact with another network before trimming. | Preserve direct editing as the network grows. Show which contacts survive a trim. |
| Extend one edge to a neighbour | The page offers a distance. [Engine tests](https://github.com/bobzhang/solidcraft.mbt/blob/1b197968d4761364c674c164e6c174843701f52a/surfaces/extend_test.mbt#L175-L218) also exercise a tangent extension to a plane and a flat sheet reaching a block. | [Extend](../../cad/nurbs/extension.mbt) continues end spans in both parameters. [STEP comparison](#changing-the-support-beyond-the-trim) accepts verified changes outside the material. | Keep the selected edge and stop face as references. Move the stop and check that only the selected boundary follows. |
| Restore one opening on a trimmed sheet | [Untrim](https://github.com/bobzhang/solidcraft.mbt/blob/1b197968d4761364c674c164e6c174843701f52a/surfaces/untrim.mbt#L24-L36) can choose holes separately from the outer boundary. | [Named loops](#restoring-a-single-sheet-loop) survive height and thickness changes. A [wrapped sleeve](#moving-an-opening-across-a-periodic-seam) keeps one loop through the seam. A matching STEP copy can identify its faces. | Reconstruct an editable opening on imported sheets without the original recipe. |
| Move a cut through a curved face | Trim accepts a plane, face, sheet, sketch lines or a second sheet for mutual trimming. The page lists restrictions on angled lines, line subsets and keeping several pieces. | [Boundary choices](#following-a-moving-boundary) track a moving lobe. [Selective cuts](#selecting-material-on-a-folded-wall) distinguish two returns of one wall. The panel editor keeps active openings attached when changing a height. | Share a boundary between two independently editable sheets and rebuild both sides after moving the intersection. |
| Hollow a recessed handle | [Shell](https://github.com/bobzhang/solidcraft.mbt/blob/927a2c7d66e1cba9c787db80b0d489b7da8a7e2b/PARITY.md#L261) and [interference inspection](https://github.com/bobzhang/solidcraft.mbt/blob/927a2c7d66e1cba9c787db80b0d489b7da8a7e2b/PARITY.md#L504) have page controls. The inventory gives no first-contact threshold for this shape. | [Two-end sleeve](#first-contact-inside-a-hollow-handle) refuses a touching pair of fitted inner walls and names both. One guide edit restores the part and its drawing. [Closing ribbons](#contact-at-a-sleeve-opening) are checked against distant walls. | Highlight an unresolved pair in the editor. |
| Switch part sizes | The [configuration table](https://github.com/bobzhang/solidcraft.mbt/blob/927a2c7d66e1cba9c787db80b0d489b7da8a7e2b/PARITY.md#L445-L454) is available in the browser. | A [native configuration row](#size-a-linked-assembly) drives the assembly, exchange, parts list and detail sheets. [Duplicate it](#author-a-size-in-the-native-table), add or reset overrides, suppress a finish and replace a guide. | The table can refer to existing dimensions and guide slots. It cannot create a new source feature. |

The ranking also includes engineering risks shared by both products.
For example the [STEP inventory](https://github.com/bobzhang/solidcraft.mbt/blob/927a2c7d66e1cba9c787db80b0d489b7da8a7e2b/PARITY.md#L546-L552)
describes opening a design. It gives no result for tracking an opening
after a face split. The [solid fillet control](https://github.com/bobzhang/solidcraft.mbt/blob/927a2c7d66e1cba9c787db80b0d489b7da8a7e2b/PARITY.md#L244)
uses a common radius. Treat a variable three-edge corner as an
independent acceptance case. The previous workbench could
[export a drawing plan](../EDITABLE_DESIGN.md#hand-off-a-drawing-for-the-active-size)
for one applied row. The native [size table](NATIVE_WORKBENCH.md#edit-a-size-table)
now compares multiple rows, shows failures and applies coordinated
numeric edits. [Drawings](NATIVE_WORKBENCH.md#repair-a-drawing-detail)
checks the applied size against existing detail references. The port
also lists commands for columns and rules.

The command inventory was unchanged between `927a2c7` and `ca2ba91`.
The [updated limits](https://github.com/bobzhang/solidcraft.mbt/blob/ca2ba91e57ea9e16237c374edf1b4f38e388f3f8/README.md#L439-L458)
describe a bend-line groove that can break through a flange and
silently remove up to 1.4% too much volume in the authors' examples.
Our [folds](#v36-workshop-and-motion-record) cover straight-leg
reliefs. For a cut near a bend, check the thickness below the groove
on sections as well as total volume. Include a through cut as the
control and repeat after changing the radius. The port's result
does not establish what MoonMold would do on the same input.

The port [reports a reference to the wrong edge or face on 19 of 206 thickened designs](https://github.com/bobzhang/solidcraft.mbt/blob/edfc37e11690c4ac3712737f400b9a7467e2028f/README.md#L449-L458)
when two curved edges share the same adjacent faces. The authors describe
a correction under test. Our [section replay](#rebuilding-the-interior-from-transverse-sections)
checks **face** ownership after a change of partition. The [two-curve
trial](#two-curves-between-the-same-faces) below separates recovery
of a point, following a revision and building the downstream round.

Three other differences guide the ordering.

- The port's [rebuild comparison](https://github.com/bobzhang/solidcraft.mbt/blob/927a2c7d66e1cba9c787db80b0d489b7da8a7e2b/README.md#L350-L362)
  reports 20,561 edits across 8,325 designs against a separate
  application. The authors report 19,888 matches and 57 differences
  without a warning. They also report three unannounced differences
  in 2,787 comparisons involving multiple edits. These are earlier
  runs against another application. The full comparison has not
  been repeated on the current port.
  The authors describe one incorrect body since refused. Many
  differences concern naming or numerical precision, and two frame
  cases remain unresolved. Do not count all 57 as incorrect geometry.
  The same report includes 2,787 comparisons after multiple changes
  to 385 designs. Our [41 kernel scenes](#recovering-a-curved-trim-on-a-coupled-surface),
  three external AP203 inputs and
  84 controlled section edits address narrower questions. So do the
  140 folded-lens and 68 saddle requests below. Add
  independent multi-step revisions, including failures, before
  drawing a general conclusion from successful transfers.
- The port describes named features such as snap fits, grooves, joints
  and living hinges. A user can approximate some shapes by cuts in
  MoonMold. The missing capability is to edit, for example, a catch
  and its mating clearance together after the housing changes.
  Prioritize these operations by observed use of their underlying
  sketches, sweeps, offsets and cuts.
- The port reports some cases where a lost face is looked up by
  position or an unnamed dimension by size. In MoonMold, keep a
  deleted opening explicit and ask for a new reference. The grip
  revision below exercises this distinction.

| Order | User outcome and demonstrated path | Next acceptance case |
| --- | --- | --- |
| 1 | Preserve a valid solid on edit. [Selective cuts](#selecting-material-on-a-folded-wall) separate branches at the same projected point. The [cylinder test](#moving-a-cylindrical-seam) keeps both choices in 49 rotations. [Periodic sheets](#moving-an-opening-across-a-periodic-seam) retain named openings through [changes of parameter speed](#recovering-an-opening-after-a-face-split), [different trimmed partitions](#changing-the-partition-on-both-sides) and [extensions outside the trim](#changing-the-support-beyond-the-trim). [Slanted crowns](#recovering-a-curved-trim-on-a-coupled-surface) match across four changed margins. [Refitted space curves](#recovering-independently-fitted-edges) keep their references through retiming and new vertices. [Two fitted STEP copies](#comparing-two-fitted-step-bodies) can recover references without an analytic trim on either side. [Two named openings](#changing-both-surface-coordinates) survive coupled changes of coordinates, wall splits and an independent STEP rewrite. [Curved knot lines](#crossing-an-interior-knot-in-another-chart) can cross a second grid without changing the selected region. [Curved face divisions](#recovering-faces-after-the-parent-surface-disappears) keep positive-area owners even if both files divide the two rails at different stations. [Recovered sections](#rebuilding-the-interior-from-transverse-sections) distinguish rational interiors and separate both sides of a return. A [shared join](#keeping-a-curvature-break) preserves a curvature break even when different vertices divide the join. [Internal knots](#recovering-a-join-inside-a-face) can replace that seam in either file. | Distinguish two curved edges with the same adjacent faces after an edit. |
| 2 | Keep design intent editable. Both ends of a [transition between open sheets](#blend-independent-trim-edges) retain G2 when one trim moves. A [linked solid](#following-a-cut-on-a-solid) follows an opening and [recovers a split interval](#following-a-trim-through-a-split) through exchange and drawing updates. [A revised bend](#changing-the-bend-and-the-partition-together) can gain stations and change its weights in one edit. | Follow a changed trim across independently parameterized supports. Recover when original interpolation points also move or disappear, with explicit repair on competing matches. |
| 3 | Make composed features survive a change. [Three variable fillets](#revising-a-rounded-corner-after-a-cut) retain a shared corner and its drawing detail after a bore and stock change. | Move a cut into a blend and rebuild the interrupted strips. Preserve each surviving interval and require a choice if the original reference splits. |
| 4 | Exchange other people's designs. Rational trims, plane and [spline p-curves](#recovering-a-curved-trim-on-a-coupled-surface), repeated products and two independent readers are covered. | Preserve periodic seams, analytic p-curves and appearance in a versioned AP203/214/242 corpus from more authors. |
| 5 | Deliver a revision without manual transcription. Tables, travel reports, flat patterns and dimensioned drawing packages run natively. [Five drawing revisions](#a-second-size-change-and-a-deleted-detail) cover two size changes and loss of a picked wall. | Repair a broken detail in the workbench. Add corner treatments, fit and thread tables, and editable drawing annotations with non-ASCII text. |

These are independent acceptance cases. A successful sample does
not close the broader category. The first three protect the model
that every downstream exchange and drawing consumes.

### Two curves between the same faces

Take the [dome and bowl](../../cad/scene/roof_window_wbtest.mbt) at
`window_pair(3, h)`. Their gap is
`h − 0.08((x−5)² + (y−4)²)`. At h = 0.080 mm the two curved edges have
the same producers and project to a circle of radius 1 mm. On both
edges save picks at one quarter, one half and three quarters of their
parameter ranges. Serialize each reference and read it back. Evaluate
the common volume in both operand orders.

| Edit | Result per backend | Interpretation |
| --- | --- | --- |
| Keep h and use the initial order | 6 of 6 picks retained | The original point belongs to the selected edge. |
| Keep h and reverse the operands | 6 of 6 retained, largest distance to the selected curve below 7 × 10⁻⁹ mm | The division of the trace can move. Comparing edge midpoints would misclassify a pick. |
| Change h to 0.079 or 0.081 mm, both orders | 24 of 24 request a replacement | The original point leaves the intersection. The [witness check](../../cad/brep/repair.mbt) refuses to guess which interval to follow. |
| Request a 0.01 mm round at each original midpoint | Originally both refused | The earlier solver accepted straight edges and circular rims. [Native follow-up](#roll-a-ball-around-a-spatial-intersection) covers this nonplanar loop. |

These measurements cover one controlled model on four targets. The
distance check searches the returned curve in 1,024 intervals and
refines the nearest parameter with the curve derivative. It does not
use the pick resolver as its own distance oracle.

1. Track the directed interval on both producers through the two h
   edits. Check its projected radius against `sqrt(h / 0.08)`. Deliberately
   split an interval and require a choice if more than one successor
   is possible. Test a rename and a switch from driven to driving.
2. Build the round on that interval. Check contact on both supports,
   the two ends and a section through the middle. Move a cut through
   it and verify the surviving intervals after regeneration.
3. In the same size review, show the lost edge and both alternatives
   before applying a repair. Verify the result after a cold rebuild,
   undo and STEP transfer. A face match alone cannot satisfy this test.

### Roll a ball around a spatial intersection

Use the [sharp crown](../../fixtures/kernel/rolling.scene.json) and
[separate pick](../../fixtures/kernel/rolling.pick.json). The intent is
a constant radius on the complete connected intersection of two named
faces. An individual trace is an interval in that intersection. Its
ends can move when the operand order changes.

1. **Follow the wire.** On a moved pick require one complete wire on
   each support, the same set of owners and one interior crossing of
   the old pick's normal plane in the saved direction. Keep ordinary
   point binding strict. [Six serialized picks](../../cad/scene/rolling_wbtest.mbt)
   at three gaps in both orders recover all 36 directed stations
   within 10⁻⁷ mm of the predicted projected radius. Renaming a
   producer or clipping the wire to an open arc requires reselection.
2. **Solve both contacts.** Choose a projection using the oriented
   area of the sharp wire. Check the angular order of rational
   control poles per span with subdivision. For each radial plane
   intersect the two signed offsets using their tangent planes and
   normal derivatives. The radius changes sign for a concave corner.
   Stop on a singular crossing, a folded offset or a lost contact.
3. **Construct the surface.** In the [MoonBit kernel](../../cad/brep/rolling.mbt)
   join the contacts by a rational quadratic arc. Fit the three
   homogeneous rows together along the path. Check intermediate
   stations and subdivide when the controls or weights differ by
   more than 10⁻¹⁰. Replace both original trims and stitch the new
   bands to their neighbours. The fit is numerical. Tests separately
   project both contacts onto the original nets, reconstruct the
   ball centre twice and check radii and normals at five positions
   across each of 24 sections per band, including both ends.
4. **Regenerate and cut.** At 0.01 mm either midpoint gives the same
   boundary. Volume changes from 273.518919625592 to 273.518919520414
   mm³. The concave union gains material at 0.1 mm. Move a transverse
   cut from X = 4.75 to 5.25 mm. Both trimmed bands survive at each
   position. Check the mesh and compare volume after STEP readback.
5. **Edit the feature.** In the [packaged workbench](NATIVE_WORKBENCH.md#round-a-spatial-intersection)
   set the radius to 0.3 mm, then change the dome centre pole to
   Z = 7.65 mm. STEP readback returned 273.577747748726 mm³ with
   9 faces, 18 edges and zero boundary, nonmanifold or misoriented
   edges. A 100 mm radius was refused. Two undo operations restored
   the saved 0.01 mm scene byte for byte. The [package check](../../scripts/verify_native.mbtx)
   independently replays the stored pick against the original stock.

**Limits.** This needs a closed, regular intersection with one
crossing per radial half-plane and a single pair of spline faces.
Open paths have their own construction below. General collision
isolation remains open. See [variable radii](#vary-the-ball-radius) below.

### Round an open chain to its end faces

Start with the [cut crown](../../fixtures/kernel/open-rim.scene.json).
Cutting first can leave multiple traces in one continuous path and
two separate ends on the same wall. A second cut can divide that
path into two independently selectable chains.

1. **Identify the chain.** [Walk consecutive uses](../../cad/brep/openrim.mbt)
   on the same pair of spline supports in the current boundary.
   At each end, find both incident rims and their terminating plane.
   Retain the partition if two coplanar faces meet at a straight seam.
   Store a witnessed edge in the existing `Direct` operation.
2. **Solve the rolling surface.** Subdivide the guides into short chords.
   Interpolate station planes using the oriented cross product of the
   two support normals. Intersect both signed offsets in each station
   and reuse the adaptive homogeneous fit above. At oblique ends,
   continue the contact calculation until the entire section brackets
   the cap. A temporary continuation of a support near its boundary
   only supplies solver evaluations. The original trims govern contact.
3. **Close the ends.** Intersect the fitted strip with each plane at
   fixed transverse parameters. Each rail has its own start and stop.
   Use each end curve on both the strip and the wall. At a partition,
   split the end curve, shorten or extend the shared seam and keep both
   face identities. Stitch the edited faces and validate the result.
4. **Check independently.** The [ridge test](../../cad/scene/openridge_wbtest.mbt)
   uses two roofs whose lower envelope is z = 6 − 0.5|x| − 0.04x²
   for −5 ≤ x ≤ 5 over 8 mm of length. Solve for the contact abscissa
   h = r m / √(1 + m²), where m = 0.5 + 0.08h. Integrate the circular
   arc to h and the parabola beyond. At r = 0.3 mm the boundary agrees
   with the integral of 353.306102190120 mm³ within 10⁻⁸ mm³. Repeat
   with a bowed ridge through STEP. Separately swap two rational
   cylindrical roofs and test both concave and convex joins.
5. **Compare feature orders.** [Cut at x = 4.75 and 5.25 mm](../../cad/scene/openrim_wbtest.mbt).
   At r = 0.3 mm, rounding before and after cutting differs in volume
   by less than 5 × 10⁻⁹ mm³ at each position. Compare both reconstructed
   ball centres and sample the two end curves before and after STEP
   transfer. At x = 5.25 the packaged open round has eight faces,
   18 edges and 90.829786759135 mm³. Updating the middle pole to
   7.65 mm and accepting the new path gives 90.852029211954 mm³.
6. **Review a changed path.** In the [native workbench](NATIVE_WORKBENCH.md#round-an-open-intersection)
   compare the old extent with each candidate. Require a choice on
   changes between an open chain and a loop even at equal path count.
   For a second cut at x = 4.75, check which side of y = 4 the strip
   follows. The two volumes agree within 10⁻⁹ mm³. A match between a
   face and its named fragments can suggest both candidates. It grants
   neither of them automatic replacement.

**Limits.** The ends need transverse terminations. A branch,
multiple seams across one end, or a contact beyond the usable support
requires another construction. The numerical tests cover the stated
cases and do not prove absence of every possible self-intersection.

#### Independent open round measurements

**The six unsplit STEP solids pass geometric validation.** Open
CASCADE 7.9.3 agrees with native readback to within 10⁻⁸ mm³ on all
six using adaptive volume integration. Use adaptive integration to
measure the small amount removed by the round. The fixed rule still
misses it by orders of magnitude.

1. **Reproduce the failure.** In `00bfa3f` the sharp, rounded and
   pole-edited crowns meshed successfully. All three failed
   `BRepCheck_Analyzer` with geometric controls and the exact method
   enabled. A UV line can cover the right locus at the wrong speed.
   On the round, comparing both representations at the same parameter
   gave a maximum sampled gap of 7.89 × 10⁻⁵ mm against 10⁻⁷ mm edge
   tolerance. Closest-point projection can hide this error.
2. **Keep one parameter.** The [writer](../../cad/scene/step.mbt)
   gives a cubic trace one normalized chord-length knot vector.
   Project its control polygon into a plane or fit in the incident
   spline chart with the [bounded pullback](../../cad/brep/sheet_refit.mbt).
   Subdivision retains the original stations. The fitted curves stay
   in the exchange file. The [native regression](../../cad/scene/openrim_wbtest.mbt)
   reads both trims of each trace and compares their lifted points
   with the written spatial curve at nine stations per span.
3. **Measure the original solid.** Read each STEP file with
   `STEPControl_Reader`, transfer all roots and check `OneShape()`.
   For each use of each edge, verify `SameParameter` and compare the
   3D curve with the lifted `CurveOnSurface` at 4097 uniform stations
   including both ends. All six returned one valid solid with no
   missing uses. `BRepAlgoAPI_Check` on the original solids with
   small-edge and self-interference checks enabled returned no
   faults or warnings. The largest edge tolerance remained 10⁻⁷ mm.
   Sampling alone cannot bound the gaps between stations.
4. **Separate integration from geometry.** Compare the fixed
   `BRepGProp::VolumeProperties` overload with the version taking a
   real relative tolerance, using closed shells only. The adaptive
   column uses 10⁻⁹. Repeating at 10⁻¹² left every displayed digit
   unchanged. A separate span-aware Gauss–Kronrod run at 10⁻¹²
   differed from native by up to 1.56 × 10⁻⁷ mm³ across these cases.

| Model | Native STEP, mm³ | Adaptive, mm³ | Fixed, mm³ | Max sampled gap, mm |
| --- | ---: | ---: | ---: | ---: |
| Cut crown | 90.829842570 | 90.829842569 | 90.828643440 | 5.32 × 10⁻⁹ |
| R = 0.3 | 90.829786759 | 90.829786753 | 90.800571651 | 6.39 × 10⁻⁸ |
| R = 0.3 after pole edit | 90.852029212 | 90.852029212 | 90.851582449 | 7.69 × 10⁻⁸ |
| Two cuts, north round | 20.338726524 | 20.338726518 | 20.337682033 | 7.74 × 10⁻⁸ |
| Two cuts, south round | 20.338726523 | 20.338726518 | 20.338457034 | 7.79 × 10⁻⁸ |
| Two cuts, both rounds | 20.338718789 | 20.338718780 | 20.337466337 | 7.79 × 10⁻⁸ |

The single round removes 0.000055811 mm³ by native readback and
0.000055816 mm³ by adaptive integration. For the sharp control put
X = x − 5 and Y = y − 4. Integrate the dome over [−2, 0.25] × [−3, 4].
Its volume is 90.918515625 mm³. Subtract the integral of
0.08(1 − X² − Y²) inside the clipped unit disk. The
[package verifier](../../scripts/verify_native.mbtx) checks the
result, 90.829842566879 mm³, on build, cold replay and STEP readback.
This independent integral applies only to the sharp control.

**Second writer.** Pass each original `OneShape()` through
`STEPControl_Writer` with `STEPControl_AsIs`. All six rewrites passed
the two Open CASCADE checks again. Reopen each original and its
rewrite using the packaged `moonmold-native-cad import-step`. Every
pair kept the same vertex, edge, face and shell counts, with no open,
nonmanifold or reversed mesh edges. Absolute differences between the
two native readbacks stayed below 2.1 × 10⁻¹² mm³ in volume,
3.9 × 10⁻¹² mm² in area and 4.1 × 10⁻¹³ mm in each centroid coordinate.
This checks transfer of the same six designs. It does not establish
reference recovery on independently authored parts.

**External partitioning remains limited.** Gmsh 4.15.2 meshed all
six original solids in 3D at a maximum size of 0.35 mm without
warnings. Intersecting the 0.3 mm round with a grid of boxes spanning
[2.917, 5.344] × [0.937, 8.117] × [−1, 11] mm is a different operation.
The 8 × 8, 16 × 16 and 32 × 32 sums were 90.829723303, 90.829760771
and 90.829762438 mm³. The finer grids still produced
`BOPAlgo_AlertAcquiredSelfIntersection` during intersection.
Use the original solid for volume checks. These results do not
establish reliable downstream Boolean partitioning.

### Vary the ball radius

Change the [cut crown](../../fixtures/kernel/open-rim.scene.json)
without redrawing its rails. Preserve the saved intersection, prescribed
radii and construction order. Only the scene retains editable intent.
STEP exchanges a trimmed B-rep and the viewport uses a derived mesh.

1. **Locate the stations.** The existing `VaryRadius` operation supplies
   values at 0, ½ and 1. The kernel also accepts `VariableRound` and
   ordered `RadiusLaw` stations. On an open path, use accumulated chord
   lengths between driving origins, including any cap extensions. On a
   loop, measure a turn from the saved pick in the first support's wire
   direction. The radii must agree across the seam. Equal values reuse
   the constant solver. The planar edge solver retains its own law.
2. **Construct the envelope.** Between adjacent values interpolate
   with 10u³ − 15u⁴ + 6u⁵. Both endpoint derivatives through order
   two vanish. Share first derivatives of the open driving planes
   at chord joins. Differentiate the two offset conditions and the
   moving plane to solve for centre velocity V. With signed radius r,
   every envelope normal n obeys n·V = −r′. The rational arc therefore
   has centre C − V rr′/(V·V). Joining the same contacts by an arc
   centred on C generally loses tangency.
3. **Fit and trim.** Split the fit at every station, including those
   inside a guide interval. Compare homogeneous sections with new
   solves between samples. Check the oriented radial normal at five
   points across each sampled section within 10⁻⁶. Reuse the cap
   intersections and sewing of the constant construction.
4. **Check an independent shape.** On the [parabolic ridge](../../cad/scene/canal_wbtest.mbt)
   prescribe 0.2, 0.55 and 0.3 mm. Solve for the transverse contact h
   on the parabola at each radius. Check the distance to the predicted
   sphere and the normal at 35 × 5 positions before and after STEP
   readback. Also move a closed loop's support, reject a mismatched
   seam and compare an equal law with the original boundary.
5. **Edit and replay.** The [workbench](NATIVE_WORKBENCH.md#vary-the-radius)
   preserves all three values when previewing a replacement path.
   The [interaction test](../../cmd/workbench/canal_wbtest.mbt) changes
   a chain to a complete loop, checks the draft, applies, refuses a
   jump at the seam, switches back to constant and undoes each edit.

**Packaged check.** Run the [native verifier](../../scripts/verify_native.mbtx)
on the extracted tools. For each row the saved-pick rebuild, workbench
download and extracted example produced identical STEP bytes. Open
CASCADE 7.9.3 reported one valid solid per file with exact geometric
checks enabled and no self-interference issues. Each had 18 edges and
36 uses with parameter curves. Use adaptive volume integration at
10⁻¹² for this comparison. The fixed rule returned 90.817210879 mm³
on the open crown, too coarse to measure the edit.

| Crown and radii in mm | Faces | Native STEP mm³ | Adaptive mm³ | Maximum sampled gap in mm |
| --- | ---: | ---: | ---: | ---: |
| Open · 0.12 / 0.25 / 0.16 | 8 | 90.829817789676 | 90.829817785476 | 5.61 × 10⁻⁸ |
| Loop · 0.12 / 0.25 / 0.12 | 9 | 273.518881030370 | 273.518881025603 | 7.47 × 10⁻⁸ |

The packaged workbench refused a 0.16 mm end on the loop and retained
both the saved scene and STEP bytes. Inspect the square and circular
end marks in the open example with the viewport set to isometric.

**Limits.** The driver coordinate differs from arc length on the
finished rail. At oblique ends a trimming plane can remove a portion
of the driver. Radial progression on loops and transverse end faces
on chains still apply. Local checks can detect sampled folds, but
they do not certify global clearance.

### Stop a round on a curved wall

The two rails of a rolling ball can reach different stations on one
wall. The [ridge](../../fixtures/kernel/wall-round.scene.json) ends
on a paraboloid. The [crown](../../fixtures/kernel/bore-round.scene.json)
loses part of its closed intersection to a cylindrical hole. Both
parts retain their original supports, wall and editable radius values.

1. **Find the ends.** Walk the common wire of the two sharp faces.
   At either tip recover the adjacent edges on the wall. Check that
   the path crosses the wall transversely. Continue to allow a straight
   partition between two coplanar end patches.
2. **Solve on the wall.** In the [kernel](../../cad/brep/openrim.mbt),
   continue each end until the sampled ball arc brackets the wall.
   At each transverse parameter solve for the station on the strip
   by safeguarded Newton iteration. Use the signed gap to the wall
   and the derivative along the strip. Check final membership on both
   surfaces and on the two original rim edges. Fit one shared end
   trace and use it in both loops. Clip the workbench highlight against
   the retained trims in the strip's own coordinates.
3. **Measure the ridge.** Put X = x − 5. The wall ends the material
   at y = 6 − 0.012X² − 0.008(z − 6)². Integrate this depth from
   z = 0 up to the circular fillet or the original parabola. Split
   at the contact and use 1,024 Simpson intervals on each piece.
   At R = 0.3 mm the [independent integral](../../cad/scene/endwall_wbtest.mbt)
   is 255.935886271102 mm³. The native and external readbacks differ
   from this result by less than 2 × 10⁻⁸ mm³.
4. **Keep STEP parameters aligned.** Before the change, the unrounded
   bore failed external geometric validation with a sampled gap of
   5.62 × 10⁻⁶ mm. The [writer](../../cad/scene/step_pcurve.mbt)
   now fits the wall's angle and axial height over the exported
   spatial knot intervals and checks the lifted values. A [test](../../cad/scene/openrim_wbtest.mbt)
   evaluates both serialized parameter curves at the same times as
   each 3D trace. The bore and taper tests each check eight traces.
5. **Replay the edits.** Change the [ridge radii](NATIVE_WORKBENCH.md#round-to-a-curved-wall)
   to 0.2 / 0.5 / 0.28 mm. Removing the round exposes three sharp
   paths. Undo restored both scene and STEP byte for byte. For the
   tapered variant change the crown cutter's top diameter from 2.4
   to 3 mm before picking the path. Use 0.12 / 0.25 / 0.16 mm for
   both holes. The [package verifier](../../scripts/verify_native.mbtx)
   checks native replay, topology and STEP readback for both stored
   fixtures.

**Independent check.** Open CASCADE 7.9.3 returned one valid solid
and no self-interference reports on each file. The last column uses
adaptive volume integration at 10⁻¹². All seven native imports had
zero open, nonmanifold or reversed mesh edges. The four rounded files
from the extracted examples matched the checked STEP files byte for
byte.

| Case | Faces / edges | Max sampled gap in mm | Native STEP mm³ | Adaptive mm³ |
| --- | ---: | ---: | ---: | ---: |
| Ridge | 8 / 17 | 4.72 × 10⁻⁹ | 255.956309535928 | 255.956309534556 |
| Ridge, constant | 9 / 21 | 4.72 × 10⁻⁹ | 255.935886283322 | 255.935886251833 |
| Ridge, variable | 9 / 21 | 6.76 × 10⁻⁸ | 255.922420511652 | 255.922420483729 |
| Bore | 9 / 24 | 5.78 × 10⁻⁹ | 246.916677438211 | 246.916677460942 |
| Bore, variable | 10 / 26 | 1.76 × 10⁻⁸ | 246.916647805275 | 246.916647835020 |
| Taper | 9 / 24 | 5.23 × 10⁻⁹ | 240.800976724082 | 240.800976756584 |
| Taper, variable | 10 / 26 | 7.47 × 10⁻⁸ | 240.800950336500 | 240.800950356390 |

**Limits.** Each section needs a unique transverse crossing in its
end interval. Bracketing and fit checks are numerical. Branches,
grazing endpoints, folded walls with multiple crossings and a curved
end split across several faces remain outside these checks.

### Repair a split spatial round

1. **Make a change with two possible outcomes.** In the
   [saddle](../../fixtures/kernel/split-rim.scene.json), put X = x − 2
   and Y = y − 2. The gap above the plate is
   0.2 − 0.1((X² − 1)² + Y²) mm. Drop the middle pole by 14/15 mm.
   Its quartic by quadratic basis has value 3/16 at the centre.
   The gap there goes from 0.1 to −0.075 mm while staying positive
   at (±1, 0). The original closed path divides into two.
2. **Check the dependency before replacing the model.** Compare
   complete sharp paths on the same pair of named faces. A change
   in count requires review even if the old witness still lands on
   an edge. Reject a lost witness during ordinary kernel replay.
   When fitting the 0.08 mm band across the original bend, subdivide
   a span if its interpolated control weights lose positivity.
   Keep the original contact and residual checks on each smaller span.
3. **Review and apply.** [Project the previous path](../../cmd/workbench/rim_review.mbt)
   over the changed part. Offer either successor and removal. Rebuild
   the whole draft for each preview. Applying the chosen preview adds
   one entry to history. [Exercise](../../cmd/workbench/splitrim_wbtest.mbt)
   cancellation, reopening, undo, redo, a second round and the reverse
   merge. When the other support disappears, offer removal and
   cancellation with no replacement paths.
4. **Measure which side survived.** Both paths have owners
   `plate/top` and `saddle/top`. The packaged workbench returned
   61.425697308172 and 61.425697307849 mm³ after STEP readback.
   Both results had 10 faces and 20 edges. Neither volume nor edge
   count identifies the selected side. [Check the band](../../cad/scene/splitrim_wbtest.mbt)
   against both supports and test its position on either side of
   x = 2 mm after exchange. Rounding both yields 12 faces, 24 edges
   and 61.425591782523 mm³. All three imports had zero open,
   nonmanifold or misoriented edges. During both previews, downloads
   matched the original scene and STEP byte for byte.
5. **Rebuild a later cut.** From the same initial round, remove the
   part beyond x = 3.2 mm and translate by (13, 7, 0) mm. Repeat the
   pole edit. Recover the full paths on the stock before cutting.
   Preserve the tool and placement, then replay the cut in each
   preview. After STEP import the left choice has 22 edges and
   49.507396412456 mm³. The right choice intersects the tool and
   has 23 edges and 49.507491577364 mm³. Both have 10 faces.
   Check the right choice's cut plane at global x = 16.2 mm.
   The review follows successive rounds on the stock side of cuts,
   feature names and rigid placements.

See the [workbench steps](NATIVE_WORKBENCH.md#repair-a-split-round).

### Replay dependent rounds

1. **Find the operation in the source.** Walk the stock from the
   earliest round to the latest. For each named constant or variable radius
   fillet, retain the placement, later cutters and a way to replace
   just that operation. Draw the visible spline bands with the same
   numbers as their radius controls. Keep IDs and picks in the
   existing scene contract. Numbers are local to this revision.
2. **Replay the changed stock.** Rebuild the sharp input for each
   operation before resolving its pick. Start a draft on the first
   changed path. A choice updates the stock for the next round.
   Show this intermediate solid in the current operation's frame.
   Revisit subsequent picks on the changed stock even if a point
   survives on a loop whose extent has changed. Keep earlier choices
   visible and discard downstream previews when a choice changes.
3. **Commit one result.** Enable Apply only after compiling the
   complete scene. During review and after one undo, the saved scene
   and STEP matched the originals byte for byte on the two-loop
   saddle. Cancel preserved redo in the [open-chain test](../../cmd/workbench/rounds_wbtest.mbt).
4. **Check identity separately from material.** Use the
   [workbench walkthrough](NATIVE_WORKBENCH.md#revise-two-rounds-together).
   On the [two-cut crown](../../fixtures/kernel/both-open.scene.json),
   changing the first radius to 0.16 mm kept the second at 0.3 mm.
   STEP readback gave 10 faces, 24 edges and 20.338724324057 mm³.
   Undo, remove the west cutter, preview each alternative and keep
   `round-2`. The result had 8 faces, 18 edges and 90.829786759135 mm³.
5. **Test the opposite history.** On the [saddle](../../cmd/workbench/splitrim_wbtest.mbt),
   round both lobes and raise the middle pole to merge them. Keeping
   `fillet` or `round-1` resulted in different native histories but
   byte-identical STEP files with 9 faces, 18 edges and
   61.866470001683 mm³. All four exports in steps 4 and 5 passed
   Open CASCADE 7.9.3 geometric, short-edge and self-interference
   checks on the unpartitioned solid.

**Limits.** The walkthrough exercises two successive operations on
one stock chain. It does not establish simultaneous blending where
strips collide or recovery across a renamed operation.

### Repair rounds inside cutters

1. **Find each operand.** The [pair of pockets](../../fixtures/kernel/cutter-pair.scene.json)
   has two inverted saddle tools in a translated blank. Walk the stock
   and each cutter before visiting the downstream round. Retain a
   replacement function for the specific tool slot. Match operations
   by producer name and saved pick. Tool numbers only orient the user.
2. **Keep frames distinct.** In the [workbench](NATIVE_WORKBENCH.md#repair-a-cutter)
   edit the second saddle's centre pole. The local point (2, 2, 1.7)
   maps to (21, 10, 5.3) mm. Show the path on the local tool. Show
   the rebuilt part in its world placement without the cutter overlay.
   Never preview the next cutter as though it were the previous result.
   Only offer the finished part after all choices compile.
3. **Account for removed material.** The blank measures 12 × 6 × 4.5 mm.
   Each 4 × 4 tool has a 0.5 mm collar outside the entry face. Subtract
   the two standalone tool volumes less 8 mm³ each from 324 mm³. For
   the right-hand choice the tools measure 61.866470001683 and
   61.425697307849 mm³. The [test](../../cmd/workbench/cutter_wbtest.mbt)
   checks this calculation within 10⁻⁸ mm³ and compares the untouched
   first tool with its original source.
4. **Replay both choices.** Lower both poles in one draft. Select the
   left loop on the first cutter and the right loop on the second.
   Verify the complete part before applying. Test backtracking by
   removing the first round instead. One undo restores both tools.

| Packaged STEP readback | Faces | Edges | Volume, mm³ |
| --- | ---: | ---: | ---: |
| Original pair | 22 | 48 | 216.267059997 |
| Second tool revised | 23 | 50 | 216.707832690 |
| Both tools revised | 24 | 52 | 217.148605385 |

All three gave one valid solid in Open CASCADE 7.9.3 with no reported
short edges or self-interference. Scene and STEP downloads during
preview and after undo matched the original bytes. These cases cover
two disjoint cutters. They do not establish recovery when cuts meet
or remove the rounded strip from the result. New explicit picks in a source edit are validated
by the normal scene compiler.

### Review every configuration

**Next product milestone.** Give a designer a single review of all
sizes after a change. Run the [batch compiler](#v34-spatial-sketches-and-batch-compilation)
on each affected row, show the first changed owner and the material
difference, and open the failing geometry directly. Preserve the
applied size until the user accepts a valid set of changes. Test the
same edit through the workbench and AI. Use an adjacent thickness in
place of the correct STEP copy as a negative control. The separate
independent reader trial exercised nine such rejections.

The port already lists browser controls for
[configuration commands](https://github.com/bobzhang/solidcraft.mbt/blob/ca2ba91e57ea9e16237c374edf1b4f38e388f3f8/PARITY.md#L441-L454)
and [variant inspection](https://github.com/bobzhang/solidcraft.mbt/blob/ca2ba91e57ea9e16237c374edf1b4f38e388f3f8/PARITY.md#L498-L530).
Separately measure the share of edits with a correct
result, an explicit refusal or an unexplained discrepancy. Count a
silent change to a different hole as a failure even at equal volume.

Start a comparison by changing one dimension. In the
[small pocket](#closed-sections-between-independent-knot-spans)
a wrong empty intersection lost the whole result. That failure
comes before adding another construction command. [Two small pockets](#changing-both-surface-coordinates)
now retain separate choices when the support speed and cutter depth
change together. Bring the [split round review](#repair-a-split-spatial-round)
into the size table so each affected row retains its own applied
selection until the user has reviewed the changed paths.

Then make the result inspectable while editing. SolidCraft.mbt
lists [control net checks and zebra analysis](https://github.com/bobzhang/solidcraft.mbt/blob/ca2ba91e57ea9e16237c374edf1b4f38e388f3f8/PARITY.md#L498-L530)
on the page. For MoonMold, show the failing size, the changed
boundary and the residual on the affected seam together. Keep the
last applied size labelled separately during a failed preview.
Use the same selection and measurements for manual and AI revisions.
An inspection overlay must never decide whether two solids intersect.

The kernel exercises a quartic two-lobe sheet. The workbench and AI
exercise a nine-height network. Expose the quartic control net in
that same editor. Extend the two-chart references on closed solids
to independently editable open sheets.

The [hollow handle with a thumb recess](#first-contact-inside-a-hollow-handle)
exercises construction, failure, repair and delivery together.
The [linked version](#follow-an-edge-on-another-part) keeps the lower
guides on the plate through position and length changes. A notch
splits one guide and stops the update. A designer can rebind a
resolvable guide, preview the result and cancel without changing
the model. Repairing a file that opens with a broken link still
requires revising its source.

## v31 construction record

### Typed inputs and compilation

The native v3 form `["Freeform", construction]` accepts the
[construction variants](../../cad/brep/freeform_build.mbt). Wrap it in
`Feature` for stable ownership. A section is an ordered, closed array
of rational curves. Its first vertex defines the seam. Align seam
positions and orient profiles counterclockwise looking back along
the direction of travel. The compiler keys the complete construction
by value. A failed solve reports the producer path.

- `Through(parameters, sections, guides)` interpolates entire profiles.
  With unequal edge counts the union of normalized edge indices
  preserves corners. Guides are optional, one per resulting vertex.
  Each must meet every corresponding section at its station.
- `Spine(parameters, sections, curve, x, twist, tolerance)` takes local
  XY sections. An initial transverse X direction sets orientation.
  Successive tangent rotations carry the section without a Frenet
  flip at an inflection. Apply absolute twist in degrees over the
  unit interval. Include all stations and rail knots, refining where
  quarter, half or three-quarter checks miss the target controls by
  more than the supplied tolerance in mm. A constant section is a
  sweep. Different sections produce a centreline loft.
- `GuidedSpine(parameters, sections, guides, curve, x, twist, tolerance)`
  first fits a Gordon network in local XY. Both the local guides and
  profiles must stay at z = 0. Transport the walls together using
  every wall's knot breaks, including those introduced by a remote
  guide.
- `NetworkPad(u, sections, v, guides)` uses the full Gordon surface,
  closing a monotone graph to the datum. Open networks are also
  available directly as `@nurbs.network`.
- `SheetSkin(sheet, distance, tolerance)` and `Sewn(faces)` retain the
  open-sheet construction until the requested material operation.

[Curve compatibility and construction](../../cad/nurbs/construction.mbt)
use degree elevation, knot insertion and a tridiagonal solve for
natural C2 interpolation. The Gordon sum adds the two interpolated
families and subtracts the crossing grid once. For each direction,
place the curves and cubic cardinal functions over a common denominator.
Multiply numerator and denominator by the missing positive weight
functions span by span using Bernstein products. Reuse identical
weight functions. The two directions may have different bases.
Check both whole families between crossings. For a matched boundary, solve clamped
endpoint rows in homogeneous coordinates to match position and up to
two derivatives. This supplies a parametric form of G0/G1/G2.
Retain rational weights when lofting. Preserve lines, quarter arcs
and polynomial cubic spans. Keep other weighted and higher degree
boundaries as rational B-Rep edges, including through STEP.

### Follow an edge on another part

In the [linked handle](../../fixtures/kernel/linked-handle.scene.json)
the designer owns the cross section. The plate determines where the
handle sits and how far it extends. Editing the two parts separately
would leave two copies of each seating edge to keep aligned.

1. **Keep the source.** A `vectie.moonmold.guided-assembly.v1`
   document contains `schema`, an unchanged native v3 scene in
   `source` and a nonempty `links` array. Each link names a target
   occurrence, a feature and a one-based guide in its authored
   `Through` list. Choose two persistent references on the driver,
   an `edge` and its incident `start` vertex. Both require unique
   ownership. An edge slot alone specifies neither identity nor
   direction. The original scene and drawing-plan v1 retain their
   existing contracts.
2. **Resolve the dependency.** [Scene lowering](../../cad/scene/guide_link.mbt)
   visits driver occurrences first and caches their engineering
   boundaries for the current resolution. Map the directed curve
   into the loft frame. Resolve before applying a shell or detail
   downstream. Refuse cycles, duplicate bindings, presentation
   drivers and missing or ambiguous topology. Do not silently pick
   one fragment, reverse an edge or use the previous body.
3. **Preserve the profile.** At parameter t the displacement is
   the new anchor point minus the authored point. Use the lowest
   linked guide number as anchor. Translate each profile at its
   station. Apply the [same displacement](../../cad/nurbs/follow.mbt)
   to the full rational curves on a common denominator. Check
   all additional links over every knot span. This rule keeps
   profile dimensions and orientation. Widening the plate so
   the anchors disagree requires a profile edit.
4. **Rebuild and deliver.** Exchange retains the unresolved input
   in `model.scene.json`. For drawings put that same document in
   `scene` of `vectie.moonmold.drawing-plan.v2`. The saved plan
   keeps both links. A STEP reader gets the resulting geometry.
   Reopen the native source to edit its relationships.

Run with a fresh parent directory and the release executable.

```sh
moon build cmd/native_cad --target native --release --strip
cad="$PWD/_build/native/release/build/cmd/native_cad/native_cad.exe"
mkdir -p .tmp
out=$(mktemp -d .tmp/linked-XXXXXX)
moon run scripts/verify_handle_clearance.mbtx "$cad" "$out/check" --linked
```

Only the plate changes in these four revisions. Guides 1 and 7
run from bottom to top on its back face. The middle profile stays
at half length. Rebuild the recess and 5.01 mm shell each time.

| Revision | Plate shift Y (mm) | Length (mm) | Handle centroid Z (mm) | Handle volume (mm³) | Plate volume (mm³) | Drawing section Y (mm) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| F | 0 | 100 | 50 | 57860.534994 | 8000 | −2.5 |
| G | 3 | 100 | 50 | 57860.534994 | 8000 | 0.5 |
| H | −3 | 120 | 60 | 69387.702837 | 9600 | −5.5 |
| I | 0 | 100 | 50 | 57860.534994 | 8000 | −2.5 |

In each revision check the 40 × 2 mm stock section, centroid by
symmetry, both BOM rows, the named detail and the three drawing
pages. Reopen the STEP and compare both volumes. Returning to F
restored the identical STEP bytes. Open CASCADE independently
read and rewrote each assembly as one valid root. Maximum absolute
volume difference from the sum of both parts was below 0.0000003 mm³.
Cut a notch from Z = 45 to 55 mm through the right seating edge.
The split identifies `grip/handle guide 1 from plate` before export.

The [scene tests](../../cad/scene/guide_link_wbtest.mbt) also drive
two successive lofts from a bowed edge through a 35° frame and
a translation. Check positions between stations, reverse component
order and reject incompatible anchors. The [curve tests](../../cad/nurbs/follow_test.mbt)
check positions and tangents with different weights and nearby
knots. Parameters follow the directed source curve. There is no
arc-length remapping, frame transport, automatic resizing of a
profile or implicit attachment to a spine. The workbench uses the
same resolver for a manual pick and a suggested pair of endpoints.

### Size a linked assembly

Run the linked-handle check above. Inspect `sizes.json` and
`results.json` in its output directory. The table uses
`vectie.moonmold.configurations.v2` with a guided assembly as
`source`. Each row uses the existing named settings. In a v2
result the successful row's `scene` still contains the authored
loft and links. Pass it directly to exchange, history or the scene
field of a v2 drawing plan. The [compiler](../../cad/scene/configurations.mbt)
evaluates the links after applying settings. Native v3 scenes
continue to use the original v1 table and result.

1. Place the plate 3 mm lower. Set `plate/base` height to 120 mm
   in the row named `long`. Measure the handle centre at Z = 60 mm.
2. Try 44 mm width instead. Guide 7 conflicts. Emit the error
   without a scene. Keep the most recent successful generation.
3. Repeat `long`. Six exact instructions are reused and zero
   executed in the incremental compiler. Link resolution still
   evaluates the plate to obtain its edges. An empty row restores
   the complete source, including its 100 mm length.
4. Use the first result for revision H. Compare against a direct
   edit. Check the two BOM volumes and both lengths in SVG, DXF
   and PDF. The plate measures 120 mm. The shell extends beyond
   both end stations and measures 121.243 mm overall. At 100 mm
   the corresponding shell length is 101.486 mm. All three sheets
   remain review outputs.

### Edit guides and configurations in the workbench

For current builds, use the [native table](#author-a-size-in-the-native-table).
The browser trial below describes the earlier implementation preserved
in Git history.

The operations below use the [linked handle](../../fixtures/kernel/linked-handle.scene.json).
For the controls see [the walkthrough](../EDITABLE_DESIGN.md#drive-a-loft-from-another-part).
Run the [browser test](../../ui/rabbita-moonmold/browser/tests_parametric_browser_test/guide_assembly.mbt)
with a local operator build and Chromium.

```sh
MOONMOLD_GUIDE_TRIAL=1 node --test tests/parametric-browser.test.mjs
# With local Ollama and qwen3:4b-instruct
MOONMOLD_GUIDE_TRIAL=1 MOONMOLD_FACE_AI=1 node --test tests/parametric-browser.test.mjs
```

Use the trial directory printed by either command as `$trial`.
After building the [native executable](#follow-an-edge-on-another-part)
run the delivery check on those downloads.

```sh
out=$(mktemp -d .tmp/workbench-XXXXXX)
moon run scripts/verify_handle_clearance.mbtx "$cad" "$out/check" --workbench "$trial"
```

1. **Keep the input editable.** The [scene editor](../../cad/scene/guide_editor.mbt)
   applies one typed change to the source or one named row. Selection
   and copying reuse the batch compiler's overrides. A shared binding
   must resolve in the selected row and the original. Other rows can
   still fail independently. Run `configure` to check all of them.
2. **Choose direction explicitly.** Release guide 1, save and reopen
   the history. Pick the right rear plate edge from Z = 0 to 100 mm.
   Preview and restore the link. A plain native v3 scene with a named
   through loft can acquire its first link before other edits.
   The [picker](../../ui/rabbita-moonmold/browser/workbench_design_parametric/topology_picker.mbt)
   checks both owners and incidence before enabling preview.
3. **Resolve an optional suggestion locally.** Translate one request
   into six coordinates. Require one ordered pair of endpoints within
   0.0000001 mm on the selected part. Two arcs sharing both ends
   require a manual pick. The model can highlight an edge. Only the
   user can preview and apply it. Save the resolved references so
   replay needs neither a model nor the original screen.
4. **Try a change and recover.** Copy the original to `long`. Change
   the plate height to 120 mm without shifting it. Cancel a switch,
   try 44 mm width and verify the guide 7 conflict leaves the original
   intact. Select `long`, undo and redo. In both languages compare
   the original bounds with the preview before applying.
5. **Check the handoff.** Compare the downloaded active scene with
   the native result for `long`. Both have two links. The plate
   volume is 40 × 2 × 120 = 9600 mm³. The handle centroid is at
   Z = 60 mm and its measured volume is 69387.702837 mm³. Exchanging
   the active scene and the evaluated review scene gives identical
   STEP files. Save the design for revision history.
6. **Draw the applied size.** Use the [drawing controls](../../ui/rabbita-moonmold/browser/workbench_design_parametric/guide_drawing.mbt)
   to specify one face and a section at 34.375%. Compare both
   downloads. Pass the workbench plan for K directly to the drawing
   compiler. Check the source, revision, named face, 112 handle and
   26 plate entities, bill of materials and three sheets against
   the original J. The plate grows from 100 to 120 mm and the
   overall shell from 101.486 to 121.243 mm. Check the dimensions
   and volumes in SVG, DXF and PDF. The section stays at −2.5 mm.

The English desktop and Chinese touch trials with local
`qwen3:4b-instruct` produced equal active scenes, configuration
tables, evaluated snapshots and drawing plans. Reopening each v23
history restored the selected row and both edge directions. The
drawing compiler resolved the chosen face. Both three-page PDFs passed
qpdf. All six SVGs parsed and ezdxf reported no errors on six DXFs.

| Revision | Plate length mm | Grip Z centre mm | Native assembly mm³ | Open CASCADE assembly mm³ |
| --- | ---: | ---: | ---: | ---: |
| J | 100 | 50 | 65860.534994099 | 65860.534993814 |
| K | 120 | 60 | 78987.702837446 | 78987.702837267 |

Two STEP files were checked. Gmsh 4.15.2 and the direct Open CASCADE
reader both use the same underlying kernel. Gmsh gave the expected
plate volumes and Z centres. Its default mass calculation for the grip
was lower by 0.080392 and 0.099780 mm³ respectively. The last column
uses `BRepGProp` volume integration at 1e−10 on the whole imported
assembly. Each file transferred as one valid root and could be
written again. Compare against the sum of both native volumes.
These measurements do not establish a general integration tolerance.

The inspector exposes named stock and thickness settings one at a
time. Opening a table starts on the original. A saved design replays
the active row. Editing other feature recipes in the linked inspector,
automatically selecting a fragment of a split edge and inferring
design intent from a STEP body remain out of scope for this test.

### Editable sheets

1. Build an [open support](../../cad/brep/sheet_recipe.mbt) using
   `Net`, `Rule`, `Extrude`, `Turn`, `Fill`, `Loft` or `Network`.
   A signed turn carries the generating curve around the supplied
   axis through its origin. Rational quadratic spans each cover at
   most a quadrant. Evaluate the result directly with `Sheet::build`.
2. `Trim` takes a normalized rectangle. `Untrim` returns to the input
   of that crop. `Extend` continues end spans. `Swap` exchanges U and
   V. `Match` takes the new sheet, previous sheet and order.
   `MatchBoundary` also accepts explicit sides, reversal and scale. `Offset`
   uses the same normal-distance fit as thickness.
3. To retain an open boundary while changing stock, wrap the sheet
   in [SheetSkin](../../fixtures/kernel/sheet-skin.scene.json). The
   configuration table can change its thickness. For a closed shell
   pass a list of name, sheet and orientation triples to
   [Sewn](../../fixtures/kernel/sector.scene.json). Use each name
   once. Opposite uses of a shared edge must agree. A missing wall
   rejects the result before exchange.
4. The six-sheet example has inner radius 3, outer radius 5, height
   6 mm and angle 90°. Its volume is 24π mm³. MoonMold returned
   75.3982236862 mm³ before and after STEP. Open CASCADE returned
   75.3982236461 mm³. Trimming the 6 × 2 wall to 60% by 50% and
   thickening it by 1.5 mm yielded 5.4 mm³ in both readers.

An open sheet alone carries no solid volume. Sewing expects whole
matching edges and one closed shell. Split a circular wrap into
patches with distinct end vertices before sewing. Both forms of
restoration require the source recipe.

### Restoring a single sheet loop

The test for this change is a cover with a vent and a drain. A designer
needs to close the vent, raise the crown and reopen the vent. Repeating
the original cut in world coordinates can put it in a different place
on the revised cover. Store the loop in the surface coordinates and
give it an identity independent of the wall faces it produces.

1. **Capture the design.** [Bound](../../cad/brep/sheet_loops.mbt)
   adds named wires to a sheet. Their rational curves have poles
   (u, v, 0) in the normalized chart. One optional outer wire replaces
   the natural perimeter. Restore takes a name. Restoring the rim
   brings back the full perimeter and retains the holes. Resolve the
   active set before validating containment. Reject a missing name,
   open or crossing wires, touching holes and islands inside holes.
2. **Construct the face.** For each [trim](../../cad/brep/lift_trim.mbt),
   find the intersections with the knot lines. Substitute the weighted
   UV coordinates into the tensor Bernstein basis on each span. Keep
   the resulting pieces in one spatial spline. A knot crossing should
   never renumber a wall. Compare the UV and 3D curves at the same
   parameter, including on a 180° turn. Use `Sheet::face` for inspection.
   `Sheet::build` refuses to discard a live trim.
3. **Build the solid.** Lift each active wire onto both aligned
   supports. Rule the walls between corresponding edges and orient
   both caps for the sign of the normal thickness. Retain the opening
   name in each wall source. [Sewing and replay tests](../../cad/scene/sheet_loops_wbtest.mbt)
   also close a perforated box from separate sheets and compare STEP
   bytes after undoing a network change.
4. **Edit and replay.** On the [cover](../../fixtures/geometry/panel.design.json),
   select **Edit profile**. Drag L1 or a vertex of L2. Edit width,
   position or edge type in the corresponding drawer. Positions are
   percentages from the lower left. The [editor](../../ui/rabbita-moonmold/browser/workbench_design_parametric/panel.mbt)
   lowers ellipses, straight segments and smooth cubic outlines to the
   same recipe. Restore preserves the inactive profile. Removing it
   retires its number. The AI offers one typed height, thickness,
   restore or re-trim edit for review. A conflict names both loops
   and disables preview until corrected.
5. **Verify independently.** The [sloped plate](../../cad/brep/sheet_loops_test.mbt)
   has area 100 mm². An oblique rim leaves 64, the slot removes 4
   and the circular UV opening removes π. Restoring just the slot
   leaves 64 − π mm². The [half cylinder](../../fixtures/kernel/trimmed-sheet.scene.json)
   uses a hole across the middle knot. Its two cutouts and the skew
   outer boundary leave 144.93689287 mm². The signed −1.5 mm wall
   yields 201.10586850 mm³.

Run `native_cad sheet-face RECIPE OUTPUT.json` with the sheet argument
of `SheetSkin`. The `moonmold.sheet-face.v1` report pairs each oriented UV
loop with its space curves, includes the support and gives the remaining
area in mm². The empty name denotes the natural perimeter. Pass the
whole scene to `exchange` for the thickened solid.

The independent trial used seven active sets on each of two sloped
plates and 90° and 180° cylindrical panels. Integrate the retained
angular width along the cylinder axis using the rational quarter-circle
angle. For radius R, signed radial thickness d and area A the reference
volume is A × |d| × (1 + d/(2R)). Maximum area error was below
5 × 10⁻¹² mm². Maximum volume error on the plates was below 10⁻¹² mm³.
Normal fitting at a 0.001 mm target gave a maximum cylinder volume
error of 0.009894 mm³. Open CASCADE accepted all 28 solids with
volume differences below 10⁻⁷ mm³ from MoonMold. All 56 original
and rewritten STEP imports had zero boundary, nonmanifold and
misoriented edges. These figures measure different error sources.

The second trial started with the workbench cover and varied the
horizontal placement and active set at four thicknesses, ±1.2 and
±2 mm. For the 48 × 30 mm cover, write z = 6 + f(u)(2 + f(v)),
where f(s) = (3t − t³)/2 and t = 2 min(s, 1 − s). Differentiate
this graph independently. Integrate the normal Jacobian
1 − 2Hh + Kh² from h = 0 to the signed thickness, taking the
absolute volume. H and K are the mean and Gaussian curvatures.
Integrate the graph area element times this result over the rectangle
less the ellipse and four cubic segments. Doubling the boundary
quadrature from 4,096 to 8,192 steps changed the volume estimates
by less than 0.000001 mm³.

| Fit target | Largest volume difference from ideal, 28 covers | Largest difference from Open CASCADE |
| --- | ---: | ---: |
| 0.005 mm | 1.429335 mm³ | 0.00000233 mm³ |
| 0.001 mm | 0.087220 mm³ | 0.00000233 mm³ |

The coarser fit missed the trial's 1 mm³ volume check despite
passing exchange. The [panel editor](../../ui/rabbita-moonmold/browser/workbench_design_parametric/panel.mbt)
now specifies 0.001 mm. The original cover at X = 32% has reference
volume 1,586.768132 mm³. Its fitted volume is 1,586.815462 mm³.
The [regression](../../ui/rabbita-moonmold/browser/workbench_design_parametric/panel_wbtest.mbt)
checks this individual case to 0.1 mm³. All 56 covers passed in
Open CASCADE. Both sets of original and rewritten files reopened
with closed, consistently oriented meshes. The measurements apply
to these inputs only.

The open panel uses one regular chart with disjoint openings.
The profile editor starts from a rectangular nine-height network.
An arbitrary imported face lacks the original named recipes.

### Moving an opening across a periodic seam

Start with the [editable sleeve](../../fixtures/geometry/sleeve.design.json).
Its oval crosses the right edge of the sketch. Change **L1 X %** from
105 to 95 to move the opening through the seam. Compare with 5,
which represents the original position one wrap earlier. Then change
the middle radius, restore L1 and trim again. The 3D result should
have one continuous hole and no internal wall at either chart edge.

1. **Identify the wrap.** A rectangular sketch defines the end
   circumference and axial length. The [workbench](../../ui/rabbita-moonmold/browser/workbench_design_parametric/sleeve.mbt)
   turns a straight or quadratic meridian through 360° about Z at
   the rectangle centre. Its signed middle radius change holds the
   ends fixed. An oval or outline carries its original unwrapped
   coordinates. X measures the rational curve parameter, so equal
   steps need not span equal angles. The UI draws and picks copies
   modulo one. A typed AI edit may change the middle radius, signed
   thickness or the active state of one loop.
2. **Split the actual domain.** [Check the control rows](../../cad/brep/periodic_sheet.mbt)
   for a shared rational rail in U or V. Orient the V case without
   reversing the normal. Test each hole against its neighbours one
   period away. Choose a pair of cuts avoiding extrema and vertices,
   then split the rational edges at every crossing. Sort crossings
   by height and join only the surviving seam intervals. The two
   bands also work when a single cut intersects several openings.
3. **Assemble the part.** Fit the normal offset once on the entire
   support. Reuse the partition of the source on the offset. Keep
   the original producer label on each wall segment. Internal seams
   have an empty label and generate no wall. With `Swap`, a reversed
   turn or negative thickness, the retained side follows the surface
   normal. [Tests](../../cad/brep/periodic_sheet_test.mbt) check area,
   volume, paired parameters, gap-free meshes and conflicts between
   neighbouring copies. Integrate a complete ray at each boundary
   sample and refine within each knot interval. Cutting the ray
   before finding the intervals caused a moving discontinuity in
   the quadrature for an off-centre seam.
4. **Reconnect an exchanged copy.** Given the original single-part
   recipe and a rewritten STEP file, [compare](../../cad/scene/sheet_recovery.mbt)
   the orientation, knot vectors, support poles, weights up to common
   scale, outer wire and every opening. Permit cyclic wire starts and
   reordered faces or holes. Each unchanged face must match exactly
   one unused counterpart. Compare remaining face groups as described
   below. A mismatch identifies the source labels for repair
   and does not publish a revision. On success, restore a named hole
   in the original recipe and rebuild. Inspecting a STEP copy leaves
   both inputs unchanged.
5. **Check against independent quantities.** Sweep the centre through
   seven positions on each of four sleeves. Use positive and negative
   turns, a transposed cone and a quadratic barrel. The second opening
   is a rectangular slot across the other seam. Compute angular widths
   from the rational quarter-circle angle including whole turns. For
   axial position 8v and radius r(v), let L = √(64 + r′²). The area
   per unit angle and unit v is rL. Integrate the normal Jacobian
   with principal curvatures −8/(rL) and 8r″/L³ and account for the
   sign of the turn and the transpose.

| Measurement over 28 parts | Result |
| --- | ---: |
| Maximum area difference from independent integration | 1.43 × 10⁻⁹ mm² |
| Maximum volume difference before restoring the hole | 0.03959 mm³ |
| Maximum volume difference after restoring the hole | 0.04056 mm³ |
| Open CASCADE valid, transferred and written | 28 of 28 |
| Maximum volume difference between readers | 3.76 × 10⁻⁸ mm³ |
| Original and rewritten STEP reads with closed, oriented meshes | 56 of 56 |
| Reordered face positions recovered by correspondence | 464 |

6. **Replay the edit in the workbench.** In the [browser test](../../ui/rabbita-moonmold/browser/tests_parametric_browser_test/sleeve.mbt)
   the English desktop used a local Qwen suggestion to set the middle
   radius change to 1 mm. The Chinese touch session entered the same
   dimension manually. Both reopened the saved design, measured
   1,952.3343 mm³ and downloaded the STEP file. Under **Edit profile**,
   **Check STEP copy** matched all 14 faces of the single part and
   displayed the six segments of L1. Resetting the radius change to
   zero cleared the match and the old copy failed the next check.
   Rebuilding the 84 earlier open sheets reproduced every STEP file
   byte for byte. The largest volume change was below 8 × 10⁻⁹ mm³.

Try the [barrel](../../fixtures/kernel/periodic-sleeve.scene.json) with
the native executable. Supply a new path for each output. The same
commands work with the re-export from a second reader.

```sh
src=fixtures/kernel/periodic-sleeve.scene.json
native_cad exchange "$src" barrel
native_cad recover-sheet "$src" barrel/model.step faces.json
native_cad restore-sheet "$src" barrel/model.step round revised.scene.json
native_cad exchange revised.scene.json restored
```

The original barrel has area 496.977858 mm² on the trimmed support.
Restoring the oval changes the solid volume from 394.967131 to
407.890405 mm³. The slot remains. For open-surface inspection,
pass the sheet argument of `SheetSkin` to `sheet-charts`. The
`moonmold.sheet-charts.v1` result gives each chart's support,
parameter curves, paired space curves and segment labels. Axis 1
maps (u,v) to (start + u/2,v), axis 2 to (1 − v,start + u/2).
Reduce the periodic coordinate modulo one. Axis 0 is the original
open chart.

**Limits.** A periodic opening must be contractible, avoid its
translated copies and stay off the axial ends. This barrel has one
closed direction with natural end rims. For a custom outer wire see
[spiral strips](#cut-a-spiral-across-multiple-turns).
Reconnection needs the matching design in the same coordinates. A shifted part or an unresolved change of parameters
requires repair. The checked correspondence links
one design to its copy. A STEP file on its own supplies no history.

### Recovering an opening after a face split

Changing where one wall is divided should leave the opening editable.
The [sleeve design](../../fixtures/geometry/sleeve.design.json) and
the [divided copy](../../fixtures/kernel/split-sleeve.scene.json)
use the same curved meridian and aperture. The second divides one
quadratic arc in homogeneous coordinates. It has 15 faces. The
original has 14. To reproduce the check, export the divided copy.

```sh
native_cad exchange fixtures/kernel/split-sleeve.scene.json divided
```

Open the sleeve design and select **Edit profile** → **Check STEP
copy**. Select `divided/model.step`. The workbench reports **14 → 15**
and lists seven distinct faces for L1. Restore L1. All seven segments
belong to that one opening. The original radius, thickness and edit
history remain in the design. Set `MOONMOLD_SPLIT_STEP` to the absolute
STEP path for the corresponding desktop and touch browser test.

1. **Keep exact pairs.** Match unchanged faces first. The original
   `moonmold.sheet-recovery.v1` shape and ordering remain available
   for a bijection. Collect unmatched faces from both bodies.
2. **Check the entire support.** Invert opposite corners of a child
   [patch](../../cad/brep/sheet_partition.mbt) on a candidate parent.
   Use those parameters to crop the parent and align the chart axes,
   accounting for face orientation. Bring both rational nets onto
   common bases by degree elevation and knot insertion. Compare every
   pole within 10⁻⁷ mm and every weight within relative 10⁻¹⁰ after
   accounting for a common scale or the projective factors below.
   Matching corners alone cannot detect a raised interior.
3. **Check the retained region.** Traverse the connected subfaces.
   Cancel only a paired use of an actual shared edge. Start at a
   common vertex and split the longer directed curve at each new
   endpoint. Compare both complete perimeters including holes. Try
   both directions to account for splits and merges in one file.
4. **Compare different divisions.** For the remaining faces,
   [refine both charts](../../cad/brep/sheet_tiles.mbt) at the union
   of support stations. Each oriented cell needs a compatible
   counterpart. Several trims can share that support. Resolve the
   [actual owners](#changing-the-partition-on-both-sides) before
   reporting any pairs. Keep temporary cells out of the model.
5. **Restore the producer.** A `moonmold.sheet-recovery.v2` report
   gives `source_count`, `step_count` and a sorted `faces` array. Each
   row retains the zero-based `source_face`, `step_face` and `sources`.
   A repeated source index denotes a split and a repeated STEP index
   denotes a merge. Select by loop name. Rebuild only from the original
   recipe once every face is accounted for. A conflicting assignment
   requires repair.
6. **Verify both directions.** [Kernel tests](../../cad/scene/sheet_partition_wbtest.mbt)
   subdivide a curved shell from 6 to 22 faces with reversed and swapped
   chart axes. Moving an interior pole by 0.03 mm leaves the perimeter
   unchanged and fails the check. A second test places two cuts on one
   side and three staggered cuts on the other, with 24 corresponding
   pairs over the entire body. Moving a control point on the opening
   while retaining its endpoints also fails.

The external trial repeats the 28 sleeves above. Split the first
segment of both the slot and the oval at parameters from 0.31 to
0.63. MoonMold constructed both partitions. Open CASCADE read,
validated and rewrote the resulting parts. Check the original recipe
against the divided rewrite, then the divided recipe against the
earlier rewrite. Restore the oval on each side and keep the slot.

| Measured property | Result |
| --- | ---: |
| Valid divided parts in Open CASCADE | 28 of 28 |
| Complete maps and named restorations | 56 of 56 |
| Pairs of faces across both directions | 1,168 |
| Maximum reader volume difference on the divided part | 3.11 × 10⁻⁸ mm³ |
| Maximum difference from the independent normal volume after restoration | 0.04056 mm³ |
| Maximum difference between the two restored volumes | 3.42 × 10⁻¹³ mm³ |

The two rewrite orders use different face indices. Match each to
its own design first. Converting through these two
permutations gives the same 584 pairs in either direction. The 28
earlier one-to-one reports are byte-identical.

**Changing parameter speed.** For a Bézier span, replacing t by
`r t / (1 − t + r t)` for positive r multiplies homogeneous control
point i by rⁱ after cancelling the common denominator. A tensor
patch allows two factors. [Compare the ratios](../../cad/brep/sheet_parameters.mbt)
against `c rⁱ sʲ` over every pole of each corresponding Bézier
rectangle. Positive factors preserve both endpoints and their order.
This also permits corresponding spans with different knot intervals.
The test changes the parameter speed on every arc of a vent by
factors 0.5 and 1.8, then changes just one weight on each arc by 1%.
The latter loses the match despite retaining every control point.

For the external test apply factors 0.5, 0.8, 1.25 and 1.8 in
rotation to every quadratic arc on the divided oval. The 28 altered
parameterizations changed native volumes by at most 9.67 × 10⁻¹³ mm³.
Open CASCADE read, validated and rewrote all of them. The largest
volume difference between readers was 2.91 × 10⁻⁷ mm³. All 56 split
and merge reports were byte-identical to their counterparts before
the change of speed. Finally, multiply the middle weight on just the
first arc by 1.01. The volume differences ranged from 0.000156 to
0.002624 mm³ and every restoration failed. A volume threshold of
0.1 mm³, sufficient for our offset test, would miss every such edit.

**Make a second edit.** After restoring the oval, try restoring the
slot against the initial two-hole STEP. All 28 attempts failed and
left the requested scene path empty. Pair the revised recipe with
the other partition's revised STEP instead, alternating split and
merge directions. The 28 resulting histories each contain two
restorations. All seven placements on each support returned exactly
the same computed volume. The maximum difference from independent
integration of the unperforated wall was 0.04119 mm³.

**Carry the recovered design to a drawing.** Start with the barrel
at 394.967131 mm³. Keep the detail on `ring/loop/slot/0` and restore
`round` through the divided STEP copy. At a section fraction of 0.5
the cut now crosses uninterrupted material on the right and the slot
on the left. The detail remains on the slot. Both A3 PDFs passed
qpdf checks and their second pages were rendered and compared.
The BOM kept one steel part and changed its volume to 407.890405 mm³.
A third drawing using the deleted `ring/loop/round/0` reference
stopped with a missing topology diagnostic. All three plans used
the same original feature identifiers.

### Changing the partition on both sides

Moving a CAD seam should leave a physical hole in place. Open
[the sleeve](../../fixtures/geometry/sleeve.design.json) in the
workbench. Export the [alternate construction](../../fixtures/kernel/rotated-sleeve.scene.json)
and use **Edit profile → Check STEP copy** to select the result.

```sh
native_cad exchange fixtures/kernel/rotated-sleeve.scene.json rotated
```

The second meridian starts a quarter turn later. Subtract 0.25
from the unwrapped U coordinates to leave L1 fixed. The two
partitions have 14 and 12 faces. The report contains 22 pairs.
Six original wall fragments identify four distinct STEP faces for
L1. A single restore still fills the entire opening. Set
`MOONMOLD_ROTATED_STEP` to the absolute path of `rotated/model.step`
to exercise this case in the desktop and touch browser test.

1. **Compare bodies.** [Body::sheet_correspondence](../../cad/brep/sheet_recovery.mbt)
   takes two bodies in the same frame. Use it for either direction.
   The scene adapter can inspect a sewn source. Restoring a named
   loop requires the original sheet and its thickness recipe.
2. **Separate regions.** Build candidate pairs from oriented rational
   support cells. Only project a division between patches with
   matching tangent planes at that point. The corner of a hole wall
   can lie on the boundary of one chart and inside another. Using it
   to split the skin would add a spurious station on one side.
   A projected cut very close to an existing knot on a support or a
   trim uses that knot only if both stations agree within 10⁻¹¹ in
   parameter and 10⁻⁷ mm in space. Split disconnected groups left
   by already matched faces. Cancel paired internal edge uses in
   each group. Require one counterpart for each oriented perimeter
   including its holes. When no vertices coincide, split a curve at
   a verified point of the other perimeter before comparing spans.
3. **Identify positive area.** [Walk the internal seams](../../cad/brep/partition_owners.mbt)
   of both partitions. Between crossings, a divider strictly inside
   a face puts both its incident faces in contact with that face
   over positive area. On coincident intervals, pair only the same
   side, accounting for direction. At a straight divider use two
   normal projections and their extrema to separate a tangent from
   a double crossing. For curved pairs, bisect overlapping boxes
   of coordinate-monotone intervals. Require complete coverage on
   both sides and a unique interior owner for each unshared span.
4. **Try to invalidate the match.** The [perforated roof](../../cad/brep/sheet_correspondence_test.mbt)
   has a 10 × 8 mm footprint, a 2 mm vertical wall and a 0.5 × 1.6 mm
   window. Two oblique cuts and a common divider give eight of
   sixteen possible top-face pairs. Moving the window 0.2 mm leaves
   the volume at 158.4 mm³ and invalidates the match. Other cases
   keep a middle band fixed or change one seam from touching to
   crossing twice. A pair of curved seams crossing on the left and
   two disjoint curved seams on the right give seven top-face pairs.
5. **Replay across a second reader.** Use the same 28 two-opening
   parts as above, including reversed revolution and swapped axes.
   MoonMold constructs both versions. Open CASCADE validates and
   rewrites them. Compare each design to the opposite rewrite and
   convert the file indices through the two same-design reports.
   All 720 pairs agree in both directions. Eight of the 56 reports
   remain bijective. The other 48 carry repeated face indices.

   Check the count independently from the locations of the cuts.
   Four parts retain a common pair of meridians. Each gives two
   pairs for each skin and each end rim, plus four for each opening,
   or 16 in total. Four have different meridians outside both
   openings, giving 24 pairs each. For the other twenty, the old
   meridians cross both openings. Each crossing divides two wall
   segments, giving 28 pairs per part. Thus
   `4 × 16 + 4 × 24 + 20 × 28 = 720`. The check also counts the
   pairs per named segment, accounting for the swapped chart axes.

| Check | Result |
| --- | ---: |
| Rephased parts read, validated and written | 28 of 28 |
| Largest volume difference between readers | 2.95 × 10⁻⁸ mm³ |
| First restoration retaining the slot | 56 of 56 |
| Largest difference between the two restored volumes | 1.34 × 10⁻¹¹ mm³ |
| Largest difference from independent normal integration after filling the oval | 0.04056 mm³ |
| Outdated files refused on the next edit | 28 of 28 |
| Second restoration with the matching revision | 28 of 28 |
| Largest difference from integration after filling both openings | 0.04119 mm³ |

6. **Combine two changes.** Change the parameter speed on every
   oval arc as well as moving the seam. Initially only 16 of the
   56 comparisons succeeded. In one rejected example an extra knot
   appeared at 0.9999999999999994 after splitting a trim. Applying
   the same station rule to both curves and supports and excluding
   transverse walls gives 56 byte-identical reports compared with
   changing the seam alone. Open CASCADE validated all 28 new
   parts. The reader volumes differ by at most 9.60 × 10⁻⁸ mm³.
   Now increase the middle weight on just the first arc by 1%.
   The volume changes by 0.00578 to 0.01122 mm³. All 28 altered
   openings require repair, even though each difference is below
   the 0.1 mm³ tolerance used to test the offset.

**Limits.** Restricted supports must still agree after affine or
supported projective changes of each parameter, chart reversal or
transpose, and compatible basis refinement. An undefined normal at
a candidate support corner can prevent a match. A general nonlinear change,
unresolved contacts between nearly coincident curves or ambiguous
owners require repair. This comparison recovers correspondence to
a known design. A STEP file alone does not identify the generating
operations.

### Changing the support beyond the trim

An author can leave extra surface outside a finished part. Check the
STEP copy against the original recipe before restoring a named opening.
Keep the original control net, trim history and STEP file intact.

Try the [curved panel](../../fixtures/kernel/trimmed-sheet.scene.json)
and the [longer cylinder](../../fixtures/kernel/extended-sheet.scene.json).
The generating line changes from Z = 0…8 to −2…10 mm. Map all trim
poles by `v′ = (8v + 2) / 12`. The oblique rim, slot and oval stay put.

```sh
moon build cmd/native_cad --target native --release --strip
cad=_build/native/release/build/cmd/native_cad/native_cad.exe
original=fixtures/kernel/trimmed-sheet.scene.json
copy=fixtures/kernel/extended-sheet.scene.json
mkdir -p .tmp
out=$(mktemp -d .tmp/panel-XXXXXX)
"$cad" exchange "$copy" "$out/copy"
"$cad" recover-sheet "$original" "$out/copy/model.step" "$out/map.json"
"$cad" restore-sheet "$original" "$out/copy/model.step" round "$out/filled.json"
"$cad" exchange "$out/filled.json" "$out/filled"
```

Swap the files and repeat. Both directions give 14 face pairs. Volume
changes from 201.105868 to 211.631373 mm³. The slot remains open.

#### Verification phases

1. **Determine the retained range.** If whole support cells disagree,
   [restrict the comparison](../../cad/brep/sheet_extent.mbt).
   For a rectangular trim, invert the vertices and verify the entire
   oriented wire against the four proposed isocurves. For an oblique
   or curved trim, look for a direction in which projection varies
   monotonically with just one parameter. Verify ordered rows and
   separable weights. Include extrema inside each boundary span.
   Keep the full interval on an axis without a verified restriction.
2. **Verify the material.** Compare the complete restricted rational
   nets, match each oriented perimeter including holes and resolve
   positive-area owners. The [roof and crown tests](../../cad/brep/sheet_correspondence_test.mbt)
   cover different failure modes. Independent margins on the divided
   roof keep all eight top-face links. Shifting the window still fails.
   On the crown, a mixed weight couples both parameters. Moving both
   skins by a homogeneous displacement that vanishes on the four
   retained edges preserves volume and every rim. Recovery rejects it.
3. **Restore one opening.** The [STEP panel](../../cad/scene/sheet_partition_wbtest.mbt)
   uses 10 × 8 × 1.5 mm stock. Filling the oval restores
   `π × 1.1 × 0.88 × 1.5` mm³. The remaining drain leaves
   113.184 mm³ of material. Moving the oval 0.125 mm or presenting
   two coincident STEP bodies requires a new selection.
4. **Check another writer.** On a sloped panel use the support ranges
   `[-0.15, 1.04] × [-0.24, 1.09]` and
   `[-0.03, 1.32] × [-0.06, 1.4]` in the original chart. Keep a
   parallelogram of area fraction 0.64, a slot of fraction 0.04 and
   a circle of radius 0.1 in that chart. For rise `h` over 10 mm,
   width 8 mm and normal thickness `d`, the volume before restoration
   is `8 √(100 + h²) |d| (0.60 − 0.01π)`.

   For each (rise, thickness) in mm, test both supports, a shifted
   slot and a filled circle. The seven pairs were (7.5, 1.25),
   (0, 1.5), (−3, −1.2), (2.5, 0.9), (5, 2), (12, 1) and (−7.5, −1.5).
   Open CASCADE validated and rewrote all 28 bodies. Maximum absolute
   errors against the formula were 1.14 × 10⁻¹³ mm³ in MoonMold and
   1.14 × 10⁻⁷ mm³ in the external reader. In each direction the
   14-face report led to a restoration that matched the independent
   ten-face copy. All 28 attempts with a shifted slot or the wrong
   revision stopped without writing a scene.
5. **Check the curved panel independently.** Extend both axial ends
   by 2 mm. Use four versions per row as above. In the negative case
   move the slot 0.125 mm along the axis.

   | Turn | Radius, height and signed thickness in mm |
   | --- | --- |
   | 90° | (12, 8, 1), (9, 11, −0.8) |
   | 180° | (10, 8, −1.5), (7.5, 9, 1.5), (14, 12, −1.25) |
   | 270° | (10, 8, 1.25), (12, 6, −1) |

   Open CASCADE validated and rewrote all 28. All 14 restorations
   matched the corresponding filled STEP body. The maximum volume
   difference from the separately built filled version was
   6.83 × 10⁻¹³ mm³. All 28 wrong inputs were rejected.
   The two readers agreed within 8.21 × 10⁻⁸ mm³. To measure the
   offset approximation separately, integrate the retained angular
   width over height using the rational quarter-circle parameter.
   Multiply by `|d| (R + d/2)`. With 100,000 midpoint intervals,
   the largest difference from that ideal was 0.02145 mm³.
6. **Keep the same opening in the workbench.** Start with the rotated
   sleeve above. Its four opening walls are rational patches of degree
   (12, 1). Extend every linear row in homogeneous coordinates from
   `[0, 1]` to `[−0.11, 1.18]`. Leave all edge curves in place. Pass
   the revised file as `MOONMOLD_ROTATED_STEP`. The 22 pairs between
   14 source and 12 STEP faces are byte-identical to the report before
   extension. The workbench shows L1 on STEP slots 7, 10, 9 and 8.

### Recovering a curved trim on a coupled surface

The [original crown](../../fixtures/kernel/slanted-crown.scene.json) and
[second crop](../../fixtures/kernel/recropped-crown.scene.json) contain
the same material. The middle pole has weight 1.41, so neither axis
can be isolated by factoring the weights. One edge bends beyond the
box of its endpoints. The lower and upper faces used to require repair.

Repeat the build above, then compare in both directions.

```sh
out=$(mktemp -d .tmp/crown-XXXXXX)
a=fixtures/kernel/slanted-crown.scene.json
b=fixtures/kernel/recropped-crown.scene.json
"$cad" exchange "$a" "$out/a"
"$cad" exchange "$b" "$out/b"
"$cad" recover-sheet "$a" "$out/b/model.step" "$out/ab.json"
"$cad" recover-sheet "$b" "$out/a/model.step" "$out/ba.json"
```

Both reports pair the two skins and four side walls. Each STEP copy
has two face-specific parameter curves for every one of its 12 edges.

#### Construction and acceptance phases

1. **Reconstruct a candidate.** [Invert the lift](../../cad/brep/sheet_pcurve.mbt)
   independently inside each knot cell. First try a straight UV segment.
   For a degree `(p,q)` surface and degree `d` parameter curve, homogeneous
   substitution gives degree `d(p+q)`. At each interpolation station use
   `Wuv = (Wedge / Wsurface)^(1/(p+q))`. Reconstruct the three homogeneous
   coordinates in Bernstein form and reconcile the scales at each join.
2. **Prove correspondence.** Recompose the whole candidate on the
   support and compare oriented rational spans. Include interior UV
   extrema on every loop when restricting the shared chart. Compare the
   retained surfaces and perimeters before assigning any face. Keep the
   original model and STEP surfaces intact. Tests exercise a cubic across
   a knot, reversal, an altered weight and a trim with an interior minimum.
3. **Exchange both representations.** Write the verified p-curve on each
   supporting spline face. On read, undo each file knot interval before
   lifting its 2D poles. Length conversion applies to 3D points and plane
   coordinates. The tensor chart is dimensionless. A [reader test](../../cad/scene/step_sheet_pcurve_wbtest.mbt)
   changes the intervals to [−2,2] and [7,9], then moves only an interior
   UV pole. The first change succeeds and the second fails.
4. **Distinguish fitted input.** A second writer can introduce a
   nonrational, multi-span cubic with a different speed. Sample six
   subintervals per span in each direction using the original STEP knots.
   Require ordered local projections within 0.000001 mm and corresponding
   endpoints within 0.0000001 mm. This sampled consistency check applies
   only to import. Discard the fit and retain the spatial edge. Reference
   recovery still needs full span agreement.
5. **Challenge the result.** Vary the central weight from 1.17 to 1.41
   in steps of 0.04 on seven quartic crowns. Change the support from
   [0,0.92] × [0.1,1] to [0.08,1] × [0.03,0.86]. Use straight, weighted
   quadratic and weighted cubic trims. For each pair also change one
   edge, then independently perturb both skins by the same displacement.
   For the straight rims the displacement vanishes on all four sides.
   The latter control changes volume by less than 5 × 10⁻¹⁴ mm³.
   Open CASCADE accepted all 28 solids and rewrote all 672 p-curves.
   Its largest absolute volume difference was 1.048 × 10⁻¹⁰ mm³.
   Across native and rewritten files, all 28 valid comparisons gave six
   pairs each. All 56 negative comparisons stopped without a map.
6. **Change units without moving a trim.** Express each of the 28 files
   in micrometres, centimetres, decimetres and metres. Rescale all 3D
   Cartesian points and the stated distance uncertainty while leaving
   the 2D controls and weights alone. All 112 imports matched the six
   source faces. Keep this check separate from changing the knot ranges.

All 41 files matching `fixtures/kernel/*.scene.json` exported and
reopened with the native reader, including the two crops above.
The mixed interoperability check used 28 single-object kernel scenes.
The largest absolute volume difference from Open CASCADE was
0.000017906 mm³ on `crown-open`, about 0.000028% of the source volume.
Comparing fitted UV curves as exact rational identities
rejected 21 rewrites. All 28 reopened after the two-way fit check, with
the same imported scene data as the previous reader. On the rewritten
`contact-loop`, move a single interior U pole of a 333-pole cubic by
0.0001. Repeat near both ends and at two interior locations. All four
imports identified the damaged p-curve and its surface and emitted no
scene. This is one external writer reprocessing MoonMold files.
Independently authored models remain
a separate test. Ambiguous pullbacks, degree reductions and general
approximations that cannot be verified can still require repair.

### Recovering independently fitted edges

An exchange writer can replace a degree-24 boundary with hundreds of
cubics. The receiving designer needs to restore one opening without
filling its neighbour. A small volume residual cannot identify the
opening. Start with the two crowns above. This [fixture check](../../scripts/verify_refitted_edges.mbtx)
uses only the native CLI and an independent evaluator for the curves.

```sh
moon run scripts/verify_refitted_edges.mbtx "$cad" "$out/refitted"
```

Each direction produces a STEP copy, a map against the opposite
design and a second map against the opposite import. The script
leaves the two UV records of each edge intact and changes only its
space curve. Each map must use all six slots on both sides once.

#### Implementation and acceptance phases

1. **Align the paths.** Keep the direct comparison for equivalent
   rational representations. Consume the [directed spans](../../cad/brep/sheet_partition.mbt)
   in order, splitting at the shorter interval's endpoint. For two
   nearly straight paths, both departures from the chord and the
   endpoint gap share one tolerance budget.
2. **Bound the entire difference.** For rational Béziers `A=X/W` and
   `B=Y/V`, the difference has denominator `WV`. Its pole at index
   `k` is the weighted mean of `a_i - b_j` for `i+j=k`, with factors
   `choose(m,i) choose(n,j) w_i v_j`. Positive weights make the
   [convex hull](../../cad/brep/sheet_refit.mbt) a bound over the
   entire interval. Require every vector length to be at most
   10⁻⁷ mm. For different speeds try a monotone cubic change of
   parameter from the endpoint derivatives. If necessary, subdivide
   at the projected midpoint and check both halves. After 14 levels
   an unresolved interval requires repair. Projection alone proves
   nothing about the intervening curve.
3. **Recover the retained region.** A fitted spline can lose the
   original UV denominator. Try a unique [corresponding edge](../../cad/brep/sheet_extent.mbt)
   from the other body, including a bounded portion between new
   vertices. Reconstruct it in the receiving chart and check the
   entire lift against the received edge before taking UV extrema.
   The oriented support, complete boundary and ownership checks
   still apply. A [split test](../../cad/brep/sheet_correspondence_test.mbt)
   adds four vertices to the fitted copy. Both directions recover
   six faces. Changing one trim weight from 0.71 to 0.710005 fails
   in both directions.
4. **Rebuild once.** Prefer a triangulation ear leaving a corner
   opposite a nearly straight chain of UV points. Keep the thin
   polygon fallback. Reuse the sewn part during this single read,
   keyed by its full input faces. Decode the scene and evaluate
   placement as usual. A [test](../../cad/scene/step_sheet_pcurve_wbtest.mbt)
   verifies one reused sew, one executed move and equal cold and
   warm bounds. A single shell already has its volume checked.
   Multiple shells still require void and ownership classification.
   On one degree-24 crown comparison, the first implementation took
   23.18 seconds of user CPU time. The final one took 5.53 and
   produced a byte-identical face map. This is a single local run.
5. **Challenge the result.** In the 28-crown series above, replace
   224 spatial edges of degrees 8, 16 and 24 with 12,928 cubic
   Hermite spans. Place the interpolation sites at `t=s(0.8+0.2s)`
   for equally spaced `s`. Seven probes per interval guide refinement.
   Their largest sampled gap was 1.975 × 10⁻⁸ mm. Open CASCADE accepted
   and rewrote all 28, with a maximum volume difference of
   5.834 × 10⁻⁹ mm³. Across the input and rewritten sets all 28
   equivalent comparisons matched six faces. All 56 changed rims or
   interiors stopped at reference repair and produced no map.
6. **Change topology too.** Split all eight fitted edges into three
   topological edges each. Rebuild both directed uses and omit UV
   records on the new uses. Each solid now has 28 edges and six
   faces. Open CASCADE accepted and rewrote all 28 solids. The
   largest volume difference was 5.571 × 10⁻⁹ mm³. The same 28
   comparisons succeeded and all 56 controls required repair.
7. **Restore one opening.** Repeat the [seven curved panel cases](#changing-the-support-beyond-the-trim).
   Refit 420 degree-12 spans as 14,928 cubics on the 21 open parts.
   Keep seven independent filled controls. First assign equal knot
   intervals and check the files directly. Then keep the same cubic
   poles, restore their interpolation times and check the Open CASCADE
   rewrites. Across the two runs, 28 maps preserved all 14 faces,
   28 restorations matched the ten-face control with the second
   opening intact, and 56 wrong restorations produced no scene.
   The maximum volume difference from the separately built control
   was 6.83 × 10⁻¹³ mm³. The earlier 0.02145 mm³ difference from
   the ideal offset remains.
8. **Check the selection in the editor.** In a divided sleeve,
   replace 34 degree-12 spans on 14 edges by 960 cubics and keep
   the interpolation times. Pass the copy to the [sleeve walkthrough](#recovering-an-opening-after-a-face-split)
   as `MOONMOLD_SPLIT_STEP`. Both desktop and Chinese touch views
   reported **14 → 15**. L1 still identified seven STEP face slots
   (7, 5, 6, 4, 3, 12, 11). For a [drawing revision](#a-drawing-after-a-single-opening-is-restored),
   use the retained slot and the removed round wall as separate picks.

#### Where recovery stops

Rewriting the equal-time panel files is a separate test. Open CASCADE
accepted all 28, yet 15 rewrites failed MoonMold's fitted UV consistency
check. For each rejection, evaluate a failing UV point independently
with de Boor, lift it on the bicubic patch, then bound its distance
from every spatial span using recursively subdivided Bézier boxes.
The 15 lower bounds ranged from 1.0905 to 1.4826 × 10⁻⁶ mm.
All exceed the 10⁻⁶ mm import limit, even though the two volume
calculations agreed within 3.09 × 10⁻⁸ mm³. Preserve knot timing
when fitting the edge. Re-export a conflicting pair before recovery.

### Comparing two fitted STEP bodies

Two suppliers can return different representations of the same
trimmed body. To identify corresponding faces without an original
recipe, repeat the [script above](#recovering-independently-fitted-edges)
or use the native commands directly in a fresh directory.

```sh
"$cad" import-step first.step first
"$cad" recover-sheet first/model.scene.json second.step map.json
```

1. **Keep the comparison read-only.** Accept one imported spline body
   as the source. Use the existing one-to-one or overlap report.
   A [partition check](../../cad/scene/sheet_partition_wbtest.mbt)
   retains 18 overlaps. Restoring an opening still requires a named
   loop in an authored thickness operation. Never attach that operation
   to a body based on a file's face numbers.
2. **Recover each trim locally.** First look for the original parameter
   curve or a unique verifiable counterpart. When neither survives,
   [interpolate a cubic](../../cad/brep/sheet_refit.mbt) in the receiving
   chart at thirds of each spatial span. Compare the full lift against
   the same time intervals on the edge, including splits at surface
   knots. Bisect up to 12 times. Use the extrema of verified pieces
   only to find the retained envelope. Preserve the original geometry.
3. **Check the whole support.** Normalize the two crops, orient them,
   align degrees and knots and compare each Bézier cell. Apply the
   rational difference bound above in both directions of the net.
   For coefficient `(k,l)`, combine pole differences at `(i,j)` and
   `(k-i,l-j)` with the product of both weights and the four binomial
   factors. A centre outside 10⁻⁷ mm rejects the cell. A loose hull
   gets up to ten alternating subdivisions. Every subcell must pass.
   An unresolved bound or competing owner requires repair.
4. **Hide a change from common probes.** In the [regression](../../cad/brep/sheet_refit_wbtest.mbt),
   add `k h(u) h(v)` to a flat patch with `h(t)=3t(1-t)(1-2t)`.
   Its rim, both midlines and signed volume stay unchanged. Its peak
   is `|k|/12`. At ten times the tolerance the initial hull is loose
   and refinement succeeds. At sixteen times the tolerance recovery
   fails, also after unrelated knot insertions. On a [curved body](../../cad/brep/sheet_correspondence_test.mbt),
   split oblique edges, vary the fit speed and check area, volume,
   centroid and all inertia components against the original.
5. **Keep densely fitted edges usable.** Compare the mixed quadrature
   rule against both existing rules for every moment. If only radial
   integration needs refinement, keep the edge interval and subdivide
   the radial direction. Recheck both rules at the original tolerance.
   One local crown comparison took 9.66 seconds of user CPU time,
   down from 12.60 with a byte-identical map.

#### Independent fits

Start with seven groups of four crowns. Each group contains two
equivalent crops, one changed rim and one changed interior. Fit the
eight spatial edges per file at `t=s(1-q+qs)` using `q=-0.17` or
`0.21`. Start at 13 or 15 intervals and double until the seven
interior probes per interval pass. The 224 edges used 14,732 cubic
spans. The largest sampled gap was 1.971 × 10⁻⁸ mm. Perturb the
middle weights on the quartic skins by −2 × 10⁻⁹ or +3 × 10⁻⁹.

In a second series, resample both homogeneous skins. Multiply by
`1+0.13uv` or `1+0.21(1-u)(1-v)+0.11u²v` before solving for the
tensor Bernstein coefficients on degree-five and degree-six grids.
Split at `v=0.46` or `u=0.59` respectively. Round coordinates and
weights to nine decimal places. The walls keep their supports.

Open CASCADE read, validated and rewrote all 56 files. Its largest
volume difference from the pre-fit bodies was 4.151 × 10⁻⁹ mm³.
For the 28 imported sources, MoonMold's integrated volumes differed
from the corresponding Open CASCADE results by at most 6.892 × 10⁻⁹ mm³.
Compare each source with the other crop and both controls, once
directly and once after rewriting the target. All 56 equivalent
pairs mapped six distinct slots on each side. All 112 changed rims
or interiors requested reference repair without a map.

These are controlled perturbations of known shapes. The tests cover
independently fitted representations with compatible surface coordinates.
The next case changes the coordinates themselves.

### Changing both surface coordinates

The same point on a panel can have different U and V coordinates in
two STEP files. Recovering the wrong side of a cut changes material.
Use the spatial boundary, the entire supporting patch and the identity
of the opening together. Retain the original thickness recipe and the
existing v1 and v2 reports.

1. **Separate the coordinates from the shape.** Start with the
   [tilted saddle](../../cad/brep/chart_transfer_wbtest.mbt)
   `P=(10U,8V,2+UV)`. Set `F=u(1-u)v(1-v)`, `U=u+0.7F` and
   `V=v-0.45F`. The perimeter stays fixed. Equal-parameter comparison
   rejected this unchanged surface at `1c9baa3`.
2. **Establish coverage.** [Propose a map](../../cad/brep/chart_transfer.mbt)
   by projection on a biquadratic or bicubic grid. Try either direction.
   The rational candidate uses the ratio of the two homogeneous
   denominators raised to `1/(m+n)` for a target of degree `(m,n)`.
   Pin corresponding sides, require the control hull inside the
   square and check a consistent nonzero orientation throughout.
   Substitute the map into all homogeneous Bernstein terms and bound
   the difference over every aligned cell. Probes can reject a bad
   fit. Only the full bound can accept it.
3. **Retain real seams.** A continuation from the widest knot interval
   can remove redundant subdivisions. It gets one quarter of the
   10⁻⁷ mm tolerance for comparison against the original. The composed
   fit gets the remainder. Otherwise pair the breaks on both opposite
   rims and verify every rectangle. Test independent knot insertions,
   a crease moving from parameter 0.38 to 0.62, a fold and a perturbation
   that vanishes at all proposal and screening stations.
4. **Carry the boundary through exchange.** Prefer an exact parameter
   curve. For a line, Bézier or rational edge with no direct inverse,
   [fit cubics](../../cad/brep/sheet_refit.mbt) on the original edge
   intervals. Retain each adaptive split time. Check each lift and
   [verify the joined curve](../../cad/brep/sheet_pcurve.mbt) before
   emitting a p-curve. Keep the 3D edge as the STEP master. An
   inconclusive fit leaves the old 3D export in place.
5. **Edit twice.** The [panel test](../../cad/scene/chart_transfer_wbtest.mbt)
   splits one wall of each opening at 0.27 and 0.68 and reverses the
   face list. Match 14 faces to 18 in both directions. Restore either
   name and measure the remaining material. An altered neighbouring
   opening or a second candidate body must prevent restoration.

Run the focused checks with `moon test cad/brep/chart_transfer_wbtest.mbt`
and `moon test cad/scene/chart_transfer_wbtest.mbt`.

The [native replay](../../scripts/verify_sheet_revisions.mbtx) builds
the series from dimensions, with an independent quadratic construction
of the divided vent. Use a new output directory.

```sh
moon build cmd/native_cad --target native --release --strip
cad="$PWD/_build/native/release/build/cmd/native_cad/native_cad.exe"
mkdir -p .tmp
out=$(mktemp -d .tmp/revisions-XXXXXX)
moon run scripts/verify_sheet_revisions.mbtx "$cad" "$out/sheet-revisions"
```

Each numbered case contains the original scene, the split and
reparameterized copies, a face map and both sequences of edits.
The script also reopens [five drawing plans](#a-second-size-change-and-a-deleted-detail).
For a separate reader check, rewrite the STEP files in the
`-warped`, `-vent` and `-drain` directories and run `recover-sheet`
and `restore-sheet` against those copies.

For the independent series, use a 10 × 8 mm panel at thicknesses
0.90 through 2.10 mm in 0.15 mm increments. On both caps use
`V=v-0.4F` and `U=u+hF`, with h in 0.60, −0.70, 0.25, 0.39, 0.53,
0.67, 0.81, 0.95 and 1.09 respectively. Multiply 80 times the
thickness by the remaining area fraction. Subtract π × 0.11² for
an open vent and 0.0568 for an open drain.

| Check | Result |
| --- | --- |
| Open CASCADE via opencascade.js 1.1.1 | 28 single valid roots and rewrites, including the original control |
| Nine changed panels and 18 single restorations | Maximum volume error below 8 × 10⁻¹³ mm³ in MoonMold and 1.12 × 10⁻⁸ mm³ in Open CASCADE |
| Reopen the 27 revised files | Volume drift below 2 × 10⁻¹³ mm³. All nine maps retain 18 overlaps |
| Restore in both orders after external rewrites | All 18 first edits reproduce the direct scene bytes. All 18 second edits reopen at full slab volume within 10⁻⁸ mm³ |
| Pair each source with the next thickness, wrapping the last to the first | All nine request repair without emitting an edit |

Before supplying the fitted curves, Open CASCADE accepted the nine
double openings but the rewritten UV fits failed reimport. On the first
panel the largest sampled projection gap on the first vent edge was
1.6244 × 10⁻⁶ mm over 4,097 stations. Keep the import tolerance unchanged.
The first file in this trial grew from 72,674 to 154,353 bytes with
the extra curves. All 43 existing `fixtures/kernel/*.scene.json`
files produced byte-identical STEP to the build at `1c9baa3`.

The two-pocket case changes geometry as well as parameter speed. Save
either inner loop of the [independent section](#closed-sections-between-independent-knot-spans)
at depth coefficient 0.20. Reverse the saved list, change the rational
parameterization of the stock and raise the coefficient to 0.24. Each
choice removes only its own integrated volume within 2 × 10⁻¹⁰ mm³.
Deleting a pocket or duplicating a key requires reselection.

### Crossing an interior knot in another chart

An interior knot separates parameter spans of a single support. A
writer can put a different grid on that same face. Requiring the
opposing knot lines to bound corresponding rectangles lost the face
on a tilted saddle and a rational crown. At `d659e51`, matching the
two saddle rewrites below requested repair on the unchanged top face.
Reading the first gridded panel also failed during integration.

1. **Cover the retained surface.** [Find a map](../../cad/brep/chart_transfer.mbt)
   for each source span into the full target chart. Pin the four
   exterior sides. Use the identical rational control row on both
   sides of an interior edge. Require positive orientation in every
   cell. The inside edges cancel, the outer boundary traverses the
   square once and no reversed cell can fill a missing region.
   Check the composed rational net over every cell.
2. **Compare two changed grids.** Try the bilinear support of the
   corners. For a smooth original with retimed knots, estimate
   original interval lengths from consecutive one-sided speeds on
   the rim. Continue the widest span. A proposal succeeds only if
   both whole maps fit the common support, each with half the
   10⁻⁷ mm budget. The [kernel tests](../../cad/brep/chart_spans_wbtest.mbt)
   include a reversed strip and a small interior change on one cell.
3. **Cross a seam.** A straight spatial trim can have different
   parameter speeds on either side of a knot. If a quadrature or a
   cubic fit needs refinement, bracket the crossing on the original
   edge and split there. Apply the existing integration and lift
   checks to the subintervals. The model retains its original edges.
4. **Edit and deliver.** Repeat the [nine-panel run](#changing-both-surface-coordinates)
   with `--grid` after the output directory. The two quadratic axes
   have double knots at 0.45 and 0.56. Replace F by the tensor
   product of two splines with coefficients [0, 0.17, 0.25, 0.12, 0].
   Restore both openings in each order, verify the five drawing
   packages and pair each original with an adjacent thickness.
   The script requires an explicit repair naming the offset face
   and no output scene for each wrong thickness.
5. **Check a curved solid.** Start from the closed 10 × 8 × 1.5 mm
   panel. Raise its top to z = 1.5 + xy/80. Direct integration gives
   140 mm³ and centroid (110/21, 88/21, 8/9) mm. Use the original
   chart and two independent grids. The second grid moves the knots
   to 0.63 and 0.38 and reverses both interior displacements.
   Require all six directed matches. Raise only pole (6,2) of one
   quartic net by 0.02 mm. The same perimeter now encloses a changed
   surface. All three original scenes must request a face repair.

Run in a fresh directory with the native executable from the preceding
section.

```sh
out=$(mktemp -d .tmp/chart-grid-XXXXXX)
moon run scripts/verify_sheet_revisions.mbtx "$cad" "$out/panels" --grid
```

The independent Open CASCADE run used opencascade.js 1.1.1. Each of
the 28 panel files and four saddle files produced one valid root.

| Independent replay | Observed result |
| --- | --- |
| Nine gridded panels, 18 first edits and one control | Maximum volume errors against integration below 4.48 × 10⁻¹⁰ mm³ in MoonMold and 3.81 × 10⁻⁸ mm³ in Open CASCADE |
| Read back those 28 rewrites | Maximum drift below 2 × 10⁻¹³ mm³. All nine mappings retain 18 overlaps. Both orders reproduce the original 36 first and second edit scene files byte for byte. |
| Wrong thickness after rewriting | Nine refusals, no replacement scene |
| Three saddle representations and a changed interior | Nine valid source and rewrite pairs including self-matches. All three comparisons to the changed top request repair. Its new volume is 140.0148565714 mm³. |

Compared with `d659e51`, all 43 existing kernel scenes produced
byte-identical STEP files. The exchange reports for `crown-open`
and `crown-shell` changed when quadrature split at knot crossings.
The maximum differences were 2.32 × 10⁻¹⁰ mm³ in volume,
2.20 × 10⁻¹⁰ mm² in area and 8.31 × 10⁻¹² mm in any centroid
component. The other 41 reports matched byte for byte.

These whole-chart maps are piecewise biquadratic or bicubic. When a cut
changes the boundary of the support itself, compare partial maps instead.

### Recovering faces after the parent surface disappears

A replacement file can describe the same solid with only the restricted
nets on either side of a curved cut. Extending a parameter grid to the
other side of the cut misses material. A nearest face can silently
transfer a hole to a neighbour. The goal is to recover every actual
overlap while keeping a changed interior visible as a repair.

| Phase | Decision and acceptance check |
| --- | --- |
| 1. Find the material | Try existing one-to-one and rectangular matches first. On remaining faces use shared edges and consistent normals to propose groups. Cancel paired uses of internal edges. Match the complete directed rim, including every hole, to exactly one group on the other solid. |
| 2. Recover the geometry | Try a complete support from either file, then opposite rails and the four corners. Adjacent edge speeds propose the original span widths when a rail is also split. Continue its widest span in homogeneous coordinates. |
| 3. Verify every patch | Require a common one-to-one projection and outward orientation. Fit partial UV maps of degrees one through three. Adjacent spans share a control row. Check the composed surfaces against all original coefficients with half the distance budget per side. Only the whole-chart path pins the four exterior sides. |
| 4. Resolve owners | Intersect actual dividers, follow shared intervals and classify their sides on the trimmed faces. Emit only positive-area pairs. A shared point alone grants no ownership. Require coverage on both sides. Keep the existing recovery schema and original edit recipe. |
| 5. Replay the edit | Write STEP in both directions. Compare volumes and centroids with integration, replay the two possible opening edits after independent exchange and refuse a changed interior before writing a result. |

Implementation and [regression cases](../../cad/scene/curved_partition_wbtest.mbt)
share the existing [chart verification](../../cad/brep/chart_transfer.mbt)
and [ownership rules](../../cad/brep/partition_owners.mbt). The
[recovered support](../../cad/brep/curved_partition.mbt) is temporary.
The source surfaces, directed edges and edit history remain authoritative.

The [independent generator](../../scripts/verify_sheet_divisions.mbtx)
sets `x = 10u`, `y = 8v` and `z = d + uv + 0.6v(1-v)` above a flat base.
The 10 × 8 mm footprint has volume `80(d + 0.35)` mm³. The first
and second copies cut at `u = 0.42 + 0.48v(1-v)` and
`u = 0.50 − 0.20v(1-v)`. Their paths cross twice. The second copy
also reverses face order and swaps parameters. With `--grid`, one
writer splits across the rails at 0.31 and the other at 0.67. The
inputs use only endpoint positions and derivatives on each interval.

![Projection of the two roofs and their eleven observed face pairs](curved-partition.svg)

For the 1.5 mm grid sample, A1 reaches all four B faces. A2 misses B3
even though their bounding rectangles overlap. The matrix uses the
STEP indices from `4-first-second.map` with labels from
`4-second-second.map`.

```sh
moon build cmd/native_cad --target native --release --strip
cad="$PWD/_build/native/release/build/cmd/native_cad/native_cad.exe"
out=$(mktemp -d .tmp/divisions-XXXXXX)
moon run scripts/verify_sheet_divisions.mbtx "$cad" "$out/strips"
moon run scripts/verify_sheet_divisions.mbtx "$cad" "$out/grid" --grid
```

| Revision | Required correspondence |
| --- | --- |
| Six original faces and one or two curved cuts | 10 or 14 pairs, in either direction |
| Two 10-face copies | 16 pairs for crossing cuts, 12 for shared endpoints with nested interiors, 14 for disjoint cuts |
| Two 16-face grids | 34 pairs. Each skin contributes 4 + 3 + 4, and each wall contributes three. |
| Unchanged seam, first derivative and perimeter, with one interior pole raised 0.02 mm | Explicit repair, no mapping file |
| A round vent and a polygonal drain on separate subfaces | 14 original faces, 22 received faces and 22 overlaps. Restore either opening independently. Reject a moved hole or duplicate body. |

The generator tests nine thicknesses from 0.9 to 2.1 mm in each
mode, followed by three contact cases at 1.5 mm.
Self-comparisons recover the writer's face numbering. The known
crossings and cut stations divide the footprint into open intervals
with constant ownership. The script enumerates the expected pairs in
these intervals and removes each observed pair exactly once.

For cases 9–11 replace 0.50 in the second cut by `p`. Their crossings
satisfy `0.68(v − 0.5)² = 0.59 − p`. At tangency the two bounding
boxes can continue to overlap through thousands of subdivisions.
For two single Bézier spans, try an affine coordinate common to both.
With homogeneous numerator P and positive denominator W, subtract
W times the endpoint chord from P. A valid axis annihilates every
coefficient of that difference. This works for rational curves too.
On the common interval form the spatial gap with denominator W₁W₂.
Subdivide its control hull until a coordinate excludes contact or
all three gaps are bounded by `EPS / 1024`. Merge adjacent contact
intervals and verify the event on both curves in 3D. A gap between
two bands preserves a real sliver even when STEP rounding creates
two apparent roots at a tangency. For a planar cut against a curve
leaving that plane, test the plane roots and extrema on both curves.
Other cases retain spatial subdivision.

| Second cut | Physical effect | Strip pairs | Grid pairs |
| --- | --- | ---: | ---: |
| 0.5899 | 0.001 mm wide overlap at the centre | 16 | 32 |
| 0.5900 | One point of contact | 14 | 30 |
| 0.5901 | 0.001 mm minimum separation along x | 14 | 30 |

| Evidence | Result |
| --- | --- |
| Strips and grids, including contact | 72 volume and centroid checks, 72 self-matches, 144 directed comparisons and six refusals of a changed interior |
| Open CASCADE via opencascade.js 1.1.1, including the two changed controls | One valid root in each of 56 files. Maximum absolute volume difference below 9 × 10⁻¹⁴ mm³. All 56 rewrites reopened within 7 × 10⁻¹² mm³. All 108 sorted pair lists were unchanged and all six conflicts still required repair. |
| Contact and placement replay, including controls | 28 more single valid roots, with volume differences below 2.3 × 10⁻¹³ mm³. All 32 directed comparisons preserved the expected owner names after rewriting. All four changed interiors required repair. |
| Independent STEP rewrite of nine split panels, 18 first edits and a solid control | 28 valid single roots. Maximum volume difference below 2 × 10⁻⁹ mm³. All nine panels kept 22 pairs. Both edit orders reproduced the 36 reference scenes byte for byte. Nine wrong-thickness attempts produced no scene. |
| Existing kernel fixtures compared with `44cac09` | All 43 STEP files and exchange reports were byte-identical. |

The placement replay uses each mode at 1.5 mm, with the original,
both crossing cuts, three near-contact positions and a changed control.
Run once in part coordinates and again after the rigid transformation
`(31, 53, −8) + (x + 2y + 2z, 2x + y − 2z, −2x + 2y − z) / 3`.
On each rewrite, use the destination's self-match to translate its STEP
indices to names. Compare both directions against the first cut. Before
checking projection and double-root rounding, nine of these 32 comparisons
requested repair despite all files passing solid validation.

### Rebuilding the interior from transverse sections

Two revisions can have identical rims and different material inside.
Reusing a selection on the wrong one can move a downstream cut.
Exercise both directions after each writer has discarded the parent
and divided the surface differently. Keep the comparison read-only.

| Phase | Implementation | Acceptance case |
| --- | --- | --- |
| 1. Recover sections | Try the simpler whole, ruled and corner candidates first. From either four-sided rim, follow transverse isocurves across oriented child nets using position and directed tangent. Continue the widest piece using relative endpoint speeds. | Four straight boundaries conceal a bicubic interior with changes in x, y and z. Reverse face order, turn the charts and move both cuts. |
| 2. Reconstruct the net | Scale each section to the starting rail's denominator. Interpolate local weighted coordinates and weights separately. Try degrees through the largest observed child or rim degree. | Accept polynomial and positive rational nets. Reject changes to an interior pole or weight with unchanged boundaries. |
| 3. Verify coverage | Check local normal agreement, regularity, orientation, lifted child nets within `EPS / 2` and directed wires. When no single projection works, reuse the loft checks for neighbouring cells and spatial separation of distant cells. | Distinguish a real return from one whose branches cross at the same spatial point. Check narrow overlap, tangency and separation on both sides of the turn. |
| 4. Recover owners | Split divider intervals at spatial contacts. Compare the original owner names against the exact positive-area pairs after a second reader rewrites the STEP file. | Exclude point contacts and projected crossings. A changed interior must request repair and produce no map. |

Use the same two cuts and placements as above. Let `s = v(1−v)`,
`K = 1.8` and vary d from 0.9 to 2.1 mm. The two crowns add
`K u(1−u)s / (1 + w s)` to the earlier roof with w equal to 0 or 0.75.
The return has `x = 10u`, `y = 27s` and
`z = (1−2v)(2d + 9s + K u(1−u)s)`. A flat back and two trimmed
planar ends close it. Its volume is `270(2d/3 + (9 + K/6)/30)` mm³.
Changing K to 1.82 preserves the perimeter in all three cases.

![Crown heights and the two branches of the return at the same projected point](partition-sections.svg)

```sh
moon run scripts/verify_sheet_divisions.mbtx "$cad" "$out/crown" --crown
moon run scripts/verify_sheet_divisions.mbtx "$cad" "$out/weighted" --weighted
moon run scripts/verify_sheet_divisions.mbtx "$cad" "$out/return" --return
```

| Solid at d = 1.5 mm | Volume (mm³) | Faces before / after | Owner pairs for p = 0.50 / 0.5899 / 0.59 / 0.5901 |
| --- | ---: | ---: | ---: |
| Polynomial crown | 152 | 6 / 16 | 34 / 32 / 30 / 30 |
| Rational crown | 151.482692994 | 6 / 16 | 34 / 32 / 30 / 30 |
| Return | 353.7 | 4 / 8 | 16 / 15 / 14 / 14 |

The three new modes checked 108 solids against independent volume
and centroid calculations within 10⁻⁸ mm³ and 10⁻⁹ mm per coordinate.
For the weighted crown the script integrates 32 terms using
`∫sⁿ⁺¹ / ∫sⁿ = (n+1)/(4n+6)` and `|w s| ≤ 0.1875`.
All 108 self-matches, 216 directed comparisons and nine refusals
agreed with the expected names or repair outcome.

The placement replay used seven inputs per shape in two frames.
Open CASCADE via opencascade.js 1.1.1 read and rewrote 42 distinct
files, each with one valid root. The largest absolute volume
difference was below 4 × 10⁻¹³ mm³. After rewriting, 36 self-matches
provided destination labels. All 48 directed comparisons agreed
and all six changed controls required repair. The 43 existing kernel
fixtures kept byte-identical STEP files and exchange reports against
`ab3cce2`.

The previous build requested repair for all six first-to-second
comparisons at p = 0.50 after rewriting. To check independence from
each writer's weight scale, multiply all weights of each first-copy
net by a constant, cycling through 0.03, 12, 0.75, 2 and 19 by face.
The 24 maps to the rewritten second copies remained byte-identical
to those without scaling. All six altered interiors still failed.

Each reconstructed region needs a traversable family of sections
on at least one side and a verifiable tensor patch. Keep the authored
thickness recipe to restore an editable opening. A standalone import
supports inspection.

### Keeping a curvature break

Two surfaces can agree in position and tangent along a boundary
without being one polynomial patch. The single-patch comparison in
`d6b96a3` required repair in all six directions between the three
joined crowns below. Each self-comparison succeeded.

1. First try to verify one common parent. If that fails, use the
   proposed positive-area owner pairs as the edges of a bipartite
   graph. A shared seam can separate components even if the two
   writers divide it at different positions. A connected graph offers
   no smaller region to test.
2. On each component require a unique partner for every directed rim.
   Check the complete child surfaces on each side against the local
   parent. Compute owners again inside the verified regions and require
   exactly the proposed pairs. A match at the join cannot authorize
   a change elsewhere.
3. Check both directions through STEP. The scene regression adds
   `3 × 0.12t²(1−t)` to the last half of the cambered roof, where
   `t = 2v−1`. It checks 149.2 mm³, 26 owner pairs and a rejected edit.
   For a doubly curved example run the following after the build above.

```sh
moon run scripts/verify_sheet_divisions.mbtx "$cad" "$out/join" --join
```

Keep the polynomial crown up to v = 0.5. Beyond it add
`1.2 u(1−u) v(1−v) (v−0.5)²`. Both files have a seam at the join.
The first also divides at 0.31 and the second at 0.67. At d = 1.5 mm
the solid has volume 152 + 1/15 mm³. It has 10 faces before the
additional cuts and 22 in each divided copy. The cuts cross the join
at different points except at tangency.

| Position p | Roof pairs | Base pairs | Wall pairs | Total |
| --- | ---: | ---: | ---: | ---: |
| 0.50 and 0.5899 | 14 | 14 | 14 | 42 |
| 0.59 and 0.5901 | 12 | 12 | 14 | 38 |

The 36 volumes and centroids, 36 self-matches and 72 directed name
comparisons passed. Changing the coefficient to 1.22 changes volume
by only 1/900 mm³. The perimeter, first span, join and tangent remain
fixed. All three references required repair and produced no map.

Open CASCADE read and rewrote 28 more files for this test. Repeat
the seven inputs in two frames, first with unit weights, then with
each net scaled independently. Each file had one valid root and the
largest absolute volume difference was below 2.3 × 10⁻¹³ mm³.
The 24 self-matches, 32 directed comparisons and four expected
refusals survived the rewrite. Two reverse comparisons at p = 0.5899
originally requested repair after placement. Nearly parallel leading
chord deviations amplified file rounding on a degree-eight divider.
Choose the largest remaining deviation at each step of the projection
and test all coefficients with the original tolerance.

Across all six modes the script checked 216 solids, 216 self-matches,
432 directed comparisons and 18 expected repair requests. The five
earlier modes reproduced the inputs and maps from `d6b96a3` byte for
byte. All 43 kernel scenes kept identical STEP files and exchange
reports. The independent rewrite trials cover controlled variations
of the same solids. A larger corpus from other authors remains open.

### Recovering a join inside a face

If either writer absorbs the join into a spline, the graph of original
faces can stay connected. One face then spans both sides of a real
curvature change. A designer should still be able to identify the
same material without adding a construction edge or changing the STEP
file. The public result contains only original face indices and names.

![Six faces and four faces with the same curvature break and fourteen measured pairs](internal-knot.svg)

The diagram uses the 1.5 mm mixed sample, case 4. Read each column of
the roof from bottom to top, starting on the left. For example A3 is
`cover/roof1-3`. A3 reaches every face in B, while A5 reaches only B3.
A5 and B3 are `cover/roof2-2` and `cover/roof2-1` in their respective
input scenes. The matrix uses the destination's
self-comparison to resolve its numbering.

| Phase | Change | Acceptance criterion |
| --- | --- | --- |
| 1. Locate the break | Try the original comparison first. On failure, identify the remaining multi-span faces. Keep a table from each temporary cell to its source. | A pair of C1 cubics uses one interior knot of multiplicity two. Recover 26 pairs with one visible join or 16 with neither join visible. |
| 2. Preserve trims | Orient the chart outwards. Find crossings on verified parameter curves and locate each on the original directed 3D edge. Propagate each new vertex to its other use. | A tilted opening crosses both knot lines in a 10 × 10 × 1.5 mm plate. The remaining volume is 120.3 mm³. A 1.8 mm radius bore crosses both lines or lies within one cell. Both positions retain `1.5(100 − π × 1.8²)` mm³. |
| 3. Compare material | Insert paired seam uses only on retained intervals. Assemble islands and holes, restrict the exact net, sew a temporary closed body and rerun the support and ownership checks. | The two plate skins yield eight cells. Each wall remains a single face. Compare both directions, including the wall indices and sources. |
| 4. Restore original identity | Map verified cells back to their two original owners and remove duplicate pairs. Never expose a temporary edge or change the stored design. | Swap chart axes, reverse face order and compare both ways after exchange. Reject a change confined to the last span with the first span and join untouched. |

Use the same cuts and placements as for the joined crown. The mixed
case has a face boundary at v = 0.5 only in the first divided copy.
In the internal case neither copy has that boundary. The additional
cuts at 0.31 and 0.67 put the local knots at `0.19/0.69` and
`0.5/0.67`. Each degree-eight net stores 16 controls along the
joined direction with an interior knot of multiplicity seven. The
generator builds both spans analytically and omits the redundant
join controls. It does not run the kernel's subdivision in reverse.

```sh
moon run scripts/verify_sheet_divisions.mbtx "$cad" "$out/mixed" --mixed
moon run scripts/verify_sheet_divisions.mbtx "$cad" "$out/internal" --internal
moon run scripts/verify_sheet_divisions.mbtx "$cad" "$out/weighted-mixed" --weighted-mixed
moon run scripts/verify_sheet_divisions.mbtx "$cad" "$out/weighted-internal" --weighted-internal
```

For the rational versions divide both the crown term and its added
curvature term by `1 + 0.75v(1−v)`. The volume and centroid check
integrates the second span with the substitutions `t = v − 0.5` and
`s = 0.25 − t²`. For example the integral of `sⁿt²` on the upper
half is the full integral of `sⁿ` divided by `8(2n+3)`.

| Representation | Faces in first / second | Pairs at p = 0.50 / 0.5899 / 0.59 / 0.5901 |
| --- | ---: | ---: |
| Mixed | 22 / 16 | 42 / 42 / 38 / 38 |
| Internal | 16 / 16 | 34 / 32 / 30 / 30 |

For the 1.5 mm example the volume is 152.0666666667 mm³ for the
polynomial crown and 151.5430031853 mm³ for the rational one. The
negative control changes only the second span's curvature coefficient
from 1.2 to 1.22. The join and the first span remain in place.

The four new variants cover 144 solids, 144 self-comparisons, 288
directed comparisons and 12 expected refusals. The independent trial
uses cases 4, 9, 10 and 11, both directions and two frames. For the
second frame map the controls to
`(31,53,−8) + (x+2y+2z, 2x+y−2z, −2x+2y−z)/3`.
In both internal variants follow each frame by
`(x,y,z) → (z−21,x+18,y−15)`. Both inputs to any comparison share a
frame. These are controlled exports through an independent reader.

| Check | Measured result |
| --- | --- |
| Read and rewrite in opencascade.js 1.1.1 | 56 of 56 files with one root, valid geometry and successful transfer and write. Largest absolute volume difference below 4.23 × 10⁻¹⁰ mm³. |
| Resolve the rewritten STEP numbers from each unchanged input | 48 self-comparisons. Compare the resulting ordered pairs of names with the direct exports. |
| Compare different divisions of the same material | [c108707](https://github.com/vectie/moonmold/commit/c108707) required repair in all 64 directions. The revised comparison recovered the expected owners in all 64. |
| Substitute the changed second span | All eight comparisons required repair and left no map. |
| Check existing exports | The STEP and exchange JSON files for 43 kernel scenes were byte-identical to c108707. |

An independent rewrite exposed a direction-dependent failure. When the
right wall borrowed a vertex from a roof, its projected parameter could
lie just beyond a repeated knot. Splitting at that value created an
extra span with eight nearly coincident poles. Check the two ends in
the original parameter range before normalizing either end. Reuse the
existing knot only within the parameter and spatial tolerances.
The [regression](../../cad/brep/sheet_subdivision_wbtest.mbt) offsets
a quadratic trim by 4 × 10⁻¹⁴ in both directions. The two traversals
now retain three poles apiece. A real interval of 0.0001 still keeps
all five.

The method needs a verified pullback for each affected edge, a
regular support and unambiguous trimmed regions. Incompatible families
of sections, unverified fitted trims and ambiguous edge picks can
still require repair. Face recovery does not restore the construction
history of a standalone import.

### Independent example

[The grip](../../fixtures/kernel/grip.scene.json) has five elliptical
stations, a spatial cubic centreline, 25° twist and a 0.015 mm fitting
target. Edit a station or a path pole in the source. Use the native
`exchange` command followed by `import-step` in a fresh directory.
Native volume was 43270.777903210954 mm³, reopened volume
43270.777903210925 mm³. The independent Open CASCADE check reported
one valid root and 43270.77790321104 mm³. The maximum sampled trim
residual was 1.081e-11 mm. This tests edge incidence on the generated
surface. It does not bound the entire sweep against an ideal pipe.

The [arch](../../fixtures/kernel/arch.scene.json) uses rational
quadratic sections with a middle weight of 0.6. Direct integration
of the height field predicts 243.8678533753 mm³. MoonMold returned
243.8678533754 mm³ before and after STEP. Open CASCADE returned one valid
root at 243.8678533753 mm³. A separate asymmetric network test
compares positions and tangents at 41 parameters per curve and
checks the interior against the direct sum of the interpolants.

### Clearance on a returning spine

The [overpass](../../fixtures/kernel/overpass.scene.json) sweeps a circle
of diameter 1.5 mm. In plan, the cubic crosses itself at parameters
0.25 and 0.75. Its linear Z coordinate rises by 3.4 mm. The centres
at those parameters differ by 1.7 mm in height. That difference
alone cannot establish the minimum clearance.

1. Enclose each fitted longitudinal interval in the convex hull of
   the four homogeneous rows after projection to Euclidean points.
   All weights are positive. Check the two station planes. The
   interior rows must stay strictly inside and each endpoint row
   must lie on its own plane. Adjacent spans share the station.
2. Compare nonadjacent spans. Disjoint boxes clear most pairs.
   Otherwise test support extrema along candidate axes and refine
   the direction in the difference of the two hulls. A strict gap
   clears the pair. If needed, subdivide each profile into quarters
   by its blossom and test the tighter hulls again. Report the pair
   if the result is still unresolved.
3. For either sign, rises of 3.1, 3.2, 3.4 and 4 mm passed.
   Rises of 0, ±2.8, ±2.99, ±3 and ±3.01 mm were refused. Failure
   to separate the hulls does not prove the surfaces intersect.
4. At 3.4 mm rise and a 0.02 mm fitting target, native, reopened
   and independent Open CASCADE volumes agree at 214.966257463 mm³.
   An independent integral of circular area times centreline speed
   gives 214.953847912 mm³ for the ideal pipe. Tightening the fit to
   0.0025 mm yielded 214.953811416 mm³. Volume error need not fall
   monotonically with a positional tolerance.

### Wall and cap clearance

1. Before stitching, compare adjacent rational rails over the union
   of their knot intervals. Multiply by the positive denominators
   and bound the difference by the resulting Bernstein coefficients.
   A shared station vertex alone does not establish a shared rail.
2. Check each [wall cell](../../cad/brep/wall_contact.mbt) and its
   neighbours. At fixed V the tangent in U is a positive combination
   of forward differences of the evaluated rows. Bound those differences
   over V by the same product construction. Repeat for the other axis.
   Seek a common projection in which every U and V direction pair
   has positive determinant. A monotone parameter path between distinct
   points then has nonzero displacement. Include the wraparound seam.
3. Separate distant cells by their control hulls. For a loft, check
   the plane of each filled end, allowing contact along its attached
   row. A distant cell crossing the extended plane must clear the
   hull of the end. For sweeps reuse the station-plane and span checks
   above, comparing individual cells only within each fitted interval.
4. Subdivide inconclusive cases. Stop at depth 18 per cell, 36 for
   a pair or 32,768 subdivisions across the build. Report the edge,
   pair or cap to the editor. This conservative test can refuse a
   valid shape, especially at a grazing contact or if joining rails
   use different parameterizations.

[Regression pairs](../../cad/scene/wall_contact_wbtest.mbt) use mm.
The rejected column records the signed volume the earlier kernel
accepted. For the valid column both MoonMold and Open CASCADE 7.4
read the STEP back within 1e-12 mm³. Each transferred as one valid root.

| Edit | Rejected case and former volume in mm³ | Valid control and volume in mm³ |
| --- | --- | --- |
| Double the width of a 2 × 2 square over 10 mm | A half turn collapses at 1/3, 40 | A quarter turn, 200/3 |
| Notch tip heights 7, d and d + 0.1 over 10 mm | d = 0.2 crosses the opposite wall, 669.875 | d = 1, 682.875 |
| Square half widths 5, 4, 3, 2 at heights 0, 2, h, 10 | h = 0.2 pierces the first cap, 310.56 | h = 0.8, 325.44 |

### Controlled revisions

For each revision start with a 2 × 2 square centred at the origin.
Keep vertex order. Place a copy at 10 mm, scale by r and rotate by
θ about Z. Use two Through stations with no guide. The intermediate
square at normalized height u has area
`4 ((1-u)² + 2 r cos(θ) u (1-u) + r² u²)`. Its integral gives
`V = 40 (1 + r cos(θ) + r²) / 3` and its first moment gives
`z = 10 (1 + 2 r cos(θ) + 3 r²) / (4 (1 + r cos(θ) + r²))`.
Rotation describes the two inputs. Lofting linearly between vertices
is different from rotating the intermediate sections at constant speed.

Cross ratios 0.5, 1, 1.5 and 2 with angles 0, 15, 30, 45, 60, 75,
90, −90, 105, −120, 135, 150, −165, 170, 175, 179, 180, 181, 195,
270 and 360 degrees. The four exact half turns must fail because
area vanishes at u = 1/(1+r). The other 80 passed, including both
neighbours of each singularity. Each original boundary had eight
vertices, twelve edges, six faces and one shell. Each STEP transferred
as one valid Open CASCADE root. The maximum volume error against the
integral was below 3e−14 mm³ for both the original and independent
reader, and below 1e−13 mm³ for MoonMold STEP readback. Original
and independent axial centroid errors were below 6e−15 mm. Reopened
meshes had zero open edges, nonmanifold edges, orientation errors
and sealed numerical loops. These are observed errors in one family.

### Scope left open

Gordon curves need compatible crossing parameters. Distinct weight
functions increase the resulting degree. Generated caps must be
planar. Cell checks apply to fitted Through and Spine walls.
The path fit still uses sampled residuals. General trimmed offset
and sewn sheet supports require separate contact checks.
The workbench exposes scaled and independently drawn sections,
spline sweeps and rectangular 3 × 3 networks. Guided loft uses
parallel planes or frames along a spline and one editable midpoint
per guide per span. The
base uses its own sketch. A subsequent profile can reference a
previous closed outline in the same part. Region sets, projected
profiles and open rib paths cannot serve as those outlines.
Free spatial rails, arbitrary networks and constraints meeting at
patch corners still need workbench controls.

### Match a shared boundary

1. **Orient the sheets.** [MatchBoundary](../../cad/brep/sheet_recipe.mbt)
   takes the moving sheet, its side, the reference sheet, its side,
   a reversal flag, derivative order and tangent scale. Choose U0,
   U1, V0 or V1 for either side. Normalize the join to moving U0 and
   fixed U1. Reverse only the reference's free parameter if needed.
   [Construct the rows](../../cad/nurbs/continuity.mbt) with a common
   along-edge basis. Multiply the reference's first and second
   homogeneous derivatives by r and r². Elevate the moving surface
   when needed to retain its far boundary. Restore the original axes.
   The [32 pairings](../../cad/nurbs/continuity_test.mbt) check the
   derivatives independently with unequal knot sets and rational weights.
2. **Preserve the solid.** The [direct edit](../../cad/brep/match_face.mbt)
   stores two face references, an order and a positive scale. Rebuild
   finds their single shared edge and derives sides and reversal.
   Match complete tensor rectangles, including rectangular subdomains
   when their wire checks out. Compare the rational rails across all
   spans. Change both uses of each moved side on its supporting plane.
   Check projection directions across the seam, other plane bounds and
   unchanged spline neighbours, then sew and validate the new boundary.
   The [solid tests](../../cad/scene/match_face_wbtest.mbt) change either
   join on a four-panel roof and inherit nonzero curvature in a second edit.
3. **Inspect and revise.** Open [roof.step](../../fixtures/geometry/roof.step)
   and choose Pick geometry → step/242 → Edit face. Keep step/235
   fixed. V0 and U1 run in opposite directions. G0 preserves this
   existing crease. G1 removes its 45° angle. At unit scale G1 leaves
   a curvature difference of 0.5 mm⁻¹, which G2 removes. The readout
   samples eight intervals per knot span from both charts. Compare
   normal curvature in seam-aligned unit frames using the spectral
   norm of the difference of their second fundamental forms. Interpret
   curvature together with angle. A pair of tilted planes has zero
   bending and a visible kink. Sampled maxima are diagnostic.
4. **Use the same edit for AI and replay.** The local face planner can
   suggest only `match_surface[order, scale]` for this selection.
   It cannot select another face. Preview rejects a fold at scale 3,
   clears the candidate readings and keeps the original visible.
   Change to G2 at 0.8 and apply. The [browser trial](../../ui/rabbita-moonmold/browser/tests_parametric_browser_test/step.mbt)
   saves the selection and reopens the revision.
5. **Check independently.** Both panels span 4 × 4 mm over a base
   height of 5 mm. At unit scale the right side rises by 4t, 4t² or
   4t³ mm for G0, G1 or G2. With G2 and scale r the running coordinate
   becomes 4(rt + (1 − r)t³). Integrating height against that coordinate
   gives 192 − 16r mm³. Open CASCADE 7.4 read one valid solid for each
   case. MoonMold reopened all four AP214 rewrites without boundary,
   nonmanifold or orientation errors.

| Revision | Analytic volume mm³ | Open CASCADE mm³ | AP214 back in MoonMold mm³ |
| --- | ---: | ---: | ---: |
| Original | 192 | 192.00000000000006 | 192.00000000000003 |
| G1 × 1 | 544/3 | 181.3333333333334 | 181.33333333333255 |
| G2 × 1 | 176 | 176.00000000000006 | 175.99999999999926 |
| G2 × 0.8 | 179.2 | 179.20000000000005 | 179.20000000000087 |

The direct edit needs matching edge parameters up to reversal. Its
clearance checks are conservative. A moved lateral trim needs a planar
neighbour. Additional curved neighbours must be unchanged spline
patches with a proved joint projection or separated hulls. Holding
the far edge fixes its position only. To constrain its derivatives too,
use the two-ended operation below.

### Blend opposite boundaries

1. **Specify both joins.** The open-sheet recipe
   `Blend(left, start, right, finish)` accepts separate sheets.
   Each join carries side, reversal, order and positive scale. The
   result goes from U0 to U1. For orders k and h use a transverse
   Bézier polynomial of degree k + h + 1. The first k + 1 rows
   satisfy the start equations. Solve from the reversed end for
   the remaining h + 1 rows. This keeps the endpoint conditions
   independent even for two G2 joins.
2. **Keep the face identity.** The closed-solid edit `MatchBand`
   takes a reference, order and scale for each end. Both references
   must border opposite edges of the moving panel. Orient the bridge
   back into the panel's original UV chart, check both seams and
   rebuild the side trims. The bridge replaces the interior of the
   selected panel. It does not interpolate earlier interior points.
3. **Rebuild a change.** In [band.step](../../fixtures/geometry/band.step)
   select step/316 → Edit face → Blend both edges. Keep step/309
   and step/323 as references. Set both orders to G2 and the scales
   to 0.8 and 1. The desktop trial used the local model to propose
   `match_band[2,0.8,2,1]`. The Chinese touch trial used the fields.
   The operation removed two 45° creases. The saved design reopened
   at 337.67619047619 mm³. Native tests also change the base and
   rise from (5, 4) to (4, 2.5) and (8, −2) mm with both ends G2.
4. **Measure the result independently.** On the centre panel let
   X and Z denote running distance and height normalized from 0 to 1.
   The Bernstein ordinates of Z are k + 1 zeros and h + 1 ones.
   For degree n, X has ordinates ri/n through index k and
   1 − s(n − i)/n thereafter, where r and s are the two scales.
   Integrate the product Z X′ by Bernstein multiplication to give
   total volume 304 + 64 ∫ Z dX mm³. G1/G1 and G2/G2 at unit scale
   give the same volume as the original. Check the interior at t = ¼
   as well. Z is 0.15625 for the cubic and 0.103515625 for the quintic.

All nine combinations below used scale 0.8 at the start and 0.95 at
the end, with scale 1 for a G0 endpoint. Rows give start order and
columns give end order. Values are volumes in mm³.

| Start | G0 | G1 | G2 |
| --- | ---: | ---: | ---: |
| G0 | 336 | 346.1333333333 | 351.2 |
| G1 | 327.4666666667 | 336.96 | 342.7657142857 |
| G2 | 323.2 | 331.5657142857 | 337.2571428571 |

Across the nine combinations, original and browser revision, Open
CASCADE 7.4 found one valid solid each. The largest difference from
MoonMold was below 7 × 10⁻¹³ mm³. All eleven AP214 rewrites reopened
with zero boundary, nonmanifold and misoriented edges. This measures
a rectangular family with planar neighbours.

### Blend independent trim edges

The design decision is which pieces of two existing edges to keep
and how smoothly to leave each one. A gap can close while the normals
still jump. Matching the normals can leave a visible change in bending.
Keep the two parent recipes and measure all three quantities separately.

| Phase | Implementation | Acceptance |
| --- | --- | --- |
| 1. Locate | Resolve an active loop and directed interval per parent. Store the parent with its local placement. | Reversing both intervals changes traversal. A missing loop or out-of-range edge stops the edit. |
| 2. Construct | Lift the rational UV curves and their transverse derivatives through each knot cell. Match the two bases before building the patch. | Check all nine order pairs. Test a weighted trim across a knot and a separate case along a crease. |
| 3. Inspect | Compare against the original supports and reject an unresolved fold before thickening. | Report both joins, including angle on a G0 request and bending on a G1 request. Only the requested conditions qualify an end. |
| 4. Revise | Select by pointer or by loop and edge number. Share the typed operation with numeric AI edits. | Reverse one interval, recover, save and load a parent, adjust the other end, apply, reopen and save the open sheet. |
| 5. Exchange | Apply signed normal thickness to the bridge. Validate a second reader's rewrite. | Compare independent integrals, native properties, Open CASCADE volume and reopened topology. |

Start with [the editable design](../../fixtures/geometry/transition.design.json)
or choose **Profile solid** → **Operation** → **Blend trim edges**.
The blue regions are parent sheets. The green grid previews the new
patch. The orange seam belongs to the active parent. Dots mark the
two points that will be joined first. **Source sheets** can save
the selected input or the resulting open sheet. Loading a file embeds
its recipe. Changes to the external file require a new selection.
Use **Edit footprint** for the sketch-derived parents.

On the example, the start trim was changed from 18% bow to 7%,
saved and loaded as an open parent. On the second end, the local
model proposed `trim_join[2,2,0.8]`. Entering the same scale by
hand on touch produced the same engineering scene after reopening.
The volume is 576.199146 mm³. Moving the second bow from −12% to
−8% changes this to 583.024285 mm³ and leaves the first seam fixed.
The parents remain independent. Thickness applies only to the bridge.

For the v37 drawing check keep the detail on `profile-1`, face
`g1/rim/1` at the second seam. Both revisions generated the section
at Y = 15 mm and a 3× detail in PDF, DXF and SVG. Each bill of
materials lists one part with the corresponding volume. Replacing
the face by `g1/rim/99` stopped the job before any pages were
written. The projections are derived views for review only.

#### Rebuild and inspection

`BlendTrims` stores two pairs of sheet and selection. A selection
uses `loop_name` (empty for the natural perimeter), zero-based
`edge` in the validated loop, `from_t`, `to_t`, `order` and
`scale`. The editor shows one-based edge numbers and percentages.
The outward UV vector points right of the oriented chord even when
the interval is traversed backwards. The projected tangent must
advance along the chord. Split a returning edge before use.

In each knot cell substitute the UV spline in the homogeneous
Bernstein basis. For requested orders k and h the cross degree is
n = 1 + k + h. From either end, take rows j = 0 through its order
using H + j DH/n + j(j−1) D²H/(2n(n−1)), omitting zero terms.
D differentiates the support along the scaled outward vector.
The finish rows enter in reverse order. On a crease use the cell on
the retained side. The tests check position, both first derivatives,
both pure second derivatives and twist at 33 stations.

With a native build, set `EXE` to the `native_cad` executable.
Choose an empty output directory for exchange.

```sh
jq '.objects[0].shape[2][1][1]' fixtures/kernel/trim-bridge.scene.json > blend.sheet.json
"$EXE" sheet-joins blend.sheet.json joins.json
"$EXE" sheet-face blend.sheet.json face.json
"$EXE" exchange fixtures/kernel/trim-bridge.scene.json blend-output
```

`moonmold.sheet-joins.v1` reports maxima at nine stations per span.
These are sampled diagnostics. The construction sets the derivatives
algebraically. The fold check uses the separate cell projection and
separation tests. Neither check proves clearance against the rest
of the two parents or solves a junction with a third surface.

#### Independent quantities

The first 28 cases cover an inclined plane, a rise between parallel
planes and a bowed partial interval with a rise. The left trim is
x = 2 + 8(b − 0.5)t(1 − t), y = 8t. The right edge has x = 10.
For the [native fixture](../../fixtures/kernel/trim-bridge.scene.json)
b = 0.71, the interval runs from 0.06 to 0.92 and the rise is 1.2 mm.
The independent evaluator interpolates scalar polynomials and integrates
the full area Jacobian J. For thickness d it integrates
J |d| (1 − H d + K d²/3) with signed mean curvature H and Gaussian
curvature K. A sloping chord changes both X and Y derivatives.
The largest area difference was below 1.1 × 10⁻¹⁰ mm². The largest
volume difference from the ideal offset was 0.002094 mm³ or less
with a 0.001 mm normal fit setting. The tolerance is a length.

Another 28 cases start from the workbench's crowned parents and vary
the bow, weights, intervals, traversal and thickness. Across all 56,
the largest sampled gap was below 1.5 × 10⁻¹⁴ mm. Where requested,
normal angle was below 1.6 × 10⁻¹³ degrees and bending difference
below 4.2 × 10⁻¹⁵ mm⁻¹. Open CASCADE accepted all 56 solids.
All AP214 rewrites reopened with zero boundary, nonmanifold and
misoriented edges. The largest volume difference across readers was
below 6.5 × 10⁻⁸ mm³. These cases cover embedded open sheets.
Live solid references have a separate test below.

### Following a cut on a solid

The [linked insert](../../fixtures/geometry/linked-insert.design.json)
uses two sides of one opening in a crowned panel. Change the opening
once. The panel loses material and the separate insert gains material.
The user owns two edge selections and the join conditions. The
compiler owns the surface copies used to construct the insert.

#### Phase plan and acceptance

| Phase | Implementation | Check |
| --- | --- | --- |
| 1. Select | Resolve a face and an incident edge on the evaluated body. Use one UV interval per oriented edge. | Tilt a 40 × 30 plate drilled at radius 4. Its face area stays 1200 − 16π mm². Check the conics in the original frame. |
| 2. Construct | Retain the live references on either end of a transition. Lower to the existing `BlendTrims` and `SheetSkin` operations in the target frame. | Move a rational boundary, reverse thickness and change the refinement. Check 13 points on the seam against the source edge and check the G2 joins. |
| 3. Revise | Resolve parent occurrences before their consumers, including assemblies without mates. Invalidate on a shape or relative placement change. | Compare cached and fresh builds. Reverse part order, rotate both frames independently and reject a dependency cycle. |
| 4. Repair | Confirm incidence. Check a named path when available and allow explicit replacements. | Restore the opening, then cut it again. On a legacy design without path evidence, split a segment while keeping both old names. Require both picks again. |
| 5. Deliver | Save the design, replay it, export both solids, reopen STEP and regenerate sections, details and quantities. | Compare revisions A and B below. Request a missing detail in C and verify that no package is issued. |

In a new design, make a **Trimmed sheet** with one outline, preview
and apply. Choose **New profile part → Blend trim edges**. For each
end set **Tangent scale** to 0.08. Under **Source sheets**, choose
the source part and **Link a face**. Select `g1/source` and confirm
**Use datum**. Tap the appropriate edge or use **Trim edge**. Select
the first and third edges of L1 in opposite directions. When both
ends use the same face, choose the active end under **Parent** before
tapping. **Keep a local copy** freezes just that end in the current
frame. A linked end takes its placement from the source.

On the saved example select part one and open **Edit profile → Edit L1**.
Set P1 X and P4 X from 18% to 12%. Preview and apply the revision.
The desktop and touch tests compare the native scene with a fresh
replay both before and after the change. The insert has its own 1 mm
normal thickness. Its two G2 joins do not imply a sealed opening,
collision clearance or a manufacturing fit.

| Revision | Panel mm³ | Insert mm³ | Detail on insert |
| --- | ---: | ---: | --- |
| A | 1680.227427 | 61.527478 | `g1/rim/1` |
| B | 1656.958102 | 80.883318 | `g1/rim/1` |
| C | — | — | `g1/rim/99` missing |

The two STEP assemblies reopened with no open, nonmanifold or
misoriented edges. Each volume agreed within 10⁻⁹ mm³ on native
readback. Open CASCADE also accepted each panel, insert and assembly
separately. Its largest difference was below 8 × 10⁻⁸ mm³, using the
sum of component volumes for each assembly. Both rewritten assemblies
retained two closed solids. The two three-page review PDFs passed
structural checks, all six SVGs parsed and ezdxf reported no errors
in the six DXFs.

The independent single-body
test used the initial insert and 27 planar controls. For each pair
of endpoint orders from G0 to G2, set the left boundary to
u = 0.18, 0.12 or 0.24 and the right to u = 0.38. The plane maps
(u,v) to (48u, 30v, 36u). Over 0.25 ≤ v ≤ 0.75 the expected area is
900(0.38 − u) mm², with u the left boundary. Multiply by 1, 1 or
0.8 mm respectively for volume, using inward thickness in the last
case. Maximum area and volume errors were below 2.2 × 10⁻¹² mm²
and 4 × 10⁻¹³ mm³. Open CASCADE accepted all 28. Its rewrites
reopened as closed bodies. Maximum volume difference across readers
was below 6 × 10⁻¹⁰ mm³. Across these cases and revision B, the
sampled gap was below 1.4 × 10⁻¹⁴ mm, requested angle error below
6.7 × 10⁻¹³ degrees and requested curvature error below
1.7 × 10⁻¹³ mm⁻¹.

#### Reference limits

Planar faces use a square chart around the poles. Conic intervals
use rational parameters. A single closed edge that would need new
physical edges requires a split first. A spline face can supply a
rectangular tensor patch or use retained p-curves that reproduce
every oriented wire on the current support. Candidate recipes alone
never authorize an edge. Moving sibling loops is covered. Older
designs have only the face, edge and wire size. Renumbering segments
within a wire of unchanged size can still reuse an ordinal on those
designs. Select each edge again to record the path. Arbitrary imported
p-curves, joint corner solving and whole-part clearance remain open.

### Following a trim through a split

The [split insert](../../fixtures/geometry/split-insert.design.json)
starts on revision C. Its first end spans the two segments on the left
side of L1. The right side moved from index 2 to 3, but the old wall
name at index 2 still exists. The generic topology history describes
changes to those names. By itself it cannot tell which side was meant.

1. **Record intent.** For a named loop on a sheet skin, keep the
   producer, face, incident edge and directed UV curve together with
   the ordered corner positions. The curve's parameter controls the
   join interval. Keep the assembly pose and evaluated surface out
   of this record.
2. **Recover the interval.** Find the start and end on the current
   loop and walk in material order, wrapping across index zero when
   necessary. Compare each complete rational piece to a restriction
   of the picked curve. Both an interior station on a merged edge
   and a chain of shorter edges can match. After a match, use the
   original parameterization on the current support for this join.
   Keep physical edges available for the next pick.
3. **Follow edits.** A growing side keeps its full extent. Align a
   rotated sequence by a unique positive X/Y rescaling and translation
   or by a consistent cyclic shift of at least two surviving corners.
   Combine redundant straight subdivisions when they lie on the
   revised side. Verify each incident wall against the producer and
   named loop. A changed bend with no proven correspondence requires
   a pick. The two ends resolve independently.
4. **Replay and deliver.** On revision B, choose **Add point** in
   L1 to get C. Reopen, inspect **linked interval** on part two,
   then **Remove last** on part one to get D. Editing the panel
   creates no new insert command. Desktop and touch produce identical
   scenes. B and D agree byte for byte. In both directions the
   insert retains all 26 topological entities and a volume of
   80.883318 mm³. All three drawings retain the detail on
   `g1/rim/1`. All nine SVGs parse, nine DXFs pass ezdxf audit and
   three PDFs pass qpdf checks.

The [kernel tests](../../cad/brep/trim_path_test.mbt) split a weighted
side at 0.31 and at 67% of the remainder. The seam from 0.86 to 0.08
crosses both splits. Compare a 21 × 11 grid on the reconstructed
bridge and check the two G2 joins. Reverse the operation and compare
21 points on the interior fraction after merging. Displacing a middle
pole by 0.002 in U defeats the match even though both endpoints agree.
The workbench tests also change height, width and the start vertex
together, compare cached and fresh compilation, and recover after
a rejected kink.

For an independent check, compare the B and C insert recipes under
all nine pairs of endpoint orders. Add four G2 cases using the
intervals 0.12–0.87, 0.95–0.05, 0.28–0.68 and 0.73–0.38. Use
one minus each parameter on the opposite side. Use −0.5 mm thickness
for the last two. In all 13 pairs the STEP and seam reports match
byte for byte. Maximum sampled gap was below 1.8 × 10⁻¹⁴ mm, requested
angle below 2.4 × 10⁻¹² degrees and curvature error below
2.7 × 10⁻¹³ mm⁻¹.

Open CASCADE read and validated all 26 inserts, the C panel and
the complete C assembly. Compare the assembly against the sum of its
component volumes. Maximum volume difference was below 3.9 × 10⁻⁸ mm³.
Reopening all 28 rewrites produced closed bodies with zero nonmanifold
and orientation errors. Each component agreed within 1.1 × 10⁻¹⁰ mm³.
This tests single named loops on persistent support charts.

### Changing the bend and the partition together

Start with the [curved insert](../../fixtures/geometry/curved-insert.design.json).
Its second part still holds the two original picks on a four-sided hole.
The first part now interpolates five points. P5 divides the left side
and moves the material boundary. Choosing only the first physical edge
would shorten the transition. Reusing the old curve would miss P5.

1. **Recover a subdivided rational span.** Let the tangent lengths
   on the two normalized restrictions at their common end be a and b.
   The split parameter is a/(a+b) when both restrictions use the same
   underlying parameter. Check the oriented tangents. Continue the
   longer neighbouring Bézier span over the shorter with the blossom.
   Restrict the candidate again and compare every pole and weight on
   both sides, allowing a common weight multiplier on each piece.
   Retain the other spline knots. Align the surviving corners in
   material order using the [interval rules](#following-a-trim-through-a-split).
   Recheck the entire chain before using it for the join.
2. **Recognize a newly interpolated outline.** The panel editor uses
   equal parameter intervals. At each vertex its derivative is half
   the difference of the next and previous vertices. Verify both
   interior controls of every cubic and locate every original vertex
   in cyclic order. Group the current spans between the two landmarks
   on the solver's copy of the face. Leave the original physical edges
   available for inspection and further selection.
3. **Keep the interior invariant.** Multiplying one middle piece's
   weights by 3.7 revealed an interior displacement of 0.05039 mm
   while both G2 checks passed. A constant multiplier cancels within
   a rational curve. It changes how rows from different parents combine.
   Divide every weight on each full trim and each supporting net by
   that input's first weight before restricting the interval. This
   preserves relative weights across derivative rows. Rebuilding an
   older design with a nonunit first weight can therefore change the
   interior of its blend. Review the new volume before using a previous
   drawing.
4. **Rebuild and deliver.** On the original insert switch L1 to
   **Smooth**, add a point and set **L1 P5 X %** to 17. Preview,
   apply, save and reopen. The downstream operation is unchanged.
   Its first end spans two cubics and its other end now uses edge 3.
   Both desktop and touch reproduced the same scene. The second
   part retained 14 entities unchanged and 12 modified. The detail
   face `g1/rim/1` changed in place and resolves on both drawings.

| Design | Panel mm³ | Insert mm³ | Detail |
| --- | ---: | ---: | --- |
| Four straight sides | 1680.227427 | 61.527478 | `g1/rim/1` |
| Smooth with P5 at (17%, 49%) | 1657.918580 | 71.191192 | `g1/rim/1` |

Both sets of three drawing sheets passed PDF validation and rendering,
SVG parsing and DXF audit. These are review quantities. The sum of the
component volumes gives no assurance of clearance.

Send the straight design, the revision, its touch replay and the
original design to one native scene worker in that order. The first
two calls each executed four analytic operations. The third reused
all four and reproduced the second manifest byte for byte. Returning
to the original executed four operations and restored the first
manifest exactly.

#### Reproduce the independent checks

The [kernel tests](../../cad/brep/trim_path_test.mbt) move both
endpoints, alter the bow, support and weight, and split at 0.08,
0.43 or 0.80 followed by 61% of the remainder. Compare the descending
0.91–0.17 interval with a fresh unsplit pick on a 21 × 11 grid.
Another test splits on opposite sides of a genuine knot at 0.4 and
compares positions and tangents at 81 stations. A changed cubic that
keeps the common tangent but moves the next control fails recovery.

From the repository root use a fresh output directory.

```sh
mkdir -p .tmp
moon build cmd/native_cad --target native --release
moon run scripts/verify_trim_weights.mbtx \
  "$PWD/_build/native/release/build/cmd/native_cad/native_cad.exe" \
  "$PWD/.tmp/trim-weight-review"
```

The [independent calculation](../../scripts/verify_trim_weights.mbtx)
integrates x dy around the four sides of a planar insert and multiplies
by 0.35 mm thickness. First double the first support's weights. Then
use multipliers 8 and 1/4 for the two supports and 1/8 and 16 for
the two trims. Across all nine pairs of endpoint orders
the largest difference from the 2048-panel integral was below
6 × 10⁻¹⁴ mm³. Doubling from 1024 panels changed the estimate by less
than 6 × 10⁻¹³ mm³. Each set of three STEP files and each set of
three seam reports matched byte for byte.

Repeat with the native executable from `a2a33e7`. Doubling the
support weights changed the previous volume by up to 0.00477017 mm³.
At the larger ratios the old kernel failed to integrate six of nine
solids. For all nine unscaled inputs and the unmodified fixture the
STEP files remained identical across the two kernel versions.

The exchange set uses the unscaled and large-ratio versions of the
nine cases. Four more pairs cover reversed partial intervals, a
rational support, a 1.2 mm rise and negative thickness.
Open CASCADE accepted and rewrote those 26 solids, the curved insert
and the revised assembly. The largest volume difference was below
1.2 × 10⁻⁸ mm³. All 28 rewrites reopened with closed, oriented,
manifold bodies. Each individual component agreed within
1.1 × 10⁻¹⁰ mm³. Across these cases sampled gap stayed below
2.4 × 10⁻¹⁴ mm, requested angle below 3.4 × 10⁻¹² degrees and
requested curvature difference below 3.3 × 10⁻¹² mm⁻¹.

The reconstruction needs a regular join and a common oriented UV
chart. A change of degree, an independent change of parameter speed,
a split at a genuine polynomial break or a missing landmark in a
newly interpolated outline may require re-selection. This does not
solve a junction shared by three surfaces.

### Blend two separated rational sheets and add thickness

The [collar](../../fixtures/kernel/collar-bridge.scene.json) uses
two extruded rational quarter circles. The second runs backwards.
The supports end at z = 2 and begin at z = 6 mm. Their transverse
derivatives have lengths 2 and 4 mm. G2 scales of 2 and 1 give the
bridge constant axial speed 4. Its radius is
R(t) = 2 + (b − 2)(10t³ − 15t⁴ + 6t⁵), with b = 3 mm in the fixture.
Build a second control case with b = 2 mm, keeping the same weights.
Apply 0.25 mm inward normal thickness to the bridge alone.

To check the fit independently, write L = √(16 + R′²). At inward
distance s the meridian is (R − 4s/L, 2 + 4t + sR′/L). Integrate
(R − 4s/L)(L + 4sR″/L²) over t from 0 to 1 and s from 0 to 0.25,
then multiply by π/2. The table uses exact integration in s and
20,000 Simpson intervals in t. The constant-radius result also
equals π(2² − 1.75²).

| End radius mm | Reference mm³ | Fit at 0.0005 mm | Fit at 0.00005 mm | Open CASCADE, finer fit |
| --- | ---: | ---: | ---: | ---: |
| 2 | 2.94524311274 | 2.94691441586 | 2.94534794899 | 2.94534794855 |
| 3 | 3.88275677016 | 3.88298396927 | 3.88276246036 | 3.88276245880 |

All four solids passed independent validity checks and AP214
readback. STEP preserves the fitted model. Agreement between readers
does not measure distance to the ideal offset. For b = 3 the tighter
fit reduced volume error from 0.0002272 to 0.00000569 mm³.

### Carry the profiles around a spline

1. **Keep the shape editable.** In [Path loft](../../fixtures/geometry/path-loft.design.json)
   retain each outline, sketch reference, seam and guide when adding
   a path. Divide each height by the last height to give section
   parameters. Use a natural cubic through 2–64 points, parameterized
   by chord length. A position of 50% refers to spline parameter 0.5.
2. **Fit and measure.** Use `Spine` for plain profiles and
   `GuidedSpine` for guide bends with the same 0.01 mm fitting target.
   Resolve the sketch handle to the common seam index. Read both
   transported walls by feature and wall index to measure gap and
   normal angle. The [kernel checks](../../cad/scene/guided_spine_wbtest.mbt)
   verify a remote guide knot, section planes, a 25° twist and
   straight volumes of 243 and 244.565217391 mm³. The
   [editor checks](../../ui/rabbita-moonmold/browser/workbench_design_parametric/path_loft_wbtest.mbt)
   repeat the 58320 and 58695.652174 mm³ straight cases below.
3. **Revise.** In the browser move only P2 of the middle section
   from X 48 to 36 mm. Offset guide P2 by +3 mm on span 1. Carry
   it along (0,0,0), (4,−2,60), (12,6,120) mm. The local model
   proposed 15° of twist on desktop. Enter the same edit on touch.
   Save and reopen, then move section 2 from 50 to 45%.
   The `path_loft` plan accepts one `position[section, percent]`,
   `guide[vertex, span, dx, dy]`, `point[index, x, y, z]` or
   `twist[degrees]` through the existing freeform plan.
4. **Exchange.** Rebuild both browser scenes natively. Open CASCADE
   7.4 read one valid solid per STEP file. Volumes were
   141471.270309541 and 140850.190949973 mm³. The largest absolute
   difference from MoonMold was 3 × 10⁻¹¹ mm³. Reopen both AP214
   rewrites in MoonMold. Both have zero open, nonmanifold and
   misoriented edges, with volume changes below 2 × 10⁻⁹ mm³.
   This checks transfer of the fitted bodies. The sampled fit and
   seam checks do not certify arbitrary paths or global smoothness.

### Guided loft from independent profiles

1. **Author.** Keep the [scale-only operation](../../fixtures/geometry/stations.design.json).
   In [Guided loft](../../fixtures/geometry/guided.design.json), make
   the middle profile 36 × 30 mm and keep both ends 48 × 30 mm.
   Persist the start vertex for each added profile. Use the solved
   trims of an earlier sketch by layer ID, without inheriting its
   solid placement. Re-select or restore a local outline when its
   source disappears. Snapshot nested arrays for pointer editing.
2. **Compile.** Lift lines, circular arcs and cubics as rational
   curves at their heights. Share the kernel's profile correspondence
   with `Through`. A four-edge and five-edge pair gives eight wall
   strips. Rebuild if a referenced outline changes. Validate the
   fitted walls before publishing a new cache entry.
3. **Shape and inspect.** Identify a guide by the base vertex and a
   one-based span. Measure midpoint offsets from the natural cubic
   through that seam's crossings. Insert the same break on all
   guides, evaluating each unedited curve at its own midpoint.
   Draw the selected wall boundary and sample maximum gap and angle
   between neighbouring normals at 17 points on that span. This
   detects a visible kink without certifying continuity between probes.
4. **Revise and replay.** Manual numeric entry, a handle drag and a
   local suggestion all update the same bend records. A
   `moonmold.freeform-plan.v1` proposal for `guided` accepts one
   `guide[vertex, span, dx, dy]` or `station_height[section, z]`
   instruction. Reopen saved actions offline. In the
   [linked cut](../../fixtures/geometry/guided-linked.design.json),
   edit the source width from 48 to 46 mm. The second profile of
   g2 continues to reference g1. The base and final outlines of
   the cutter remain 10 × 8 mm.

For the independent reference, the two sides of the section have
widths A and B. Both start at 48, shrink to 36 and return to 48 mm.
Add the offset to A halfway to the middle height. For each natural
cubic span of length h, integrate endpoint widths a, b and second
derivatives m, n as `h(a+b)/2 − h³(m+n)/24`. Sum the spans for both
sides and multiply by 15 mm for the trapezoidal area integral.

| Middle height (mm) | P2 offset X (mm) | Midpoint X (mm) | Reference volume (mm³) |
| ---: | ---: | ---: | ---: |
| 24 | 0 | 39.75 | 58320 |
| 24 | 3 | 42.75 | 58695.652173913 |
| 24 | 4 | 43.75 | 58820.869565217 |
| 26 | 4 | 43.340909091 | 58930.003928656 |

The [tests](../../ui/rabbita-moonmold/browser/workbench_design_parametric/guided_loft_wbtest.mbt)
check the first two rows. Desktop Chrome exercised a local Qwen
proposal changing 3 to 4 mm, then a save, reopen and height change.
Chinese touch mode used manual offsets. The two desktop volumes and
the linked cut (10401.906834215 mm³) each produced one valid STEP
root in Open CASCADE 7.4, with independent volume differences below
2e−11 mm³. All three originals and three AP214 rewrites reopened
in MoonMold with closed oriented meshes. The linked cut tests exchange
consistency separately from the analytic loft integral.

### Replay evidence

Desktop Chrome exercised a live local proposal changing 15° to 20°.
The saved action retained 20° and the new scale. The manual
[spine](../../fixtures/geometry/spine.design.json) records the 15°
case. [Stations](../../fixtures/geometry/stations.design.json) also
ran on touch. The journal suite reopens both offline and exchanges
their compiled bodies through STEP.

The [network journal](../../fixtures/geometry/network.design.json)
keeps a middle X ratio of 0.45. Desktop Chrome exercised centre
dragging and a local Qwen suggestion changing X2 Y2 from 16 to 18 mm.
The editor derives both crossing curves from the same height. The
saved revision rebuilds offline without the language model.

## v32 thickness record

1. **Offset.** `Freeform(NormalSkin(surface,d,tolerance))` measures
   along the normalized cross product of the two surface derivatives.
   Planes translate exactly. For curved surfaces use the derivative of
   the unit normal, fit bicubic Hermite patches and check position and
   orientation at quarter intervals in each knot cell. Reject sampled
   focal crossings even when both principal directions have inverted.
   The original `Thicken(surface,h)` retains its Z direction.
2. **Sew.** Align both bases exactly and use ruled surfaces for each
   exposed rim. For several smooth walls, synchronize longitudinal
   knots and recheck the fit. Shared trims stay independent of display
   density. Split integration rays at the knots of the trimmed face.
3. **Open.** `Finish(id,opening,Shell(d),stock)` retains the original
   opening plane. Positive d removes material. Negative d adds material.
   For one transverse spline bounded by planes, intersect the parallel
   surface with the shifted planes. Split every seam at the other
   limits, collect plane triples and sew the retained rings.
   `ThroughShell(second,d,tolerance)` opens both planar ends of a smooth
   loft or sweep and closes the thickness along the end normals.
   The workbench's `Hollow` edit resolves the same finish from the
   selected occurrence. Its optional second pick follows repair.
   For convex planar cells use `Openings(additional,d)` after the
   first reference. Miter planar loft walls by their supporting
   planes. Split and cancel shared rim intervals. For a single
   transverse spline, continue the outermost spans by their blossoms
   if the shifted planes would otherwise miss the chart.
4. **Check.** The 10 × 8 mm ramp has volumes 160 and 200 mm³ under
   directional and normal thickness respectively. Test both signs,
   off-grid samples, curvature limits, tube volume after a radius edit,
   manifold incidence, STEP and the original one-opening box. Probe
   shorter distances to other patches at a 7 × 7 grid. For a
   two-end spline sleeve, also check every fitted offset wall
   against itself and the rest of its ring before stitching.
   Keep the closing seam adjacent and compare distant axial
   spans even when the original sweep could separate them.

### Independent readback

Each scene below produced one valid root in Open CASCADE. Volumes are
in mm³. Trim errors measure the sampled distance to incident supports.

| Native scene | MoonMold | Reopened | Open CASCADE | Peak trim error mm |
| --- | ---: | ---: | ---: | ---: |
| [Clipped crown, 0.5 mm](../../fixtures/kernel/crown-shell.scene.json) | 70.2093164274 | 70.2093164274 | 70.2093340620 | 3.73e-9 |
| [Twisted grip, 1.5 mm](../../fixtures/kernel/sleeve.scene.json) | 11503.2709160835 | 11503.2709160835 | 11503.2709046870 | 2.80e-9 |

Check all 62 nonempty proper face subsets of a box for both signs
against independent box differences and mesh incidence. For the
[three adjacent openings](../../fixtures/kernel/openings.scene.json)
the remaining volume is 3200 − 19 × 15 × 9 = 635 mm³. Both readers
return 635 mm³. For the [two-opening crown](../../fixtures/kernel/crown-open.scene.json)
the original and reopened volumes are 63.9388527979 mm³. Open CASCADE
returns 63.9388707034 mm³. Each STEP produced one valid root.

### Limits

The offset-to-parent clearance probes and fit residuals are sampled.
The [cell checks](#wall-and-cap-clearance) on the fitted sleeve
can reject a contact or an inconclusive subdivision. They cannot
certify the ideal offset. [Opening checks](#contact-at-a-sleeve-opening)
cover the fitted ring on smooth two-end sleeves. Other offset
constructions need their own checks at the attachments.
The curved cell path requires a transverse chart
and planar limits. Continuation can fail on a fold or a nonpositive
weight. Two-end sleeves with curved walls require smooth wall joins.
The multi-roof solver needs a common transverse direction and a
consistent nesting of upper and lower envelopes. For mixed joins
each pair must have a known relationship. Gaps in that adjacency,
tangent joins, overhangs and global self-intersection isolation
remain open. The workbench offers one
opening or a pair of spline ends. Larger sets use the native contract.

### A valley and a ridge at the same junction

1. **Recover the order.** The [mixed stock](../../fixtures/geometry/mixed.step)
   has three spline supports meeting at (0,0,8) mm. The previous
   single choice of upper or lower envelope refused it. Record
   the crease direction for each pair from its oriented edge.
   Combine two supports when they have identical relationships
   to every other branch. Repeat to obtain a tree of minima and
   maxima. Refuse incomplete pair information or a tree that
   [cannot be reduced](../../cad/brep/offset_order_wbtest.mbt).
2. **Retrim.** Offset and intersect the underlying surfaces. Retain
   a ridge only when both of its faces contribute to the final
   height. Use the local pair's turn for its winding. A buried
   intersection can have one contributing face and the correct
   height. Reject it. Preserve the uniform rule when all turns agree.
3. **Measure.** The [native case](../../fixtures/kernel/mixed.scene.json)
   uses the height `8 + s min(x, |y|)` over a centred 8 × 4 mm base,
   with s = +1. The [tests](../../cad/scene/mixed_seams_wbtest.mbt)
   also reverse the relief, reverse face order and transpose one
   support. For thickness d use a = 4 − d, b = 2 − d. All slopes
   have magnitude 1, so the moved junction lies at z = 8 − √2 d.
   Integrating in x then y gives
   `V(d) = 4ab(8 − √2 d) + s(ab² − b³/3 − a²b)`.
   Compare shell volume with |V(0) − V(d)|.

   | Relief s | +0.25 mm inward (mm³) | −0.25 mm outward (mm³) |
   | ---: | ---: | ---: |
   | +1 | 51.525568170 | 59.268208857 |
   | −1 | 59.035984836 | 67.778625524 |

4. **Recover and exchange.** Open the stock, pick floor `step/228`
   and choose Shell. At 2 mm the opening closes. Enter 0.25 mm,
   preview, apply, save and reopen. The browser report gives
   51.525568170 mm³. Open CASCADE 7.4 validated eight native STEP
   files, with one root each. Maximum volume error against the
   integral across native, external and both readback paths was
   below 4 × 10⁻¹¹ mm³. All AP214 rewrites returned with zero open,
   nonmanifold or misoriented edges. These junctions use planar
   spline supports. The curved two-face cases below exercise
   normal fitting separately.

### Change one wing without moving its boundary

On the negative y wing of the [curved junction](../../fixtures/kernel/mixed-curved.scene.json)
replace the plane by the polynomial
`f(x,y) = 8 − y + k (x+y)(x−4)y(y+2)`.
The four factors keep the old trims exactly. At k = 0.003 the
degree (2,3) support spans [−5,5] × [−3,3] mm. The other two
supports span [−6,6]². Tracing first in a wider planar chart used
to fail outside the intended stock. When exactly one control hull
is planar, use the curved chart for the trace and the plane for
the transverse height. Keep both trimmed domains and the same
fit tolerance. Swapping the first two faces now preserves volume
within 10⁻¹² mm³ in the four narrow cases.

For an independent check, solve the two horizontal coordinates
of the displaced wing at each integration point. With
`w = √(1 + fᵤ² + fᵥ²)`, solve
`(x,y) = (u,v) + d(fᵤ,fᵥ)/w` and evaluate `f(u,v) − d/w`.
Bisect the crossings with both planes and split the quadrature at
the triple point and side-wall crossings. Increasing the Gauss
order from 12 to 20 changed the reference volumes by less than
10⁻¹² mm³. The k = 0.003 references at d = ±0.25 mm are
51.528142253 and 59.266327781 mm³.

Fourteen cases include two support ranges, two orders of the
narrow supports, k from 0.001 to 0.006 and both signs. Maximum
error against integration was below 1.38 × 10⁻⁶ mm³.
Open CASCADE 7.4 accepted all fourteen STEP solids. The largest
difference from the fitted body across the external reader and
both MoonMold readbacks was below 1.60 × 10⁻⁸ mm³. Each mesh
reopened with zero open, nonmanifold or misoriented edges.
This checks a single curved wing against two planar neighbours.
Two curved wings can still need continuation beyond both charts.

### Unequal curved wings

Reflect the negative y wing across y = 0. Hold k = 0.003 on the
first wing and use 0.003 or 0.006 on the reflected wing. Keep the
third plane at 8 + x. Both sides still interpolate the same boundary
as the flat stock. Changing their interior curvature moves the
offset intersection and the common vertex.

On [unequal wings](../../cad/scene/mixed_seams_wbtest.mbt) over
[−7,7]², both signs originally failed during tracing outside the
walls. On trace failure, bisect each chart margin four times.
Discard a strip only if every rational control point lies strictly
outside the same limiting plane. Positive weights place the whole
strip in that half-space. Trace again at the original tolerance.
Use the uncropped supports for incidence, final trims and exchange.

Repeat the independent integration above, bisecting the two wing
heights at each x to locate their seam. For d = +0.25 and −0.25 mm
the unequal pair gives 51.533384229 and 59.262592397 mm³. Across
twelve cases varying curvature, support span, face order and sign,
the maximum volume error was below 2.78 × 10⁻⁶ mm³. Open CASCADE
accepted one solid per file. Differences from the fitted body were
below 2.37 × 10⁻⁸ mm³ for that reader and below 8 × 10⁻¹⁰ mm³ on
both MoonMold readbacks. This does not resolve missing adjacency
or a singularity inside the retained stock.

### Overlapping offsets

Use two curved roofs over a 2 × 8 mm base centred on x = 0,
open at z = 0. Each roof is the upper half of a radius 5 cylinder
parallel to Y, with its centre at x = ±3 and z = 4. Retain the
lower of the two roofs in the [native example](../../fixtures/kernel/ridge.scene.json).
The rational supports extend past the ridge. The
[regression tests](../../cad/scene/ridge_wbtest.mbt) also exercise the
upper envelope, a closed intersection and three incident supports.

1. Intersect the unshifted patches and clip to the four vertical
   planes. The shared ridge runs at x = 0, z = 8. Verify one shell
   and the same ridge when the order of the supports is reversed.
2. Move all closed faces inward by d. Keep the opening plane fixed.
   Clip both roofs at their new intersection, sharing the same
   trim with opposite orientations. Repeat with negative d. Check
   distance on the retained patches after trimming.
3. For each shifted cell the reference volume is
   `(8−2d) [8(1−d) + 2 ∫₃^(4−d) √((5−d)²−t²) dt]`.
   It gives 120.758821842 mm³ for the original, 49.738043488 mm³
   at +0.5 mm and 215.420108780 mm³ at −0.5 mm. The shell volumes
   are the absolute differences. For the upper envelope replace the
   integral limits by 2+d and 3. At +0.99 mm the remaining opening
   measures 0.02 × 6.02 mm. At +1 mm the operation reports collapse.
4. Restore +0.5 mm after the failure, then reopen the STEP and
   independently verify volume, the opening loop and ridge incidence.

The [graph Boolean](../../cad/brep/graph_boolean.mbt) preserves
the parent supports and a single planar opening when a common knot
line splits the roofs. The [offset solver](../../cad/brep/offset_cell.mbt)
uses the first incident face's edge orientation and the two outward
normals to recover which envelope was retained. Normalize reversed
supports before computing the offsets. Split their intersections
against all other limits. Use each retained ridge twice with opposite
orientations, and its endpoints as trim events for the planar walls.
Recheck the trimmed source faces and edges at quarter points on
the new trims and at retained points of a 7 × 7 grid. The fit target
for multiple supports is 0.0001 × min(1, |d|) mm.

| Envelope | Wall d (mm) | Integral (mm³) | MoonMold (mm³) | Open CASCADE (mm³) |
| --- | ---: | ---: | ---: | ---: |
| Lower | +0.5 | 71.020778354 | 71.020836928 | 71.020836928 |
| Lower | −0.5 | 94.661286938 | 94.660569344 | 94.660569344 |
| Upper | +0.5 | 80.174749161 | 80.174798508 | 80.174798508 |
| Upper | −0.5 | 109.819781864 | 109.819679476 | 109.819679476 |

The largest observed difference from the ideal shell is 0.000718 mm³.
Readback tests measure transfer of the fitted geometry separately.
Each of thirteen STEP files gave one valid Open CASCADE 7.4 root.
Eight vary operand order, sign and envelope. Three combine a dome
and a spline cap on an interior loop. Two start from three planar
spline faces meeting above a triangular opening. The independent
volume differences were below 1.3e−8 mm³. Reopening all thirteen
AP214 rewrites in MoonMold gave differences below 4e−11 mm³ and
zero open, nonmanifold or misoriented mesh edges.

The [editable example](../../fixtures/geometry/ridge.design.json)
uses two 48 × 30 mm height grids. Change the wall from 0.5 to
0.75 mm, then save and reopen. The workbench test compares a manual
operation with a typed proposal and checks recovery without losing
the last accepted shape. The intersection runs exactly along a
repeated knot. A split just beside that knot produced a sliver that
passed integration but failed tessellation. Check the positions on
both supports before using the knot as the split parameter.

| Wall (mm) | Boundary volume (mm³) | Open CASCADE (mm³) | Preview triangles |
| ---: | ---: | ---: | ---: |
| 0.50 | 1243.391497988 | 1243.391497828 | 7140 |
| 0.75 | 1833.440031951 | 1833.440031795 | 7128 |

Both previews used zero numerical loop closures. Each STEP produced
one valid independent root. Reopening each original and each external
rewrite gave a closed mesh and a boundary volume within 3e−10 mm³
of its source. These measurements cover the two height grids
separately from the circular reference case above.

## v33 composition record

### A shrinking trim at grazing incidence

1. **Reproduce.** On a 10 × 8 mm base take the quadratic height
   `6 − 0.08 ((x−4.75)² + (y−3.25)²)`. Its peak is off centre.
   Intersect with a box of height 6 − h. For h > 0 the ideal
   loop radius is √(h/0.08) and the removed volume is πh²/0.16.
   At h = 2 × 10⁻⁷ mm the loss is less than 10⁻¹² mm³.
   Volume alone cannot establish that the loop is present.
2. **Fit.** The [section fitter](../../cad/brep/freeform.mbt)
   already limited the height residual and 3D lifting error.
   For residual H and UV gradient n, estimate the correction in
   the parameter plane by `−H n / (n·n)`. Lift it with the
   surface derivatives. Subdivide when its length plus lifting
   error exceeds 10⁻⁷ mm. Keep the existing residual limit.
   This is a sampled first-order test on regular intersections.
3. **Revise.** The [regression](../../cad/scene/grazing_wbtest.mbt)
   reduces h by factors of ten from 0.2 to 0.0000002 mm.
   Each solid has seven faces with the cap bounded by two traces.
   At zero and −0.002 mm the uncut roof has six faces.
   Repeating +0.002 mm reproduces
   the earlier body and byte-identical STEP.
4. **Measure independently.** Sample every exported cubic span
   at 129 parameters. On the smallest loop, maximum radial error
   fell from 1.0062 × 10⁻⁵ to 9.4944 × 10⁻⁸ mm. The fit grew
   from 10 to 29 spans. The largest three loops retained their
   span counts. All eight distinct accepted solids passed Open
   CASCADE 7.4 inspection. Both STEP readback paths gave closed
   meshes with consistent orientation. The subsequent two-sheet
   trial below includes point contact in the exchange checks.

### Touching an internal subdivision line

A circle of radius 0.05 mm centred at (5.751,5.3) reaches y = 5.25.
That is a subdivision line inside the surface. The curve is regular
there. Counting coefficient sign changes gave a bound of two edge
roots and led to repeated subdivision. At the depth limit the old
solver refused a valid loop.

For an internal quadratic Bernstein edge with coefficients a, b, c,
two sign changes and endpoints clearly away from zero, evaluate
the extremum `(ac−b²)/(a−2b+c)`. If it retains the endpoint sign
or is zero within 10⁻¹⁴ in the scalar field, the edge has no
crossing pair to separate. Keep the cell-wide regularity test.
Leave outer boundaries, higher degrees and ambiguous corners on
the existing path. Test horizontal and vertical contacts in both
directions. This criterion is specific to quadratic edges.

The original sweep, before isolated contact classification,
used twelve peak positions, with nine settings
per position. Each run decreased h from 0.02 to 0.0000002 mm by
factors of ten, then tried 0, −0.002 and +0.002. The 108 requests
produced 88 solids, eleven point-contact refusals and nine refusals
of stock crossing the datum. The latter all used (6.918,5.776).
Replaying all 108 with point classification produced 99 solids,
including eleven six-face results at zero. The same nine invalid
inputs still failed at the roof. Every valid series restored its
earlier STEP bytes. Maximum absolute
volume and sampled radius differences were below 8.36 × 10⁻¹⁰ mm³
and 9.96 × 10⁻⁸ mm respectively. This is a parameter sweep of one
surface family. It does not estimate the failure rate on other parts.

### From a closed loop to one point

1. **Specify the edit.** On a 10 × 8 mm rectangle set X = x − 4.75,
   Y = y − 3.25 and Q = X² + 0.6 XY + 1.25 Y². Two roofs have heights
   A = 7 + 0.018 XY − 0.045 Q and B = 7 + 0.018 XY + 0.035 Q − h.
   Compare the [loop](../../fixtures/kernel/contact-loop.scene.json)
   at h = 0.02 with the [point](../../fixtures/kernel/contact-point.scene.json)
   at h = 0. Multiply A's weights by 1.5ⁱ × 0.75ʲ to change both
   parameter speeds while preserving the physical surfaces.
2. **Compare supports.** [Find a common projection](../../cad/brep/sheet_contact.mbt)
   across swaps, reversals, degrees and knot vectors. Bound the
   projected determinant using both control direction sets. For
   separable monotone rational speeds over the same parallelogram,
   [compose](../../cad/brep/parallel_chart.mbt) a polynomial chart
   with X/W using the Bernstein products C(m,j) Xʲ (W−X)ᵐ⁻ʲ on
   each axis. This extra case requires single spans. Keep both
   original supports on the result.
3. **Separate point and curve events.** For a positive denominator,
   use the signed gap numerator H. At a stationary zero its Hessian
   has the contact type of the gap. Bound signed Huu and Hvv from
   below and |Huv| from above on a cell. Require strict definiteness
   before accepting an interior stationary point found by Newton.
   Check both normals and a positional residual ≤ 10⁻¹⁴ mm.
   [Subdivide uncertain cells](../../cad/brep/section_cells.mbt).
   Merge duplicate witnesses at subdivisions. Preserve independent
   branches. A point contributes no trim edge. Reject a cut that
   would leave a zero-thickness pinch.
4. **Measure.** For h > 0 the loop satisfies Q = h/0.08. The volume
   between the roofs inside it is L = πh²/(0.16√1.16) mm³.
   Otherwise L = 0. Expected common and union volumes are
   503.10875 − L and 604.72875 − 80h + L. Reduce h by decades to
   0.0000002, then use 0, −0.002 and 0.02. Run common in both
   orders and union, plus one lens cut and the reverse cut at zero.
   Each restored STEP file was byte-identical to its initial export.
   Open CASCADE 7.4 validated 28 solids. The pinched cut failed as
   intended. Both direct and AP214 rewrite readbacks had zero open,
   nonmanifold or misoriented mesh edges. Maximum volume difference
   from the formula was below 3.09 × 10⁻¹⁰ mm³ on readback and
   5.64 × 10⁻⁹ mm³ in the independent reader. At 129 samples per
   cubic span, projecting along ∇Q to the analytic ellipse and
   evaluating its height gave distances below 9.65 × 10⁻⁸ mm.
   These are sampled measurements for this family.
5. **Edit in context.** Open the [two network pads](../../fixtures/geometry/contact.design.json),
   edit the second profile and inspect surface contact before trimming.
   Change X2 Y2 from 10 to 9.5, then 10.5 and back to 10 mm.
   Check the contact at (24, 15, 10), two edges forming one loop,
   separation and the restored point. The natural cubic through
   heights 0, 1, 0 has mean 5/8. The restored solid has volume
   48 × 30 × (8 + 2 × 5/8) = 13,320 mm³.

The [revision tests](../../cad/scene/contact_revision_wbtest.mbt)
also rotate the supports and refine knots. The [event tests](../../cad/brep/sheet_contact_wbtest.mbt)
retain a separate crossing line during loop collapse. Boundary
tangency, coincident regions, saddle nodes and singular contact
curves remain outside this isolated-point classification.

**Two simultaneous contacts.** Use the same rectangle and the mean
height 7 + 0.012(x−5)(y−4). Add and subtract half the signed gap
`h − 0.0032((x−2.5)(x−7.5))² − 0.08(y−4)²`. Test common in both
orders, union and the second roof minus the first. At h = 0.2 mm
one closed trim has two edges. At 0.125 the branches meet at a
saddle. Both common orders and the union now succeed. Subtraction
leaves a disconnected vertex link. At 0.12, 0.03 and 0.00002
two loops bound independent regions. At zero both collapse to
points and the cut would pinch. At −0.002 the sheets separate.
Restoring 0.03 reproduced all four STEP files byte for byte.
Open CASCADE validated the 30 accepted results. For an independent
volume calculation let r(x) be the gap at y = 4. The integral of
the positive part of the gap in y is 4 max(r,0)^(3/2)/(3√0.08).
Using 200,000 midpoint intervals in x, native and independent reader
volumes agreed with the calculation within 9.19 × 10⁻⁹ mm³. The
60 direct and rewritten STEP readbacks agreed within 9.20 × 10⁻⁹
mm³. All meshes had zero boundary, nonmanifold and misoriented edges.

The [existing weighted roof cut](../../fixtures/kernel/trimmed-pair.scene.json)
now uses the common chart. Its two trace edges meet at different
vertices on the same loop. The fit uses 544 cubic spans, down from
565. With 129 samples per span the maximum height residual on each
surface went from 3.72 × 10⁻⁹ and 2.68 × 10⁻¹⁰ mm to 3.58 × 10⁻⁹
and 1.81 × 10⁻¹⁰ mm. For an independent volume check use
W = 1 − 0.8u(1−u), x = (6u+4u²)/W and c = 21.6u(1−u)/W.
Integrate the positive part of −cv² + (c−0.096x)v − 0.5 in v,
then integrate against 8 dx. Midpoint sums with 100,000 and
1,000,000 u intervals agree at 20.01563585444 mm³. Native and
Open CASCADE volumes differ from this by less than 1.6 × 10⁻⁸ mm³.
The other 20 previous kernel scenes retained their STEP bytes.

### Four branches at a saddle

1. **Find the junction.** On a shared regular chart, bound the second
   derivatives of the signed gap. Require a negative determinant
   throughout the Hessian intervals. The average Hessian along any
   chord is then invertible, so two stationary points cannot share the
   cell. Verify the stationary zero on the original charts. Match the
   [four tangent rays](../../cad/brep/saddle.mbt) to distinct transverse
   exits. Subdivide or refuse ambiguous cells.
2. **Build the retained regions.** End each branch at the junction.
   Trace the separate rings and split touching holes along a separating
   isocurve. Check the link of the solid vertex after sewing. For the
   [quartic example](../../fixtures/kernel/saddle.scene.json) above,
   the expected common and union volumes are 539.593231637 and
   580.406768363 mm³. All 27 previously accepted results kept their
   STEP bytes. Both zero-thickness differences still fail.
3. **Edit and inspect.** Open the [network example](../../fixtures/geometry/saddle.design.json).
   Inspect contact before trimming. Change X2 Y2 from 10 to 9.5 mm and
   back. Four branches at (24, 15, 10) become two disjoint curves and
   recover their original junction. The restored solid measures
   13,680 mm³. The desktop and touch tests exercise both languages.
4. **Move the junction and check exchange.** On [0,10] × [0,8] take
   heights 6 ± 0.04((x−a)(y−b)−t). Move the centre, switch between
   quadratic and cubic patches, change rational parameter speeds and
   use t = 0, ±0.0125. Independently integrate the absolute gap by
   quadrants. For h = |t| and a quadrant of area A > h, the integral
   of max(xy−h,0) from its corner is
   (A²−h²)/4 − h(A−h) + h² ln(A/h)/2, with limit A²/4 at zero.
   Of 36 requests, 29 passed and seven cuts at t = 0 pinched. Native
   error stayed below 1.14 × 10⁻⁹ mm³. Open CASCADE validated and
   rewrote all 29. Its measurements and both sets of readbacks agreed
   within 1.29 × 10⁻⁸ mm³. The 58 readbacks contained 60 closed bodies
   with consistent mesh orientation. Restoring the centred junction
   reproduced both common orders and the union byte for byte.

**Location check.** For both families integrate the first moments in
y analytically and compare 200,000 and 1,000,000 midpoint intervals
in x. For the moving junction split each strip at the zero of the
linear gap. Combine separate STEP solids by volume. The largest
centroid displacement over the 59 accepted results and 118 readbacks
was below 1.62 × 10⁻⁹ mm against the finer integral. This check
compares MoonMold's measurements of the original and reimported
geometry. The independent reader supplied volumes and validity.

This covers isolated interior saddles with four distinct exits.
Coincident patches, higher-order stationary zeros and arbitrary
unrelated parameterizations still require separate treatment.

### Selecting regions on two sheets

**Outcome.** Keep the left lobe on the second surface and restore
the right lobe to its original surface. Change the underlying curves,
preview the choice and reopen the delivered part. A changed topology
must never silently transfer the choice to another lobe.

1. **Partition the shared footprint.** [Trace both supports](../../cad/brep/sheet_regions.mbt)
   over their common XY rectangle. Keep oriented outer and inner
   wires on each original support. Integrate area and first moments
   on the projected curves. Sum the areas against the rectangle.
   Choose an interior point away from the edges. An exterior region's
   centroid can be inside a hole.
2. **Choose and sew.** The native [example](../../fixtures/kernel/mutual-trim.scene.json)
   uses `MutualTrim(first, second, picks)`. Each pick stores x and y
   in the pair's shared frame, `first_above` for local order and
   `use_second` for material choice. [Cancel opposite edge uses](../../cad/brep/mutual_trim.mbt)
   where both sides choose one support. Sew the surviving caps to
   the common floor and walls. Propagate split points across both
   caps as well as walls. The [quadrant test](../../cad/brep/sheet_regions_test.mbt)
   checks all 16 choices, reversed input order and ambiguous picks.
3. **Rebuild the same choice.** Both operands and the picks belong
   to one compiler instruction. Require exactly one point strictly
   inside each current region, with the same sheet order. The
   [revision test](../../cad/scene/region_pick_wbtest.mbt) holds the
   left lobe at h = 0.12, passes through contact at 0.125, reweights
   one support by 1.5ⁱ and stops at the merge at 0.2. Restoring
   the initial values restores the STEP bytes. Separate tests
   cover seven positions of two partially overlapping rectangles.
4. **Edit and review.** In [the workbench](../../ui/rabbita-moonmold/browser/workbench_design_parametric/sheet_regions.mbt)
   start with a network pad and add another. Select **Fixed points**
   on the second pad. Union starts with the upper surfaces. Other
   modes start with the lower surfaces. The result always occupies
   the overlap. Tap a label, use the list or ask to keep region 1 on
   g2. Review the proposed change before applying it. In the
   [saddle design](../../fixtures/geometry/saddle.design.json) one
   quadrant switches from g1 to g2, adding 360 mm³. Desktop AI and
   touch selection both reopen at 14,040 mm³. Undo then redo gives
   byte-identical saved designs in both cases. Changing X2 Y2 to
   9.5 mm disables preview until restored or explicitly reselected.
   Reselection resets all choices to the lower surfaces.
5. **Verify both directions.** On [0,10] × [0,8] use two heights
   m ± d/2 where m = 7 + 0.012(x−5)(y−4) and
   d = h − 0.0032((x−2.5)(x−7.5))² − 0.08(y−4)².
   For (h, U speed) = (0.03, 0.875), (0.12, 1), (0.125, 1.5)
   exercise all eight choices. For (0.2, 1) exercise all four.
   Integrate each strip in y at its gap zeros. A change of support
   contributes −d to volume density and −md to the vertical first
   moment. Compare 200,000 and 1,000,000 midpoint strips in x.
   Open CASCADE 7.4 validated and rewrote all 28 results. Direct
   and rewritten STEP yielded 56 single bodies with closed,
   consistently oriented display meshes. Maximum absolute volume
   error across all readers was below 9.23 × 10⁻⁹ mm³. Native and
   reimported centroids were within 3.65 × 10⁻¹¹ mm of the finer
   reference. Two additional stale selections failed at split and
   merge. All 59 previous saddle results kept their STEP bytes
   and nine zero-thickness differences were again refused.
6. **Locate the limit of a saved point.** At h = 0.12 use the two
   lobe centres and (5,1) for the exterior. Translate both inputs
   along X, keeping the three picks fixed in the operation frame.
   The first contact occurs at an absolute shift of
   √(6.25 + √(0.12 / 0.0032)) − 2.5 ≈ 1.017630503 mm.
   Zero, ±0.5 and ±1.01 mm retained the left choice. At contact,
   ±1.02 and ±1.5 mm all six requests required new picks. Moving
   the three picks by the same offset recovered the original volume
   and the expected shifted centroid in each case.

**Limits.** Both pads must be graphs on the same datum with
monotone separable XY coordinates. The workbench exposes the first
two network pads. The native example also accepts rational control
nets. Geometry remains on the authored supports. Curved intersection
traces have finite fitting tolerance. `MutualTrim` selects the region
containing the saved point. Use it when the location
determines what to retain.

### Following a moving boundary

**Goal.** Keep the left lobe even when it no longer covers the point
where it was first selected. Preserve the fixed-point meaning of
older files. A user must be able to tell which choices need attention
after a split or merge.

1. **Name the boundary.** Use [oriented rim intervals](../../cad/brep/region_track.mbt)
   measured from both ends of each side of the common rectangle.
   For internal loops, follow opposite uses of the same trim from
   a hole to its child. Record each level of nesting, the number of
   siblings and how many lie entirely to each side in X and Y.
   Evaluate extrema on the curves. Include the local order of the
   two supporting sheets. Refuse duplicate identities.
2. **Compile and replay.** [FollowTrim](../../fixtures/kernel/follow-trim.scene.json)
   takes two forms and a complete list of boundary keys and surface
   choices. Evaluate each key once on the current arrangement, then
   sew in geometric order. Both operands and choices participate in
   cache identity. A [ramp test](../../cad/brep/region_track_test.mbt)
   moves a crossing from x = 2 to 7.5 with volume 640 − 4x².
   A separate test retains a central disc inside a moving annulus.
   The disc and exterior have the same local sheet order.
3. **Keep junctions interior.** On the quartic example with a shift
   of −1.2 mm and U weights 1.5ⁱ the cell-centre iteration finds
   another extremum. The saddle lies at u ≈ 0.290076, v = 0.5.
   [Check proposed dividers](../../cad/brep/saddle.mbt) for a
   stationary zero with indefinite Hessian. Try thirds, fifths
   and sevenths if bisection would hit one. Verify all four exits
   before accepting a junction. The [revision tests](../../cad/scene/region_track_wbtest.mbt)
   compare full boundaries with a fresh manual selection.
4. **Repair locally.** Select **Choose regions** on g2. Tap a label,
   choose from the list or request “Keep region 1 on g2”. The
   [editor](../../ui/rabbita-moonmold/browser/workbench_design_parametric/sheet_regions.mbt)
   preserves saved order while all keys survive. Changing X2 Y2 in
   the saddle example from 10 to 9.5 mm retains two choices and
   shows one question mark. Going back after confirmation requires
   two choices. Preview waits for explicit confirmation. Until then
   restoring the original geometry also restores its choices.
   Check this before resolving dependent faces. Switching between
   valid fixed and boundary selections preserves current material.
5. **Compare independently.** In the preceding gap formula replace
   x by x−δ in the quartic factor only. Keep the mean height, frame
   and floor fixed. For the same four pairs of h and speed, use
   δ = 0, ±0.4, ±1.05 and ±1.2 mm. Use the second sheet for the
   left lobe or the single merged lobe. Every tracked STEP file
   matched a fresh manual selection byte for byte. Fixed points
   matched in 16 cases and required reselection in 12. A split and
   a merge with obsolete keys were refused. Open CASCADE 7.4
   validated and rewrote 28 bodies. All 56 readbacks produced one
   closed, consistently oriented mesh. Across the original, external
   measurement and readbacks, volume error was below 9.47 × 10⁻⁹ mm³.
   Native and reimported centroid errors were below 5.24 × 10⁻¹¹ mm.
   Replaying the earlier saddle and fixed-point sets preserved 87
   STEP files and all eleven expected refusals.

**Limits.** This identifies the current geometric role, such as
“left lobe”. Two features that exchange places between revisions
cannot be distinguished by history from these keys alone. A new
rim interval may invalidate other keys on its side. If projections
and nesting cannot separate siblings, select fixed points explicitly.
For folded returns and complete cylinders use [connected material
regions](#selecting-material-on-a-folded-wall). Arbitrary imported
trim loops still need chart-specific references.

### Selecting material on a folded wall

**Goal.** When one tool reaches both ends of a clip, shorten either
end independently. Retain the choice when the tool moves. Show the
user what needs review if the other end leaves the tool or returns.

1. **Partition the shared volume.** [Imprint both operands](../../cad/brep/spatial.mbt)
   once for the common. Preserve the originating face before splitting
   each patch. Align events on adjacent faces, stitch the common and
   attach each cavity to its enclosing shell. Each connected volume is
   selectable. [Inspect a draft](../../cad/scene/boundary.mbt) with
   `material-regions FORM REPORT.json`. FORM is the shape array
   `["TrimMaterial", stock, tool, []]` for an initial inspection.
   The [curved example](../../fixtures/kernel/trim-material.scene.json)
   includes a saved selection. Pass its `objects[0].shape` to inspect
   how those choices bind after editing either operand.
2. **Resolve both charts.** The `moonmold.material-regions.v1`
   report gives the volume, part-space centroid and `faces` of each
   region. The `previous` field is null or a one-element array with
   the matched choice. Each [face witness](../../cad/brep/material_regions.mbt)
   names the operand, producers, chart type, orientation, wire count
   and interior coordinates on the original support. Plane coordinates
   use the original rim except on a complete cylindrical operand. Validate
   a one-to-one correspondence between connected supports and between
   regions. For the fourth operand supply one
   `{"faces": [...], "remove": true}` or false choice per region.
   The compiler includes the operands and all choices in identity.
3. **Subtract and check.** Reverse the chosen tool faces and remove
   the corresponding oriented uses from stock faces. Rebuild the
   remaining islands on their original supports. Check incidence,
   vertex links and shell orientation. An isolated exterior contact
   with a plane has no shared volume. Require a definite Hessian
   over each incident cell, a stationary zero, interior membership
   and opposing material sides. Keep internal pinches unresolved.
   The [revision tests](../../cad/scene/material_trim_wbtest.mbt)
   rotate both operands, mix unrelated witnesses, change placements,
   cross exact tangency, replay a rejected edit and compare STEP bytes.
4. **Edit and repair.** In [the editor](../../ui/rabbita-moonmold/browser/workbench_design_parametric/material_regions.mbt)
   choose **Selective cut** in **Result**. The list shows volume and
   centroid Z in the tool frame. Tap a label or use the list. Confirm
   the full set. A local proposal such as “Cut region 1” edits the
   same choices. Saved order supplies the numbers. On a split or loss
   keep surviving selections, mark new ones with **?** and require
   confirmation before preview. Include a changed upstream operation
   in this review before a downstream pick tries to resolve.
5. **Compare independent quantities.** The [U clip](../../fixtures/geometry/clip.design.json)
   has two 2,880 mm³ cuts at the same projected location with depths
   5 and 29 mm. Removing only the first leaves 18,720 mm³. Shortening
   the tool from 34 to 15 mm keeps the first choice. After confirming,
   changing back requires one new choice. The [spring clip](../../fixtures/geometry/spring.design.json)
   uses circular sections with radii 10 and 20 mm, length 30 mm and
   a cubic blade edge x = 2.5 + 0.004z². Moving the cutter by
   −0.5, 0 and 0.5 mm gives 18,546.8583, 18,696.6741 and 18,847.1888
   mm³ respectively. Check the side of the remaining centroid too.

For the smaller native return, the radii are 1 and 2 mm and the
length is 4 mm. Eight cuts with a plane and six with a curved
blade use the same rational wall on both branches. For the blade
x = a(y) + bz² integrate horizontally between that curve and
min(z, √(r² − z²)). Subtract the inner sector from the outer sector.
The lower branch follows by reflection. The final example reverses
the bow in Z and varies the blade in Y. The retained body measures
24.26288016 mm³ with centroid Z near −0.23049844 mm.

For twenty more selections, use a wall with two crowns, −2 ≤ z ≤ 2,
0 ≤ y ≤ 4 and a back at x = −1. With t = |y − 2| the front is
x = 2 − (z² − 1)²/4 + k(3z − z³)/2 − 0.15t² + 0.025t³.
The last two terms follow from natural cubic interpolation. The
plane x = 1.92 touches just one crown at k = ±0.08. Integrate
each cubic strip up to contact, then integrate over z. Confirm
the surviving choice when the opposite crown disappears. The four
obsolete pairs at ±0.08 and ±0.10 were refused.

Open CASCADE 7.4 validated and rewrote all 34 native bodies.
All 68 native and rewritten STEP readbacks had one body and a
closed, consistently oriented mesh. Across these trials volume
errors stayed below 1.71 × 10⁻⁸ mm³ and native and reimported
centroid errors below 4.09 × 10⁻¹⁰ mm. The workbench examples
use different dimensions and have separate checks.

**Limits.** These choices refer to connected material inside two
solids. For an open sheet a trim still needs a separate side and
boundary choice. Moving a boundary past a saved chart witness or
changing the number of incident supports can require confirmation.
Coincident supporting planes and an empty
common have explicit diagnostics. A general change of parameterization
can move the point corresponding to the saved UV. Tracking arbitrary
imported loops through such a change remains open.

### Moving a cylindrical seam

A spin around the axis of a complete drill leaves the cut unchanged.
On the small spring return, start with a vertical tool of diameter
0.36 mm, length 6 mm and centre at (x, 2, 0). Remove only the upper
intersection. Keep those two decisions for each subsequent rotation.

| x in mm | Trim on the cylinder | Rims | Remaining volume in mm³ |
| ---: | --- | ---: | ---: |
| 0.35 | Through the two curved walls | 2 | 28.16896036 |
| 1.10 | Through the outer wall and end face | 2 | 28.21663694 |
| 1.40 | Open notch at the end | 1 | 28.26538493 |

1. Inspect both end planes and the two axial seams before sharing a
   barrel chart. Measure the angle from a projected edge of the other
   operand. Retain both barrel producers. The chart follows a rigid
   motion of the pair. For two complete cylinders use the other axis
   or the offset between axes. Coaxial cylinders supply no radial
   direction, so they retain their original charts.
2. Group fragments only across shared edges of the barrel within
   each volume. Count loops after excluding the internal meridians.
   A witness on an internal meridian still belongs to the support.
   A witness on a physical boundary needs review. Preserve the
   actual trimmed faces, including their original seams, for the cut.
3. Rotate by 35°, 90°, 155°, 180°, 270°, 335° and 360° from the
   initial orientation. Before grouping, the open notch needed new
   choices at 90°, 155°, 180° and 270°. All 21 edits now keep both
   choices. All 24 STEP files matched the earlier confirmed cuts
   byte for byte. Moving from 1.40 to 1.10 mm changes the loop count
   and requires confirmation.
4. Integrate the positive height between max(x, √max(0, 1 − x²))
   and √(4 − x²) over the tool disk. Subtract this volume and its
   first moments from the 270° annular sector. Open CASCADE validated
   and rewrote the 24 solids. All 48 readbacks were closed and
   oriented. Volume errors stayed below 2.37 × 10⁻⁸ mm³ and
   centroid distances below 1.30 × 10⁻⁹ mm.
5. End the drill inside the upper branch at z = 1.45 mm for the
   first two positions. Include a planar end witness. For the
   independent integral clamp the upper limit at 1.45 mm. The
   bodies measured 28.22158581 and 28.23870822 mm³. All 14 edits
   kept the original choices. Open CASCADE validated and rewrote
   all 16 bodies. The 32 readbacks passed the same mesh and
   measurement checks. In a separate reference test, incline the
   original three pairs together. All 21 inspections kept the same
   side, including six with a meridian exactly on a saved witness.
6. Export the spring and drill to separate STEP files. Reopen each
   one, pick once on the imported pair at x = 1.40 mm and spin the
   cylinder. Swap stock and tool, pick anew and repeat. The upper
   intersection has the same volume in both directions. With the
   cylinder as stock, subtract that volume from 6π × 0.18². The
   cylinder retains 0.60177664 mm³. Check the first moment in Z
   to distinguish equal-volume cuts. All 14 edits kept the original
   side. Open CASCADE validated and rewrote all 16 results. All 32
   STEP readbacks had one closed solid. The largest centroid error
   in this group was below 1.23 × 10⁻⁹ mm.

This covers complete cylinders with two axial seams. It preserves
choices while editing the same imported operands. Replacing a source
file can renumber the faces. A previously trimmed barrel or a change
to the edge that supplies the angular origin also needs separate
evidence.

### Moving a trim through an intersection

1. **Restrict the chart.** Take two positive height fields over
   rectangles on the same XY datum. Invert each monotone coordinate
   at the limits of the shared rectangle. Snap exact knot hits before
   [restricting each surface](../../cad/brep/roof_window.mbt).
   For Bernstein weights C kⁱ lʲ the polynomial net with the same
   poles describes the same locus. This permits two independent
   fractional parameter speeds. Keep the original surfaces and
   use these temporary charts only for finding the intersection.
2. **Follow the boundary.** On each edge of the gap numerator,
   isolate stationary zeros span by span. Opposite signs of the
   inward derivative and the along-edge second derivative put two
   branches inside. Equal signs leave an isolated boundary contact
   between distinct tangent planes. Report that point separately
   from a stationary zero of the full gap. [Split at the event](../../cad/brep/roof_grazing.mbt)
   so both branches share a vertex. If a hole touches its outer
   wire, split the retained face along an exact isocurve. Reject
   cuts that would connect shells only at the contact vertex.
3. **Rebuild the solid.** [Cancel oriented rim uses](../../cad/brep/roof_trim.mbt)
   where the same cap survives on both sides. Retain the outer stock
   for differences and both outer regions for unions. Match the
   heights of neighbouring wall edges, including steps. Keep the
   original cap supports and identify the wall producer from the
   active footprint limit. Also check a nested tool, an overhanging
   box and a cut that detaches a second solid.
4. **Measure.** The [rim case](../../fixtures/kernel/overlap-rim.scene.json)
   and [union](../../fixtures/kernel/overlap-join.scene.json) use
   X = x − 5, Y = y − 4 and mean reference height M = 6 + 0.015 XY.
   Roof A is M − 0.04(X² + Y²) on [0,10] × [0,8]. Roof B is
   M + 0.04(X² + Y²) − h on [t,t+8] × [1,9]. At h = 0.08 the
   curve is a unit circle clipped by x ≥ t. For the common volume,
   integrate A over the overlap and subtract
   `0.08 (3 acos(d) − d(5−2d²)√(1−d²))/6`, with d = t − 5
   clamped to [−1,1]. Use volume complements for the other operations.
   At h = 0 follow the contact through t = 4.5, 5 and 5.5.
   [Regression tests](../../cad/scene/roof_window_wbtest.mbt) include
   incremental edits, restoration, detached products and display densities.
5. **Replay the edit.** Open the [workbench example](../../fixtures/geometry/overlap.design.json)
   and inspect the second pad. The shared rectangle measures 24 × 30 mm.
   X1 Y2 at 10 mm gives a boundary contact at (24, 15, 10).
   Lower it to 9.5 to see an arc. Restore 10, then move the second
   workplane from X = 24 to 12 mm. The shared width grows to 36 mm
   and the surfaces separate. Restore 24 and apply. The retained
   half of the symmetric lower pad has volume 6,660 mm³.

The first series tried 55 operations. Two cuts pinched at zero thickness
and two at t = 4 produced nonmanifold vertices. The other 51 passed.
Changing both sheets' parameter speeds gave 33 more exports. Another
64 shifted the boundary to either side of t = 4 and 6 by 0.01, 0.001,
0.0001 and 0.00001 mm. All 148 STEP files passed Open CASCADE 7.4
validation. At 129 samples per cubic span, maximum radial error was
below 2.63 × 10⁻⁸ mm and maximum height residual on either roof was
below 2.58 × 10⁻⁹ mm. The eight restored files were byte-identical.

Reflecting the models and swapping X and Y brought the moving rim
in from each of the other three sides. Each native run reproduced
the same 51 intersection edge counts and four refusals. Maximum
absolute volume error stayed below 5.50 × 10⁻⁹ mm³. These 165
placements were checked separately from the STEP round trips.

Three narrow trims initially failed to mesh on both STEP paths.
When ear clipping stalls on a tiny residual fan, [scale the area
test by its span](../../cad/brep/triangulate.mbt) while preserving
the shared edge vertices. The 296 direct and AP214 readbacks then
gave 308 closed, consistently oriented product meshes with no
nonmanifold edges. Summing every product per file, the largest
volume deviation from the analytical calculation was below
5.50 × 10⁻⁹ mm³ across native, independent and readback results.

This path requires axis-aligned rectangles with a common base and
monotone, separable XY projection. The stationary contact proof needs
a shared basis after reparameterization. Multiple interacting grazing
events, oblique boundaries, previously trimmed footprints and general
folded charts still need independent coverage.

### Keeping a pick when the trim moves

Compare the common solid above at t = 3, 4, 4.5, 5, 5.5, 6,
6.25 and back to 3. At 4 the dome top and one wall split. At
4.5 the top rejoins. At 6 the bowl top disappears. Even when
the original bytes return, the two arcs of the loop still
have the same pair of producers. Their endpoints have the same
owners too. The history report correctly leaves both groups
ambiguous. Selecting either branch needs more information.

1. Bind the selected point in part coordinates and serialize the
   existing reference. Keep the named producers, occurrence,
   orientation and support role.
2. On a fitted trace, evaluate the [local tangent](../../cad/brep/datum.mbt)
   at the saved point using the two surface normals. The oriented
   curve determines its sign and supplies the tangent when the
   normals are parallel. The edge midpoint can move as the trim
   changes. It still defines the ordinary edge datum.
3. Require [a single compatible descendant](../../cad/brep/repair.mbt)
   containing the point in the edge interior. If it disappears,
   ask the user to pick again. For older files, also accept an
   exact match to the previously stored midpoint direction after
   checking membership and role. Rebinding an older off-centre
   pick records its local direction for subsequent edits.
4. [Reopen six picks and move the rim](../../cad/scene/roof_window_wbtest.mbt).
   Separately, sample 32 points on each branch and vary t through
   19 positions including a restore. Repeat with h = 0.06 instead
   of 0.08, so every point leaves the intersection. The independent
   membership check is h = 0.08 and x > t. Of 2,432 decisions, 676
   should resolve. The midpoint test lost 548 of those. The local
   test retained all 676 and refused the other 1,756. Compare
   each saved direction with the unit vector along
   `(−Y, X, 0.015(X² − Y²))`. The largest vector difference was
   below 2.63 × 10⁻¹². All 64 earlier off-centre references
   reopened on the original solid. Moving the rim before picking
   again still required reselection for those older references.

These checks cover picks on the stationary part of a moving trim.
Tracking a branch when its supporting surfaces change and the
selected point itself moves still needs a design reference.

### Move a second cut through a bore and a slot

The first cut removes material from A. Combining it with B must
respect both holes even when B shares the floor or every outside
wall. Otherwise an apparently local edit changes another feature.

1. **Recover the trim events.** For two polynomial height fields,
   [restrict both original surfaces](../../cad/brep/trim_events.mbt)
   to the existing wall. Use a line on a vertical plane or four
   rational arcs on a vertical cylinder. Align homogeneous degrees,
   isolate roots including tangencies and test the result on the
   actual edge and the other support. This path accepts a single
   regular Bernstein lattice with geometric weight progression
   per surface. Other pairs still use general spatial intersections.
2. **Rebuild the boundary.** Split coincident, equally oriented
   planar faces at events from both operands. Carry the splits to
   adjacent faces. Separate touching interior loops at the shared
   vertex and keep the unrelated holes. For display, sample both
   traces at common distances along the tangent near a cusp.
   The exact boundary remains the input to volume and exchange.
3. **Edit and recover.** [Move the bore](../../cad/scene/recut_wbtest.mbt)
   from d = 0.7 to 1.6. Reopen the selected point on the surviving
   part of the split roof and reject the point now inside the hole.
   Restore 0.7 and compare the entire boundary to a cold compile.
   At internal tangency both orders of difference would pinch at
   one vertex. Check that both fail while common and union close.
4. **Check independent quantities.** Set X = x − 5, Y = y − 4,
   R² = X² + Y². Use A = 6 + 0.015XY − 0.04R² and
   B = 5.92 + 0.015XY + 0.04R². Keep the radius 0.5 bore at
   (8, 6). Move a [radius 0.6 bore](../../fixtures/kernel/recut-bore.scene.json)
   to (X,Y) = (d,0) or (0.8d,0.6d). Test both sides of 0.4
   and 1.6, both tangencies, offset and equal footprints and a
   restore. Replace the moving bore with a [31° slot](../../fixtures/kernel/recut-slot.scene.json)
   with local bounds [d,d+0.73] × [−1.1,1.1] at d = 0.7, 1, 1.1.

Let D be the integral of A over both openings. A circular hole at
p removes πr²(A(p) − 0.02r²). For the slot use the first two
moments of the rotated rectangle. Let L be the integral of
0.08(1 − R²) over the moving opening inside the unit disk.
For the overlapping circles split at (1+d²−r²)/(2d), integrate
in the chord direction and use Simpson quadrature with 2,048
intervals per arc after sine substitution. For the slot use
the circular segment integral in the test. Relative to the
uncut pair, common loses D − L, union and A minus B each lose L.

| Check | Cases | Maximum absolute volume error (mm³) |
| --- | ---: | ---: |
| Native boundaries | 56 | 4.42 × 10⁻⁸ |
| Open CASCADE 7.4 valid solids and rewrite | 56 | 7.87 × 10⁻⁸ |
| MoonMold reading original and rewritten STEP | 112 | 5.21 × 10⁻⁸ |

The 116 reopened meshes had zero open, nonmanifold or misoriented
edges. Returning to d = 0.1 restored both orders of common and
union byte for byte in STEP. These tests used vertical walls.

**Workbench replay.** In the [editable part](../../fixtures/geometry/recut.design.json)
the lower of two network pads changes at x = 21. Put X = x − 20,
Y = y − 20. Integrate 10 + X/20 + XY/400 − 0.1 max(0,x−21)
on [0,40]² to obtain 15,278 mm³ before cuts. Subtract 153.28 mm³
for the square and integrate the same height on the 8 × 6 slot
rotated 30° at (a,15). For its positive part use the four corner
values of max(0,x−21)³ with alternating signs divided by
6 cos(30°) sin(30°), starting positive at maximum x.
At a = 19, 19.5 and 26 the remaining volumes are 14,646.662432,
14,646.760714 and 14,659.296716 mm³. The [browser test](../../ui/rabbita-moonmold/browser/tests_parametric_browser_test/geometry.mbt)
edits the third feature, applies the revision, saves and reopens
it on desktop and touch. Check the unchanged square position and
the native volume of the single shell after replay.

### Tilt a bore across knot spans

Start from the two heights above and the fixed hole. The
[new tool](../../fixtures/kernel/tilted-bore.scene.json) has an
inclined axis. A second contact solve must use the original
supports. Intersecting a fitted edge with another surface can
turn one tangency into zero or two apparent crossings.

1. **Isolate the first cut.** Form the homogeneous quadratic
   equation of the bore on each [Bernstein rectangle](../../cad/brep/section_cells.mbt).
   Join the resulting scalar blocks at their original knot values.
   Doubling the degree and sharing the endpoint row preserves the
   polynomial on each span. This allows hull tests even when a
   complete section fits inside the grid used for initial sampling.
2. **Find the three-surface events.** Restrict every overlapping pair
   of height spans to its shared XY rectangle. Use a common chart,
   then express the height gap F and wall equation G in the same
   Bernstein basis. [Subdivide the paired coefficients](../../cad/brep/trim_fields.mbt).
   Reject a cell when a separating line excludes the origin. A
   consistent determinant sign across all derivative control vectors
   proves a regular crossing is unique there. At a suspected tangency
   solve F = det(dF,dG) = 0 using second derivatives and check G
   independently. Keep only points on the original wall and the
   bounded rim. The existing line and circle substitution remains
   available for vertical walls on single polynomial spans.
3. **Close the solid.** At a short arc leaving a tangent point,
   check both quarter stations when the midpoint still appears to
   lie on the seam. Keep the same cubic breakpoint on each incident
   face and the same three-surface station on their fitted curves.
   Resolve the winding of short curved loops before assigning holes.
   If display chords cross, [refine the offending shared edge](../../cad/brep/triangulate.mbt).
   Keep the native body and its tolerances unchanged by display density.
4. **Change the design.** [Reverse the operands, move and restore the
   tool, validate the shell and reopen STEP](../../cad/scene/tilted_wbtest.mbt).
   For a change to an upstream height, retain the original binding
   rules. When the old point leaves its face, [offer an explicit
   replacement](../../cad/brep/repair.mbt) on an oriented height
   field of the same occurrence and compatible producers. Require
   one interior hit at the original XY coordinates. Reject an edge,
   a removed area or more than one candidate.

**Check the dimensions independently.** The two roofs meet on
P(t) = (5 + cos t, 4 + sin t, 5.96 + 0.015 cos t sin t). For unit
axis Z and a bore of radius 0.6, offset the axis from P by ±0.6
along the unit vector parallel to P′ × Z. At t = 0 take
Z = (0.28, 0, 0.96). Move the axis along X by 0, ±0.001, 0.1 and
0.3 mm. Repeat with knots inserted at (0.5, 4/7) on A and
(0.32, 0.46) on B. The first pair of knots meets at the contact.
Also vary the azimuth of Z, the tilt and the station t together.

In an orthonormal frame along the tool, integrate over its circular
cross section. At each disk point the heights along the axis to A
and B follow from two quadratics. Subtract the floor station from
the smaller root height for material removed from common. Integrate
the positive part of the difference between heights for material
lost from union or A minus B. Include the fixed bore separately.
For these trials the bore stays inside the overlap and each line
has one relevant root per roof. Substitute v = 0.6 sin θ, split
each chord at the projected unit circle, then use eight-point Gauss
integration along u and composite Simpson integration in θ.
Doubling 2,048 intervals changed volumes by less than 4.36 × 10⁻¹¹ mm³.

Each row covers 28 models. Run nine common operations in each
operand order, nine unions and one subtraction. The last two groups
repeat the previous vertical bore and rotated slot trials. Entries
are upper bounds on the largest observed absolute volume difference
from the independent calculation, in mm³. The last column includes
both the original STEP and the Open CASCADE rewrite.

| Trial | Native | Open CASCADE | MoonMold readback |
| --- | ---: | ---: | ---: |
| Inclined, one span | 2.47e-8 | 1.68e-7 | 2.44e-8 |
| Inclined, inserted knots | 2.47e-8 | 1.68e-7 | 2.44e-8 |
| Inclined, varied azimuth and contact station | 2.47e-8 | 1.11e-7 | 2.64e-8 |
| Vertical bore | 3.31e-8 | 1.59e-8 | 3.28e-8 |
| Rotated slot | 3.30e-8 | 1.75e-8 | 3.18e-8 |

Open CASCADE accepted and rewrote all 140 models. The 280 readbacks
contained 290 bodies with zero open, non-manifold or misoriented
edges. Inserting knots changed native volumes by at most 5.3e-10 mm³.
Restoring the axis reproduced the initial STEP bytes for all nine
inclined sequences. These are measured results for these edits.

**Repair in the workbench.** In the [two surviving faces](../../fixtures/geometry/raise.design.json)
change X3 Y2 of g1 from 11 to 11.2 mm. The third operation references
the right fragment. In **Replace pick** choose **Inspect at saved X, Y**.
The stored point was (38, 20, 10.9). The proposed point is
(38, 20, 11.07505). Cancel to leave the issue open, or inspect the
new face and confirm **Use datum**. The green ring marks the picked
point. The orange axis starts at the support datum origin, which can
lie outside the remaining face. The [browser test](../../ui/rabbita-moonmold/browser/tests_parametric_browser_test/geometry.mbt)
checks cancellation, confirmation, save and reopen in both layouts.

The height solver needs a shared chart. For a fold or incompatible
charts, [solve on both surfaces](#one-bore-touching-two-branches).
Both methods require isolated roots and can refuse unresolved intervals.

### Surface contacts

A cubic extrusion against a spline is a bounded ruled patch for
intersection. Compute its axial limits from its trims, form exact
translated cubic sections and reuse the two domains' trim events.
Retain the authored extrusion on the result. When a projected chart
folds, try tracing that chart against its neighbour. Planar splines
can use an exact plane equation on the other chart. The projection
test uses span probes. When both charts fold in projection, split
the target in the direction with greater normal variation. Keep the
tracing coordinates fixed and collect intersections with the new
isocurve alongside the original trim events. Clip to each child and
both authored domains. Rejoin the two pieces incident on an internal
seam to avoid introducing selectable edges at a numerical split.
An unresolved split at depth eight or an ambiguous join stops the
operation. The tests cover transverse sections. For independent
regular projections see [the small pocket](#closed-sections-between-independent-knot-spans).
General grazing and singular contacts, coincidence and complete
detection of isolated loops on folded supports remain open.

- A 10 × 10 pad of height `4 + xy/100` has volume 425 mm³. Split it
  with a cubic-ended prism and compare the sum of plug and remainder
  to this integral. Reverse the operands and sample the common trims.
- Cut a 270° rational sheet by a planar spline at x = −0.6. The two
  branches have z = ±0.8. Both operand orders must recover both.
- [Cross two 270° sheets](../../cad/brep/sections_wbtest.mbt) with
  unit radii and 3 mm of axial overlap. At 1.2 mm centre separation
  both orders recover x = −0.6, z = ±0.8. Shearing the second sheet
  by 0.15 mm per mm and exchanging U and V moves one branch across
  a temporary seam. Both orders retain two curves and 6 mm of total
  axial coverage. Test the implicit equations at 17 points per curve.
- With 1.2 mm of vertical separation, change the horizontal separation
  from 1.601 to 1.599 mm. Both boxes still overlap. The answer changes
  from no cuts to two cuts with four trim events. A Newton solve can
  converge in a box containing both roots. Before accepting that
  root, check that the scalar triple product of every bounded pair
  of surface directions with every curve direction has the same
  strict sign. Subdivide otherwise.
- The tessellator tests quarter points as well as chord midpoints on
  cubic extrusions and spline patches. Apply the same test when
  measuring irreducible boundary sagitta. Integrate area and volume
  using first derivatives only.

### Closed sections between independent knot spans

The [pocket scene](../../fixtures/kernel/independent-pocket.scene.json)
cuts one 10 × 10 mm curved pad with another. Both surfaces have
the term `2 + xy/100` in their height. The tool adds 0.1 mm and
lowers one control point by h. Different speeds in both parameters
prevent direct subtraction of the two nets. At h = 0.2 mm all
the old cell probes missed the loop. The tracer returned zero
edges. A valid closed section here needs two edges.

1. **Bound the possible contact.** Keep candidate target spans for
   each source cell. Use positive weight control hulls, subdivide
   both parameter spaces and share the target subdivisions between
   neighbouring cells. A separating axis removes the pair.
2. **Check the branches.** Bound the signs of the target normal
   dotted with each source tangent. A strict sign in one direction
   at every possible crossing rules out an interior closed component.
   Check the two remaining boundary curves separately for missed
   pairs of roots. For a grazing divider try two, three, five and
   seven strips per axis. These probes only choose subdivisions.
   Every accepted cell still needs the geometric checks. The common
   scalar spline path retains its contact and saddle tests.
3. **Inspect and select.** For independent charts check the same
   projected straight rim and one-to-one projection of both sheets.
   XY grids may also overlap only in part. The [section tests](../../cad/brep/independent_sections_wbtest.mbt)
   reverse the operands, tilt a rational chart by 67°, transpose
   the other chart, separate two pockets and clip to either half.
   Compare each fitted branch against both original surfaces.
4. **Change and exchange.** The [scene test](../../cad/scene/independent_pocket_wbtest.mbt)
   changes h from 0.20 to 0.19, 8/45, 0.24 and back to 0.20 mm.
   At 8/45 mm the two sheets meet at a single point. Require an
   explicit failure for the solid and the same failure for display.
   Compare the restored boundary and check each solid after STEP
   readback. Arbitrary tangencies on independent charts, overlapping
   patches and automatic rebinding of either pocket remain open.

For an independent reference put s = (u − 0.31)/0.02 and
t = (v − 0.41)/0.02 on the tool. In the central spans the retained
height is `h (0.75 − s²)(0.75 − t²) − 0.1`. Integrate its positive
part including the XY Jacobian. The integral in t is elementary.
Use 96 midpoint samples after a sine substitution in s. The area
uses the same limits and unit integrand in physical coordinates.

| h (mm) | Reference area (mm²) | Reference volume (mm³) | MoonMold volume (mm³) | Open CASCADE volume (mm³) |
| --- | --- | --- | --- | --- |
| 0.19 | 0.00620781678 | 0.00002128050256 | 0.00002128049940 | 0.00002128050563 |
| 0.20 | 0.01078918731 | 0.00006710401841 | 0.00006710401892 | 0.00006710402377 |
| 0.24 | 0.02570983243 | 0.00044441188749 | 0.00044441189690 | 0.00044441190010 |

The greatest observed projected area error was below 1e−9 mm².
Open CASCADE read one valid root in each of the three distinct STEP
files. Its adaptive volume integral differed from MoonMold by less
than 7e−12 mm³. Reopening its rewrites in MoonMold changed the
original volume by less than 2e−15 mm³. These are measurements on
these three solids. They give no global error bound.

**Where the volume check disagreed.** For the same three heights
exchange the common body in both operand orders and the union.
With A the stock, B the tool and K the pocket above, check that
common + K recovers A and union − K recovers B. The largest
MoonMold discrepancy was 3.4e−10 mm³ or less. Open CASCADE reported
one valid root for each of these nine solids. All nine rewrites
reopened here within 3.2e−13 mm³ of the original MoonMold volume.
The independent whole-body integrals of the unions, however,
exceeded MoonMold by up to 1.62e−4 mm³. That difference is larger
than the smallest pocket.

Use the uncut tool as a control. Its exact volume is
`235 − 0.04 h (1.08 − 0.16 × 0.31)(0.92 + 0.16 × 0.41)` mm³.
All three tool volumes here agree with this expression to 1e−12 mm³.
The same external integral overestimated even the uncut tool by
up to 1.83e−4 mm³. A second Open CASCADE integration through Gmsh
4.15.2 underestimated the whole unions by up to 2.33e−4 mm³.

To check the influence of sampling, intersect each original STEP
solid with boxes covering every knot rectangle, from z = −1 to 5.
Use x = 10u(1.08 − 0.08u) and y = 10v(0.92 + 0.08v) to place the
boxes. Sum the 25 fragment volumes. The maximum Gmsh difference
dropped below 4.6e−9 mm³ for the tools and 4.9e−7 mm³ for the unions.
Split each central parameter interval into four equal parts, giving
8 × 8 boxes. The three union differences fell below 8e−9 mm³.
This is evidence of sensitivity to integration on narrow spans.
Keep the unsplit reader discrepancy visible. The partition is
only a measurement procedure and introduces no model features.

### Closed solids with folded projections

The [lens scene](../../fixtures/kernel/lens.scene.json) closes each
270° unit arc with a chord, then lofts the profiles over 4 mm. The
two axes overlap for 3 mm. The chords point away from the overlap.
The [revision test](../../cad/scene/folded_wbtest.mbt) increases
centre distance d from 1.2 to 1.6 mm. Check the following for common
volume, cut and union at both distances.

1. Each result has a single closed shell. Both trim branches retain
   the two named walls. Their midpoints lie at
   `(−d/2, 2.5, ±√(1−d²/4))`. No temporary chart seam survives.
2. Reuse the unplaced producers. Compare every rebuilt boundary
   with a cold compile of the three revised forms.
3. Each blank has volume `V = 3π + 2`. The lens has volume
   `L = 3 (2 acos(d/2) − d √(1−d²/4))`. Compare the results with
   L, V−L and 2V−L. The lens shrinks from 2.683771308 to
   0.981006653 mm³. The largest observed error across all six
   volumes was below 2.7e−8 mm³.
4. Export each result separately. All six STEP files gave one valid
   Open CASCADE root apiece. Independent volumes agreed within
   2.7e−8 mm³. MoonMold reopened the originals and the six external
   AP214 rewrites with closed, consistently oriented meshes and
   volume differences below 1.3e−10 mm³.

### One bore touching two branches

Open the [editable lens](../../fixtures/geometry/fold.design.json).
The bore through the first cubic loft touches both branches of its
intersection with the second loft. Select g2 and change Move X from
−9 to −8.988 or −9.012 mm. Restore −9 mm to return to contact.
The [native scene](../../fixtures/kernel/folded-bore.scene.json)
uses two 270° rational profiles at one twelfth the linear scale.
Choose **Top** in the preview to see the hole next to the ridge.
The [browser test](../../ui/rabbita-moonmold/browser/tests_parametric_browser_test/geometry.mbt)
applies one move per layout and reopens the saved design. Desktop
and touch gave 3159.56487471 and 3160.10535265 mm³ respectively.

This is a closed-solid workflow. For comparison, the
[SolidCraft.mbt surface inventory](https://github.com/bobzhang/solidcraft.mbt/blob/927a2c7d66e1cba9c787db80b0d489b7da8a7e2b/PARITY.md#surfaces)
lists browser controls for trimming and unstitching sheets, with
limits on which pieces can be kept. The native
[open sheet workflow](#follow-an-intersection-on-two-open-sheets) now
previews each partition and [retains multiple regions](#keep-several-regions-on-the-same-sheet) per side. The inventory does
not establish how the other kernel handles this bore.

1. **Find both contacts.** Retain a separate pair of parameters for
   each sheet. Reject disjoint control hulls and bound the wall
   equation in the overlap using both tangent planes and the quadratic
   remainder. Bound the change of normals before accepting a simple
   root. At tangency solve for a stationary wall value along the
   intersection, then check both sheet positions and the original
   wall equation. The fitted curve selects the bounded interval.
2. **Keep the right material.** Subdivide before fitting when an
   endpoint tangent turns back or would need a handle longer than
   the chord. Walk rings on either side of a shared point separately.
   When an inner wire touches its outer wire, split along a planar
   isocurve only if the control nets lie on opposite sides. Carry
   the new vertices into adjacent trims and validate the solid.
3. **Revise and replay.** [Test](../../cad/scene/folded_bore_wbtest.mbt)
   a stored face pick at (−0.8, 1.6, 0.6) through ±0.001 mm edits and
   restore the original boundary exactly. Exchange the operands and
   drill after intersection as well as before it. Compare native,
   external and reopened volumes with the independent integral below.
4. **Next acceptance case.** Change the support under the selected
   point as the two branches approach each other. Reopen and inspect
   the proposed branch before confirming a replacement. A fixed
   point away from the bore only tests survival of the retained face.

**Independent check.** Loft A from y = 0 to 4. Mirror it in x and
translate by (−d, 1, 0) to get B. Write h(x) for the upper half of
the profile over the overlap. The branches meet at x = −d/2 and
z = ±h(−d/2). V denotes the volume of A and L the undrilled common.

| Profile | h(x) | V | L |
| --- | --- | --- | --- |
| Circular, closed by a chord | √(1−x²) | 3π + 2 | 3 (2 acos(d/2) − d √(1−d²/4)) |
| Cubic, t(x) = √((1+x)/1.25) | t + t³/4 | 20 (1/3 + 1/20) | 30 (q³/3 + q⁵/20), q = t(−d/2) |

The bore axis passes through (b, 2.5, 0) in direction (0, s, c),
with c = √(1−s²) and radius r = 0.15. At b = −d/2 ± r the two
contacts lie at y = 2.5 + sz/c. For these dimensions neither end
clips the removed material. For any half-height f, the removed
volume is `R(f) = (4/c) ∫ √(r²−(x−b)²) f(x) dx` from b−r to b+r.
Substitute x = b + r sin θ and split at the change of limiting
profile. Doubling Simpson subdivisions from 2048 to 4096 per piece
changed the answers by less than 7e−15 mm³. Set H to the smaller
of h(x) and h(−d−x). Compare with L−R(H) for common, V−L−R(h)+R(H)
for cut and 2V−L−R(h)+R(H) for union.

**Measured results.** For each profile exercise five operation orders
at 14 settings. Use d = 1.2 and s = 0.28 at both contacts, their
±0.001 neighbours and the centre. Include a vertical bore, reverse
the inclination to −0.36 at d = 1.3 and 1.4, and restore two settings.
The largest absolute errors in mm³ against the integral were as follows.

| Profile | Native | Open CASCADE | Both STEP readbacks | Change of common order |
| --- | ---: | ---: | ---: | ---: |
| Rational | 2.53e−8 | 4.76e−10 | 2.52e−8 | 7.07e−10 |
| Cubic | 6.65e−10 | 3.50e−10 | 7.32e−10 | 1.85e−10 |

Of 140 attempts, 126 produced one solid each. All 126 passed the
external reader and writer. Each of 252 MoonMold readbacks had one
body and zero open, non-manifold or misoriented mesh edges. All 20
restores reproduced the original STEP bytes. Four cuts produced a
non-manifold vertex and were rejected. At d = 1.4, b = −0.85,
s = −0.36 the tool also grazes the stock at (−1, 2.5, 0) mm. The
[wall check](../../cad/brep/wall_saddle.mbt) now locates this pinch in
all ten attempts, including cuts evaluated before the common. It checks
the tangent planes, retained sides and incident knot spans. Rotating
the cylinder seam by 37° preserves the diagnosis. Replaying all 140
requests preserved the STEP bytes of all 126 accepted results.

In the [editable lens](../../fixtures/geometry/fold.design.json) set
Move X on g2 to −10.2 mm. The preview names the zero-thickness point
at (−12, 30, 0) mm. Choose **Revise solid** and reopen the g2 workplane.
The draft retains −10.2 mm while the applied revision stays unchanged.
Change to −8.988 or −9.012 mm, apply, save and reopen. The rejected
attempt adds no revision.

The sheets must intersect transversely at the isolated wall events.
The spatial solver stops at depth 25 or its 12,000 candidate budget.
Coincident sheets, general singularities, and pinched wires without
a separating planar isocurve remain outside this evidence.

### Radius profiles

Native `Finish(id,edge,RadiusLaw(stations),stock)` interpolates
positive radius stations along the selected directed edge with a
natural cubic. Its control hull bounds the required stock. Sweep
rational circular arcs and share their two contact curves with the
incident planes. An isolated two-end `VariableRound` stays linear.
The direct edit `VaryRadius(start,middle,end)` fixes the stations at
0, 0.5 and 1. The same three explicit values are accepted in an AI
proposal for one selected edge.

[An example](../../fixtures/kernel/variable.scene.json) rounds a
10 mm edge of a 20 × 16 block with 1, 3 and 1 mm radii. The mean
squared radius is 381/70 mm². The predicted volume is 3188.3195286078
mm³. Native, STEP readback and a valid independent Open CASCADE root
agree within 5e-10 mm³. This case requires perpendicular planes,
straight stock and square end sections.

### Revising a rounded corner after a cut

The [SolidCraft inventory](https://github.com/bobzhang/solidcraft.mbt/blob/ca2ba91e57ea9e16237c374edf1b4f38e388f3f8/PARITY.md#L244)
describes a single size for the selected edges. Our test changes
three independent profiles while keeping the corner and its drawing
reference. The first attempt failed at the second edge because the
solver required a convex polyhedron after the first fillet.

1. **Recover the source.** Resolve consecutive round operations on
   the same sharp body. Retain the selected owners, direction and
   feature order. Check the local prism around each edge against
   the other faces. A remote bore can stay in the parent.
2. **Construct the join.** Require equal radii at the shared vertex.
   Set the radius derivative to zero there and leave a free end
   natural. Use the control hull to check clearance. Two edges share
   a mitre. Three meet a sphere with a common tangent plane along
   each arc. Place the spherical poles and seam outside the triangle.
   A constant member keeps its cylindrical support. Both ends of a
   member can belong to corners of different sizes.
3. **Revise and recover.** Run the native CAD command
   `configure fixtures/kernel/corner.configurations.json result.json`.
   The plate is 24 × 15 × 8 mm with a 4 mm bore. All end radii are
   1 mm. The vertical, transverse and long edges have midpoints of
   1.5, 1.75 and 2 mm. Each row starts from the same source.
4. **Check delivery.** Replay manual and typed assistant edits through
   the same compiler. In Chrome use the [workbench steps](../EDITABLE_DESIGN.md#finish-selected-edges)
   or run
   `MOONMOLD_CORNER_TRIAL=1 node --test tests/parametric-browser.test.mjs`.
   The test rejects a conflicting endpoint, repairs the edit and
   compares saved and reopened scenes in English and Chinese.

| Row | Change | Observed result |
| --- | --- | --- |
| base | Original | 12 faces, 2757.356577 mm³ |
| grow | Width 30 mm, bore 6 mm | 12 faces, 3348.360098 mm³ |
| broken | Long edge ends at 2 mm | Names `along` and `vertical` at the common endpoint |
| crowded | Bore 12 mm | Names `along` and `hole/barrel/1` |
| repair | Larger plate and bore, long midpoint 2.5 mm | 12 faces, 3341.338301 mm³ |
| pair | Suppress the long fillet | 10 faces, 2770.019767 mm³. The sphere detail is now missing. |
| undo | Original | Restores the original part report |

For an edge of length L and midpoint increment d in this example,
the mean squared radius is 1 + 8d/7 + 764d²/1715. Multiply by
(L − 1)(1 − π/4) for the strip loss. Subtract the three losses,
the corner loss 1 − π/6 and the cylindrical hole from the block.
The [scene tests](../../cad/scene/round_chain_wbtest.mbt) check these
values to 1e−7 mm³. A [second test](../../cad/brep/round_chain_wbtest.mbt)
rounds all twelve edges, reverses the order and rotates the stock.
It checks 33 pairs of normals along each of 24 joins per body.

Change the bore at its source, after the second fillet or after the
third. Direct diameter edits replay the rounds from their common
parent. Before this change a direct edit after the second fillet
failed with `Unresolved spline trim contact`. At eight diameters from
4.5 to 8 mm in 0.5 mm steps all three paths returned identical volumes
and reference catalogues. The largest absolute difference between
corresponding numeric boundary fields was below 9e−16. At 12 mm all
three named the long edge and bore wall and refused the overlap.

For each i from 0 to 8 set width to 24 + 0.75i, bore diameter to
4 + 0.25i and the long midpoint to 2 + i/16 mm. Export each original,
reordered and two-edge version, plus the repair row. Open CASCADE
read 28 valid single roots. The maximum volume difference was
5.94e−7 mm³ or less. All 28 rewritten STEP files reopened within
1.69e−11 mm³ of the native volumes. Vertex, edge, face and shell
counts matched. The maximum absolute component differences in
centroid and inertia were below 1.14e−13 mm and 1.49e−8 mm⁵.
For base, grow and repair,
target `along/edge/0+across/edge/0+vertical/edge/0/corner` on
`plate` in a drawing plan. Recompiling the saved plans reproduced
the PDF, SVG and DXF files byte for byte. The pair row refused the
stale detail. Views are sampled for review.

These cases use convex straight right-angle edges with square stock
ends. A two-edge mitre promises position continuity. The midpoint
is halfway between the resulting end sections in parameter space.
The clearance test can refuse a safe cut when the bounds overlap.
Intersecting strips, unequal radii at one vertex and general rolling
ball blends on curved edges remain open.

### Face-based holes and helical geometry

`Direct(tag, face, Drill(hole), stock)` uses the current planar
datum. A missing depth recomputes the next parallel exit. An explicit
blind depth must stop inside the solid. A single revolved meridian
specifies a counterbore or conical countersink, including the shank.
The construction verifies material removal against the nominal bore
and seat volumes to reject accidental breakouts or overlapping holes.

The [threaded sample](../../fixtures/kernel/thread.scene.json) has
a 4 mm minor diameter, 2 mm pitch, 0.4 mm radial depth, three turns
and a 6 mm through wall. The custom single-start profile varies as
`r + g(z) (1 + cos(theta − 2πz/pitch))`. Turn the sign of the phase
for a left-hand thread. Half-depth amplitude g ramps over one pitch
at each end using a cubic smoothstep. Use exact rational quarter
circles for the angular terms and cubic Hermite spans for the axial
coefficients, at least 16 per turn. Keep 2–24 turns. Display sampling
propagates independent counts for opposite edges of a tensor face.
The smoother profile has no ISO designation or manufacturing approval.

For this example the volume integral of the ideal bore uses
`π (r² + 2rg + 1.5g²)` along its axis. The two handed variants
match that integral within 0.001 mm³. Test quarter-turn phase
independently. The fitted solid reads back at 1833.8916555528 mm³ in
MoonMold and 1833.8916556217 mm³ in one valid Open CASCADE root.
The trim check measures the shared curves on the fitted supports.
It does not certify dimensional tolerances against a standard tap.

## v34 spatial sketches and batch compilation

1. Release selected X, Y and Z coordinates in a spatial sketch. Solve
   lengths, directed axis offsets, unsigned interior angles, coincidences,
   midpoints and incidence on moving lines and planes. The 2D and 3D
   solvers share differentiation, rank reporting and line search. Keep
   construction points out of the ordered rail. Choose chord-length C1
   interpolation or a clamped weighted spline with an explicit degree,
   pole ids, knots and weights. Keep authored seeds after a failure.
2. Lower `SpatialSweep(plan, stations, sections, x, twist, tolerance)`
   to the existing spine construction. Use the solved curve in the
   compiler key. Preserve the sketch itself on the source occurrence.
3. Run the native CLI with
   `configure fixtures/kernel/elbow.configurations.json result.json`.
   The [elbow](../../fixtures/kernel/elbow.configurations.json) changes
   two 1-based path constraints together. The
   [handle](../../fixtures/kernel/handle.configurations.json) changes
   stock and radius stations or suppresses a finish. Every row addresses
   a named producer in one engineering occurrence. A row starts from
   the original v3 source. Reuse evaluated geometry from the last
   successful generation only. Reject duplicate field assignments,
   incompatible settings and unresolved names. A failed row emits an
   error without a scene. A successful row has an editable scene,
   bounds, mass properties, topology counts and compiler statistics.
4. Compare independent estimates. A 1 mm radius section carried around
   a quarter circle of radius R encloses π²R/2 mm³. Fit at 0.001 mm.
   Check cold, warm, restored and STEP geometry. Each exported row
   below reopened in Open CASCADE as a single valid root.

| R mm | Integral mm³ | MoonMold mm³ | Open CASCADE mm³ |
| ---: | ---: | ---: | ---: |
| 10 | 49.3480220054 | 49.3477110308 | 49.3477110308 |
| 15 | 74.0220330082 | 74.0215665462 | 74.0215665462 |
| 20 | 98.6960440109 | 98.6954220616 | 98.6954220616 |

The handle volumes are 3188.319529, 4794.129107 and 3200 mm³.
The last value verifies that suppressing the finish restores the
original width. Separate tests change an occurrence and reject a bad
height before requesting the last valid dimensions again. The warm
compiler executes zero analytic instructions on that repeat.

Two additional tables exercise changes to freeform producers.

- On the cropped sheet vary signed thickness from 0.1 to 2 mm in
  steps of 0.1, alternating signs starting negative. Insert zero,
  then repeat the twenty values in reverse order. The invalid row
  reports `patch/seat`. All forty valid rows have six faces, twelve
  edges and eight vertices. Compare volume, area, centroid and three
  principal moments against a 1 × 3.6 rectangular section with the
  requested thickness. Opposite traversal yields identical part data.
- On the sleeve change the handle twist and hollow thickness together.
  The pairs (25°, 1.5), (−10°, 1.2) and (30°, 1.8) give volumes
  11503.2709161, 9340.8790242 and 13597.0946648 mm³, each with
  sixteen faces. Insert zero thickness after the second pair and
  repeat that pair. The failed row names `grip/hollow`. Repeating
  the previous row uses zero analytic instructions. Returning to
  the original dimensions after the third pair restores the same
  properties and limits.

These native tables exercise individual parts. In the
[workbench trial](#edit-guides-and-configurations-in-the-workbench)
one override on the plate changes two linked rails and a second part.
The spatial rail still needs a workbench editor. The solver reports
local degrees of freedom at the selected seed. It does not enumerate
all solution branches.

### Review a whole size table

1. **Expose numeric inputs.** Use the [same typed traversal](../../cad/scene/size_grid.mbt)
   for display and replacement. Preserve producer names, paths, rule
   numbers, radius stations, operation types and guide links. Cell
   positions expire with the form revision.
2. **Review failures.** Reuse the batch compiler. The
   [corner table](../../fixtures/kernel/corner.configurations.json)
   shows two independent errors beside five valid sizes. Selecting
   a failure removes the preview and both geometry downloads. The
   [workbench tests](../../cmd/workbench/sizes_wbtest.mbt) repair the
   corner radii and hole diameter together. Rebuild, undo, redo and
   reopen the saved table. All seven rows must succeed after repair.
3. **Edit related sizes together.** In the [linked grip](../../fixtures/kernel/linked-handle.configurations.json)
   change the failed and tall rows to 95 mm with one fill. Verify
   three unaffected inputs, the original source, its two guide links
   and the 85 mm row. The two revised rows must give identical parts.
   Repeat with both path constraints of two elbow sizes set to 12.
4. **Verify delivery.** The packaged workbench returned 404 for the
   failed size's PNG, scene and STEP. The revised assembly download
   retained two guide links. STEP readback gave 54,980.066312 mm³
   for the grip and 7,600 mm³ for the plate. Both parts had zero
   boundary edges, nonmanifold edges and orientation errors.

This covers the multi-row repair case. A fill writes the checked
values once. [Structural edits](#edit-the-radius-stations) can change
the station count separately. Persistent formulas remain open. The
[native walkthrough](NATIVE_WORKBENCH.md#edit-a-size-table) uses
the current zero-script workbench.

### Author a size in the native table

The [workbench](NATIVE_WORKBENCH.md#duplicate-a-size-and-change-its-dependencies)
now covers the three edits that previously required rewriting a table.

1. **Discover choices from the model.** Walk the original named
   producers with the configuration traversal. Use the already compiled
   baseline to find unambiguous edges and start vertices. Persist the
   owner references. The temporary option numbers expire with the page.
2. **Change one size.** Apply pending cell changes and the structural
   change in one undoable revision. In the corner example repair the
   two failures and duplicate the base as `spare`. All eight sizes
   build. Add the three radii of `along` and raise only the centre to
   2.5 mm. Reset this override, suppress the feature and restore it.
   The revised, suppressed and restored bodies have 12, 10 and 12
   faces. The restored table matches the copy before adding the radii.
3. **Change all sizes.** Remove both handle bindings and save the plain
   v1 table. Rebuild both links from the bottom of the plate. The
   v2 document and results match after JSON parsing. Starting the
   second rail at the top instead rejected the change. Even the
   pending 95 mm trial height was absent from the next download.
4. **Prove independence.** Change trial and tall to 95 mm. Copy trial
   to revB and change only revB to 105 mm. The plate volumes are
   7,600, 7,600 and 8,400 mm³. The last grip measures 60,741.607512 mm³.
   Undo, redo, reopen the download, unlink and restore guide 7. Both
   downloads match the saved table and report byte for byte. The
   [tests](../../cmd/workbench/sizes_wbtest.mbt) also exercise duplicate
   IDs, invalid directions and rebuilding a failed row.

### Edit the radius stations

Can a designer move the transition along a freeform intersection,
compare alternatives and keep editing the chosen part? The old
[cut crown](../../fixtures/kernel/radius-stations.configurations.json)
replay on 6f8b42b built only the original. Both four-point variants
reported `Wrong setting for soft`. The rolling solver already accepted
the stations. A direct edit and a size override disagreed on how to
represent them.

1. **Preserve the directed edge.** Keep the direct triple at 0, 0.5
   and 1. For other positions use the existing `Finish` with
   `RadiusLaw`. Keep the producer, stock, supports, seams and witness.
   Resolve the edge within the part just as the direct edit does.
   Both interactive input and structured configuration input use
   the existing ordered `RadiusProfile` for a size. The three-value
   proposal remains valid.
2. **Edit one profile.** Apply pending numeric values at the submitted
   revision before [inserting, moving or removing](../../cad/scene/radius_stations.mbt)
   an interior point. Require an explicit position and radius for
   insertion. Keep the two endpoint positions fixed. Refuse a move
   across a neighbour before changing the revision. A geometry
   failure in a size leaves its override editable without issuing a
   body. A rejected round in a standalone scene preserves the prior
   applied scene. See the [workbench steps](NATIVE_WORKBENCH.md#place-radius-stations-along-an-edge).
3. **Check the surface.** On the independent parabolic ridge use five
   radii at 0, 0.31, 0.5, 0.78 and 1. Solve for the ball centre from
   the two parabola normals. Check the [sphere and normals](../../cad/scene/canal_wbtest.mbt)
   at five transverse positions for each driver station and at 35
   uniform positions, before and after STEP. On the separate straight
   [handle](../../fixtures/kernel/handle.configurations.json), insert
   one point on the natural cubic at each twentieth except the
   endpoints and midpoint. For x = 2 min(t, 1 − t), use R = 1 + 3x − x³.
   All 18 volumes stayed within 4 × 10⁻¹² mm³ of
   3200 − 10(1 − π/4)381/70. A spatial round uses a quintic with zero
   slope and curvature at each sample. Inserting an interpolated value
   there can change the shape. The chart shows the authored values.
4. **Check replay and exchange.** Keep the original 0.12, 0.25 and
   0.16 mm radii. The table and the direct workbench produced
   identical editable scene bytes and STEP bytes for early, moved
   and five. Undo, redo and deletion restored the expected files.
   [Repair](../../cmd/workbench/radius_stations_wbtest.mbt) a four-point
   round onto a loop after equalizing its ends. Reject a subsequent
   seam jump. The four pre-existing tables retained their reports
   byte for byte, including the three rejected rows out of 17.

| Crown | Additional (t, R in mm) | Native mm³ | Adaptive STEP mm³ |
| --- | --- | ---: | ---: |
| Original | none | 90.829817789671 | 90.829817785455 |
| Early | (0.25, 0.18) | 90.829818299046 | 90.829818294642 |
| Late | (0.75, 0.18) | 90.829819430434 | 90.829819426634 |
| Moved | (0.30, 0.19) | 90.829818476035 | 90.829818472410 |
| Five | (0.30, 0.19) and (0.75, 0.18) | 90.829820116798 | 90.829820113588 |

Open CASCADE 7.9.3 validated one solid, eight faces and 36 edge uses
with parameter curves per file. The largest sampled edge discrepancy
was below 7.34 × 10⁻⁸ mm. Use adaptive integration at 10⁻¹². Fixed
quadrature gave 90.817107 mm³ for early and obscured the difference.
The [package check](../../scripts/verify_native.mbtx) reopens both
four-point versions and compares against the independent integrals.

**Limits.** t follows the existing [rolling coordinate](#vary-the-ball-radius).
It need not be the final rail's arc length. This edit keeps the same
path topology. Branches, multiple cap seams and global clearance
still need separate solutions. The interactive scene editor targets
rolling intersections. Straight-edge laws can be edited in the
configuration table.

## v35 exchange record

### Keep the angle at a rounded corner

1. **Reproduce the mismatch.** Export the three states of
   [the spare size](#author-a-size-in-the-native-table). Native
   reimport produced the expected volume. Open CASCADE 7.9.3 strict
   validation failed on all three. Comparing a point on a circle at
   the same parameter as its image on each incident surface exposed
   a maximum gap of 4.752 × 10⁻⁶ mm with an edge tolerance of 10⁻⁷ mm.
2. **Preserve the 3D curve.** A straight path in the UV chart of a
   rational quarter circle reaches the correct endpoints and midpoint.
   Between them its speed differs from the angular speed of the circle.
   [Project the arc](../../cad/scene/step_pcurve.mbt) onto the verified
   isoparametric curve. Fit cubic UV pieces at the angular stations
   and check the lifted points. On the neighbouring sphere unwrap
   longitude and use latitude. Keep the analytic circle and sphere.
   The [test](../../cad/scene/round_chain_wbtest.mbt) checks 513
   positions on each strip end in both directions and three cap arcs.
3. **Check independent downloads.** Read the files saved from the
   packaged workbench. The edited, suppressed and restored parts
   each gave one valid solid. The largest measured gap dropped to
   1.052 × 10⁻⁹ mm. The separate grip and plate gave two valid solids.
   Both readers saw the same face counts. Undo and redo recovered the
   two configuration files byte for byte.
4. **Vary all three inputs.** Start with the base row of
   [the corner table](../../fixtures/kernel/corner.configurations.json).
   Use widths 20, 24 and 31 mm, common end radii R of 0.4, 1 and
   1.6 mm and centre radii of 1.25R, 1.5R and 2R along the width.
   Use 1.75R across the depth and 1.5R vertically. Compare to the
   integral below. With centre radius R(1 + d), a strip of length L
   removes
   (1 − π/4)(L − R)R²(1 + 8d/7 + 764d²/1715).
   Subtract the three strips, (1 − π/6)R³ and the bore volume 32π
   from the initial 120W mm³.

All 27 STEP solids passed the independent validity check. At 4,097
stations per oriented edge the largest measured gap was
1.080 × 10⁻⁹ mm. Native readback and external Gauss–Kronrod volume
differed from the formula by at most 1.1 × 10⁻¹¹ and 2.6 × 10⁻¹⁰
mm³ respectively. These are measurements for this family. The fit
does not establish a general bound for off-axis conics or seams
through a spherical pole.

### Reopening a dense insert

The [split interval](#following-a-trim-through-a-split) test exposed
two size checks. One Open CASCADE rewrite at 4,794,719 bytes decoded
to a 4,485,949 character scene. Of those, the canonical imported face
arrays account for 4,485,625. A 4,000,000 character cap on the entire
scene stopped the CLI. After native readback worked, the workbench
still rejected its request at 4,100,000 bytes.

Keep 4,000,000 characters for the ordinary scene. Only a typed v3
`Imported` face array can use the additional space, with 20,000,000
characters maximum for the complete document. Charge placement and
edit commands as ordinary data. The native review endpoint uses the
same 20,100,000 byte request envelope as preview. The native contract
checks the decoded scene. Existing triangle and review-output limits
still apply.

Re-exporting the dense scene retained 80.8923794326 mm³. An ordinary
scene and an imported scene each rejected one excess character outside
the allowance. A 20,000,001 character document and a dense document
with an invalid material ID also failed without creating an output
directory. Pass the externally rewritten G1 to G2 insert via
`MOONMOLD_DENSE_STEP` to the parametric browser test. It compares the
saved source to the complete STEP text, reopens the design and checks
the resulting volume.

### Rational trims

Read open, clamped STEP B-splines, including complex instances with
positive rational weights. Preserve the homogeneous curve and directed
trim interval. Restrict a span by evaluating the blossom at its two
limits. Reversal changes the order of spans and poles. Use the same
knot breaks for support samples and quadrature. Convert homogeneous
Bernstein coefficients to polynomials for stationary points and
intersections with implicit surfaces. Existing cubic intersection
traces retain their established representation.

For a rational edge incident on a plane, the local coordinates of
the control points give an exact parameter-space curve. Write it on
the same STEP support as the face. Check the lifted p-curve against
samples on the 3D edge when reopening. A changed planar p-curve must
fail the test. The analytical test covers an interior tangency, two
crossings on a reversed subinterval, unequal knot intervals and a
nonuniform rational cylinder. Its radius is 5 mm and height 6 mm.
The expected volume is 150π mm³. MoonMold measures 471.2388980341.
Open CASCADE reopens one valid root at 471.2388980385.

### Shared parts

1. Run the native CLI with
   `import-step fixtures/geometry/plate-pair.stp plates`. The normal
   occurrence scene stays editable. For a placed assembly the same
   import adds `plates/assembly.json`, a product tree with local parts,
   named child slots and relative rigid frames in mm.
2. Edit the definition once or change a slot frame. Call
   `@scene.assembly_scene` to expand a tree or run
   `exchange-assembly plates/assembly.json revision` to retain the tree
   alongside the expanded scene and STEP output. Resolve every
   definition before export. Refuse cycles and unreachable products.
3. The Open CASCADE pair has two positions 14 mm apart. Re-export one
   local plate definition and two assembly relationships. Independent
   readback yielded one valid root at 13796.8142105108 mm³, agreeing
   with twice the 6 mm plate volume less the two 8 mm bores. A second
   test places a two-pin subassembly twice, rotating one parent by 90°.
   A shared height edit changes all four volumes from 48 to 64 mm³.

### Independent STEP rewrite

Run `exchange` on each [kernel scene](../../fixtures/kernel) ending in
`.scene.json`. Read back each STEP locally. Separately, transfer its
roots with Open CASCADE 7.4, check the shape with BRepCheck, integrate
volume with BRepGProp and write it again with STEPControl in AsIs
mode. Use `import-step` on the resulting AP214 files. Compare object
counts and volumes summed per scene.

All 20 scenes (25 objects) produced a valid root and reopened with
the original object count. Maximum absolute volume differences
against the source, in mm³, were as follows.

| Reader and input | Maximum difference | Scene |
| --- | ---: | --- |
| MoonMold, original STEP | 1.86e-9 | mixed-curved |
| Open CASCADE, original STEP | 1.80e-5 | crown-open |
| MoonMold, independently rewritten STEP | 2.46e-9 | grip |

The first rewrite exposed four failures in folds, grip, overpass
and workshop. A bounded conic can refer to part of a closed p-curve
on a plane. When each active endpoint already has full span
multiplicity, the knot outside each end has no influence on the
active interval. Clamp those two knots, normalize the interval,
check seam closure and retain the lifted-edge check. The
[regression](../../cad/scene/closed_pcurve_wbtest.mbt) also rejects
a broken seam. A closed 3D edge still requires separate handling.
This experiment varies the writer on known shapes. It does not
measure success on unrelated designs.

### Third-party AP203 inputs

Use the [STEP Tools AP203 samples](https://downloads.steptools.com/docs/stpfiles/ap203/index.html).
Import the original files without changing their headers. Run
`exchange` on each resulting `model.scene.json`. Transfer both the
original and the regenerated STEP through Open CASCADE 7.4.

| Input | Objects | MoonMold volume mm³ | Open CASCADE input mm³ | Open CASCADE output mm³ |
| --- | ---: | ---: | ---: | ---: |
| [block.stp](https://downloads.steptools.com/docs/stpfiles/ap203/block.stp) | 1 | 60 | 60 | 60 |
| [4pinplug.stp](https://downloads.steptools.com/docs/stpfiles/ap203/4pinplug.stp) | 7 | 1.01121918128 | 1.01121918132 | 1.01121918128 |
| [boeing_part_simple.stp](https://downloads.steptools.com/docs/stpfiles/ap203/boeing_part_simple.stp) | 1 | 251.34897806121 | 251.34897806122 | 251.34897806122 |

All six reads passed the independent validity check. For the plug,
the original has seven transfer roots. The regenerated scene groups
the seven objects under one root. These tests check geometry and
object counts. They do not require identical product trees.

- Follow the declared plane-angle conversion to radians independently
  of length. Verify the cone slope using a synthetic 45° half angle.
  For an `INTERSECTION_CURVE` resolve its space curve and check the
  bounded edge against its vertices and incident faces.
- A full cylinder or cone can have two separate circular bounds.
  If a full circle has no adjacent edge constraining its start,
  choose a common meridian for both uses. Preserve explicit seam
  vertices. Pair opposing semicircles in radial coordinates and sew
  the two charts along generators. Do not send the disconnected rims
  to a planar hole triangulator.

### Move one occurrence of a closed spline part

Start with a new Open CASCADE 7.9.3 model. No MoonMold exports
enter the input. Before this change the analytic cylinder reopened
but the same solid converted by `BRepBuilderAPI_NurbsConvert`
stopped at the open-tensor requirement. Both passed the external
solid check. Keep the rational representation throughout.

1. **Read the active interval.** The [AP214 part](../../fixtures/kernel/occt-periodic.step)
   uses a quadratic rim with seven weighted poles and multiplicities
   (1, 2, 2, 2, 2, 1). Exclude one exterior knot at each end only
   when the active endpoints already have full degree multiplicity.
   Apply the same active interval to the UV coordinates. Check
   the closed edge endpoints and coincidence of the two seam rows
   including their relative weights.
2. **Sew complete charts.** Check the original p-curves on both sides
   of the seam. Split each rim at half its original parameter range
   for both uses. Check all six directed boundary pieces against the
   two half surfaces before inserting their shared isocurve. Retain
   the source face number and distinguish the two resulting patches.
   [Regression tests](../../cad/scene/step_rational_wbtest.mbt) include
   a transposed surface, a damaged seam row, a broken spatial rim
   and separate errors on each seam p-curve.
3. **Edit an occurrence.** Import the [two-instance file](../../fixtures/kernel/occt-periodic-pair.step)
   with `import-step`. Both slots must point at one definition.
   Preserve `assembly.json`. Change the second slot's translation
   from (65, 14, −4) to (74, 14, −4) mm, retaining its quarter turn
   about Z. Run `exchange-assembly`, then import the new STEP. The
   [native verifier](../../scripts/verify_native.mbtx) checks that
   the first centroid remains (23, −17.7, 15.6) mm while the second
   moves from (82.7, 37, 11.6) to (91.7, 37, 11.6) mm. Both volumes
   must stay at 931π mm³ and the definition must remain shared.
4. **Check a second transfer.** Construct a cylinder with radius
   7 mm and height 19 mm at (23, −12, 8) mm along (0, −0.6, 0.8).
   Repeat with a frustum of end radii 7 and 4 mm and with the
   cylinder scaled by 1.5 along world X. Check analytically against
   589π and 1396.5π mm³ respectively. The external reader validated
   the source, MoonMold export and external rewrite of the analytic
   cylinder, three spline parts and the shared pair. The largest
   sampled edge-to-face distance after export was below 5.43 × 10⁻⁸ mm.
   Native volumes after rewrite agreed with the formulas within
   10⁻⁸ mm³. External Gauss–Kronrod integration differed from the
   formulas by up to 1.53 × 10⁻⁶ mm³ for the two-part assembly.
   Fixed quadrature gave 5860.79 instead of 5849.65 mm³ on that file.
   The spline wall produces two faces. STEP entity numbers can change
   on rewrite.

**Change the input schema.** Write the same new frustum, ellipse
and assembly with the Open CASCADE AP203 and AP242DIS settings.
Check the file headers for CONFIG_CONTROL_DESIGN and
AP242_MANAGED_MODEL_BASED_3D_ENGINEERING_MIM_LF. All six native
property records agreed with the AP214 inputs. The repeated part
had a different representation number in AP203. Edit its second
placement by the same 9 mm, export the tree, rewrite externally
and import again. Both results kept two references to one part,
the same transforms and the same mass properties as the edited
AP214 case. This compares three input schemas from one authoring
kernel. The native output uses the existing writer.

This covers complete singly closed walls with an explicit seam,
two full rims and compatible parameterizations. It does not recover
arbitrary trims across that seam or a second periodic direction.

#### Draw the same assembly after the edit

Keep the plane 0.6x + 0.8z = 58.9 mm fixed. It misses the first
part and crosses the second 9.5 mm from its base before the move,
4.1 mm afterwards. The first cut used to fail with an open interior
section. A tiny residual along a subdivision line could leave a gap
even though the section has a closed-form solution.

1. Check for a complete tensor patch linear in one direction. All
   poles of each end rail must lie strictly on one side of the plane,
   with the two rails on opposite sides. Positive weights then give
   exactly one crossing along every straight generator.
2. Compute a candidate parameter from the first pair of weighted
   signed distances. Check every pole of its isocurve against the
   plane within 10⁻¹⁰ mm. Retain the rational curve and the existing
   section orientation checks. A partial trim or varying parameter
   goes through the general section path.
3. Cut the cylinder through the middle and 0.01 mm to either side.
   Repeat with transposed parameters and after STEP export and
   reimport. Require one loop of two rational edges with area 49π mm².
   In the assembly, require just the second instance in the cut list.

The packaged run generated 22 pages across six drawing sets with
boundary sections and boundary visibility. Both assembly drawings
kept quantity two and a section area of 153.938040 mm². The three
single spline solids were cut perpendicular to their axes at mid-height
using the plane −0.6y + 0.8z = 23.1 mm. The cylinder, frustum and
ellipse measured 49π, 30.25π and 73.5π mm² within 10⁻⁸ mm². An
analytic cylinder supplied the sixth comparison. Each plan embeds
the scene used to draw it. Regenerate from the changed tree when
editing an occurrence.

For each of the three rational parts, repeat at heights 0.01,
1.1875, 2.375, 4.75, 7.125, 9.49, 9.499999, 9.5, 9.500001, 9.51,
11.875, 14.25, 16.625, 17.8125 and 18.99 mm. Add the height to
13.6 mm to obtain the plane offset. Compare the frustum against
π(7 − 3h/19)². All 45 loops kept the two rational edges from
`step/17/0` and `step/17/1`. The largest absolute area difference
was below 3.93 × 10⁻¹¹ mm².

### Remaining exchange limits

Plane p-curves and imported cubic fits have sampled checks. The
[spline chart path](#recovering-a-curved-trim-on-a-coupled-surface)
also checks rational lifts. Analytic p-curves, general periodic splines
and alternative STEP placement encodings need separate coverage.
Geometry and placement survive the product-tree path. Material
catalogues, display styling and arbitrary product metadata are outside
that contract. Imported solids have the existing direct face operations.
The coverage above leaves repair of inconsistent geometry and a larger
external AP203/214/242 corpus open.

## v36 workshop and motion record

### Connected stock

The native [folds scene](../../fixtures/kernel/folds.scene.json) includes
a channel, two rails and a gusset. Run `exchange` to generate the STEP
model, flat pattern, grouped stock and hole stations together.

1. `FoldedSheet(run, flat)` carries a local frame along straight legs.
   Each signed angle turns the tangent and swaps the two radii as
   necessary. Specify inner radius and K factor per bend. Allow open
   180° returns. For the flat pattern use the angle in radians times
   inner radius plus K times thickness, with the sum in parentheses.
   Transform each hole or rectangular edge relief from its own leg.
   Verify total material volume after cuts. A self-intersecting profile,
   a cut into an adjacent flange or overlapping reliefs fail the build.
2. `ArcMember` uses an annular sector with a rectangular solid or hollow
   cross-section. Trim the ends by centreline distances and group equal
   sections by material, radius and cut length. `JointPlate` places holes
   on a right triangular gusset and checks its three edges.
3. The two opposing bends develop to 96.13716694 mm at thickness 2 mm.
   The holes and relief remove 17π + 8 mm² from the blank. With K = 0.5
   the folded and flat volumes agree at 3722.6725274242 mm³. Other K
   factors change the developed length, leaving folded radii unchanged.
   Each rail measures 95.71975512 mm along its centreline. Independent
   Open CASCADE readback gave valid roots for the full model at
   8612.0880319391 mm³ and the flat at 3722.6725274241 mm³.

### Travel checks

Run `motion fixtures/kernel/slider.travel.json slider.json` with the
native CLI. The [travel plan](../../fixtures/kernel/slider.travel.json)
names engineering occurrences, ordered slides and spins in world space,
marker seeds and clearance pairs. Each drive maps one common travel
input to distance or degrees. Compose transformations in list order.
A spin's speed bound accounts for displacement from preceding drives.
Identical drive sequences preserve relative distance. Each pair uses
the adaptive interval checker independently of the displayed markers.

The three marker positions are 0, 6 and 12 mm. All miss a 0.2 mm stop
at 5 mm. At a net ratio of 0.5 the first contact is at input 9.6.
The interval check witnesses contact at 9.6002197265625. Inspect
unresolved intervals even when another pair has a contact. A failed
clearance query cannot establish separation.

The current sheet family has parallel bend axes and straight-leg edge
reliefs. It excludes closed hems and intersecting flange corners. Arc
ends are radial. Motion is prescribed with a shared input. Dynamic
contact response and multi-input linkage solving remain open. All
reports and patterns are derived review evidence.

## v37 drawing record

For a configured assembly, [export the applied size](../EDITABLE_DESIGN.md#hand-off-a-drawing-for-the-active-size)
and compare the [J and K revisions](#edit-guides-and-configurations-in-the-workbench).
The workbench and the CLI share a native compiler for the plan and sheets.

Run the native CLI with
`drawings fixtures/kernel/workshop.drawings.json review`. The
[plan](../../fixtures/kernel/workshop.drawings.json) includes the source
scene, number, revision, section fraction and an optional detail pick
per part. Reference names and document identifiers use the existing
native identifier alphabet. The plan and a machine-readable manifest
travel with the output.

1. **Projection and visibility.** Project shared edge samples and
   view-dependent silhouettes. A spatial tree rejects irrelevant
   triangles. For each remaining triangle intersect the projected
   segment with its three half-planes and the interval strictly behind
   the triangle. Merge occluded intervals before stroking hidden and
   visible segments. Test a line whose middle is hidden with both
   endpoints visible.
2. **Associativity.** Derive the Y cutting plane from each occurrence's
   current bounds. Use half-open cuts and alternating diagonal hatch
   crossings to leave holes empty. Fit the section separately. A
   named reference locates the plan detail. Otherwise prefer a small
   circular feature or the nearest visible outline. A stale pick
   rejects the revision. Resolve existing named dimensions against
   the rebuilt analytic body. Keep dimensions independent of tessellation.
3. **Delivery.** Group by authored local geometry and material, ignoring
   outer rigid placements. Generate the assembly isometric, BOM, plan,
   front, section, 3x detail, overall dimensions, named measurement
   tables and title blocks in one A3 vector layout. Serialize the
   pages as one PDF, one SVG and one paper-space drawing in DXF
   millimetres per page. The DXF uses model-space entities at the sheet
   scale. Keep STEP or the native scene for part geometry.

### Checks

- Regenerating the handle configurations changes the width from 20
  to 30 and back to 20 mm. The volume table follows the three values
  in v34. A separate two-occurrence test edits a bore from 4 to
  6 mm and checks the updated reading, quantity and stale pick.
- The workshop plan produces seven pages. The additional four-part
  folds model produces five pages with two identical rails in one
  stock row. Render the PDFs using Poppler. Check the two documents
  with qpdf, parse all twelve SVGs with xmllint and read each DXF with
  ezdxf. The final files required no DXF audit fixes.

### Path loft revision across the pipeline

Use the two native scenes saved by the [path loft walkthrough](#carry-the-profiles-around-a-spline).
Set object `profile-1`, detail face `g1/wall/0`, section fraction 0.5
and drawing number `MM-PATH`. Move the middle station from 50% to
45% for revision B. Run `history` and regenerate both drawing plans.
History identifies 17 preserved and nine modified entities. All
six named faces still resolve, including the changed detail wall.
Each section cuts at y = 22.216117289 mm. Both material lists show
one part. The volume shifts from 141471.270309541 to
140850.190949973 mm³, matching the independent scene builds.
The two PDFs each have two pages. Both passed qpdf and rendered
with Poppler. All four SVGs parsed and ezdxf reported no errors or
fixes on any of the four DXFs. These are sampled review views.

### A detail near the edge of a curved part

Use the [two slanted crowns](#recovering-a-curved-trim-on-a-coupled-surface)
for revisions A and B. Set the drawing number to `MM-CROWN`, the section
fraction to 0.5 and the detail on `clip` to face `crown/wall0` in occurrence
`part`. The upper and lower surfaces have different parameter bounds.
History reports six modified faces and twenty preserved edges and
vertices. The detail resolves on each revision.

| Revision | Change from A | Section Y (mm) | BOM unit volume (mm³) | Maximum Z (mm) |
| --- | --- | ---: | ---: | ---: |
| A | Original | 3.771639 | 31.311420 | 3.007239 |
| B | Change margins | 3.771639 | 31.311420 | 3.007239 |
| C | Move the curved edge | 3.931199 | 29.148142 | 3.007239 |
| D | Displace both skins | 3.771639 | 31.311420 | 3.011968 |

C and D use the two negative controls from the same crown group.
For C replace the first trim with a quadratic whose middle pole is
(0.47,0.19) in the full chart with weight 0.95. For D add 32 times
the product of the four signed edge equations to the homogeneous Z
coordinate of each skin. Use the unnormalised 2D cross product
`(end − start) × (point − start)` for each edge equation.
An authored revision can still reference the wall by name. Substituting
either revised solid as an unchanged STEP copy of A fails.

On the original plan the 3× detail crossed the width caption. The
68 mm detail occupies a half-width of 34/3 mm on the plan. Allow this
distance plus 3 mm for the dimension line. All four drawing manifests
remained byte-identical after moving the annotations. The four two-page
PDFs passed qpdf and rendered with Poppler. All eight SVGs parsed and
ezdxf reported no errors on the eight DXFs.

### A drawing after a single opening is restored

Use the [refitted panel](#recovering-independently-fitted-edges)
with radius 10 mm, height 8 mm, 180° turn and −1.5 mm thickness.
Pick `panel/loop/slot/0` on `clip` for the detail. Cut at half the
Y range. Restore only `round` after matching the rewritten STEP copy.

| Revision | Openings | Faces | BOM quantity | Unit volume mm³ |
| --- | --- | ---: | ---: | ---: |
| A | round, slot | 14 | 1 | 201.1058685 |
| B | slot | 10 | 1 | 211.6313731 |

The front view loses the round opening. The slot, its detail and
the section at Y = 5.615922565 mm remain. Setting the detail to
`panel/loop/round/0` in B reports a deleted reference and creates no
package. Both two-page PDFs passed qpdf and rendered with Poppler.
All four SVGs parsed and the four DXFs passed ezdxf audit.

### A second size change and a deleted detail

Reopen the preceding drawing plan at each step of the
[panel replay](#changing-both-surface-coordinates). Keep the reference
on the drain as the plate grows. For D return to the two-hole panel
at the same thickness and restore the other opening instead. For E
close both. Check the detail before replacing it.

| Revision | Thickness mm | Open | Detail wall | Unit volume mm³ |
| --- | ---: | --- | --- | ---: |
| A | 0.90 | Both | Drain | 65.17344448 |
| B | 1.50 | Drain | Drain | 113.184 |
| C | 2.10 | Drain | Drain | 158.4576 |
| D | 2.10 | Vent | Vent | 161.61377045 |
| E | 2.10 | Neither | None | 168 |

The section at Y = 4 mm shows three strips of material in A, two
in B through D and one in E. The old detail failed before publication
in D and E. Rebind to `panel/loop/vent/0` in D and remove the detail
in E. After a second build from the saved plan, all five manifests
and PDFs and all ten SVG and DXF pairs matched the first build byte
for byte. qpdf checked the PDFs, Poppler rendered them, xmllint
parsed the SVGs and ezdxf 1.4.2 reported no errors.

### Repair a missing drawing detail

Keep the reference until a designer decides what should replace it.
The [workbench exercise](NATIVE_WORKBENCH.md#repair-a-drawing-detail)
starts with revision D above and the drain reference from C.

1. **Detect.** Open the [broken plan](../../fixtures/kernel/missing-detail.drawings.json).
   Resolve occurrences and named geometry against the rebuilt bodies.
   Keep the failed owner visible. A new CLI build must fail before
   creating a directory. The workbench must have no set to download.
2. **Repair.** Pick the vent wall in the current revision. Store the
   producer name when unique and preserve a witness when it is needed
   to distinguish fragments. Preview the cut and detail before applying D.
3. **Revise.** Load the filled scene from E. Both walls have gone.
   Explicitly clear the target with automatic framing. Check the ZIP
   while previewing E, after applying E and after undoing the change.
   Keep the applied source and the delivered sheets together.
4. **Replay.** Unpack each set, rebuild from its saved plan with
   `moonmold-native-cad drawings` and compare every file. Repeat with
   a linked assembly to catch accidental flattening of the guides.

In the packaged workbench the initial download returned 404. D stayed
available during the E preview. Both revisions matched the earlier
manifests, PDFs and both pairs of SVG and DXF sheets byte for byte.
The [linked handle](../../fixtures/kernel/linked-handle.configurations.json)
kept both links. Changing the height from 100 to 95 mm reduced the
plate from 8,000 to 7,600 mm³. Changing the section fraction from
0.5 to 0.35 moved the grip cut from 0 to −2.4 mm and the plate cut
from −9 to −9.3 mm. Both three-page sets matched their CLI rebuilds.
The [workbench tests](../../cmd/workbench/drawing_wbtest.mbt) cover
discard, undo, redo and an invalid configuration. The native package
check repeats the rejection, replacement and replay from disk.

### Cut an inclined section

1. **Specify the plane.** The [v3 plan](../../fixtures/kernel/oblique.drawings.json)
   accepts a native scene or guided assembly. It adds one required
   `section_normal` vector with x, y and z components in world axes.
   Reject a zero vector or extra fields. Preserve the authored magnitude
   in the plan. For each body project its bounding box onto the unit
   normal N and interpolate the extremes at `section_fraction` to obtain D.
   A point P lies on the plane when N · P = D.
2. **Construct the view.** Express display vertices in an orthonormal
   frame with the normal as its second axis. The half-open section
   and hatch rules now operate in that frame. An auxiliary projection
   shows the plane edge-on. Looking along N, the section uses the
   local first and third axes for right and up. The v2 report records
   `section.normal`, `offset_mm`, `right`, `up` and `intersects`. v1 and
   v2 plans retain their original layout and v1 report with `section_y_mm`.
3. **Check against geometry.** A plane perpendicular to a body diagonal
   through a translated 10 mm cube's centre cuts a regular hexagon.
   The [test](../../cad/scene/drawing_wbtest.mbt) checks the perimeter
   6√50 mm in both directions and maps section points back to the cube.
   The plane through two vertical edges gives 20 + 20√2 mm.
4. **Replay the drawing.** In the [packaged exercise](NATIVE_WORKBENCH.md#cut-an-inclined-section)
   the crown's 1, 1, 1 section at 0.5 has D = 6.261 mm. At 0.995 the
   plane misses. A horizontal cut at 0.5 has D = 1.84375 mm. For the
   guided handle at 100 and 95 mm with direction 1, 0, 1, D changes
   from 35.355 to 33.588 mm. Both links survive. Each downloaded set
   matched the CLI rebuild. The four PDFs passed qpdf, all ten SVGs
   parsed and ezdxf reported no errors on all ten DXFs. The original A
   through E sets, the Y-cut linked assembly and the seven-page workshop
   still match byte for byte.

### Shared cuts and dimension limits

The [v4 plan](../../fixtures/kernel/limits.drawings.json) contains
`section_normal`, exactly one of `section_fraction` or `section_offset_mm`,
and a `tolerances` array. It accepts native scenes and guided assemblies.
Use the [workbench walkthrough](NATIVE_WORKBENCH.md#cut-an-assembly-and-check-dimension-limits)
or compile with `moonmold-native-cad drawings`.

1. **Place the plane.** Keep D constant for every component in the
   equation N · P = D, with unit N. Project each cut into the same frame.
   Fit one view to all the sections. The shared sheet keeps placement
   and relative size. A part page still fits its own section. List misses
   explicitly, including an empty assembly cut.
2. **Preserve boundaries.** Run hatch parity separately on each body.
   Alternate the slope, then join each numbered leader to a section
   point. The v3 report's `assembly_section` records the page range,
   frame, offset and occurrence lists. A fractional cut uses part pages
   alone. The [geometry checks](../../cad/scene/drawing_wbtest.mbt)
   inspect the two hollow rails at their projected locations.
3. **Associate limits.** Each tolerance has an `object`, a `dimension`
   and two signed deviations `lower_mm` and `upper_mm`. Select a world
   extent X, Y or Z, or a named `Length:`, `Diameter:` or `Distance:`
   reading. Apply deviations to its current unrounded nominal. Reject
   duplicate targets, reversed or collapsed intervals and negative
   minimum lengths. Include nominal, deviations, limits and sheet
   reference in the report. Changes to the type or name require repair.
4. **Rebuild and deliver.** Check the applied bytes while a target is
   missing. The CLI refused a diameter changed to a length under the
   same name before opening the directory. In the workbench a renamed
   hole blocked the draft. B remained downloadable and unchanged.
   Discarding the draft and editing the original hole led to C.

| Applied set | Shared Z mm | Cut occurrences | Dimension | Limits mm |
| --- | ---: | --- | --- | --- |
| Bracket A | 15 | bracket, left, right | mount-b, 6 | 6 to 6.025 |
| Bracket B | 35 | left, right | mount-b, 6 | 5.99 to 6.03 |
| Bracket C | 15 | bracket, left, right | mount-b, 6.5 | 6.49 to 6.53 |
| Handle at 100 mm | 97 | grip, plate | plate Z, 100 | 99.8 to 100.1 |
| Handle at 95 mm | 97 | none | plate Z, 95 | 94.8 to 95.1 |

Both handle plans retained their two guide links. For the five sets,
the workbench ZIP contents matched fresh CLI recompilation. qpdf
checked all five PDFs, xmllint parsed 43 SVGs and ezdxf reported
no errors on 43 DXFs. The [workbench tests](../../cmd/workbench/drawing_wbtest.mbt)
cover repair and undo. The [packaged check](../../scripts/verify_native.mbtx)
reads the section and limits from the manifest and vector files.

### Geometric controls on freeform parts

A designer moving a blind floor needs to know which requirements
still refer to it and which require a decision. Use the
[native editor](NATIVE_WORKBENCH.md#control-a-face-against-a-datum)
or the same typed plan from another producer. Keep the nominal
geometry, the design requirement and the review drawing separate.

#### Implementation and acceptance phases

1. **Bind the face.** The [v7 plan](../../fixtures/kernel/floor-controls.drawings.json)
   has the v6 view settings, signed dimensional tolerances and a
   required `controls` array. Each entry has `object`, a persistent
   face reference `face`, `rule`, and a positive total `zone_mm`.
   An orientation rule also has a `datum` face on the same part.
   Use the part-local occurrence `part`. Store a spatial witness
   only when the plain producer name cannot distinguish fragments.
   Never persist a drop-down index as the identity.
2. **Check the nominal support.** [Resolve the controls](../../cad/scene/drawing_controls.mbt)
   on placed bodies. `Profile` denotes equal offsets of half the
   width on either side of one nominal face. `Flatness` and the
   orientation rules require planes. For a rational spline the
   control net must fit one plane within 10⁻⁷ mm. A tangent plane
   at one point cannot establish this. `Cylindricity` follows the
   connected component of an analytic cylinder across shared
   edges. Check axis, radius and face sense at each step. Reject a
   second control on the same connected cylinder.
3. **Check the datum relationship.** Use the acute or right angle
   between plane normals, independent of their signs.
   `Parallelism` requires 0°, `Perpendicularity` requires 90°,
   and `["Angularity", degrees]` specifies an angle strictly
   between them. Compare the nominal angle to the requirement
   within 10⁻⁷ degrees of numerical error. The width remains a
   linear distance in mm. This comparison cannot measure a
   manufactured part's deviation.
4. **Preview and repair.** [Review a source change](../../cmd/workbench/controls_wbtest.mbt).
   Preserve the applied files while a draft is unresolved. Show
   the revised faces and compare both angles. Explicitly preview
   a replacement reference, accept a revised basic angle, delete
   an obsolete requirement or restore the model. Recheck every
   item before allowing delivery. Exercise both undo and redo.
5. **Deliver.** Add a [vector sheet](../../cad/scene/control_sheet.mbt)
   per control. Heavy lines locate face trims on sampled wire
   views. The right-hand view isolates the trim or locates the
   datum. The v6 report includes the source requirement, page,
   resolved face sources, and the datum and nominal angle when
   applicable. G and D numbers are local to one part and revision.
   The plan preserves the chosen visibility and section methods,
   including earlier mesh-based choices.

#### Independent quantities and exchange

The sweep path is **P(t) = (5 + 8t², 4, 30t)** in mm. Its normal
section at t has normal (16t, 0, 30). The first end has normal
parallel to Z. Compute the included angle by atan(16t/30) before
reading either drawing. Moving the floor keeps its name and its
flatness requirement. It invalidates the previous angularity.

| Revision | Floor | Expected angle | Drawing pages |
| --- | ---: | ---: | --- |
| A | 0.375 | 11.309932474° | Z limits on 3, profile on 4, flatness on 5, angularity on 6 |
| B | 0.625 | 18.434948823° | Same after explicit revision of the basic angle |

Repeat at t = 0.05, 0.175, 0.25, 0.375, 0.5, 0.625, 0.82 and 0.95
with the opening at either end. All 16 nominal angles agreed with
the formula to within 4 × 10⁻¹⁴ degrees. For the 14 cases away from
0.375, retaining A's angle blocked delivery before any output was
written. Supplying the calculated angle restored page 6 in each case.

The [plate plan](../../fixtures/kernel/plate-controls.drawings.json)
exercises the other three rules. Resize the left bore from 14 to
10 mm and translate by (−5, 10, 3) mm. Two independent orientation
controls retain D1. The 0.015 mm cylindrical zone includes both
barrel patches of the left hole and neither of the right hole.

Across both revisions of both designs the workbench and CLI
produced 56 identical files. qpdf checked four PDFs, xmllint parsed
22 SVGs and ezdxf found no errors in 22 DXFs. Against 5c2896e,
24 previous plans kept all 308 files byte for byte. The missing
detail example retained its diagnostic and produced no directory.

**Limits.** This is a design review vocabulary. Datum labels and
symbols alone cannot establish standards compliance. The
[v8 plan](V37.md#ordered-datums-position-and-runout) adds an
ordered three-plane reference frame, axis position and circular
and total runout. There is no material condition modifier,
measured point fit, tolerance stack analysis,
offset self-contact proof for the profile band or STEP PMI export.
The [package verifier](../../scripts/verify_native.mbtx) checks
replay, nominal relationships and delivery, without issuing a
manufacturing release.

### Visibility on trimmed boundaries

Start with the [plate and rail](../../fixtures/kernel/boundary.drawings.json).
The [native workbench](NATIVE_WORKBENCH.md#inspect-hidden-lines) reads
v5 plans with the v4 fields and a required `visibility` policy. The
compiler treats `boundary` as a requirement and `auto` as a per-view
choice. Earlier formats retain the sampled path and report schema.

1. **Find apparent contours.** The [kernel](../../cad/brep/view_contours.mbt)
   clips tangent generators and circular silhouettes against the face
   loops. Planes have no interior contour. Cylinder and cone generators
   depend on the eye vector. Spheres contribute great circles. Ring
   tori use circles in axial and transverse views and signed offsets
   in [oblique views](#visibility-through-an-inclined-ring). A cubic extrusion uses
   the stationary parameters of its transverse projection. On splines,
   bound the projected derivative directions. Subdivide wide cones.
   For a fold along a constant parameter on a complete tensor, require
   opposite one-sided signs before using the rational isocurve.
   For other folds isolate the [projected Jacobian](#visibility-on-folded-spline-faces)
   on each knot rectangle.
2. **Split in parameter space.** Use [monotone image spans](../../cad/brep/view_events.mbt)
   to handle a projection that doubles back. Invert the conjugate
   radii for a projected ellipse and solve the circle equation. Intersect
   source curves with other bodies' supports to catch depth changes
   inside a projected face. Keep coincident endpoints and remove
   same-support seams from the output strokes.
3. **Classify and record.** The [visibility pass](../../cad/brep/hidden_lines.mbt)
   tests an interior point of each interval along the direction towards
   the viewer. Verify each forward hit in the trimmed domain, including
   holes. Merge adjacent intervals with the same visibility. The v4
   drawing report stores the view, method, occurrence, curve parameters
   and world endpoints in mm. Edge and face indices address the current
   rebuilt body only. A face silhouette includes its generating curve.
   A failed automatic view records a reason and uses the display mesh
   for that whole projection. Strict mode fails before opening a directory.
4. **Deliver and check.** [Paper strokes](../../cad/scene/boundary_views.mbt)
   sample the classified intervals. The three assembly views use the
   same scale. The hidden dash pattern advances in paper millimetres.
   The test for the assembly plan passes no display mesh into the
   boundary calculation and compares all intervals to the delivered set.

In the assembly plan, the aperture has centre X = 6.173 mm, radius
2 mm and transverse distance 1.131 mm to the upper rail edge. The
visible chord runs from 6.173 − √(4 − 1.131²) to 6.173 + √(4 − 1.131²),
or 4.5235034101 through 7.8224965899 mm. The [package check](../../scripts/verify_native.mbtx)
compares both ends within 10⁻⁸ mm. [Kernel cases](../../cad/brep/hidden_lines_wbtest.mbt)
include a gap 0.00001 mm from tangency, exact tangency, the sphere,
a transverse cylinder, ellipse intersections, an interior depth swap
and a tensor silhouette at parameter 0.3.

Move the rear rail's lower Y edge from 5 through 6.2, 6.99, 6.99999,
7 and 7.00001 mm. The packaged CLI returned visible lengths of
4, 3.2, 0.3994996871, 0.0126490948, 0 and 0 mm within the aperture.
Each matched the analytic chord or the empty interval within 10⁻⁸ mm.
These numbers test the recorded intervals. A short interval may be
too small to distinguish at the printed scale.

| Initial v5 baseline before spline tracing | Boundary views | Display views |
| --- | ---: | ---: |
| Plate and rail | 10 | 0 |
| Bracket and two rails | 13 | 0 |
| Weighted crown | 3 | 1 |
| Linked handle at 100 mm | 3 | 7 |
| Linked handle at 95 mm | 3 | 7 |

The crown front view used a rational contour. Its isometric view
needed the mesh. On the linked handle, the three plate views resolved
directly. Switching to strict mode refused the unresolved assembly
and the applied ZIP stayed byte-identical. All five PDFs passed qpdf,
28 SVGs parsed and ezdxf reported no errors on 28 DXFs.

### Visibility through an inclined ring

Open the [ring and rail](../../fixtures/kernel/ring.drawings.json)
on sheet 3. The centre circle has radius 6 mm and the tube has radius
2 mm. With a 60° tilt the plan shows a 2 mm opening on the horizontal
centreline. The rail is visible between X = −1 and X = 1 mm. The two
hidden intervals extend from there to X = ±5 mm.

1. **Construct both branches.** Orient the axis Z towards the viewer E.
   For radial unit vector U, let k = E·Z, d = E·U and h² = k² + d².
   The [ring solver](../../cad/brep/torus_view.mbt) uses the two points
   O + R U ± r (k U − d Z) / h. Their normals lie in the meridian
   and are perpendicular to E. Solve the directional derivative of
   the torus equation on the actual trim curves. Test each open
   interval against the trimmed face.
2. **Resolve self-occlusion.** A tangent ray has a double root at the
   source point. Remove that factor from the quartic. The remaining
   roots can meet at a double tangent (h = r / (R k)) or pass through
   zero at a cusp (h³ = r k / R). Split at both events before checking
   which forward hits lie on a retained patch. Adjacent charts of
   the same ring share this calculation.
3. **Transfer to paper.** Evaluate classification rays on the analytic
   locus. Projected crossings and reported face curves use a `Trace`
   of cubic Hermite spans. Subdivide with a fourth-derivative bound
   on each quadrant until the interpolation remainder is at most
   0.000000025 mm. This bound applies to the space curve. Printed
   chords, event parameters and section sampling have separate errors.
   The trace stays in the drawing and never replaces a model edge.
4. **Check the transition.** [Kernel tests](../../cad/brep/hidden_lines_wbtest.mbt)
   measure both complete sweeps, hidden angular extent, reversed
   placement and a ring sliced at Z = 0.7 mm. The [package test](../../scripts/verify_native.mbtx)
   checks a hidden face trace and both endpoints of the opening.
   Across 13 placements with signed axial components from −0.9 to
   0.99999, all 130 projections used boundaries. For k = 0.33334,
   1/3 and 0.33333 the centreline gaps measured 0.00008, 0 and 0 mm,
   matching 2 max(0, 6 k − 2). The five-sheet download reproduced
   byte for byte from its saved plan. qpdf checked the PDF, all five
   SVGs parsed and ezdxf found no errors on the five DXFs.

The supported surface is a ring torus with R &gt; r. Spindle and horn
tori stay outside the supported revolution profiles.

### Visibility on folded spline faces

The [raised crown](../../fixtures/kernel/fold.drawings.json) keeps the
10 × 8 mm footprint and 0.6 middle weights of the [earlier crown](../../fixtures/kernel/oblique.drawings.json).
Only the middle pole rises from 11 to 17 mm. The first sheet shows
where the far rim disappears behind the roof. The report records
both visible and hidden parts of the apparent contours. The
[workbench guide](NATIVE_WORKBENCH.md#inspect-hidden-lines) describes
how to compare them.

1. **Locate the folds.** On each rational Bézier rectangle transform
   the poles to homogeneous image coordinates H = (X, Y, W). The
   [projected area](../../cad/brep/spline_view.mbt) has the sign of
   det(H, Hᵤ, Hᵥ) because W is positive. Form the determinant by
   Bernstein products. A uniform sign excludes a fold in the interior.
   Keep a contour on a shared knot or subdivision line once. Factor
   out known rim zeros before isolating the remaining branches.
2. **Trace each regular branch.** Subdivide until one derivative has
   a strict sign and the transverse derivative is bounded relative
   to it. Split at boundary roots. Solve the monotone coordinate
   by bisection in Bernstein form. For each accepted cubic, compare
   five interior points with the original branch within 2 × 10⁻⁹ mm.
   This is a sample check. Keep the original parameters for visibility
   rays and use the fitted curve for projected crossings and strokes.
   The engineering surface and its trims are unchanged.
3. **Check the same face.** A ray starting on a silhouette may meet
   the surface again. [Clip its projected coordinates](../../cad/brep/view_rays.mbt)
   against control hulls. At the source use bounds on the slope
   of a possible chart chord and on its normal curvature to exclude
   a second hit locally. Continue searching the rest of the patch.
   A positive result needs a forward point in the retained region.
   For a supporting plane shared with a trim, include the rim contacts.
   Refuse unresolved subdivision in strict mode.
4. **Check against separate constructions.** The [kernel cases](../../cad/brep/hidden_lines_wbtest.mbt)
   change the weights and insert two knots on z = 2 + (x − y²)².
   Along X the contour must still cover x = y², z = 2. A second
   surface z = 2 + (x − ¼)²(x − ⅝) has folds at ¼ and ½. Reversing
   the eye swaps their visibility. On the raised crown the isometric
   eye at the X = 0 rim gives 6v(1 − v) = 1. Both endpoints in the
   [packaged report](../../scripts/verify_native.mbtx) agree with
   Y = 4(1 ± 1/√3) mm within 10⁻⁸ mm.

| Native v5 plan, boundary only | Boundary views | Display views | Sheets |
| --- | ---: | ---: | ---: |
| Original crown with v5 policy | 4 | 0 | 2 |
| Raised crown | 4 | 0 | 2 |
| Linked handle, 100 mm plate | 10 | 0 | 4 |
| Linked handle, 95 mm plate | 10 | 0 | 4 |

The 13 pole heights 8, 11–18, 22, 24, 30 and 44 mm each produced
four boundary views. The isometric view first showed an interior
contour at 13 mm in this sweep. [Run the height check](../../scripts/verify_fold.mbtx)
with the [native verification commands](NATIVE_WORKBENCH.md#build-and-verify).
It inverts X to recover the roof height without calling the modelling
kernel. At nine interior stations per reported trace interval, compare
height and directional slope, then sample 32,768 forward positions
from the roof until the ray leaves the footprint. Across 810 stations
the maximum height error was 2.05 × 10⁻⁹ mm rounded up. The maximum
slope error was below 1.11 × 10⁻⁹. All sampled visibility flags agreed.
This test does not bound the error between stations or detect a
branch missing from both the report and the selected endpoint checks.

The 95 and 100 mm handle drawings
took about 15 seconds each on the test machine. Their automatic and
strict runs produced identical view records and paper files. The
raised crown downloaded from the native workbench replayed byte for
byte. All four PDFs passed qpdf. The 12 SVGs parsed and ezdxf found
no errors on 12 DXFs.

The count measures projection coverage. It does not certify every
visibility transition. Changes to subdivision altered short intervals
near grazing contact in the handle's right view. Keep the equal
subdivisions in both directions pending independent checks there.
General folded partial faces and unresolved singularities can still
require a whole-view display fallback in automatic mode. Sections
remain sampled. All these drawings are for review.

### Clip a fold at an opening

Open the [drilled crown](../../fixtures/kernel/port.drawings.json) and
compare it with the raised crown. Both use the same control net.
The central bore has radius 1 mm. The smaller vent has radius 0.5 mm
and centre (5, 6.844444444444445) mm. The vent sits on the oblique
silhouette. In the front view it sits behind the ridge.

1. **Intersect in space.** A transverse intersection of two curves
   on the surface can look tangent when seen along the fold. Share
   [spatial curve events](../../cad/brep/partition_owners.mbt) with
   the face partitioner. Split at the trim wires, including inner
   loops. Use a supporting plane where available and monotone spatial
   spans otherwise. Test material between events on the original
   surface. A touch that leaves both sides in material keeps one run.
2. **Retain the source parameters.** [Clip the curve](../../cad/brep/view_contours.mbt)
   before projection. A shortened cubic gets the same interval as
   every other surviving cubic. Map each interval back through the
   original fit to evaluate the ray origin. The new curves belong
   only to the drawing. No face or edge is added to the solid.
3. **Check which side survives.** Near a tangent ray the distance
   to a wall trim can fall below the model tolerance even when the
   wall ends below the ray. At a transverse shared edge, compare
   the signed distance from the source with the inward direction
   of the wall. When that gap rounds to zero, require membership
   in the trimmed wall. The [sightline tests](../../cad/brep/hidden_lines_wbtest.mbt)
   include a bore just short of tangency, a touch and a miss.
4. **Measure the drawing.** Run the [native checks](NATIVE_WORKBENCH.md#build-and-verify).
   On sheet 2 the two visible roof intervals at Y = 4 span X = 0–4
   and 6–10 mm. In the oblique view the vent clips the fold at
   X ≈ 4.51287090 and 5.48209442 mm. The [independent check](../../scripts/verify_fold.mbtx)
   evaluates the vent radius at both ends and omits both holes from
   the forward ray search. All 117 sampled visibility flags agreed.
   The largest sampled height error was below 1.71 × 10⁻⁹ mm.

The [straight bore](../../fixtures/kernel/recut-bore.scene.json),
[tilted bore](../../fixtures/kernel/tilted-bore.scene.json) and
[rotated slot](../../fixtures/kernel/recut-slot.scene.json) exercise
a different intersection. With X = x − 5 and Y = y − 4, the roof
is the lower of two quadratics. Their heights are 6 − 0.04(X² + Y²)
and 5.92 + 0.04(X² + Y²), each plus 0.015XY. They meet on the unit
circle. The dome maximum at Y = 3X/16 must be visible wherever
retained. The bowl minimum at Y = −3X/16 is hidden. The dome spans
7 − 2/√(1 + (3/16)²) mm along X before the slot removes another
0.73/(cos 31° + (3/16) sin 31°) mm. All three reported widths agreed
within 10⁻⁷ mm. This check caught a false hidden span about
0.000019 mm long that a count of successful views missed.

| Drawing plans | Views requiring display fallback at 68af760 | Boundary views after clipping |
| --- | ---: | ---: |
| Drilled crown | 2 | 4 of 4 |
| Trimmed crown, independent pocket, mutual trim, saddle, follow trim | 10 | 20 of 20 |
| Recut slot, recut bore, tilted bore, open rim | 4 | 16 of 16 |
| Folded bore | 3 | 4 of 4 |

The comparison used automatic visibility at 68af760 and strict
boundary visibility on the same geometry after clipping. The two
handle revisions and the original crown reproduced their previous
drawing packages byte for byte. Replaying the drilled crown's saved
plan with the command-line tool reproduced the workbench download
byte for byte. The source fixture has one extra trailing newline
in its input JSON. Across all 24 plans in the fold check, 48 SVGs
parsed, qpdf checked 24 PDFs and ezdxf found no errors on 48 DXFs.

These measurements cover regular folds and isolated contacts.
Singular branches, long nearly coincident curves and unresolved
subdivisions can still require a fallback in automatic mode.
Strict mode refuses an unresolved view. The v5 plan uses the display
mesh for sections. No drawing grants construction release.

### Separate two close silhouettes

In the [paired crowns](../../fixtures/kernel/profiles.drawings.json)
the back part stands 12 mm farther along Y. Its base is 0.0001 mm
higher. The centre pole is slightly lower. On sheet 3 the two
front profiles are closer than the plotted stroke width. Check
`assembly-front` in `drawings.json` for the actual intervals.
The front crown remains visible across 10 mm. The back contour
is hidden only between X = 1.25 and X = 8.75 mm.

1. **Find both crossings.** Subdivision spent its budget on almost
   parallel curves, even for a 0.01 mm shift. For a rational
   quadratic in its control triangle the barycentric coordinates
   are proportional to `w₀(1−t)², 2w₁t(1−t), w₂t²`. Eliminate
   the parameter and [substitute the other curve](../../cad/brep/view_events.mbt).
   Test every candidate against both bounded spans. Keep overlap
   endpoints and use the existing solver for degenerate triangles.
2. **Decide which curve is hidden.** Near the rim of the crown
   the curvature approaches zero. When a monotone chart coordinate
   is perpendicular to the ray, it fixes a single
   [profile](../../cad/brep/view_rays.mbt). Its extrema can exclude
   a remote blocker. On the source profile a tangent supplies a
   double root. A strictly signed second difference of the gap
   numerator excludes any additional hit. Otherwise continue
   testing the surface, including its other folds.
3. **Check against the design equation.** At `s = u(1−u)` and
   centre height h, the upper profile has
   `X = (6u + 4u²)/(1 − 0.8s)` and
   `Z = 2 + 0.6(h − 2)s/(1 − 0.8s)` before placement.
   Choose a shift g and a crossing r. Lower the rear centre pole
   by `g(1 − 0.8s)/(0.6s)` evaluated at r. The crossings are at
   r and 1−r. Reversing the shift exchanges the visible and
   hidden portions of the rear profile.

The [independent check](../../scripts/verify_profiles.mbtx) exercised
r = 1/6, 0.075 and 0.33 and both signs of 0.01, 0.0001, 0.00001
and 0.000001 mm. All 24 reports retained four expected contour
intervals with the correct visibility. The largest endpoint error
was below 4.46 × 10⁻⁹ mm. This measures these weighted quadratic
profiles. It provides no general accuracy bound for higher degrees,
coupled charts or long intervals of exact coincidence.

### Section a trimmed solid

Use the [two-hole crown](../../fixtures/kernel/section.drawings.json)
in the [native workbench](NATIVE_WORKBENCH.md#inspect-a-section-through-a-freeform-part).
Move the horizontal cut from 2.5 to 3 mm. A correct result changes
the topology of the section. The vent opens onto the outside while
the centre hole stays enclosed.

1. **Recover the section.** The [kernel](../../cad/brep/plane_section.mbt)
   intersects the plane with each engineering edge once and shares
   the event between incident faces. Clip surface intersections by
   the retained face domains. Search for interior loops even when no
   edge crosses the plane. A plane surrounding the entire solid
   supplies a bounded second domain without introducing extra cuts.
2. **Measure material.** Orient curves along the cutting normal
   crossed with the outward face normal. Join them into closed
   loops. Integrate half the normal component of (p − origin) × dp
   on each curve. Use the line and ellipse formulas directly and
   integrate fitted cubics span by span. Inner loops subtract area.
   The [tests](../../cad/brep/plane_section_wbtest.mbt) include a
   reversed normal, an oblique ellipse, sphere sections, a bore
   that splits the material and an interior freeform loop.
3. **Draw and hatch.** Intersect each hatch axis with monotone
   intervals of the spatial curves. Count each shared vertex once
   by half-open parity. Hatch each occurrence independently with
   alternating directions in a common assembly frame. Only the
   [paper outlines](../../cad/scene/boundary_sections.mbt) use chords.
4. **Preserve the evidence.** Drawing plan v6 requires
   `section_method` of `auto` or `boundary`, independent of
   `visibility` of `auto`, `boundary` or `mesh`. In drawing report
   v5, `sections.sampled_parts` counts fallbacks. Each resolved
   `parts[].section` stores model-space loops, signed area per loop,
   the face index and source labels on each edge and total
   `area_mm2`. A resolved miss has zero area and no loops. A fallback
   records the reason and omits boundary measurements. A required
   section that fails leaves the previous applied set available.
   Choosing mesh sections preserves the earlier plan formats.

| Horizontal cut in mm | Closed loops | Material area in mm² |
| ---: | ---: | ---: |
| 1 | 3 | 76.073009 |
| 2.5 | 3 | 58.266172 |
| 3 | 2 | 43.643945 |
| 4.7 | 2 | 0.165502 |
| 5 | 0 | 0 |

The [independent check](../../scripts/verify_sections.mbtx) inverts
the rational X coordinate. At each X, solve the quadratic in Y for
the roof above the plane, clip against the base and remove both bore
chords. Integrate these widths with the tilt factor for the plane.
Over nine horizontal and three inclined cuts, the largest difference
from 1,048,576 midpoint samples was under 4.7 × 10⁻⁸ mm². This is
a comparison at those positions. It gives no global error bound.
At Z = 0, 1 and 2 mm, each assembly SVG contained 139 hatch strokes. Of their
endpoints, 34 landed on the larger hole and 18 on the smaller one.
No stroke entered either hole beyond the SVG rounding allowance.

Both workbench revisions replayed byte for byte from the downloaded
plans. Six previous plans (boundary, ring, port, fold, oblique and
limits) reproduced their earlier packages unchanged. On a separate
run, all 17 part cuts across 13 plans resolved from the boundary.
Those counts measure coverage. A fitted intersection remains a
numerical curve. Every drawing remains a review copy.

### Cut through a floor or saddle

The section contains the two-dimensional material shared by the
plane and the closed solid. A face on the plane counts. An isolated
point or line contributes no area. Use this convention at the
specified offset. A small displacement would open the blind hole
in one direction and remove most of the stock in the other.

1. **Classify the material.** Bound each edge along the normal,
   including internal extrema. Use support bounds for a sphere,
   torus or spline with possible interior extrema. At a shared
   [edge in the plane](../../cad/brep/section_sides.mbt), retain
   one directed curve when both incident faces put material on
   the same side. Opposing directions remove an internal seam or
   a contact line. A coincident face supplies the retained source.
2. **Separate crossing branches.** Pull the plane equation back
   onto the weighted poles. The [sheet solver](../../cad/brep/saddle.mbt)
   uses derivative bounds and four exits to isolate an ordinary
   saddle. At the junction, follow the first outgoing tangent
   clockwise from the reversed incoming tangent, viewed along
   the negative normal. Decide every successor before walking the
   loops so starting at the saddle gives the same two sectors.
   Solid Boolean operations retain their own manifold checks.
3. **Check both sides of the transition.** The [bracket](../../fixtures/kernel/step-cut.drawings.json)
   has 40 × 30 × 10 mm stock, a 6 mm radius blind bore and a
   6 × 6 mm boss. [Kernel tests](../../cad/brep/plane_section_wbtest.mbt)
   repeat the cuts after rotation and translation and with both
   signs of the normal. They also cover a weighted sloping face,
   a crease and a bore tangent to the plane.

| Height in mm | Material boundary | Area in mm² |
| --- | --- | ---: |
| 0 through 4 | Stock, including the floor at 4 | 1200 |
| Above 4 through 10 | Stock minus the bore, no line around the boss | 1086.902664 |
| Above 10 through 14 | Boss | 36 |
| Outside the part | Empty | 0 |

4. **Replay the drawings.** On the [saddle](../../fixtures/kernel/saddle-cut.drawings.json)
   the roof height in millimetres is `2 − 4(u − ½)(v − ½)`.
   At Z = 2 mm two opposite 5 × 4 mm rectangles share one point.
   Each has two roof edges. The rail misses. The native package
   verifier checks the sources, both areas and the absence of
   sampled views and sections. Downloading the bracket at 4 and
   10 mm and the saddle at 2 mm and rebuilding each downloaded plan
   reproduced every file. Undo restored the original bracket ZIP
   byte for byte.

### Follow a stationary line

On the [cubic profile](../../fixtures/kernel/tangent-cut.drawings.json)
`z = 2 + (2u − 1)³`, every point of the line u = ½ is stationary
at Z = 2. The normals are parallel but the height changes sign
relative to the plane. Half of the 10 × 8 mm footprint contains
material. The section keeps its 40 mm² area, the rational boundary
and its source. At Z = 1.5 mm the area is 71.748021 mm².

1. **Locate complete isocurves.** If the regular tracer cannot
   orient the cut, express the plane gap in the surface's own
   basis. A full line of zeros must be a root of every coefficient
   curve in the transverse direction. Solve the strongest column
   span by span and check all poles of each proposed isocurve.
   Include the internal knots on both axes.
2. **Recover orientation.** On each [open cell](../../cad/brep/section_grid.mbt)
   the positive Bernstein basis and positive weights let the control
   heights bound the sign. Keep only separators between opposite
   signs. Clip against the original trims. Ambiguous or wholly flat
   cells cannot certify this partition. [Tests](../../cad/brep/plane_section_wbtest.mbt)
   cover fifth-order contact, even multiplicity, exchanging axes,
   rigid placement, reversed normals and a bore that cuts a chord
   from the stationary line.
3. **Check projected edges.** The same test on the projected
   Jacobian separates a fold from a stationary inflection. A ruling
   projected onto a point supplies no line. If two rational Bézier
   cubics have identical weights and one matching, ordered coordinate
   with distinct ends, that coordinate determines the parameter.
   Allow reversed pole order. Isolate the weighted difference of the
   remaining coordinates in the original Bernstein basis. Otherwise
   [eliminate a parameter](../../cad/brep/view_events.mbt) using the
   homogeneous Bézout determinant. Verify both bounded parameters
   in either case. Preserve the address of a known endpoint before
   inverting the projection. The [visibility tests](../../cad/brep/hidden_lines_wbtest.mbt)
   reverse and retime one curve while retaining three crossings.
4. **Move the crossing.** On the [weighted roof](../../fixtures/kernel/cross-cut.drawings.json)
   let W = 1 − 0.75u(1−u). The coordinates in millimetres are
   X = 10u(0.75 + 0.25u²)/W and Y = 8v. Changing the homogeneous
   height gap to 4(u−a)³(v−b)³ places the crossing at X(a), Y(b).
   At 2 mm two opposite rectangles meet at this one point.
   The rear rim changes visibility at X(a) in both opposing views.

At a = 0.1 and b = 0.6 the locator view in `350cbc2` changed at
0.8069335691 mm. Forming the determinant after trimming displaced the
triple root even though both heights rounded to 2 mm. Solving the
aligned profiles directly gives 0.80697050938338 mm. The maximum
absolute discrepancy over the 48 transitions below was 1.60 × 10⁻¹⁴ mm.

The [independent check](../../scripts/verify_stationary.mbtx)
compared 12 positions with both cutting normals. All 48 individual
areas and all 48 visibility changes agreed with the formulas within
10⁻⁷ mm² or 10⁻⁷ mm respectively. For the original symmetric roof
the height gap is (2u−1)³(2v−1)³/W. At four nearby heights, integrate
the remaining Y extent against dX/du. Differences from 1,048,576
midpoint samples were below 1.1 × 10⁻⁸ mm² in these cases.

| Offset in mm | Regions | Total area in mm² |
| ---: | ---: | ---: |
| 1.875 | 1 | 74.336403 |
| 1.99 | 1 | 62.535785 |
| 2 | 2 | 40 |
| 2.01 | 2 | 17.464215 |
| 2.125 | 2 | 5.663597 |

The workbench downloads at 2 and 2.125 mm replayed byte for byte,
including the report and all sheets. Undo restored the first archive.

### Cut through a cusp

On the [pointed roof](../../fixtures/kernel/cusp-cut.drawings.json)
the gap above 2 mm is ½(2u − 1)³ − ¾(2v − 1)². The tangent vanishes
at the tip. Both sides return to the same end wall. The area of the
material is 16√(2/3) mm². Keep the plane fixed to recover this shape.

1. **Recover the equation.** For each axis order use the
   [homogeneous gap](../../cad/brep/section_cusp.mbt) described below.
   The simple roof has the form A[(v − f(u))² − k(u − h)³]
   with constant A and affine f.
2. **Check the return independently.** Let d point from h to the end wall
   on the side where k(u − h)³ is positive. Set u = h + dt² and
   v = f(u) + √(kd³)t³ for −1 ≤ t ≤ 1. The sign of Ad determines
   direction in the chart before accounting for face orientation
   and exchanged axes. Clip at the V walls, lift onto the source
   surface and clip to the original face wires. A single rational
   edge traverses the tip without a zero-speed junction.
3. **Measure each arm.** Run the same
   [stationary checks](../../scripts/verify_stationary.mbtx) as above.
   The last 24 plans move the tip to three horizontal and two vertical
   positions, open left or right and reverse the plane normal. Integrate
   each half width √(|k|x³) up to its own side wall and add the capped
   remainder. Maximum difference was below 1.4 × 10⁻¹³ mm² on these plans.
   Each retained the source edge, ten boundary views and the rail miss.
4. **Edit and recover.** Raise the offset from 2 to 2.1 mm on sheet 2.
   The tip rounds and the panel area falls from 13.064 to 7.199 mm².
   Both downloads replayed byte for byte. Undo restored the original ZIP.

### Carry a singular seam between two sheets

On the [flared roof](../../fixtures/kernel/flare-cut.drawings.json)
let x = 2u − 1 and y = 2v − 1. The height above 2 mm is
x³/2 − ¾(1 + gx)y² with g = ½. Its section at 2 mm should be the
same region as the smaller piece of a flat sheet intersected by
the roof. The matching piece of the roof has a different surface area.

1. **Identify the singularity.** In a shared one-to-one projection
   or a plane cut, recover a candidate cubic from edge values and
   derivatives. An ordinary cusp gives a triple root of the discriminant
   in the transverse coordinate. Use its second derivative and the
   transverse partial to propose the tip. About that tip, write the gap
   as A[(y − sx)² + C(x,y)] where C is homogeneous cubic. Check every
   control against this expression using the local knots and weights.
   Reject a cubic term that vanishes along the tangent.
2. **Follow every arm.** For a line of direction d through the tip,
   the remaining root lies at distance parameter −(dᵧ − sdₓ)²/C(d).
   Order wall hits modulo π and check each intervening sector. Retain
   rational spans inside the support, subdividing to positive weights.
   A [three-component example](../../cad/brep/singular_seam_wbtest.mbt)
   has six wall hits. Both sheets split into four pieces. A separate
   test shears the cusp so all four cubic terms occur.
3. **Distinguish stationary curves.** A [repeated graph](../../cad/brep/tangent_graph.mbt)
   with F = A(v − B/A)ᵐ satisfies (Av − B)∂F/∂v = mAF.
   Verify the coefficient recurrence in each knot cell, require A to
   have a strict sign and compare B/A across transverse spans. Join
   adjacent paths before lifting. Odd powers separate the two sides.
   Even powers leave a tangent mark. On v = ½ − u + u² the tests
   cover orders two through five, swapped axes, inserted knots,
   a perforation and an interior coefficient that breaks the identity.
4. **Keep both selections.** Open the [pair](../../fixtures/kernel/flare.sheet-pair.json)
   with A2 and B2 selected. Run the [independent check](../../scripts/verify_singular.mbtx)
   to change g eight times without changing either key. Reopen both
   returned sheet recipes. In the drawing, use the same poles to
   section the solid. For x = t² the half-width is
   t³√(2/(3(1+gt²))). Integrate in physical coordinates (5+5x,4+4y)
   and include the surface slope only for the roof. At 512 Simpson
   intervals per axis the largest difference from the computed areas
   was below 8.4 × 10⁻¹⁰ mm² for these inputs.

| g | Roof A2 mm² | Plane B2 mm² | Solid section mm² |
| ---: | ---: | ---: | ---: |
| 0.5 | 11.522930 | 11.241520 | 11.241520 |
| 0 | 13.376720 | 13.063945 | 13.063945 |
| −0.3 | 15.131026 | 14.773282 | 14.773282 |
| 0.875 | 10.575196 | 10.303932 | 10.303932 |

Five additional solids keep g = 0.5 and change the column
weights to (1, r, r², r³) with r = 0.8, 0.9, 1.2, 1.5 and 2.
With q = 1 + (r−1)u the physical X becomes 10ru/q and the height
above 2 mm is divided by q³. Account for both derivatives. At
r = 2 the curved sheet covers 6.627294 mm² and the flat piece and
solid cut each cover 6.621438 mm². All 26 saved regions across
the thirteen revisions reopened. Maximum difference from independent
area integration across the expanded set was below 1.5 × 10⁻⁹ mm².

In the packaged workbench, changing g from 0.5 to −0.3 preserved
both picks and their downloaded recipes. Undo restored the source
pair byte for byte. On the solid at g = 0.5, raising the cut to
2.1 mm reduces its area to 6.041 mm². Both sets of sheets replayed
byte for byte, with no sampled views or sampled sections.

### Cut a variable-width cusp

The [quartic roof](../../fixtures/kernel/quartic-cut.drawings.json)
has width factor 1 + x²/2. The previous cubic recognizer could
not use the boundary at 2 mm. Rebuild the [sheet pair](../../fixtures/kernel/quartic.sheet-pair.json)
and the corresponding solid from the original control net.

1. **Recover the gap.** In the shared projection or section chart,
   try both parameter orders. Recover Av² + 2Bv + C from one span,
   then evaluate its blossom at every original control address.
   Include the weights. Reject a disagreeing span or a leading
   coefficient without a positive lower bound after choosing sign.
2. **Account for both arms.** In the [solver](../../cad/brep/radical_cusp.mbt),
   seek B² − AC = (d(u−h))ᵐP(u), with d = ±1, odd m ≥ 3 and
   one interior tip. Bound the discarded coefficients against A
   and the minimum relative weight. Require P positive on the
   entire domain. Put u = h + dt² and v = (tᵐ√P − B)/A.
   Intersect the two chart walls before keeping intervals of signed t.
3. **Bound the fitted curve.** On each span fit quintics R for √P
   and V for v. Bound |R² − P|/(min R + √(min P)) by Bernstein
   controls. Multiply that bound by max |tᵐ|, add the bound on
   |AV + B − tᵐR| and divide by min A. Subdivide until this is
   below 10⁻¹⁰ in the normalized ordinate. Check the lifted gap
   again against one eighth of the modelling tolerance. This
   bounds a fitted edge for the recovered factorization. It does
   not make the square root an exact rational function.
4. **Preserve the tip.** Keep one edge through the zero-speed
   station. Use ordered scalar controls for monotone projections
   and check the full lift after recovering a repeated UV pole.
   Near the tip, prove that the arms lie on opposite sides of
   the tangent outside the vertex tolerance. Check any remaining
   tails for crossings, including a second intersection at t = 0.8
   in the [regression cases](../../cad/brep/radical_cusp_wbtest.mbt).
5. **Verify the edit.** Run the [parameter sweep](../../scripts/verify_singular.mbtx)
   with `--quadratic`. Compare the flat and curved regions to
   independent physical integrals. At g = ½ and unit weights the
   flat area and solid cut are 11.609188 mm². The roof measures
   11.882865 mm². Changing g to −0.3 keeps both picks and gives
   14.363551 and 14.733206 mm² respectively. On the thirteen
   valid cases the largest measured difference was below
   1.66 × 10⁻⁹ mm². Both views and sections used boundaries.
   Two further weight edits drive the roof through the floor and
   must fail. Open CASCADE reopened thirteen valid single solids.

Running both width families through the packaged native tools gave
26 STEP solids and 52 reopened sheet selections. For these solids
the maximum difference between composite Simpson integration and
adaptive Gauss–Kronrod integration in Open CASCADE was less than
10⁻¹² mm³. The 26 generated drawing plans and one applied workbench
revision replayed 405 files byte for byte. Across these 27 sets,
270 views and all sections used boundaries. The file checks covered
27 PDFs with qpdf, 162 SVGs with xmllint and 162 DXFs with ezdxf.

### Cut an asymmetric cusp

On the [coupled roof](../../fixtures/kernel/coupled-cut.drawings.json)
the numerator of the height above 2 mm is
X³/2 − ¾(1 + gX²)Y² + sY³, with X = 2u−1, Y = 2v−1,
g = ½ and s = 1/16. The positive and negative widths differ.
The [solver](../../cad/brep/coupled_cusp.mbt) uses these phases
for general polynomial gaps with an ordinary interior cusp.

1. **Recover and locate.** Use the widest knot rectangle to
   propose a homogeneous polynomial F. Evaluate its blossom at
   every control address of the original weighted surface.
   Newton iteration on Fᵥ and the Hessian determinant proposes
   a tip. At this point the usual gradient solve is singular.
2. **Count the branches.** Write x = u−h and measure w from
   the tangent line through the tip. After normalizing sign,
   check the coefficients of F = −dx³P + x²Qw + w²R within
   the weight-scaled tolerance. Require P, R and R+wRᵥ positive.
   With L a positive lower bound on R, require 4LP+dxQ² positive
   where dx < 0. Completing the square then excludes roots on
   that side. Where dx > 0, F/w increases on each side of the
   tangent since wFᵥ−F = dx³P + w²(R+wRᵥ). Use the wall roots
   to decide which arms are present. Test the whole chart before
   accepting any part of a seam.
3. **Bound the fit.** Substitute x = dt² and w = t³r. The
   common factor t⁶ cancels. Interpolate the positive root r
   and the ordinate separately on each quintic span. Require
   opposite signs on two enclosing polynomials using Bernstein
   coefficients. Bound the effect of the root bracket on w by
   4 × 10⁻¹¹ and the reconstruction error by 5 × 10⁻¹¹ in the
   normalized chart. Check the lifted gap against the original
   poles. These bounds apply to the recovered factorization.
4. **Follow a revision.** Run the [sweep](../../scripts/verify_singular.mbtx)
   with `--coupled`. At unit weights the section and the flat
   region of the [pair](../../fixtures/kernel/coupled.sheet-pair.json)
   measure 11.615256 mm². The roof measures 11.888944 mm².
   Replacing g with −⅛ gives 13.574075 and 13.905863 mm².
   Both picks survive and undo recovers the original source.
   Independent integration solves each arm by bisection before
   integrating over the full width. The largest measured area
   difference was below 1.29 × 10⁻⁹ mm² on thirteen valid cases.
   The [biquartic cases](../../cad/brep/coupled_cusp_wbtest.mbt)
   also tilt and translate the tip, insert knots, reverse the
   normal, exchange axes and exit through different walls.

The three sweeps reopened 78 regions and 39 STEP solids. All
39 also passed Open CASCADE's single-solid check. Rebuilding
those 39 drawing sets and the workbench download from their saved
plans reproduced 600 files byte for byte. All 400 views and their
sections used boundaries. The workbench restored the initial pair
and downloaded drawing archive byte for byte after undo.

### Follow a returning branch

The [third branch](../../fixtures/kernel/third-cut.drawings.json)
has X³/4 − ¼(1+gX²)Y² + Y³/2 with g = ½. At X = 0 both
Y = 0 and Y = ½ are roots. A short distance to the right a
line crosses the same edge three times. Keeping the two arms
at the cusp alone would lose material.

1. **Separate local and global checks.** If the full chart
   cannot prove one root per arm, [isolate the tip](../../cad/brep/local_cusp.mbt)
   in a smaller window. Keep its double point inside a single
   curve. Partition the remainder at the window and knot lines.
   Reject uncovered or unresolved cells.
2. **Follow the turn.** Empty cells have one sign throughout
   the control hull. Use the parameter direction with the larger
   lower bound on the absolute derivative in a monotone cell.
   Subdivide both coordinates if a weak bound would force too
   many curve spans. Fit the ordinary arcs with their endpoint
   tangents and bound the residual against that derivative.
   Match one incoming path to one outgoing path at each internal
   join. Check the full assembled edge on the original surface.
3. **Measure the two strips.** Run the [sweep](../../scripts/verify_singular.mbtx)
   with `--returning`. The stationary ordinates of the transverse
   cubic are 0 and (1+gX²)/3. Split at the entry on Y = 1, the tip
   and the turn. Solve monotonically for each root. Between the
   tip and the turn integrate both material intervals separately.
   The largest measured difference on six variants was below
   1.31 × 10⁻¹⁰ mm², including a column weight ratio of 1.25.
4. **Review the changed rim.** At 2 mm the section and B2 of the
   [pair](../../fixtures/kernel/third.sheet-pair.json) agree at
   28.431187 mm². A2 is 28.649088 mm². Changing g to ¼ preserves
   A2 and B2 at 29.281940 and 29.041798 mm². Applying picks from
   the earlier one-wall seam instead flagged two lost regions.
   Choosing both again reproduced the intended recipe byte for byte.
5. **Keep paper cost proportional to curvature.** At saturated
   knots [reuse the Bezier controls](../../cad/nurbs/restriction.mbt)
   for the full directed span. For the [paper outline](../../cad/scene/boundary_sections.mbt)
   split a rational span until every pole is within 1/24000 of
   the edge extent from the finite chord. Positive weights keep
   the span inside this convex tube. Preserve the spatial edge
   for area, hatching and the profile record. During development
   the same six-page plan fell from 33,134,535 to 4,181,783 bytes
   including the fit and drawing changes. Sheet 2 went from
   61,590 to 404 SVG lines.

The four runs cover 45 solids reopened natively and in Open CASCADE
and 90 reopened sheets. The saved drawing plans and the applied
workbench revision replayed 690 files identically across 46 sets.
All 460 views and all sections used boundaries.

For a before-and-after comparison, rebuild `coupled/0.drawings.json`
with the packaged native CAD executable at commit `72e5576` and
with these changes. Two local runs in old, new, new, old order
took 4.76, 0.09, 0.09 and 4.89 seconds. The four engineering
reports were identical. The timing applies to that input and host.
Across the 39 previously supported plans the uncompressed drawing
sets fell from 181,539,229 to 64,966,709 bytes. Of the 39 JSON
reports, 27 were byte-identical and 12 differed only numerically.
The largest absolute change to any reported section area was below
1.07 × 10⁻¹⁴ mm².

Several singular windows, unmatched closed components outside the
window and piecewise gaps without a common polynomial remain open.

### Separate tangent lobes

At 2 mm the [drawing](../../fixtures/kernel/touch-cut.drawings.json)
needs two material loops. Picking the left lobe in the
[sheet pair](../../fixtures/kernel/tacnode.sheet-pair.json) should
keep only that side through a weight edit. The single point where
they meet has zero area. It does not join the two interiors.

1. **Locate the shared tangent.** On the stationary ridge Fᵥ = 0
   the third derivative of the gap has a simple zero at an
   ordinary tacnode. Use it to [propose a point](../../cad/brep/tacnode.mbt).
   Check the shifted coefficients against the full spline, including
   poles on both sides of inserted knots. In local coordinates
   x = u − h and w = v − centre(u), accept the normalized form
   −x⁴P + x²Qw + w²R only when P, R and R + wRᵥ stay positive.
   This proves F/w strictly increases on each side of w = 0.
2. **Recover all arms.** Split both signs of w = ±x²r at the
   contact and at every rim exit. Bracket r above and below each
   [quintic span](../../cad/brep/coupled_cusp.mbt). Keep the exact
   second derivative at the contact. Lift four directed seams,
   then recover both surface parameters for each seam.
3. **Walk the regions.** At equal tangent angles order outgoing
   arms by signed curvature. Reverse the incoming curvature along
   with the tangent. Check separation with positive-weight hulls.
   The four regions on each sheet include two outside regions.
   On the solid, both loops have positive area even after reversing
   the cutting normal. Check the [shifted roof](../../cad/brep/tacnode_wbtest.mbt)
   after rotation, exchanging axes and inserting a knot.
4. **Check the projection independently.** A weight ratio of 1.5
   produces a cusp in the right view. If regular subdivision
   stalls, discard partial arcs and solve the [projected Jacobian](../../cad/brep/spline_view.mbt)
   as a signed gap on the entire knot cell. Emit only sign-changing
   branches. One arm of this fold reaches the side wall before
   the far rim. Check the derivative along the recovered fold.
5. **Rebuild and measure.** Run [the native check](../../scripts/verify_singular.mbtx)
   with `--touch`. For x = 2u − 1, y = 2v − 1, q = 1 + (r − 1)u,
   use physical coordinates (10ru/q, 4 + 4y, 2 + F/q⁴) with
   F = x⁴/4 − (1 + gx²)y²/2 + skew·y³. Bisect the two transverse
   roots independently. Integrate the flat area with Jacobian
   20r/q² and the roof with its slope correction. Compare the
   selected and reopened recipes to the left lobe, the solid cut
   to both lobes, and the reopened STEP volume to the height
   integral over the entire footprint. Select both lobes and
   require two recipes on each sheet. Check both summed areas.

| Input at 2 mm | Left roof (mm²) | Left plane (mm²) | Full solid section (mm²) |
| --- | ---: | ---: | ---: |
| Unit weights, g = 0.5, skew = 0.125 | 8.400724 | 8.328289 | 16.656578 |
| r = 1.25, g = 0.5, skew = 0.125 | 9.850382 | 9.782198 | 16.813741 |
| r = 1.5, g = 0.5, skew = −0.125 | 11.148846 | 11.083274 | 17.171672 |

With the native package at `5a8a3dc`, both sheet division and
strict drawing generation refused the first and last rows. All
six `--touch` variants now rebuild from the same left rim picks.
The largest observed area difference from integration was under
3.46 × 10⁻¹¹ mm². Refining the integration grid from 256 to 512
intervals changed the left-lobe estimates by at most 4.54 × 10⁻¹⁰
mm². These measurements apply to these examples only.

Check the transition on the first and last rows at 2 ± 0.01,
2 ± 0.0001 and 2 ± 0.000001 mm. Below the contact one loop
encloses a narrow neck. Above it two loops have disjoint rims.
For a positive offset Δ from the contact, each half starts at
|x| = (4Δ)^(1/4) q. Use a quadratic change of variable there to
integrate the square-root ends. The regular fitted sections
differed from the reference integral by up to 3.27 × 10⁻⁷ mm².
This exceeds a trial absolute area threshold of 10⁻⁷ mm².
For these adjacent cuts, divide the area difference by the
10 mm footprint length and compare that mean width error with
the kernel's 10⁻⁷ mm linear tolerance. The largest observed
value was 3.27 × 10⁻⁸ mm. This mean does not bound the pointwise
distance. The exact contact retains its separate area test.

The previous 45 drawing sets matched `5a8a3dc` byte for byte.
Across all 51 examples Open CASCADE read one valid solid per STEP
file. Replaying the saved plans, including a separate workbench
revision, reproduced 780 files across 52 drawing sets. None used
sampled views or sections. Drawing review remains separate from
manufacturing approval.

### Separate branches with equal curvature

At `27c2d6d`, a 2 mm [cut](../../fixtures/kernel/osculating-cut.drawings.json)
and the corresponding [sheet division](../../fixtures/kernel/osculating.sheet-pair.json)
both failed. The tangent and curvature agree, but the interiors
separate. Four incident arms have to give four regions on each
sheet and two positive loops on the solid. A point contact alone
cannot merge the two selected sheets.

1. **Find the order.** On the ridge Fᵥ = 0 expand the stationary
   ordinate as a Taylor series through order k. Its error contributes
   quadratically to F. Use the coefficient of order 2k − 1 and its
   derivative to [locate the contact](../../cad/brep/tacnode.mbt).
   Each candidate must still pass the [whole-chart test](../../cad/brep/coupled_cusp.mbt)
   on the original numerator. For x = u − h and transverse distance w,
   the form is −x^(2k) P + x^k Qw + w²R, with P, R and R + wRᵥ
   positive. Bound the sum of the omitted terms using |x| ≤ max(h,1 − h)
   and |w| ≤ 1 before comparing to the weight-adjusted tolerance.
2. **Fit both sides.** Set w = ±|x|^k r. For odd k reverse the
   multiplier on the left before solving in powers of x. Constrain
   the first k + 1 end controls so the two curves have the correct
   contact order. A quintic still has a free far endpoint through
   k = 4. Check each lifted arm against the original gap. During
   [inverse recovery](../../cad/brep/sheet_pcurve.mbt) restore a
   coordinate only through its consecutive constant end controls.
3. **Order and validate.** Compare outgoing tangent, then signed
   curvature. If both tie, the opposing Bernstein hulls of the
   directed first spans can prove the departure order. Ambiguous
   ties still fail. During [trim validation](../../cad/brep/sheet_loops.mbt)
   use whole-arm separation only if every span stays on the required
   side and every interior join clears the tangent. A second contact
   at a knot must still reach the intersection checks.
4. **Change the chart while preserving the part.** Run
   [the native verification](../../scripts/verify_singular.mbtx)
   with `--osculating` and `--eighth`. Write X = 2ru/(1 + (r − 1)u) − 1
   and Y = 2v − 1. Physical coordinates are (5 + 5X, 4 + 4Y,
   2 + gX^(2k) − Y²/2 + skew·Y³). The column weights r^i move
   the contact to u = 1/(1 + r). Cases 0, 4 and 5 have identical
   physical parameters with r = 1, 1.25 and 0.8. Require the same
   saved rim picks and check both sides against independent integration.
   Volume is 80·(2 + g/(2k + 1) − 1/6) mm³ for these panels.

| Chart at 2 mm | Selected roof (mm²) | Selected plane (mm²) | Solid section (mm²) |
| --- | ---: | ---: | ---: |
| Sixth degree, g = 0.25, skew = 0.125 | 7.235039 | 7.129741 | 14.259483 |
| Sixth degree, g = 0.3125, skew = 0.0625 | 8.101518 | 7.925345 | 15.850690 |
| Eighth degree, g = 0.25, skew = 0.125 | 5.830957 | 5.701961 | 11.403923 |

The 12 new examples differed from the area integrals by at most
3.16 × 10⁻⁹ mm². Refining the integration grid from 256 to 512
changed the reference by up to 2.38 × 10⁻⁸ mm². For the 51 prior
plans, 757 of 765 files matched the previous package byte for byte.
Three JSON reports changed numerically by at most 5.69 × 10⁻¹⁴.
Rounding moved 38 DXF coordinate entries by 0.001 mm on paper.
Two SVG sheets and their PDF also changed. Reopening the current
64 drawing sets reproduced all 960 files. Open CASCADE read 63
valid solids. For each of the 12 new panels, replace the source
panel in the assembly with its STEP reimport and repeat the strict
cut. Each retained two loops with no sampled views or sections.
The largest change in section area was 1.11 × 10⁻¹³ mm² or less.
These are checks of the supplied examples.

#### Baseline for two contacts at `b95305b`

For the double panel at 2 mm, write X = 2u − 1 and Y = 2v − 1.
The equation is Y²(1 − Y/4) = (X² − 1/4)⁴. Each side of Y = 0
is monotone in |Y|. Bisect both roots separately and integrate
20 times the sum of their absolute values over X in [−1,1].
Split the integral at ±1/2. Simpson integration with 8,192
intervals gives 3.182966135, 1.333463484 and 3.182966135 mm²,
or 7.699395754 mm² in total. The middle region must remain
selectable even though it never reaches the natural perimeter.

1. Isolate both contacts and keep the six physical arcs. A
   de Casteljau split at u = 0.5 gave two strict solid sections
   of 3.849697877 mm² each. The two sheet divisions reported
   collapsed trims at this split.
2. Preserve implicit endpoint derivatives across artificial
   divisions and reconnect the regular joins. At u = 0.45 the
   two sheet divisions succeeded. The two strict section areas
   were 3.606249248 and 4.093146506 mm². Strict right-view
   visibility failed on both subpanels. The areas were measured
   with display visibility and boundary sections.
3. Require three loops on the unsplit solid, five regions per
   sheet, a stable middle pick, full boundary views and independent
   area checks. Neither exploratory split counts as acceptance.

### Keep the region between two contacts

At `b95305b`, the [two-contact panel](../../fixtures/kernel/double-cut.drawings.json)
failed both the strict section and the surface pair. Splitting the
model through its middle recovered the two halves of the solid cut
but left a collapsed trim. The intact model now exposes six shared
arcs and five regions on each sheet. The two ends of the middle
region are distinct contact points. There is no rim interval to pick.

1. **Identify all contacts first.** For a candidate common tangent,
   find the roots of the original gap restricted to that line. At
   half-spacing 0.375, translating the polynomial to the first tip
   produced a small positive value at the second. Looking for just
   one contact led to a failed fit. Use the roots only to propose
   [strips](../../cad/brep/tacnode.mbt). Within each strip solve
   again for the tip and check its order, direction, omitted terms,
   positivity and monotonicity through the shared endpoint.
2. **Keep the join inside the curve.** Bisect the distance between
   consecutive candidate parameters. At this regular join, constrain
   both spans to one ordinate and slope −Fᵤ/Fᵥ. Bound the adjusted
   spans before lifting. Retain one directed edge per arm between
   physical events. A fourth-order tip uses five of a quintic's
   six controls, so subdivide before imposing a regular end jet.
3. **Rebuild the interior.** In the [saved selection](../../fixtures/kernel/double.sheet-pair.json)
   the side, empty rim and partition count distinguish one island.
   The existing key is sufficient here. Change the distance between
   the tips or the column weights and reopen both single sheets.
   Adding both outer lobes must produce three separate recipes on
   each side. Test a tilted line with exchanged parameter axes in
   [the kernel](../../cad/brep/tacnode_wbtest.mbt).
4. **Recover the side view.** At weight ratio 1.25 the projected
   determinant has multiple stationary lines. Power conversion
   lost a repeated root. Isolate the derivative roots recursively
   with [Bernstein evaluations](../../cad/brep/section_grid.mbt).
   Retain only stations where the full isocurve vanishes and check
   the sign of each intervening cell before emitting a silhouette.
5. **Verify the part and the drawings.** Run
   [the native verifier](../../scripts/verify_singular.mbtx) with
   `--double`. Replace the original panel by its STEP import in
   the assembly. Require three loops in both versions with no
   sampled sections or views.

For physical X and Y in [−1,1], use x = 5 + 5X and y = 4 + 4Y mm.
The roof height is 2 + (X² − a²)⁴/2 − Y²/2 + sY³ mm.
Integrate between the two roots separately on the middle and outer
intervals. The outer regions have the same physical area even when
the parameterization changes. The volume in mm³ is
80·(2 − 1/6 + (1/9 − 4a²/7 + 6a⁴/5 − 4a⁶/3 + a⁸)/2).

| Half-spacing a | Skew s | Middle roof mm² | Middle plane mm² | Solid section mm² |
| ---: | ---: | ---: | ---: | ---: |
| 0.375 | −0.125 | 0.316410 | 0.316409 | 10.169823 |
| 0.500 | 0.125 | 1.333499 | 1.333463 | 7.699396 |
| 0.625 | 0.0625 | 4.070287 | 4.069602 | 7.376113 |

Across six examples, the largest difference from integrated area
was 5.92 × 10⁻¹⁰ mm². Refining the grid from 256 to 512 intervals
changed middle-area estimates by at most 2.23 × 10⁻¹⁰ mm².
Reimport changed the solid sections by at most 4.45 × 10⁻¹⁴ mm².
Open CASCADE read six valid solids. Its adaptive volume integral
differed from the formula by less than 9 × 10⁻¹³ mm³. Replaying the
12 plans and one workbench revision reproduced all 195 files.
All 63 previous STEP files matched `b95305b` byte for byte.
The 64 previous plans reproduced all PDFs, DXFs and SVGs. Fourteen
JSON reports had numeric differences. The largest was a right-view
X coordinate moving from 4.999999997792605 to 4.999999999999998 mm.

### Follow a curved ridge

At `0fe3e89` the [bent panel](../../fixtures/kernel/bent-cut.drawings.json)
failed at 2 mm and 2 + 1/512 mm. The second height already
worked for two sheets. The solid tracer omitted the point output
and consequently disabled the test for isolated extrema.

1. **Find the centre.** Interpolate the unique interior stationary
   ordinate in each sampled column. For degrees two through five,
   test that the transverse derivative vanishes along the entire
   candidate in [Bernstein form](../../cad/brep/tacnode.mbt).
   Intersect the centre with the gap, refine each proposed contact
   and verify its local slope and order. Each strip must still pass
   the bounds on the entire domain. On a curved centre the first
   controls of an arm use the degree-elevated centre controls.
   Evaluating the centre at control abscissas changes the curvature.
2. **Check a change of speed.** A fractional-linear substitution
   can turn the polynomial centre into a rational one. If the
   original solve fails, prove the complete Bezier net has weights
   proportional to rⁱsʲ and the height field has the same weights.
   [Lift in the polynomial chart](../../cad/brep/tangent_graph.mbt).
   The inverse trims still belong to the source sheets.
3. **Keep a point separate from area.** When tracing a crossing
   spline face, use the existing definite Hessian bounds, residual
   and normal checks for an isolated extremum. Retain witnesses
   only after the trace succeeds. [Body::section_with_contacts](../../cad/brep/plane_section.mbt)
   returns loops and isolated contacts. The original section
   function continues to return loops. [The report](../../cad/scene/boundary_sections.mbt)
   adds `contacts` only when present. An isolated point contributes
   no edge, hatch crossing or area. This does not enumerate all
   vertex, rim or coplanar contacts of a solid.
4. **Rebuild the same assembly.** Use a new output directory
   for each run. The second command reads the results of the first.

```sh
moon run scripts/verify_singular.mbtx "$run/package/bin" "$run/bent" --bent
moon run scripts/verify_ridge.mbtx "$run/package/bin" "$run/bent" "$run/levels"
```

For D = X² − a² replace Y with W = Y − D/8 in the previous height
equation. At a = 0.5 and s = 0.125 the flat area between contacts
remains 1.333463484 mm². The normal surface area changes to
1.333498960 mm². The roof integral includes the derivative of W
at fixed Y. The volume changes to 147.554903545 mm³.

| Offset in mm | Material loops | Isolated contacts | Reference area in mm² |
| --- | ---: | ---: | ---: |
| 1.99 | 1 | 0 | 15.384083654 |
| 1.9999 | 1 | 0 | 8.020025911 |
| 1.999999 | 1 | 0 | 7.709852337 |
| 2 | 3 | 0 | 7.699395754 |
| 2.000001 | 3 | 0 | 7.692012268 |
| 2.0001 | 3 | 0 | 7.472923355 |
| 2.001953125 | 2 | 1 | 5.753771012 |
| 2.01 | 2 | 0 | 4.668523310 |
| 2.1 | 2 | 0 | 0.727225832 |

At a positive offset Δ from 2, integrate only where
|X² − 1/4| ≥ (2Δ)^(1/4). Use squared distance to each square-root
end. All nine cuts passed on the source and STEP import. The
largest area difference divided by the 10 mm footprint was
1.89 × 10⁻⁸ mm or less. This mean width error does not bound
pointwise position. At the peak the point was (5, 3.875,
2.001953125) mm, with source `double/top` on the authored part
and `step/261` on this import. Both lost middle picks required
reselection. The remaining flat regions totalled 5.753771064 mm².

Across six bent panels the area checks at 2 mm differed from
integration by less than 5.91 × 10⁻¹⁰ mm². Open CASCADE read six
valid solids with adaptive volume differences below 1.28 × 10⁻¹²
mm³. Rebuilding 31 drawing plans reproduced 465 files. For the
13 previous two-contact plans, nine JSON reports had numeric
differences below 4.82 × 10⁻¹⁴. The other 186 files matched.
For the 64 earlier plans the same 14 reports as before differed
from `b95305b`. The PDFs, DXFs and SVGs all matched.

### Separate arms on a rational ridge

For [the varying-scale panel](../../fixtures/kernel/splay-cut.drawings.json)
let D = X² − a², m = D/8, W = (1 + m)Y − m and
z = 2 + D⁴/2 − W²/2 + sW³. At 2 mm the two contacts have
different tangents. The stationary ordinate m/(1 + m) is
rational even with unit weights. At `f35c7d4` both sheet
division and boundary section failed here.

1. **Find a separator.** Use the two positions and slopes to
   propose a cubic Hermite polynomial in the original coordinates.
   In this example it reduces to Y = m, where W = m². This is
   inside the two arms except where they meet. A different surface
   can put the same interpolant outside both arms.
2. **Verify each strip.** In coordinates x measured from a
   contact and w measured from the separator, test the coefficients
   of −x⁴P + x²Qw + w²R. The linear term may be nonzero. Require
   positive P, R and R + wR_w on their respective domains.
   This makes the gap divided by w strictly increasing on each
   side. The [original gap](../../cad/brep/coupled_cusp.mbt)
   determines both arms. Check each completed trim on the surface.
   If the support and gap have the same removable weights, try
   this interpolation in the polynomial chart to reproduce the
   same spans when only the parameter speed changes.
3. **Measure independently.** Solve for both widths in W and
   divide their sum by 1 + m. Include that same factor in the
   area element and differentiate at fixed physical Y for the
   sloping face. Integrate the volume using the exact transverse
   moments E(W²) = (1 + m)²/3 + m² and
   E(W³) = −m(1 + m)² − m³. Check the three lobes individually,
   including the region without a rim.
4. **Change the section.** Run from the repository root with a
   packaged build and new output directories.

```sh
moon run scripts/verify_singular.mbtx "$run/package/bin" "$run/splay" --splay
moon run scripts/verify_ridge.mbtx "$run/package/bin" "$run/splay" "$run/levels" --splay
```

At a = 0.5 and s = 0.125, six seams divide each sheet into
five regions. The middle area is 1.370202766 mm² on the plane
and 1.370237261 mm² on the roof. The three section loops total
7.330275257 mm². At 2.001953125 mm the two outer regions
total 5.368644300 mm². The middle becomes an isolated point
at (5, 4 − 4/31, 2.001953125) mm. Its two old region keys
require repair. The witness remains separate from the hatch.

Across six panels, changing spacing, skew and parameter speed
gave a maximum area difference below 4.94 × 10⁻¹⁰ mm² against
integration. Open CASCADE read all six solids as valid. Adaptive
volume measurements differed from the analytic values by less
than 7.40 × 10⁻¹³ mm³. The section DXF on page 2 matched at
weight ratios 1, 1.25 and 0.8, both before and after import.
At nine heights on the original and imported panels the largest
mean width difference was below 1.96 × 10⁻⁸ mm. The 31 earlier
plans from `f35c7d4` reproduced all 465 files byte for byte.

### A third transverse branch

In [this panel](../../fixtures/kernel/spur-cut.drawings.json)
W = Y and s = 0.6. At D = 0 the equation for the 2 mm section
has a double root at Y = 0 and a simple root at Y = 5/6.
The upper two roots meet at Y = 1/(3s) on both sides of the
panel. Following only the two closest roots would lose the
return over the centre. At `2f6cd31` strict section and sheet
division both refused this example.

1. **Separate the contact arms locally.** Apply the same sign
   and coefficient checks in a narrower transverse band. Keep
   the two contacts as vertices. [Trace the remaining cells](../../cad/brep/local_cusp.mbt)
   on both sides of the band using derivative bounds. Match
   incoming and outgoing ends only at artificial cuts. A path
   can also leave and return to a single contact. The
   [knot insertion test](../../cad/brep/local_cusp_wbtest.mbt)
   checks that its far branch and two loose arms survive. Recover
   the parameter of the opposite point on the closed return in
   [coordinate projections](../../cad/brep/arrangement.mbt) and
   reject a point strictly inside the loop.
2. **Follow the straight rim.** At 2.1 mm the upper boundary
   has two fourth-order contacts. Split the regular graph at
   both vertices. Constrain the control hull first, then check
   the residual over each complete span. Use the side on which
   the curve departs from a straight edge to order the half-edges.
   For the [UV wires](../../cad/brep/sheet_loops.mbt), require
   a strict interior control on every span and verify all joins.
3. **Rebuild the selection.** At 2 mm five seams divide each
   sheet into four regions. Two of the regions have no original
   rim. Their signs distinguish them. At 2.1 mm there are three
   seams and still four regions, all incident on the rim. Both
   old middle picks must be reported missing. After selecting
   the three material regions on each side, the roof area is
   1.772368312 mm² and the plane area is 1.703614154 mm².
4. **Measure along both axes.** At 2 mm split the physical X
   domain at the contacts and the turn. Bracket all three
   transverse roots separately and integrate each region with
   and without the surface slope. For the height sweep, integrate
   instead along Y. Solve (X² − 1/4)⁴ ≥ Q, with
   Q = 2(z − 2) + Y² − 1.2Y³. Split the integral at Q = 0,
   1/256 and 81/256. The checks share no fitted seam data.

```sh
moon run scripts/verify_singular.mbtx "$run/package/bin" "$run/spur" --spur
moon run scripts/verify_ridge.mbtx "$run/package/bin" "$run/spur" "$run/spur-levels" --spur
```

| Height in mm | Material regions | Holes | Isolated points | Area in mm² |
| ---: | ---: | ---: | ---: | ---: |
| 1.94 | 1 | 0 | 0 | 52.782960 |
| 1.95 | 1 | 2 | 0 | 49.925836 |
| 1.9999 | 1 | 1 | 0 | 16.577084 |
| 2 | 2 | 0 | 0 | 16.245606 |
| 2.0001 | 2 | 0 | 0 | 16.008375 |
| 2.001953125 | 1 | 0 | 1 | 14.096499 |
| 2.01 | 1 | 0 | 0 | 12.231463 |
| 2.1 | 3 | 0 | 0 | 1.703614 |
| 2.11 | 4 | 0 | 0 | 1.245348 |

For six panels, including a reflection and two changes of
parameter speed, the largest area difference from the finer
integral was below 1.27 × 10⁻¹⁰ mm². Doubling the integration
resolution changed the measurements by up to 1.92 × 10⁻⁹ mm².
Open CASCADE read six valid STEP solids with adaptive volume
differences below 5.41 × 10⁻¹³ mm³. Across the nine heights
on both the authored and imported panels the largest area
difference divided by the 10 mm footprint was below
1.71 × 10⁻⁸ mm. Rebuilding the 31 previous drawing plans
from `2f6cd31` reproduced 465 files byte for byte.

#### Isolated quartic contacts

At `cc33e49` the strict cut at 2 − 1/(54s²) mm failed. The two
holes shrink to isolated points where the Hessian is singular.
At a separate middle maximum the solid section retained a point
but the open sheets rejected a collapsed trim. The two operations
now share the following checks.

1. **Locate and classify.** Keep ordinary definite extrema on
   the Hessian path. With one definite transverse direction,
   inspect both subdivision walls and propose interior contacts
   using derivatives of the stationary ridge. In local coordinates
   x along the ridge and w measured from its tangent, factor the
   signed numerator as x²ᵏ P + xᵏ w Q + w² R. Bound the discarded
   terms over the actual cell and require R ≥ r > 0 and
   4rP − Q² > 0 throughout. A negative determinant can describe
   two genuine branches. [Test both signs and orders four, six
   and eight](../../cad/brep/flat_extremum_wbtest.mbt). Confirm
   the point and normal on the original supports before merging
   witnesses from neighbouring cells.
2. **Preserve the regular seam.** At a stationary UV coordinate,
   [recover its tangent from the spatial curve](../../cad/brep/sheet_refit.mbt).
   Verify each complete fitted span against its lift. Subtract the
   first pole before forming X′W − XW′ for each rational extremum.
   This leaves the derivative unchanged and removes cancellation
   caused by large common coordinates. The test for a collapsed
   trim still applies.
3. **Rebuild the source and the import.** Repeat the two `--spur`
   commands above. At the added minimum, the material includes
   one loop of area 52.056999 mm² and no holes. The contacts
   are at (2.5, 56/9) and (7.5, 56/9) mm with upward normals.
   At the middle maximum the contact is at (5, 4) mm with a
   downward normal. Neither contact type contributes perimeter.
   Check each saved source name and integrate the area along Y.
   At the minimum, evaluate Q as −1.2(Y − 5/9)²(Y + 5/18) to
   avoid cancellation inside the fourth root.
4. **Restore the edit.** On each open sheet the single seam
   leaves two regions. An obsolete choice cannot transfer to
   the point. After selecting A2 and B2, the minimum gives
   52.349148 and 52.056999 mm². The maximum gives 14.331618 and
   14.096499 mm². Three undos restore the original pair in
   [the workbench](NATIVE_WORKBENCH.md). At 1.948559670782093 mm
   the gap is still unresolved. Strict preview refuses the
   revision, automatic preview names the sampled part, and
   the last applied drawing remains downloadable.

Rebuilding 31 plans from `cc33e49` kept all 31 PDFs, 186 SVGs,
186 DXFs and 31 plans byte identical. Fifteen visibility reports
changed. The assembly view of the reflected STEP panel lost a
final visible interval on edge 5 with a chord of about 2 × 10⁻¹¹ mm.
Other matched endpoint coordinates moved by at most 1.72 × 10⁻¹¹ mm.
All non-visibility fields, including the sections, were unchanged.

### Check the roof against its floor

1. **Reproduce the lost edit.** At r = 0.8 the lowest height in
   the control net is −0.1484375 mm. The roof itself clears the
   datum by 0.527906 mm. In this family the minimum is on y = ±1.
   Multiplying the height derivative by q⁴ leaves a quadratic.
   The [independent check](../../scripts/verify_singular.mbtx)
   evaluates its interior roots and both endpoints.
2. **Bound the complete surface.** Keep the quick positive hull
   test. If that fails, [subdivide the rational support](../../cad/nurbs/bounds.mbt)
   in the direction of greatest height variation. A low sample rules
   out a pad. Acceptance requires a lower bound above the modelling
   tolerance. Unresolved clearance remains a refusal. Construction
   and subsequent graph Booleans use the same decision. A
   [dish test](../../cad/brep/datum_clearance_wbtest.mbt) checks the
   volume, a common solid, an interior minimum and inserted knots.
3. **Move the plane.** Open the generated plan
   `singular/12.drawings.json`. The panel fills 80 mm² at 0.5 mm.
   Two sides recede at 0.6 mm, leaving 79.739661 mm². At 2 mm the
   section has a tip and covers 13.097857 mm². Undo restored the
   previous downloads byte for byte. The case r = 0.69 clears all
   four corners yet reaches −0.121120 mm between them. At r = 0.4
   a corner reaches −7.765625 mm. Both failed before STEP output.
4. **Reopen the solids.** All 13 positive cases reopened with six
   faces, twelve edges and no topology errors. Integrate height over
   the footprint using the average of y² across the width and 8192
   Simpson intervals in u. At r = 0.8 native volume, STEP readback
   and the integral all give 134.934896 mm³. Open CASCADE 7.9.3
   read one valid solid per file. Sampling 4097 stations on each
   oriented edge found a maximum gap below 1.8 × 10⁻¹⁴ mm. Its
   Gauss–Kronrod volumes at requested tolerance 10⁻¹² differed from
   the independent integrals by less than 6.3 × 10⁻¹³ mm³ on this set.

### First contact inside a hollow handle

Start with a 100 mm long handle and a 40 × 2 × 100 mm plate. A
section through the two ends looks identical before and after
the edit. The change that closes the bore occurs in the middle.
Run the [five revisions](../../scripts/verify_handle_clearance.mbtx)
with a fresh output directory.

```sh
moon build cmd/native_cad --target native --release
cad=_build/native/release/build/cmd/native_cad/native_cad.exe
mkdir -p .tmp
out=$(mktemp -d .tmp/handle-XXXXXX)
moon run scripts/verify_handle_clearance.mbtx "$cad" "$out/handle"
```

1. **Constrain the shape.** Loft three seven-edge sections at
   Z = 0, 50 and 100 mm. Four rational arcs have radius 8 mm.
   The two cubic shoulders meet horizontally at the thumb guide.
   The bottom follows the plate at Y = −8 mm. Build the seven
   longitudinal guides from the same datums. The script encodes
   those relationships in the fixture generator. The serialized
   assembly contains two independent solids.
2. **Find first contact.** Lower the middle point of the thumb
   guide from Y = 4 to 2 mm and update its incident curves.
   At X = 0, Z = 50 both normals are parallel to Y, so the
   remaining gap there is `10 − 2d` mm. At `d=5` the old
   check against the parent skin accepted both offsets, even
   though they meet at Y = −3 mm. At 5.001 mm the overlap is
   smaller than the 0.005 mm fitting tolerance.
3. **Check the fitted walls.** Apply [wall separation](../../cad/brep/wall_contact.mbt)
   to the entire offset ring in [the sleeve operation](../../cad/brep/normal_skin.mbt).
   The adjacent pieces of a smooth join can share their rail.
   Other cells need positive separation. Report the first
   unresolved pair with generated names. Both failed revisions
   identify `hollow/inner/handle/wall/2` and
   `hollow/inner/handle/wall/6`. Neither writes a STEP solid.
   The [regression](../../cad/scene/parallel_wbtest.mbt) also checks
   5.001 mm and compares the repaired warm and fresh bodies.
4. **Recover and deliver.** Lift the guide 1 mm and keep the
   requested thickness. Reuse wall 2 for the drawing detail.
   Compare history from A to B and from B to E. All 28 faces,
   56 edges and 28 vertices retain references. The first edit
   modifies 28 entities and the second modifies 78. All 26 plate
   entities remain unchanged. Each materials table has one resin
   handle and one steel plate of 8,000 mm³.

| Revision | Guide Y mm | Wall mm | Centre gap mm | Grip mm³ | Assembly mm³ in Open CASCADE |
| --- | ---: | ---: | ---: | ---: | ---: |
| A | 4 | 4.99 | 2.02 | 57500.8905770 | 65500.8905770 |
| B | 2 | 4.99 | 0.02 | 57849.3636732 | 65849.3636682 |
| C | 2 | 5.00 | 0 | Contact | — |
| D | 2 | 5.01 | −0.02 | Overlap | — |
| E | 3 | 5.01 | 0.98 | 57860.5349941 | 65860.5349938 |

Each accepted assembly reopened as two objects in MoonMold and
one valid root in Open CASCADE. The largest grip volume difference
on native STEP import was below 2 × 10⁻¹⁰ mm³. The largest assembly
difference with the external reader was below 5.03 × 10⁻⁶ mm³.
Inspect sheet 2 at Y = −2.5 mm. B cuts material at the centre of
the recess. E shows the clear centre again. At Y = −3 mm the
bottom wall alone fills E's section. The three PDFs passed qpdf
and rendered in Poppler. Nine SVGs parsed and nine DXFs passed
ezdxf audit. The sections are sampled review views.

#### Move the recess between the sample rows

Run the isolated handle series in a second directory. The script
checks the reported wall names on every refusal and requires a
STEP solid for every successful edit.

```sh
moon run scripts/verify_handle_clearance.mbtx "$cad" "$out/stations" --stations
```

Move the middle station to 40, 43.5, 47.9, 50, 55.1, 56.4 and
60 percent of the length. For fractional station `t` and minimum
height `y`, set the two end heights to `y+4(8−y)t²` and
`y+4(8−y)(1−t)²`. The natural cubic guide keeps its minimum and
horizontal tangent at the new station. Repeat A, B, E and the
2 µm clearance case at 4.999 mm. All 28 isolated handles passed
independent STEP validation and rewrite. The largest volume
difference was 0.000151 mm³ rounded up. At each station the
5, 5.001 and 5.01 mm cases with Y = 2 required repair at the same
pair of walls. These checks address the fitted ring. The
[remaining offset limits](#limits) still apply.

### Contact at a sleeve opening

One sloping lip can strike an opposite wall even when the two inner
walls clear each other. In the section at X = 0, measure z into the
part from the narrow end. The stock runs along y = h/2 + pz and
y = −h/2 − qz. For p > q > 0 and pq > 1, the lower offset of depth
d starts at (z, y) = (dq/s, −h/2 + d/s), where s = √(1 + q²).
The upper closing segment follows y = h/2 − z/p and extends farther
in z. Substitution gives contact at **h = d(1 + q/p)/s**. For
p = 1.1 and q = d = 1 this is 1.34993113 mm rounded. The previous
wall-only check exported STEP both here and 0.001 mm below contact.

1. Traverse the [four bands](../../cad/brep/normal_skin.mbt) in order
   around the material cross section. Keep the circumferential
   direction consistent and close both cycles. Run the existing
   [cell checks](../../cad/brep/wall_contact.mbt) before sewing.
2. At a radial join the two straight segments can run at different
   speeds. Match directed endpoints and prove opposite interiors
   in a common projection. A corner tangent plane is a candidate
   separator only if the complete control hulls clear it.
3. Reproduce with a new output directory.

```sh
moon run scripts/verify_handle_clearance.mbtx "$cad" "$out/rims" --rims
```

Seven choices of slopes and depth, both ends, five gaps each.
At the start alternate homogeneous scales 4 and ¼. At the end
reverse the taper. All 42 positive cases exported, including an
extra 0.000001 mm in h. At contact and below, all 28 refused
before STEP, naming inner wall 6 and closing wall 2 at the
correct end. Open CASCADE read and rewrote all 42 positive
cases with one valid root each.
Maximum absolute volume difference was below 0.000184 mm³.
The stock sleeve exchange stayed byte-identical.

### Grip revision across the pipeline

Start from [the sleeve](../../fixtures/kernel/sleeve.scene.json). Set the
detail on the finished grip to the face `hollow/start/handle/wall/0`.
The earlier `handle/start` was removed by the opening and correctly
fails to resolve. Keep a section fraction of 0.5. For B change X on the
third spine pole from 24 to 21 mm and wall thickness from 1.5 to 1.8 mm.
Reuse the same detail pick. Run `exchange`, `import-step` and `drawings`
for each revision.

Use `history` first from the solid grip to A and then from A to B.
The first transition deletes the two end faces and generates twelve
faces, including the new detail reference. The second maps all 16
faces, 32 edges and 16 vertices one to one. Four edges and four
vertices are unchanged. The detail face is modified in place.

| Revision | Overall X mm | Native volume mm³ | STEP reopened mm³ | Open CASCADE mm³ |
| --- | ---: | ---: | ---: | ---: |
| A | 43.494 | 11503.2709161 | 11503.2709161 | 11503.2709047 |
| B | 43.595 | 13567.4851183 | 13567.4851183 | 13567.4850667 |

Each independent read returned one valid root. Both two-page PDFs
passed qpdf and were rendered with Poppler. All four SVGs parsed
and all four DXFs passed ezdxf audit without fixes.

### Limits

Section cuts, hatching and fallback projections use the display at
density 64. Each plan has a single section direction and either a shared
offset or a fraction per part. General non-isoparametric silhouette
tracing, complete geometric tolerancing and Unicode sheet text remain open.
See [face controls](#geometric-controls-on-freeform-parts) for the
supported design annotations. Named dimensions and signed limits are
tabulated. The sheets carry no fabrication authority.
Existing exchange callers retain their lightweight all-trim SVG.
Use the separate drawings command when a paginated review is needed.
