# Surface intersections and solid Booleans

## Decision at 14a3b2a

A parameter edit should leave a solid that the next operation can consume.
The cross drill in [the boundary fixture](../../fixtures/brep.scene.json)
gives a small counterexample. A 20 mm cube drilled through on perpendicular
axes at Ø4/Ø4 or Ø5/Ø5 succeeds. Editing just the side hole to Ø5 leaves a
polygon preview. Exchange and history both stop at the equal-radius guard.
The first version of the kernel stores trims and identity but dispatches
this operation by the history of the two tools.

The comparison with [SolidCraft.mbt](https://github.com/bobzhang/solidcraft.mbt/tree/1b197968d4761364c674c164e6c174843701f52a)
puts surface intersections and topology-driven editing first. Its
[boundary types](https://github.com/bobzhang/solidcraft.mbt/blob/1b197968d4761364c674c164e6c174843701f52a/brep/pkg.generated.mbti)
and [section dispatch](https://github.com/bobzhang/solidcraft.mbt/blob/1b197968d4761364c674c164e6c174843701f52a/boolean/section.mbt)
illustrate the value of surface coordinates, analytical sections and a
numerical route. The comparison is source-level. MoonMold owns its
implementation in MoonBit and uses independent readers for validation.

## Sequence and exit criteria

0. Reproduce the edit. Keep the signed dimensions, units, feature ids and
   placement fixed. Change one diameter. Check review, STEP and history.
1. Provide support coordinates, differential geometry and reusable bounded
   curves. Project each shared edge into both trim domains. Keep fitted
   curves internal to evaluation and out of the authored vocabulary.
2. Intersect finite supports. Find boundary events, clip analytical sections
   and follow transverse branches numerically. Check fit on both surfaces
   independently of render density. Fail unresolved contacts explicitly.
3. Split existing edges, classify material, orient the shared cuts by the
   operation, assemble islands and holes, and stitch. Retain the existing
   layer, plane and special conic paths where applicable. Test union,
   intersection, difference, split and reuse of the resulting body.
4. Propagate producer identity, integrate trimmed boundaries, mesh the same
   shared edges, and write STEP. Compare cold replay, operand permutations,
   rigid transforms and display-quality changes.
5. Exercise the real compiler, independent solid reader and parameter
   variations. Record the measured scope and failures. Run repository checks
   and both demo fixtures before release.

The next consumers are persistent face and edge selection, direct parametric
editing, geometric sketch constraints, edge treatments and STEP import.
Advanced surfacing, assembly analysis, associative drawings and specialist
manufacturing features have separate acceptance criteria. No new operation
schema, external kernel, or manufacturing authority is introduced here.

## Delivered architecture

```mermaid
flowchart TD
  A[Producer-scoped IR operands] --> B{Existing exact reduction?}
  B -->|Yes| C[Layers, planar arrangements or conic formulas]
  B -->|No| D[Bounded face pairs]
  D --> E[Trim roots on both supports]
  E --> F[Lines and conics]
  E --> G[Quadric ruling branches]
  E --> H[Tensor polynomial contours]
  G --> I[Checked cubic spans]
  H --> I
  F --> J[Shared sections and split trims]
  I --> J
  J --> K[Material parity and Boolean selection]
  K --> L[Oriented parameter loops and islands]
  L --> M[Stitched body with producer lineage]
  C --> M
  M --> N[History, moments, mesh and exchange]
  M --> A
```

- **Domains.** [Face charts](../../cad/brep/domain.mbt) evaluate points,
  inverses and oriented normals. A p-curve is evaluated by pulling the
  shared space curve back into the incident chart. Spherical charts use
  stereographic projection. Periodic charts choose their cut from the
  outer boundary. The chart is local to an operation.
- **Intersections.** [Trim events](../../cad/brep/polynomial.mbt) use
  bounded polynomial roots, including stationary points. The
  [pair dispatch](../../cad/brep/sections.mbt) keeps known lines, circles
  and ellipses. [Ruling intersections](../../cad/brep/trace.mbt) isolate
  changes in degree and discriminant, so a closed branch can be found
  without an edge hit. [Tensor contours](../../cad/brep/contour.mbt)
  subdivide rational torus and cubic wall charts until a region is empty
  or a partial derivative has consistent sign. Every supported surface
  family participates in the same face-pair pipeline.
- **Precision.** Adaptive interpolation checks five interior probes per
  accepted span against the branch, with a 2 × 10⁻⁹ mm target. Stitching
  checks each span against both incident supports at 10⁻⁷ mm. These are
  sampled residual checks in floating point. They do not prove a global
  error bound. One connected trace can contain many cubic spans and still
  have a single shared edge. Profile input rejects the generated variant.
- **Selection.** [Spatial arrangements](../../cad/brep/spatial.mbt)
  split both operands, orient sections using the cross product of the
  outward normals, and classify old trims by ray parity. The difference
  reverses the retained tool patches. Signed loops recover islands and
  holes. [Stitching](../../cad/brep/topology.mbt) enforces shared edges,
  opposite uses and a single fan at each vertex.
- **Results.** [Moments](../../cad/brep/measure.mbt) integrate angular
  patches from a common reference meridian or pole. [Meshing](../../cad/brep/face_mesh.mbt)
  works inside trimmed charts and preserves the shared samples. [STEP](../../cad/scene/step.mbt)
  uses a common cubic B-spline edge, with chord-length knots. No display
  vertices participate in intersection solving or measurements.

## Acceptance evidence

[The cross drill](../../fixtures/cross-bore.scene.json) now builds a
single shell with 12 faces, 32 edges and 20 vertices. The compiler test
changes Ø4/Ø4 to Ø4/Ø5, then increases display segments from 12 to 128.
The quality edit executes zero new boundary instructions. The STEP bytes
are identical across densities and cold replay. A third drill and a
separate split through the fitted intersection both consume the result.

The same Ø4/Ø5 input preserved all 64 references on cold replay. The
equal-to-unequal edit changes the branch structure. Its history records 22
preserved, 4 modified, 30 deleted, 32 generated and 3 ambiguous groups.
Ambiguities require an explicit choice. Resizing the side radius from
2.5 to 2.7 mm within the unequal family maps every entity one-to-one.
Reversing the drill order preserves edge locations.

[Kernel cases](../../cad/brep/sections_wbtest.mbt) include union,
intersection, both differences, cavities, breakouts, skew axes and
independent integral checks. For 48 radius, offset and inclination
combinations, a slice normal to the common perpendicular gives a
parallelogram. Integrating its area agrees with the boundary volume within
10⁻⁸ × max(1, reference volume) in mm³. The four additional solid checks
use the spherical lens formula, polar integration over the drill disk,
the cubic profile's mean over a circular opening, and integration of the
remaining annulus for a tapered bore.

### Independent STEP import

Gmsh 4.15.2 with OpenCASCADE read the following volumes before meshing.
It is only a verification tool. Use the [readback commands](BREP_KERNEL.md#independent-checks)
with one volume for the cross drill and four for
[the surface pairs](../../fixtures/surface-pairs.scene.json).

| Solid | MoonMold (mm³) | Reader (mm³) |
| --- | ---: | ---: |
| Unequal cross drill | 7413.261210466 | 7413.242534911 |
| Spherical lens | 124.354709205 | 124.354863115 |
| Drilled torus | 467.679224007 | 467.665557338 |
| Cubic wall and transverse port | 1226.847358159 | 1226.830246889 |
| Tapered bore through sphere | 174.081825622 | 174.081825487 |

The largest absolute difference is 0.01868 mm³ on the cross drill.
The largest relative difference is about 29.2 ppm on the torus. Imported
mass and area depend on the reader's reconstruction and integration of
trims. These differences are measured, not an export accuracy guarantee.
On the four-part file the default coarse Gmsh mesh reported overlapping
facets. Limiting element size to 0.45 mm resolved all four volumes with
no warnings. The cross drill meshed at default settings.

```sh
moon build --target native --release cmd/native_cad
moon run --target native --release cmd/native_cad -- scene fixtures/cross-bore.scene.json .tmp/cross-review
moon run --target native --release cmd/native_cad -- exchange fixtures/cross-bore.scene.json .tmp/cross
moon run --target native --release cmd/native_cad -- exchange fixtures/surface-pairs.scene.json .tmp/pairs
moon run --target native --release cmd/native_cad -- history fixtures/cross-bore.scene.json fixtures/cross-bore.scene.json .tmp/cold.json
gmsh "$PWD/.tmp/pairs/model.step" -3 -clmax 0.45 -o "$PWD/.tmp/pairs/model.msh"
```

### Repository checks

Formatting, interface generation and all-target checking with
`+unnecessary_annotation` passed. The suite passed 94 tests per target
on Wasm, Wasm GC and JS, and 97 on native. All 618 Node tests passed.
Both native demo commands accepted existing results. Running the same
fixtures with fresh output directories produced two applied deliveries.
The desktop and touch geometry browser trial passed with
`MOONMOLD_GEOMETRY_TRIAL=1 node --test tests/parametric-browser.test.mjs`.

## Limits

This kernel targets regular intersections of the current bounded supports.
It can reject singular branches, coincident walls, mixed coplanar overlaps,
apex contacts, small features near the modelling tolerance and unresolved
parameter cuts. An empty result is not an exchange solid. Nonmanifold
results and unresolved fits must not become solid evidence. The existing
review target may instead produce a labelled polygon result and reason.
General NURBS surfaces, free-form blends and rail sweeps remain open.
The topology report only resolves unambiguous references.
[Topology-native modeling](TOPOLOGY_MODELING.md) uses those names for
picking, feature editing, workplanes and mates. Arbitrary direct surface
replacement remains outside this kernel.
