# Protect design intent through a decision

[Review and counterexamples](DESIGN_REVIEW_AFTER_0589B9A.md) · [Operator guide](../EDITABLE_DESIGN.md)

Use the saved desk at 0589b9a, the two newly recorded deck relationships and the serialized T1 assembly as the acceptance cases. Preserve existing source formats, explicit choice, faithful replay and the [digital authority boundary](../CONSTITUTION.md).

| Phase | Implementation | Acceptance |
|---|---|---|
| 1. Keep requirements | Separate observation from changing or retiring a requirement. Include the parent design in comparisons. | Observe then move to X10, reopen and still see 68 mm against 70. Keep 72 with 6/6 sides without a revision. |
| 2. Discover omissions | Look for untracked neighbours before and after a move. Let the designer choose what to measure. | Raising the deck 5 mm offers both legs. Tracked pairs show 0 → 5 mm. Dismissing hints changes nothing. |
| 3. Express trade-offs | Distinguish hard bounds from preferred dimensions. Offer independent offset trials on supported geometry. | 72 meets a minimum of 70. C is centered at nominal 70. With ±0.25 mm shifts C reaches 69.5 and the parent reaches 71.5. |
| 4. Continue a design | Retain journal lineage, instance identity, compared alternatives, choice and rationale. | At 128 revisions, continue, save, reopen, edit and recover the earlier choice. Reject mismatched lineage. |
| 5. Reuse verified work | Reuse matching searches within a comparison and bound local definition retention. | Selecting C adds no pair searches. T1 i1 → i58 → i1 needs no repeat mesh while resident. Changes and eviction invalidate reuse. |

Run the browser journeys, public regression suite, local assembly trials, project checks and both demos. Keep digital measurements separate from production limits, physical evidence and approval.

## Implementation and acceptance

The five phases are implemented. Keep the [review](DESIGN_REVIEW_AFTER_0589B9A.md)
as the record of earlier behaviour. The desk files demonstrate why one
geometry can support two different choices.

| Parent and intent | Result |
|---|---|
| At least 70 mm, equal sides preferred | Keep X6/X86. The span is 72 mm, with 6 mm to either side. No change is recorded. |
| Allowed 70–73 mm, preferred 70 mm, equal sides preferred | X7/X85 reaches 70 with side distances 5/5. The user chooses whether the preference is worth losing 2 mm of margin. |
| Independent illustrative offsets of ±0.25 mm on X | The parent reaches 71.5 mm. The split reaches 69.5 mm when the first leg moves +0.25 and the second −0.25. Neither case supplies a physical tolerance. |
| Deck moves from Z24 to Z29 | Neither leg appears in the original deck checks. The preview offers both pairs. Tracking them yields two changes from zero distance to 5 mm. The original solid relation remains unresolved. |

### Boundaries between modules

- [Model](../../ui/workbench/design/model.mjs) owns the source, occurrence
  mapping, typed mutations and dependency changes. [Document](../../ui/workbench/design/document.mjs)
  owns replay, continuation and restoration. [Proposals](../../ui/workbench/design/proposals.mjs)
  verifies grouped edits against the actual parent.
- [Coverage](../../ui/workbench/design/coverage.mjs) shortlists neighbours.
  [Review](../../ui/workbench/design/review.mjs) verifies or measures the
  requested detailed geometry. [Limits](../../ui/workbench/design/limits.mjs)
  interprets numeric margins and optional independent offsets.
- [Reuse](../../ui/workbench/design/reuse.mjs) keeps trial observations in
  memory for live choices and bounds stored mesh bytes. Serialized choices
  retain historical distances. They cannot prime this cache.

### Reproduction and performance

Run `node --test adapter/design*.test.mjs`. Add
`MOONMOLD_ASSEMBLY_TRIAL=1` for local CAD inputs. With Chrome and Playwright
available, run `node --test tests/design-browser.test.mjs` and enable the
same flag for T1, Aqua and the reference console. The [earlier setup](INTENT_PLAN.md)
lists the serialized inputs. The public tests include a synthetic 128-row
history with a reordered placement, feature name, nominal datum, scope,
choice, subsequent edit, rollback and rejected mapping changes.

On the desk, comparing three alternatives did seven surface searches.
Selecting the equal split added one batch validation and zero searches.
Changing the shared definition invalidated all three pair results.
On the original 171-placement T1 input, i1 → i58 → i1 went from requesting
the 64,764-triangle mesh again to requesting no new mesh on return. The
response shrank from 3,318,413 bytes to 2. Single-run Node projection times
were 2,030 ms before and 144 ms after. The retained encoded mesh data was
3,303,354 bytes at return. The Node process reported peak RSS of 160,016 KiB
across the run. The cache limit applies to retained payloads only. These
measurements exclude browser rendering and are sensitive to host load.

Local evidence resides in MoonSuite under
`reports/work-system-review-moonmold-20261212/moonmold/decision-delivery/`.
The retained counterexamples are in the adjacent `after-0589b9a/` directory.
