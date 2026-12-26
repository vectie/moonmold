# General assembly and mates

## Decision at 0406390

The [Claude 3D Builds demonstration](https://claude.com/resources/articles/claude-3d-builds)
shows coordinated moving parts. Its [guide](https://support.claude.com/en/articles/19151300-get-started-with-claude-3d-builds)
also describes localized edits, simulation, CAD exchange and build guidance.
The public examples do not establish a particular mate solver. MoonMold already
keeps local features linked across edits inside two assembly families. A designer
still cannot express how a new set of independent parts should move together.

Prioritize reusable placement and joint intent. It unlocks both manual design
and later AI planning. Follow with multi-part AI proposals, richer profiles,
solid motion checks, force studies on edited geometry, visual references,
STEP exchange, build guidance and optimization. Keep engineering geometry,
motion previews and downstream evidence separate.

## Delivery and acceptance

1. **Frames and ownership.** Identify occurrences by stable id. Build named
   local frames from origins, stock and feature axes. Ground a root, attach
   components in a forest and diagnose cycles or conflicting drivers.
2. **Placement and sizing.** Resolve rigid, flush, coaxial, parallel,
   perpendicular, distance and angle placements. Support a limited hinge
   and slide. Carry children through motion. Recompute stock anchors and
   shared lengths after edits. Preserve the existing assembly families.
3. **Review and history.** Route changes through native candidate review.
   Persist typed intent, restore it offline and support release, independent
   copies, undo and redo. Guard the journal version and the source of truth.
4. **Manipulation.** Select a component, choose a reference and drag or
   type a joint position. Display remaining mobility, limits, conflicts and
   sampled overlap warnings. Keep the selected part visible on touch screens.
5. **Evidence.** Build an adjustable stand from ordinary components without
   a stand operation. Change the phone width from 65 to 90 mm, move a hinge
   from 20° to 75°, inspect a pin and a charging opening, verify descendants,
   replay and release. Exercise a sliding joint and invalid requests.
   Recheck existing design, AI, native geometry and delivery workflows.

Start with directed frame placements. A mate specifies all residual offsets
and orientation explicitly. Avoid hidden choices in underconstrained loops.
Stock overlap is screening evidence. Closed-chain solving, continuous solid
collision detection, load capacity and fabrication approval require separate work.

## Implementation

[Try the stand](../EDITABLE_DESIGN.md#connect-parts-with-mates) or open the
[editable fixture](../../fixtures/adjustable-stand.design.json). The file
contains only ordinary creation, feature, duplicate and mate actions. There
is no special geometry generator for this product.

```mermaid
flowchart TD
    A[Independent native components] --> B[Named local frames]
    C[Dimensions and feature edits] --> B
    D[Mate choice, position or drag] --> E[Directed placements]
    B --> E
    E --> F[Resolve parent first, propagate stock size]
    F --> G[Compose world frames]
    G --> H[Interactive stock diagram]
    H -->|Change position| D
    G --> I[Optional 13-pose screen]
    I -->|Inspect overlap| D
    G --> J[Compare native candidate]
    J -->|Apply| K[Editable v11 history]
    K -->|Reopen or restore| E
    J -->|Download| L[Resolved native scene]
```

### Frame and ownership model

The [solver](../../ui/rabbita-moonmold/browser/workbench_design_parametric/mates.mbt)
uses an occurrence id, a local frame, an optional parametric tree and at
most one incoming placement. The axes are right handed. The child pose
is the product of parent pose, parent datum frame, relative joint
transform and inverse child datum frame. Feature keys use the feature id
and copy ordinal. A through cut can locate the midpoint of the original
stock depth. No triangle index is stored.

Ground holds the applied pose. Rigid and parallel use aligned frames.
Coincident and distance oppose normals. Concentric centres the axes.
A fixed tilt, twist and offsets specify the remaining coordinates as
appropriate to the selected placement. Revolute and slider each leave
one relative coordinate within inclusive limits. Resolving one branch
can move its descendants. Closed loops fail with an instruction to
choose another parent. A generated v9 group retains its original
ownership until explicitly unlinked or independently copied.

### Rebuild and history

The [journal](../../ui/rabbita-moonmold/browser/workbench_design_parametric/mate_journal.mbt)
adds the exact fields `kind` (mate), `id` and `placement`. The latter
is Ground, Release or Attach with parent, source and target keys, joint,
local offset, clocking and size drive. An attachment can drive one child
stock dimension from one parent stock dimension by a positive ratio and
signed allowance. Existing local rules still solve after resizing.
Conflicting drivers stop the edit. The graph is recomputed from the
journal. Release freezes pose and size while preserving local features.
A copy takes the current orientation and independent geometry.

The editable document upgrades to v11 only when a mate action occurs.
Older designs retain their version. Review rebuilds native geometry with
rigid Transform for a rotated frame and the existing Move path for
translations. Neither sampled positions nor derived scene meshes replace
the editable design.

### Motion and review

The [editor](../../ui/rabbita-moonmold/browser/workbench_design_parametric/mate_editor.mbt)
allows a single drag or numeric change before a native preview. The
[diagram and screen](../../ui/rabbita-moonmold/browser/workbench_design_parametric/mate_view.mbt)
use oriented stock boxes. A separating axis excludes a pair at a sampled
position. Mere contact does not count as overlap. A parallel nominal
shaft fitting inside the radius of a round through hole is counted
separately. This is a nominal relationship, independent of mesh faceting,
material, tolerances and contact. The screen omits unknown stock, added
material, pairs within the moving branch and pairs within the stationary
group. Review other geometry separately.

## Acceptance case

| Component | Placement and size |
| --- | --- |
| Base i1 | Grounded, width 89 → 114 mm |
| Uprights i2 and i3 | Attached to opposite X faces, 2 mm inboard, Ø6 through holes |
| Shaft i4 | Ø5 along X, length equals base width plus 6 mm, at Y 50 and Z 38 mm |
| Tray i5 | Through-hole midpoint on the shaft centre, 20° to 75°, shaft length minus 30 mm |
| Lip i6 | Coincident with the tray, same width, rounded 14 × 6 mm cable opening |

The test changes tray width from 65 to 90 mm by resizing the base.
It exercises rigid placement, a revolute joint, a coincident descendant,
a released and reassigned slider and a separate pair of plates created
from a blank design. These dimensions are illustrative. The model
does not simulate friction, a locking mechanism or a load-bearing phone.

## Verification of 3928ffc

- [Solver tests](../../ui/rabbita-moonmold/browser/workbench_design_parametric/mates_wbtest.mbt)
  checked right-handed frames, datum alignment, reversed traversal, size
  propagation, slider contact and overlap, nominal bore recognition,
  missing references, cyclic and duplicate placements, conflicting
  offsets and invalid travel.
- [Journal tests](../../ui/rabbita-moonmold/browser/adapter_design_studio_test/features.mbt)
  checked grounding, driven edits, rejection of extra fields, downgrade,
  replay across chapters, copying, deletion and release.
- [Chrome](../../ui/rabbita-moonmold/browser/tests_parametric_browser_test/mates.mbt)
  rejected 80°, dragged to 75°, showed 13 nominal bore matches with
  zero other flagged overlaps, and rebuilt six native parts with zero
  boundary edges, nonmanifold edges or orientation errors. After the
  resize the two uprights began at X 2 and 104 mm on a 114 mm base.
  Both started on Z 6 mm. The pin and tray pivot shared Y 50 and Z 38 mm.
  Undo followed by redo restored the same head. Reopening and releasing
  each reproduced the saved scene byte for byte. A separate slider trial
  moved the tray 12 mm. A Chinese touch run edited the angle to 48°.
  A blank design test grounded a box and placed a second box at half
  width with 8 mm separation.
- Root format, interface generation, all-target check and both demos
  passed. All 183 MoonBit target runs, 25 JS parametric tests, 610 npm
  tests, 45 design tests with trials enabled and six Chrome suites passed.
  Generated output matched all 230 modules. The production UI built and
  the changed-file design check returned no findings.
