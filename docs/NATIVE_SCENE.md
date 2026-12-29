# Native scene builds

MoonBit evaluates a finite solid model, validates each component and
renders orthographic views with the CPU rasterizer. Run these commands
from the repository root with fresh output directories.

```sh
moon run --target native cmd/workbench -- build fixtures/habitat-a.json out-habitat
moon run --target native cmd/workbench -- build fixtures/tower-b.json out-tower
moon run --target native cmd/native_cad -- scene out-habitat/model.scene.json rebuilt-habitat
```

The [native workbench](project/NATIVE_WORKBENCH.md) also accepts exact
scene JSON and supported STEP parts. For building plans it converts
centred boxes and cylinders. It preserves the input for review. Reference
image validation, operator receipts and older interactive workflows
described below apply to the [earlier release](https://github.com/vectie/moonmold/tree/c108707).

## Open sheet pairs

The [crossing example](../fixtures/kernel/crossing.sheet-pair.json)
is a `moonmold.sheet-pair.v1` document. Fields `first` and `second`
hold independent Sheet recipes in millimetres. Omit `keep_first` and
`keep_second` until the user chooses a piece. Each optional field
takes a complete key from the corresponding partition.

```sh
moon run --target native --release cmd/native_cad -- sheet-divide \
  fixtures/kernel/crossing.sheet-pair.json division.json
```

The `moonmold.sheet-division.v1` report contains the following data.

| Field | Meaning |
| --- | --- |
| `division.seams` | One spatial edge per branch together with directed `first` and `second` parameter curves. |
| `division.first_imprints`, `division.second_imprints` | Zero-based indices into `division.seams` for branches with material connected around them on that side. Both arrays are omitted when both are empty. |
| `division.touches` | Isolated contacts with a world-space `point` and a unit separation `normal` towards the first sheet. |
| `division.tangencies` | Tangent intervals, each with the spatial `edge` and two directed parameter curves in the same format as a seam. |
| `division.overlaps` | Connected shared areas with `area_mm2` and paired boundary `loops`. Each loop is an array of edges with the same three representations. |
| `division.first`, `division.second` | Arrays of regions with `area_mm2`, original-chart `loops`, a suggested `label_uv` and a structural `key`. |
| `first`, `second` | Selected Sheet recipes, or null when unselected or unresolved. |
| `repair_first`, `repair_second` | True if the corresponding saved key failed to resolve. |

Save the document with the two choices to edit both sides together.
A selected recipe has the form
`["Divide", first, second, use_second, key]`. It replays both inputs,
then resolves one region on the requested side. Pass that recipe to
`sheet-face` for an open sheet report or embed it in `SheetSkin` with
an explicit signed distance and fitting tolerance. A missing key
rejects that dependent operation. The original pair can still be
inspected and reselected while a regular shared section exists.
The workbench's [two-sheet editor](project/NATIVE_WORKBENCH.md#intersect-open-sheets)
also produces these files.

For multiple regions use [the strips example](../fixtures/kernel/strips.sheet-pair.json).
In `moonmold.sheet-pair.v2` both keep fields are required arrays of
distinct keys. Use `[]` for no selection. The workbench writes an
original v1 document in v1 form whenever both selections fit that
format. A v2 document keeps its version.

`sheet-divide` returns `moonmold.sheet-division.v2` for a v2 pair. The
`division` and repair flags retain their meanings. Each of `first` and
`second` contains `missing`, `components`, `recipes` and total `area_mm2`.
Each component holds its keys, loops and area. Components and recipes
correspond by position in partition order, independent of pick order.
Any missing key suppresses all outputs for that side and sets its repair
flag. The opposite side can still resolve.

In the [short pair](../fixtures/kernel/short.sheet-pair.json), the
second recipe wraps the original surface in `["Trim", base, 0.2, 0.8, 0, 1]`.
Its section divides B and terminates inside A. Both report versions
use the same imprint convention. The result on A has one region with
`key.side` zero. Its shared curve remains in the pair for replay.
Only separating sections contribute new boundaries to `sheet-face`
or lateral walls to a skin. A seam index is local to one report.
Keep region keys for editing.

Contact arrays are optional on both versions of the division report.
Each is omitted when empty. Contact geometry can coexist with cuts.
For example, [a repeated branch](../fixtures/kernel/grazing.sheet-pair.json)
has one contact curve, no seams and one selectable region per input.
Save the original pair to reproduce contacts. Only material boundaries
are exported by `sheet-face`. Overlap area is reported separately and
does not reduce either input's area. A disjoint pair still fails to
divide. See [scope and checks](project/FREEFORM_TO_DELIVERY.md#distinguish-contact-from-a-cut).

- The v2 report includes a top-level `shared` recipe only for a single
  connected overlap between two nonperiodic charts. Its form is
  `["Shared", first, second, holes]`. Both sources are complete sheet
  recipes. The nonnegative integer counts interior loops. Rebuilding
  the recipe recomputes the intersection and rejects a changed hole
  count, independent islands or a lost patch. This selects all common
  material, independently of `keep_first` and `keep_second`. Use it
  with `sheet-face` or `SheetSkin`. The native workbench serves it at
  `/shared.sheet.json` when available. See the [worked example](project/NATIVE_WORKBENCH.md#use-the-shared-sheet).
- `["Keep", first, second, use_second, keys]` requires exactly one
  edge-connected component. It can drive a `SheetSkin`. A single region
  continues to use `Divide`.
- A disconnected result uses a `moonmold.sheet-set.v1` envelope with
  fields `schema`, `pair` (the complete construction) and `second`
  (a boolean selecting the side). Opening it in the workbench restores
  both charts. `sheet-face` evaluates the indicated side and emits
  `moonmold.sheet-faces.v1` with `faces` and total `area_mm2`. Empty or
  unresolved selections cannot supply a face set.

### Periodic sheet results

For a pair involving a periodic support the division includes
`first_axis` and `second_axis`. Zero means ordinary UV. With axis 1,
reduce the reported U modulo one and keep V. With axis 2, a reported
point (u, v) maps to original parameters (1 − v, u modulo one).
Apply the same mapping to each evaluated point of a section or loop.
Keep rational controls on the continuous cover. Wrapping each control
individually would change the curve. Label points are already in the
unit square.

The [sector](../fixtures/kernel/sector.sheet-pair.json) reconstructs
a bounded support in local coordinates. The [sloped ring](../fixtures/kernel/sleeve.sheet-pair.json)
stays closed around the axis. `sheet-face` reports an ordinary face for
a narrow sector and `moonmold.sheet-faces.v1` for a ring or a sector
that needs several charts. These faces belong to one connected sheet.
Use `sheet-charts` to inspect
which edges belong to the chart cut. Only physical rims generate
thickness walls. The label `/band` in a division diagram identifies a
generated winding boundary. Rebuild it from the reported recipe.

With both parameter directions closed, a complete sheet or a sheet
with [local openings](../fixtures/kernel/double-port.scene.json)
that fit between two cuts in each direction uses four regular charts.
If a trim crosses a cut, each connected region in the tile gets its
own chart. Several entries may share a window, and empty tiles are
omitted. `sheet-charts` returns
`moonmold.sheet-charts.v2` for this case. Each chart has `axis = 3`
and a `window` of [u₀, v₀, Δu, Δv]. Map a local point (u, v) to
(u₀ + u Δu, v₀ + v Δv) and reduce each coordinate modulo one.
The `start` field alone gives only u₀. An empty source string marks
an internal chart edge. `loop/port/0` marks a real edge of the
opening. Open and singly closed inputs retain their v1 output.
An edge split at a cut repeats its source label on each fragment.
The [spiral port](../fixtures/kernel/spiral-port.scene.json) spans
1.5 turns in U and more than one in V. Keep its continuous UV
coordinates. Setting its sole loop's `outer` to true retains the
plug. Projected self-contact and overlapping holes are rejected.

Use `sheet-divide` with the [two rings](../fixtures/kernel/ring-pair.sheet-pair.json)
to cut a surface closed in both directions. For `first_axis` or
`second_axis` equal to 3, keep the two coordinates of the original
support. Display all integer translates that meet the unit square.
Reduce both coordinates modulo one only when evaluating the support.
In a region with an empty outer name, the unit square stands for the
whole support. Its edges and the two links of a `/band` are internal.

In the workbench select A1 and B2, then move B by −2 mm in Z. Each
selected area should grow from 684.293 to 861.325 mm². Save the pair
to retain both selections. For programmatic replay copy each complete
`key` to its own `keep_first` or `keep_second` array. A change of
winding direction can require reselection even with the same number of
pieces. One isolated nonseparating turn appears in the imprints. A plane
supporting an untrimmed ring along a smooth interior knot may give a
contact curve without a cut.

See also the [raised control net and saddle](../fixtures/kernel/raised-saddle.sheet-pair.json)
and [perforated diagonal band](../fixtures/kernel/pierced.sheet-pair.json).
The linear rim editor for axis 3 expects one U V pair per line,
including the last point of each winding rim. A closed outline still
connects the last point to the first automatically.

To derive a winding section, supply a closed sleeve and
a transverse sheet. [Twisted-rule](../fixtures/kernel/twisted-rule.sheet-pair.json)
and [tapered-cut](../fixtures/kernel/tapered-cut.sheet-pair.json)
both use `Turn` and `Rule`. The two profile endpoints set the rim radii.
A `Net` with two columns can carry independent rational rims on a
shared basis. [Barrel](../fixtures/kernel/barrel.sheet-pair.json)
uses a quadratic profile with a middle control at radius 14 mm.
The actual radius there is 12 mm. A bowed tool uses a three-row
`Net` with the same rail knots and weights on each row. The centre
row is displaced twice the requested bow. No boundary is supplied. For the periodic
support, the first coordinate of each reported UV trace can span
several turns. Reduce it modulo one only at evaluation. Preserve the
reported coordinate and parameter order for joining and clipping.
The [window](../fixtures/kernel/window.sheet-pair.json) pairs a
`Turn` with a quadratic-by-linear `Net`. Its two seam edges close a
single window. The [refined net](../fixtures/kernel/window-knots.sheet-pair.json)
places four knot lines tangent to this loop. Keep the same piece keys
when replacing the net. These contacts with parameter lines leave
the two sheets transverse. The [quartic window](../fixtures/kernel/quartic-window.sheet-pair.json)
uses a degree-four radial profile. A width knot meets the loop where
its first three transverse derivatives vanish. The two retained patches
measure 22.191 and 22.793 mm². The [degree-ten window](../fixtures/kernel/degree-ten-window.sheet-pair.json)
keeps the same width knot. The first nine derivatives across that
line vanish at the turn. Its two interior areas are 23.965 and
25.230 mm². The [degree-fourteen window](../fixtures/kernel/degree-fourteen-window.sheet-pair.json)
rotates the cutter and retains the width knot. Its opening measures
24.352 mm² on A and 25.916 mm² on B. A full height knot through
the stationary point leaves both region selections intact. Keep
the original knot vectors and control points in the editable pair.
In the [cross pipe](../fixtures/kernel/pipe.sheet-pair.json)
both inputs are `Turn` recipes. Both UV traces may extend beyond
one period. Their turns need not agree. Preserve both first coordinates
when saving the division. Reduce each periodic coordinate separately
for surface evaluation. The seam count reports edges. A hole can
have several edges. Check each side's imprints and retained loops.
See [construction limits](project/FREEFORM_TO_DELIVERY.md#follow-a-section-through-a-reversal).

To draw a [spiral strip](../fixtures/kernel/spiral.sheet-pair.json)
use `Bound` with one named outer loop. Its last endpoint must equal
the first in continuous UV. A side may advance several turns before
another side returns. Keep the other parameter strictly between the
support rims. The loop must stay simple when projected onto the
support. The same rule applies to a named inner loop. A hole may be
written an integer number of turns away if it lies inside the projected
outline. A contact with a translated copy is invalid. To edit the
outline, retain its source pair alongside any exported solid.

To supply the rims yourself, use [`["Band", support, lower, upper]`](../fixtures/kernel/folded-band.sheet-pair.json).
For a support closed in one direction, each rim
is a nonempty, connected array of rational curves in the **original**
UV coordinates with Z = 0. Both advance one turn from first to last
point, with equal transverse coordinates at those endpoints. Advance
U for a U seam and V for a V seam. Order the two rims by increasing
transverse coordinate. They can double back and start at unrelated
phases. They must be simple and disjoint even across period copies.
The kernel owns the two chart connectors. Omit them from the input.
For openings, wrap the band in `Bound` and supply named inner loops.

On a doubly closed support, use the same operation with a shared
integer displacement (p, q) from the start to the end of each rim.
It must be nonzero with coprime components. A vertical turn can
use (0, 1), a diagonal (1, 1) and a coil (2, 1). The transverse
coordinate is pV − qU. Supply the lower rim first, then its upper
neighbour on the same continuous cover. For the
[pierced diagonal band](../fixtures/kernel/diagonal-belt.scene.json)
both rims advance by (1, 1) and V − U is −0.125 and +0.125.
An opening can straddle a diagram cut. It must miss both physical
rims and lie inside the selected band. Entries starting with
`band/` identify physical rim segments. Keep the full recipe
alongside STEP for [opening recovery](project/FREEFORM_TO_DELIVERY.md#cut-through-both-parameter-seams).

The [perforated sleeve](../fixtures/kernel/perforated.sheet-pair.json)
retains named holes through a second cut. In a v2 pair, use the single
selected recipe from `first.recipes` as the next `first` and a shifted
or replacement cutter as `second`. Clear both selection arrays. Reverse
the roles to keep B. A retained `Divide` refers to its original inputs
and key. Subsequent cutter edits affect the new cut independently.
Declare new holes with `Bound` on the active input and fill an existing
hole by name with `Restore`. A hole crossing a chart limit is one loop.

## Analytic exchange

Use the [example scene](../fixtures/compiler.scene.json) or download
`model.scene.json` from a review. Give each export an empty destination.

```sh
moon run --target native --release cmd/native_cad -- exchange \
  fixtures/compiler.scene.json .tmp/plate-exchange
```

- `model.step` contains named, placed solids in mm. A single product holds
  the engineering occurrences. It carries the result, without feature history,
  mates, colors or a parametric assembly tree.
- `part-N.brep.json` contains the oriented boundary and the incidence
  references for occurrence N. The schema is `vectie.moonmold.brep.v1`.
  STEP, the drawing and the boundary use the same placed geometry.
- `part-N.svg` projects trim edges into world XY and XZ. Nominal bounds
  and circular edge annotations are in mm. These are review views without
  hidden-line removal, print scale, machining sequence or tolerances.
- `exchange.json` (`vectie.moonmold.exchange.v2`) records object ids, materials,
  boundary and drawing paths, volume, area, centroid and centroidal inertia at
  unit density. The original bytes are in `model.scene.json`. Presentation-only
  objects stay in the source and are excluded from exchange and history.

The [MoonBit kernel](project/BREP_KERNEL.md) supports planar, cylindrical,
conical, spherical, toroidal and profile extrusion surfaces. Its Boolean
operators keep the analytic paths for parallel profiles, planar solids
and known conic sections. The [spatial path](project/SURFACE_BOOLEAN.md)
intersects trimmed supports, including unequal or skew cylinders.
Try [the cross drill](../fixtures/cross-bore.scene.json) or
[four surface pairs](../fixtures/surface-pairs.scene.json).
In a boundary table, `Trace` is a fitted intersection with 3n + 1
control points. Every consecutive group of four, advancing by three,
is a cubic Bézier span. STEP encodes the edge as a single cubic B-spline.
Only authored lines, arcs and Béziers are valid profile inputs.
Branch fits are checked numerically. Singular contacts, coincident
supports and some combinations of trims remain outside the solver.
An unsupported live operation stops exchange before files are written.

For ordinary review, inspect each object's `geometry.kind` in
`scene-manifest.json`. For `brep` the object volume and dimensions come from
the boundary. `mesh_volume_mm3` describes the derived mesh at the chosen
density. For `polygon`, `geometry.reason` identifies the unavailable boundary
and only polygon measurements are available. Keep the editable journal for
revisions. Neither form of measurement extends the study allowlist.

### Persistent references

Compare two saved scenes, including after a cold restart. For example, apply
a change to a copy of the [kernel fixture](../fixtures/brep.scene.json), then run

```sh
moon run --target native --release cmd/native_cad -- history \
  fixtures/brep.scene.json .tmp/revised.scene.json .tmp/history.json
```

The `vectie.moonmold.topology-history.v1` report pairs objects by occurrence
id. Each compared object lists face, edge and vertex changes. The local
`before` and `after` slots index the corresponding boundary tables of
each export. Store the `reference` as a whole. Use `Body::catalog(id)` and
`Catalog::resolve(reference)` on regeneration. An absent, merged or
non-unique match requires a new choice. Anonymous secondary operands cannot
be bound persistently. A new occurrence id denotes a different object.

## Source and representation boundaries

`model.scene.json` retains the exact input to the CLI. Its schema is
`vectie.moonmold.native-scene.v1`, `vectie.moonmold.native-scene.v2` or
`vectie.moonmold.native-scene.v3`.
Units are `mm` and the coordinate frame is
`z-up-right-handed`. For example

```json
{
  "schema": "vectie.moonmold.native-scene.v1",
  "units": "mm",
  "coordinate_frame": "z-up-right-handed",
  "objects": [
    {"id":"housing","material":"blue","rgb":3368601,"presentation_only":false,
     "shape":["Rounded",120,70,15,4,32]}
  ],
  "views": [
    {"name":"front","width":640,"height":480,"eye":{"x":1,"y":-2,"z":1},
     "up":{"x":0,"y":0,"z":1},"hide":[]}
  ]
}
```

Use 1–128 uniquely named objects and 1–4 named cameras. The eye is a
direction toward the viewer. The rasterizer fits visible geometry and uses
depth testing and 2×2 supersampling. Views are 64–2048 pixels per side with
at most two million pixels each. A scene allows 6,000 shape nodes, depth 48
and at most 500,000 triangles.

| Shape tag | Arguments in order |
| --- | --- |
| Box | Width, depth, height from the lower corner |
| Cylinder | Bottom diameter, top diameter, height, segment count. XY centered at Z=0 |
| Rounded | Width, depth, height, corner radius and segment count. XY centered at Z=0 |
| Loft | Two matching counterclockwise horizontal rings of XYZ points |
| Move | XYZ offset and child |
| Transform | Rigid frame with x, y, z and origin vectors, then child |
| Cut | Base and a list of cutters |
| Join | List of solids |

Every component must have positive volume and pass closure and winding checks.
The report records any numerical gap repairs. These checks do not establish
assembly clearances, physical behavior or manufacturing suitability.
Overlapping component envelopes remain separate. Do not sum their volumes
as a union. `presentation_only` objects appear solely in the requested PNGs
and source, outside the 3MF, colored GLB, STL and assembly bounds. GLB uses
metres and Y-up. The 3MF and STL use millimetres and Z-up. STL part numbering
uses the original zero-based object index. The final `scene-manifest.json`
records object topology, volumes, assembly bounds, byte counts and CRCs.
The building adapter adds `input-plan.json` and `native-evidence.json` with
SHA-256 identities, input references and an explicit digital-only claim.

## Authored curves in v3

Version 3 adds three forms. Earlier editions reject them at any nesting
depth. All coordinates, including control points and radius vectors, are
XYZ objects. The [fixture](../fixtures/brep.scene.json) contains complete
examples.

| Tag | Arguments in order | Meaning |
| --- | --- | --- |
| Feature | Stable producer id, child | Scope a generating operation. Use distinct ids within one object and retain them across edits. |
| Extrude | Ordered profile, height | Extrude an XY loop at Z = 0 along +Z. |
| Revolved | Ordered profile, degrees, display sectors | Revolve a radius/height loop clockwise about Z. The supported meridians are lines and circular arcs generating spheres or ring tori. |

Each profile entry is `[curve_id, curve]`. Use stable, unique ids and
connect each endpoint to the next start, including the last to the first.
The three forms of curve are `["Line", start, end]`,
`["Arc", center, u, v, radians]` and
`["Bezier", start, handle1, handle2, end]`. An authored arc sweeps from
`center + u` towards `center + v` with perpendicular equal-length radius
vectors and positive span below one turn. Split a circle into two arcs.
Cubic handles are absolute. The scene compiler preserves curve ids through
placement and clipping. Unsupported freeform operations remain explicit
polygon targets.

## Section constraints in v3

The [driven sweep](../fixtures/kernel/driven-sweep.scene.json) and
[round end](../fixtures/kernel/driven-arc.scene.json) use
`["Sectioned", plans, child]`. The child must be a `Freeform`
construction with `Through`, `Spine` or `GuidedSpine`, or a
`SpatialSweep`. An unconstrained source keeps its original shape.
The same feature name supplies the resulting walls and caps.

Each plan has a unique `station` from the existing parameter list,
`free` variables and `rules`. Use equal seam counts. A directed edge
and its start vertex share a one-based index. A variable is a pair
such as `["X",2]`, `["Y",3]` or `["Size",2]`. Size is the signed
rise of a circular arc to the left of its chord. A new profile drawn
with rules uses counterclockwise winding. Coordinates are local to
the section plane. The supported solver limits are 96 vertices,
96 variables and 96 rules per plan.

Use the [planar rule contract](../cad/sketch/rules.mbt). For example,
`{"kind":"Length","a":1,"b":0,"axis":0,"value":10}` drives line 1.
Set unused numeric fields to zero. Distances are in mm and signed
angles in degrees. Symmetry uses an axis edge. Exact rational arcs
from the editor can use radius and tangency rules. General rational
edges retain their knots and weights as endpoint displacements are
interpolated over their control points.

In a configuration change on a named feature, use
`["SectionConstraint",1,2,12]` for the second rule at t = 1 and
`["PathConstraint",2,18]` for the second path rule. Only a rule
with a numeric dimension admits an override. The configuration
retains the input points. Solve before generating the solid and
export only the derived geometry in STEP.

## Reference sections in v3

Inside the named feature of the [offset passage](../fixtures/kernel/offset-passage.scene.json),
replace its complete construction with
`["Stations",[0.175,0.375,0.82],construction]`. Keep the original
construction intact. It may be a through loft, spine, guided spine,
spatial sweep, a sectioned or coupled version, or the complete
`Passages` or `IndependentPassages` group. All loops share the list.

Supply strictly increasing parameters inside (0, 1) distinct from
all driver positions. Remove the wrapper for an empty list. Nesting
is invalid. A reference carries no curve, solver seed or edge ID.
Compilation validates the list and uses the underlying construction
unchanged. The editor evaluates each reference on the current walls.
The editor also shows parameters owned by other contours. Direct
profile edits promote changed rows. Editing section rules or links
holds explicit intermediate references on that contour as solver
anchors. Rows used in constraints also become drivers. A promoted
parameter leaves the shared list. Other contours
can still display it from its owner's source. A guide can carry a
knot between sections without adding any driving profile. See the
[editing example](project/NATIVE_WORKBENCH.md#insert-a-reference-section).

## Blind passages in v3

On a named inner contour of `IndependentPassages`, wrap the full
local profile source in
`["Blind", {"from_start":true, "station":0.375}, inner]`. See the
[twisted example](../fixtures/kernel/blind-passage.scene.json).
A true flag opens the first end and retains the inner walls on
[0, t]. A false flag opens the last end and keeps [t, 1]. The
parameter t always runs from the first profile to the last and
must lie strictly inside (0, 1). It measures neither millimetres
nor distance along the curve. Remove the wrapper to open both ends.

Place section rules and links inside the wrapper. Stations outside
the retained interval still shape the fitted wall. A floor must be
planar and clear of every other wall. The path, outer profile and
other contours retain their own fits. A blind floor is named
`feature/passage/key/floor` under the feature's normal scope.
Use `["Floor", 0.6]` on `sweep:bore1` in a size row to move an
existing floor. It cannot create a new floor or switch the opening.

## Through passages in v3

Use `["IndependentPassages", outer, [[key, inner], ...]]` inside a
named feature for independent station sets. The existing
`["Passages", outer, [[key, inner], ...]]` keeps its common grid
and requires identical station lists. The two forms have distinct
compiler keys. Tables and assembly guide overrides preserve the
input form. In the workbench, new passages and applied profile edits
use the independent form. Saving or adding a reference alone
preserves the input form. The first change of fitting method on an
older sweep can shift a fitted wall, so compare both deliveries.
Undo restores the old model and its shared fit.

The [two-hole loft](../fixtures/kernel/twin-passages.scene.json) has
a driven slot and a semicircular end. The [curved tube](../fixtures/kernel/bent-passage.scene.json)
uses a single spatial sketch and a two-edge circular opening.

- The outer source is a through loft, spine, guided spine or spatial
  sweep. Each inner source is a local `Freeform(Through)`. Either
  can carry a `Sectioned` or `Coupled` wrapper. Each loop owns a
  strictly increasing set of drivers from 0 to 1. Interior stations
  may differ. Solve and fit the contours independently on a shared
  path. A sweep stores the path, axis, twist and fit tolerance once.
- Supply at least one inner contour. Keys are distinct scene IDs
  within this feature. Each loop has independent seam correspondence,
  weights and optional guides. Orient each counterclockwise along
  the path. The compiler reverses the inner material boundary.
  Both end faces must be planar with disjoint openings strictly
  inside the outer loop. Through passages cannot nest or split.
- The existing feature name addresses the outer profile. Use
  `feature:key` for a passage, for example `loft:bore1` with
  `["SectionConstraint",1,2,4]` changes the last width to 4 mm.
  Keep addresses unique. A through loft can bind assembly edges
  to the outer guides and to each inner set. The section solve
  must preserve the complete driven rails. Sweep-local guides do
  not accept world-space edge links.

Keep the scene or configuration table for future edits. STEP
represents one solid, with one face per wall and two shared caps.

## Coupled sections in v3

The [linked sweep](../fixtures/kernel/linked-sections.scene.json)
uses `["Coupled", plans, links, child]`. Plans and the permitted
child constructions follow [section constraints](#section-constraints-in-v3).
A station without a plan contributes fixed geometry. Use
`Sectioned` when removing the last link if any plans remain.

Each link has two exact station parameters `first` and `second`,
one-based seam indices `a` and `b`, a `metric`, a nonzero `scale`
and an `offset`. `Length` measures straight edges, `Radius` measures
recognized circular arcs and `Chord` uses the two edge endpoints.
`X` and `Y` refer to the start vertex in its section frame. The
residual is B − scale × A − offset in mm. `Turn` measures the
signed angle between directed straight edges, with scale 1 and
offset in degrees from −180 to 180. At most 96 links can participate.

The [solver](../cad/sketch/coupling.mbt) evaluates both stations
in the same iteration. Either may have movable coordinates.
Each local rule can contribute multiple residuals. A dependent,
satisfied link is reported by its one-based index. A conflict
prevents construction. In a size row use `["LinkScale",1,1.5]`
and `["LinkOffset",1,2]` for the first scalar link, or
`["LinkAngle",1,15]` for a turn. An absent link or a setting
incompatible with its metric invalidates the row.

## Face and edge operations in v3

`["Direct", producer, face, edit, prefix]` evaluates the complete preceding
solid, including cuts, before resolving the face. The editable design
binds the occurrence. Its compiler converts the primary and any secondary
face to the local occurrence `part` for the native instruction. Placement
wraps the result. An offset of 5 mm is encoded as `["Offset", 5]`.
See the [typed operations](../cad/brep/edit.mbt) and
[supported intersections](project/DIRECT_MODELING.md).

An unresolved face or unsupported trim fails analytic evaluation. Rendering
cannot recover that failure by moving triangles. Keep the v18 design for
the revision log, editable fields and any accepted assistant suggestion.

An edge target in the same instruction takes `["Fillet", radius, more]`
or `["Chamfer", setback, more]`. The third field lists additional edge
references on the same local occurrence. Use an empty array for one edge.
For a [closed intersection of spline faces](project/NATIVE_WORKBENCH.md#round-a-spatial-intersection)
one witnessed edge selects its complete wire for a constant-radius
fillet. A moved station must still identify a single directed interval
on one closed path. Save the original `Direct` instruction to retain
both the sharp stock and the editable radius. The derived STEP carries
the resulting band geometry.

For an [open intersection](project/NATIVE_WORKBENCH.md#round-an-open-intersection)
the same instruction with one witnessed edge applies to its contiguous
chain between planar terminations. The stock includes any earlier cut.
See the [editable stock](../fixtures/kernel/open-rim.scene.json) and
[edge witness](../fixtures/kernel/open-rim.pick.json). A later change
between an open chain and a loop needs review in the workbench. Named
fragments of the same producers are candidates for explicit reselection.

If a pole edit splits or merges the selected round's path,
the [workbench](project/NATIVE_WORKBENCH.md#repair-a-split-round) can
stage a new witness on a complete loop with the original face owners.
Applying a preview saves that witness and the edited stock together.
Removing the round keeps its edited operand. A later `Cut` retains all
its tools and replays on the new stock. Outer `Move`, `Transform` and
`Feature` instructions remain in order. Candidate numbers belong
only to that draft. Scene and STEP downloads use the last applied model.

The editable design requires at least v20 for these operations. A
[witnessed pick](project/TOPOLOGY_REPAIR.md) requires v22. Its optional
`reference.witness` holds `point`, `direction`, `role` and `restricted`.
The first two are vectors in part coordinates. The point uses mm.
The direction is a unit vector. The flag keeps a pick made among
siblings dependent on trim membership. A missing witness keeps strict
name resolution. The Direct operation and operands keep their existing
order.

## Section operations in v2

Version 2 accepts the original forms and the four tags below. Version 1
rejects these tags, including inside a transform or boolean. A profile
ring is a counterclockwise array of 3–256 XYZ points with no repeated end.
For a different working frame wrap the form in `Transform`.

| Tag | Arguments in order | Meaning |
| --- | --- | --- |
| Blend | Lower and upper horizontal rings | Pair corresponding samples, split warped sides and cap both ends. Equal counts and positive height are required. |
| Revolve | XY ring at Z = 0, degrees, sectors | X is radius, Y is axial height. Rotate clockwise around +Z viewed from above. A full turn shares its seam. |
| Sweep | XY ring at Z = 0, array of 2–64 XYZ stations | Transport the section from the first tangent along an open polyline. Miter adjoining spans. |
| Common | Left solid, right solid | Keep their volumetric intersection. An empty result cannot be exported as a component. |

Revolutions allow 0.01–360 degrees and 1–256 sectors with at most 90
degrees per sector. Sweeps and revolutions allow up to 8,192 sample
positions per operation. Blends check seven intermediate rings. Sweeps
check local folds. These checks do not prove global separation in a
self-approaching rail or continuous validity between samples.

The scene retains the evaluated section samples. Keep the v13 design
to recover editable curves, reference identities and driving dimensions.

## Integrations

- MCP exposes `moonmold_native_building` with the existing bounded request
  fields. The default CLI command is `build`, with `native-build` as an
  alias. These paths never probe Blender.
- Flow uses `native-building`, input `moonmold-building-plan-v1`, output
  `moonmold.native-building-result.v1`, and authority `workspace-mutation`.
  The one input must match the ordered artifact digest. Attestation checks the
  retained draft and artifact identities without regenerating missing evidence.
- The building adapter accepts native requests only. Unsupported .blend
  files and provider-specific proof requests are rejected. Existing evidence
  keeps its original classification. No project conversion is performed.
- Package the standalone native CLI and the Node layout/drawing clients with
  `moon run scripts/package_native_scene.mbtx -- /Users/kq/moonsuite/development/dependencies/<fresh-directory>`.
  Supply the package as a whole. The consumer pins the SHA-256 of
  `scene-runtime.json`, then verifies each listed file before use. A different
  compiler, host or source revision may change the digest. Review the new
  runtime before updating a pin. The consumer never imports sibling source.
- Compare an old and a regenerated console layout with
  `moon run scripts/compare_console_layouts.mbtx -- ORIGINAL.layout.json REBUILT.layout.json`.
  This checks ordered IDs, world bounds and signed volumes for STL instances.
  It does not compare surfaces point by point. R1 label artwork is flagged
  separately and subject to the same bounds and volume checks.

## Degree-limited sheet exchange

Use this command for a reader limited to degree 25. Supply one
engineering object containing an editable sheet skin, sewn spline
sheet or imported spline body. Use a fresh or empty output directory.

```sh
moonmold-native-cad sheet-step fixtures/kernel/degree-ten-plug.scene.json delivery
moonmold-native-cad recover-sheet delivery/source.scene.json delivery/exchange.step faces.json
```

- `source.scene.json` retains the exact input bytes. Continue editing
  this source. Ordinary `model.step` exports keep the original lift.
- `exchange.step` is a derived copy with separate spatial and UV
  checks. It can change spline degree, knots and control points.
  If the fit, shell or parameter curves fail validation the command
  stops before creating a delivery.
- `report.json` uses `moonmold.sheet-step.v1`. The degrees are maxima
  over spatial edges and surface axes. The [reduction estimate](project/FREEFORM_TO_DELIVERY.md#send-a-high-degree-window-to-a-second-kernel)
  in `bound_mm` covers the change to the fitted model. Check the
  original offset tolerance and the receiving reader independently.

## STEP input

Run the native tool on a closed model and inspect the exact scene.

```sh
moon run --target native cmd/native_cad -- import-step fixtures/geometry/plate-pair.stp evidence/generated/step-import
moon run --target native cmd/native_cad -- exchange evidence/generated/step-import/model.scene.json evidence/generated/step-exchange
```

Use fresh output directories. The import contains the retained
`source.step`, scene and review artifacts. The v3 shape
`["Imported", faces]` takes [typed faces](../cad/brep/import.mbt).
A face number survives as `step/402` or, for a split periodic wall,
`step/402/0` and `step/402/1`. A new STEP file assigns new entity numbers.
Use the editable design to keep existing references.

- One Part 21 DATA section, a consistent length unit and radian angles.
  SI and explicit length conversions are normalized to millimetres.
- Closed manifold and faceted solids, oriented void shells, polygon
  loops and oriented edges. Supports include planes, cylinders, cones,
  spheres, ring tori, compatible linear extrusions and clamped rational
  tensor surfaces. Boundaries include lines, circles, ellipses and
  clamped B-splines with positive weights.
- A [complete periodic wall](project/FREEFORM_TO_DELIVERY.md#move-one-occurrence-of-a-closed-spline-part)
  can have two closed rational rims and a repeated seam. The reader
  supports one closed direction with a clamped active interval,
  including one inactive knot beyond either end. It checks seam
  coincidence and both p-curves before sewing two half surfaces.
  Try `import-step fixtures/kernel/occt-periodic-pair.step pair`.
  Save `pair/assembly.json` for edits to the two placements. Run
  `exchange-assembly pair/assembly.json placed` to export both
  occurrences with a single part definition.
- A [doubly closed rational face](../fixtures/kernel/occt-double.step)
  may enclose the whole solid. The reader checks both pairs of seam
  rows, their weights and the directed wire. Half cuts in each
  parameter produce four patches with source suffixes 0 through 3.
  Run `import-step fixtures/kernel/occt-double.step ring` to inspect
  this case. General trimmed one-face tori remain outside this path.
- On spline faces, [verified parameter curves](project/FREEFORM_TO_DELIVERY.md#recovering-a-curved-trim-on-a-coupled-surface)
  travel alongside their 3D edges. The reader normalizes UV coordinates
  using the file's surface knots. Independent cubic fits have a sampled
  consistency check. The spatial boundary remains authoritative.
  For [independently fitted spatial edges](project/FREEFORM_TO_DELIVERY.md#recovering-independently-fitted-edges),
  sheet recovery can align different knot partitions and speeds.
  Each fitted interval must satisfy a whole-curve distance bound.
  Recovery still checks the oriented surface, region and unique owner.
  To [compare two STEP copies](project/FREEFORM_TO_DELIVERY.md#comparing-two-fitted-step-bodies),
  run `import-step first.step first`, then
  `recover-sheet first/model.scene.json second.step map.json`.
  This read-only comparison takes one spline-only body on each side.
  The map links face slots in these two revisions. Use the original
  thickness recipe for `restore-sheet`.
- Rigid placements expressed by item-defined transformations between
  shape representations expand to independent occurrences. The native
  limits apply, including 128 objects and 4,000,000 scene characters.
- Open shells, mapped items, unclamped periodic splines, mixed coordinate
  units and unresolvable boundaries are outside this path. The reader
  ignores descriptive metadata. It does not recover design constraints
  or certify a manufacturing process.
