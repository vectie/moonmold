# Constraint-driven parametric design

## Decision

A person specifies the item to hold. A valid solid can still be the wrong box.
On main at ed553ea the local planner turned both an 80 × 50 × 30 outer box
and a request to fit an item of that size into the same stock and 2 mm shell.
The latter left only 76 × 46 × 28 inside. Keep the requirement and compute
the geometry from it. Check the result again on edit and replay.

[Claude 3D Builds](https://support.claude.com/en/articles/19151300-get-started-with-claude-3d-builds)
connects descriptions, direct manipulation, simulation and delivery. Our
priority is preserving what a design needs to do through every change.
Next come linked assemblies and mates, richer profiles, analysis of edited
solids, motion, interpretation of references and CAD exchange. Those depend
on reliable design references and remain separate projects.

## Phases and exit tests

| Phase | Deliverable | Acceptance |
| --- | --- | --- |
| 1. Model | Store millimetre inputs, stable dimension identities and finite typed rules in one part history. | Preserve manual and assisted journals. Reject stale derived values and missing references. |
| 2. Solve | Propagate locks, ratios with offsets and fit requirements in dependency order. Check hard ranges and show preferred deltas. | Reorder features without rebinding. Explain cycles, multiple drivers and infeasible edits. Report independent dimensions. |
| 3. Author | Add localized controls to the existing feature editor and show derived dimensions and requirements in review. | Link a sketch to stock and a second feature. Change one driver. Review, undo, duplicate, edit independently and reopen. |
| 4. Fit | Let manual and AI users specify item size, side clearance and shared wall and floor thickness for an open rectangular box. | 80 × 50 × 30, 1 per side and 2 wall yields 86 × 56 × 32. A 100 wide item yields 106. Verify the cavity and reject unsupported geometry. |
| 5. Verify | Keep direct edits, AI, previews, chapters and native exports on one evaluator. | Exercise browser and journal paths, real local inference, native results, old workflows, both demo fixtures and generated assets. |

The first scope is directed dimensional constraints on one part. Reuse
stock planes, anchors and patterns for geometric placement. Keep existing
assembly measurements and preference trials. No arbitrary expressions,
global sketch optimizer, device actions or change to evidence authority.
A draft stays reversible and a proposal still requires explicit review.
