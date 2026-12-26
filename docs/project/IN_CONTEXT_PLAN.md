# In-context parametric modeling

## Decision

Keep designing after assembly creation. On a5b5394 a linked case could
resize its lid and posts, but adding a connector cut required unlinking
all six parts. The user then had to maintain the hole pattern manually.
This blocks ordinary design iteration and makes additional templates
less useful.

[Claude 3D Builds](https://support.claude.com/en/articles/19151300-get-started-with-claude-3d-builds)
connects targeted changes, inspection, simulation and delivery. Its public
guide does not specify how cross-part references work. MoonMold's priority
is to preserve user intent when local and shared edits alternate. After
this come general assembly mates, coordinated AI tasks, richer profiles,
analysis of edited solids, motion, reference interpretation, STEP exchange,
build planning and optimization. Each requires separate evidence. In
particular, the six cut solids in the enclosure example remain outside
the current primitive-only force study.

## Phases and exit criteria

1. **Separate ownership.** The assembly owns the stock, shell and mounting
   pattern. Each occurrence owns its added features and local constraints.
   Keep stable ids and protect generated geometry. Preserve v9 replay.
2. **Resolve references.** Use named stock datums and feature identities
   in assembly coordinates. Support dimension links, face and axis
   alignment, offsets, ratios and patterned centres. Recompute dependent
   parts before preview. Reject broken references and cycles with a
   recovery path. Never persist tessellation indices.
3. **Author in place.** Keep Assembly, Features and AI edit on a linked
   member. Show ownership, editable inputs and the affected parts.
   Use one evaluator for manual and local AI edits, revisions and grips.
4. **Preserve history.** Log one reviewable change per edit. Reopen
   offline, undo and redo. On explicit unlink or independent copy retain
   resolved geometry and local rules while releasing outside references.
5. **Verify the workflow.** Create a 100 × 60 × 30 mm case with posts.
   Cut a connector opening through one wall. Add a vent array to the
   cover. Widen the case to 140 mm and increase the mounting bore from
   3 to 4 mm. Verify the actual native solids, the opening, vent pitch,
   four aligned axes, preserved ids and replay. Exercise invalid edits,
   Chinese touch and desktop controls and existing project regressions.

Scope is the current axis-aligned assembly families. External references
are explicit design decisions within one assembly. General mating, motion,
assembly contact and fabrication approval are outside this change.

## Delivered in 405fe18

[Try the workflow](../EDITABLE_DESIGN.md#edit-a-part-in-context).
The [reference evaluator](../../ui/rabbita-moonmold/browser/workbench_design_parametric/context.mbt)
and [journal](../../ui/rabbita-moonmold/browser/workbench_design_parametric/assembly_journal.mbt)
share the existing sketch solver and native build path.

```mermaid
flowchart TD
  A[Assembly dimensions or grips] --> S[Generate stock and shared steps]
  S --> T[Merge local steps by feature id]
  F[Manual member edit] --> T
  Q[Local AI proposal] --> T
  T --> D[Resolve source members and project named datums]
  D --> B[Solve local rules and build native parts]
  D -->|Missing or cyclic reference| F
  B -->|Invalid geometry| F
  B --> V[Compare dimensions and inspect candidate]
  V -->|Revise| A
  V -->|Revise| F
  V -->|Apply| J[Append one revision]
  J -->|Replay shared edits| S
  J -->|Replay member edits| T
  J -->|Explicit release| I[Independent trees with resolved values]
```

### 1. Ownership

The assembly generates the base, shell and drill pattern. Local feature
ids survive shared resizing, movement and reordering. Removed ids stay
retired. Independent copies and released members keep local constraints
and the last resolved external values. Undo restores the prior state.

### 2. References

A rule stores target dimension, source occurrence, named key, ratio and
offset. Shared dimensions and stock datums resolve directly. For local
features, evaluate the source member first. Mutual dependencies between
local member trees stop preview. Each part can still refer to another
part's independently generated geometry.

The evaluator projects stock faces, centre planes, pattern centres and
profile extrema into the selected sketch. An edge here means the minimum
or maximum projected coordinate of the source profile along a sketch axis.
For a circle this is a tangent limit. Pattern identity uses feature id
and copy ordinal. These references do not track arbitrary edges created by
solid intersections. Moving the entire assembly preserves local offsets.

### 3. Authoring

Manual and AI proposals use the same local tree, constraints and preview.
Two contextual proposals cover a rounded pocket on a case's ±X wall and
a linear row of holes on the cover's ±Z face. The former links depth to
wall thickness. The latter captures the requested count and inset in a
linear rule for pitch. Changing count or inset later requires updating
that rule. Users can inspect and change the proposal before applying it.

### 4. History

An assembly-only journal can stay at v9. The first local member revision
selects `moonmold.editable-design.v10`. Its action has `kind` equal to
`memberFeatures`, occurrence `id`, assembly `root`, edited `tree` and
optional `intent`. Replay reconstructs the context from earlier changes
and rejects stale driven values. Checks cover ownership, invalid keys,
downgrade, chapter continuation, missing or suppressed sources, duplicate
drivers, cycles, undo, redo and release. The preview and the journal
derive their shapes from the same design decisions.

### 5. Verification

The [Chrome and Ollama test](../../ui/rabbita-moonmold/browser/tests_ai_browser_test/context.mbt)
ran the five changes on native geometry with local `qwen3:4b-instruct`.

| Revision | Observed result |
| --- | --- |
| Create | 100 × 60 × 30 mm case, 2 mm wall, lid and four hollow posts |
| Add side port | 10 × 4 mm slot centred at Y 30, Z 15 on −X, depth driven by the wall |
| Add vents | Five Ø3 mm holes at 15 mm pitch with 20 mm end insets |
| Widen to 140 mm | Pitch 25 mm, centres at X 20, 45, 70, 95 and 120 mm |
| Change bore to 4 mm | Four lid bores match the post centres and diameters at 124 × 44 mm spacing |

The final case volume was 38,679.03 mm³, about 72.97 mm³ below the
uncut widened shell. All six meshes had zero boundary edges, nonmanifold
edges and orientation errors. Undo followed by redo restored the same
head. Blocking both inference endpoints and reopening the saved design
produced a byte-identical native scene.

The [manual workflow](../../ui/rabbita-moonmold/browser/tests_parametric_browser_test/context.mbt)
kept a lid hole 10 mm from a post axis through a resize and then removed
the rule and local feature. A 390 × 844 Chinese touch run projected the
lid's lower face onto a side sketch. Unit tests also moved two projected
profile limits by 1 mm when the source diameter grew by 2 mm.

Root formatting, interface generation, all-target checking, 183 MoonBit
tests across four targets, 609 npm tests and both demo fixtures passed.
The UI module passed its JS check and 20 parametric tests. The 44 design
tests with assembly trials enabled and six Chrome suites passed. All 230
generated modules matched, the production UI built and the changed-file
design scan returned no findings. These checks cover nominal geometry and
replay. They do not establish connector fit, structural strength or
manufacturing readiness.
