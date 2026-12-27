# Topology-native modeling

The editable design owns intent. A body owns exact trims and persistent names.
Display samples only help a person point. A regenerated model must explain
what a selection now means before any dependent operation runs.

## Delivery sequence

1. Expose the scene compiler's exact, local body query in MoonBit. Derive
   named support frames and measurements from trims. Keep a disposable
   mapping between a display and its boundary for picking. Check orientation,
   resizing, holes, curved faces and tessellation independence.
2. Use one typed reference contract in section workplanes and assembly
   datums. Resolve a section against its prefix and a mate against its
   regenerated occurrence. Version persisted actions, preserve old journals
   and fail closed on lost identity. Exercise repeated builds and replay.
3. Give modelers and reviewers the same selection view. Show the actual
   entity, dimensions, frame origin and producer before binding. Support
   pointer, touch, keyboard, cancellation and explicit replacement. Reuse
   preview, revision, acceptance and undo.
4. Exercise real creation and reopening, verify generated modules and both
   demo fixtures, and record limits and regressions here. Keep the kernel
   independent of third-party CAD source, mesh exports and fabrication gates.

## Decision at a654ecd

A modeler who points at the end of a boss knows where to make the next
change. Requiring them to find the owner in a history tree or reconstruct
its location from stock dimensions discards that information. The
[previous comparison](SURFACE_BOOLEAN.md) led to a working kernel with
persistent names, but the workbench could only infer stock planes or use
authored sketch datums. The missing dependency was from the next operation
back to the surviving boundary.

The first priority is preserving intent after regeneration. The second is
making that choice inspectable and reversible. A larger command vocabulary
cannot repair an unstable reference. This implementation uses one MoonBit
kernel in the native and browser compilers. SolidCraft remains a comparison
point. There is no external geometry service or sibling source dependency.

## Data flow

```mermaid
flowchart TD
  A[Stock and earlier features] --> B[Scene program and exact local body]
  B --> C[Occurrence catalog and trims]
  B --> D[Temporary face ranges and edge paths]
  D --> E[Pointer or keyboard selection]
  C --> E
  E --> F[Measure and inspect source]
  F -->|Edit producer| A
  F -->|Confirm support| G[Editable design v15]
  G --> H[Resolve name and role on rebuild]
  C --> H
  H -->|Unique| I[Local frame for section or mate]
  H -->|Lost or ambiguous| J[Stop and reselect]
  J --> E
  I --> K[Existing preview and acceptance]
  K -->|Revision or undo| A
  K --> L[Derived scene and independent review outputs]
```

### Phase 1 · Kernel and display

[The shape query](../../cad/scene/boundary.mbt) decodes the same form and
runs the same exact instruction program used in scene compilation.
[Display paths](../../cad/brep/triangulate.mbt) and triangle ranges
belong to one tessellation. A viewport hit is first transformed back into
part coordinates. Its corners and the lifted centre can suggest a single
trimmed face. It cannot commit a support.

[Datum construction](../../cad/brep/datum.mbt) uses the following
conventions in local millimetres. A frame may lie in a void.

| Selection | Origin and direction | Inspection |
| --- | --- | --- |
| Plane | Midpoints of trim extents in plane coordinates, outward normal | Trimmed area including the effect of holes |
| Cylinder or cone | Generating axis at mid axial extent | Patch area, cylinder radius when applicable |
| Sphere or torus | Generating centre and axis | Area and sphere or tube radius |
| Extruded curved wall | Generating curve at parameter 0.5 and mid height, tangent plane | Area |
| Arc or ellipse | Centre and oriented axis | Length and circular radius when defined |
| Other edge | Parameter 0.5 and tangent oriented by the first named producer's use | Integrated length |
| Vertex | Exact point and local part axes | Coordinates |

Areas and lengths use kernel integration. The inspector rounds values
to three decimals. Display density affects neither the stored reference
nor the reported measurements. For normal-based frames local X is
projected onto the plane, using local Y near parallelism. A change that
crosses this axis convention can change clocking. Check the preview.

### Phase 2 · Regeneration and persistence

[Support keys](../../ui/rabbita-moonmold/browser/workbench_design_parametric/supports.mbt)
reserve `topo:` in the existing datum slots. The canonical JSON payload
holds the reference (occurrence, kind, ordered producer sets and seams)
and the geometric role. Existing operation shapes stay exact. A journal
using these slots requires v15 even for a single mate endpoint. A document
that uses only earlier actions retains its edition. Copying an occurrence
retargets its internal support names. The source remains independently
editable.

The section compiler reads the body immediately before each dependent
layer. It reuses a resolved frame only for the same occurrence, key and
input shape. A failed rebuild leaves the last complete cache intact.
Mates first apply size drivers, then resolve both local frames and compose
placement once. A changed role, ambiguous split, missing producer, merge
or wrong occurrence fails legacy resolution. [New picks in v22](TOPOLOGY_REPAIR.md)
can identify a unique trimmed descendant. There is no nearest-face recovery.

### Phase 3 · Interaction

[Pick geometry](../EDITABLE_DESIGN.md#pick-geometry) works on the selected
part, in the workplane inspector and beside each mate endpoint. The part
picker can open the named stock, feature or profile that produced the
selection. It lists multiple owners separately. The existing section
editor starts a union with 0.01 mm overlap, editable before submission.
A picker opened inside that editor replaces only the support. A failed
display can still expose the exact entity list.

### Phase 4 · Acceptance and scope

The [saved fixture](../../fixtures/geometry/topology.design.json) came
from a browser session. Its 100 × 60 × 5 mm plate has a 10 × 8 mm boss.
The initial workplane is at (50, 30, 5). The feature starts at Z = 4.99.
Changing width to 120 moves it to X = 60. Reopening after undo and redo
produces the same native scene. Opening the boss through its top face and
changing the height from 8 to 12 preserves the original support.

The scope is editable analytic parts and resolved references. A mesh
import, unsupported sweep or ambiguous fragment cannot supply a persistent
datum. An upstream edit that destroys a mate support may require releasing
or changing the mate before trying again. General face replacement,
arbitrary edge fillets, closed-chain solving and new AI commands remain
outside this change. Simulation, presentation and manufacturing candidates
retain their existing evidence and authority boundaries.

## Verification record

| Check | Result |
| --- | --- |
| Root `moon fmt`, `moon info`, `moon check --target all --warn-list +unnecessary_annotation`, `moon test --target all` | Passed. 97 tests each on Wasm, Wasm GC and JS and 100 on native |
| Nested UI workspace on JS | 216 tests including workspace dependencies. The optional retained host, material host, brief host and reader HTTP bridges reported absent fixtures |
| `npm run check:generated` and `npm run ui:build` | 230 modules matched and the release build succeeded |
| `npm test` | 619 passed |
| `MOONMOLD_GEOMETRY_TRIAL=1 node --test tests/parametric-browser.test.mjs` | Desktop and Chinese touch checks passed. The fixture and replayed scene each matched their corresponding download byte for byte. The stand accepted a cylinder axis as its parent mate datum |
| `MOONMOLD_ASSEMBLY_TRIAL=1 node --test --test-concurrency=1 tests/*-browser.test.mjs` | Six passed, including local Ollama, assembly, force analysis, parametric editing, design comparisons and touch |
| `npm run demo` and `npm run demo:transfer` | Existing deliveries unchanged. Fresh destination builds applied the three-object habitat and four-object tower |

The parametric browser module grew by approximately 62 kB compressed
with gzip compared with a654ecd. Geometry is evaluated on demand for
the picker and for named dependencies. Legacy operations have no new
boundary query. Large bodies still run synchronously in the picker.
