# When should MoonMold leave a design alone?

12 December 2026 · Product review of `0589b9a` · Proposals below are unimplemented

[Delivered workflow](INTENT_PLAN.md) · [Operator guide](../EDITABLE_DESIGN.md) · [Product boundary](../CONSTITUTION.md)

**Keep the current design in every comparison.** Tell the designer which requirements still hold, which have changed, and which relationships the model has never checked. Require a reason to prefer a change over doing nothing. That reason can be an explicit design goal. It need not be another form to fill out.

The five previous phases shipped preview, portable observations, scoped measurements, feature editing and grouped choices. The next bottleneck is preserving the meaning of those choices. The following trials used the published workbench code, the [desk fixture](../../ui/workbench/design/example.json) and a serialized T1 request. The separate native scene work in progress was outside this baseline.

## 1. Preserve the difference between a limit and a target

The saved desk design contains one minimum of 70 mm between i2 and i3. The distances to envelope i4 are observations. Neither centering nor a preferred exact span is encoded. I replayed the three saved proposals against the same parent and added the unchanged design to the comparison.

| Choice | Leg X coordinates (mm) | Gap (mm) | Margin over 70 (mm) | Side distances (mm) | Worst of four trial offsets (mm) |
|---|---|---:|---:|---|---:|
| Keep | 6 / 86 | 72 | +2 | 6 / 6 | 71.5 |
| A | 10 / 86 | 68 | −2 | 2 / 6 | 67.5 |
| B | 8 / 86 | 70 | 0 | 4 / 6 | 69.5 |
| C | 7 / 85 | 70 | 0 | 5 / 5 | 69.5 |

The last column is a sensitivity experiment. I translated each detailed leg mesh independently by ±0.25 mm along X and measured all four combinations. These invented offsets are illustrative. They supply no production tolerance or physical evidence.

For a minimum and a preference for equal sides, keep the original. For a requested nominal span of 70 with equal sides, choose C among these alternatives. If the minimum must hold throughout those trial offsets, C fails one case. All three answers follow from the same model.

[Move generation](../../ui/workbench/design/alternatives.mjs) currently offers three ways to reach the boundary even when the minimum is satisfied. The independently supplied A/B/C set differs from those automatic moves. [Comparison](../../ui/workbench/design/comparison-ui.mjs) shows the submitted alternatives only. It never auto-applies one.

**First change.** Show the current measurements beside every candidate, including unchanged checks that matter to the decision. Keep minimum, preferred nominal value and allowed interval distinct. Ask for an objective only when it changes the choice. Offer moving to the boundary as an explicit option. Preserve v1/v2 meanings. A new goal type needs a versioned contract. Avoid a composite score or automatic acceptance.

**Exit test.** The original wins on no change with the saved minimum. C wins on exact nominal plus symmetry. The offset study runs only on request and lists the offending inputs. An unresolved check cannot count as a pass.

## 2. Measuring again can remove a requirement

In Chinese Chrome I opened the desk with its minimum, selected i2 → i3, changed the purpose to Observe distance, then chose Measure & remember. Moving i2 to X10 showed 72 → 68 mm with no shortfall. Replaying the same steps through the document API and reopening yielded zero active minima. The old minimum was still in history.

[Document actions](../../ui/workbench/design/document.mjs) replace the surface check for the same ordered pair. [Inspection](../../ui/workbench/design/inspection.mjs) confirms replacement of a reversed goal but treats the same order as an ordinary measurement. The existing [interpreter](../../geometry/inspect.mjs) already separates a measured value from its meaning.

**First change.** Make a one-off observation independent of editing the requirement. Keep one current measurement for equivalent inputs. Let the designer explicitly edit or retire the saved minimum and show the before/after goal. Existing journals must replay exactly as authored. Preserve direction and coverage for axis gaps.

**Exit test.** Observe, move, save, reopen. Show 68 mm and 2 mm short until the goal is explicitly changed. Undo retirement restores the goal. No additional triangle search is needed just to change the threshold.

## 3. Expose gaps in check coverage

In the same design, raising deck i1 from Z24 to Z29 affected zero saved pairs. The three existing measurements correctly stayed at 72, 6 and 6 mm. After adding two intended-contact checks, that identical edit showed **two distances changing from 0 to 5 mm** in Chrome. The rounded deck's initial solid relation was unknown. Zero surface distance alone cannot prove contact.

[Impact filtering](../../ui/workbench/design/document.mjs) starts from saved pairs. An empty affected list can therefore mean an important relationship has never been described.

**First change.** In preview, flag moved occurrences with no relevant checks. Offer a short list of potential relationships based on old and new neighbourhoods. Bounds can shortlist candidates only. Use detailed geometry to measure, disclose limits and let the designer decide what to track. Keep hints separate from authored requirements. For Aqua, suggest checking the declared footprint or asking for an upstream observation if the question is flatness. Preserve the scope of outline and section evidence.

**Exit test.** The bare deck edit reports missing coverage. The tracked edit shows both changes. Dismissing hints changes neither the journal nor the model. No exhaustive scan of all 14,535 T1 pairs is required.

## 4. Carry the decision across a handoff

Choosing C with a reason and reopening the saved design retained three checks, six observation records and the choice text. The other candidates and their comparison were available via a separate proposal download. Reimporting the current native batch alone gave zero checks, observations and choices, as expected for that format.

A separate 128-revision trial reached the documented limit. The suggested source export followed by import lost three checks, three observation records and one named feature in the new history. The original design file remained intact. Increasing the limit would postpone the loss.

**First change.** Offer a continuation at the revision boundary. Preserve the old design digest, explicit occurrence mapping, live goals, feature names, datums and roles. Link the selected option to its parent, proposal digest, compared results and rationale. Keep recipe and batch exports unchanged. If an identity cannot be mapped, show what needs rebinding. Reverify observations against current dependencies. Never transfer approval.

**Exit test.** Continue at revision 128, edit again, recover the original choice and explain why the current design differs. A reordered unrelated source cannot inherit the old goals by matching names or slots.

## 5. Reuse the work that produced a choice

- Comparing A/B/C incurred three native validations with no new definition meshes and seven pair searches. Previewing C again performed one validation and three more searches. The comparison deliberately releases full candidate scenes. Retain a small set of measurement results for the open comparison and verify their geometry, scope and policy on selection. Bind any reused evidence to its actual computation and the selected revision. Keep native validation.
- In a separate Node projection run, T1 opened 171 occurrences in 127 ms. Loading i1 took 2,381 ms. Requesting i1 immediately again took 72 ms. After i58, returning to i1 rebuilt 64,764 triangles in 2,030 ms and returned 3,318,413 bytes again. [Projection](../../ui/workbench/design/projection.mjs) discards unfocused detailed definitions. These single local timings exclude browser rendering and cannot be compared directly with a loaded Chrome run.

**Exit test.** Choosing unchanged C needs zero additional pair searches for matching inputs. Switching i1 → i58 → i1 with room for both meshes needs no repeat tessellation. Bound the local cache by bytes, measure peak memory and repeat latency, and test eviction, source replacement and edits. Never substitute overview geometry for detail.

## Suggested delivery order

1. Protect the active requirement and add the unchanged row. Both can ship with the existing file formats.
2. Reveal missing relationships, then add explicit targets and optional sensitivity trials. Use the desk counterexamples before broadening the geometry domain.
3. Carry decisions through continuation. Reduce repeated geometry work using the same dependency identities. Test both cache hits and invalidation.

An assistant can propose a missing check, explain the smallest decisive difference between choices and run bounded counterexamples. Designers own the requirements and choice. Keep physical observations with their source and specimen. Defer a general solver, a new scripting surface and autonomous acceptance.

## Reproduction

Under MoonSuite, `reports/work-system-review-moonmold-20261212/moonmold/after-0589b9a/` holds local evidence. Run the scripts from a checkout of the reviewed commit. The desk scripts read the sibling `intent-delivery/` files. The T1 run requires the original serialized request at `.tmp/t1.request.json`.

| Script | Output |
|---|---|
| `replay.mjs` | `results.json` with parent, margins, corner cases, search counts, reassigned purpose and history boundary |
| `coverage.mjs` | `coverage.json`, a saved five-check desk and a parent-bound lift proposal |
| `browser.mjs` | Chinese Chrome screenshots and panel text for the two counterexamples, with Playwright available |
| `return.mjs` | `t1.jsonl` with source digest, focus, native requests, bytes and projection time |

The scripts are local review tools. They introduce no runtime dependency or new operation.
