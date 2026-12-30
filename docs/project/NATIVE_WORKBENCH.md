# Native MoonMold

The main branch runs MoonBit on the native target. The previous browser
application and its adapter tests are preserved at
[c108707](https://github.com/vectie/moonmold/tree/c108707). Reports about
canvas gestures, agents or the force worker in older documents describe
that implementation. Keep old journals and their source files intact.

## What runs

| Program | Input | Output |
| --- | --- | --- |
| [moonmold](../../cmd/workbench) | An exact scene, supported STEP part or building plan. The workbench also opens sheet pairs, configuration tables and drawing plans. | Local workbench or a new directory of digital artifacts |
| [moonmold-native-cad](../../cmd/native_cad) | Native scenes, recipes, assemblies, tables and drawing plans | Native scene, exchange and analysis results |
| [moonmold-moonflow](../../cmd/moonflow_adapter) | Versioned MoonFlow requests | Capability, health, invocation and reconciliation receipts |

The workbench serves one model on IPv4 loopback. It prints the address
after binding. A browser displays ordinary HTML, CSS and a MoonBit-rendered
PNG. The page accepts same-origin form submissions. Each form refers to
one revision. A stale tab must reload before editing. Keep the service
local. Stop it with Ctrl+C.

```mermaid
flowchart LR
  Input[Scene, building plan or STEP] --> Source[Native scene JSON]
  Source --> Check[Exact MoonBit boundary checks]
  Check --> Accepted[Accepted model]
  Accepted --> Preview[Derived PNG and measurements]
  Accepted --> Files[Scene JSON and STEP]
  Preview --> Form[HTML form]
  Form --> Draft[Proposed change]
  Draft --> Check
  Check -->|Failure| Error[Show error and keep accepted model]
  Accepted -->|Undo or redo| Source
```

**Creation and revision.** Start with a plate, box or cylinder. Select a
part to edit a primitive size, translated cylindrical cutter diameter or
translation. Use the view selector to check the result from four angles.
The source editor also accepts the full exact scene grammar supported by
the kernel. Undo and redo are in memory with up to 40 previous edits.
Save the scene to keep the model. Session history is not serialized.

**Scope.** The building reader converts the dimensions and centred positions
of box and cylinder components. The command preserves the original input
in `source.txt`. It does not verify reference images, infer scale or issue
the old operator's review receipts. Use the dedicated native assembly
import command for a STEP product tree. A workbench import reads the
analytic parts. A scene with only presentation geometry or a shape that
cannot pass exact exchange checks cannot become the active model.

**Temporarily unavailable.** The previous browser journal, pointer-driven
feature and assembly editors, WebGL navigation, AI proposals, force studies,
reference-layout and DXF conversion clients, Node MCP server and their
browser tests are outside this build. The native CLI still provides
configuration, drawing, assembly and motion operations. These do not imply
equivalent interactive controls.

## Edit a size table

Run `moonmold serve 8080 fixtures/kernel/corner.configurations.json`
or paste the table into the scene source editor. Each row starts with
the original construction. The volume shown is the sum over engineering
occurrences in that row. Click a row name to rebuild with the displayed
values and show that size. A failed size keeps its inputs and diagnostic.
It has no preview or geometry downloads.

1. In the [corner table](../../fixtures/kernel/corner.configurations.json)
   review the two failures. For `broken`, set the radii at 0, 0.5 and 1
   to 1, 2.5 and 1 mm. For `crowded`, set the hole diameter to 6 mm.
   Choose **Rebuild table**. All seven rows should build. Undo to review
   both failures together. Redo and save the table.
2. Open the [linked assembly](../../fixtures/kernel/linked-handle.configurations.json).
   The `trial` height of zero makes the plate invalid. Check the heights
   in `trial` and `tall`. Enter 95 in **Set checked values to** and
   choose **Rebuild table**. Each plate now has 7,600 mm³ of material.
   The grip follows both rails. The 85 mm plate remains at 6,800 mm³.
3. Use **Save table** to continue editing all sizes. **Report** includes
   diagnostics and editable successful builds. **Save variant** keeps the
   selected row's source and guide links. **Export STEP** delivers the
   selected geometry. Save before returning to the scene.

The checkbox fill applies once. It takes precedence over individual
values in the checked cells. Enter values in the original units.
Editing a path constraint changes its value and preserves its rule
number. Tables with invalid geometry can be saved for repair. Invalid
documents are rejected.

### Duplicate a size and change its dependencies

1. Select a row, expand **Edit size** and enter a new ID. Use
   **Duplicate**. The copy takes the source row's current values and
   becomes the selection. Pending cell edits and the copy share one undo.
   Use **Go to this row** for a size below the fold.
2. In a copy of the corner table's base row, choose the radius profile
   of `plate / along` and click **Add**. The three source radii appear
   at their original stations. Edit the centre value. **Use source**
   removes the whole override and follows the source values again.
   For a dimensional path rule, the number refers to its source rule.
3. **Suppress** a named direct edit or finish on this size. **Restore**
   removes its suppression. Reset any overrides on the feature first.
   Suppressing a producer can break a downstream pick. The failure
   stays in its own row and can be undone.
4. Expand **Shared guides** on the linked assembly. **Unlink** both
   rails. The table now contains a plain scene. Bind `grip / handle`
   guide 1 to the plate's back/right edge starting at the bottom,
   then guide 7 to the back/left edge from the bottom. The two links
   apply across the table. A conflicting direction fails before saving
   any pending edits. To replace a binding, choose its marked target.
   The guide menu lists edges with distinct endpoints and unambiguous
   persistent names. The geometry compiler verifies each binding.

The table editor uses the source's existing producers and station
positions. It does not create a new source sketch or a new rail curve.

## Start a guided loft

1. Open **+ Guided loft**. Choose **Rectangle**, 3 sections, width 10,
   depth 8, height 12, top 100% and top ΔX 0. Choose **Start new scene**.
   Check for 960 mm³. **Add loft** instead places a separate object
   beside the existing parts. **Ellipse** uses four rational arcs.
2. Select section 1, vertex 2, either in the projection or with the
   two number fields. Orange marks the section. Blue marks the guide
   and its handle halfway through the next parameter interval. At
   the last section the handle uses the preceding interval. Toggle
   **Profiles** off to see the numbered paths for edge rounds.
3. Under **Bend guide**, move the midpoint to (12, 0, 3) mm.
   The volume increases to 984 mm³. Choose **Insert section** and
   set t to 0.25. The new section passes through that point. The
   volume stays at 984 mm³. An occupied parameter is rejected.
   The parameter runs from 0 to 1 along the loft. It need not
   measure distance or height.
4. **Move vertex** updates both incident edges and the guide at
   that station. **Transform section** scales a whole profile in
   local X and Y about the mean of its vertices, rotates it around
   local Z in degrees, then places its centre. End caps must remain
   planar. Save the scene to keep the editable curves.
5. To try a shared guide, start a box, then **Add loft** with the
   rectangular dimensions above. Choose **Create size table** in
   the v3 scene. Under **Shared guides**, bind guide 1 to the
   box's back/right edge starting at bottom. It now follows the
   box height. **Save table** preserves this relationship. **Back
   to scene** returns to the independent parts. Exporting a single
   generated row captures only that result.

## Draw a section

In **+ Guided loft** or **+ Path sweep**, choose **Draw profile…**.
Use **Add** to keep the other parts or **Start new scene** to replace
them on acceptance. Width and depth set the initial grid spacing.
The exact section comes from the points you place. The initial path
or scale centre is the local origin. A nonzero top ΔX moves the end.

1. Try a loft with two sections, height 12 mm, top scale 100% and
   zero shift. Place (−5, −2), (5, −2), (5, 2), (−5, 2) in order.
   Click **Close profile** or return to the first point. Grid clicks
   snap to the displayed spacing. Use the X and Y fields for exact
   values. Changing grid spacing or centre leaves the points alone.
2. Choose edge 2, enter 180° and choose **Make circular arc**.
   Positive angles turn counterclockwise from the selected start to
   the next vertex. Negative angles turn clockwise. The area is now
   46.283 mm². Choose **Build loft** and compare the saved
   [round end](../../fixtures/kernel/round-end.scene.json).
3. Select vertex 2 in the 3D view. Under **Split edge 2**, set
   t = 0.5 and add the vertex to all sections. There are five side
   walls. Check that the volume stays at 555.398 mm³. Undo and
   reopen the original arc with **Edit profile**. **Raise degree**
   and **Insert knot** add control without creating another wall.
4. In the editor orange marks the edge. Select **Start** to move
   its shared vertex or select an interior pole to edit its position
   and weight. **Move point** accepts exact numbers. Clicking a free
   grid position moves the selection to a snapped point. **Undo**
   and **Redo** act on the draft until **Apply section**. Cancel a
   draft to keep the last accepted body. Open or crossed contours
   need correction before acceptance.

To test a curved path, open the [palm grip](../../fixtures/kernel/palm-grip.scene.json).
Choose section 3, vertex 3 and **Edit profile**. Select P2 and move
it from (1.72, 4.3) to (2, 6), keeping weight 1.25. Apply and compare
6951.263 and 7047.253 mm³. [See the measurements](FREEFORM_TO_DELIVERY.md#draw-and-revise-a-section).
The [arch](../../fixtures/kernel/arch-path.scene.json) instead has a
length set by rule 2 of its path sketch. Change 18 to 12 mm and
compare 720 and 480 mm³.

Each draft edits one planar loop. To add another loop, use
[Draw through passage](#draw-through-passages). Whole edges, including
their weights and knots, survive in the native scene. An arc edit
stores rational geometry. Add **Arc radius** to drive the radius.
Use the plane of the section for a sloped loft and local XY for a
sweep. Split an independent wall before adding dependent features.
Once a downstream operation refers to a wall, edit the existing
curves without renumbering them.

## Drive a section by dimensions

Open the [driven sweep](../../fixtures/kernel/driven-sweep.scene.json).
The 10 × 4 mm section follows a straight 12 mm path. Select section
2 and **Edit profile**. Each edge starts at the vertex with the same
number. The active edge or vertex supplies A. Choose B for a pair.
For symmetry, choose the axis edge as well.

1. Select vertices 2 and 3 in turn. X is enabled on both. The solver
   may move those two coordinates. All other coordinates stay fixed
   during a solve. Rule 1 aligns the vertices vertically. Rule 2 sets
   the length of edge 1. Together they leave zero degrees of freedom.
2. Change rule 2 to 12 mm and choose **Update**. Both right corners
   move. Change it back or undo the draft edit. Try adding a second
   length of 9 mm on edge 1. The draft retains the last solution.
   **Cancel** leaves the scene untouched.
3. In the original scene, choose **Create size table**. Add section
   t=0 #2, section t=1 #2 and path constraint 2 to one row. Set them
   to 12, 12 and 18 mm. The volume changes from 480 to 864 mm³.
   Save the table for future edits. Export STEP to exchange the result.
4. To create these rules from scratch, draw (0, 0), (8, 0), (8, 4),
   (0, 4) counterclockwise and close the loop. Enable X at vertices
   2 and 3. At vertex 2 add **Vertices vertical** with B = 3.
   At edge 1 add **Edge length** with 10 mm. Build the sweep.
   Each initial section receives its own scaled copy. A later
   inserted section starts with its interpolated geometry alone.

For a circular end, enable **Arc rise** at the arc before adding a
radius or diameter. With fixed endpoints 4 mm apart, a radius below
2 mm has no solution. Starting at a semicircle, a larger radius selects
the shorter arc. Signed angles use degrees. An offset from a line is
positive on its left. Tangency refers to the supporting lines and
circles. A freeform edge can participate by its endpoints. Its
interior poles and weights remain directly editable. Remove rules
and turn off free coordinates before changing the seam count.

## Insert a reference section

1. Open the [offset passage](../../fixtures/kernel/offset-passage.scene.json).
   Export STEP for comparison. Select **bore1** in profile mode.
   Under **Insert section** enter 0.375 in **Position t** and
   choose **Insert on walls**. Repeat at 0.82 and 0.175.
2. Select section 3 at t = 0.375. Both the outside and the bore
   have a reference there. Save and reopen the scene. Export STEP
   again. The files should be identical. **Remove reference**
   removes that location from both loops. Undo restores it.
3. To change the part, select **bore1** at t = 0.375. Set its
   centre to (0, 0), both scales to 90% and rotation to 0°.
   Only the bore gains a driver at 0.375. Volume rises from
   1466.681875 to 1470.445391 mm³. Undo restores the removable mark.
4. Redo and select section 3 on **Outer profile**. **Driven by
   another contour** means the bore owns this location. It stays
   visible on the outer wall without changing that wall. Both 0.175
   and 0.82 are still removable. Save and reopen the scene, or open
   the [saved edit](../../fixtures/kernel/independent-passage.scene.json).
5. Select **bore1**, section 5 (0.82). Set the centre to (0, 0),
   both scales to 92% and rotation to 0°. Repeat at section 2
   (0.175) with both scales at 95%. The three edits leave six
   driving profiles on the bore and three on the outside.

Moving the path affects all contours. On a guided contour the
nearest displayed sections bound a guide displacement, so choose
the surrounding references before moving a vertex. Removing a
reference after the move keeps the revised guide. Changing a profile adds
drivers to the affected contour. When you edit a dimension or
relation, explicit intermediate sections hold their positions on
that contour during the solve. Remove unwanted references first.
**Include passages** on the outside moves every loop at that
location. Clear it to keep the other walls fixed. The opening
and the outer edge must remain coplanar on each end cap.

On older sweeps **Shared fit** indicates a common station grid.
Inserting or removing a reference keeps this fit. The first applied
profile change rebuilds using separate fits. Recheck the outside
and clearances at this transition, especially on spatial paths.
Undo restores the earlier fit.

## Draw through passages

1. Create a rectangular loft with two sections, width 20, depth 16
   and height 12 mm. Set shift to zero and end scale to 100%.
   Choose **Draw through passage**. Dashed lines show the first
   section and any openings already present.
2. Enter (3,3), (7,3), (7,9), (3,9) in mm. Close the profile and
   choose **Create passage**. This cuts 288 mm³ from the block.
   Initially the opening follows the displacement of the outer
   vertex centre in each local plane. Select **Outer profile** to
   add another opening. Try (12,4), (16,4), (16,8), (12,8) and
   turn edge 2 into a 180° arc. The result is 3284.602 mm³.
3. Open the [flared version](../../fixtures/kernel/twin-passages.scene.json).
   On **bore1** select section 2 and vertex 1. Edit the profile
   and change length rule 2 from 6 to 4 mm. Apply the section.
   Check the same volume and the unchanged round end on **bore2**.
   Under **Remove passage**, fill just the selected opening. Undo
   to restore it. The remaining opening keeps its name.
4. On **Outer profile**, **Include passages** transforms every loop
   about the outer vertex centre. Clear it to edit just the outer
   contour. Keep both end faces planar. Add stations from any loop.
   All profiles show the new location at the same parameter.
   Each contour keeps its own driving sections.
5. On the [bent passage](../../fixtures/kernel/bent-passage.scene.json)
   select **bore1**, section 2. Transform the local centre to
   (0.5, −0.5) with both scales at 125%. On the outer profile set
   twist to 35°. The bore and the outside follow the same path.
   [Inspect a reference section](#insert-a-reference-section) before
   changing another profile.

Close each opening inside the material. Leave clearance to every
other wall along the entire path. If the draft cannot build, edit
the highlighted contour or cancel. For a failed size, adjust its
dimensions or undo before exporting that row.

## Stop a passage inside the part

1. On the 20 × 16 × 12 mm blank above with only a 4 × 6 mm hole,
   choose **Passage · bore1**. Under **Depth** choose **From start**,
   enter **Floor station t** = 0.25 and choose **Apply depth**.
   The hole ends 3 mm into this straight blank. Check 3,768 mm³.
2. Keep t at 0.25 and select **From end**. The floor stays put.
   The new opening is 9 mm deep. Check 3,624 mm³. **Through**
   restores the original 3,552 mm³. **Remove passage** fills the
   entire hole instead.
3. Try the [twisted passage](../../fixtures/kernel/blind-passage.scene.json).
   Select **Blind passage · bore1**. The dashed ring locates the
   floor. The full section grid remains editable on either side.
   The position is a path parameter. Equal increments can move
   the floor by different distances. The first depth change on a
   shared fit switches to independent contours. Compare the outer
   wall and undo to recover the shared fit if needed.
4. Add **Floor station t** for the bore in the size table. Leave
   material between opposing floors. For an invalid row, move
   the floor back, choose a planar section or revise the guides.
   Save the scene to retain the controls. STEP carries the solid.

## Link two sections

Use the [linked sweep](../../fixtures/kernel/linked-sections.scene.json)
to try a change, or start at the [driven sweep](../../fixtures/kernel/driven-sweep.scene.json)
to make the link yourself.

1. On the driven sweep select section 1, vertex 1. Under **Link
   sections** choose **Line length**, section B = 2, edge B = 1,
   scale 1.2 and offset 0. The two existing 10 mm length dimensions
   conflict with the requested taper. **Link A and B** alone leaves
   the original intact. Select **Replace the matching length or
   radius on B** and submit those values again. This removes one
   matching driving dimension in the same edit. Both alignments
   stay in the model.
2. The resulting linked sweep has a width of 10 mm at t = 0 and
   12 mm at t = 1. Select the first section and **Edit profile**.
   Update rule 2 to 15 mm. The local draft shows 15 mm. **Apply
   section** solves the two sections together. Inspect the other
   end at 18 mm. The volume is 792 mm³. Undo this edit.
3. **Create size table**. Add the first section's rule 2, link
   scale #1, link offset #1 and path constraint 2. Duplicate the
   row and set those four values to 8, 1.5, 2 and 18. The end
   width is 14 mm. Expect 816 mm³. Save the table for reuse.
4. On a link, **Update** changes the relation. **Remove** releases
   it at the current solution. Undo restores the complete previous
   state. To let both ends move, remove the remaining length in
   **Edit profile**. Keep X enabled on vertices 2 and 3 of both
   sections. A length difference can now move both ends.

For line length, radius, chord length and vertex X or Y, the
relation is B = A × scale + offset in local sketch coordinates.
The chord joins the start of the selected edge to its end, including
on a spline. **Line angle** uses the signed turn from A to B in
degrees. Choose the permitted coordinates or arc rise inside each
profile. The draft reports local freedom. The section panel reports
the total across plans and flags redundant links. If neither end
can move far enough, edit the driving dimensions or release a
coordinate before trying again.

## Sweep a profile along a path

Expand **+ Path sweep**. Choose a rectangle, ellipse or [draw a section](#draw-a-section).
Set the number of profiles and the number of path points separately.
For either preset, width and depth describe the first profile. Top % scales both axes
of the last one. Height and top ΔX locate the other end of the path.
The initial profile centre is (width / 2, depth / 2, 0). Angles are
in degrees. Choose one of three path types.

| Path type | What to edit |
| --- | --- |
| Spline + guides | Select **Path** to move a pole or change its weight. **Refine path** inserts a knot or raises the degree. Select **Profiles** to bend individual guides. |
| Constrained poles | Select **Path sketch** to edit rational control points and weights. The path can pass between the interior poles. |
| Through sketch points | The curve passes through the ordered sketch points. Select **Path sketch** to reposition them or change their constraints. |

The orange curve in path mode is the actual centreline. In profile
mode orange marks the selected section. The section's X and Y are in
its own plane, perpendicular to the tangent. Change the centreline
to move the plane. Under **Twist & orientation**, supply an initial
X direction transverse to the path, total twist and a fitting
tolerance in millimetres. The twist follows the normalized path
parameter. **Insert section** shows the fitted wall at that parameter.
Profile edits use local coordinates before transport.

### Try a quarter bend

Start a rectangular **Spline + guides** sweep with 3 sections, 3 path
points, 4 × 2 mm section, height 20, top 100%, top ΔX 20 and twist
0°. Choose **Path**, pole 2. Set X to 2, Y to 1, Z to 20 and weight
to 0.7071067811865476. The centreline is a quarter circle of radius
20. The volume should read 251.327 mm³. Insert a profile at t = 0.375
and reopen the saved scene to check that the middle pole remains editable.

### Drive a sweep with dimensions

Start a **Constrained poles** sweep with 3 points, a constant 4 × 2 mm
section, height 24, zero shift and zero twist. Open **Path sketch**.

1. In **Path constraints**, set rule 2 (end ΔZ) to 30. The volume
   changes from 192 to 240 mm³. The middle pole remains at Z = 12.
2. **Let solver vary** marks coordinates the equations may move.
   Unchecked coordinates are fixed. A zero freedom count means the
   current variables are determined. When removing a rule, the
   released coordinates start at the solved positions.
3. Try adding a conflicting ΔZ from P1 to P3. The previous solution
   remains available. Remove rule 2 before replacing it with a length
   of 36. Check for 288 mm³. Point IDs label the geometry. Constraint
   numbers follow the current rule order.
4. To compare sizes directly, undo the replacement and removal.
   **Create size table**, copy the base row and add Constraint 2 to
   the copy. Change its value to 36. Save the table to keep both sizes.

### Hollow a sweep or loft

Open the [straight tube](../../fixtures/kernel/straight-tube.scene.json)
or start a circular sweep. Set both ellipse diameters to 10 mm, height
to 24 mm and top scale to 100%. Use two profiles, three spline poles,
zero shift and zero twist.

1. On the solid, choose **Open both ends**. Enter wall 1 mm and fit
   0.001 mm. Choose **Hollow**. The tube has outside diameter 10 mm,
   bore 8 mm and volume 216π mm³. The example opens at this step.
2. Expand **Sleeve**. A wall of 5 mm would close the bore. The editor
   keeps the previous body. Enter −1 mm instead and choose **Update
   wall**. The old diameter becomes the bore and the outside grows
   to 12 mm. The updated volume is 264π mm³.
3. Select **Path**, pick the last control point and change Z to 30 mm.
   Volume increases to 330π mm³. **Restore solid** keeps the longer
   path and removes the wall operation. Undo once to recover the tube.

The same finish works on the [hollow grip](../../fixtures/kernel/sleeve.scene.json).
Keep the fit tolerance positive and smaller than the absolute wall
thickness. Curved walls can require a smaller offset or a guide edit.
Save the scene to keep both end references and the construction.

## Edit a surface

1. Open **+ Surface**. Pick a NURBS net or a Gordon network. Set the
   width, depth, base and rise of the highest input point relative to
   the base. A negative rise depresses the interior. Choose 2–8 points
   on each axis. Two points give a ramp in that direction. **Add surface**
   places a new part alongside the others. **Start new scene** replaces
   the scene with one editable pad. Undo restores the old scene.
2. Click a point or enter its one-based U and V indices and choose
   **Select**. The latter also works for overlapping points and grids
   above 400 points, where the overlay is omitted. Hide the overlay with
   **Poles** or **Crossings**. It shows the source, including portions
   removed later. Translation and rotation affect the projection. The
   fields remain in source coordinates.
3. NURBS poles steer the surface. The straight segments are the control
   polygon. Moving a pole in Z changes that pole alone. On a graph pad
   or vertical thickening, X moves a row and Y moves a column. Setting a
   pole weight scales the selected row or column proportionally. **Refine
   net** inserts an interior knot or raises a degree without moving the
   surface. Select the desired pole again after refinement.
4. Gordon crossings lie on both authored curves. Set the local height to
   change both curves, leaving the other stations fixed. The curves
   in the overlay are sampled for display. A change to one crossing
   can affect the interior of the interpolated surface elsewhere.
5. Under **Thickness**, choose closure to local Z = 0 or a signed normal
   offset. The fitting tolerance applies to the latter. A normal skin
   allows independent XYZ edits and individual NURBS weights. For a net
   you may also specify positive vertical thickness. Switching back to
   a pad requires compatible XY tracks and weights. The full body and
   STEP writer must accept the edit. A trimmed sheet keeps its trim
   operations and has no quick conversion that would erase them.

For a reproducible example start a 3 × 3 Gordon network with width 80,
depth 60, base 10 and rise 24. Change U2 V2 from 34 to 46 mm. Expect
106,500 mm³. Compare the saved scene with the
[Gordon crown](../../fixtures/kernel/gordon-crown.scene.json). Try a
2 mm normal offset with a 0.01 mm fitting tolerance, then move the
crossing to (41, 31, 43). The measured volume is about 13,806.34 mm³.

### Revolve an editable ring

1. Open **+ Revolved ring**. Set the centreline radius to 13 mm and
   the tube radius to 4 mm. Keep the second value positive and smaller
   than the first. **Add ring** keeps the current parts. **Start new
   scene** creates a single solid of volume 416π² mm³.
2. In **Path poles**, select pole 9. Enter 18 mm for X and keep the
   weight at 1. The two ends of the generating circle move together.
   Pole 1 now has X = 18 mm too. The volume becomes 4531.752 mm³.
   Undo to restore the circle. Insert a knot at 0.12 to add a control
   without changing the shape.
3. Save the scene to keep the rational profile, axis and revolution.
   Export STEP for geometric exchange. Reopening the STEP gives four
   connected spline faces. To change the original profile again,
   reopen the saved scene.

The [pierced shell](../../fixtures/kernel/double-port.scene.json)
keeps the same profile inside a named trim and a normal thickening.
The path controls edit its generating curve. For the named opening,
use [sheet recovery](FREEFORM_TO_DELIVERY.md#close-a-surface-in-both-directions).

### Round a spatial intersection

Open [the crown](../../fixtures/kernel/rolling.scene.json) with
`moonmold serve 8080 fixtures/kernel/rolling.scene.json`. Choose
**Top** and turn off **Poles** to inspect the amber outline. It
projects the complete intersection through the part. It marks the
middle of the band after rounding.

1. Under **Closed intersections**, check the two surface names.
   Keep 0.01 mm and choose **Round loop**. Save the scene.
2. Set 0.3 mm and choose **Update radius**. On `dome` select
   U = 2 and V = 2. Change the centre pole's Z to 7.65 mm, keep
   its weight of 1.125 and apply the edit. Export STEP.
3. Undo twice to return to the saved radius and source heights.
   **Remove round** unwraps the selected round and preserves its
   underlying stock. Undo also restores a removed round.

The [loop solver](FREEFORM_TO_DELIVERY.md#roll-a-ball-around-a-spatial-intersection)
follows the complete intersection. If a cut has already interrupted
it, choose the surviving path below.

### Round an open intersection

Run `moonmold serve 8080 fixtures/kernel/open-rim.scene.json` with
the packaged executable on your path. The cutter already removed
the part of the crown beyond x = 5.25 mm.

1. Switch to **Top** and turn off **Poles**. The amber curve starts
   and stops at two points on the same wall. Check the two names
   under **Open intersections**. Enter 0.3 mm and choose **Round to
   end faces**. Both ends of the new band meet the cut plane.
2. Save the scene. Try a radius of 100 mm. After the refusal, the
   original 0.3 mm round remains available for editing and export.
3. On `dome`, set U = 2 and V = 2. Keep weight 1.125 and change Z
   to 7.65 mm. The old pick has moved. Choose the new path, inspect
   the preview and apply. Export STEP. **Undo** restores the saved
   model. **Remove round** keeps the cut and both original surfaces.

When another cut divides a path, compare the positions of each
candidate. Once the decision is applied, the other chain can still
be rounded independently. If a complete loop replaces a chain, review
the new extent even when the path count stays at one.

The [open solver](FREEFORM_TO_DELIVERY.md#round-an-open-chain-to-its-end-faces)
requires two spline supports and transverse ends. At a planar
partition it can follow one straight seam between coplanar faces.

### Round to a curved wall

Run `moonmold serve 8080 fixtures/kernel/wall-round.scene.json`.
The ridge meets a flat face at the square marker and a curved wall
at the dot. Turn off **Poles** to see the highlighted band.

1. Change **Start R** from 0.3 to 0.2 mm. Under **Variable radius**
   set **Middle** to 0.5 and **End** to 0.28 mm. Choose **Update
   radius**. The part now occupies about 255.922421 mm³.
2. Save the scene and export STEP. Choose **Remove round**. Three
   paths appear, one for each pair of surfaces. The ridge is the
   intersection of `east/top` and `west/top`. **Undo** restores the
   three values and the previous exports.
3. Open [the bored crown](../../fixtures/kernel/bore-round.scene.json)
   to see both ends terminate inside the same hole. The open path
   still has independent end radii. Its two rails stop at different
   positions on the cylinder.

See [curved wall measurements](FREEFORM_TO_DELIVERY.md#stop-a-round-on-a-curved-wall)
for the control shapes and the limits of the end solve.

### Vary the radius

1. Open the [cut crown](../../fixtures/kernel/open-rim.scene.json).
   Find the square start and round end of the highlighted path.
   Set **Start R** to 0.12 mm. Expand **Variable radius**, set
   **Middle** to 0.25 mm and **End** to 0.16 mm, then choose
   **Round to end faces**.
2. Save the scene to keep the three editable values. Export STEP to
   exchange the trimmed surfaces. The values drive the rolling ball
   before trimming, so the end face can cut the two rails at slightly
   different stations.
3. Clear **End** to match the start. Leave **Middle** empty to use
   the mean of the two ends. Clearing both restores a constant radius.
   Choose **Update radius**. One **Undo** restores the previous law.
4. Try the [uncut crown](../../fixtures/kernel/rolling.scene.json)
   with 0.12 mm at the saved pick and 0.25 mm half a turn away.
   Leave **End** blank or match the start. A loop cannot have a jump
   at the pick. When replacing an open path with a loop, match the
   radii before changing the stock.

The [solver and checks](FREEFORM_TO_DELIVERY.md#vary-the-ball-radius)
describe the station coordinates and the construction limits.

### Place radius stations along an edge

1. Open the [three crowns](../../fixtures/kernel/radius-stations.configurations.json).
   Select **early** and expand **Radius stations** under the active row.
   The extra 0.18 mm radius occurs at t = 0.25. Compare **late** at
   0.75. The chart shows the authored samples. Its top line is the
   largest sample in this profile. The fitted surface can differ
   between points.
2. Return to **early**. Change the 0.18 mm cell to 0.19, type 0.30
   beside its **Move** button and press that button. Now type 0.75
   and 0.18 in the bottom pair and choose **Insert**. You have five
   points. **Remove** deletes one interior point. **Undo** restores
   it. To introduce a profile on **original**, first choose the
   radius profile under **Edit size** and press **Add**.
3. **Save variant** and reopen it as a scene. In **Rounded intersection**
   change any radius with **Update radius**. Move, insert or remove
   a point in the same way as in the table. You can start directly
   from a constant or three-value intersection round. Enter the first
   extra t and R below **Update radius** and press **Insert**.
4. Positions increase from 0 to 1. Keep both endpoints. To move a
   point past its neighbour, remove it and insert it on the other side.
   A loop needs equal endpoint radii. A failed size retains its values
   for repair. A failed edit in a scene keeps the last applied model.
   The [construction record](FREEFORM_TO_DELIVERY.md#edit-the-radius-stations)
   compares the two workflows, STEP and independent measurements.

### Repair a split round

Run `moonmold serve 8080 fixtures/kernel/split-rim.scene.json` from
the repository root with the packaged executable on your path.
The two spline pads meet along one closed path. A 0.08 mm round
follows it across the narrow waist.

1. On `saddle`, select the middle pole (U = 3, V = 2).
   Keep X = 2, Y = 2 and weight 1. Set Z to 1.7 mm and apply.
2. Check **Closed paths** changes from one to two. The dashed amber
   outline shows the previous path. Both white paths share the same
   two surfaces. Click either number or choose its coordinates in
   the list. Check the highlighted path from **Top** and **Isometric**.
3. Preview the other path. **Preview without round** keeps the new
   heights and removes this round. **Discard draft** restores the
   starting scene, including the original height. Downloads still
   use the applied scene throughout the review.
4. Preview the right path and apply it. Save the scene and export STEP.
   **Undo** reverses the height change and the path choice together.
   **Redo** restores both. To round both paths, choose the remaining
   numbered intersection and give it its own radius.

To repeat the edit under a later cut, open `cut-rim.scene.json` in
the output of [the package check](#build-and-verify). The paths show
the original extent before cutting in local coordinates. Preview the
right path to see what survives the cut. The outline extends beyond
the remaining material. Apply it and check the STEP cut plane at
global X = 16.2 mm. The 13 mm translation is still part of the scene.

Review follows the stock and cutters through placements and successive
rounds. Each cutter keeps its own path coordinates.
Unattended replay rejects a lost pick. See the
[geometry and exchange checks](FREEFORM_TO_DELIVERY.md#repair-a-split-spatial-round).

### Repair a cutter

Open [cutter-pair.scene.json](../../fixtures/kernel/cutter-pair.scene.json).
Two inverted saddle tools cut the pockets from above.

1. Choose `saddle-b` under **Source surfaces**. Select U = 3, V = 2.
   Keep X = 2, Y = 2 and weight 1. Change Z to 1.7 mm.
2. On **Cutter 2**, preview path 2. Use **Cut result** and
   **Isometric** to inspect both pockets. Switch back to **Cutter 2**
   to compare the two loops against the original dashed outline.
   The volumes always measure the finished part.
3. Apply and check for 216.707833 mm³. Undo restores both pockets.
   To review both tools in one edit, change both occurrences of
   `2.633333333333333` to `1.7` in the original source. Choose path 1
   for the first cutter and path 2 for the second. The final preview
   includes both edits. See the [material check](FREEFORM_TO_DELIVERY.md#repair-rounds-inside-cutters).

### Revise two rounds together

Open [both-open.scene.json](../../fixtures/kernel/both-open.scene.json).
Choose **Top** and hide **Poles**. Match the amber numbers to the
two radius controls. Change **#1** to 0.16 mm. **#2** keeps its
0.3 mm radius. Undo restores both.

To see what happens when the paths merge, use **Edit source**.
Remove the second tool from the cut's tool list, including the
preceding comma. Its feature name is `cut-west`. Keep both rounds.

1. Preview the surviving path for `round-1`. Continue to `round-2`.
   The first round used the only available intersection. Preview
   removing the second round.
2. Choose **Back to round-1**. Preview removing the first round
   instead. Continue to `round-2` and select the surviving path.
   Check the earlier decision above the back button.
3. **Apply all changes** saves the cut and the chosen round.
   One **Undo** restores both cutters and both rounds. **Discard
   draft** at any earlier step preserves the original model.

To do this with a pole edit, follow [Repair a split round](#repair-a-split-round)
and round both closed paths. Restore the middle pole to
Z = 2.633333333333333 mm. The two lobes join again. Inspect the
whole outline on the second step even when the path count reads
**1 → 1**. The new loop can extend beyond the old one.
See [dependent round checks](FREEFORM_TO_DELIVERY.md#replay-dependent-rounds).

### Repair a tracked trim

Open [follow-trim](../../fixtures/kernel/follow-trim.scene.json). In
**Source surfaces**, choose basin and set U3 V2 to Z = 7.4. Choose hill,
set U3 V2 to Z = 6.6 and leave its weight at 2.25. Both edits retain the
region choices. Change the weight to 1 with column scaling. The two
inner regions disappear. Review the remaining region or discard the draft.
After accepting A, restore the weight to 2.25. The two orange regions
need explicit choices. Each number is tied to a local XY interior sample.
The area is projected. The upper surface is indicated for each region.
The figure shows choices at the start of review.

**Review trim regions** also changes an existing choice. Applying
recompiles the draft and stores one undo step. Until then, scene and STEP
downloads still address the accepted model. A review covers one
`FollowTrim` under optional placement, feature or dimension wrappers.
Other unresolved references still reject the edit. Opening a STEP file
recovers geometry without the original editable operator history.

## Intersect open sheets

Choose **Intersect sheets → Open example** or start the native
workbench on a [sheet pair](../../fixtures/kernel/crossing.sheet-pair.json).
You can also choose two sheet sources from a scene. The workbench
uses the source of a pad, vertical thickening or skin, including its
translation. Place the objects so the sheets cross within their limits.

```sh
moon run --target native --release cmd/workbench -- serve 8080 fixtures/kernel/crossing.sheet-pair.json
```

1. The orange line is the common section. Switch views to inspect its
   shape. Select A1 and B2 using the numbered UV diagrams or area rows.
   The example starts at about 141.353 and 240.633 mm² respectively.
2. Under B, choose **Move sheet** and enter 0.5 for ΔX. Then under A,
   choose **Move pole** and enter 0.4 for ΔZ at U2 V2. Expect areas of
   approximately 131.718 and 242.578 mm². Undo and redo within the
   sheet document. A failed division preserves the previous pair.
3. **Save sheet pair** keeps both choices, including a reference
   awaiting reselection. **Save open sheet** embeds both inputs
   and all keys of a connected result. A sheet has area and no volume.
   Use **Edit both sheet recipes** for other Sheet operations.
4. Save your pair before **Back to scene** or **Thicken in a new scene**.
   Either action leaves the sheet editor. A file opened directly
   starts with the sample scene in the background. Thickening creates
   an editable solid from one chosen side. A 0.25 mm normal thickness
   at 0.001 mm fitting tolerance gives about 33.082 mm³ for the revised A1.
   Use the original pair to keep working on both sides together.

### Shorten a cutter

On the crossing example, open **Surface limits** on B. Change U start
to 0.2 and U end to 0.8. Leave V at 0 and 1. Apply, or open the
[short pair](../../fixtures/kernel/short.sheet-pair.json) directly.
The orange spatial curve ends inside A. Its dashed image on the left
marks where the surfaces meet. Material can pass around either tip.

1. Select A1 and B2. A remains one 410.424 mm² sheet. The two parts
   of B measure 101.314 and 144.460 mm².
2. Choose **Restore full surface** on B. A now has two parts. Review
   and replace the missing A selection or undo to recover the short
   cutter. B2 remains selected.
3. Save the short pair. Thicken A1 by 0.25 mm at a fit of 0.001 mm.
   Expect about 103.059 mm³. The dashed line creates no internal wall.

Limits are U and V intervals on the parent surface. Editing an existing
interval replaces that trim. On a previously divided sheet or one
with named trim loops, change the source support in the recipe instead.

### Inspect surface contact

The centre view shows the contact geometry. Read the legend for
the type and the side panels for the area of each input. A tangent
contact leaves the sheet connected. To continue modelling, select
the whole sheet or edit the other surface until it crosses.

| Start with | Check |
| --- | --- |
| [Point](../../fixtures/kernel/touch.sheet-pair.json) | The bowl touches the centre of the plane. A single marker appears at (0, 0, 0). |
| [Curved contact](../../fixtures/kernel/grazing.sheet-pair.json) | Follow the blue dashed parabola across both parameter diagrams. Switch to the top view to inspect its footprint. |
| [Tangent line](../../fixtures/kernel/tangent.sheet-pair.json) | Choose A1 and B1. Under B, set U to 0.2–0.8 and V to 0.1–0.9. The contact shortens from 20 to 16 mm. Undo. Move B by −1.6 mm in Z. The two new sections divide A into 120, 160 and 120 mm². Both old picks need review. Undo to restore the whole sheets. |
| [Common area](../../fixtures/kernel/overlap.sheet-pair.json) | The sheets share 224 mm². Move B by 2 mm in X. The overlap becomes 192 mm². |

In the last example add two openings, each 0.1 wide and 0.1 high in
its own chart. Place the first on A at (0.65, 0.60) and the second on
B at (0.30, 0.40). The common area drops to 188 and then 186 mm².
Each sheet retains 396 mm². Save the pair to keep both definitions.
The [construction record](FREEFORM_TO_DELIVERY.md#distinguish-contact-from-a-cut)
lists the covered surface types and the current limits.

### Use the shared sheet

Open [two differently weighted sheets](../../fixtures/kernel/retimed.sheet-pair.json).
Both openings span 0.4–0.6 on each axis of their own diagram. Switch
to **Top** to see where the openings really lie. They meet at one corner
and leave 371.571 mm² of common material.

1. Choose **Save shared sheet** below the centre view. The saved recipe
   contains both sources. The A and B selections stay independent.
2. Move B by 2 mm along X. The holes separate. The area changes to
   331.245 mm². Save the pair to return to this editing state.
3. Choose **Thicken shared sheet**, set the normal distance to 1 mm
   and the fit to 0.001 mm. Create the solid in a new scene. Its
   volume is 331.245 mm³. Save the scene or export STEP.

Shared output requires a single connected patch on two open charts.
If an edit changes the hole count, open the edited pair, review the
new area and save a fresh recipe. A point or a curve has no area to
thicken. For the wire format see [sheet division](../NATIVE_SCENE.md).

### Select multiple regions

Open [the strips example](../../fixtures/kernel/strips.sheet-pair.json).
Click a region again to remove it. **All** and **Clear** affect only
the current side. The count below each chart gives the number of
resulting sheets and the sum of their physical areas.

1. Select A1 and A3. Expect two separate sheets totalling 240 mm².
   **Save sheet set** preserves both source charts for reopening.
   **Thicken in a new scene** creates two parts in a single edit.
2. Deselect A3 and select A2. These neighbours become one rectangle
   of 280 mm². Orange lines show the original cuts in the study.
   The interior cut disappears from the saved open sheet.
3. If a source revision breaks a choice, undo or pick again. The first
   new pick replaces the affected selection. A missing reference
   prevents saving or thickening a partial result on that side.

The diagrams sample the curves for drawing. Their areas come from
the open faces. Each side can have a mixture of separating curves
and nonseparating imprints.
See [the exchange contract](../NATIVE_SCENE.md#open-sheet-pairs).

### Cut a closed sleeve

Open either example using the same native server. The two ends of
the horizontal scale on sheet A meet at the same meridian.

| File | Try | Expected result |
| --- | --- | --- |
| [sector.sheet-pair.json](../../fixtures/kernel/sector.sheet-pair.json) | Choose A1 and move B by −4 mm in Y. | The area grows from 219.110 to 283.545 mm². A highlight can extend across both edges of the diagram. The region stays connected. |
| [sleeve.sheet-pair.json](../../fixtures/kernel/sleeve.sheet-pair.json) | Choose A1 and move B by 1 mm in Z. Undo and thicken A by 1 mm at a fit of 0.001 mm. | The area changes from 188.496 to 251.327 mm². Undo restores the shorter band. Its solid has approximately 197.92 mm³ of material and open ends. |
| [perforated.sheet-pair.json](../../fixtures/kernel/perforated.sheet-pair.json) | Choose A1. Under **Cut again** on A, set Z to −4 mm. Choose A2 in the new pair. | The 248.520 mm² middle strip keeps the window across the seam. The bottom opening belongs to A1. Save the pair, then thicken A by 1 mm at a fit of 0.001 mm. Expect about 260.93 mm³. |

On an unmodified sleeve open **Openings** on A. Name a window and
enter U = 0, V = 0.25, width = 0.06 and height = 0.10. These are
centre coordinates and full dimensions in the unit parameter chart.
One opening appears at both edges. Use **Fill** beside its name to
recover the material. Its name stays in the history. Use a fresh
name for a new hole or undo the fill to restore the original window.
This edits the input. Review changed selections before saving.

**Cut again** requires one connected selected sheet. The opposite
sheet supplies the cutter. Move it or provide a replacement Sheet
recipe. The old selection becomes an input on its original side.
Pick areas again after the cut. Undo restores both earlier selections.
Use **Move sheet** instead to adjust the current cut.

Save the pair before switching to the new scene. The selected open
sheet can also be inspected using `sheet-face` and `sheet-charts`.
The [construction record](FREEFORM_TO_DELIVERY.md#follow-a-cut-through-a-periodic-seam)
lists the current limits on winding cuts and additional trims.

### Cut a twisted sleeve

Choose **Intersect sheets → Cut a twisted sleeve**, or open
[twisted-rule.sheet-pair.json](../../fixtures/kernel/twisted-rule.sheet-pair.json).
A is a full sleeve. B runs between two opposite rising rails. Each
orange intersection follows the sleeve twice. Select A1 or A2 to
keep one strip of 251.327 mm². The cutter has three selectable regions.

1. In **Twisted cut** on B, set both radii to 8 mm.
   Keep the height at 8 mm and the overhang at 4 mm. **Update cut**
   should give 201.062 mm² for the retained strip.
2. Try −2 turns for the opposite hand. Check the highlighted region
   after changing direction. Choose again if an old key is missing.
3. To change just one rail, move pole 2 on rail 2 by 0.02 mm in Z.
   **Undo** returns to the dimensional controls. These controls are
   available only while both surfaces still match the preset.
4. Restore the original pair. Save it with one A region selected,
   reopen, then thicken A by 0.25 mm with 0.001 mm tolerance.
   Keep the pair for further rail edits. The STEP file carries the solid.

For a taper, open [tapered-cut.sheet-pair.json](../../fixtures/kernel/tapered-cut.sheet-pair.json)
or set **Base radius** to 10 and **Top radius** to 6. At 8 mm high
each strip measures 224.794 mm². Change the top radius to 12 to
flare the sleeve. Overhang is measured from the largest radius anywhere along the
profile. Equal rims with zero bulge restore a cylinder. The dimensions are recovered from the
two source surfaces when you reopen a saved pair.

For a [barrel](../../fixtures/kernel/barrel.sheet-pair.json), use
10 mm at both rims, height 8, overhang 2, two turns, **Bulge** 2 and
**Cutter bow** 0. Select A1. The strip measures 325.047 mm².

- Bulge changes the radius at half height relative to the average
  of the two end radii. Enter −2 for a waist of radius 8 mm.
  The strip now measures 251.897 mm². Undo to restore the barrel.
- Enter 0.5 for **Cutter bow**. This bends the cutting surface
  between its two rails. The two strips now have different areas,
  321.829 and 328.265 mm². Save the pair and reopen it to adjust
  the bow or edit the control net directly. To recover the preset
  after a control point edit, undo the edit.
- A profile that reaches the axis cannot form a sleeve. Increase
  the bulge and submit again. The prior selection remains available.

See [limits and independent measurements](FREEFORM_TO_DELIVERY.md#bend-both-surfaces).

To test a cut through an opening, start with the default pair.
On A add an opening called `port`, centred at (0.25, 0.5) with width
and height both 0.06 in the parameter chart. A keeps two regions.
On B the orange dashed ends mark two imprints. Fill `port` to
restore all three regions of B.

The centre view shows the folded cutting surface. The diagrams on
either side are parameter views. Use them to distinguish pieces
that cover one another in the centre view.
See the [construction and limits](FREEFORM_TO_DELIVERY.md#find-winding-cuts-from-the-rails).

### Cut a window or cross two pipes

Use **Edit both sheet recipes** to load a pair, or give the workbench its
path at startup. Open the two parameter diagrams beside the model.
On a closed surface the left and right edges are the same meridian.

1. Open [window.sheet-pair.json](../../fixtures/kernel/window.sheet-pair.json).
   Select A1. The patch on the cylinder measures 19.932 mm². B1
   spans the same spatial boundary on a different sheet and measures
   20.281 mm². On B use **Move sheet** with X 0.16, Y 0.12, Z 0 mm.
   A1 shrinks to 11.944 mm². Save the pair, undo, redo and open
   the saved pair. From the original position, a shift of X 0.8,
   Y 0.6, Z 0 removes the intersection. The edit is refused and
   the prior selection remains. Thicken the original A1 by 0.25 mm
   with tolerance 0.001 mm to export the plug.
   Repeat with [window-knots.sheet-pair.json](../../fixtures/kernel/window-knots.sheet-pair.json).
   Expand the pole editor on B. Its 5 × 4 net has the same shape
   as the original 3 × 2 net. The same two areas and selections
   should survive the four added knot lines. Moving B outward again
   leaves A1 at 11.944 mm².
   For a flatter turn, open [quartic-window.sheet-pair.json](../../fixtures/kernel/quartic-window.sheet-pair.json).
   A1 measures 22.191 mm² and B1 measures 22.793 mm². In the pole
   editor on B, the middle column lies on the knot that touches the
   opening. Select A1, repeat the 0.16 and 0.12 mm move and undo.
   The same region should return with its original area.
   Open [degree-ten-window.sheet-pair.json](../../fixtures/kernel/degree-ten-window.sheet-pair.json)
   and select A1. The 11 × 3 net on B gives a flatter opening.
   A1 measures 23.965 mm² and B1 measures 25.230 mm². Repeat
   the same move. The two small pieces now measure 17.611 and
   18.004 mm². Undo before thickening the original patch.
   Keep only A1 and use **Thicken in a new scene** with 0.25 mm and tolerance
   0.001 mm. Expect about 6.066 mm³. Reopen the original pair and
   repeat on B1 for about 6.687 mm³. Save the editable pair before
   sending the solid to another system. The [exchange check](FREEFORM_TO_DELIVERY.md#window-checks-and-limits)
   found that Open CASCADE 7.9.3 could reopen A1 but could not
   transfer B1's original degree-39 spline edges. For that reader,
   open [the B1 solid](../../fixtures/kernel/degree-ten-plug.scene.json)
   and choose **Compatible STEP · ZIP**. Open `exchange.step` in
   the receiver. The ZIP also contains the applied scene and the
   [error report](../NATIVE_SCENE.md#degree-limited-sheet-exchange).
   The extra download appears for a single eligible spline sheet
   with a spatial degree above 25. **Export STEP** still returns
   the original. The initial view hides poles far outside the trim.
   Click **Poles** to see all 33 handles and click again to fit the part.
   For the [degree-fourteen window](../../fixtures/kernel/degree-fourteen-window.sheet-pair.json)
   the cutter extends over 8 metres. Use the two parameter views
   to select A1 and B1. Check 24.352 and 25.916 mm². Move B by
   (0.16, 0.12, 0) mm and check 18.158 and 18.672 mm². Undo,
   redo and undo again. A move by (0.8, 0.6, 0) mm would lose
   the opening. Check that the rejected edit preserves both picks.
   Reopen the original pair and thicken A1 alone by 0.25 mm at
   0.001 mm tolerance. The [rewritten STEP](FREEFORM_TO_DELIVERY.md#close-a-turn-at-a-knot-corner)
   reopens at about 6.164 mm³ with four recoverable faces.
2. Open [return.sheet-pair.json](../../fixtures/kernel/return.sheet-pair.json).
   The tool ends partway across the window. Its remaining arc
   returns to the same edge of B and bounds a 7.254 mm² region B2.
   On A both tips lie inside the sheet. A remains a single region
   of 502.655 mm² with an imprint.
3. Open [pipe.sheet-pair.json](../../fixtures/kernel/pipe.sheet-pair.json).
   Select A3 to keep the large sleeve with two windows. Select B2
   for the length of the cross pipe inside the sleeve. Shift B by
   0.5 mm in Z and undo. Both selections survive. Save the pair for
   editing. Thicken B2 separately to export the inner section.
4. In [variable-pipes.sheet-pair.json](../../fixtures/kernel/variable-pipes.sheet-pair.json)
   select A3 and B2. On B move control points (3, 2), (2, 2) and
   (4, 2) up 0.3 mm each in Z. The first edit alone creates a
   crease. Apply all three before thickening. B2 should change
   from 258.011 to 262.455 mm². Keep the pair to preserve both nets.

The [construction record](FREEFORM_TO_DELIVERY.md#follow-a-section-through-a-reversal)
gives the independent measurements and limits.

### Draw a spiral

Open [spiral.sheet-pair.json](../../fixtures/kernel/spiral.sheet-pair.json).
The strip turns twice around a cylinder. The plane cuts it in half.
Choose **All** on A to see the complete 100.531 mm² strip.

1. Under **Wrapped outline** choose **Remove outline** to start from
   the sleeve. Enter these four rows in **Outline points**, then
   **Apply outline**. The workbench closes back to the first point.

   ```text
   -0.125 0.1
   0.125 0.1
   2.125 0.9
   1.875 0.9
   ```

2. Read each row as a turn in the surface parameter and a fractional
   height. Keep the heights clear of 0 and 1. Leave the turns unwrapped.
   To double the width, replace the first column with −0.25, 0.25,
   2.25 and 1.75. Apply and select both halves for 201.062 mm². If
   the strip touches itself, correct the draft. The saved model still
   holds the previous outline.
3. Undo the width change. Under **Openings** add `port` at U = 0.50,
   V = 0.70, width 0.06 and height 0.04. Select both pieces again.
   The remaining area is 99.408 mm². Save the pair to preserve the
   editable outline. Thicken by 0.25 mm at 0.001 mm fit and export STEP.

For a curved cutter open `spiral-saddle-3.sheet-pair.json` in the
native verification output. Select A1 and thicken as above. Compare
the STEP volume with the [exchange measurements](FREEFORM_TO_DELIVERY.md#cut-a-spiral-across-multiple-turns).

Use the [full recipe](../NATIVE_SCENE.md#periodic-sheet-results) for
curved or weighted edges. Only straight, unweighted segments appear
in the point editor.

### Cut a closed ring

Open [ring-pair.sheet-pair.json](../../fixtures/kernel/ring-pair.sheet-pair.json).
The orange circles belong to both sheets. On each square, left meets
right and top meets bottom. Two shaded strips on opposite borders can
belong to the same region. Use the numbered area row to select it.

1. Select **A1** and **B2**. Each area is 684.293 mm². Under **Move
   sheet** on B, enter −2 mm for ΔZ. Both selections should now read
   861.325 mm². Save the pair to preserve the relationship.
2. Save the chosen A sheet and use it as the first input to another
   pair. A plane through the axis cuts the retained zone into two
   equal regions of about 430.662 mm². If you replace the original
   cutter with this plane, select the regions again. The winding
   direction has changed.
3. To see a cut interrupted by a hole, open the
   [diagonal band](../../fixtures/kernel/pierced.sheet-pair.json).
   The two edges wind once in both directions. In **Winding band**,
   enter both coordinates of every vertex, including the endpoint.
   For a (1, 1) turn add one to both starting coordinates. A
   **Wrapped outline** closes automatically.

See the [construction checks](FREEFORM_TO_DELIVERY.md#divide-a-sheet-with-two-periods)
for the dimensions and current limits.

### Edit a folded band

Open [folded-band.sheet-pair.json](../../fixtures/kernel/folded-band.sheet-pair.json).
Choose **All** on A. The cut at Z = 4 mm divides a single sheet into
148.221 and 128.239 mm². The dark gaps in the chart are outside the
sheet. Both ends of the chart show the same meridian.

1. Expand **Winding band**. Enter one pair of numbers per line,
   separated by a space. The first gives the position around the
   support in turns of its parameter. The second is chart height
   between 0 and 1. A turn can decrease or go beyond 1. The editor
   closes each rim at its first position plus one turn.
2. To start from the full sleeve, copy both lists, choose **Remove
   band limits**, then paste the lists back and choose **Apply band**.
   Choose both A regions again if the selection changed. For weighted
   curves use the [full recipe](../NATIVE_SCENE.md#periodic-sheet-results).
   The point lists appear only for plain straight segments in UV.
3. Increase every upper height by 0.05. The joined area changes from
   276.460 to 301.593 mm². Undo this edit. If a rim crosses another,
   correct the draft before applying. The saved pair retains the
   last accepted geometry.
4. Add an opening named `slot` at (0.60, 0.15), width and height 0.06.
   Choose both A regions again. The opening is in a returning strip.
   The remaining area is 274.570 mm². Save the pair. Thicken A outward
   by 0.25 mm with 0.001 mm tolerance and export STEP.

For a V seam, try [elliptic-band.sheet-pair.json](../../fixtures/kernel/elliptic-band.sheet-pair.json).
The sleeve is now on **B** and the centre of its elliptical sections
shifts with height. Choose **All** on B. Reduce every lower height by
0.05 and choose **Apply band**. The selected area rises from 237.959
to 259.719 mm². A positive thickness follows the surface normal,
which points inward on this transposed sheet.

## Repair a drawing detail

Choose **Drawings** on a scene or a successful size. The first plan
starts at MM-001, revision A, halfway along each part's Y extent.
Change a size and return to **Drawings** to review it as a draft.
New plans use v6 and keep either a native scene or a guided assembly
with its links. To open an earlier plan directly, try this example.

```sh
moon run --target native --release cmd/workbench -- serve 8080 fixtures/kernel/missing-detail.drawings.json
```

1. The drain has been filled. **Repair detail** shows the old owner
   `panel/loop/drain/0` and a projection of the revised part.
   Choose the face `panel/loop/vent/0` and **Preview changes**.
   Inspect the 3× detail on sheet 2. Select **Enlarge** to scroll
   through the dimensions. You can also pick an edge or vertex.
2. Set the number, revision and section fraction. The fraction must
   lie strictly between 0 and 1. At 0.5 the cut crosses this part at
   Y = 4 mm. Preview again, then **Apply revision**. Use **Undo** and
   **Redo** to move between applied plans.
3. To compare another model, paste its native scene or guided assembly
   under **Use a revised scene** and choose **Check references**.
   Resolve each missing pick. Choose **Use automatic framing** to
   remove an explicit target. Discard the draft to keep the old set.

**Download set** includes the applied drawing plan, report, A3 PDF and
one SVG and DXF per page. An unresolved initial plan has no downloadable
set. During subsequent edits the last applied set stays available at
`/drawings.zip`. Reopen the plan to continue in a new session.
The plan records how to calculate visibility and sections separately.

### Inspect a section through a freeform part

Open the [two-hole section](../../fixtures/kernel/section.drawings.json).
On sheet 2 the plane at Z = 2.5 mm crosses both bores. The settings
panel shows the selected part's area after subtracting both holes,
58.266 mm². Set the offset to 3 mm and preview. The smaller hole
opens out into the perimeter and the area drops to 43.644 mm².
Apply the revision to replace the downloadable set. Undo restores
the closed hole and its previous area.

**Section method** controls both the part and shared section sheets.

- **Automatic** starts with the trimmed solid for each part. The
  panel lists any parts that needed the display mesh.
- **Boundary only** requires closed section curves or a resolved
  miss. An unresolved tangent can prevent a result. Move the plane or
  select **Automatic**. A failed preview preserves the applied set.
- **Display mesh** keeps the sampled cut used by plans v1–v5. Mesh
  sections omit boundary loops and area. Existing plans keep this
  setting unless changed.

In the [report](FREEFORM_TO_DELIVERY.md#section-a-trimmed-solid)
look under `parts[].section` for the method, model-space curves,
source faces and signed areas. The area is in the cutting plane.
The vector sheets draw curved outlines with short straight strokes.

### Cut exactly on a face or through a saddle

Open the [stepped bracket](../../fixtures/kernel/step-cut.drawings.json)
on sheet 2. Keep **Boundary only**. At 4 mm the plane lies on the
blind floor. The entire rectangle contains material. Preview 4.01 mm
to open the bore. At 10 mm the bore is still open and the boss meets
the stock without an internal outline. At 10.01 mm only the 6 × 6 mm
boss remains. A single point or line of contact adds no area.

On the [saddle](../../fixtures/kernel/saddle-cut.drawings.json) the
plane at 2 mm crosses four branches at the centre. Sheet 2 shows two
separately hatched rectangles. The rail misses the plane.

### Inspect a cut with zero slope

Open the [stationary line](../../fixtures/kernel/tangent-cut.drawings.json).
The plane at 2 mm follows a whole line with zero slope. Sheet 2
shows the half of the panel that contains material, 40 mm².
The report identifies the dividing curve as `tangent/top`.

On the [crossed cubic roof](../../fixtures/kernel/cross-cut.drawings.json)
two such lines meet. At 2 mm the hatched rectangles touch at one
corner. Set the offset to 2.125 mm and preview. The rectangles
shrink to two separate areas with curved boundaries, 5.664 mm²
in total. Apply to download that revision. Undo restores both
rectangles and the original set.

### Cut through a pointed section

Open the [cusp](../../fixtures/kernel/cusp-cut.drawings.json) and
choose sheet 2. At 2 mm the two curved sides meet at a sharp tip.
The area reads 13.064 mm². Set revision B and offset 2.1 mm.
Preview the rounded end and check the new area of 7.199 mm².
Apply to download B or undo after applying to restore A.

On the [flared roof](../../fixtures/kernel/flare-cut.drawings.json),
sheet 2 at 2 mm has area 11.242 mm². In a separate session open
the [matching sheet pair](../../fixtures/kernel/flare.sheet-pair.json).
A2 and B2 are selected. Check 11.523 mm² on the curved sheet and
11.242 mm² on the flat sheet. Save each open sheet separately.
To change the width, paste the generated file
`singular/5.sheet-pair.json` from the check below into the source
editor and apply it. Both selections grow. Undo restores the pair.

On the [quartic roof](../../fixtures/kernel/quartic-cut.drawings.json)
preview 2 mm with **Boundary only**. Sheet 2 reads 11.609 mm².
The [same roof and plane](../../fixtures/kernel/quartic.sheet-pair.json)
give 11.883 mm² for A2 and 11.609 mm² for B2. Switch the source to
`quadratic/5.sheet-pair.json` from the second check below. Confirm
both selected regions survive, then undo to restore the first pair.

On the [coupled roof](../../fixtures/kernel/coupled-cut.drawings.json)
preview 2 mm. The boundary area is 11.615 mm². In the
[matching pair](../../fixtures/kernel/coupled.sheet-pair.json)
A2 is 11.889 mm² and B2 is 11.615 mm². Change the source to
`coupled/4.sheet-pair.json` from the third check below. Both
selections widen to 13.906 mm² and 13.574 mm² respectively.
Download each selection, then undo and compare the original pair.

On the [third branch](../../fixtures/kernel/third-cut.drawings.json)
preview 2 mm with **Boundary only**. Check the reentrant outline
and 28.431 mm² on sheet 2. In the [matching pair](../../fixtures/kernel/third.sheet-pair.json)
check A2 at 28.649 mm² and B2 at 28.431 mm². Replace the source
with `third/1.sheet-pair.json` and check 29.282 and 29.042 mm²
before undo. Changing the rim of a saved selection can require
an explicit new pick even if two regions still exist.

Open [two touching branches](../../fixtures/kernel/touch-cut.drawings.json)
and preview 2 mm with **Boundary only**. On sheet 2 the two
lobes meet at one point and enclose 16.657 mm² in total. In
[the corresponding pair](../../fixtures/kernel/tacnode.sheet-pair.json)
inspect four regions per surface. A2 and B2 are the left lobe
on each surface. Replacing the source with `touch/4.sheet-pair.json`
changes the weights and preserves the selected side. To check
both lobes, open `touch/0.both.sheet-pair.json`. Each side keeps
two separate sheets. The flat areas add to the solid section.

Open [equal curvature](../../fixtures/kernel/osculating-cut.drawings.json)
and preview 2 mm with **Boundary only**. Check the two loops
and 14.259 mm² on sheet 2. In the [matching pair](../../fixtures/kernel/osculating.sheet-pair.json)
check A2 at 7.235 mm² and B2 at 7.130 mm². Change the source to
`higher/2.sheet-pair.json` to widen the section to 15.851 mm².
Undo, then use `higher/4.sheet-pair.json`. The point of contact
moves in the parameter charts. The physical areas stay unchanged.
For fourth-order separation, open `eighth/0.both.sheet-pair.json`
and check two sheets per side and 11.404 mm² in total on B.
Open `higher/0-step.drawings.json` or `eighth/0-step.drawings.json`
from the same verification run. These plans use the imported
STEP solid. Check the same section areas and two loops without
sampling. The original control net remains in the source scene.

Open [two contacts](../../fixtures/kernel/double-cut.drawings.json) and
preview 2 mm with **Boundary only**. Check three loops on sheet 2
and 7.699 mm². In [the two sheets](../../fixtures/kernel/double.sheet-pair.json)
the middle region is selected on both sides. Keep the picks while
replacing the source with `2.sheet-pair.json` from the `--double`
run. B3 grows from 1.333 to 4.070 mm². Undo and add regions 2
and 4 to each selection. Each sheet should retain three separate
interiors. The total flat area matches the original solid section.

Open [different tangents](../../fixtures/kernel/bent-cut.drawings.json).
Select panel and preview 2 mm with **Boundary only** for both
visibility and sections. Check three regions on the second page.
Enter 2.001953125 mm. The centre contracts to a point, leaving
two regions with a combined area of 5.754 mm². The position
panel shows rounded coordinates. Use the downloaded
`parts[0].section.contacts` in `drawings.json` for the original
coordinates, face index, source names and contact normal.

Run [the height sweep](FREEFORM_TO_DELIVERY.md#follow-a-curved-ridge).
In the sheet editor open `bent/0.sheet-pair.json` and replace
the source with `levels/peak.sheet-pair.json`. Check that each
side shows one missing pick. Select regions 2 and 3 on each
sheet to retain the two outer pieces. Undo five times to
recover the original middle region.

Open [varying transverse scale](../../fixtures/kernel/splay-cut.drawings.json).
At 2 mm the three regions total 7.330 mm². At 2.001953125 mm
the centre is a single point and the remaining area is 5.369 mm².
Use the [two verification commands](FREEFORM_TO_DELIVERY.md#separate-arms-on-a-rational-ridge)
to generate the sheet pairs. Replace `splay/0.sheet-pair.json`
with `splay/2.sheet-pair.json` to widen the middle selection.
The selected plane area grows from 1.370 to 4.248 mm².

Open [an extra branch](../../fixtures/kernel/spur-cut.drawings.json).
Preview 1.95 mm with **Boundary only** to see two holes. At
2 mm the two material loops total 16.246 mm². At 2.1 mm there
are three narrow regions against the straight upper edge, totalling
1.704 mm². The smallest is easier to measure than to see on paper.

Run [the return checks](FREEFORM_TO_DELIVERY.md#a-third-transverse-branch).
Open `spur/0.sheet-pair.json` and replace it with
`spur/2.sheet-pair.json`. B3 grows from 1.336 to 4.128 mm².
Undo and replace the pair with `spur-levels/rim.sheet-pair.json`.
Both sheets still have four regions but neither has an enclosed
middle region. Select 2, 3 and 4 on each side. After the first
click restores a selection the next clicks extend it. Undo seven
times to return to the original pair.

At 1.948559670781893 mm the two holes close. Select panel and
look below the offset for both isolated contacts. In the sheet
editor try `spur-levels/minimum.sheet-pair.json` and
`spur-levels/peak.sheet-pair.json` separately from the original.
Select A2 and B2. The plane areas are 52.057 and 14.096 mm².
Undo three times after each edit to restore the original pair.

To check refusal, enter 1.948559670782093 mm. At the displayed
precision this looks like the same position. The kernel cannot
resolve the separation there. The applied plan remains available.
Choose **Automatic** to see the sampled panel or restore the exact
minimum above to recover both contacts.

### Inspect hidden lines

For a close pair, open [two crowns](../../fixtures/kernel/profiles.drawings.json).
Sheet 3 shows both parts in plan. In front they appear to share
one outline at paper scale. Download the set. In `drawings.json`,
look under `visibility.views` for `assembly-front`. The three
contour intervals of `back` change visibility at X = 1.25 and
8.75 mm. The middle interval is hidden.

Open the [plate and rail](../../fixtures/kernel/boundary.drawings.json)
and choose **Assembly views** on page 3. The dashed rear edge becomes
solid inside the circular opening. The plan, front and right views
share one scale. Check the method beside each view and the boundary
count in the workbench footer.

For a curved opening, try the [inclined ring](../../fixtures/kernel/ring.drawings.json).
On page 3 the rail reappears through the ring for 2 mm in plan.
Compare the dashed portions with the front view, where the ring sits
above the rail. The [calculation record](FREEFORM_TO_DELIVERY.md#visibility-through-an-inclined-ring)
explains the fitted face contours in the downloaded report.

Open the [raised crown](../../fixtures/kernel/fold.drawings.json)
to see a fold whose position changes across a weighted surface.
Compare the far edges of the isometric view on sheet 1 with the
front view on sheet 2. In the download, open `drawings.json` and
inspect the first entry under `visibility.views`. Each face interval
has a contour, start, end and hidden flag. A `Trace` follows a fitted
branch. The [calculation record](FREEFORM_TO_DELIVERY.md#visibility-on-folded-spline-faces)
gives independent checks and the remaining limits.

Open the [drilled crown](../../fixtures/kernel/port.drawings.json)
with **Boundary only**. On sheet 2 compare the two circles in plan
with the front view. The top outline dips between the two sides
of the larger opening. The smaller opening lies behind the ridge.
On sheet 1 its rim interrupts the oblique contour. The
[inspection record](FREEFORM_TO_DELIVERY.md#clip-a-fold-at-an-opening)
gives the positions of the four stops in model coordinates.

To inspect a hollow part, open the [linked handle](../../fixtures/kernel/linked-handle.configurations.json)
and create a drawing. Examine the right view on the assembly sheet.
Switch to **Boundary only** and preview the drawing. Both the 100 mm
plate and the 95 mm revision resolved all ten views in the tested
plans. Allow about 15 seconds per rebuild on the test machine.

```sh
moon run --target native --release cmd/workbench -- serve 8080 fixtures/kernel/boundary.drawings.json
```

- **Automatic** is the default for new drawings. It attempts each
  projection from trimmed faces and edges. The panel names any views
  that needed a display mesh. Check `visibility.views` in the downloaded
  report for the method and any reason for fallback.
- **Boundary only** requires every projection to resolve. A failure
  keeps the last applied drawing. Choose **Automatic** to review the
  available views. Use **Section method** to set the cut policy.
- **Display mesh** preserves the v1–v4 workflow. These plans include
  the isometric and individual parts. Switch to **Automatic** and
  preview to include the combined three-view sheet on assemblies.

### Cut an inclined section

Open the [crown plan](../../fixtures/kernel/oblique.drawings.json)
with `serve` and view sheet 2. Under **Section normal**, enter the
X, Y and Z components of a nonzero direction. Try 1, 1, 1 through the
middle at 0.5, then 0, 0, 1 for a horizontal cut. **Preview changes**
shows the signed plane offset in millimetres. The arrows in **Cut
location** indicate the viewing direction. **Apply revision** keeps
the direction when you change size. Use 0, 1, 0 for a Y cut.

The position runs from the low to the high end of each part's bounding
box projected along the normal. A plane near an extreme can miss the
material. For example, try 0.995 on the initial crown. Move the plane
back towards the centre to recover a visible section. On an assembly
the same fraction may put each part's cut at a different offset.

### Cut an assembly and check dimension limits

Open the [bracket and rails](../../fixtures/kernel/limits.drawings.json).

```sh
moon run --target native --release cmd/workbench -- serve 8080 fixtures/kernel/limits.drawings.json
```

1. Choose **Assembly section** on sheet 2. The plane at Z = 15 mm
   cuts all three parts. Match the leader numbers to the list. Both
   rails have open centres. Set **Offset** to 35 mm and preview.
   The bracket drops out and the rails remain. **Shared plane** keeps
   the signed distance from the world origin along the unit normal.
   Choose **Per part** to revert to a fractional cut.
2. Inspect `bracket` and expand **Tolerances**. The lower and upper
   entries are signed deviations in mm. The 6 mm diameter `mount-b`
   starts at 0 and +0.025. Enter −0.01 and +0.03 and preview. Its T1
   row now permits 5.99 through 6.03 mm. The panel shows the limits
   and page number. Clear both fields to remove the allowance.
3. Apply the revision and download the set. Reopen the plan to change
   the plane or individual allowances. An edit to the nominal dimension
   recalculates both limits. A missing part or named dimension blocks
   delivery. Restore the source or use **Remove missing tolerances** to
   clear only the unresolved entries on the indicated part.

Overall X, Y and Z are measured on the placed part's world bounds.
Named lengths, distances and diameters use the model's measurement
references. T1, T2 and subsequent identifiers are local to one part
and revision. The table is a design annotation. It does not inspect a
physical part or assign a tolerance grade.

### Control a face against a datum

Use **Drawings → Geometric tolerances** to add a requirement to
the selected part. Choose a face and enter the **total** zone
width in mm. **Preview control** shows the proposed page. Only
**Apply revision** changes the files available for download.

| Control | Selection | Check |
| --- | --- | --- |
| Surface profile | One trimmed face | A 0.12 mm zone gives equal offsets of 0.06 mm about the nominal surface. |
| Flatness | A plane or a planar rational surface | Every pole must lie in the same plane within the modelling tolerance. |
| Cylindricity | One patch of an analytic cylinder | Check the complete set of connected cylindrical patches on the page. |
| Parallelism or perpendicularity | Two different planes | Choose the controlled face first and then the datum. |
| Angularity | Two different planes and a basic angle | Enter an acute angle or leave it blank to preview the current angle. The plan records that number as a fixed requirement. |

**Try a change.** Open the [sweep plan](../../fixtures/kernel/floor-controls.drawings.json).
G1 on page 4 marks one wall. G2 on page 5 controls floor flatness.
G3 on page 6 uses the start face as datum D1. The heavy lines
locate the boundaries of the selected faces in sampled wire views.
The right-hand view isolates the boundary for a form control and
shows the datum for an orientation control.

1. Open the [sweep scene](../../fixtures/kernel/blind-passage.scene.json)
   in a separate session. Change bore1's floor to 0.625. Copy its
   saved scene into **Use a revised scene** on the drawing and
   check references.
2. The required angle is about 11.31° and the model now measures
   18.43°. Retain the requirement by discarding the draft and
   correcting the model. To accept a changed requirement, clear
   **Angle** on G3 and preview. Check the datum and both other
   controls before applying revision B.
3. Changing the opening to **Through** removes the floor. Restore
   the feature, explicitly select a replacement or remove each
   affected control. An unresolved standalone plan has no PDF,
   report or drawing bundle. An unresolved draft leaves the
   applied set available at its original download URLs.

**Repeat on the [plate](../../fixtures/kernel/plate-controls.drawings.json).**
Parallelism and perpendicularity share D1. Either half of the left
bore selects the same cylindrical wall. The separate right bore is
outside G3. Older anonymous cutters need distinct feature names to
support persistent annotations. Their diameters remain editable.
These are nominal design requirements. No deviation of a manufactured
part is measured.

### Locate a bore and control runout

Open the [two-bore plate](../../fixtures/kernel/position.drawings.json).
On G4 and G5, pages 6 and 7, compare the three datum views in
order. D2 is the top, D3 the left and D4 the front. The primary
normal points out of the part. X points inward from the second
plane. Y follows the right-hand rule. The three planes meet at
(0, 0, 12) mm. The left and right axes are at (15, 27) and
(75, 27) mm in this frame. The 0.08 mm zone is a diameter.

1. Choose **Axis position**, a cylinder and the primary plane.
   Open **Position · datum frame** and select two perpendicular
   planes. Enter both coordinates or leave both blank to read the
   current position. Apply only after checking the preview.
2. Open the verifier's `moved-bore.drawings.json`. The part has been
   rotated. The square marks X = 15 and the cross marks X = 18 in
   the datum view. Y stays at 27. To retain the old requirement,
   restore the model. To revise it, set X to 18 or clear both fields.
   Preview G4, apply, undo and redo. Delivery resumes after repair.
3. On the [sleeve](../../fixtures/kernel/runout.drawings.json), choose
   a barrel patch of the inner bore as the datum. G1 specifies
   circular runout on the outer cylinder, G2 total runout on the
   end face. Reversing the selected half of the bore retains D1.
   The `eccentric` example needs a nominally coaxial model.

Run this from the repository root after building the package below.

```sh
moon run --target native scripts/verify_axis_controls.mbtx "$run/package/bin" "$run/axes"
"$run/package/bin/moonmold" serve 8080 "$run/axes/moved-bore.drawings.json"
```

See the [nominal checks and replay results](V37.md#ordered-datums-position-and-runout).

## Build and verify

From the repository root, choose a fresh directory under the suite root.
The native toolchain needs a C compiler. No package-manager installation
for a browser or script runtime is involved.

```sh
moon fmt
moon info --target native
moon check --target native --warn-list +unnecessary_annotation
moon test --target native --release --strip
run=$(mktemp -d /Users/kq/moonsuite/moonmold.XXXXXX)
moon run scripts/package_native_scene.mbtx "$run/package"
moon run scripts/verify_native.mbtx "$run/package/bin" "$run/checks"
moon run scripts/verify_fold.mbtx "$run/package/bin" "$run/folds"
moon run scripts/verify_sections.mbtx "$run/package/bin" "$run/sections"
moon run scripts/verify_profiles.mbtx "$run/package/bin" "$run/profiles"
moon run --target native scripts/verify_high_profiles.mbtx "$run/package/bin" "$run/high"
moon run --target native scripts/verify_branch_factors.mbtx "$run/package/bin" "$run/branches"
moon run --target native scripts/verify_branch_factors.mbtx "$run/package/bin" "$run/junctions" --junctions
moon run --target native scripts/verify_branch_factors.mbtx "$run/package/bin" "$run/triple" --triple
moon run --target native scripts/verify_branch_factors.mbtx "$run/package/bin" "$run/pinch" --pinch
moon run --target native scripts/verify_branch_factors.mbtx "$run/package/bin" "$run/cubic" --cubic
moon run --target native scripts/verify_branch_factors.mbtx "$run/package/bin" "$run/quartic" --quartic
moon run --target native scripts/verify_shared_arc.mbtx "$run/package/bin" "$run/shared"
moon run --target native scripts/verify_shared_arc.mbtx "$run/package/bin" "$run/perspective" --perspective
moon run scripts/verify_stationary.mbtx "$run/package/bin" "$run/stationary"
moon run scripts/verify_singular.mbtx "$run/package/bin" "$run/singular"
moon run scripts/verify_singular.mbtx "$run/package/bin" "$run/quadratic" --quadratic
moon run scripts/verify_singular.mbtx "$run/package/bin" "$run/coupled" --coupled
moon run scripts/verify_singular.mbtx "$run/package/bin" "$run/third" --returning
moon run scripts/verify_singular.mbtx "$run/package/bin" "$run/touch" --touch
moon run scripts/verify_singular.mbtx "$run/package/bin" "$run/higher" --osculating
moon run scripts/verify_singular.mbtx "$run/package/bin" "$run/eighth" --eighth
moon run scripts/verify_singular.mbtx "$run/package/bin" "$run/double" --double
moon run scripts/verify_singular.mbtx "$run/package/bin" "$run/bent" --bent
moon run scripts/verify_ridge.mbtx "$run/package/bin" "$run/bent" "$run/bent-levels"
moon run scripts/verify_singular.mbtx "$run/package/bin" "$run/splay" --splay
moon run scripts/verify_ridge.mbtx "$run/package/bin" "$run/splay" "$run/splay-levels" --splay
moon run scripts/verify_singular.mbtx "$run/package/bin" "$run/spur" --spur
moon run scripts/verify_ridge.mbtx "$run/package/bin" "$run/spur" "$run/spur-levels" --spur
"$run/package/bin/moonmold" serve 8080
```

The package check also writes [two ring drawings](FREEFORM_TO_DELIVERY.md#reuse-geometry-across-sightlines)
under `ring-pair-a0` and `edited-a0`. Inspect the two positive sectors
at y = 0 and the hidden lower rims in plan. The adjacent JSON plans
replay the same selected region before and after moving the second sheet.

The [fold check](../../scripts/verify_fold.mbtx) rebuilds a drawing
at 13 pole heights. It compares reported cubic contours with a separate
height calculation and tests occlusion along the eye direction.
It repeats the check with two holes, then rebuilds ten other trimmed
parts in boundary mode. Three have a common roof whose retained width
can be checked directly from the two surface equations.

The [section check](../../scripts/verify_sections.mbtx) integrates
the crown at twelve cutting planes independently of the geometry kernel.
It checks hatch segments at the base, inside the part and on the roof rim.

The [profile check](../../scripts/verify_profiles.mbtx) moves one
roof above and below the other and checks its hidden intervals at
three pairs of analytically chosen crossing positions.

The [high degree profile check](../../scripts/verify_high_profiles.mbtx)
builds eight pairs of crossing roofs and one pair with coincident
outlines. Open `high/0/review.pdf` and compare the four
rear intervals in `high/0/drawings.json` with the
[calculated crossing positions](FREEFORM_TO_DELIVERY.md#intersect-high-degree-profiles).
The gap can be narrower than the printed line. In
`high/8/drawings.json` the rear contour is hidden throughout.

The [mixed branch check](../../scripts/verify_branch_factors.mbtx)
compares the [two contacts](FREEFORM_TO_DELIVERY.md#separate-mixed-stationary-branches)
on eight editable roofs. Open `branches/0/review.pdf` and the
STEP copy in `branches/0-recut/review.pdf`. In `branches/0.json`
look for one seam and one tangency. Both selections persist after
the weight edit in case 2. Reversing the height in case 4 requests
repair on both sides. For [cases 5 to 7](FREEFORM_TO_DELIVERY.md#follow-a-cut-through-a-tangent-curve),
compare `from_mm.x` and `to_mm.x` on the four front-view contour
intervals before and after importing the solid. Both projected
curves change visibility at the same physical point.

For [two crossing cuts](FREEFORM_TO_DELIVERY.md#split-two-crossing-cuts),
compare page 3 of `junctions/0/review.pdf` and `junctions/3/review.pdf`.
Hatching moves from the upper and lower sectors to the side sectors.
The section has two loops in both files. Check the four seam pieces
under `division.seams` in `junctions/0.json`. The two retained faces on
each support stay separate. Case 3 reverses the height, so both repair
flags must be true and no selected faces should be rebuilt.

For [a three-way crossing and a pinched strip](FREEFORM_TO_DELIVERY.md#separate-multiple-cuts-and-a-pinched-strip),
open `triple/0/review.pdf` and `pinch/3/review.pdf`. On sheet 3
the hatched regions meet only at the central vertex. Check the
three loops in the first section and two in the second. In both
series, cases 1 and 2 move the vertex while retaining the two
selected regions. Cases 3 through 5 invert the height and request
repair. The selected faces are written separately so each can be
reopened using `sheet-face`.

For [higher-order contact](FREEFORM_TO_DELIVERY.md#follow-a-higher-order-contact)
open `cubic/3/review.pdf` and `quartic/3/review.pdf`. On sheet 3
compare the two wedges. Their combined areas are 2.5 and 1 mm².
The distinction is easiest to see in the material left of the
contact. Check `division.seams` in the corresponding JSON for the
four exact arms. Case 1 moves their common endpoint to x = 5.7 mm.

For [a shared arc](FREEFORM_TO_DELIVERY.md#follow-a-shared-arc), compare
sheet 3 in `shared/0/review.pdf` and `shared/3/review.pdf`. The first cut
leaves one connected section. Reversing the height leaves just two
wedges. On the [original sheets](../../fixtures/kernel/shared-arc.sheet-pair.json)
the two wedges can be selected separately. The shared middle arc
appears under `division.tangencies`. It supplies no cutting edge.
Choose **All** on B, then undo to recover both wedges.
Thicken B by 0.25 mm at 0.001 mm tolerance to get two solids.
Reopen the original pair to repeat on A. The command above also
saves `shared/0.plane.scene.json` and `shared/0.roof.scene.json`.
Each file embeds both support recipes. The corresponding STEP files
are in `shared/0.plane-step` and `shared/0.roof-step`.
To [shorten the planar cutter](FREEFORM_TO_DELIVERY.md#move-a-cutter-through-a-junction),
change U on B to 0.05–0.89 and keep V at 0–1. A has one region
and B has three. Undo and change U to 0.3–0.65 to keep only
the tangent arc. Undo again before thickening the original picks.

Open the [saddle pair](../../fixtures/kernel/saddle-arc.sheet-pair.json)
to [repeat the cut on a curved grid](FREEFORM_TO_DELIVERY.md#transfer-a-cut-between-curved-grids).
The two sheets use different parameter lines. Keep the two end regions
on each sheet. Choose **All** on B, undo, redo and undo again. Save
the pair and compare with the input. In the native shared arc check
compare `shared/saddle-0.json` through `shared/saddle-2.json` and
reopen the four individual `.sheet.json` files for each pair. The
second case mirrors the distortion and changes both end stations.
For the first pair the same command [draws both retained regions](FREEFORM_TO_DELIVERY.md#draw-both-end-regions)
after thickening. Open `shared/saddle-0.saddle-paper/review.pdf` and
`shared/saddle-0.roof-paper/review.pdf`. Compare sheets 4 and 5
with their counterparts in the two `-read-paper` directories. Check
the cut at y = 3.88 mm and the hidden edges under the curved lip.

Repeat this selection with the [perspective pair](../../fixtures/kernel/perspective-arc.sheet-pair.json).
This changes both surfaces, including their weights. The camera stays
independent. Follow the [rational height check](FREEFORM_TO_DELIVERY.md#cut-a-rational-height-field)
and compare `perspective/saddle-0.json` through `perspective/saddle-2.json`.
Keep the two wedges on each side, then thicken by 0.25 mm with
0.001 mm fitting tolerance. Use a fresh copy of the pair for each side.
Section the pair at y = 3.4 mm. In a second STEP writer open
`perspective/saddle-0.roof-step/model.step` and
`perspective/saddle-0.saddle-step/model.step`. Save them under
`$run/perspective-exchange` as `roof.step.stp` and `saddle.step.stp`.
This run compares the two rewritten pairs with fresh source builds.

```sh
moon run --target native scripts/verify_shared_arc.mbtx "$run/package/bin" "$run/perspective-recut" --perspective --rewritten "$run/perspective-exchange"
```

Open the [bowed pair](../../fixtures/kernel/bowed-arc.sheet-pair.json)
and repeat the two selections. Use y = 4.2 mm for the section.
Generate the [three clipped cases](FREEFORM_TO_DELIVERY.md#compare-curved-projected-rims)
with the first command below. Open `through.sheet-pair.json`,
`contact.sheet-pair.json` and `hole.sheet-pair.json` in the output
directory. Compare the number of regions on A and B and the ends of
each contact. The shorter through cut divides only A.
Open `saddle-3.sheet-pair.json` for the combined bend and perspective
change. Use y = 3.85 mm for this pair. Check both ends of the front
view in `saddle-3.saddle-paper/review.pdf`. Compare the same view
after STEP import under `saddle-3.saddle-read-paper`.

```sh
moon run --target native scripts/verify_shared_arc.mbtx "$run/package/bin" "$run/bowed" --bowed
```

In the second STEP writer, open `bowed/saddle-0.roof-step/model.step`
and `bowed/saddle-0.saddle-step/model.step`. Save the two files as
`roof.step.stp` and `saddle.step.stp` under `$run/bowed-exchange`.
Compare both sections against fresh builds.

```sh
moon run --target native scripts/verify_shared_arc.mbtx "$run/package/bin" "$run/bowed-recut" --bowed --rewritten "$run/bowed-exchange"
```

Open the [turning pair](../../fixtures/kernel/turning-oval.sheet-pair.json).
Both selected recipes follow the enclosed loop. Load `turn-1` and
`turn-2` from the run below as source edits. Undo twice and redo
twice. Compare both sheet downloads with the corresponding
`.a.sheet.json` and `.b.sheet.json` at every step. Repeat with
`lens-0`, `lens-1` and `lens-2`. On the original oval, select all of B,
undo, redo and undo. Thicken A by 0.25 mm at tolerance 0.001 mm and
export STEP. Compare with the solid in `turning/step` by geometry.
The form names the object `sheet-a` and the verifier uses `sheet-a-1`.

```sh
moon run --target native scripts/verify_turning_pair.mbtx "$run/package/bin" "$run/turning" --delivery
```

Open the [touching walls](../../fixtures/kernel/turning-touch.sheet-pair.json).
Keep both whole pieces, then move B by −0.001 mm along X. The marker
becomes a lens, and both old selections need review. Undo should
restore the contact and both original downloads. Moving B outwards
by 0.001 mm from contact leaves no intersection. The rejected edit
must leave the current document intact. For the
[mixed pair](../../fixtures/kernel/turning-mixed.sheet-pair.json),
repeat the source edits above using `point-0`, `point-1` and `point-2`.
Start from the region touching the u = 0 side on each sheet.

Omit `--delivery` for just the fifteen pair checks and thirty panel
replays. With it, compare the [barrel section](FREEFORM_TO_DELIVERY.md#distinguish-an-isolated-touch-from-a-cut)
on page 2 of `wall/a-paper/review.pdf` and `wall/read-paper/review.pdf`.
Also compare page 2 of `oval-paper/review.pdf`
and `read-paper/review.pdf`. The same command makes an assembly
from both `point-0` panels with thicknesses +0.08 and −0.08 mm.
Open `mixed/mixed-paper/review.pdf` and `mixed/read-paper/review.pdf`.
Check the [assembly section and views](FREEFORM_TO_DELIVERY.md#draw-the-shared-cut-in-an-assembly).
For a second writer, re-export `mixed/step/model.step`, import
the result and replace only the scene in
`mixed/mixed-paper.drawings.json`. Keep both methods on `boundary`.
For the oval case re-export
`step/model.step`, import that STEP, replace only the scene in
`oval-paper.drawings.json` and check the
[same transverse section](FREEFORM_TO_DELIVERY.md#follow-both-turning-surfaces).

Open the [partial pair](../../fixtures/kernel/partial-arc.sheet-pair.json)
to keep the right roof panel and left saddle panel. Each sheet has two
regions. Download the selected recipes separately. Change the ranges in
the source, then undo and redo. Compare the results with the three
[natural boundary cases](FREEFORM_TO_DELIVERY.md#cut-different-natural-footprints).

```sh
moon run --target native scripts/verify_shared_arc.mbtx "$run/package/bin" "$run/partial" --partial
```

Open `partial/partial-0-step/model.step` in the second STEP writer.
Save both solids together as `$run/partial-exchange/partial.step.stp`.
The second run cuts the reimported pair at both inclinations. Inspect
page 4 of `partial-0-read-paper/review.pdf` and
`partial-0-read-split-paper/review.pdf` under `$run/partial-recut`.
The small second section must survive the change of writer.

```sh
moon run --target native scripts/verify_shared_arc.mbtx "$run/package/bin" "$run/partial-recut" --partial --rewritten "$run/partial-exchange"
```

Open the [folded saddle](../../fixtures/kernel/folded-saddle.sheet-pair.json)
to inspect a different case. Both cuts pass through the shorter
saddle and stop inside the folded sheet. Select the central strip
on the saddle. The following check generates `keep0` through `keep2`
and repeats each edit with the surfaces swapped.

```sh
moon run --target native scripts/verify_folded_saddle.mbtx "$run/package/bin" "$run/folded-saddle"
```

To [test a second STEP writer](FREEFORM_TO_DELIVERY.md#recover-a-repeated-curve-after-a-second-step-writer),
open each `branches/N-step/model.step` in the second kernel and
save it as `N.step.stp` under `$run/exchange` for N from 0 to 7.
Run the same check against these independently serialized parts.

```sh
moon run --target native scripts/verify_branch_factors.mbtx "$run/package/bin" "$run/reimport" --rewritten "$run/exchange"
```

For the six junctions use a separate directory named `junction-exchange`.
Rewrite each `junctions/N-step/model.step` as `N.step.stp` for N from 0 to 5.

```sh
moon run --target native scripts/verify_branch_factors.mbtx "$run/package/bin" "$run/recut" --junctions --rewritten "$run/junction-exchange"
```

Repeat for `triple`, `pinch`, `cubic` and `quartic`, keeping the
same numeric names in the corresponding exchange directories below.
For `shared`, save the six rewritten parts as `shared-exchange/N.step.stp`.
To include the curved grids, rewrite `shared/saddle-0.roof-step/model.step`
and `shared/saddle-0.saddle-step/model.step` into that same directory
as `roof.step.stp` and `saddle.step.stp`. Supplying either file enables
both checks. Compare the volumes without relying on solid order, then
rebuild both drawings and compare the areas of the four sections.

```sh
moon run --target native scripts/verify_branch_factors.mbtx "$run/package/bin" "$run/triple-recut" --triple --rewritten "$run/triple-exchange"
moon run --target native scripts/verify_branch_factors.mbtx "$run/package/bin" "$run/pinch-recut" --pinch --rewritten "$run/pinch-exchange"
moon run --target native scripts/verify_branch_factors.mbtx "$run/package/bin" "$run/cubic-recut" --cubic --rewritten "$run/cubic-exchange"
moon run --target native scripts/verify_branch_factors.mbtx "$run/package/bin" "$run/quartic-recut" --quartic --rewritten "$run/quartic-exchange"
moon run --target native scripts/verify_shared_arc.mbtx "$run/package/bin" "$run/shared-recut" --rewritten "$run/shared-exchange"
```

The [stationary line check](../../scripts/verify_stationary.mbtx)
moves a crossing, reverses the normal and compares areas and
front and rear visibility intervals. It also integrates four
nearby cuts independently of the kernel and checks 24 pointed sections.

The [singular seam check](../../scripts/verify_singular.mbtx)
varies the width and column weights of a cusp while keeping both
region keys. It reopens each selected sheet, compares each flat region with the
corresponding solid cut and integrates both physical surface areas.
Each of the first three runs checks thirteen STEP round trips and two refusals.
The second run changes the width factor from 1 + gx to 1 + gx².
The third adds a transverse cubic. Its two arms have different widths
and surface slopes. The fourth checks six more STEP solids. A third
root of the cubic now enters the chart. The independent integration
uses two material intervals between the tip and the turn.
All runs check sections and visibility independently. Open
`singular/12.drawings.json` to [move a cut through the weighted roof](FREEFORM_TO_DELIVERY.md#check-the-roof-against-its-floor).
At 0.5 mm the full rectangle remains. At 0.6 mm two small
indentations appear on opposite sides. At 2 mm a cusp remains.

The [ridge check](../../scripts/verify_ridge.mbtx) consumes all six
verification cases from the matching run. It compares the section
DXF across three parameterizations, then checks nine cut heights
on the original and imported panels and tests both missing picks.
For `--spur` a tenth height covers the lower contacts. Both missing
picks are checked at the minimum, the peak and the upper rim.

The package includes the three executables and their digests. The verifier
checks the checkout, compiles both building fixtures, the Gordon crown,
the quarter bend, straight tube, round end, arch, palm grip, saddle, cut crown, pocket pair and
two rounded solids. It compares four derived files to a cold rebuild
from each saved scene and reopens the STEP files to check counts,
volumes and topology. It checks the annulus and the two separate
strips on the [tube sections](FREEFORM_TO_DELIVERY.md#regenerate-two-tube-sections)
using boundary visibility and section curves. For the three drawn
profiles it also checks the area and owner of every cut edge. It then rebuilds the
closed and open rounds from saved picks. When checking a small round
in another tool, use adaptive volume on the original solid. See the
[external measurements](FREEFORM_TO_DELIVERY.md#independent-open-round-measurements)
for the six cut crowns. The verifier also writes a translated
cut in `cut-rim.scene.json` and checks its STEP copy. The two plans produce
three and four objects respectively. The workbench tests check a hole edit,
STEP reopening, rejection without mutation, undo and redo, translation,
localized pages, projection changes and building placement. The verifier
also integrates the four crossing regions independently and reads both
selected sheet recipes back through the packaged CLI. It also checks
the four edges of the combined rectangle and both detached strips.

### Draw partially shared rims

Generate [eight panel assemblies](FREEFORM_TO_DELIVERY.md#draw-partially-shared-rims)
and reopen each STEP. The command uses the same package and
scratch directory as the checks above.

```sh
moon run --target native scripts/verify_trim_overlap.mbtx "$run/package/bin" "$run/rims"
"$run/package/bin/moonmold" serve 8080 "$run/rims/staggered.scene.json"
```

Open `rims/staggered-paper/review.pdf`. Page 2 cuts both skins
and the screen at y = 4 mm. In plan on page 3 follow the curved
rim through the screen. Its dashed segment starts at y = 3 mm
and stops at y = 5 mm. Shortening a panel outside the screen
should leave these two stops in place. The adjacent
`staggered-paper/drawings.json` contains the 3D endpoints.
Compare with `staggered-read-paper`. Repeat for `refined`,
`nested` and `shifted`. The variants `ends`, `screen`, `section`
and `meeting` put knots on the crop, screen or cutting plane.
In `meeting`, check the front silhouette of the right panel too.
Its lower outline should remain visible through the fold.

For an independent STEP writer, open `model.step` from each of
the eight `*-step` directories and save the result beside it as
`model.step.stp`. Keep the original files for measurement.
Supply the previous run as the third argument.

```sh
moon run --target native scripts/verify_trim_overlap.mbtx "$run/package/bin" "$run/rewritten" "$run/rims"
```

The check allows changed identifiers and reversed edge directions.
It expects the same three components in assembly order, with one
closed section each. It compares volumes, section areas and the
projected ends of every interval in all 13 views. To inspect
the underside, look for x = y(8 − y)/32 − 4, z = −0.1 mm in
the left panel's plan, locator and the assembly plan. That
whole rim must remain hidden, including either side of a knot.
All outputs are for design review.

To repeat an edit, select `left` in the staggered scene. In
the surface controls choose V and insert the knot 0.5. Save the
scene and STEP. Choose U and raise the degree. Save both again.
The left net grows from 2 × 4 to 2 × 5 and then 3 × 5 without
moving the cut. Undo twice to restore the original, then redo
twice. Keep the scene to edit the construction again.

## Restoration order

1. Restore direct geometry selection and visible feature history. Verify
   each saved pick and its owner before accepting a revision.
2. Connect native configuration and assembly commands to the same form
   review. Compare adjacent sizes and show the first broken reference.
3. Restore force and AI through typed native contracts. Verify study
   lineage against the source revision. Keep proposals separate from
   accepted edits.
4. Port reference workflows with their fixtures and independent geometry
   checks. Restore a capability only after it works from the packaged
   application without a script runtime.
