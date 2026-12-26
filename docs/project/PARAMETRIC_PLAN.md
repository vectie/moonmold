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
