<img align="right" src="assets/moonmold.svg" width="88" height="88" alt="MoonMold" />

# MoonMold

[中文文档](README_CN.md)

> **Domain pack · early digital-model alpha.** Read the
> [product contract](docs/PRODUCT_CONTRACT.md) for representation truth,
> native CAD evidence, authority limits, and release gates.

The [design compiler](docs/project/DESIGN_COMPILER.md) reuses unchanged
geometry across edits. The [MoonBit boundary kernel](docs/project/BREP_KERNEL.md)
tracks face, edge and vertex references through those edits. The
[surface Boolean examples](docs/project/SURFACE_BOOLEAN.md) show how an
unequal cross drill survives a second cut and STEP export.
Use [Pick geometry](docs/EDITABLE_DESIGN.md#pick-geometry) to inspect a
face, edge or vertex and attach a profile or mate. Resize the plate in
[this example](fixtures/geometry/topology.design.json) to see the boss follow
the centre of its top face.

Try the [five modeling workflows](docs/project/MODELING_ROADMAP.md).
For a native example, edit a [weighted spline pad](fixtures/kernel/weighted-pad.scene.json)
or a [bent bracket and frame](fixtures/kernel/workshop.scene.json).
The [geometry guide](docs/project/EXACT_GEOMETRY.md) covers STEP,
thickness edits, flat patterns, cut lists and supported surface operations.

Change the box height in the [clipped crown](fixtures/kernel/trimmed-crown.scene.json)
to move a closed trim. The [two-surface example](fixtures/kernel/trimmed-pair.scene.json)
uses different UV coordinates for the same edge. See the
[intersection and STEP checks](docs/project/FREEFORM_TRIMMING.md).

Open the [curved insert](fixtures/geometry/curved-insert.design.json).
On part one, choose **Model → Edit profile → Edit L1**. Change
**L1 P5 X %** from 17 to 18, preview and apply. On part two, inspect
both G2 joins. The first follows two cubic segments including the moved
point. See [how the curve is recovered](docs/project/FREEFORM_TO_DELIVERY.md#changing-the-bend-and-the-partition-together).

Open the [split insert](fixtures/geometry/split-insert.design.json).
On the second part, **Model → Edit profile** shows one G2 join
across two edges of L1. Select the first part, edit L1 and choose
**Remove last**. Apply the revision to merge the two edges. The
[linked interval](docs/project/FREEFORM_TO_DELIVERY.md#following-a-trim-through-a-split)
still spans the same side. Use **Add point** to split it again.

Open the [linked insert](fixtures/geometry/linked-insert.design.json).
Select the first part and choose **Model → Edit profile → Edit L1**.
Set both **L1 P1 X %** and **L1 P4 X %** to 12. Preview and apply.
The second part follows the widened opening. Try **Restore L1** to
see which reference needs repair, then **Trim again L1** to recover.
See [how the two parts rebuild](docs/project/FREEFORM_TO_DELIVERY.md#following-a-cut-on-a-solid).

Open the [trim blend](fixtures/geometry/transition.design.json) and
select **Edit profile**. Tap the seam on sheet 2. Change **Trim bow %**
from −12 to −8 and check the gap, angle and curvature at both ends.
Try **Reverse interval** once to see the crossed starts. Reverse it
again to recover. **Source sheets** accepts an open sheet saved from
another design. Only the [transition](docs/project/FREEFORM_TO_DELIVERY.md#blend-independent-trim-edges)
receives thickness.

Open the [wrapped sleeve](fixtures/geometry/sleeve.design.json) and
download `model.step`. In **Edit profile** use **Check STEP copy** to
locate L1 on the exported faces. Change **L1 X %** from 105 to 95.
The opening moves across the seam. Checking the old file again
shows the mismatch. Keep the opening fixed and try
[splitting one face](docs/project/FREEFORM_TO_DELIVERY.md#recovering-an-opening-after-a-face-split)
or [moving the seam](docs/project/FREEFORM_TO_DELIVERY.md#changing-the-partition-on-both-sides).
The second copy has 12 faces instead of 14. L1 still selects one opening.
The same check handles [extra surface beyond a trim](docs/project/FREEFORM_TO_DELIVERY.md#changing-the-support-beyond-the-trim)
when the retained surface and its edges can be verified.
Try the [slanted crown](fixtures/kernel/slanted-crown.scene.json) and
[its second crop](fixtures/kernel/recropped-crown.scene.json).
All four margins change. The [six face references](docs/project/FREEFORM_TO_DELIVERY.md#recovering-a-curved-trim-on-a-coupled-surface)
survive in both directions. If another writer [refits the spatial edges](docs/project/FREEFORM_TO_DELIVERY.md#recovering-independently-fitted-edges),
recovery checks the complete curves and the retained surfaces.
You can also [compare two fitted STEP copies](docs/project/FREEFORM_TO_DELIVERY.md#comparing-two-fitted-step-bodies)
without the original design. An ambiguous match still requires repair.
Restoring an opening requires its editable recipe.

Open the [two-opening panel](fixtures/geometry/panel.design.json)
and choose **Edit profile** → **Restore L1**. The smooth outline L2
stays cut. Change X2 Y2 to 10 mm, then **Trim again L1**. Drag the
oval by its centre. Use negative normal thickness to put the wall
on the other side. For a new part, select **Trimmed sheet** on a
rectangular profile. See the [sheet recipe and measured limits](docs/project/FREEFORM_TO_DELIVERY.md#restoring-a-single-sheet-loop).

Open the [spline sweep](fixtures/geometry/spine.design.json),
[multi-section loft](fixtures/geometry/stations.design.json) or
[network pad](fixtures/geometry/network.design.json) in the profile
editor. Drag the centre of the network to change both crossing curves.
In the [overlapping pads](fixtures/geometry/overlap.design.json), edit
the second network and choose **Inspect surface contact**. Change X1 Y2
from 10 to 9.5 mm and inspect again to see a point become an arc.

Open the [slotted part](fixtures/geometry/recut.design.json) and
choose **Edit profile** → **g3 · Extrude** → **Workplane**.
Change **Move X** from 19 to 26 mm. Preview the solid and apply the
revision. The slot clears the intersection of the two curved tops.
The square hole stays in place.

In the [split pad](fixtures/geometry/raise.design.json), edit
**g1 · Network pad** and change X3 Y2 from 11 to 11.2 mm. Choose
**Replace pick** → **Inspect at saved X, Y** to see where the right
face moved. Confirm with **Use datum** or cancel to leave the pick
unresolved. The native [inclined bore](fixtures/kernel/tilted-bore.scene.json)
shows a cut at the intersection of two spline surfaces.

Open the [saddle](fixtures/geometry/saddle.design.json), edit the
profile and choose **Inspect surface contact**. Change X2 Y2 from
10 to 9.5 mm to separate the two curves. Restore 10 mm and inspect
the four-way junction at (24, 15, 10). See the
[solid and exchange checks](docs/project/FREEFORM_TO_DELIVERY.md#four-branches-at-a-saddle).

With g2 selected, set **Result** to **Choose regions**. Tap the label
in the upper left or choose **g2 · upper** for Region 1. The four
regions each project to 360 mm². Switching just this one raises the
volume from 13,680 to 14,040 mm³. Preview, apply and reopen the design.
Changing X2 Y2 to 9.5 mm merges two regions. Two choices survive.
Choose the surface for the region marked **?** and select **Confirm
regions**. Restore 10 mm and choose the two new regions independently.
**Fixed points** keeps a selection at its original XY coordinates.
[See how the choices survive edits](docs/project/FREEFORM_TO_DELIVERY.md#following-a-moving-boundary).

Open the [spring clip](fixtures/geometry/spring.design.json) and edit
g2. **Selective cut** shortens one end of the curved clip. Change
**Workplane → Move X** to 0.5 mm. Both selections should survive and
the revised volume should be 18,847.1888 mm³. In the [U clip](fixtures/geometry/clip.design.json)
choose **Selective cut** to keep or remove material at different
depths under the same footprint. Check the Z values before confirming.
See [material selection on folded walls](docs/project/FREEFORM_TO_DELIVERY.md#selecting-material-on-a-folded-wall).

Open the [folded lens](fixtures/geometry/fold.design.json). The inclined
bore in g2 touches both branches where the two cubic lofts meet. Edit
**g2 · Extrude** → **Workplane** and try **Move X** at −8.988 or
−9.012 mm. Restore −9 mm for simultaneous contact. The
[native example](fixtures/kernel/folded-bore.scene.json) uses rational
arcs. See the [volumes and limits](docs/project/FREEFORM_TO_DELIVERY.md#one-bore-touching-two-branches).

The native [five-section grip](fixtures/kernel/grip.scene.json)
uses rational profiles along a spatial curve. On the
[hollow handle](docs/project/FREEFORM_TO_DELIVERY.md#first-contact-inside-a-hollow-handle),
deepen the recess until two inner faces touch. Move the guide
to recover the section and its detail drawing. In the native
[linked handle](fixtures/kernel/linked-handle.scene.json), change
the plate length from 100 to 120 mm. [Two attached guides](docs/project/FREEFORM_TO_DELIVERY.md#follow-an-edge-on-another-part)
move the recess to midspan and update the shell and drawing.
In the [workbench](docs/EDITABLE_DESIGN.md#drive-a-loft-from-another-part),
pick the driving edges, copy a size and compare its bounds before
applying the change. The
[elbow](fixtures/kernel/sector.scene.json) sews six named sheets,
and the [trimmed sheet](fixtures/kernel/sheet-skin.scene.json)
retains its original support under a thickness edit. See the
[construction plan and results](docs/project/FREEFORM_TO_DELIVERY.md).

Open the [shared sketch](fixtures/geometry/shared-link.design.json)
and select **Changes → g1** to revise its two consumers. Pick edges
to [round a corner](fixtures/geometry/corner.design.json). Open a
[STEP plate](fixtures/geometry/plate.step) to change the bore diameter
or load the [pair](fixtures/geometry/plate-pair.stp) and use
**Mates → Check solids** to measure the 8 mm gap.

Try the [shaft and plate](fixtures/geometry/shaft.design.json). Change
the shaft diameter from 8 to 10 mm and the hole grows to 10.2 mm. Move
the shaft and the hole follows. [Relations](docs/EDITABLE_DESIGN.md#link-a-feature-to-geometry)
also support projected faces, measured dimensions and extrusion limits.

Open the [two-hole link](fixtures/geometry/link.design.json) and choose
**Edit profile → Constraints**. Change the centre distance from 100 to
80 mm. Both sides stay tangent and both holes stay open. Learn how to
[draw a sketch and select material](docs/EDITABLE_DESIGN.md#select-sketch-regions).

To move just one hole, use **Pick geometry → Edit face** on its wall.
The [edited link](fixtures/geometry/direct-link.design.json) keeps the
sketch and adds a 12 mm diameter and a separate move. You can
[revise either change](docs/EDITABLE_DESIGN.md#edit-a-face) or undo it.

Try the [dimensioned sketch](fixtures/geometry/solved.design.json),
[compare feature sizes](docs/EDITABLE_DESIGN.md#compare-sizes) or
[export STEP and part drawings](docs/NATIVE_SCENE.md#analytic-exchange).

[Draw a profile solid](docs/EDITABLE_DESIGN.md#draw-a-profile-solid)
from a blank canvas or extend an existing part. Edit the
[desk hook](fixtures/geometry/hook.design.json), a
[rail sweep](fixtures/geometry/rail.design.json) or a
[loft](fixtures/geometry/blend.design.json) offline.

[Plan a design with MoonClaw](docs/EDITABLE_DESIGN.md#plan-a-design-with-moonclaw)
from a brief or a selected MoonProj task. Review the parts and connections,
repair dimensions and preview one editable revision. Open the
[vented enclosure](fixtures/vented-case.design.json) or
[linked plates](fixtures/linked-plates.design.json) offline.

[Assemble independent parts](docs/EDITABLE_DESIGN.md#connect-parts-with-mates)
with named faces, axes and limited joints. Open the
[adjustable stand](fixtures/adjustable-stand.design.json), drag the tray
and review how the other parts follow.

[Create a linked assembly](docs/EDITABLE_DESIGN.md#create-a-linked-assembly)
by description or dimensions. Preview a case with a lid or a pair of
plates on spacers. [Edit a part in context](docs/EDITABLE_DESIGN.md#edit-a-part-in-context)
to cut a side port or space vents across the lid. Resize the assembly
and the vents follow the width while mounting holes stay on the posts.

[Fit an item and link dimensions](docs/EDITABLE_DESIGN.md#drive-a-part-with-constraints)
in the feature editor. Specify the space you need, check the computed
cavity and outer dimensions, then change the item size or wall thickness.

[Describe a part or edit a feature](docs/EDITABLE_DESIGN.md#describe-a-part-or-a-change)
using local Ollama and `qwen3:4b-instruct`. Inspect the native preview,
adjust the dimensions and apply one revision. Reopen and edit without AI.

[Open and revise an assembly](docs/EDITABLE_DESIGN.md) in the local workbench.
Compare keeping the current design with proposed edits. Track missing
relationships, separate limits from preferences and test small offsets.
Reopen the design with its original source, measurements and earlier choices.
See the [decision plan and acceptance record](docs/project/DECISION_PLAN.md).

MoonMold is a first-class installable MoonSuite domain pack. It turns governed
spatial intent, references, constraints, and procedures into editable digital
models with representation-specific validation evidence. It can prepare a
manufacturing candidate, but it never claims structural safety, physical
readiness, or authority to trigger a physical effect.

The public MoonBit package owns backend-neutral spatial artifacts,
representation lineage, validation findings, and bounded semantic adapter
requests. The runtime provides a reference state machine and a native CAD
builder, with no public script or shell operation.

The [native MoonBit CAD component](docs/NATIVE_CAD.md) owns reusable solid
operations, bounded recipe evaluation, meshing, 3MF export, and rendering.
MoonLink sends versioned integration data while CAD artifacts stay in MoonMold.

Run `npm run operator` and open [the native workbench](http://127.0.0.1:4193/).
Choose **Try a building** or **Open design** with a building plan or a
`model.scene.json`. Edit a dimension or placement, preview and apply it,
then select **Review file** to export the scene, 3MF, GLB, STL or PNG.
**Save design** retains the original input and revision history.

The `build` command and both standard demos use the native MoonBit solid
engine and CPU renderer. See [native scenes](docs/NATIVE_SCENE.md).

```mbt check
///|
test "a presentation sibling cannot replace engineering truth" {
  let source = @moonmold.new_artifact(
    artifact_id="habitat-source",
    representation=EditableSource,
    digest="mm1-source",
    units="m",
    coordinate_frame="z-up-right-handed",
    parent_digest=None,
    relation=None,
    known_losses=[],
  )
  let styled = @moonmold.derive_artifact(
    source,
    artifact_id="habitat-presentation",
    representation=Presentation,
    digest="mm1-present",
    relation=StyledFrom,
    known_losses=["collision fidelity", "engineering materials"],
  )
  assert_true(styled.parent_digest() == Some(source.digest()))
  assert_eq(styled.is_lossless_engineering_representation(), false)
}
```

See `docs/CONSTITUTION.md`, `docs/ARCHITECTURE.md`, and
`docs/EXPERIMENT_REPORT.md` for the product boundary, implementation journey,
quality trials, and current limitations. The executable ownership rules and test
seams live in
[`docs/RESPONSIBILITY_AND_TESTABILITY.md`](docs/RESPONSIBILITY_AND_TESTABILITY.md).

## Reference and profile workbenches

These bounded, digital-only workflows run with Node only unless noted otherwise.

### 2D profile intake and extrusion

- **Profile extrusion**: Build a capped 3D reference from an editable concave XY
  outline with [profile extrusion](docs/REFERENCE_PROFILE_EXTRUSION.md). Revise
  points and height, save and reopen the profile recipe, and export a derived
  layout, OBJ, or STL for the reference workbench.
- **Profile cutouts**: Add an editable interior opening to a plate or bracket
  reference with [profile cutouts](docs/REFERENCE_PROFILE_CUTOUTS.md). Edit
  outer and cutout vertices and height, save and reopen the v2 recipe, and reuse
  layout placement and area/volume observations. This supports one bounded
  polygon opening without general CAD booleans.
- **Profile ring transforms**: Transform the editable outer ring, cutout, or all
  profile rings with explicit translation, rotation, uniform XY scale, and
  pivot. Preview, apply, or cancel, then save and reopen the revised profile.
  See [profile ring transforms](docs/REFERENCE_PROFILE_TRANSFORMS.md).
- **SVG outline intake**: Start from a vector drawing with
  [SVG outline intake](docs/REFERENCE_SVG_PROFILE.md). Select one polygon,
  closed polyline or path, unrounded rectangle, circle, or ellipse, declare
  scale, curve approximation error when required, and Y-axis conversion, retain
  the original drawing bytes, and revise the editable 3D profile.
- **Closed SVG curves**: Import one absolute M/L/Q/C/Z closed path with an
  explicit approximation error in selected units. Deterministic bounded Bezier
  subdivision produces ordinary editable point/height recipes and derived
  layout, OBJ, or STL while retaining the original SVG and separate source,
  approximation, and recipe identities. Inspect and import in the profile
  workbench or run `moonmold-reference-svg --max-error`. See the
  [SVG outline guide](docs/REFERENCE_SVG_PROFILE.md) and curved-outline fixture.
- **DXF outline intake**: Start from a saved CAD drawing with
  [DXF outline intake](docs/REFERENCE_DXF_PROFILE.md). Inspect named closed
  polylines, choose explicit units, import one into an editable profile, then
  revise height and points and reuse the derived 3D layout.

### Mesh, scene, and layout composition

- **Local reference mesh workbench**: Open existing OBJ or ASCII/binary STL
  geometry in a wireframe workbench, resize, rotate, center or ground, and move
  it, then export reference JSON, OBJ, or STL with the
  [local reference mesh workbench](docs/REFERENCE_MESH.md).
- **Reference layout workbench**: Compose several references with independent
  placements, save and reopen their original sources and transforms, and export
  combined OBJ or STL with the
  [reference layout workbench](docs/REFERENCE_LAYOUT.md).
- **Named OBJ parts**: Inspect named object and group occurrences inside one
  OBJ, extract selected panels, save and reopen their exact original source, and
  place them independently with [named OBJ parts](docs/REFERENCE_PARTS.md).
- **GLB scene intake**: Import a static GLB scene as independently editable
  named placements, retaining original bytes and explicit unit/frame conversion,
  with [GLB scene intake](docs/REFERENCE_GLB_IMPORT.md).
- **Binary PLY reference intake**: The Node-only mesh and layout workbenches
  import ASCII and little-/big-endian binary PLY 1.0 indexed triangles. Explicit
  source units, exact original bytes, encoding, and normal/color losses survive
  portable layout save and reopen. Use the
  [PLY workflow](docs/REFERENCE_PLY.md) and
  `fixtures/reference-binary-ply.layout.json` to place and export the supplied
  pair as OBJ, STL, or GLB. This covers reference geometry only, with no
  engineering or physical-readiness claim.
- **Saved-layout merging**: Reuse a complete saved arrangement inside the
  current layout, preserving its originals and relative placements, with
  [saved-layout merging](docs/REFERENCE_LAYOUT_MERGE.md).
- **Source replacement**: Revise embedded reference meshes in chosen instances
  while keeping their applied placements with
  [source replacement](docs/REFERENCE_REPLACEMENT.md).

### Placement, cutting, arrays, and measurement

- **Reference alignment**: Align a selected placement's minimum, center, or
  maximum to another instance's placed world bounds, with a signed millimetre
  offset, using [reference alignment](docs/REFERENCE_ALIGNMENT.md). The result
  remains editable.
- **Equal-gap distribution**: Space differently sized references between fixed
  endpoints with [equal-gap distribution](docs/REFERENCE_DISTRIBUTION.md),
  preserving original sources and independently editable placements.
- **Editable reference arrays**: Generate rows, grids, and stacks from a placed
  OBJ, STL, or PLY reference through the operator layout page, API, or CLI. Each
  copy preserves its original source and stays independently editable after save
  and reopen. See [reference arrays](docs/REFERENCE_ARRAYS.md).
- **Circular reference arrays**: For radial placements, use the
  [circular reference array](docs/REFERENCE_CIRCULAR_ARRAY.md) CLI to choose a
  world axis, millimeter pivot, angular step, and count. It retains the original
  source units and bytes, appends independently editable placements, and exports
  ordinary layout, inspection JSON, OBJ, or STL.
- **Reference surface cutting**: Create open cutaways from placed reference
  surfaces with an explicit world plane, retain originals in a portable recut
  recipe, and save an independently editable derivative with
  [reference surface cutting](docs/REFERENCE_CUT.md).
- **Batch placement CSV editing**: Export an applied reference layout to a
  source-bound CSV, edit several independent scales, angles, or mm offsets, then
  preview and apply one undoable batch in the Node operator. Save and reopen
  ordinary layout JSON and reuse existing OBJ, STL, and GLB exports. See
  [placement table workflow](docs/REFERENCE_PLACEMENTS_CSV.md) for CLI/API
  details, the worked example, and spreadsheet or qualification limits.
- **Reference measurements**: Measure two placed reference vertices with signed
  XYZ deltas, a wireframe overlay, and a separate identity-bound JSON report
  using [reference measurements](docs/REFERENCE_MEASUREMENTS.md).
- **Closed-shell volume exploration**:
  [Closed-shell volume exploration](docs/REFERENCE_VOLUME.md) adds per-instance
  algebraic volume and centroid to the editable reference-layout workbench and
  measurement CLI. Inspect closed and open sources together, change scale, and
  export a source-bound JSON or CSV schedule with explicit topology limitations.
- **Saved layout revision comparison**: Use
  [saved layout revision comparison](docs/REFERENCE_REVISION_COMPARISON.md) to
  inspect source and placement changes and before/after overlays without
  mutating either revision.

### Drawings and 3D viewer export

- **Three-view drawings**: Export a portable top/front/right SVG drawing with
  overall mm dimensions and source identities from the reference-layout
  workbench. See [three-view drawings](docs/REFERENCE_DRAWING.md).
- **Reference layout GLB export**: Export placed references as self-contained
  glTF 2.0 GLB with separately named instance nodes, explicit metre/Y-up
  coordinates, and source/loss metadata. Pass `--format glb` to the layout CLI,
  or choose **Prepare GLB for 3D viewers** in the layout workbench. Keep
  editable layout JSON for original bytes and placements. See
  [the GLB workflow and limits](docs/REFERENCE_GLB.md).

## Rebuild the adapters and workbenches

The checked-in Node entries, browser modules and four inline reference pages
are generated from MoonBit. Edit the packages in
[ui/rabbita-moonmold/browser](ui/rabbita-moonmold/browser) and use
[browser-modules.json](ui/rabbita-moonmold/browser-modules.json) to find the
entry for each file. Each package's `module.json` lists its ES module imports
and public exports. The host package handles browser and Node values,
callbacks, promises and errors. CAD geometry remains in the native packages.

Run these commands at the repository root after editing MoonBit sources.

```sh
npm ci --prefix ui/rabbita-moonmold
npm run generate
npm run check:generated
npm run ui:build
```

To rebuild a subset, use `npm run generate -- -- adapter_reference_cut`.
The check rebuilds all bundles and fails on any byte difference. The CLI,
operator and tests use the checked-in outputs without a bundling step.
Node and the MoonBit toolchain are still needed. Vite and esbuild are local
development dependencies. The optional end-to-end design test requires
Playwright with Chrome.

## Qualification

```sh
moon check --target all --warn-list +unnecessary_annotation
moon test --target all
npm test
npm run demo
npm run demo:transfer
```

The demos write ignored evidence only under this checkout's `evidence/generated`
directory. Both fixtures run one general procedure with different topology and
dimensions.

Start the bounded stdio MCP adapter with `npm run mcp`. Use
`moonmold_native_building` for native CAD. The editable source is
`model.scene.json`. Project files in .blend format are unsupported.

The unattended product boundary is owned by `moonmold flow-adapter execute` and
`moonmold flow-adapter attest`. Execution produces native building evidence, while
attestation re-hashes every declared output, preserves concrete unknowns, and
publishes an immutable digital-only final artifact. `product-registry-entry.json`
is the canonical MoonDesk registry entry for a suite installation.

## First-class pack adapter and operator

MoonMold publishes its exact three manifest tools through a pack-local MoonBit
`moonflow.adapter.v2` implementation with durable attempts, journal replay,
reconciliation, short-lived health evidence, and SHA-256 binding. See
[`docs/PACK_ADAPTER.md`](docs/PACK_ADAPTER.md).

The Rabbita operator at `ui/rabbita-moonmold` creates and loads governed
requests, shows backend qualification and representation lineage, runs the
bounded adapter, and records a named-human review without adding another agent
runtime. See [`docs/OPERATOR_APP.md`](docs/OPERATOR_APP.md).
