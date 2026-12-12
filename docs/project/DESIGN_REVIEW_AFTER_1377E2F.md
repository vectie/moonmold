# What must still be true after the next edit?

13 December 2026 · Review of `1377e2f` · Proposed changes

[Delivered decision workflow](DECISION_PLAN.md) · [Operator guide](../EDITABLE_DESIGN.md) · [Evidence boundaries](../CONSTITUTION.md)

MoonMold can reopen a choice with its source, alternatives, measured values and reason. The next question is whether the reason still holds. Two counterexamples point to a small, useful extension of the present workflow. Resolve the numeric inconsistency first. Then let a designer make one relationship explicit and ask which edits preserve it.

## 1. The same nominal gap changes verdict after a common translation

I used the serialized Aqua R03 assembly, LCD i5 and outline i15, with the two declared Z datums from the previous trial. Both cover the same central rectangle from (−10, −10) to (10, 10) mm. For this test only, I set an inclusive minimum of 3.10 mm. I moved both occurrences by +1.5 mm along Z, saved and recovered both results. Only this pair and quantity are under test.

| Declared levels (mm) | Stored gap (mm) | Display string | Current finding |
|---|---|---|---|
| 11.5, 14.6 | 3.0999999999999996 | 3.1 | Below minimum |
| 13, 16.1 | 3.1000000000000014 | 3.1 | Meets minimum |

The [directional calculation](../../ui/workbench/design/datums.mjs) subtracts two binary64 levels. Its direct comparison, [numeric margins](../../ui/workbench/design/limits.mjs) and [formatted values](../../ui/workbench/design/controls.mjs) answer the boundary question separately. Both decimal differences are exactly 3.10 mm. The represented outline, physical assembly and any real acceptance limit remain outside this test.

**Proposed fix.** Specify one comparison policy per measurement basis. For declared decimal dimensions, preserve the exact author-entered quantities and offsets, with explicit units and a supported resolution. For tessellated distances, retain the computed value and numeric uncertainty. When the available precision cannot settle a limit, expose that uncertainty. Feed the same verdict to inspection, comparison, preview, exports and revalidation. Version the policy so reopening an earlier observation cannot silently rewrite the earlier finding. Keep numerical error separate from any user-specified tolerance. Rounding every answer to the display precision or adding a global allowance would hide real misses.

**Exit test.** The declared nominal case is equal at both origins. Against minima 3.0999, 3.1001 and 3.30, the expected results are met, missed and missed. Test both sides of an upper limit as well. Changing display precision must have no effect on a decision.

## 2. The designer remembered centering. MoonMold remembered two numbers.

I opened the previous delivery's continued desk design. Choice C had a 70 mm span with 5 mm on each side of the space envelope. The range 70–73 and preference 70 were live. The history described both side distances. The two side checks had purpose `observe`.

I translated only the envelope i4 from X20 to X22. After saving and reopening, the side distances were 7 and 3 mm. The span was still 70, with zero deviation from preference. The old reason was still readable. Both side observations were updated. There was no missing-pair hint because those pairs were already tracked. This is correct under the current [coverage model](../../ui/workbench/design/coverage.mjs).

Three meanings had coincided at the original design. The designer might want equal sides, exactly 5 mm on each side, or at least 5 mm on each side. They have different answers when both sides become 5.25 mm. A sentence in history cannot decide which rule should survive.

**Proposed fix.** Offer one typed relation that compares two compatible clearances. Let the designer choose equal gaps, an allowed absolute difference, or a preference for smaller difference. Make the chosen axis, opposing faces, ordered participants, representation roles, overlap and units explicit. Keep the envelope scope visible. Require evidence that the envelope is between the two supports on the stated axis. Identical nearest distances on arbitrary meshes cannot establish centering. If the inputs lose coverage or cannot share a frame, report the relationship as unresolved.

**Exit test.** With an explicit equal-gap goal the changed case shows a 4 mm gap difference, or 2 mm center offset toward the right for these aligned boxes. Moving all three together preserves the result. Changing only the span threshold does no new mesh search. Removing either input leaves the combined question unresolved. A historical sentence alone creates no requirement.

## 3. Identical measurements can describe different edits

The next decision depends on which position may change. I used one unchanged parent and a standard [grouped proposal](../../ui/workbench/design/proposals.mjs) with four alternatives. The fixed-envelope assumption below is an experiment. Existing proposals enforce starting values but do not carry that assumption as a rule.

| Option | X of i2 / i3 / i4 | Span | Sides | Span under four offsets | Worst margin to 70–73 |
|---|---|---:|---|---|---:|
| Keep shifted design | 7 / 85 / 22 | 70 | 7 / 3 | 69.5–70.5 | −0.5 |
| Restore envelope | 7 / 85 / 20 | 70 | 5 / 5 | 69.5–70.5 | −0.5 |
| Move both legs | 9 / 87 / 22 | 70 | 5 / 5 | 69.5–70.5 | −0.5 |
| Closest to preferred span under the trial | 8.75 / 87.25 / 22 | 70.5 | 5.25 / 5.25 | 70–71 | 0 |
| Largest worst-case span margin | 8.25 / 87.75 / 22 | 71.5 | 5.75 / 5.75 | 71–72 | +1 |

All lengths are millimetres. I shifted each leg independently by ±0.25 mm along X while holding the envelope fixed within each trial. I cross-checked the [analytic span](../../ui/workbench/design/limits.mjs) against detailed surface searches for all 20 cases. These offsets are illustrative. They are neither a production tolerance nor a probability model.

- If the envelope is fixed, restoring it is inadmissible even though its three readings match moving both legs. Show the touched parts and fixed references alongside the results.
- With independent leg shifts, the span changes by up to 0.5 mm. A nominal span in [70.5, 72.5] stays inside [70, 73] for these boxes. Pick 70.5 to stay closest to the stated preference, or 71.5 to maximize the smaller remaining margin. Neither objective follows from the minimum alone.
- A common shift of both legs leaves their span unchanged and changes the balance relative to the envelope. Opposite shifts change the span while preserving nominal symmetry. The centered designs reach a 0.5 mm side difference in the independent trials. Exact symmetry in every trial is infeasible under these assumptions. Show the conflicting case instead of proposing more moves.

**Proposed fix.** Add explicit fixed and movable occurrences to the comparison session. Reuse the ordered anchor convention from [reference distribution](../REFERENCE_DISTRIBUTION.md) and the [revision overlay](../REFERENCE_REVISION_COMPARISON.md) for explaining the change. Keep the reference layout's projected gaps separate from verified design measurements. For the supported boxes only, derive the feasible span interval first. Offer the unchanged design, nearest feasible preference and largest margin where distinct. Recheck saved questions and disclose uncovered relationships before applying.

## 4. Make the decisive trial reproducible

In Chinese Chrome I loaded the shifted design, compared the four options, ran the offsets and previewed the 70.5 mm option. I separately applied it through the design API, continued the journal and reopened it in Chrome. The saved choice retained the parent, numeric edits, goal definitions, compared distances, selected index and free-text reason. The [trial panel](../../ui/workbench/design/review-ui.mjs) keeps offsets in the UI. The fixed set, variation assumptions and decisive corner are absent from the structured choice.

**Proposed fix.** When a trial informs a choice, attach a small optional record to that choice. Include the exact parent and option identity, affected inputs, fixed references, axis, linked or independent shifts, tested limits, calculation policy, worst case and remaining margin. Reopen it in history and allow an explicit rerun against the current design. Distinguish old evidence, current results and missing bindings. Keep observations with their original authority. Avoid another export step for the designer.

**Exit test.** A second person can explain why 70.5 was chosen over 70 and 71.5 without the chat. A linked-shift rerun reports a different dependency assumption. A substituted envelope prompts rebinding. Earlier choices without trials remain readable with no inferred data.

## What to remove and what to keep

Remove manual subtraction of paired gaps, retyping trial offsets, and repeated evaluation of candidates that violate a declared fixed reference. Keep the unmodified design, explicit user choice, original sources, exact typed operations and evidence limits. An assistant can find an informative counterexample and offer a bounded repair. The designer supplies the fixed references and preference. Defer a general solver and any automatic inference of requirements from prose.

The local MoonSuite evidence directory is `reports/work-system-review-moonmold-20261212/moonmold/after-1377e2f/`. Run `replay.mjs`, `boundary.mjs` and `browser.mjs` from the reviewed checkout. The first uses the preceding public desk delivery, the second needs the serialized R03 input under `.tmp/aqua.json`, and the third uses Chrome and Playwright. The review adds no runtime dependency and changes no product behavior.
