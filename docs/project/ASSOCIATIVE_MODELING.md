# Associative parametric modeling

## Decision at 81eb7c8

A datum answers where a sketch starts. A design also needs to specify
what sets its size, where it stops and which parts should follow a change.
The [comparison](https://github.com/bobzhang/solidcraft.mbt/blob/1b197968d4761364c674c164e6c174843701f52a/PARITY.md)
identifies partial projection and up-to-face extrusion. MoonMold already
has named boundaries, stock constraints and placement dependencies.
Connect those in the section compiler first. General curve constraints,
face surgery, edge blends, STEP ingestion and interference checks remain
separate projects. Retain the independent MoonBit implementation.

## Phases and acceptance criteria

1. **Boundary queries.** Intersect a directed line with the trimmed body,
   account for holes, and project analytic wires in part coordinates.
   Validate with a stepped or hollow body and changed display density.
2. **Feature compiler.** Add typed end conditions for a chosen face, its
   offset, the next boundary and all material. Recompute profiles, coaxial
   cuts and measured dimensions from names. Check cold vs incremental
   results and analytic dimensions after editing the source.
3. **Assembly and persistence.** Resolve dependencies between features,
   stock, occurrences and mates in dependency order. Preserve older designs,
   copy local references, retain external ones, reject cycles and missing
   producers, and prove replay without an AI service.
4. **Editing and review.** Reuse the geometry picker and preview. Explain
   drivers and dependents, let users change or remove a relationship, and
   keep all changes reversible. Test with a pointer and touch.
5. **Evidence.** Exercise actual saved designs, generated application code,
   all MoonBit targets, adapter and browser tests and fresh demo builds.
   Report supported geometry and remaining limits explicitly.

## Implemented design

The [editing guide](../EDITABLE_DESIGN.md#link-a-feature-to-geometry)
covers both saved examples. The unit of intent is a relationship on a
feature. A measured value alone loses the reason for the dimension.
The same typed recipe feeds the interactive preview and offline replay.

```mermaid
flowchart TD
  stock[Stock and earlier sections] --> prefix[Local boundary before this feature]
  peer[Source occurrence and mates] --> relative[Shape in owner coordinates]
  prefix --> resolve[Resolve named geometry]
  relative --> resolve
  links[Section links in the journal] --> resolve
  resolve --> dimensions[Measure and place the sketch]
  dimensions --> profile[Resolve the profile and end condition]
  profile --> scene[Native solid operations and datums]
  scene --> later[Later sections and mates]
  scene --> review[Preview changes]
  review -->|accept| journal[Editable design v16]
  journal -->|reopen| links
  review -->|revise| links
```

### 1. Query the engineering boundary

[`Body::next_boundary`](../../cad/brep/association.mbt) normalizes the
direction, intersects the ray with each supporting surface and checks the
trim domain. It skips the starting point and tangencies. Adjacent pieces
with the same tangent plane agree at a seam. A corner with competing
normals requires an explicit face. `Body::project_face` returns named
curves for the outer wire and every void in sketch coordinates. The
display mesh and canvas sampling density have no role in either query.

### 2. Compile the relationship

[`Links`](../../ui/rabbita-moonmold/browser/workbench_design_parametric/relations.mbt)
is optional on each section. A support pairs the occurrence-scoped
producer name with its expected geometric role. A drive has exactly
one destination, source, measurement, scale and signed allowance.
It computes `measurement × scale + allowance` in mm. Available inputs
are edge length, radius, diameter, absolute parallel-plane separation
and projected U or V of a datum origin. Destinations are extrusion or
rib height, bore diameter, workplane offsets and knot coordinates.
Offsets resolve before point projection. An axis locates the bore at
its intersection with the workplane and must be normal to the plane.
A coordinate cannot simultaneously be free in the sketch solver.

[Lowering](../../ui/rabbita-moonmold/browser/workbench_design_parametric/relation_lowering.mbt)
uses existing native operations. An analytic hole stays a cylinder.
A projected outline keeps producer-derived wall names and subtracts
internal wires. The compiler caches the authored inputs, exact earlier
shape, workplane and referenced peer shapes and placements. A failed
pass leaves the previous complete query results intact.

| End condition | Rule |
| --- | --- |
| Distance | Positive height along the chosen local Z direction. |
| Up to face | Stop at the selected supporting plane shifted by the signed offset along its normal. An inclined plane clips the full extrusion. The end datum follows the plane. |
| Up to next | Cast one directed ray from the centre of the analytic profile bounds. Extend to the plane at its first transverse hit on the earlier local body. |
| Through all | For cuts, project all eight corners of the local body's bounds along sketch Z. Extend the tool by 0.001 mm beyond each end. |

The inspector shows the tool's local Z interval, including through-cut
overtravel. For an inclined stop the interval encloses the clipped
profile. The end datum uses the intersection at the sketch origin.

### 3. Regenerate, copy and reopen

The local dependency order is the section list. An occurrence may also
read a finished peer. The [assembly traversal](../../ui/rabbita-moonmold/browser/workbench_design_parametric/mates.mbt)
visits those peers and incoming mate parents before publishing a result.
It expresses each source in the owner's frame and checks whether the
new placement would change its own locating datum. A missing producer,
wrong role, ambiguous split, duplicate driver or cycle stops the revision.
The user can replace the source or undo the edit.

Any layer carrying links requires `moonmold.editable-design.v16`.
Earlier action shapes retain their edition. The journal stores authored
values and supports. It excludes measured results, compiler caches and
display samples. Copying a part rewrites the local occurrence inside
each support, including a hole's optional axis. External references
continue to point to the original source. There is no new expression
language or adapter execution surface.

### 4. Edit and review

The existing picker and profile editor expose **Relations**, resolved
measurements, named sources and **Used by** for direct consumers of
a producer. A user can replace or detach a source and review the
candidate before applying it. The derived outline has no draggable
vertices. A driven input returns to its stored value when unlinked.
Saving, undo, redo and offline reopening use the shared design history.

### Scope

- Straight, zero-draft extrusions support linked sketches, holes and
  face profiles. Ribs use their sketch and support dimensions and ends.
  The existing native operation and Boolean limits still apply.
- End targets are planes. The next-face rule is a single centre ray,
  so a stepped floor spanning the profile can require separate features.
  The plane may extend past the selected patch. The conservative profile
  bounds must lie on the starting side of an inclined limit.
- Projected planar faces may contain lines, cubic Bézier segments and
  circular arcs on parallel planes. Edge-on faces, oblique projections
  of circles, fitted traces and ambiguous names require a different
  source. Point projection uses a datum origin, including a vertex.
- Cross-part links are directed and occurrence-scoped. Reciprocal
  dependencies and closed-chain assembly solving remain outside this
  model. Changing a source can move a cut clear of its target. Inspect
  the result before accepting. A reviewed digital model supplies no
  fabrication authority.


### 5. Verification

The [shaft](../../fixtures/geometry/shaft.design.json) and
[blind bore](../../fixtures/geometry/blind.design.json) were saved by
the browser trials. The offline adapter opens both, copies the plate,
checks local and external occurrence identities and refuses a v15
downgrade. Moving the shaft changes both copies. Deleting the source
or adding an unknown drive field fails without changing the old result.

[Compiler tests](../../ui/rabbita-moonmold/browser/workbench_design_parametric/relations_wbtest.mbt)
check analytic volume, regenerated positions and end datums. They cover
a 15° stop, a recessed floor, a projected opening with a circular void,
a vertex on a rotated peer, a rib following a case, and a mate attached
to a blind cut on an earlier extrusion. Replacing that extrusion with
a different identity invalidates the old limit even at the same location.
A separate bore check casts a ray from above the plate to the 1 mm floor.

| Check | Result |
| --- | --- |
| Root `moon fmt`, `moon info`, `moon check --target all --warn-list +unnecessary_annotation`, `moon test --target all` and native CAD release build | Passed. 99 tests each on JS, Wasm and Wasm GC, 102 native |
| Nested UI workspace on JS | 226 passed including workspace dependencies. The optional retained, material, brief and reader HTTP bridge checks reported absent fixtures |
| `npm run check:generated`, `npm run ui:build`, `npm test` | 230 matching modules, release build succeeded, 620 adapter tests passed |
| `MOONMOLD_GEOMETRY_TRIAL=1 node --test tests/parametric-browser.test.mjs` | Desktop and Chinese touch passed. Both fixture files matched the downloads byte for byte. Undo and redo restored the original design bytes. Reopening restored the original scene bytes. After changing the shaft to 10 mm the downloaded cut measured 10.2 mm |
| `MOONMOLD_ASSEMBLY_TRIAL=1 node --test --test-concurrency=1 tests/*-browser.test.mjs` | Six passed including local Ollama, assembly, force analysis, dimensions, comparisons and touch |
| `npm run demo`, `npm run demo:transfer` and fresh output directories | Existing deliveries unchanged. New native builds applied the three-object habitat and four-object tower with physical effects disabled |

The parametric browser module grew from 212,987 to 230,173 bytes with
`gzip -n` against 81eb7c8. Boundary queries run synchronously on demand.
An unchanged linked section reuses its previous result. Large assemblies
still incur the cost of resolving the directed dependencies on revision.
