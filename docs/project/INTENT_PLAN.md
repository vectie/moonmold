# Preview design consequences before applying edits

Baseline [655a130 review](DESIGN_REVIEW_AFTER_655A130.md). Keep exact inputs, reversible local decisions, independent measurements and human control. Each phase has a small real example that can disprove the proposed improvement.

| Phase | Work | Exit test |
|---|---|---|
| 1. Preview | Separate measurement from interpretation. Evaluate affected checks against a disposable candidate. | With a 70 mm target, moving the left leg to X10 shows 72 → 68 mm and a 2 mm shortfall. Cancelling retains 72. |
| 2. Evidence | Save verifiable observations alongside the journal. Track freshness separately from the outcome. | Recover the 68 mm witnesses after restart. Quantity reuses geometry. Stale evidence stays unavailable. Detect conflicting goals for reversed symmetric pairs. |
| 3. Scope | Declare representation use, named directional gaps, coverage and nominal datums. | Distinguish the Aqua wire and cropped section from a scoped 3.10 mm vertical datum gap. Unsupported geometry stays unresolved. |
| 4. Features | Expose named scalar bindings, search, shared occurrences and local variants. | Edit one T1 definition shared by four occurrences. A local variant leaves the other three unchanged. No automatic mapping to another source. |
| 5. Alternatives | Compare bounded sets of typed edits against one parent. Keep v1 single-selection proposals. | Compare 10/86, 8/86 and 7/85. The balanced candidate has a 70 mm gap and 5/5 mm side gaps. Choose explicitly and undo as one revision. |

Finish with browser journeys, public fixtures, local serialized trials, project validation, both demos and independent live provider tests. Keep previous reports as historical evidence.

## What changed

1. **Preview** shares one interpretation function with explicit measurement.
   Candidates own their own geometry and results. The workbench evaluates
   only checks affected by the proposed edits and reports incomplete work.
   Cancelling or stopping leaves the applied revision intact.
2. **Evidence** lives in the editable design v2 file alongside the journal.
   The system verifies the origin, dependency identities and placed mesh
   before showing a recovered surface witness. Changes reports the measured
   outcome separately from the dependency list. The original receipt stays
   attributable when reinterpreting a threshold or changing quantity.
3. **Scope** retains surface observations and adds ordered, named X/Y/Z
   gaps for a covered rectangle. A full model uses verified box faces.
   Explicit nominal planes follow translations and expire on shape changes.
   Coverage requires both surfaces. Nominal answers carry their own scope.
4. **Features** use author names and source parameter indices within the
   current history. A repeated definition shows every placement. A local
   variant splits one unit of inventory and copies bindings. Metadata alone
   can reuse already validated geometry.
5. **Alternatives** compare up to four sets of numeric edits from one parent,
   including edits to different occurrences. Changing a shared field twice
   through different instances is ambiguous and rejected. Explicit selection
   and an optional reason travel in one reversible revision. The editor can
   derive translations for boxes separated on a single axis. An external
   assistant may use the same proposal file without any execution access.

## Acceptance cases

| Case | Evidence |
|---|---|
| Desk preview and recovery | 72 → 68 mm against 70 mm. The 2 mm miss survives reopening. Altered observations and substituted meshes fail recovery. A quantity change preserves the original measurement identity. |
| Desk alternatives | X10/86 yields 68 mm and side gaps 2/6. X8/86 yields 70 and 4/6. X7/85 yields 70 and 5/5. One undo restores both original placements. |
| Aqua R03 | Assembly and section give 3.610055 and 3.10 mm on their own surfaces. Neither is treated as full coverage. The explicit plane test uses Z11.5 and Z14.6 over a declared central rectangle. It reports 3.10 mm. The 3.30 mm test threshold is illustrative. |
| T1 | W-SUPPORT has 1,024 input fields and placements i58, i70, i123, i135. A shared height change affects four. Splitting one variant leaves the other three on the revised shared definition. |
| Limits | Of 14 affected pairs in the budget fixture, 12 return values and two report the limit. No partial result is promoted. History has 128 revisions and the design retains the latest 256 observation records. |

### Reproduction

- Follow the [operator guide](../EDITABLE_DESIGN.md) or use
  `node --test adapter/design-review.test.mjs` for the public cases.
- Run `node --test tests/design-browser.test.mjs` with Chrome and Playwright
  available. It exercises proposal round trips, choice, grouped undo, actual
  downloads, witness recovery after reload, directional inspection, variants,
  and the Chinese phone layout.
- The optional `MOONMOLD_ASSEMBLY_TRIAL=1` flag adds serialized local inputs to
  both commands. Under the checkout's ignored `.tmp/`, use the Aqua case and
  section requests as `aqua.json` and `aqua-section.json`, the T1 request as
  `t1.request.json` and the saved console layout as `console.json`.
  Source repositories and private delivery files are absent from the product.

This is a digital review workflow. General solid classification, automatic
constraint solving, physical disposition and implicit approval remain outside
the design contract.
