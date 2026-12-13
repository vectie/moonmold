# MoonMold product review · 12 December 2026

**Proposed direction · based on native CAD revision `2b9904e`.** The reference workspace also exists in the `b1fd280` checkout. These observations cover the local samples below. The experiments did not change shipped behavior.

Read the [phased implementation record](DESIGN_PLAN.md) and
[workbench guide](../EDITABLE_DESIGN.md) for the subsequent changes.

## What someone should be able to do

Open yesterday's assembly, select a particular occurrence of a part, find its editable definition, try one change, see which relationships it affects and save a revision someone else can verify. Preserve the original. The next person should be able to explain both a result and its limits without reconstructing the previous conversation.

The December work-system review found five distinct Aqua R03 kits with four identical part files and 63 identical CAD evidence files apiece. Their handoffs evolved. The lunar robot run also produced two successful spatial-model reflections from one accepted output and a reused checkpoint. Preserve all history. Count fresh execution, reuse and independent confirmation separately.

MoonMold should own geometric facts, edit history, representation lineage and measurements. Keep product selections, specimen records and physical review in the integrating product. Exchange versioned files and receipts. Preserve the existing exact operation schemas, authority ceiling and mock/live distinction.

## What the samples showed

| Question | Observation | Product implication |
|---|---|---|
| Can I reopen the native work? | The Aqua case request contains 4 parts, 11 envelopes and 15 placements. Feeding the request, assembly or single-part recipe into the reference layout composer rejects all three with the same unknown-field message. The layout page dispatches special cut and island recipes, then falls through to that composer. | Recognize the document before selecting the reader. Open the most editable available source. An assembly alone lacks the definitions for its placements. |
| What survives a save? | The stepped-profile fixture reopens as an identical mesh. Its derived layout retains OBJ and a recipe digest. Feeding the layout to the profile editor cannot recover the editable outline. Native standalone recipes regenerated all four Aqua part archives byte for byte. | Retain the working recipe alongside the placement. Keep the batch request or equivalent sources for envelopes and assembly. |
| Which occurrence changed? | The T1 R03 archive has 51 part definitions, 171 placements and 54 placed names. 33 names occur more than once. Four names identify envelopes. DECK is defined but unplaced. Each archived occurrence has only part and frame. | Separate definition, occurrence and role. Quantity and the number placed in a view can legitimately differ. A position or array index is a poor durable key. |
| Can I inspect my actual assembly? | The R01 console has 16 placements and 8,852 triangles. A seventeenth placement is refused. 17 of its 120 unordered part pairs exceed the current 250,000 triangle-pair threshold, including the two shells. | Support bounded native assembly viewing with a selectable subset for expensive work. Keep the existing reference limits until measurements justify changes. |
| What does a gap mean? | A 10 mm cube inside a 20 mm cube has the same 5 mm surface distance as one 5 mm outside it. Touching and crossing both give zero. The current routine accurately describes its limited scope. | Put the measurement kind and remaining uncertainty beside the witnesses. A separate solid relation requires additional reasoning and valid inputs. |

## Recommended sequence and acceptance

### 1. Open and recover the design

Start with a read-only native assembly view alongside the existing reference and semantic routes. Use the request to reconstruct the tree of definitions, occurrences and envelope roles. Display units, parent revision and the selected occurrence's editable source. Let users select or hide envelopes independently. Route a profile to its own editor. When only a derived layout is available, allow placement editing and identify the missing recipe. Never infer the original parametric model from a mesh.

Keep raw source bytes, parent digests, derived outputs, losses and required companion files in a portable manifest. Preserve unrelated prior work if opening fails. Use the existing typed inputs. A design generated upstream needs an explicit local branch or an upstream parameter change before a revision can supersede it.

#### Exit test

Reopen the Aqua request, identify all 15 placements, locate the bezel and its recipe, then reopen it offline. With only assembly JSON, list unresolved definitions. Open the stepped profile, move its placement and revise height from 8 to 12 mm. Recover the original height and pose after restart. No GLB round trip.

### 2. Make verification explain coverage

The native [builder](../../cad/batch/build.mbt) writes assembly JSON. The [verifier](../../cad/batch/verify.mbt) checks assembly mesh and preview checksums. A copy without assembly JSON passed native verification. The original integration ledger covers that file. Preserve existing consumers and implement a clearly scoped completeness check for the editable delivery, including agreement of the exported assembly with the request. Keep file integrity, geometric observations, interpretation and review separately visible.

#### Exit test

An unchanged package passes. A missing assembly, a changed occurrence frame, a missing recipe and a wrong parent each identify the affected file or occurrence. A partial inspection may still be useful and must never appear as complete. A rebuild does not inherit a signed review.

### 3. Make large-assembly inspection practical

Use instance bounds and a reusable bounding volume hierarchy over local triangles. Compute a conservative lower bound before invoking the existing narrow phase. Retain deterministic tie-breaking by original triangle order, source identity and stable witness indices. Budget traversal, memory and precise tests separately. Cancel stale work on edits. Return an explicit incomplete result if budget runs out. Keep camera changes independent of geometry.

An offline experiment scanned all 21,726,832 box pairs in the console model. It invoked the original triangle routine 110,912 times. Of the 14,679,136 front/rear combinations, 12,277 reached the routine. All 103 pairs within the old limit agreed with an exhaustive reference on distance and both triangle indices. The 17 larger results remain experimental. This scan still has quadratic broad-phase cost. Counts do not establish wall-clock speed.

#### Exit test

Confirm the remaining pairs independently before shipping. Test equal minima, nearly coplanar triangles, empty selections, interrupted work and dense worst cases. Compare cold load, repeated selection, edit latency and peak memory on R01 and T1. Viewing T1 must not require flattening 171 instances into a 16-placement layout.

### 4. Carry geometric intent through edits

Give a named measurement a purpose, for example observe distance, maintain minimum clearance or check intended contact. Anchor it to occurrences, local geometry and source revision. A surface gap alone cannot establish containment, penetration or fit. Use explicit unknowns for invalid or unsupported solids. If editing invalidates a selected face, request a new selection instead of silently binding another face.

#### Exit test

The four cube cases above keep their true surface numbers. A solid check either distinguishes the cases with supported evidence or reports why it cannot. Open or inconsistent surfaces never imply a passing solid check. An intended mating face is not automatically a defect.

### 5. Explain change and reuse only what still applies

Start with comparisons and a visible dependency list before caching execution. Preserve original request identity and exact bytes. Separate dependency identities for shape, pose, density, view, generator, tolerance policy and review. Include assembly context in any inter-part finding. If dependencies are incomplete, mark the affected result for recheck.

| Single input change in a copied Aqua request | Observed file changes | Recheck |
|---|---|---|
| Compact JSON | Manifest | Source receipt and parsed equivalence |
| Bezel density +10% | Manifest | Mass and dependent totals |
| Bezel origin Z +1 mm | Three assembly files and manifest | Placement, sections and affected relationships |
| Bezel quantity 1 to 2 | Manifest | Inventory versus placed count and view purpose |
| Separate geometry study | Only bezel changed among four delivered parts | Derived assembly, support proof and relevant views |

#### Exit test

Distinguish the first, second and fourth rows even though the same filename changed. A moved bezel retains its local shape and invalidates world-space findings. A changed recipe identifies all its occurrences. Reordering repeated occurrences preserves their identity or requests resolution. Original review stays tied to its exact revision.

## What to defer

Defer a general constraint solver, unrestricted scripting, a second workflow scheduler and automatic physical disposition. First prove one complete edit and review loop. An assistant can propose a typed change, compare candidates and explain uncertainty using the same bounded commands as the operator. It must not silently apply an unreviewed interpretation of an ambiguous instruction.

## Evidence and scope

The independent audit archive is under the MoonSuite workspace at `reports/work-system-review-moonmold-20261212/moonmold/`. It includes the opening trials, inventory counts, per-pair results, perturbations and validation logs. The archive is for review only. No runtime path or sibling repository is required. The experiments used isolated copies with no writes to the product deliveries. No bench observation or manufacturing approval was created.
