# Feature-based parametric modeling

## Why this comes first

[Claude 3D Builds](https://support.claude.com/en/articles/19151300-get-started-with-claude-3d-builds)
connects description, local edits, inspection, simulation and delivery.
MoonMold already has native solids, linked observations, candidate review,
static studies and file exports. Making a change still requires a person
to translate a hole pattern into primitive cutters and reposition each
cutter after a resize. Record the relationship once and regenerate it.

Prioritize an editable feature history, then use the same contract for
assisted proposals and more relationships. Motion, analysis of complex
solids, assembly instructions, sketch/photo interpretation, STEP exchange
and shared review remain separate product work.

## Delivery order

| Phase | User outcome | Exit test |
| --- | --- | --- |
| 1. Define | Preserve an ordered, typed list of features on one scene part. Keep placement outside the tree. | Rebuild a box or cylinder in its local frame. Reject unsupported inputs without approximating a solid. |
| 2. Rebuild | Sketch on stock planes, extrude, pocket or cut through. Add corner rounds, chamfers, open shells and patterns. | A 100 × 60 × 5 mm plate has rounded corners and four Ø3.2 mm holes, each centre 5 mm from two edges. At 120 mm the right centres move from 95 to 115 mm. |
| 3. Edit | Work directly in a face sketch or enter exact dimensions. Change order, suppress, restore or remove features. | Preview the resulting native geometry and affected checks. Keep or apply as one revision. Invalid drafts leave the model intact. |
| 4. Replay | Reuse the design journal, duplication, numeric edits, undo, redo and linked evidence. | Reopen and edit the source. A duplicate remains independent. Derived solids remain separate from simulation inputs. |
| 5. Verify | Exercise native mesh export, desktop and phone workflows and legacy checks. | Check dimensions, topology, material removal, revision identity and recovery using actual output files. |

### Boundaries

The initial reference system uses the original six box planes and two
cylinder ends. Its coordinates remain stable when tessellation changes.
Corner treatment targets the four vertical box edges. Shells open at +Z.
Through cuts span the base stock. Patterns repeat a sketch in its plane.
General edge selection, free curves, arbitrary constraint networks and
feature inference from imported meshes are outside this first domain.

A design file owns the construction steps. Generated native scenes,
meshes, renders and numerical evidence are derived siblings. Keep all
edits finite, reversible and reviewable. Preserve existing operation
contracts and require explicit confirmation for geometry changes.

## Delivered in efb7fdf

All five phases landed together. See the [operator steps](../EDITABLE_DESIGN.md#build-a-plate-with-linked-holes).

```mermaid
flowchart LR
  A[Stock dimensions and local datum] --> B[Ordered features]
  B --> C[Native scene recipe]
  C --> D[Native geometry and checks]
  D --> E[Before and candidate]
  E -->|Edit features| B
  E -->|Apply revision| F[Design journal]
  F -->|Resize or reopen| A
  D --> G[Derived mesh and geometry report]
```

### Construction and persistence

The [MoonBit feature package](../../ui/rabbita-moonmold/browser/workbench_design_parametric/)
owns the typed tree, plane and pattern calculations, native shape compilation,
face sketch and review summary. It uses existing scene primitives and
Boolean operations. Sketching draws a planar preview locally. Requesting
a solid preview uses the existing native path and its validation reports.

The first feature action upgrades the editable journal to
`moonmold.editable-design.v6`. Older histories stay readable. A
`featureTree` action contains the occurrence ID and one complete tree
with a base, ordered steps and next ID. Each step has a stable integer
ID, an enabled flag and a typed operation. Operations are Round, Chamfer,
Shell, Through, Pocket and Extrude. The latter three carry a sketch with
a signed plane, profile, two references and offsets, and a pattern.
At most 32 steps and 128 active sketch instances are compiled per part.
A pattern contains at most 32 instances. No expression evaluator is involved.

During replay, the definition owns a deep copy. Existing numeric parameters
address the original stock, preserving parameter ordering. Regeneration runs
after a group of numeric edits. A changed shape clears its declared planes.
Duplicating a scene part copies its tree. Projection and export consume
the resulting solid. A force study on an unsupported solid stays unavailable.

### Acceptance results

| Scenario | Observed result |
| --- | --- |
| Four Ø3.2 mm holes, R4 corners, 100 × 60 × 5 mm | Browser and independent native replay produced equal geometry reports. The mesh volume was 29769.8976 mm³. |
| Resize X to 120 mm after reopening | Right centres moved to 115 mm. Volume increased by 6000 mm³. Both meshes had 1180 triangles and zero boundary, nonmanifold or misoriented edges. |
| Duplicate and edit | The copy used Ø4 mm while the original retained Ø3.2 mm. The copy accepted a subsequent through slot. |
| Chamfer and shell, side pad, underside pocket | A 12 × 8 × 5 mm pad added 480 mm³. A 25 × 15 × 1 mm pocket removed 375 mm³. All three native reports had zero topology errors. |
| Review and history | Revised a candidate before applying, exercised undo and redo, reopened across a chapter and rejected an invalid resize and a downgraded journal. |
| Mobile | Chinese 390 × 844 touch workflow placed a six-hole circular pattern on a cylinder and displayed the native candidate. |

The workbench test runs Chrome with the actual local operator. The root
suite passed 45 tests each on Wasm, Wasm GC and JS and 48 on native.
Three nested MoonBit tests, 606 adapter tests, the overlapping 41-test
assembly run, five Chrome workflows, both demos, UI build and 229 generated
module checks passed. See [maintainer commands](HANDOFF.md#parametric-feature-histories).
