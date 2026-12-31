<img align="right" src="assets/moonmold.svg" width="80" height="80" alt="MoonMold" />

# MoonMold

[中文](README_CN.md) · [Native migration](docs/project/NATIVE_WORKBENCH.md) · [Product contract](docs/PRODUCT_CONTRACT.md)

MoonMold is a MoonBit CAD kernel, local workbench and MoonFlow adapter.
It builds and runs natively. The workbench sends plain HTML forms and
PNG projections from a local MoonBit process. Scripts are disabled.

[Native modeling and exchange plan, v38 to v46](docs/project/V38_TO_V46.md)

[Editable product families, v47 to v56](docs/project/V47_TO_V56.md)

[Changes that preserve engineering intent, v57 to v67](docs/project/V57_TO_V67.md)

[Editing a product without losing its intent, v68 to v78](docs/project/V68_TO_V78.md)

[From an edit to a checked design, v79 to v89](docs/project/V79_TO_V89.md) · [Studio workflows](docs/project/V89.md)

[Product requirements and design search, v90 to v100](docs/project/V90_TO_V100.md) · [Studio v100 examples](docs/project/V100.md)

Try the [two-layer layout](fixtures/studio/stack.layout.json) and [pin fit search](fixtures/studio/stack.search.json) on the mounting rails. The search compares six options, records every rejection and returns a revision you can preview and undo. The selected design includes an editable journal and a checked STEP export.

Open the [rails](fixtures/studio/mounting-rails.mold.json) and drop the [27.99 mm pitch request](fixtures/studio/rails.near.json) into Studio. Review the final bore. Its edge is only 0.03 mm from the end. Cancel, then preview a [4 mm edge requirement](fixtures/studio/rails.margin.json). Explore Pitch in the parameter editor to see where the design stops rebuilding.

Try a 32 mm pitch on the rails. Preview flags the missed cut on each occurrence. Use the [four-bore requirements](fixtures/studio/rails.require.json) to make that result mandatory. The [native editing guide](docs/project/V78.md) covers configuration changes, drawing repair, local assembly edits and replay.

Open the [mounting rails](fixtures/studio/mounting-rails.mold.json) and change Diameter from 8 to 10 mm. Check all eight bores, including the nested occurrence. Set Pitch to 12 mm with Diameter at 10 mm to see the minimum web condition reject the preview. Use the [adjustable vise](fixtures/studio/vise.mold.json) to inspect size checks and slider travel.

## Native desktop on Apple silicon

Launch `bin/moonmold-studio new` from the desktop package. From a
source checkout with SDL3 installed, use
`moon run --target native cmd/studio new`. Drop a local STEP file
to open it. Press Z to undo or Y to redo.

| Task | Where to start |
| --- | --- |
| Pick a face, edge or vertex and drag a dimension | [Viewport](docs/project/V38.md) |
| Change a parameter, reorder an operation or repair a reference | [History](docs/project/V39.md) |
| Link named dimensions and inspect changes | [Parameters](docs/project/V47.md) · [Change report](docs/project/V48.md) |
| Open the [adjustable vise](fixtures/studio/vise.mold.json), edit Opening and issue three sizes | [Family](docs/project/V49.md) · [Vise walkthrough](docs/project/V56.md) |
| Drag sketch dimensions, trim a circle and round a corner | [Refine](docs/project/V50.md) |
| Sweep, loft, pattern a cut, fill or thicken a surface | [Routes](docs/project/V51.md) · [Surfaces](docs/project/V52.md) |
| Share, replace and refresh components, then review travel | [Components](docs/project/V53.md) · [Whole model](docs/project/V54.md) |
| Develop folded stock, build a gusset or inspect parting edges | [Stock library](docs/project/V55.md) |
| Draw a constrained profile and select a bounded region | [Sketch](docs/project/V40.md) |
| Build the [threaded bracket](fixtures/studio/bracket.mold.json) | [Tools → Model](docs/project/V41.md) |
| Mate the [second component](fixtures/studio/assembly.mold.json) and drive joints | [Assembly](docs/project/V42.md) |
| Review references, contact and a tolerance stack | [Inspect](docs/project/V43.md) |
| Place linked dimensions and issue sheets | [Drawings](docs/project/V44.md) |
| Check a [hem](fixtures/studio/hem.mold.json), cut a member or add a molded feature | [Shop](docs/project/V45.md) |
| Open a STEP return, compare and reissue the [revised assembly](fixtures/studio/revised.mold.json) | [Delivery](docs/project/V46.md) |

Save a project to retain the feature journal, mates, inspection
requests, sheets and undo history. Delivery writes a fresh directory
with separate engineering, drawing and mesh outputs. A manufacturing
candidate is review data only.

## Start the workbench

Use the MoonBit toolchain with native compilation and the dependencies
in [moon.mod](moon.mod). Run from the repository root.

```sh
moon run --target native cmd/workbench
```

Open the printed loopback address. Each process owns one in-memory session
shared by its tabs. Save the scene before stopping it with Ctrl+C.

1. The example plate has two 14 mm holes. Change **Cut 1** to 10 mm
   and select **Apply changes**. Volume increases by 288π mm³.
2. Check **Top**, **Undo** and **Redo**. Select **Save scene** for
   editable JSON or **Export STEP** for an engineering exchange file.
3. Use **New scene** to start a box or cylinder. Add objects, edit
   dimensions and translations or paste native scene JSON or STEP text
   under **Edit source**. A rejected change keeps the previous model.

4. Open **+ Surface** and choose a NURBS net or Gordon network. Select
   **Start new scene** or add the surface beside the active part. Click
   a pole or crossing, change its local height and apply. See the
   [surface and trim walkthrough](docs/project/NATIVE_WORKBENCH.md#edit-a-surface).
   To [revolve a closed profile](docs/project/NATIVE_WORKBENCH.md#revolve-an-editable-ring),
   open **+ Revolved ring** and start a scene at the default radii.
   Move pole 9 to X = 18 mm. Pole 1 follows to keep the profile closed.
   For a closed body, [start a guided loft](docs/project/NATIVE_WORKBENCH.md#start-a-guided-loft).
   Change one section or bend a single guide, then insert an editable
   section on the resulting walls.
   To [sweep along a path](docs/project/NATIVE_WORKBENCH.md#sweep-a-profile-along-a-path),
   edit the [quarter bend](fixtures/kernel/quarter-bend.scene.json)
   or drive the path with sketch dimensions. On the
   [straight tube](fixtures/kernel/straight-tube.scene.json), change
   the wall from 1 to −1 mm, extend the path and restore the solid.
   [Draw a section](docs/project/NATIVE_WORKBENCH.md#draw-a-section)
   with lines, arcs and weighted curves. The [palm grip](fixtures/kernel/palm-grip.scene.json)
   has five editable profiles. In section 3, edit edge 3 and move P2
   to (2, 6) mm. Check for 7047.253 mm³.
   [Drive the section](docs/project/NATIVE_WORKBENCH.md#drive-a-section-by-dimensions)
   and path of the [rectangular sweep](fixtures/kernel/driven-sweep.scene.json)
   together. Change both widths to 12 mm and the path to 18 mm in
   one configuration. Check for 864 mm³.
   [Link the two ends](docs/project/NATIVE_WORKBENCH.md#link-two-sections)
   of a [taper](fixtures/kernel/linked-sections.scene.json). Edit the
   first width to 15 mm. The other follows at 18 mm. Check for
   792 mm³ or [link two arc radii](fixtures/kernel/linked-radii.scene.json).
   [Draw through passages](docs/project/NATIVE_WORKBENCH.md#draw-through-passages)
   on a loft or sweep. In the [two-hole loft](fixtures/kernel/twin-passages.scene.json),
   change the last width of bore1 from 6 to 4 mm. The other opening
   stays round-ended and the volume increases by 72 mm³.
   On the [offset passage](fixtures/kernel/offset-passage.scene.json),
   [insert a reference section](docs/project/NATIVE_WORKBENCH.md#insert-a-reference-section)
   at 0.375. Saving the scene retains the section and exporting STEP
   preserves every byte. Reshape the bore at this location to add
   a driver to the bore alone. The outer walls keep their original
   control nets. To [stop the hole inside the part](docs/project/NATIVE_WORKBENCH.md#stop-a-passage-inside-the-part),
   open the [blind passage](fixtures/kernel/blind-passage.scene.json),
   select bore1 and change **Depth**. The opening can face either end.

5. Choose **Intersect sheets → Open example** to move either of two
   open surfaces, select regions on either side and save the pair.
   Adjacent regions form a single sheet. Separate regions can be
   thickened together as individual parts.
   [Try the moving intersection](docs/project/NATIVE_WORKBENCH.md#intersect-open-sheets).
   [Shorten a cutter](docs/project/NATIVE_WORKBENCH.md#shorten-a-cutter)
   to see a shared curve divide only one of the two surfaces.
   [Inspect surface contact](docs/project/NATIVE_WORKBENCH.md#inspect-surface-contact)
   at an isolated point, along a curved line or over a common area.
   [Save and thicken the shared sheet](docs/project/NATIVE_WORKBENCH.md#use-the-shared-sheet)
   even when the two surfaces use different parameter speeds.
   For a full turn, [cut a sleeve](docs/project/NATIVE_WORKBENCH.md#cut-a-closed-sleeve)
   lengthwise or keep a continuous band below an inclined plane.
   Add a named window across the seam, cut the retained band again
   and reopen either the editable pair or the resulting sheet.
   [Edit two winding rims](docs/project/NATIVE_WORKBENCH.md#edit-a-folded-band)
   that turn back on themselves, then cut a window in a returning strip.
   [Cut a twisted sleeve](docs/project/NATIVE_WORKBENCH.md#cut-a-twisted-sleeve)
   from two rising rails. Set both rim radii, [bulge the middle](fixtures/kernel/barrel.sheet-pair.json),
   bend the cutter or reverse the turns.
   [Cut a closed window or cross two pipes](docs/project/NATIVE_WORKBENCH.md#cut-a-window-or-cross-two-pipes).
   Shorten the cutter to see an imprint on one side and a separated
   patch on the other.
   [Draw a spiral](docs/project/NATIVE_WORKBENCH.md#draw-a-spiral)
   across two turns, widen it, open a window and export the thickened strip.

6. [Round a spatial intersection](docs/project/NATIVE_WORKBENCH.md#round-a-spatial-intersection).
   Change the radius, move a pole on the supporting surface and export STEP.
   [Place radius stations](docs/project/NATIVE_WORKBENCH.md#place-radius-stations-along-an-edge)
   on the path or vary them across a family of parts.
   If a cut comes first, [round the open intersection to its end faces](docs/project/NATIVE_WORKBENCH.md#round-an-open-intersection).
   [Repair a split round](docs/project/NATIVE_WORKBENCH.md#repair-a-split-round)
   by previewing both paths before applying the change.

7. [Review a family of sizes](docs/project/NATIVE_WORKBENCH.md#edit-a-size-table).
   Compare parts, fix failing dimensions together and save a linked
   assembly or export a single rebuilt variant as STEP.

8. [Repair a drawing detail](docs/project/NATIVE_WORKBENCH.md#repair-a-drawing-detail).
   Replace a deleted wall, [cut an inclined section](docs/project/NATIVE_WORKBENCH.md#cut-an-inclined-section)
   and download the applied A3 sheets with their editable plan.
   [Cut an assembly and check dimension limits](docs/project/NATIVE_WORKBENCH.md#cut-an-assembly-and-check-dimension-limits)
   after changing the height of a linked part. [Control a face against
   a datum](docs/project/NATIVE_WORKBENCH.md#control-a-face-against-a-datum).
   On the [sweep drawing](fixtures/kernel/floor-controls.drawings.json)
   move the floor and check which geometric requirement needs revision.

9. [Inspect hidden lines](docs/project/NATIVE_WORKBENCH.md#inspect-hidden-lines).
   Trace the edge of a rail through a hole on the assembly plan and check
   the visible interval against the engineering curve. On the
   [inclined ring](fixtures/kernel/ring.drawings.json), the rail
   reappears for 2 mm in the plan on sheet 3.

10. [Follow a fold on a weighted surface](fixtures/kernel/fold.drawings.json).
    Compare the far edges of the isometric view with the front view.
    The [visibility record](docs/project/FREEFORM_TO_DELIVERY.md#visibility-on-folded-spline-faces)
    explains how to check which portion of the roof hides the other.
    For two nearly overlapping roofs, [locate three visibility changes](docs/project/FREEFORM_TO_DELIVERY.md#intersect-high-degree-profiles)
    using their drawing coordinates. The gap is narrower than the stroke on paper.
    On the [mixed roof](fixtures/kernel/mixed.drawings.json), check
    [why just one of two contacts cuts the plate](docs/project/FREEFORM_TO_DELIVERY.md#separate-mixed-stationary-branches)
    at z = 3 mm. In the [meeting example](fixtures/kernel/meeting.drawings.json)
    the two contours [exchange visibility](docs/project/FREEFORM_TO_DELIVERY.md#follow-a-cut-through-a-tangent-curve)
    at x = 5 mm.
    Now open the [shared arc](fixtures/kernel/shared-arc.drawings.json).
    Between x = 3 and 6.5 mm the roof touches the plane. On sheet 3
    [follow the two notches](docs/project/FREEFORM_TO_DELIVERY.md#follow-a-shared-arc)
    and check that the material between them remains connected.
    Open the [saddle pair](fixtures/kernel/saddle-arc.sheet-pair.json)
    to [follow the same contact across two different grids](docs/project/FREEFORM_TO_DELIVERY.md#transfer-a-cut-between-curved-grids).
    In the [projectively transformed pair](fixtures/kernel/perspective-arc.sheet-pair.json)
    the two end regions survive a [rational change of height](docs/project/FREEFORM_TO_DELIVERY.md#cut-a-rational-height-field).
    Open the [bowed pair](fixtures/kernel/bowed-arc.sheet-pair.json)
    and [shorten the cut](docs/project/FREEFORM_TO_DELIVERY.md#compare-curved-projected-rims)
    to see why only one sheet splits.
    With [different natural boundaries](fixtures/kernel/partial-arc.sheet-pair.json),
    keep the right roof panel and the left saddle panel. [Cut both with
    one plane](docs/project/FREEFORM_TO_DELIVERY.md#cut-different-natural-footprints)
    and tilt it to split the roof section in two.
    Open the [two turning sheets](fixtures/kernel/turning-oval.sheet-pair.json).
    Each has three regions. Keep the enclosed one, thicken A by 0.25 mm
    and [check section A–A](docs/project/FREEFORM_TO_DELIVERY.md#follow-both-turning-surfaces)
    after STEP import.
    In the [touching walls](fixtures/kernel/turning-touch.sheet-pair.json),
    move B by −0.001 mm in X. [Watch a point become a lens](docs/project/FREEFORM_TO_DELIVERY.md#distinguish-an-isolated-touch-from-a-cut).
    Undo to recover the two intact walls. In the
    [mixed example](fixtures/kernel/turning-mixed.sheet-pair.json) only the
    open curve divides the sheets.
    On the [crossed roof](fixtures/kernel/junction.drawings.json)
    both curves cut the plate. Check [which two regions form the section](docs/project/FREEFORM_TO_DELIVERY.md#split-two-crossing-cuts).
    Compare the [three-way crossing](fixtures/kernel/triple.drawings.json)
    with the [pinched strip](fixtures/kernel/pinch.drawings.json).
    [Inspect the regions](docs/project/FREEFORM_TO_DELIVERY.md#separate-multiple-cuts-and-a-pinched-strip)
    on sheet 3 and select the pieces that share only a vertex.
    Compare the [cubic](fixtures/kernel/contact-cubic.drawings.json) and
    [quartic](fixtures/kernel/contact-quartic.drawings.json) cuts. Both have
    a common tangent. [Only one crosses](docs/project/FREEFORM_TO_DELIVERY.md#follow-a-higher-order-contact)
    at x = 5 mm.

11. Open the [drilled crown](fixtures/kernel/port.drawings.json).
    The 2 mm bore interrupts the front silhouette on sheet 2.
    The smaller vent cuts the oblique contour on sheet 1.
    [Check both gaps](docs/project/FREEFORM_TO_DELIVERY.md#clip-a-fold-at-an-opening)
    against the drill positions.

12. [Move the section plane](docs/project/NATIVE_WORKBENCH.md#inspect-a-section-through-a-freeform-part)
    on the [two-hole crown](fixtures/kernel/section.drawings.json).
    Raise the offset from 2.5 to 3 mm. The small bore opens onto the
    perimeter. Check the remaining area and inspect the source curves.

13. [Cut through a blind floor](fixtures/kernel/step-cut.drawings.json)
    at 4 mm. Raise the plane to 10 mm to see the bore without the
    foot of the boss. On the [saddle](fixtures/kernel/saddle-cut.drawings.json)
    the two hatched regions meet at one point. Each covers 20 mm².

14. [Follow a stationary line](docs/project/NATIVE_WORKBENCH.md#inspect-a-cut-with-zero-slope)
    through the [crossed cubic roof](fixtures/kernel/cross-cut.drawings.json).
    Raise the section from 2 to 2.125 mm. Two touching rectangles
    separate and their straight inner edges become curves.

15. [Cut through a cusp](fixtures/kernel/cusp-cut.drawings.json).
    On sheet 2, raise the plane from 2 to 2.1 mm. The tip rounds
    and the panel area falls from 13.064 to 7.199 mm².

16. [Divide a flared roof and a plane](fixtures/kernel/flare.sheet-pair.json).
    They share a pointed edge. The curved A2 region covers 11.523 mm².
    B2 covers 11.242 mm² and agrees with the
    [solid section](fixtures/kernel/flare-cut.drawings.json) at 2 mm.

Start on a specific model or compile a fresh output directory directly.

```sh
moon run --target native cmd/workbench -- serve 8080 fixtures/kernel/weighted-pad.scene.json
moon run --target native cmd/workbench -- build fixtures/habitat-a.json out-habitat
moon run --target native cmd/workbench -- build fixtures/tower-b.json out-tower
```

## What changed

The previous browser application, Node adapters, interactive WebGL tools,
AI workbench, force worker, reference conversion tools and browser tests
are retired from this branch. Existing browser journals need their original
reader. Use [the previous release tree](https://github.com/vectie/moonmold/tree/c108707)
for historical implementation details. Older evidence describes the
version that produced it.

The native workbench accepts exact scene objects. Some native kernel
commands have no form controls yet. Use the CLI for construction, exchange,
assembly, configuration, motion and drawings.

```sh
moon run --target native cmd/native_cad -- exchange fixtures/kernel/weighted-pad.scene.json out-crown
moon run --target native cmd/moonflow_adapter -- capability
```

- [Native scene contracts](docs/NATIVE_SCENE.md)
- [Design compiler](docs/project/DESIGN_COMPILER.md) and [boundary kernel](docs/project/BREP_KERNEL.md)
- [Freeform construction and release evidence](docs/project/FREEFORM_TO_DELIVERY.md)
- [Native commands, validation and packaging](docs/project/NATIVE_WORKBENCH.md)

Rendering and manufacturing candidates are derived outputs. No command
authorizes fabrication or physical action.

## Representation lineage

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
