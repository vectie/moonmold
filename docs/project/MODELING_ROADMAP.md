# From direct edits to reusable models

Baseline [v18](DIRECT_MODELING.md). Build independently in MoonBit. The
authoritative model consists of editable operations, stable references
and engineering geometry. Rendering, measurements and export are derived.
A failed edit leaves the last accepted revision usable.

## Delivery order and gates

1. **Shared regions.** Let one solved sketch feed several additive,
   subtractive and intersection operations. Each owns its material
   choices, workplane and depth. Verify independent selection, one
   upstream dimension edit, stale selections, replay and duplication.
2. **Assembly clearance.** Evaluate placed solids in their actual frames.
   Distinguish separation, touch, volumetric overlap and unresolved
   cases. Show witnesses and recompute after moving or editing either
   part. Include a shaft inside a bore with overlapping bounds.
3. **Selected edges.** Persist edge picks and treatment dimensions,
   rebuild adjacent supports and trims, and report broken chains. Verify
   chamfers and rounds on changing stock and after prior face edits.
   Exercise blends at junctions, repair after changes and curved supports.
4. **Model history.** Navigate sketches, solids, direct edits, features
   and assembly changes together. Inspect earlier states and revise
   inputs with downstream diagnostics. Confirm undo, redo and reopen.
5. **STEP input.** Parse geometry, placement, units and topology into
   editable, validated parts. Preserve provenance. Test real exchange,
   independent selections, edits after import and export/reimport.
   Report unsupported records before acceptance.

Track freeform surface editing and automatic repair of complex rounds
alongside edge work and STEP interoperability. Testing planar blocks
alone cannot substantiate either capability.

## 1. Shared regions in editable design v19

[Open the example](../../fixtures/geometry/shared-link.design.json) and
[edit the centre distance](../EDITABLE_DESIGN.md#reuse-sketch-regions).
The compile session takes the solved arrangement of an earlier sketch
on this part. A reuse layer stores its producer and cell keys. Solved
points and cells are transient. Each operation can choose an independent
plane, direction, height or associative end condition.

A browser run applied a 2 mm pad to the 628.319 mm² left ring and a
2 mm cut to the 263.894 mm² right ring, changed the span to 90 mm and
reopened the same scene bytes. A duplicate changed to 76 mm without
changing the original. A Chinese touch run deselected a circle and
restored it with sketch undo. Kernel-backed workbench tests compare
volumes across three spans and check stale cells, missing producers,
mixed records, rollback and intersection.

## 2. Solid clearance

**Mates → Check solids** compares every pair of regenerated occurrences
at the pose under review. The report orders overlaps by common volume,
then lists unresolved pairs, contacts and gaps. **Check range** repeats
the solve at 13 joint positions and compares the moving subtree to the
stationary parts. This on-demand analysis leaves the journal unchanged.
The drag diagram and the initial AI plan warning still use stock boxes.

[Body::clearance](../../cad/brep/clearance.mbt) consumes two placed
boundaries. For parallel prismatic solids it reconstructs material between
cap events. A two-dimensional Boolean gives the common section and
integration over shared depth gives its volume. Minima combine the axial
distance and actual line or arc trim distances. This covers holes,
counterbores, blind floors and added bosses. For skew polyhedra the
kernel evaluates planar intersections and vertex-face and edge-edge
minima. Full spheres use a closed-form lens volume. For other curved
pairs, a gap needs matching global separating bounds and witnesses, or
a positive common body must be constructed. Failure stays unresolved.
This does not prove clearance between samples or assess manufacturing
tolerances.

[Kernel tests](../../cad/brep/clearance_wbtest.mbt) switch the order
of both solids and check witness separation, contact and volume. The
[stand](../../fixtures/adjustable-stand.design.json) uses 104 moving
versus stationary comparisons. The tested travel has no interference,
no unresolved pairs and a minimum positive gap of 0.5 mm. Desktop Chrome
also tested two plates in overlap, at contact and 8 mm apart. The Chinese
touch flow exercised both checks and applied a revised pose.

## 3. Named edge treatments in v20

[Try the three-edge corner](../../fixtures/geometry/corner.design.json).
The [line solver](../../cad/brep/blend.mbt) offsets the two support
traces on each face, intersects neighbouring rails and rebuilds loops.
A radius produces a cylindrical strip, an oblique end produces an
elliptical trim, two adjoining strips meet at a mitre and compatible
three-way rounds share a sphere. [Circular rims](../../cad/brep/blend_rim.mbt)
continue through the seam and connect a coaxial cylinder and plane
with a cone or torus. Inside rounds add material at a reentrant corner.

The kernel retains the pre-treatment body and the producing steps.
Additional compatible equal-size edges can rebuild their common junction.
A later support move, taper or diameter edit regenerates the affected
finish from the base. Only the named operations travel in the file.
Conflicting setbacks, missing supports, intersecting trims and unsupported
junctions can block a rebuild. There is no general variable-radius or
freeform blend repair.

[Tests](../../cad/brep/blend_wbtest.mbt) include all twelve box edges,
a bore, a shaft, concavity and subsequent edits. STEP export checks the
sphere and cylinders after a stock resize. Chrome checks a rejected
oversize radius, selection changes, replay, and a touch chamfer.

## 4. Model timeline

[Changes](../EDITABLE_DESIGN.md#model-timeline) joins the live producer
list for the selected occurrence with the ordered design journal. The
picker and timeline share the same editor callbacks. A historical action
describes a change. Editing opens the current definition with its current
downstream consumers. Selecting a revision instead restores the whole
design through replay, projection and review. The furthest redo snapshot
provides skipped intermediate revisions. Chapter boundaries remain intact.

The browser trial compares the complete saved design after r3 → r1 →
r2 → redo, changes a driving dimension after undo, checks the new parent
digest, then inspects an archived chapter. Touch selects the source
sketch. The stand and fit-box exercises edit a mate and stock from the
same panel.

## 5. Editable STEP in v21

[Open a plate, change its bore and export it](../EDITABLE_DESIGN.md#edit-a-step-solid).
Keep the Part 21 source and its digest. A reload parses the same source
and replays the normal geometry and placement operations. A single cached
serialization avoids parsing the same original twice during opening.
Every replay gets a fresh mutable model.

1. [Read Part 21 values](../../cad/scene/step_syntax.mbt), resolve units,
   frames, curve trims, bounds and shell orientation. Preserve face numbers.
2. [Sew a closed solid](../../cad/brep/import.mbt). Split a complete wall
   with a repeated seam into two connected patches. Validate incidence,
   trim support, mass properties and the ability to project a display.
3. [Expand occurrence paths](../../cad/scene/step_placement.mbt). Emit
   one independently selectable component per placement. Compile the
   same typed input through the native and workbench paths.
4. Store subsequent edits in the design. Generate STEP on demand from
   the reviewed native scene. An analytic failure prevents exchange.

The [plate](../../fixtures/geometry/plate.step) and [two occurrences](../../fixtures/geometry/plate-pair.stp)
were generated independently with the Open CASCADE 7.4 STEP writer
through opencascade.js 1.1.1 in a temporary test directory. Both use a
40 × 30 × 6 mm block cut with a radius 4 mm cylinder. The second file
places the same definition at z = 0 and 14 mm. The headers have fixed
timestamps. No external geometry library is used by the application.

Chrome edited the bore to Ø10, saved the design and reproduced the
same scene on reopen. Open CASCADE read the browser's exported file as
one valid shape with volume 6728.761101961531 mm³. The pair had an 8 mm
gap and both occurrences retained 6898.4071052553745 mm³ across native
export and reimport. The four [surface pairs](../../fixtures/surface-pairs.scene.json)
retained volumes within 0.000001 mm³. [Regression cases](../../cad/scene/step_read_wbtest.mbt)
also cover rotation, unit scaling, unsupported surfaces and malformed input.

The supported subset is listed in [Native scene](../NATIVE_SCENE.md#step-input).
Feature history starts at the imported boundary. Original mates, sketches,
material specifications and source CAD feature trees are not inferred.

## What to prioritize after v21

[Implemented in v22](TOPOLOGY_REPAIR.md) for the first priority below.
The repair path covers witnessed descendants, mixed-radius square
corners and interrupted rounds at complete through bores. It reports
unresolved geometry before acceptance. General freeform junctions and
continuous motion remain open.

The comparison is against the MoonBit port. Its [feature inventory](https://github.com/bobzhang/solidcraft.mbt/blob/1b197968d4761364c674c164e6c174843701f52a/README.md#L292-L301)
includes a broader range of surface operations and sheet-metal tools.
Its [STEP reader](https://github.com/bobzhang/solidcraft.mbt/blob/1b197968d4761364c674c164e6c174843701f52a/README.md#L111)
covers multiple application protocols. Its [known limitations](https://github.com/bobzhang/solidcraft.mbt/blob/1b197968d4761364c674c164e6c174843701f52a/README.md#L385-L444)
include interrupted rounds and motion. These are author reports. The
MoonMold measurements above were run here.

1. **Make changes survive topology changes.** A moved hole can split
   a face and invalidate a downstream round and mate at once. Show
   the first ambiguous reference, the affected consumers and a local
   replacement preview. Test mixed radii, a bore approaching a fillet,
   recovery, undo and reopen. A plausible but wrong reattachment fails.
2. **Extend actual surface coverage.** A common rational spline surface
   representation would support imported shapes, local pole editing and
   further blends. Start with independent trimmed surfaces and compare
   bounds, volume, normals and seam continuity across STEP round trips.
   Test trimming, stitching and thickening before specialist commands.
3. **Find the first contact along a movement.** A small obstacle can
   fit between the current 13 samples. Test a collision entirely between
   two sample poses, with witnesses at the first contact. Retain an
   unresolved interval whenever separation cannot be established.
4. **Build specialist workflows against real parts.** Start with one
   bent bracket. Require the hole location and developed length to
   survive a thickness edit, folding and unfolding before expanding
   into a larger sheet-metal toolset.

## Exact geometry compilation and downstream work

See the [v23–v29 phases and checks](EXACT_GEOMETRY.md) for the
post-v22 comparison, compiler coverage and remaining scope.
