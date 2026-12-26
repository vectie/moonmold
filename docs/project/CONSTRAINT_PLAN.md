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

## Delivered in b037f8f

[Use the workbench](../EDITABLE_DESIGN.md#drive-a-part-with-constraints).
The [MoonBit evaluator](../../ui/rabbita-moonmold/browser/workbench_design_parametric/constraints.mbt)
uses the same part tree for manual and local AI proposals, input changes
and offline reconstruction.

```mermaid
flowchart TD
  A[Item requirements or independent dimensions] --> B[Typed rules on stable fields]
  B --> C[Resolve dependencies]
  C --> D[Check ranges and nominal cavity]
  D --> E[Rebuild feature geometry]
  E --> F[Native preview and affected checks]
  C -->|Conflict| B
  D -->|Out of range| A
  F -->|Edit| A
  F -->|Apply| G[Versioned journal]
  G -->|Reopen and verify| B
```

### Contract

The first constrained tree opts into `moonmold.editable-design.v8`.
The existing feature action carries an optional nonempty `rules` array
inside the tree. Earlier versions reject constrained input. The stored
resolved values must agree with the rules on reopen. The version survives
chapter continuation and measurement recording. Constraints apply to a
definition, and a duplicate owns an independent copy. Removing the last
rule releases the current dimensions and retains the earlier history.

| Typed rule | Meaning |
| --- | --- |
| `Input(name, value)` | Independent named length in mm. A link uses the source key `$name`. |
| `Lock(target, value)` | Constant dimension in mm. |
| `Link(target, source, ratio, offset)` | Set one dimension to the source times a nonzero unitless ratio plus a signed length. |
| `Align(id, axis, reference, offset)` | Constrain seed U or V to another sketch centre on the same plane, or reference 0 for the face centre. Convert anchors before applying the offset. |
| `Range(target, low, high, preferred)` | Enforce inclusive limits and display the signed deviation from the preference. |
| `Fit(shellId, width, depth, height, gap)` | Hold a centred rectangular item with a gap on each side, flush at the open top. Wall and floor share the shell thickness. |

Fields come from a finite catalogue. Examples include `width`,
`1.wall`, `2.diameter` and `2.u`. A feature identifier follows the step
across a reorder. U and V refer to the stock plane. Pattern pitch is a
length. Pattern count, orientation and placement are separate choices.
Only one rule may drive a field and only one range may check it. Up to
64 rules per part are supported. Resolution follows dependencies once per
field and rejects cycles, duplicate drivers and missing references before
committing a revision. The independent count includes named and fit inputs.
It describes editable scalar dimensions in this catalogue.

The fitting calculation adds twice the sum of gap and wall to each
horizontal item dimension, and one floor thickness to its height. The
evaluator checks both resulting side clearances and the cavity height
against the request. Only the referenced rectangular shell may be active.
The candidate's native geometry is checked separately. A changed fit,
like any edit, carries no structural or fabrication claim.

### Acceptance record

| Test | Observed |
| --- | --- |
| Manual start, save and reopen | Stock 86 × 56 × 32, cavity 82 × 52 × 30, native volume 26,192 mm³. Zero boundary edges, nonmanifold edges and orientation errors. |
| Change item width from 80 to 100 | Outer width became 106. A maximum of 102 blocked preview. A maximum of 110 allowed it and showed +10 relative to the preferred 96. |
| Resize, undo and duplicate | Direct override of driven width was rejected. Undo restored the original head. The edited copy measured 96 wide and the original stayed 106. |
| Linked dimensions | Increasing plate width from 100 to 120 changed a 5% hole from Ø5 to Ø6. A renamed variable drove Ø8. An alignment placed its centre at Y = 40 on a 60 deep plate. |
| AI and touch | Real local inference produced the item requirement in English and Chinese. An English follow-up and manual Chinese touch edit each produced 106 wide stock. The earlier 86 wide revision remained intact. |
| History and failures | Cross-chapter reconstruction, old schema rejection, stale derived sizes, cycles, suppression, conflicting drivers, alignment across anchors and paired cylinder diameters were exercised. |

The root checks, both demo fixtures, 12 JS feature tests, 607 Node tests,
42 design tests with assembly trials enabled, five browser regressions,
the separate real AI Chrome workflow, 230 generated module checks and
the UI build passed. The design tests are a second run of a subset with
trial inputs enabled. See [maintainer notes](HANDOFF.md#dimensional-constraints).
