# Keep the reason for a choice testable

[Baseline review](DESIGN_REVIEW_AFTER_1377E2F.md) · [Decision workflow](DECISION_PLAN.md) · [Operator guide](../EDITABLE_DESIGN.md)

| Phase | Deliverable | Exit case |
|---|---|---|
| 1. Numeric policy | One boundary verdict, explicit basis, resolution and evidence version. | The 11.5/14.6 mm and 13/16.1 mm datum pairs both meet 3.10. Distinguish genuine misses and uncertain mesh limits. |
| 2. Relationships | User-authored ordered clearances, common coverage and visible balance. | Moving only i4 changes 5/5 to 7/3. Report 4 mm difference and 2 mm offset. Removing a dependency leaves the question unresolved. |
| 3. Movement scope | Explicit fixed references, permitted participants and axis in the design comparison. | Restoring i4 is excluded when it is fixed. No edit, preview or trial mutates a parent implicitly. |
| 4. Feasible alternatives | Intersect span, balance and offset requirements. Compare the parent, closest preference and largest margin. | At ±0.25 mm, derive 70.5–72.5 mm from 70–73. Recheck the 70.5 and 71.5 options. Explain impossible combinations. |
| 5. Reproduction | Keep assumptions, input identities, corner results and reason with the choice. | Reopen across a chapter, rerun against today's geometry, compare linked shifts and require rebinding when the reference changes. |

Preserve earlier journals and proposal formats. Keep the scope digital, the interactions reversible and the choice explicit. Verify public fixtures, serialized assembly trials, both demos, browser journeys and the full project suite.

## Delivery · 13 December 2026

The five phases share a single edit and review path. The [operator guide](../EDITABLE_DESIGN.md#keep-a-middle-part-centered) walks through the example. The desk remains unchanged until a person applies a revision.

| Phase | Implementation | What changed in the example |
|---|---|---|
| 1 | [Numerical criteria](../../geometry/criteria.mjs) and [declared planes](../../ui/workbench/design/datums.mjs) | Both placements of the R03 declared planes measured exactly 3.1 mm. The 3.0999 mm limit passed. The 3.1001 and 3.30 mm limits failed. Original observations retained their own policy. |
| 2 | [Balance](../../ui/workbench/design/balance.mjs) | Three verified surface checks and their common footprint replace manual subtraction. Reopening the shifted desk shows a +2 mm offset. An ambiguous, missing or incompatible dependency leaves the relation unresolved. |
| 3 | [Movement](../../ui/workbench/design/movement.mjs) and [group validation](../../ui/workbench/design/proposals.mjs) | Fixing i4 excludes its proposed restoration before any projection. A v2 proposal from the prior head is still stale after adding a relationship. |
| 4 | [Span calculation](../../ui/workbench/design/planning.mjs) | The 70, 70.5 and 71.5 mm cases have worst margins −0.5, 0 and +1 mm. Four independent shift combinations per case agreed with detailed checks for the span and both sides. Exact equality under ±0.25 mm is infeasible. |
| 5 | [Trial replay](../../ui/workbench/design/trial-history.mjs) | Continuing the selected 70.5 mm design preserved the record. The linked rerun gave +0.5 mm span margin and 0.5 mm largest difference. A replacement shape needs a new comparison. |

### Boundaries and costs

- Keep the v1–v3 journal readers. The first relationship opts into v4. Use existing checks, revision hashes, undo, chapter continuation, candidate preview and measurement reuse. One new relation needs at most two new side measurements if the span is already verified.
- A trial examines two or four analytic cases. It produces at most two distinct edited options and always leaves the current design available. Only the chosen option carries its trial into history. The older pair-only offset tool remains an exploratory calculation.
- External review meshes and native CAD scene surfaces must already be placed in the same frame. Native shape binding excludes the outer placement. The underlying mesh digest still covers the actual placed coordinates. Presentation-only objects remain excluded. The current measurements, constraints and reasons carry no production authority.
- Keep unrelated checks visible and retain missing-pair feedback in preview. General mesh constraints, global optimization, automatic design approval and deriving requirements from history text remain outside this workflow.

### Reproduction

Run `node --test adapter/design-relations.test.mjs` for the public desk, numerical policy, legacy recovery, scoped imports, native scene and chapter cases. With Chrome and Playwright available, run `node --test tests/relations-browser.test.mjs tests/design-browser.test.mjs`. The optional assembly tests use local serialized inputs with `MOONMOLD_ASSEMBLY_TRIAL=1`. No private assembly source is required for the public tests.

The local MoonSuite folder `reports/work-system-review-moonmold-20261212/moonmold/relation-delivery/` contains the shifted v4 design, two proposals for its exact head, the continued 70.5 mm design, trial checks and screenshots. The baseline review records earlier behavior. The final run uses the native CAD mainline introduced in `8d5fe31`.

### Acceptance results

Completed on the native mainline on 13 December 2026.

- `moon fmt`, `moon info` and `moon check --target all --warn-list +unnecessary_annotation` completed successfully. `moon test --target all` passed 40 tests each on wasm, wasm-gc and JS plus 43 on native.
- `npm test` passed 598 tests with no skips. The assembly-enabled design subset passed all 35 cases, including R03 and T1. These runs overlap.
- The native habitat and tower demos accepted three and four objects respectively. Both returned `physicalEffects: false`.
- Chrome passed the native building and assembly journey and the relationship journey, including Chinese 390 px review and reloading both v3 and v4 chapters. A separate Chinese run opened the shifted desk, rejected a stale group, excluded the fixed middle from a group for the correct parent, imported scoped proposals and reran the continued choice.
