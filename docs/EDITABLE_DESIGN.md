# Create, revise and inspect a digital model

> These instructions describe the [former browser client](https://github.com/vectie/moonmold/tree/c108707).
> See the [current native workbench](project/NATIVE_WORKBENCH.md) for
> supported edits and file formats.

Start the operator from a MoonMold checkout under `/Users/kq/moonsuite`.
Use Node 20+, a WebGL2 browser and a local MoonBit installation with the native
target for solid recipes. A profile or reference branch uses the existing Node
reader. No Blender process is needed for this workflow.

```sh
mkdir -p .tmp/design
npm run operator -- --workspace "$PWD/.tmp/design" --port 4193
```

Open [the local workbench](http://127.0.0.1:4193/). Choose **Box** or **Cylinder** to
start from a blank plane. **Open design** accepts existing files. **Try an
assembly** opens a small example. The existing reference tools remain available. Use
`/operations` for the separately built semantic operator.

## Pick geometry

Select a native part and choose **Pick geometry**. Drag to rotate, then
click or tap a visible face. **Edge** and **Vertex** let you reach through
the wireframe. Use **Entity** to choose from the keyboard. The green
highlight identifies the selection. The amber marker shows the local
origin and positive Z direction. The inspector reports area of the
selected trimmed patch, edge length or point coordinates in millimetres
and square millimetres. A cylinder can have two separate half faces.

**Cancel** leaves the part unchanged. Use **Edit** beside a named source
to revise the feature that produced the selected geometry. An edge may
have several sources. **Use datum** opens a new profile
operation with a centred rectangle. Choose the operation, dimensions
and local offset, then preview and apply. For an existing profile open
**Workplane → Pick geometry** to replace its support while keeping its
sketch and offsets. You can select only geometry that exists before that
operation. In **Mates**, use the pick button beside either datum and
preview the resulting placement.

Open the [plate with a boss](../fixtures/geometry/topology.design.json).
Change the stock width from 100 to 120 mm. The boss moves from X = 50 to
60 mm. A deleted support or unresolved choice stops regeneration. Undo
the upstream change or explicitly choose another support. A mesh-only
operation may have no analytic boundary. Select a sketch datum instead.
See [frame conventions and limits](project/TOPOLOGY_MODELING.md).

### Repair a selection after a cut

Open the [slotted plate](../fixtures/geometry/repair.design.json). Select
**i1 → Edit profile → g1 · Extrude → Workplane**. The round on g2 and the
mate on i2 both depend on material near X = 22 mm.

1. Set **Move X** to **42**. The cut separates the plate into two solids.
   **Recovered** identifies the first restored pick and lists consumers.
   Choose **Inspect repair** to check the highlighted fragment and its
   local frame. Cancel the picker to keep the original reference.
2. Set **Move X** to **18**. The slot removes both repair points.
   **Preview solid** stays disabled. Choose **Replace pick**, select a
   surviving top front edge, inspect its position and choose **Use datum**.
   Repeat for the mate on a surviving top face. The radius stays at 1 mm.
3. **Preview solid** and inspect the assembly before applying the revision.
   Undo restores the geometry and the mate together. Cancel the profile
   editor to discard every replacement.

New picks store a point in part coordinates and the geometric role in
editable design v22. The picker shows the point chosen for a list entry.
Legacy references keep their original resolution rules. See
[repair rules and limits](project/TOPOLOGY_REPAIR.md).

## Drive a loft from another part

Open the [linked handle](../fixtures/kernel/linked-handle.scene.json).
Choose **Model → Loft guides**. Guide 1 on `grip / handle` follows
the right rear edge of `plate`. The edge and the chosen start vertex
give the rail its direction in assembly coordinates.

1. Choose **Rebind edge**. Rotate the plate or pick **base/back ·
   base/right** under **Entity**. Check **Start vertex** at
   (20, −8, 0) mm. The marker shows the start. **Cancel** keeps the
   current link.
2. With local Ollama you can also choose **Ask AI to find an edge**.
   Enter “From (20, −8, 0) to (20, −8, 100) mm”. The operator sends
   only the text and operation type to the model. Check the highlighted
   edge. Pick manually if several edges share those endpoints.
3. Choose **Preview guide** and **Apply revision**. **Preview release**
   removes just this link. Other attached guides still drive the loft.
   To attach an unbound guide, select its driving part and choose
   **Pick guide edge**. Links apply to every size.
4. In **Configuration**, choose **Copy as new configuration**, enter
   `long`, preview and apply. Under **Dimensions** choose the height
   of `plate / base`, enter **120** mm and choose **Preview size**.
   Compare **Original bounds** before applying. The two guides carry
   the grip to the new length.
5. Use **Select size** and **Preview configuration** to return to
   **Original**. Changing this size changes the base for every row.
   Changing a copy overrides only that row. A width of 44 mm would
   pull two rails apart. If guide 7 conflicts, restore 40 mm or revise
   the links before trying again.

**Save design** keeps the input, active configuration and undo history.
The first guide change or a guided input uses editable design v23.
To hand off a revision, open **Review file** and choose the intended scope.

| Download | What reopens |
| --- | --- |
| Editable scene · active size | One editable assembly with its remaining links |
| All configurations | The base and all size overrides. Opens on Original. |
| Evaluated geometry · without links | The native scene used for review |
| Analytic solids · STEP | The evaluated solids for exchange |

The linked editor supports guide changes and named dimensions. Keep
the source for other feature changes. A broken link in the initial
assembly needs repair in that source before the editor can open it.
See [validation and limits](project/FREEFORM_TO_DELIVERY.md#edit-guides-and-configurations-in-the-workbench).

### Hand off a drawing for the active size

With `long` applied, open **Drawing plan · long**. Enter `MM-GRIP`
and revision `K`. Set **Section from minimum Y · %** to **34.375**.
This positions the section at Y = −2.5 mm on the handle. Each
part uses its own Y limits.

Choose **Detail part → grip → Pick detail face**. Select
`hollow/inner/handle/wall/2` from **Entity** and choose **Use detail
face**. You can specify one detail per part. **Reset detail** restores
automatic placement on that part. Choose **Download drawing plan**
before changing sizes or closing the editor. These settings live in
the exported plan. They do not change the model or its history.

Save the file as `.tmp/design/drawing-plan.json`. Generate the sheets
in a fresh directory from the repository root.

```sh
moon build cmd/native_cad --target native --release --strip
cad="$PWD/_build/native/release/build/cmd/native_cad/native_cad.exe"
"$cad" drawings .tmp/design/drawing-plan.json .tmp/design/MM-GRIP-K
```

Check the parts list and the 120 mm plate in `review.pdf`. The native
compiler checks the references and writes SVG and DXF for each page.
The plan preserves the active source and links. It does not include
the other sizes. The sheets are for review only.

## Link a feature to geometry

Open the [shaft and plate](../fixtures/geometry/shaft.design.json).
Select the shaft (i2), open **Features**, set **Diameter** to 10 mm,
preview and apply. The plate now has a 10.2 mm hole. Moving the shaft
along X or Y moves the hole. In **Pick geometry**, select the shaft wall
to see **Used by** with the plate and operation ID. The 0.2 mm allowance
applies to the diameter, giving 0.1 mm per side.

To build the example, start with a 100 × 60 × 5 mm box. Add an 8 mm
cylinder at X = 40 and Y = 25 mm. Apply the revision. Select the plate
and use **Pick geometry → top face → Use datum**.

1. Open **Relations**. Choose **Hole** under **Profile source** and
   **Through all** under **End condition**.
2. Set **Source part** to i2. **Pick coaxial axis** and confirm a
   cylindrical wall. **Source part** controls the next pick. Changing
   it leaves existing references alone.
3. In **Link dimension**, drive **Diameter** from **Diameter**.
   **Pick reference** on the same cylinder, leave **Scale** at 1 and
   set **Allowance** to 0.2 mm. Check the resolved diameter of 8.2 mm
   and the origin, then **Preview solid → Apply revision**.
4. **Save design** preserves the relationship for offline editing.
   **Download file** exports the current result. Use **Replace source**
   to rebind, **Unlink** to restore a stored input or **Remove relations**
   to return to the underlying sketch. Preview before accepting changes.

For a [blind hole](../fixtures/geometry/blind.design.json), choose
**Up to face**, select the bottom face and enter −1 mm along that face's
outward normal. With the sketch on the top face pointing inward (−Z),
this leaves a 1 mm floor. **Up to next** casts a ray through the centre
of the profile bounds and stops at the first transverse planar crossing.
**Through all** cuts in both directions through the current part.

Choose **Projected face** to follow a planar outline and its internal
loops. Use **Link dimension** for an edge length, radius, diameter,
parallel face separation or projected datum coordinate. To project a
vertex into a sketch, link its U and V separately with both coordinates
relative to the origin. A point coordinate can have only one driver.
For a rib, drive **Height** from **Face separation** and pick two
parallel faces. See the [geometry limits and replay rules](project/ASSOCIATIVE_MODELING.md).

## Select sketch regions

1. Open **Profile solid → Sketch regions** on a straight extrusion. Pick
   **Start blank**, **Two-hole link** or **Use current outline**. Conversion
   captures the current path dimensions as fixed points. It is available
   for simple outlines without offsets, corner treatments or relations.
2. Choose a **Sketch tool**. Tap the centre and a rim point for a circle,
   or two endpoints for a line or arc. Snap to an existing point to share
   it. Set arc rise in **Geometry**. Use **Construction** for guides that
   should take part in the solve without splitting material.
3. In **Geometry** choose which coordinates are **Adjustable**, or set
   **Size control** to **Solve**. In **Constraints** add a rule, for example
   **Diameter** on a circle. Fixed inputs stay fixed. A positive DOF count
   means some released values can still move. If constraints conflict,
   edit or remove the indicated rule or use **Undo sketch**.
4. Open **Regions**. Tap inside each area to keep or remove material.
   Adjacent choices merge. Leave a bore unselected. If an edit splits
   a region, clear the old selection and pick again. Check the area and
   height, then **Preview solid → Apply revision → Save design**.

Try the [two-hole link](../fixtures/geometry/link.design.json) in **Edit
profile → Constraints**. Set the first distance to 80 mm. Check 3 of 5
regions, 2385.611 mm² and zero degrees of freedom. See the
[supported constraints and limits](project/SKETCH_REGIONS.md).

## Reuse sketch regions

Open the [shared link](../fixtures/geometry/shared-link.design.json).
Under **Edit profile**, g1 owns the sketch, g2 adds 2 mm on the left
ring and g3 cuts 2 mm from the right ring. Select either consumer and use
**Edit source sketch g1 → Constraints** to change the centre distance.
Both operations follow the new geometry.

On a region sketch expand **Reuse sketch** and choose **Union**, **Cut**
or **Intersect**. Select the material to use by tapping regions or using
the area list. Set the height, workplane and end condition independently.
The choices start from the source selection. Changing them leaves the
source intact. A shared profile can use a different earlier region
sketch on the same part. If a cell disappears, clear the selection and
choose the replacement regions before applying.

## Edit a face

1. Open the [link](../fixtures/geometry/link.design.json). In **Model**,
   choose **Pick geometry**. Pick a bore wall in the view or choose
   `g1.e5p0s0n1/side/e5p0s0n1` under **Entity**. Choose **Edit face**.
2. Enter 12 in **Diameter mm**. The part loses 207.345 mm³. Choose
   **Preview solid → Apply revision**.
3. Pick the same wall again. Choose **Move feature**, enter 2 for **U mm**
   and 1 for **V mm**. The volume change should be zero. Apply and save,
   or open the [finished example](../fixtures/geometry/direct-link.design.json).
4. Use **Edit profile** to revise an earlier operation. The original
   sketch still drives the stock. If a referenced face disappears,
   **Pick another face** on the preceding solid or cancel the edit.

On a box, drag the highlighted face or handle to offset it. Drag outside
to orbit. Type the final distance for an exact value. **Split face** lets
you push one side later. **Split body** keeps the side you specify.
For an optional local suggestion, open **Ask AI**, describe one change
and choose **Suggest edit**. Review the fields and volume before applying.
See [operation limits and evidence](project/DIRECT_MODELING.md).

## Draw a profile solid

Choose **Profile solid** on the start screen, or select a native scene
part and choose **Profile solid** to extend it. To try a finished model,
use **Open design** with the [hook](../fixtures/geometry/hook.design.json)
or [arched plate](../fixtures/geometry/arch.design.json). Select the part
and choose **Edit profile**. The profile editor and saved designs work
offline without an AI service.

1. Start from the linked rectangle. Drag P2 or enter its U distance
   from P1. P3 follows. Each U and V field is a signed distance from
   the selected point or the origin. A zero distance aligns that
   coordinate. To release the alignment, choose **Origin** and type
   the desired absolute coordinate. Resolve missing or cyclic links
   before previewing.
2. For a custom outline choose **Draw new path**. Place each point
   once, undo a misplaced point, then **Finish path**. The closing
   edge is implicit. Snap defaults to 1 mm and links equal adjacent
   coordinates when you finish. Choose **Free** for independent points.
   A rib keeps its centreline open. **Restore path** abandons a redraw.
3. Select a vertex. Its outgoing straight edge is highlighted. Give
   an arc a signed rise measured to the left of its chord or enter
   cubic Bézier handles relative to the start and end. Apply a corner
   radius or setback between straight segments. **Extrusion edge**
   treats one upper or lower straight rim at a time. It needs sharp
   endpoints, clear material along the edge, zero draft and zero offset.
4. Choose an operation. A positive closed outline offset expands the
   section. Positive draft narrows the top. For **Revolve**, U is
   nonnegative radius and V is axial height. For **Sweep**, edit the
   local XYZ stations under **Sweep path**. For **Loft**, switch
   between lower and upper sections. The dashed outline shows the
   other section. Keep equal sample counts and corresponding starts.
   For **Spline sweep**, use a [curved path](../fixtures/geometry/spine.design.json).
   Set **Twist °** and **End scale**. The first local section is
   perpendicular to the starting tangent. The curve passes through
   the stations. If the preview reports unresolved clearance at
   a station, widen the bend. If it names two spans, separate those
   parts of the path or reduce the profile. The span numbers refer
   to the fitted curve and may change after an edit.
   For **Multi-section loft**, edit the
   [three section example](../fixtures/geometry/stations.design.json).
   X and Y are scale factors about the sketch origin. Z is the height
   in mm. Keep the first at zero and raise each successive section.
   Both operations preserve sketch curves and require zero outline offset.
   If the preview names a profile edge, check its curve handles and
   the start of each contour. For a pair of edges, separate the
   corresponding walls. For a cap warning, move the intermediate
   sections away from that end. A smooth fit can overshoot between
   two otherwise valid sections.

   **Guided loft** lets each section have a different outline. Open
   [guided.design.json](../fixtures/geometry/guided.design.json) or
   start a new **Profile solid**. Choose **Guided loft**.

   1. Choose **Edit section → #2**. Edit the vertices on the canvas or
      draw a new outline. The dashed outline shows the base. For a
      48 × 30 mm base, select P2 and set U to 36 mm. The first and
      last profiles still measure 48 mm across.
   2. Set **Height mm** for each additional section in increasing order.
      Use **Align start to** to match a corner to the first corner of
      the base. After redrawing a profile, select a new start if its
      previous vertex no longer exists.
   3. For a later operation, **Section profile** can reference an
      earlier closed sketch in this part. It uses local sketch
      coordinates. Its placement and extruded height are independent.
      **Edit source sketch** takes you to the original. Return to the
      loft in the operation list. If a reference disappears, choose
      another sketch or **Local outline** to restore that section's
      private drawing.
   4. Choose **Guide from → P2** and **Span → #1 → #2**. Drag the
      square handle or enter both midpoint offsets in mm. If it
      overlaps a vertex, drag edits the vertex. Use numeric offsets
      to separate the handle. **Reset guide** clears all offsets on
      that guide. The inspector samples the maximum gap and angle
      between the two wall normals along the selected span. A sharp
      corner can have zero gap and a large normal angle.
   5. You can also ask for a numeric edit such as “Guide P2, span 1,
      ΔX 4 mm, ΔY 0 mm” or “Set section 2 height to 26 mm.” Check
      **Preview solid**, then **Apply revision** and **Save design**.

   To bend the loft, choose **Add spline path** or reopen the
   [path loft](../fixtures/geometry/path-loft.design.json).
   Set each **Path** point in mm. **Axis** gives the starting X
   direction. It must have a component perpendicular to the first
   tangent. **Twist °** rotates the sections along the path.
   A section at **Position %** 45 lies at 45% of the spline parameter.
   Parameters at the path points are proportional to cumulative chord
   length. The distances along the curve can differ. The first and last
   sections stay at 0 and 100%. The guide handle moves in sketch
   coordinates. The gap and angle refer to the bent solid. Try “Set
   total twist to 15 degrees.” **Remove path** restores parallel
   sections with their current outlines, guide edits and relative spacing.

   For **Network pad**, draw an axis-aligned rectangle. Set the two
   middle ratios between 0 and 1 and enter nine positive heights.
   X increases to the right and Y increases upward. Drag the centre
   vertically to reshape both crossing curves. Reopen the
   [saved network](../fixtures/geometry/network.design.json) to try
   a different height at X2 Y2.
   To propose one change using local Ollama, open the AI section,
   describe the change and choose **Suggest edit**. Check the numbers
   and the native preview before applying. Manual edits work offline.
5. Set **Workplane** to a named stock datum or earlier sketch, point,
   edge chord or end plane. Translation is in that frame. Rotations
   apply about X, then Y, then Z in degrees. **Union**, **Cut** and
   **Intersect** append operations. Choose any operation to edit it.
   A missing workplane must be reattached explicitly.
6. Choose **Preview solid** to build and inspect a candidate. Use
   **Revise solid** to continue editing, including after an unsuccessful
   native calculation. **Apply revision** commits the candidate to the
   current design. **Cancel** discards it. Undo and redo operate on
   whole revisions. **Save design** retains the editable history.
   **Download file** exports the selected representation.

Try changing the arched plate's first extrusion from 12 to 14 mm.
The pocket starts 4 mm below `g1.end`. Its start moves from 8 to
10 mm. The numbered point and chord references describe the authored
sketch, including when sampled curves change the mesh. A curved edge's
chord gives its direction. It does not identify a surviving boolean face.

Download the editable scene for [native curve operations](NATIVE_SCENE.md#authored-curves-in-v3).
The [exchange and history commands](NATIVE_SCENE.md#analytic-exchange)
can compare two downloaded scenes. A boundary reference follows its
generating feature within one occurrence. A changed or split support
can require a new choice. Keep the saved design for the equations and
review history. See the [geometry plan and limits](project/GENERAL_GEOMETRY_PLAN.md).
MoonClaw plans retain their existing vocabulary. A profile can extend a
planned part after review. Static force studies still require supported
primitive geometry.

### Solve a sketch

Open the [solved example](../fixtures/geometry/solved.design.json) or start
with the default rectangle. Choose **Vertex → P2**, open **Sketch constraints**
and set **Adjustable · P2** to U. Choose **Distance** and **Reference point → P1**.
Add the relation and set **Distance #1** to 60. P3 follows P2. With the original
30 mm depth and 8 mm height the result is 14,400 mm³.

U and V remain the starting offsets. The footer shows the solved point and
remaining local degrees of freedom. A repeated relation may be redundant.
For a conflict, remove the numbered rule, adjust its target or release another
offset. A failed solve leaves the applied revision intact. **Clear constraints**
returns to the starting dimensions. **Finish path** replaces the previous points
and their rules. **Restore path** cancels that redraw.

Distance, horizontal and vertical rules use the selected point and reference.
Equal length, parallel and perpendicular compare their outgoing chords.
A chord measures the straight span between endpoints, including on arcs.
The solver works on the primary section only. It accepts up to 64 adjustable
offsets and 64 rules. A solution is local to the starting configuration.
Saved actions with a system use editable design v14. The exported scene retains
the resolved shape. Keep the design file to edit equations.

## Plan a design with MoonClaw

Use **AI design** from the empty workbench or clear the selection in a
native scene. Use **AI edit** to revise a selected part. **AI design** adds
new parts at the origin and never targets existing parts.

For new plans the operator needs a text-only capable MoonClaw executable
named `moonclaw` on its PATH (tested with `0.1.7+2913.fbcc225f`) and a
running local Ollama with `qwen3:4b-instruct` at port 11434. Restart the
operator after changing PATH. The older focused model and assembly tools
continue to work with Ollama alone. Opening a saved design, changing
dimensions and editing mates work without either service.

1. Enter a brief in mm, or choose **Import MoonProj task** and select a
   task in an exported project plan JSON file. The selection replaces the
   brief with its name. Add dimensions before planning. **Detach** keeps
   the text and clears the task reference.
2. Try *Create a case with outer dimensions 100 x 60 x 30 mm, wall thickness 2 mm, lid thickness 3 mm, gap 0 mm. Four hollow posts with outer diameter 8 mm, bore diameter 3 mm, inset 10 mm. A centred right wall slot 12 x 5 mm. One row of 7 lid vents, diameter 4 mm, end margin 15 mm, centred at y=0.*
   Choose **Plan design**. A question means more detail is needed. Edit
   the description and plan again. For a long plan, select a step name
   to jump to its dimensions.
3. Check all four steps against the brief. Set the bore to 9 mm to see
   why it cannot fit inside an 8 mm post. Restore 3 mm or choose
   **Repair plan**. Repair sends the brief, current steps and diagnostic
   through a fresh local turn. Review the returned plan again.
4. **Preview design** shows all six parts. Inspect **Inside** and try
   **Revise plan** to change wall thickness. **Apply revision** accepts
   the whole design in one undo step. **Save design** includes the brief,
   optional task reference and final plan. Share that file only when
   those details may travel with it. MoonProj acceptance stays separate.
5. Reopen the [case](../fixtures/vented-case.design.json), select the lid
   and change **Assembly** width to 130. The seven vent centres now run
   from 15 to 115 mm. The wall cut follows wall thickness.

For independent parts try *底板 90×50×6，四角孔直径 4，边距 8。上板 45×30×3，在底板上方 8，宽度跟随底板的 0.5 倍。*
Open [the result](../fixtures/linked-plates.design.json). Change the lower
plate width from 90 to 130. The upper width follows from 45 to 65 mm.
Use **Mates** to inspect the 8 mm gap. The planner also supports centre
X hinges and Z slides. Each child has one earlier parent.

Possible omissions are vocabulary hints. Verify the intent against the
preview, especially dimensions, hole positions and motion. A stock overlap
warning compares new independent parts at the selected pose. Linked
families use their own dimensional checks. Neither check establishes
solid clearance or safety. See the [plan and contract](project/ORCHESTRATION_PLAN.md).

## Connect parts with mates

Open [the adjustable stand](../fixtures/adjustable-stand.design.json) in
the workbench. Choose **Model** and select the tray `box-5` (`i5`).
Open **Mates**. The highlighted box represents the tray stock and the
amber point marks its selected datum.

1. Drag horizontally in the diagram or enter **Position**. The tray
   turns about the shaft from 20° to 75°. Its lower lip follows.
   A numeric entry outside that interval stops preview.
2. Choose **Check solids** to compare every pair. **Current pose**
   measures the applied placements. A mate preview measures the
   proposed placements. Unconnected parts in a multi-part assembly
   open at their current positions. Try the [plate pair](../fixtures/geometry/plate-pair.stp)
   to see an 8 mm gap, then choose **Rigid** to preview coincident
   origins. Return to **Current pose** to inspect the gap again.
   For a gap, the two points are nearest witnesses in world mm. A
   contact has a common point. For interference, inspect the shared
   volume in mm³ and a point in the overlap. **Unresolved** means the
   calculation could not establish a result. Adjusting a field clears
   the report. **Check range** bounds the minimum gap across rigid
   travel. A detected contact gives a witnessed position. An unresolved
   interval may contain an earlier contact. Check that interval before
   relying on a sampled result. The report also compares 13 poses,
   including both limits. The stand has 104 sampled pair checks and
   a 0.5 mm gap throughout its range. The diagram shows stock boxes or, for
   imported parts without stock, available boundary edges.
3. **Preview mate** rebuilds the native parts. Compare **Before** and
   **Candidate**, then **Apply revision** or **Cancel**.
4. Select the base `box-1`, resize +X from 89 to 114 mm and review the
   new assembly. The shaft grows from 95 to 120 mm. Tray and lip grow
   from 65 to 90 mm. This is a design resize. The built stand has no
   telescoping mechanism.
5. **Save design** preserves the joint. The scene download carries the
   resolved pose. Use the design file to reopen and continue editing.

### Start from a blank design

Create a box. Select **Mates → Ground** to hold its current position.
Add a second box and apply the revision. Select that second box, open
**Mates**, choose **Distance** and select the first box as **Parent part**.
Use the parent's +Z face and the second box's −Z face. Enter 8 mm.
Set **Driven size** to Width, **Parent size** to Width and **Ratio** to
0.5. After applying, the second box sits 8 mm above the first and follows
half its width. A duplicate is an independent component.

Each component takes one placement. A parent can carry many children.
Select a local origin, stock centre axis, face centre or numbered sketch
position. A through feature also offers a mid-depth point. Other native
shapes can use their local origin. For a member of a generated case or
plate assembly, make an independent duplicate or unlink before mating.

| Choice | Relative placement |
| --- | --- |
| Ground | Hold the current world pose |
| Rigid or Parallel | Align the selected frames and apply explicit offsets and twist |
| Coincident or Distance | Oppose the face normals at zero or a specified separation |
| Concentric | Align axes with an axial offset and a fixed twist |
| Perpendicular or Angle | Tilt around the local U direction after twisting |
| Revolute | Turn about the parent axis between angular limits |
| Slider | Translate along the parent axis between distance limits |

Offsets U and V follow the parent datum. For a positive face they follow
the next axes in cyclic XYZ order. A negative face reverses V to keep
the frame right handed. The axial offset follows the datum normal.
The tool fixes unspecified offsets at zero. Static placements remove all
relative motion. A joint leaves one relative degree of freedom. An
ungrounded ancestor can still move the whole branch.

Change a driven size at its parent or set **Driven size → Independent**.
**Release mate** keeps the current pose and sizes. Its children stay
attached. Before deleting a parent or suppressing a referenced feature,
reassign or release affected child mates. For a cycle, choose a parent
outside the moving branch. Undo restores the previous placement.
See the [mate contract and checks](project/MATES_PLAN.md).

## Create a linked assembly

Start with **AI assembly**. Choose a layout and type dimensions directly,
or describe the assembly and select **Fill dimensions**. Only this last
step needs local Ollama with `qwen3:4b-instruct`. Until you use it, the
numbers in the form are editable examples. Clear the description to go
back to manual entry. Accepted requests are saved in the design.

1. Try “100 × 60 × 30 mm case, 2 mm wall, 3 mm lid, 0.5 mm vertical
   gap, four posts OD 8, bore 3, centres 8 from the edges.” Check each
   input. Case height excludes the lid and gap. The four separate hollow
   posts sit on the floor and reach the rim. Their bores align with the
   lid. The floor remains intact.
2. Check the overall height of 33.5, the 84 × 44 pitch and the 2 mm
   clearance to the side walls. **Preview assembly → Inside** hides
   the cover temporarily. **Candidate** shows the whole assembly.
   **Edit assembly** revises the preview. **Cancel** discards it.
   **Apply revision** records the six parts together.
3. Select any member and choose **Assembly**. Enter new dimensions
   or describe absolute changes such as “Set width to 120 mm and gap
   to 1 mm.” Check that the pitch becomes 104 × 44 and total height 34.
   The gap separates the lid from both the rim and the post tops.
   Position the group with **Assembly origin**. A canvas move translates
   the group. Resizing a plate or a support drives the shared dimensions.
   Check the full result in preview before applying.
4. **Undo** and **Redo** act on the revision. **Save design** keeps
   the shared dimensions and history. Reopen even without Ollama.
   The scene download holds resolved native solids and placements.
5. Select one part and open **Features** or **AI edit** to add a local
   detail. The shared pattern stays linked. To move or delete a part
   independently, review **Assembly → Unlink parts**. An independent
   duplicate also lets you keep the original group intact.

For two parallel plates use **Two plates and four spacers**. Enter each
plate thickness and the spacer height. Both plates share the four bores.
The vertical gap is above the spacers. **Case and lid** omits the posts
and holes. The layout stays fixed after creation.

These checks cover the nominal geometry of these layouts. A model may
omit or infer a dimension. Inspect the proposed layout, hole diameter
and gap. Use the existing review tools for additional relationships.
The preview does not establish fastener fit, physical strength or safety.
See the [assembly plan](project/ASSEMBLY_PLAN.md) for the replay contract.

## Edit a part in context

Choose **Assembly** for dimensions the group owns. Use **Features** for
local cuts, additions, patterns and constraints. The shared steps are
marked in the history. A shared change rebuilds them and replays your
local edits. Review affected dimensions and inspect **Inside** before
applying. Cancel leaves the saved revision alone.

### A side port and a row of vents

1. Create the default 100 × 60 × 30 mm case with a lid and four hollow
   posts. Use a 2 mm wall and 3 mm mounting bores.
2. On the case choose **AI edit → Side port → Generate preview**.
   Check the centred 10 × 4 mm rounded slot on the −X wall. For a manual
   equivalent, use a slotted **Pocket** and link depth to shell thickness
   in **Constraints**. A through slot crosses both walls. Check the
   actual connector and clearance separately.
3. On the lid choose **AI edit → Vent row → Generate preview**. Use
   **Edit features** to inspect the rule. The manual equivalent is a
   linear array of five 3 mm holes across +Z, starting 20 mm from the
   minimum X edge and centred in Y. Drive U pitch with a **Part reference**
   to case width, ratio 0.25 and offset −10 mm.
4. In **Assembly**, change width to 140 mm. Pitch grows from 15 to
   25 mm. Both end centres stay 20 mm from their respective edges.
5. Increase the mounting bore to 4 mm. Inspect all four mounts and the
   independent 3 mm vents. Apply each revision and **Save design**.

The vent rule encodes the chosen count and end inset. After editing
either manually, update pitch using ratio `1 / (count − 1)` and offset
`−2 × inset / (count − 1)`. Enter numeric values in these fields.

### Follow a post, hole or edge

On a new lid hole, open **Features → Constraints**, choose **Part
reference** under **New constraint** and select **Add**. Set the target
to the hole's U offset. Choose the far post, its X centre plane and a
−10 mm offset. The amber guide shows the reference and the green guide
shows the driven position. With an 8 mm post inset, widening the case
from 100 to 140 mm moves the hole from X 82 to X 122 mm relative to the
left edge. Set V separately if you also want alignment in Y.

Dimension references support scaling and an offset. For positions, pick
a stock face, centre plane, or numbered sketch centre or projected
minimum or maximum edge on the same world axis. Keep the ratio at 1.
A positive offset follows the positive world direction even on a
negative face. Pattern numbers follow the feature's copy order.

Before removing or suppressing a referenced feature, change the source
in the dependent part's **Constraints** or remove the rule and apply.
A missing source or circular dependency stops the preview. Independent
copies and unlinked parts keep their current values and local rules.
Undoing the release restores the references. See the
[in-context plan](project/IN_CONTEXT_PLAN.md) for journal and scope.

## Drive a part with constraints

Start with **Fit box** to make an open rectangular enclosure without AI.
The initial values are editable examples. Dimensions are in millimetres.

1. Enter the **item** width 80, depth 50, height 30, gap per side 1 and
   wall and floor 2. The sketch shows the centred item from above. The
   top of the item sits flush with the rim. Read the cavity, 82 × 52 × 30,
   and the outside, 86 × 56 × 32.
2. Choose **Preview features**. Verify the item, outer dimensions and
   shell in the native preview. **Apply revision** adds the stock and
   the requirement as one change. **Cancel** leaves the design alone.
3. Select the box and open **Features → Constraints**. Set item width to
   100. The outer width grows to 106. A resize grip cannot override a
   driven width. Change its input here, or explicitly remove the rule
   to keep the current values as independently editable dimensions.
4. Choose **New constraint → Required range → Add**. For Width, enter
   minimum 80, preferred 96 and maximum 102. The 106 mm result conflicts
   with the limit. Increase the maximum to 110. The preference delta is
   now +10 mm and preview is available. A preference never moves a part.
5. **Save design** retains the rules, values and history. Reload the design
   to edit its inputs. The exported scene contains the resolved geometry.

The same workflow works through **AI model → Fit an item**. Check the
interpreted dimensions before preview, especially the clearance. A model
can infer a number you never supplied. **AI edit → Item size and clearance**
accepts changes such as “Change the item width to 100 mm.” Choose the shell
to change thickness. The original **Open box** example uses outer sizes.
Only a plain open rectangular shell supports this fit check. Remove the
requirement explicitly to add interfering features. Fit is a nominal
geometric check with equal wall and floor thickness. It makes no allowance
for deformation, manufacturing variation or an insertion path.

### Compare sizes

From a standalone manual or AI feature draft choose **Constraints → Required
range → Add**. Choose a free dimension, set its limits and preferred size, then
choose **Compare sizes**. For example, use a 90 mm wide plate and a preference
of 100 mm. The editor tries the current, preferred and two limit values once
each. It solves all linked dimensions and checks each candidate feature tree.
Infeasible options show a reason. Feasible options appear in order of total
absolute deviation from all preferences, each divided by its allowed span.

**Try 100 mm** updates the draft. Use **Preview features** to run the native
review before **Apply revision**. Changing an input clears the comparison.
For a locked, linked or fitted dimension, compare a free driving dimension.
Shared assembly dimensions stay under assembly control.

### Link a hole to a plate

Create a 100 × 60 × 5 box, open **Features** and add a **Hole**. Choose
**Constraints → Link dimensions → Add**, set the dimension to the hole
diameter, choose Width as the driver, ratio 0.05 and offset 0. The preview
shows Ø5. Apply, then change stock width to 120. The hole becomes Ø6.

- **Named variable** creates an independent millimetre input. Select it in
  **Driven by** to share a value between features. A link uses one source
  multiplied by a unitless ratio plus a millimetre offset. Use 1 and 0 for
  equal dimensions. Renaming a variable keeps its active links.
- **Lock dimension** sets a constant. Remove the lock to release that field.
- **Align sketch** positions the original sketch centre on the U or V axis
  relative to the face centre or another active sketch on the same face.
  A zero offset aligns the coordinates. On ±Z, U and V are X and Y. On ±X
  they are Y and Z. On ±Y they are Z and X. Patterns follow the seed.
- **Required range** checks inclusive lower and upper bounds and reports
  the signed difference from a preferred value. Use **Lock dimension** for
  a fixed value.

The counts cover the listed scalar lengths, including fit inputs. They
exclude topology choices, placement and pattern counts. Conflicting drivers,
cycles, missing dimensions and infeasible sketches block preview. Repair the
reference or remove the conflicting rule. See the
[constraint plan and evidence](project/CONSTRAINT_PLAN.md).

## Describe a part or a change

**AI model** is optional. Start Ollama on the operator host with
`qwen3:4b-instruct` installed. MoonMold uses the local service on port
11434. It never downloads a model. The manual tools, design replay and
native review work without Ollama.

1. Choose **AI model**. Enter “Make a 100 × 60 × 6 mm plate with four
   Ø5 mm corner holes, centres 8 mm from each edge.” You can also start
   with **Mounting plate**, **Open box** or **L bracket** and edit the text.
2. Choose **Generate preview**. If asked for dimensions, complete the
   description in place. Verify the geometry, parameter list and affected
   checks. The model can misunderstand a measurement or omit a feature.
3. **Edit request** starts again from the last applied design. **Edit
   features** changes the proposed tree directly. **Cancel** discards
   the preview. **Apply revision** keeps the whole change in one undo step.
4. Select the plate and choose **AI edit**. Choose **Target → 1 · Hole**
   and enter “Change the hole diameter to 4 mm.” The four holes share
   one sketch. To resize the plate, choose **Stock dimensions** instead.
   To add a feature, choose **Add a feature** and check **Base face**.
   Picking a stock face in the viewport sets that datum when identifiable.
5. **Save design** preserves the accepted request, model name, selected
   target, whether the preview was edited by hand, and the actual tree.
   Anyone with the design file can read that request. Reopening the file
   rebuilds geometry without prompting the model. Use **Features** or the
   face grips to keep editing.

Work on one box or straight cylinder at a time. A bracket is a base and
a rear extrusion. An open box uses a +Z shell. For a new feature, give
the dimensions in millimetres. Offsets start at the centre of the chosen
stock face. Corner hole insets measure from both adjacent edges to the
hole centre. See the [supported operations and tests](project/AI_MODELING_PLAN.md).

## Build a plate with linked holes

1. Choose **Box** and enter width 100, depth 60 and height 5 in mm.
   Choose **Finish**. In **Model**, select the part and open **Features**.
   **Round corners** uses a 4 mm radius on this plate. Change it if needed.
2. Add **Hole**. Use +Z, **Through**, **Circle** and a diameter of 3.2 mm.
   For both X and Y choose **Min edge** and enter 5 mm. Set **Pattern**
   to **Mirror both axes**. The cross marks the seed. The other three
   centres follow the opposite edges. A tap places the seed. Drag from
   its centre to draw a new size. Use the fields for precise values.
3. **Preview features** rebuilds the solid with the native engine.
   Compare **Before** and **Candidate**. **Edit features** revises the
   proposal. **Apply revision** records all changes together. **Cancel**
   keeps the original.
4. Click the width on the model and enter 120 mm. The right-hand centres
   move from 95 to 115 mm. Changing the height also changes the length of
   through cuts. **Undo** and **Redo** restore both the tree and geometry.
5. **Save design** retains the feature definitions. Reopen it and select
   **Model → Features** to change a sketch, suppress a step, move it earlier
   or later, or remove it. A duplicate has its own feature history.
   **Review file → Editable scene** exports the evaluated native recipe.
   Keep the design file to retain edge references and patterns.

### Stock planes and operation order

Picking a planar stock face on the model before opening **Features** sets
the initial sketch plane. Choose **Base face** to change it. Each sketch
has two local coordinates, XY on ±Z, YZ on ±X and ZX on ±Y. The axes
keep their signs on opposite faces. **Min edge** and **Max edge** measure
inwards. **Centre** is a signed displacement from the midpoint. The numeric
readout below the sketch uses the lower edge of the stock rectangle as zero.
For cylinder ends this rectangle encloses the circle.

- A box accepts one round or 45° chamfer across all four vertical corners.
  **Shell** opens the +Z end with a common floor and wall thickness.
  Corner treatment precedes shell, then the sketches run in list order.
- **Extrude** adds material outwards. **Pocket** removes a given depth
  inwards. **Through** crosses the original stock span. All reference
  planes remain on the base. A later cut starts on that plane even if
  an earlier pad extends outside it.
- Sketch a circle, rectangle or horizontal round-ended slot. Repeat by
  mirroring the centre, by a linear pitch along two axes, or around the
  centre of the face. Circular patterns turn the profile with each copy.
  Count includes the seed. A pattern needs distinct centres.
- The sketch shows the layout on one plane. Inspect the native 3D preview
  for intersections with other features, disconnected material or a
  cut landing in an existing void. A closed surface alone cannot establish
  that every intended feature made contact.
- A scene part starts from a box or a straight cylinder. Arbitrary imported
  solids retain their existing source-parameter editor. Feature geometry
  outside the [static study domain](#compare-static-loads) cannot be
  analyzed by substituting its stock.

See the [feature plan and acceptance record](project/PARAMETRIC_PLAN.md).

## Compare static loads

1. Make a 100 × 10 × 10 mm box and choose **Finish**. Select its occurrence
   in **Model** and open **Force analysis**. A native straight cylinder also
   works. The study isolates that part in its own coordinate system. Other
   parts, joints, gravity and contacts have no effect.
2. Tap a planar face to clamp it or choose **Fixed face**. Use −X for the
   box. Cylinder supports use ±Z. Drag the arrow to change the total force
   in the view plane, or enter local X, Y, Z values of 0, 0, −10 N. The
   opposite face carries this force uniformly. Drag elsewhere to rotate.
3. Set Young’s modulus to 100000 MPa and Poisson’s ratio to 0.30 for the
   example. The material presets are illustrative. Choose **Solve**.
   **Stress** colors the surface by cell peak von Mises stress.
   **Displacement** colors each face by mean nodal displacement magnitude.
   The legend uses the global maximum. The dashed outline shows the original
   shape. Read the deformation multiplier or use **True scale**.
4. Expect about 0.0396 mm maximum displacement. **Record study** returns
   to the model. Use **Resize +Z**, change the height to 20 mm and finish.
   Open **Force analysis** again. The earlier and current cases should
   show about 0.0396 and 0.00510 mm. Record again to keep both revisions.
5. Reopen the study and try **Fine**. Check the change in peak stress
   separately from displacement. The fixed end can be sensitive to mesh
   density. Review any large-response warning before interpreting results.
   **Evidence & export** includes reaction, solver ID, residual, revision
   and separate downloads for inputs and computed fields.

**Save design** keeps up to 32 recorded inputs in the active design history.
Reopening recomputes results. Keep an exported result to preserve the exact
numerical output of a particular solver release. Editing an input clears
the plotted solution. Undo hides records from subsequent revisions and
redo restores them while that branch exists.

The [scope and verification notes](project/FORCE_PLAN.md) explain the linear
elastic assumptions and mesh limits. These estimates cannot establish safe
loads or authorize fabrication.

## Draw a part and check the result

1. Choose **Box**. Drag the footprint or tap two opposite corners on XY.
   Enter 100, 60 and 5 for width, depth and height in mm. For a cylinder,
   pick the base centre and rim. The fields also work without pointing.
2. **Finish** validates the source. Click the height label, enter 6 and
   press Enter. Undo twice to reach the blank plane, then redo twice.
   **Save design** downloads the confirmed model and its history.
   Reopen the file and choose **Model** to keep editing.
3. Use **Resize** for all six box faces. Pulling the negative X face holds
   positive X fixed and updates both width and origin in one revision.
   Circular cylinders have diameter and height handles. Other shapes keep
   their source parameters. **Move** uses world coordinates. **Duplicate**
   makes an independent copy in a native scene.
4. Drag the background to orbit, Shift-drag to pan or scroll to zoom.
   Hold Space with the canvas focused to navigate during drawing.
   Two fingers pan and zoom. Escape cancels a gesture or the active tool.
   If objects overlap under the pointer, use the hit list or object tree.
5. **Measure** between two different objects. Opposing faces of verified
   axis-aligned solid boxes with a common footprint give a directional gap.
   Otherwise the prompt identifies a whole-surface measurement.
   **Measure & remember** records the question. Inspect sets a target.
6. When an edit affects checks or suggests unchecked neighbours, review
   the preview. Bounds only identify possible neighbours. Add a contact
   check if useful. Select a check to isolate the pair, then select it again
   to restore the view. **Before**, **Candidate** and **Original bounds**
   share the same framing. Hold B to see the original temporarily.
   **Apply revision** confirms the change. Returning to options preserves
   the reason. **Keep original** closes the comparison without a revision.

At tablet width use **Objects** to reveal the tree. At phone width use
**Expand details** and **Show canvas** to switch between full evidence and
the split view. See [implementation and measurements](project/STUDIO_PLAN.md).

## Review a native scene or building plan

1. Choose **Try a building**, or open a [native scene](NATIVE_SCENE.md)
   such as `model.scene.json`. An image-referenced plan requires the
   verified image under the operator workspace's `inputs` directory.
2. Select a component. Edit its dimensions or coordinates. Building
   positions use the component centre. Native scene translation uses a
   top-level placement around the shape. **Preview change** rebuilds the
   assembly and views. Apply the revision or cancel to retain the prior model.
3. Choose **Review file** in Edit. Download the plan or scene, 3MF, GLB,
   combined or selected STL, camera PNG, geometry report or file hashes.
   Building plans additionally provide native build evidence. **Save design**
   retains the original source and replayable history. Use **Changes** to
   recover the original bytes.

The server uses private temporary files and discards them after the response.
The browser verifies SHA-256 for the returned files and displays the Z-up
mm STL surfaces. Placement is already included in those coordinates.
Presentation-only artwork remains in the source and camera renders and is
excluded from the measured components. The browser accepts up to 32 MiB
of compiled files per review. Use the scene CLI for larger assemblies.
No Blender, simulation or manufacturing approval follows from these checks.

## Try one change

1. In the example, select **leg · i2**. In **Inspect**, select **leg · i3**,
   choose **Minimum gap**, enter 70 mm and choose **Measure & remember**.
   The represented surfaces are 72 mm apart. Download the observation.
2. In **Edit**, change X from 6 to 10 and preview. Only i2 moves. The shared
   leg mesh is reused. Preview shows 72 → 68 mm, 2 mm short of the target.
   Cancel keeps 72 mm. Apply keeps the 68 mm result and its witnesses.
   A current observation can still miss its target.
3. Change the leg width to see the difference. Both occurrences depend on
   that shape. Quantity and density are separate inputs under **Inventory
   and density**. Quantity changes no placement.
4. **Save design** downloads the original text, revision chain and saved check
   definitions with available observations. Reopen it through **Open design**. **Changes** compares the
   current state with the original, exposes digests and lets you restore any
   earlier revision. Redo is local to the session and clears on a new branch.
   Save a copy before branching if both histories matter.
5. Use **Current batch request** for the [native builder](NATIVE_CAD.md).
   Store the exact request with its output and run `verify-editable`. Review
   of a prior delivery stays with that delivery.

## What each input retains

| Input | Local scope | Recovery |
|---|---|---|
| Native scene v1–v3 | Solid parameters, placements and camera renders. V3 adds producer ids and authored trims. | Keep the scene for materials, views and presentation-only artwork. |
| Guided assembly v1 | Named through lofts driven by directed edges on other parts | Keep the authored assembly for reattachment and size changes. |
| Configurations v1 or v2 | Named overrides on a native or guided scene | Save the design to resume the active size. The table alone reopens the original. |
| Building plan v1 | Box and cylinder dimensions and centres | Keep the plan for declared scale, provenance and unknowns. |
| Native batch v1 | Parts, envelopes, frames, repeated occurrences, quantity and density | Keep the complete request. A standalone assembly lists unresolved definitions. |
| Native shape v1 | Editable scalar dimensions and one local placement | Exporting the recipe alone omits placement. The CLI's legacy shape alias is also read when it has a part name. |
| Extrusion v1 or v2 | Height, outline, cutout if present and local translation | Save the design for both pose and recipe. Retain any original drawing separately. |
| Reference layout v1 | Embedded sources, existing transforms and translation edits | Use **Export → Continue in design** from the layout. A derived OBJ may identify a recipe by digest only. Open the source recipe for shape edits. |
| Editable design v1 through v23 | Original input, ordered operations and available evidence | Opening checks the source, parent chain, chapter identities, action digests and current head, then projects the result. |

**Continue in design** from the profile editor starts with the current
extrusion recipe. Both bridges start independent local histories. Back returns
to the previous workspace. Import errors leave the previous workspace in place.

An occurrence key such as `i2` identifies an original slot within one source
history. Reordering carries the key with it. A newly imported batch starts
a different history. Never infer matching occurrences between files by name.
The workbench edits existing scalar leaves and translation. It preserves
basis vectors and does not synthesize missing design features from a mesh.

## Pick the quantity that matters

**Observe distance**, **Minimum gap** and **Intended contact** use the nearest
points on the represented triangle surfaces. Surface witnesses can sit on a
display outline. They do not establish clearance across an entire footprint.
In **Edit → Representation and datums**, declare whether an instance represents
a full model, envelope, outline, cropped section or an unspecified reference.
Native parts start as models, envelopes as envelopes and references as
unspecified. The role belongs to this occurrence. It does not change the mesh.

Use **Inspect → Directional gap** for a signed distance along a world axis.
Name the goal and give its required footprint as four millimetre values in
the order shown. For Z, enter X minimum, Y minimum, X maximum, Y maximum.
Both reference surfaces must cover that whole rectangle.

- **Full box faces** uses the positive face of A and negative face of B on
  the selected axis. Both need a full-model role and verified closed,
  axis-aligned rectangular geometry. A gap can be negative. The signed
  result is scoped to these faces.
- **Declared nominal planes** uses explicit design datums. On each instance,
  enable **Define nominal plane**, enter its name, normal axis, world
  coordinate and coverage. Preview and apply. This defines one plane per
  occurrence and axis. Translations move it with the occurrence. Shape edits
  clear its binding. The answer describes the supplied nominal dimensions.
  It proves neither the source shape nor a real specimen conforms to them.

For example, declare two Z planes at 11.5 and 14.6 with coverage
`-12, -20, 12, 20`. A footprint of `-10, -10, 10, 10` gives 3.10 mm.
A wider footprint beyond either boundary gives an unresolved check. A wire
or cropped section alone can never establish this nominal result.

### Observe, change or retire a requirement

On a pair with an existing requirement, choosing **Observe distance** and
**Measure & remember** remeasures the saved requirement, even when the
selection is reversed. The original witness order stays visible. A 68 mm
result still shows a 2 mm miss after reopening a 70 mm minimum. Explicit
changes to the requirement show the old and new goal. Use **Retire
requirement** to remove a surface goal. Undo restores it. Old journals
replay their original actions, including historical replacements.

**Allowed range** uses inclusive surface-distance limits. Equal limits
specify an exact nominal value. A preferred distance inside the interval
guides the suggested movements. Its deviation is separate from the margin
to the nearer limit. For 69–72 mm with a preference for 71, a 70 mm
observation has 1 mm margin and −1 mm deviation. A threshold change can
reinterpret the original measurement. Directional gaps keep their order,
footprint, name and independent minimum.

### Find relationships missing from a preview

In a fresh example, preview moving the deck from Z24 to Z29. Expand
**Unchecked neighbours**. The old bounds intersect both leg bounds.
**Track intended contact** adds a saved check to this candidate and
measures the detailed surfaces before and after. Add both legs to see
two changes from 0 to 5 mm. The initial solid relation remains unknown.
Cancelling drops those questions with the candidate. Applying includes
them in the same undo step.

The shortlist covers intersecting bounds before or after placement, shape
or variant changes. It excludes already tracked pairs. It shows up to six
suggestions and stops after 8,192 candidate pair checks. Add at most three
contact questions in a preview within the 24-action group limit. For
other questions use **Inspect**. This search cannot certify coverage or
detect every crossing along a movement path.

## Edit a shared definition

Use the parameter search on long recipes. **Name this dimension** binds a
human name to the exact source field in this history. The named buttons show
units and lead back to the original field. Naming never links equal values
or transfers bindings to a different imported source. Clear a name to remove it.

For a repeated native part with at least two inventory units, **Make a local
variant** assigns one unit and the selected placement to a new identifier.
The variant copies the definition, density and existing parameter names before
applying its edits. All other occurrences retain their definition. Review the
quantity and placement counts when a view contains only part of an inventory.

## Propose a change for review

Change one or more values, expand **Review a proposed edit** and choose
**Download proposed changes**. A reviewer opens the same design revision,
selects the same occurrence and loads that JSON. Review the values and
affected occurrences before applying. The file itself grants no approval.

```json
{
  "schema": "moonmold.design-proposal.v1",
  "parent": "<full current SHA-256 from Changes>",
  "actions": [{"kind": "move", "id": "i2", "field": "x", "value": 10}]
}
```

An assistant can produce the same file. Use 1–24 distinct numeric fields on a
single selected occurrence, up to 16,000 bytes. `move` uses absolute x/y/z in
millimetres. `inventory` uses `quantity` or `density_kg_per_mm3`. `parameter`
uses the original field number displayed beside a parameter minus one. A changed parent
requires a fresh proposal. The editor accepts no executable content.

### Compare alternatives

With the example legs measured at 72 mm and a 70 mm minimum, choose
**Compare moves to target** in Inspect. The workbench offers translations of
A, B or both for full boxes separated on exactly one world axis. For the side
effects, first save two additional surface observations from i2 and i3 to the
space envelope i4. Compare the two moves with the equal split. X7 and X85
leave 5 mm on each side. The unchanged design has 6 mm on each side and
a 2 mm margin over the minimum. **Keep current design** exits without a
revision. Choose the equal split only if reaching 70 mm matters. A satisfied
minimum remains a lower bound. The proposed moves explicitly explore the
boundary or the preferred value.

**Test independent offsets** works on detailed, verified full-model boxes
separated on a single world axis. Enter 0.25 and choose **Run trials**.
Each row gives A and B offsets and the resulting distance. The four
combinations reach a minimum of 71.5 mm for the original and 69.5 mm for
the split. This uses the analytic translation of the two faces. At or
beyond contact the trial shows unresolved. These optional local trials
change no requirements, journal entries or manufacturing limits.

Use **Download alternatives** to exchange the proposals with a reviewer or
assistant. Import the file in **Review a proposed edit**. Each option uses the
same current head. Edit values are absolute. Every action names its previous
numeric value in `from`. Select an option and preview the entire edit before
applying. The name and optional reason appear under **Changes**. Undo removes
the group as one revision. Expand a recorded choice to see the distances
at comparison time and download the parent-bound proposals. Historical
values are for comparison only. A dash means no result was available.
Local generation uses geometric rules. The
workbench does not call a language model or send designs to another service.

```json
{
  "schema": "moonmold.design-proposal.v2",
  "parent": "<full current SHA-256 from Changes>",
  "alternatives": [
    {"name":"Move left","actions":[
      {"kind":"move","id":"i2","field":"x","from":6,"value":8}
    ]},
    {"name":"Split equally","actions":[
      {"kind":"move","id":"i2","field":"x","from":6,"value":7},
      {"kind":"move","id":"i3","field":"x","from":86,"value":85}
    ]}
  ]
}
```

The file limit stays at 16,000 bytes. V2 supports 1–4 options with 1–23
numeric edits each, reserving a journal slot for the choice. Duplicate writes
to the same shared scalar are rejected, even through different occurrences.
An option that fails projection is unavailable. An incomplete check remains
visible so an exploratory decision cannot be mistaken for verification.

### Keep a middle part centered

In the desk example select **i2 → Inspect**, choose i3 and set **Allowed
range** to 70–73 mm with preference 70. Choose **Measure & remember**.
Expand **Compare side gaps** and choose the space envelope i4. Choose a
preference for equal gaps, exact equality, or a maximum absolute difference
in millimetres. **Track balance** saves the relationship and adds observations
for missing sides. Existing side requirements keep their own meanings.

The example starts with two 6 mm gaps. Try X7 on i2 and X85 on i3. Both
sides now measure 5 mm. Move only i4 from X20 to X22. The span stays 70 mm,
but the sides become 7 and 3 mm. Their difference is 4 mm. The signed
center offset is +2 mm toward i3. Requiring a 5 mm minimum on each side
is a separate design choice. An old note about symmetry creates no rule.

The positive world axis orders the three instances from low to high. Both
supports must be full models. The middle may be a model or envelope.
Inspect the opposing faces and the common rectangle in **Opposing faces &
overlap**. Each shape must be a detailed, closed, axis-aligned box with a
verified surface measurement for each pair. Missing detail, inconsistent
pair goals, lost coverage or a part outside the supports leaves the relation
unresolved. Use **Edit or recheck balance** to restore missing observations.
Removing only the balance keeps the individual checks.

### Find placements under a digital trial

1. Under the saved relation open **Find feasible spans**. Use **Prefer equal
   gaps** for this exercise. Permit i2 and i3 to move on X. All other parts
   including i4 stay fixed for this comparison. You can instead allow one
   support or just the middle to move.
2. Set the support shift to 0.25 mm, choose **Independent** and **Calculate
   spans**. The trial always shifts the two outer supports about their
   proposed positions and holds the middle still. This setting has no
   effect on other editing sessions.
3. Choose **Compare feasible moves**. Check the other saved requirements
   and review uncovered pairs in the preview. You can keep the current
   design without recording an edit. To try the first alternative, record
   a reason, preview and apply it, then save the design.

| Shifted desk | i2 / i3 X (mm) | Sides (mm) | Worst span margin (mm) | Largest side difference (mm) |
|---|---|---|---:|---:|
| Current | 7 / 85 | 7 / 3 | −0.5 | 4.5 |
| Nearest preference | 8.75 / 87.25 | 5.25 / 5.25 | 0 | 0.5 |
| Largest span margin | 8.25 / 87.75 | 5.75 / 5.75 | 1 | 0.5 |

Each result lists the two signed offsets in support order. Independent
shifts by ±e change the span by up to 2e. **Move together** keeps the
span unchanged. Either mode can increase the gap difference by 2e.
Each nominal side must have at least e of room. For this example the
independent trial leaves 70.5–72.5 mm feasible. Requiring exact equality
at all corners is impossible. Even centered supports shifted together
by +0.25 mm yield a 0.5 mm difference.

These calculations cover the selected span, side fit and balance.
Other saved checks remain independent. A trial result carries no
manufacturing tolerance, probability or release decision.

### Reopen a trial

Under **Changes → Choices** expand the saved choice. The recorded trial
retains the movement scope, ordered inputs, limits, policy and decisive
offsets. **Rerun on current design** uses today's verified faces and goals.
Try **Move together** on the 70.5 mm choice. The worst span margin becomes
0.5 mm. Changing the motion here leaves the recorded run intact. A new
definition or role needs a fresh reference. Return to **Inspect** to
confirm the participants and make a new comparison. A choice made without
a scoped trial has no inferred offsets.

## Architecture and evidence

```mermaid
flowchart LR
  Input["Scene / building / batch / recipe / profile / layout"] --> Read["Source text + SHA-256"]
  Saved["Saved design"] --> Read
  Read --> Doc["Definitions + occurrences + check intent"]
  Proposal["Typed proposal or manual change"] --> Preview["Candidate revision"]
  Doc --> Preview
  Preview --> Validate["Native CAD / profile / layout reader"]
  Validate --> Mesh["Local meshes + placement"]
  Mesh --> View["View or isolate"]
  Mesh --> Pair["Two detailed surfaces"]
  Pair --> Report["Observation + witnesses + limits"]
  Report --> Decide["Human review"]
  Report --> Balance["Ordered faces + common footprint"]
  Doc --> Balance
  Balance --> Trial["Movement scope + offset cases"]
  Trial --> Proposal
  Decide -->|selected scope and reason| Saved
  Decide --> Proposal
  Preview --> Diff["Affected instances and checks"]
  Diff --> Pair
  Report --> Apply{"Apply?"}
  Report --> Saved
  Apply -->|yes| Doc
  Apply -->|cancel| View
  Doc --> Saved
  Doc --> Export["Current source"]
  Export --> Build["Batch + verify-editable"]
```

- `moonmold.editable-design.v1` embeds source text up to 20 MB. The initial
  head is SHA-256 of that UTF-8 text. Each row hashes UTF-8
  `JSON.stringify([parent, actions])` in stored key order. Limit 128 rows per chapter.
  Digests support replay and mismatch detection. They authenticate no author.
- Opening more than 32 definitions or placements, or a serialized native
  request longer than 350,000 characters, uses conservative display bounds.
  Select **Load detailed geometry** and **Isolate** to see one source mesh.
  Measurement loads both detailed occurrences. Small assemblies use full
  geometry. The local preview caps placed geometry at 750,000 triangles.
- A shape change rebuilds its definition on demand. Translation reuses the
  local shape and repositions the occurrence. Native validation still runs.
  Camera motion never triggers a rebuild. A worker indexes only the measured
  pair. [Surface search](REFERENCE_SEPARATION.md) stops on budget exhaustion
  and returns no partial minimum. The two surfaces may contain at most
  200,000 triangles in total.
- `moonmold.design-observation.v1` binds source and revision, local definition
  or reference identity, placed mesh digests, poses, intent and triangle
  witnesses. Cyan identifies A and pink identifies B. Individual observation
  downloads remain available. Directional observations use
  `moonmold.axis-observation.v1` and report the planes and footprint.
  Mesh hashes cover JSON-serialized placed vertices and triangles before GPU
  normalization. Reference losses and available native loop repairs travel
  with the inputs.
- Only closed, consistently wound axis-aligned rectangular shells with full
  face coverage receive a solid relation. Other meshes report **unknown**.
  A positive surface distance can occur inside a larger object. Zero can
  represent touching or crossing. Views, witnesses and manufacturing candidates
  carry no physical authority. Construction release stays false.

### Numerical interpretation

The policy `placed-bvh-decimal-datums-v2` evaluates declared nominal planes
on a 0.000000001 mm decimal grid within the safe integer range. A datum
coordinate or extent outside the grid needs redefinition. Translation
deltas resolve to this precision. A common shift of 1.5 mm leaves both
11.5 → 14.6 and 13 → 16.1 at exactly 3.10 mm.

Surface evidence keeps the raw binary distance. A roundoff estimate uses
16 machine epsilons times the largest witness coordinate magnitude or
1 mm, whichever is greater. Exact single-axis subtraction on verified
separated boxes can have zero residual. A limit inside the estimated
roundoff band is unresolved. This estimate addresses arithmetic only.
It cannot quantify tessellation error or physical tolerances. Display
rounding never determines the finding. Earlier surface receipts retain
their old result and identify a new interpretation. Earlier directional
checks require remeasurement.

## Recover and verify evidence

Design v1 remains readable. New metadata or observations use
`moonmold.editable-design.v2` with a separate `observations` array beside the
original revision chain. The latest 256 receipts travel with the design.
Each stores SHA-256 of the serialized observation, including source, originating
revision, roles, inputs, measurement policy and outcome. The journal remains
the authority for goals, bindings and changes. Checksums detect drift. They
do not certify an author or create an approval.

Opening validates receipt checksums and ancestry, then compares the current
detailed geometry, poses, scope and policy. Bounds cannot verify a witness.
Large assemblies defer verification until detail is loaded for the pair.
Missing or mismatched observations leave a question available for measurement.
A new threshold may reinterpret a surface distance. A quantity edit leaves a
matching distance usable. Reused results identify the originating revision
and receipt digest. A fresh observation supersedes a previous one for the
same inputs. History restoration drops receipts from later revisions.

Preview evaluates affected checks with a budget of 12 new pair computations
per candidate. **Stop calculation** discards the candidate. Budget exhaustion
or unavailable geometry produces no partial answer. **Measure & remember**
allows an explicit repeat on a selected pair. Choosing a new revision never
transfers an earlier human review or construction release.

## Model timeline

Open **Changes** and select an occurrence. Under **Edit steps**, choose a
producer to revise the current stock, a feature, sketch, direct edit, or
mate. **Used by** lists dependent layers and mates that refer to that
producer. Preview the regenerated design before applying a revision.
If a dependent trim cannot resolve, repair the selection or cancel.

The rows below the steps move the entire model to a revision. Try
[the shared link](../fixtures/geometry/shared-link.design.json) and
move from r3 to r1, then forward to r2 and r3. Later revisions remain
available in this session until a new edit is applied. Saving at r2
keeps the prefix ending at r2. Return to r3 before saving to retain
all three revisions. Expand a closed chapter to inspect its actions.

## Continue without losing the design history

At 128 revisions, open **Changes → Continue in a new chapter → Start chapter**.
This is also available earlier after an edit. Save the design. The source,
ordered edits, occurrence identities, scoped checks, feature names, roles,
datums and choices remain in the file. Undo and restore stop at the start
of the current chapter. Save a copy before continuing if you want to branch
inside the earlier chapter. A batch or recipe export alone omits this context.

`moonmold.editable-design.v3` adds a flat list of up to 32 prior chapters
to the v2 envelope. Each stores the earlier rows, ordered occurrence IDs,
a SHA-256 of the preceding in-memory log serialized with JSON.stringify
and a continuation digest. The digest hashes the JSON array
`["continue-v1", parentHead, ids, previous]`. Replay verifies each chain
and occurrence order from the same original bytes. A different import
starts with its own identities. Evidence is still capped at 256 records
for the whole design and requires matching inputs. No approval transfers.

Range, choice and continuation records require at least v3. Earlier files open
without a migration step. A new grouped choice includes the exact typed
proposal, its JSON digest, selected index, optional reason, parent checks
and the distance matrix in check order. The current design occupies the
first row. Following rows match the proposal order. Selection revalidates
the expected edits against the parent. During an open comparison only,
the workbench may reuse matching trial results after verifying detailed
input identities, scope and policy. A `compared_at` reference records the
trial revision, observation digest, option and proposal digest. Loading a
proposal or the historical matrix alone cannot seed the measurement cache.

Large native assemblies retain up to 16 MiB of encoded local definition
meshes in a session cache with at most 32 entries. Active geometry and
browser buffers are separate. A changed source starts a new cache. A
definition mismatch or eviction requires a fresh mesh. A cache hit still
runs native validation. Only selected occurrences use detail for display.

See the [decision plan](project/DECISION_PLAN.md), [intent plan](project/INTENT_PLAN.md) and [earlier assembly
acceptance record](project/DESIGN_PLAN.md) for tested cases.

### Native scene history

`moonmold.editable-design.v5` retains the v4 envelope. The local design
journal accepts these exact structural actions in a native scene. They do
not extend the pack's public adapter operations.

| kind | Other required fields |
| --- | --- |
| `addBox` | id, origin, width, depth, height |
| `addCylinder` | id, origin, diameter, height |
| `duplicate` | id, source, origin |
| `removeObject` | id |

Origin has x, y and z in mm. Source identifies the copied occurrence.
New ids advance through the replayed history even after removal. Deleting
an occurrence lists dependent checks and balance rules and retains them
as unresolved history. Undo restores the dependencies. Artwork keeps its
relative order and stays outside solid picking.

A blank design starts from the exact local source string
`{"schema":"moonmold.blank.v1","units":"mm"}`. The first confirmed object
creates a valid native scene. A blank editor can redo a prior creation or
start again. Compiling and saving require an object. Earlier design versions
remain readable. A structural change upgrades the journal to v5.

### Scoped proposal and journal formats

`moonmold.editable-design.v4` keeps the v3 envelope and adds three typed
actions. `balance` stores id, middle, other, axis and tolerance. A null
tolerance is a preference. Zero requires equality. `removeBalance` uses
the same identity without tolerance. `trialChoice` extends the choice with
its selected trial. Input identities include definition or reference and
placed mesh digests. For a native scene or plan the local shape is hashed
separately because the STL already includes the current placement. The history verifies the recorded arithmetic against
the choice matrix and applied translations. Current measurements still
require a match to live geometry.

`moonmold.design-proposal.v3` adds a scope to the grouped v2 format.
For the example the scope is

```json
{
  "id": "i2", "middle": "i4", "other": "i3", "axis": "x",
  "movable": ["i2", "i3"], "shift": 0.25, "mode": "independent"
}
```

The mode is `independent` or `linked`. Only absolute translations of
permitted instances on that axis are accepted. A fixed occurrence, stale
parent, mismatched starting value or unrelated field invalidates a scoped
proposal. **Filter grouped proposals** can exclude incompatible v2 options
before comparison at the same parent. A new relationship changes the
parent. Regenerate earlier proposals from the new revision. Unscoped
proposals retain their original behavior.

## Place a hole

Choose **Pick geometry → Edit face** on a plane and set **Face
operation** to **Hole**. Enter U and V relative to the selected face
and a diameter. **Through** follows the next parallel wall. **Blind**
keeps its depth after stock changes. Select a plain entry, a counterbore
with seat depth or a countersink with included angle. The larger entry
diameter must fit on the face.

**Round thread** uses the hole diameter as the minor diameter. Choose
pitch, radial depth and hand. This is a custom sinusoidal profile
with one pitch of runout at each end. For a standard fastener, verify
the actual profile and fit separately. Review the volume change
before applying. Reopen **Edit profile** to move or resize the hole.

## Hollow a part

In **Model → Pick geometry**, select the planar face to remove.
Choose **Edit face → Shell** and enter **Wall thickness mm**.
Positive values remove material inward. Negative values add material
outward. For a spline loft with two planar ends use **Open both ends**
and check the named second opening. Use **Preview solid → Apply revision**
to keep the change. Reopen **Edit profile** to revise the wall.
If an offset collapses, reduce the thickness or choose a different
opening. See the [tested cases and limits](project/FREEFORM_TO_DELIVERY.md#v32-thickness-record).
For additional named openings use the native
[three-face example](../fixtures/kernel/openings.scene.json).

To try a wall that crosses a curved seam, open
[ridge.design.json](../fixtures/geometry/ridge.design.json).
Select the part and open **Edit profile**. The last operation opens
the shared bottom of two intersecting height grids. Change the wall
from 0.5 to 0.75 mm, preview, apply and save the design. The two
inner faces meet along a new curve. The bottom stays selected when
you reopen the file. At 15 mm the opening closes. Reduce the value
to restore the preview. See the
[measurements and supported joins](project/FREEFORM_TO_DELIVERY.md#overlapping-offsets).

For a ridge and valley meeting at one point, open
[mixed.step](../fixtures/geometry/mixed.step). In **Pick geometry**
select the bottom plane `step/228`. Choose **Edit face → Shell**.
Setting 2 mm closes the opening. Change to 0.25 mm and check the
preview. Applying the change leaves 51.526 mm³ of material.
The [junction measurements](project/FREEFORM_TO_DELIVERY.md#a-valley-and-a-ridge-at-the-same-junction)
include a curved variant and limits on ambiguous junctions.

## Finish selected edges

In **Model → Pick geometry → Edge**, choose an edge and **Finish edge**.
Set a fillet radius or chamfer setback in millimetres. Use **Add edge**
to include adjacent edges at the same size. A circular rim includes its
other seam automatically. Check the highlighted change and signed volume,
then **Preview solid → Apply revision**. Reopen **Edit profile** to resize
the finish, switch treatment, remove an extra edge or replace a broken pick.
If the setback consumes a neighbour, reduce it or revise the selection.
[Examples and limits](project/MODELING_ROADMAP.md#3-named-edge-treatments-in-v20).

For a straight convex right-angle edge choose **Variable fillet**.
Enter the start, midpoint and end radii in mm. Check the highlighted
direction. The midpoint is halfway along the remaining strip between
its end sections. Reduce the largest radius if it reaches another face.

To round a box corner, apply one edge at a time. Pick **front + right**
and enter 1, 1.5, 1. Repeat with **right + top** at 1, 1.75, 1 and
**front + top** at 1, 2, 1. The two-edge mitre becomes a spherical
corner on the third revision. Keep the same radius at the shared
endpoint of all three edges. If the preview names two edges, adjust
the conflicting end before applying. The previous solid stays active.
For examples with a resized bore, see the
[configuration table](project/FREEFORM_TO_DELIVERY.md#revising-a-rounded-corner-after-a-cut).

## Edit a STEP solid

1. **Open design** accepts a STEP or STP file. Try
   [the drilled plate](../fixtures/geometry/plate.step).
2. In **Pick geometry**, select the inside wall `step/402/0`. Choose
   **Edit face**, set **Diameter mm** to 10 and check the volume change
   of −169.646 mm³. **Preview solid → Apply revision**.
3. **Save design** stores the original STEP text, source digest and
   applied operations. Reopen it to change the diameter again.
4. For exchange, choose **Model → Review file → Analytic solids · STEP**
   and **Download file**. This derives a fresh solid from the current
   placed scene. The native review hashes cover the original review
   package. They do not cover this separately generated exchange file.

If the input contains unsupported surfaces or placements, export closed
solids in a common coordinate system from the source application.
See [the supported subset](NATIVE_SCENE.md#step-input).
