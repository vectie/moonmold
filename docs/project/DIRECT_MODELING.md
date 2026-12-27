# Direct modeling

## Decision after v17

The [region solver](SKETCH_REGIONS.md) can regenerate the two-hole link.
A picked face already identifies a producer and a datum, but moving a
bore still requires understanding the original feature sequence. A user
or an assistant should be able to name the wall, change it and see the
consequence on the assembly. Keep the original program and compile an
additional operation against its current boundary.

The [SolidCraft.mbt comparison](https://github.com/bobzhang/solidcraft.mbt/blob/1b197968d4761364c674c164e6c174843701f52a/faces/move_test.mbt#L79)
motivates the moving-hole and pocket examples. Implement independently
in MoonBit. Follow this work with reusable profile inputs to more
features, actual assembly clearance, selected-edge treatments, a shared
timeline and editable STEP import. Each depends on reliable topology
after a local change.

## Phases and acceptance gates

1. **Boundary editing.** Resolve named faces, change their supports,
   rebuild the neighbouring trims and sew the affected patches. Check
   offsets, translation, diameter, tilt, draft, replace, delete and heal,
   split and merge against dimensions, volume and incidence. Reject
   ambiguous targets and collisions outside the supported domain.
2. **Compilation and replay.** Give the operation a typed native
   instruction and a versioned editable record. Rebind on duplication,
   rebuild the prefix before resolving a target and retain the last
   accepted generation on failure. Check downstream features, mates,
   incremental evaluation, export and older records.
3. **Direct interaction.** Pick the actual face, drag or type a change,
   inspect the candidate and apply or cancel. Let the user revise an
   earlier edit. Check both desktop English and Chinese touch layouts.
4. **Assistant.** Give a face-scoped request the same typed edits, preview
   and confirmation as the human controls. Exercise accepted and rejected
   replies. Keep execution authority with the author.
5. **Evidence.** Verify the changed solid, save, undo, redo and reopen
   offline. Compare scene bytes. Run both demos, compiler and workbench
   checks, record limits and publish an editable example.

## What shipped in v18

Start with the [walkthrough](../EDITABLE_DESIGN.md#edit-a-face) or open
the [editable link](../../fixtures/geometry/direct-link.design.json).
The smallest useful unit of work is one change to one named feature of
the current solid. The user can inspect its effect before deciding whether
to keep it.

```text
stock + earlier operations → current boundary → picked occurrence and face
                                                       ↓
                            drag / fields / reviewed local suggestion
                                                       ↓
                             Modify layer → Direct → analytic EditFace
                                                       ↓
          next features and mates ← validated boundary → volume and preview
                       ↓
             apply revision → save → replay against the original inputs
```

### 1. Which geometry can change?

[Part::edit](../../cad/brep/edit.mbt) takes a producer, a face reference
and one typed edit. Distances use mm and angles use degrees. Directions
are relative to the selected face. Both halves of a cylindrical wall use
the same transverse axes. A positive offset adds material, so on a bore
the radius decreases.

| Operation | How it works | Boundary |
| --- | --- | --- |
| Offset face | Change a plane or cylinder and retrim its neighbours. A parallel push through another level uses a swept cut or union. | Regular junctions. A split patch can form a step. An opened pocket loses its floor reference. |
| Move feature | Translate a connected boss or pocket in its plane, or a cylinder across its axis. | Requires closed host rims. Intersecting or escaping openings are rejected. |
| Change diameter | Set the diameter of the connected round wall, following its periodic seams. | Requires a complete wall meeting planar caps. A remote coaxial bore is independent. |
| Rotate face, Draft face | Rotate about an in-plane axis. Draft shifts the pivot before tilting a plane. Recompute oblique end trims analytically. | Tilt magnitude must be between 0° and 90°, exclusive. Draft requires a plane. |
| Replace face | Use a second named plane on this part and an optional gap. | The target must allow a consistent normal and regular intersections. |
| Delete and heal | Follow a feature to the inner wires of its host. Remove those wires and the enclosed feature together. | Isolated bosses, pockets and holes. Interrupted rims need reconstruction. |
| Split face, Merge faces | Insert a straight division with two named descendants or remove a common boundary between adjacent coplanar faces. | The split must cross the boundary twice, clear of vertices and tangencies. |
| Split body | Intersect with a half-space bounded beyond the solid. | Retains one chosen side. To keep both, duplicate first and select opposite sides. |

[Shared edge trims](../../cad/brep/edit_support.mbt) give the two incident
faces one curve. Check loop winding, containment and crossings as well
as shell incidence. A tilted floor can cross the back even when volume
is positive. [Topology changes](../../cad/brep/edit_topology.mbt) preserve
unaffected owners. A split invalidates a legacy single-face choice.
[Witnessed picks in v22](TOPOLOGY_REPAIR.md) can resolve the surviving
fragment and rebuild supported edge treatments.
These checks cover the supported constructions. Arbitrary freeform edits,
automatic rolling fillet repair and general self-intersection certification
remain outside this scope.

### 2. How does it regenerate?

The [layer compiler](../../ui/rabbita-moonmold/browser/workbench_design_parametric/direct_compiler.mbt)
evaluates the prefix first. The source stores a local occurrence, face
role, persistent reference and edit. Copying a part rebinds both operands
of a merge or replacement. The [native v3 instruction](../NATIVE_SCENE.md#face-operations-in-v3)
uses part-local names so identical instances can reuse analytic results.
The output feeds later operations and placement constraints. A missing
or ambiguous name blocks the revision. Re-pick against the earlier
solid or change the offending operation. The accepted history remains
available for undo and replay.

### 3. How does the user steer it?

**Pick geometry → Edit face** starts from the selected part. Drag the
highlight or adjust a field, then inspect the signed volume difference.
Orbit on the background. Use **Edit profile** to change a previous
operation. **Preview solid** and **Apply revision** run through the
existing authoring flow. Invalid candidates keep the controls available
for correction and block preview.

### 4. What may the assistant decide?

The optional local endpoint `/api/design/face` receives only `request`
and `surface` (`plane`, `cylinder` or `planes`). The user supplies the
second plane when needed. The assistant can return a clarification or
one typed operation. It cannot choose an occurrence, change a target,
run code or apply a revision. A new selection or changed request makes
a pending suggestion stale. The accepted record keeps the request,
model and step. Manual edits clear that attribution. Reopening checks
that the step yields the stored edit without calling a model.


### 5. How to check it

| Reproduction | Expected observation |
| --- | --- |
| Offset the top of the default box by +5 mm | Volume increases by 30,000 mm³. Undo and redo restore identical design bytes. Reopening restores identical scene bytes. |
| Push the same face another 2 mm using the local model | The preview adds 12,000 mm³. The saved step is `offset` only after approval. |
| Change one 10 mm through hole to 12 mm on the 6 mm link | Removal is π × (6² − 5²) × 6 = 207.345 mm³ to three decimals. A subsequent U 2, V 1 move preserves volume. |
| Duplicate the edited link and shorten its span to 80 mm | The source stays at 100 mm. Both copies keep the diameter and move. A v17 downgrade fails. |
| Push an 8 × 6 mm pocket through the last 5 mm of a 40 × 30 mm plate | One −6 mm offset and two −3 mm offsets both leave 11,520 mm³ on 10 mm stock. No floor remains. |
| Tip the floor of the 8 × 12 mm pocket with 1 mm of stock left | 5° succeeds. At 25° the floor pierces the back and the edit fails. |
| Delete the boss in the topology fixture | Volume decreases by 639.2 mm³. The host closes. |

The [boundary tests](../../cad/brep/edit_wbtest.mbt) measure volumes and
check mesh incidence. The [compiler test](../../cad/scene/direct_wbtest.mbt)
compares incremental and cold evaluation and compares STEP at two display
densities. [Workbench tests](../../ui/rabbita-moonmold/browser/workbench_design_parametric/direct_wbtest.mbt)
cover dependent features, mates, failure recovery and assistant receipts.

Run the repository checks in [AGENTS.md](../../AGENTS.md), then use a
Chrome installation and Playwright for the interaction trial. With the
operator's optional local Ollama model available, set
`MOONMOLD_FACE_AI=1` for the last command.

```sh
moon build --target native --release cmd/native_cad
npm run check:generated
npm run ui:build
MOONMOLD_GEOMETRY_TRIAL=1 node --test tests/parametric-browser.test.mjs
```

#### Verification record

- Format, interface generation and checks passed. Wasm, Wasm GC and JS
  passed 119 tests each. Native passed 122. The workbench passed 253 JS
  test entries. Four optional live bridge checks reported missing host
  fixtures. The 230 generated modules verified, the UI built and all
  622 Node tests passed.
- All six Chrome cases passed across runs, plus the geometry trial with
  live face suggestions. The shared Ollama instance timed out during
  assembly edits and a later face trial. Both tests passed against a
  separate loopback instance of the same local `qwen3:4b-instruct` model
  using the original timeouts. Only the test copy's inference port
  changed. The successful shared and isolated runs produced identical
  face suggestion design files. No service configuration changes shipped.
- The desktop design after redo and the native scene after offline reopen
  matched the original downloads byte for byte. The saved link matched
  the committed fixture. On the Chinese touch layout a −6 mm offset
  blocked preview and +3 mm restored it.
- Both demos accepted repeat input without changes. Fresh habitat and
  tower outputs applied three and four objects respectively.

## Priorities at v18

See the [implementation record](MODELING_ROADMAP.md) for subsequent changes.

1. Let several features consume the same named sketch regions. Editing
   one design dimension should require one change even across features.
2. Measure clearance between the regenerated solids in an assembly.
   Overlapping bounds alone cannot show whether a shaft fits its bore.
3. Extend edge treatments to selected edge chains and regenerate their
   blends when the neighbouring supports move.
4. Bring sketch, face and assembly operations into one navigable history
   with the first failed dependency visible.
5. Import editable STEP solids once their faces can keep dependable
   identities across repair and regeneration.
