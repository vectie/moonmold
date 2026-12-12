# What should MoonMold tell me before I apply an edit?

12 December 2026 · Review of `655a130` · Proposed work

[First principles review](MOONMOLD_PRODUCT_REVIEW_2026-12-12.md) · [Completed phases](DESIGN_PLAN.md) · [Current workflow](../EDITABLE_DESIGN.md)

## Decision

Put one question in the preview. **Will this edit still meet the relationships I care about, and what evidence supports the answer?** Make that answer portable. A person reopening the design should know which result is current, which result needs another measurement and which question the available geometry cannot answer.

Keep the source, explicit proposal, reversible edits, selective native projection and bounded triangle search delivered in six commits through `655a130`. All 120 console pairs agreed with exhaustive search. The Aqua case rebuilt byte for byte across 16 files. T1 opened 171 placements without flattening the whole assembly. These are distinct results for computation, reproducibility and scale. They establish no physical fit.

## What still costs the designer time

### 1. Choosing geometry that can answer the question

The Aqua R03 kit describes its glass as an outline in the assembly view. The section retains the lower 6 mm. I checked the two request digests against the kit's `checks.json`, projected both through the native preview and measured the selected surfaces.

| Input | Selected pair | Nearest represented surfaces | Difference between bottom and top Z | Illustrative 3.30 mm surface threshold |
|---|---|---:|---:|---|
| Assembly | lcd / glass | 3.610055 mm | 3.10 mm | Surface minimum met, solid relation unknown |
| Section | section-lcd / section-glass | 3.10 mm | 3.10 mm | Below minimum |

The kit declares 3.10 mm nominal air to glass. The assembly's nearest witness spans 1.85 mm laterally as well as 3.10 mm vertically. The distance routine correctly measured the wire outline. Using that number as the vertical gap would give the wrong decision. The 3.30 mm threshold is a counterexample invented for this test. It is not an Aqua requirement. A difference of extrema alone proves no shared support area.

**Change.** Name the intended quantity, direction, reference surfaces, footprint and allowed representations. Import these from a versioned companion bound to the source digest or ask the designer to designate them. Keep the original rectangles, outlines and sections distinct. A presentation outline may answer a mesh question. It cannot establish the air gap across a footprint. No valid binding means unresolved. Do not guess roles from filenames or part names.

**Exit test.** Show both observed distances with their purpose. For the named vertical gap, show 3.10 mm only with supporting nominal datums and coverage for the stated scope. A cropped section alone cannot establish full coverage. Leave real flatness and specimen evidence with the integrating product.

### 2. Finding a failed relationship after applying the change

In Chrome, I set a 70 mm minimum between the example's legs and measured 72 mm. Moving i2 from X6 to X10 produced a preview asking for remeasurement. After applying and measuring, the result was 68 mm. Changes immediately asked for remeasurement again. Reopening retained the 70 mm question. The 68 mm observation was available only as a separate download during inspection.

[The preview](../../ui/workbench/design/studio.mjs) already builds the candidate geometry. [Changes](../../ui/workbench/design/editor.mjs) derives the remeasurement list from differences against the original. This describes what an edit affects, but cannot tell whether anyone has since checked it.

**Change.** Reuse the existing inspection worker for affected saved checks in preview. Show before, candidate, target and remaining margin beside Apply. Keep freshness separate from outcome. A current result can still miss the target. A budget failure stays incomplete. Discard replies for a cancelled or superseded candidate. Preserve explicit human application, including exploratory edits that miss a goal.

**Exit test.** Preview shows 72 → 68 mm, target ≥70 mm and a 2 mm shortfall. Cancel preserves the original result. Apply and rerun clears the remeasurement prompt while retaining the shortfall. A quantity change reuses the spatial observation where dependencies match, with the original receipt and an explicit reuse record. It carries no review decision forward.

### 3. Reconstructing the decision after reopening

Bind each saved check to an identity, scope, purpose and dependencies. Include the result or a verified companion in a portable review package. Keep design history, measurements and decisions separate. An old file with a missing companion should reopen with the question intact and its result unavailable.

Use the [named dimensions](../REFERENCE_DIMENSIONS.md) companion pattern and [revision comparison](../REFERENCE_REVISION_COMPARISON.md) overlay. Reuse the check's exact geometry identities, frames, units, representation roles, algorithm and tolerance policy. A changed threshold may reinterpret the same distance. A changed pose invalidates it. Keep triangle indices local to the measured mesh.

**Exit test.** A second person can recover the 68 mm observation and its witnesses without a conversation or filename match. Swapping in a different mesh invalidates it. Reversing a symmetric gap pair currently permits simultaneous 70 and 75 mm entries. Show the two goals explicitly and request resolution if they claim the same check. Preserve order for directional measurements.

### 4. Editing what the user means

The current parameter enumerator exposed 601 numeric leaves across 15 Aqua definitions and 15,025 across 55 T1 definitions, including unplaced definitions and envelopes. T1's W-SUPPORT alone exposed 1,024 leaves and had four placements. These are counts of numeric inputs, not independent design freedoms.

Offer named dimensions supplied by the author with units, affected definitions and occurrence scope. For shared shapes, show all affected instances and distinguish editing the definition from making a local variant. Keep raw parameters available for inspection. Never infer coupling solely from equal values. A changed source needs an explicit mapping before reusing a parameter binding.

**Exit test.** Select a feature in the view, see its source and the four W-SUPPORT occurrences, and preview one shared change. If a named parameter is unavailable, report that limitation. Do not silently bind the same numeric index in a new recipe.

## A bounded role for an assistant

I evaluated three alternatives on the existing example. The test goal was to reduce the leg gap to 70 mm while keeping the two side gaps to the space envelope equal, if possible. The centering preference was added for this experiment. All three used the existing local meshes.

| Left / right X, mm | Leg gap | Left / right space gaps | Current single-occurrence proposal |
|---|---:|---:|---|
| 10 / 86 | 68 mm | 2 / 6 mm | Accepted for preview, misses minimum |
| 8 / 86 | 70 mm | 4 / 6 mm | Accepted for preview |
| 7 / 85 | 70 mm | 5 / 5 mm | Rejected as one proposal, works as a grouped revision in the model |

The existing revision engine can express the balanced candidate. The [proposal reader](../../ui/workbench/design/document.mjs) deliberately binds one occurrence. Keep v1 intact. A future typed group proposal could enumerate both targets and old values, bind one parent, show all consequences and apply or cancel together. An assistant could compare these alternatives and explain why one was preferred. A person still chooses the goal and accepts the edit.

## Sequence

1. Start with the desk example. Preview affected checks and persist the result through reopen. Remove manual tab switching and duplicate rechecks. Limit automatic evaluation to checks whose representation and scope are clear.
2. Add explicit representation roles and directional measurements. Qualify them against the two Aqua inputs. Leave unrelated firmware, power and physical observations upstream.
3. Expose named feature parameters and shared scope on T1. Add grouped alternatives only after the first two tests pass.

Track time to a defensible choice, unnecessary remeasurements, unresolved questions and recovery on a second machine. Defer a general solver, new scripting surfaces and automatic acceptance.

## Local evidence

Under MoonSuite, `reports/work-system-review-moonmold-20261212/moonmold/after-655a130/` contains the read-only input trials, a saved example, Chinese Chrome screenshots and panel text. The sibling `implementation/` archive records the earlier release. No private models are required by the product. No runtime change is part of this review.
