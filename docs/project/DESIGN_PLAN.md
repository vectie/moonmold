# One editable assembly from opening through review

[Product review](MOONMOLD_PRODUCT_REVIEW_2026-12-12.md) · [Workbench guide and architecture](../EDITABLE_DESIGN.md) · Baseline 2b9904e

## Design decisions

The useful unit of work is an editable revision that another person can open,
change and inspect. Keep the smallest set of inputs needed to reproduce it.
Spend computation on changed geometry. Preserve the human choice of what to
change and how to interpret the result.

| Earlier cost or conflict | Implemented change |
|---|---|
| Converting to a presentation mesh to see the assembly discarded editability. | Dispatch by source type and project the original definition. |
| Export and preview could drift or repeat expensive geometry checks. | One native inspected mesh path returns volume, repair and topology facts to both callers. |
| One legacy verifier passed a delivery without its assembly companion. | Make completeness an explicit verification mode. Keep the older coverage stable. |
| Repeated components and duplicated kits blurred what changed. | Scope IDs to source history. Report affected occurrences, quantity, density and checks independently. Keep reuse separate from review. |
| Testing every triangle pair blocked useful inspections. | Index detailed surfaces, preserve exact-test ordering for ties and stop with an explicit incomplete result on budget exhaustion. |
| Manually retyping a suggested edit obscured its target. | Import and export finite proposals bound to the selected occurrence and revision. Preview and apply are distinct actions. |

## Delivery phases

| Phase | Outcome | Acceptance |
|---|---|---|
| 1. Source and completeness | Keep native v1 behavior available. Add explicit editable verification and a bounded view of local CAD definitions. | Rebuild the original. Detect missing, altered and mismatched companions. Keep snapshots distinct from source. |
| 2. Inspection | Separate distance math, indexed search and interpretation. Preserve witness identity, bound work, explain incomplete results. | Differential checks on 120 console pairs and tiny gaps. Distinguish four cube cases. Open meshes stay unresolved. |
| 3. Revision model | Retain sources and stable occurrences with reversible typed edits. Bind parent, changes, measurements and losses. | Height 8 to 12, occurrence movement, repeated definitions, density and quantity changes, stale input, reopen and restore. |
| 4. Workspace | Recognize designs from Open. Reuse the viewer and UI language. Preview, inspect, save and recover without losing the reference workflows. | Use a real native request, standalone recipe, incomplete assembly, profile and a large assembly. Check desktop and mobile interaction. |
| 5. Release | Recheck original callers and document the actual limits. | Run all module checks, live fixtures, end-to-end acceptance, inspect diff and verify main. |

Keep local edits explicit. Preserve the original request, geometry, review scope and authority. No automatic acceptance, product-specific dimensions, external product imports or physical operations.

## Acceptance record · 12 December 2026

1. **Source and completeness.** Rebuilt the Aqua R03 case into a fresh
   directory. All 16 files matched the delivery byte for byte. Editable
   verification passed. Tests independently removed the assembly, moved an
   occurrence in the assembly file and removed a recipe. Each failure named
   the affected companion. The legacy check still accepts a missing assembly.
2. **Inspection.** Compared indexed and exhaustive searches on the 16-instance,
   8,852-triangle R01 console. All 120 distances and both original witness
   indices agreed. Across 21,726,832 possible pairs, the index called the
   triangle routine 125,823 times, at most 5,639 per query. The earlier
   offline scan used a different traversal. These are work counts. They
   imply no timing guarantee. Tests cover equal minima, tiny gaps, dense
   budget exhaustion, open shells, containment, separation, contact and overlap.
3. **Revisions.** Covered stale parents, altered actions, original UTF-8 source
   recovery, reordering, shared definitions, density and quantity, and
   observation provenance. A moved instance retained its local shape. Only
   spatial edits invalidated dependent surface checks.
4. **Workspace.** Chrome covered desktop and 390 × 844 layouts, English and
   Chinese controls, multi-parameter proposal round-trip, cancellation,
   inspection, undo/redo and reopening the 8 → 12 mm profile with translation
   after reload. Also opened the real Aqua request and standalone recipe,
   the console layout and T1. An incomplete snapshot identified missing
   definitions. The T1 overview drew 2,052 triangles for 171 placements.
   Loading the first detailed occurrence brought in 64,764 source triangles.
5. **Release.** Checked all MoonBit targets and the Node adapter suite.
   Exercised both deterministic demo fixtures. Separately ran the qualified
   Blender and MCP tests. No design measurement relies on mock or live
   Blender output. No goal requires physical authorization.

### Cost of projection

One local run, in separate Node processes with the native tool already built.
Times include validation and projection. They exclude browser rendering and
human interaction. Peak RSS describes the Node process only, excluding the
native subprocess, GPU and browser.

| Data | First open | First detail request | Repeated projection | X move + validation | Peak RSS |
|---|---:|---:|---:|---:|---:|
| Console R01 | 231 ms | 169 ms | 169 ms | 175 ms | 223 MiB |
| T1 | 124 ms | 4,594 ms | 89 ms | 107 ms | 134 MiB |

The console reader recomposes the layout on explicit projection. Ordinary
tree selection reuses the existing view. T1 pays its tessellation cost when
detail is requested. Both moves required zero local native remeshes.

### Reproduce the checks

Run the project validation commands in AGENTS.md, then the separate live
and demo checks below. The Chrome test uses a locally available Playwright
installation and Chrome. The default run uses public fixtures only.

```sh
npm run test:blender
npm run demo
npm run demo:transfer
node --test tests/design-browser.test.mjs
```

Optional local trials read serialized copies under the checkout's ignored
`.tmp/`. For the 120-pair comparison supply `console.json` and run
`MOONMOLD_CONSOLE_TRIAL=1 node --test adapter/proximity.test.mjs`.
For native trials supply `aqua.json` and `t1.request.json` and run
`MOONMOLD_ASSEMBLY_TRIAL=1 node --test adapter/design.test.mjs`.
The browser trial uses all three files with the same assembly flag. These
copies and the local evidence archive stay outside the product repository.

General constraint solving, persistent face matching across topology changes,
solid classification beyond supported boxes and upstream synchronization
remain outside this release. A proposal cannot authorize its own application.
