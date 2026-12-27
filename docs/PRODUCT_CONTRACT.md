# MoonMold product contract

Class: domain pack
Maturity: early digital-model alpha
Last reviewed: 2026-12-27

## Outcome

MoonMold converts governed spatial intent, references and constraints into
editable digital models with explicit representation lineage and validation
evidence.

## Ownership

MoonMold owns semantic spatial operations, editable model artifacts,
representation transformations, validation findings and manufacturing-candidate
preparation. It does not own arbitrary scripts, general CAD claims, structural
certification, machine control, robot control or fabrication authority.

## Capability status

| Capability | Status |
| --- | --- |
| Backend-neutral artifact and lineage contracts | available |
| Bounded semantic operation validation | available |
| In-process mock backend | available; fixture/reference evidence |
| Durable MoonFlow v2 invoke/reconcile/health | available |
| Rabbita spatial operator and named review | available |
| [Native building plans and scenes](NATIVE_SCENE.md) | default builder and native rendering |
| Current building/primitive procedure fixtures | experimental |
| [Native CAD recipes and assemblies](NATIVE_CAD.md) | bounded digital tessellation and export |
| [Canvas authoring and review](project/STUDIO_PLAN.md) | native box and cylinder creation, independent copies, reversible removal, world-axis movement, face picking and comparison previews |
| [Local editable design](EDITABLE_DESIGN.md) | named dimensions, scoped variants, directional gaps, explicit ranges, ordered box balance, scoped translations, replayable digital trials, portable observations and continued histories |
| [Parametric features](EDITABLE_DESIGN.md#build-a-plate-with-linked-holes) | native scene stock planes, ordered sketch operations, corner treatment, shell, linked patterns and v6 journals |
| [Static force studies](project/FORCE_PLAN.md) | selected native box or straight cylinder, MoonMoon fields, revision replay and comparison |
| [AI modeling](project/AI_MODELING_PLAN.md) | local single-part proposals, explicit preview and resolved feature history in v7 or later |
| [Dimensional constraints](project/CONSTRAINT_PLAN.md) | v8 single-part named inputs, driven dimensions, same-face sketch alignment, ranges, preferences and rectangular item fit |
| [AI-native assembly](project/ASSEMBLY_PLAN.md) | v9 linked case and cover or parallel plates, shared drill axes and support geometry, reversible edits and local replay |
| [In-context modeling](project/IN_CONTEXT_PLAN.md) | v10 local member features, linked dimensions and projected datums inside one assembly, native previews and offline replay |
| [General assembly and mates](project/MATES_PLAN.md) | v11 directed rigid frames, driven stock dimensions, bounded revolute and sliding joints and native placement review |
| [Solid clearance](project/MODELING_ROADMAP.md#2-solid-clearance) | Placed analytic boundaries, gap witnesses, contact and common volume at a pose and across sampled joint travel. Unresolved pairs remain visible. |
| [AI design orchestration](project/ORCHESTRATION_PLAN.md) | v12 local MoonClaw plans, optional MoonProj task references, native feature and mate compilation, one preview and offline replay |
| [Profile solids](project/GENERAL_GEOMETRY_PLAN.md) | v13 editable sections, directed point dimensions, local datums, selected edges and v2 native scene solids for digital review |
| [Design compiler](project/DESIGN_COMPILER.md) | v14 simultaneous point and chord constraints, ranked feature drafts, incremental section queries and shared native scene instructions |
| [Topology-native modeling](project/TOPOLOGY_MODELING.md) | v15 occurrence-scoped face, edge and vertex datums for profile workplanes and both ends of mates. Unresolved names block the edit. |
| [Associative parametric modeling](project/ASSOCIATIVE_MODELING.md) | v16 named geometry drives section dimensions, coaxial cuts, projected face wires and end conditions across features and occurrences. Cycles and stale references block the revision. |
| [Geometric sketches and regions](project/SKETCH_REGIONS.md) | v17 stores independent curves, construction geometry, released variables, geometric constraints and explicit material choices. Unsolved constraints and missing regions block extrusion and replay. |
| [Direct modeling](project/DIRECT_MODELING.md) | v18 stores face operations on the current analytic part and the optional accepted suggestion. Regeneration resolves local names again and blocks missing or ambiguous targets. |
| [Shared regions](EDITABLE_DESIGN.md#reuse-sketch-regions) | v19 reuses a solved local sketch by producer id and cell keys. Each operation owns its placement, extent and material choice. |
| [Edge treatments](EDITABLE_DESIGN.md#finish-selected-edges) | v20 retains a primary edge, additional named edges and one radius or setback. Compatible junctions regenerate after changes to their supports. |
| [Model timeline](EDITABLE_DESIGN.md#model-timeline) | The selected definition and the revision chain supply live editors, previous revisions and redo. |
| [Editable STEP](EDITABLE_DESIGN.md#edit-a-step-solid) | v21 retains Part 21 text and the journal. Imported solids use named analytic faces. |
| [Analytic exchange](NATIVE_SCENE.md#analytic-exchange) | Independent [MoonBit B-Rep kernel](project/BREP_KERNEL.md), persistent topology, revision comparisons, mass properties, STEP solids and SVG projections |
| General curve constraints, closed-chain mate solving and continuous solid collision | outside the current implementation |
| Fabrication authorization | excluded |

## Representation truth

Editable source, presentation, simulation and manufacturing-candidate artifacts
are related siblings with explicit known losses. A rendered or printable output
cannot silently replace engineering geometry. Reference fixtures and native
CAD builds retain distinct evidence classes.

## Pack and adapter contract

`pack.json` is the installable product boundary. Public operations stay semantic
and typed, and no shell, arbitrary Python, expression, or URL execution is part
of the pack API. MoonFlow dispatches operations, MoonClaw reasons when needed,
and the pack's Rabbita application projects its operator state.

## Authority and evidence

The current authority ceiling is digital artifact creation. Every adapter
receipt records backend qualification, input digests, operation, outputs,
validation and concrete unknowns. A manufacturing candidate is analysis data,
not authority to start a printer, machine or robot.

## Verification

```sh
moon check --target all --warn-list +unnecessary_annotation
moon test --target all
npm test
npm run demo
npm run demo:transfer
```

## Release gates and next milestones

- Expand beyond primitive/building procedures without adding arbitrary code
  execution.
- Exercise interrupted native builds and concurrent-writer exclusion.
- Keep manufacturing and physical effects behind separate product-owned
  authority.
