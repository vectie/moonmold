# MoonMold design compiler

An editable revision is the program. Geometry is a compiled value. A review,
measurement or study is evidence about specific inputs and a specific result.
The workbench owns consent and history. The compiler owns meaning, dependencies
and diagnostics. Backends own numerical operations and explicit representation
losses. No source-language evaluator, plugin execution or sibling checkout.

## Baseline and reference

At 9362770, a section refresh lowers every layer, then samples the current
section again to paint it. Regeneration walks every profile definition after
mates. Native review starts a fresh executable for every candidate. Recursive
evaluation has no common subexpression table. Two placed copies of the same
cut each run the boolean. A scene with three such copies visits three boxes,
three cylinders, three differences, three tool offsets and three placements.

The [MoonBit SolidCraft port](https://github.com/bobzhang/solidcraft.mbt/tree/1b197968d4761364c674c164e6c174843701f52a)
separates sketch solving, boundary topology, tessellation and STEP. Its
[constraint tests](https://github.com/bobzhang/solidcraft.mbt/blob/1b197968d4761364c674c164e6c174843701f52a/sketch/solve_test.mbt)
check degrees of freedom and rollback. Its [comparison harness](https://github.com/bobzhang/solidcraft.mbt/blob/1b197968d4761364c674c164e6c174843701f52a/demo/check.mjs)
checks edits against recorded reference results. Use these ideas independently.
Measure our own cold and warm compilers on identical revisions. A vendor parity
claim would require separate verification.

## Implementation sequence and gates

0. Freeze representative parts, repeated occurrences, dimensions and edits.
   Measure actual work. Compare geometry and identity, including placement.
1. Separate validated source from typed local operations, references and roots.
   Preserve units, frames, operand order and occurrence identity.
2. Build incremental queries from local inputs and resolved dependencies.
   Check edits to dimensions, workplanes, stock, mates and unrelated parts.
3. Intern immutable instructions in dependency order. Share local geometry,
   keep placement and material per occurrence. Retain only live results.
   Compare incremental and fresh products across edits, cancellation and errors.
4. Trace errors to object, operation or sketch. Expose compiler decisions and
   counts independently of deterministic artifact hashes. Repair and retry.
5. Solve coupled sketch constraints with rank and conflict diagnostics.
   Keep the inexpensive directed path for simple offsets and alignments.
6. Give exact geometry its own boundary representation and backend capability
   checks. A sampled approximation must never silently become precise geometry.
7. Fold identities, eliminate provable redundant computation, share subgraphs
   and propagate unchanged results without changing floating-point evaluation
   order, tolerance policy or authored identity.
8. Use the resulting program for display, engineering exchange and analysis
   eligibility. Exercise STEP and drawing output from eligible geometry and
   preserve source attribution. Unsupported requests must say why.
9. Route manual and AI proposals through the same compiler. Evaluate alternatives
   against explicit requirements. Validate selection, replay and rejection
   without letting a planner apply changes.

For each phase add focused tests and record limitations. Finish with root and
browser checks, both demo builds, generated module verification, the existing
workbench regressions and a commit and remote check on main.

## Implemented architecture

```mermaid
flowchart TD
  A[Manual edit or local MoonClaw proposal] --> B[Typed draft]
  R[Editable revision and stable ids] --> B
  B --> C[Features, directed dimensions and sketch equations]
  C --> D[Section queries, stock, datums and placement]
  D --> E[Versioned native scene]
  E --> F[Validated typed program and occurrence roots]
  F --> G[Live values, reuse and ordered solid operations]
  G --> I[Shape IR and trimmed boundaries]
  I --> H[Derived mesh, renders and review files]
  G -->|Unavailable boundary with diagnostic| H
  I --> J[References, history, STEP, SVG and mass properties]
  D --> K[Supported primitive study inputs]
  K --> L[Separate static study]
  H --> M{User decision}
  M -->|Apply| R
  M -->|Revise| B
  C -->|Rule or section diagnostic| B
  G -->|Object or operation diagnostic| B
```

The workbench and native compiler share a serialized scene contract. Exact
exchange is an explicit CLI target. A saved design keeps its starting offsets,
constraints and intent when a resolved scene or an export loses those details.
Only the existing review flow commits a revision.

## Phase results at 58a1bae

| Phase | Implementation and evidence |
| --- | --- |
| 0 | The executable [compiler tests](../../cad/scene/compiler_wbtest.mbt) exercise a drilled part, repeated placements, operand order, invalidation and removal. They compare cold and incremental STL bytes, volume and topology. |
| 1 | [Lowering](../../cad/scene/program.mbt) separates the source tree from typed single-assignment instructions. The graph records object and operation paths, preserves operand order and shares identical subtrees by structural equality. |
| 2 | [Section queries](../../ui/rabbita-moonmold/browser/workbench_design_parametric/section_compiler.mbt) snapshot mutable inputs. Sampling, solid construction and datum placement are separately reusable. A three-section height edit recomputed 0 sampled profiles, 1 local solid and 2 datum sets. |
| 3 | [Generation evaluation](../../cad/scene/compiler.mbt) relocates operands by value, retains roots and budgets intermediate retention at 100,000 faces. The adapter keeps at most one idle native process for 30 seconds, keyed by workspace and executable digest. Concurrent requests have separate channels. |
| 4 | Object paths, layer ids, point axes and rule numbers localize failures. The native adapter returns ephemeral `compiler` counts. The section canvas exposes `data-sampled`, `data-lowered` and `data-placed` after success. Artifact bytes stay independent of session state. |
| 5 | [Sketch solver](../../ui/rabbita-moonmold/browser/workbench_design_parametric/equations.mbt) propagates released offsets through directed dependencies. Analytic derivatives, orthogonalized rows and backtracking give a local solution and rank. An unresolved residual blocks preview. Browser tests cover redundant relations, conflict and recovery. |
| 6 | [Analytic boundaries](../../cad/scene/boundary.mbt) lower shared operations to the [boundary kernel](BREP_KERNEL.md). Shape identity excludes tessellation density. A live unsupported operation rejects the exchange. The mesh backend remains available independently. |
| 7 | Identity placements fold away. A translated block cutter can disappear only after validating both operands and proving separation beyond weld tolerance. Root reachability discards unused instructions. A live shared result remains available to all occurrences. |
| 8 | [STEP encoding](../../cad/scene/step.mbt) shares each edge between adjacent faces. [Exchange](../../cad/scene/exchange.mbt) writes world projections alongside the placed solids. Existing static studies remain scoped to eligible box and cylinder occurrences, with source and revision bindings. |
| 9 | [Draft comparison](../../ui/rabbita-moonmold/browser/workbench_design_parametric/alternatives.mbt) solves and builds each free-dimension option under the same feature rules for manual and assisted input. It ranks feasible samples and reports rejected ones. A choice still needs native review and explicit acceptance. |

### Work measured

| Scenario | Source visits | Executed | Reused |
| --- | ---: | ---: | ---: |
| Three placements of the same cut, cold | 15 | 7 | 0 |
| Change one bore and reorder | 15 | 4 | 6 |
| Keep a single unchanged occurrence | 5 | 0 | 5 |
| Move that occurrence | 5 | 1 | 4 |
| One hundred placements of the cut, cold | 500 | 104 | 0 |
| Reverse all one hundred placements | 500 | 0 | 104 |

These are operation counts. Validation, hashing, rendering and file encoding
still consume time. Fewer executions alone do not establish an end-to-end speedup.
The compiler holds one successful generation per session. A cold restart builds
from source. No persistent cache, cross-workspace reuse or guessed equivalence
between approximate coordinates is needed.

### Verification at 782902c

Root formatting, interfaces and checks passed. Tests passed on Wasm, Wasm GC
and JS (60 each) and native (63). The nested JS module passed 116 tests,
including 39 in the parametric package. All 613 adapter tests passed. Both
demo builds produced fresh native outputs. Generation verified 230 browser
modules and the UI production build passed.

The six Chrome regression suites covered manual authoring, assembly planning
with local Ollama, mates, studies, relationships and review. The separate
profile trial ran on desktop and touch. Its v14 download matched the
[checked-in design](../../fixtures/geometry/solved.design.json) byte for byte.
A v13 envelope carrying those equations is rejected.

An independent Gmsh 4.15.2 OpenCASCADE import of the
[exchange example](../../fixtures/compiler.scene.json) yielded two volumes.
The solid geometry measured 7049.2035526277 and 603.18578948924 mm³. Both
matched the analytic report within 0.000001 mm³. Both volumes meshed. The
browser's 60 × 30 × 8 solved profile yielded 14400 mm³. A width-linked plate
with a 6 mm through hole yielded 35858.628330588 mm³. A second export
produced byte-identical STEP and manifest files. The external reader is a
verification aid and is absent from runtime dependencies.

### Reproduce

Run the [root checks](../../AGENTS.md), then the [exchange example](../NATIVE_SCENE.md#analytic-exchange).
For the browser suite use the local Chrome, Playwright, MoonClaw and model
setup described in the [geometry trial](GENERAL_GEOMETRY_PLAN.md).

```sh
moon test --target native cad/scene
(cd ui/rabbita-moonmold && moon check --target js --warn-list +unnecessary_annotation && moon test --target js)
npm run check:generated
npm run ui:build
npm run demo
npm run demo:transfer
MOONMOLD_GEOMETRY_TRIAL=1 node --test tests/parametric-browser.test.mjs
MOONMOLD_ASSEMBLY_TRIAL=1 node --test --test-concurrency=1 tests/*-browser.test.mjs
```

### Limits

The solver reports local degrees of freedom among explicitly released offsets.
It does not establish uniqueness across disconnected solution branches.
The feature comparison samples at most four values per chosen dimension.
The [kernel report](BREP_KERNEL.md) supersedes the initial exchange subset.
The [surface Boolean pass](SURFACE_BOOLEAN.md) now evaluates clipped
sections directly in the existing geometry graph. Arbitrary free-form
intersections, general rolling-ball fillets, parametric
STEP history and numerical study of a holed body remain outside the contract.
The [editing guide](../EDITABLE_DESIGN.md#solve-a-sketch) and
[exchange guide](../NATIVE_SCENE.md#analytic-exchange) specify the user contract.
