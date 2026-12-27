# From freeform construction to engineering delivery

Start at [b07a503](FREEFORM_TRIMMING.md). A user should be able to create
a grip, hollow it, cut it, change its spine and deliver the revised
assembly without rebuilding the design in another application.
[SolidCraft.mbt](https://github.com/bobzhang/solidcraft.mbt/blob/1b197968d4761364c674c164e6c174843701f52a/README.md#L98-L125)
is a reference for comparison. MoonMold owns its independent MoonBit
implementation. Neither feature names nor passing counts establish parity.

## Execution order

| Release | Phases | Acceptance evidence |
| --- | --- | --- |
| v31 Construction | 1. compatible curves and multi-section interpolation. 2. Gordon networks, guides, G0/G1/G2 matching. 3. spatial spline paths, transport, twist and scale. 4. editable closed lofts and sweeps, workbench and AI. | Grip with changing cross section, guide and spine. Inspect rail and station residuals, derivatives, volume and seam incidence. Change a station, replay and reopen STEP. |
| v32 Thickness | 1. signed normal offset. 2. trim and sew lateral faces. 3. inward and outward shells with selected openings and intersecting offsets. 4. check remaining wall thickness and self-contact. | A 10 × 8 projected ramp rising 7.5 mm has area 100 mm². Normal thickness 2 gives 200 mm³. Preserve the old directional operation at 160 mm³. Repeat on the clipped crown and a curved housing. |
| v33 Composition | 1. general surface contacts, swept walls, folded charts and overlapping trims. 2. variable edge blends and multi-edge transitions. 3. holes, threads, ribs and face replacement, deletion and healing. 4. dependency-aware reorder, suppression and reference repair. | Cut a housing, add ribs, round the new edges, resize and restore. Resolve or explicitly repair every dependent pick. |
| v34 Compiler and validation | 1. expand spatial and constrained sketches, rational curves and linked references. 2. shared IR and local invalidation. 3. configuration tables, variants and batch rebuild. 4. parameter mutations and independent differential checks across accepted and rejected inputs. | Compare cold, warm and reopened bodies by topology, placements, moments, dimensions and provenance. Verify unchanged producers are reused. |
| v35 Exchange | 1. general rational edges and p-curves. 2. periodic seams and imported assembly hierarchy. 3. repair and direct editing. 4. third-party corpus in both directions. | Reopen external AP203/214/242 parts and assemblies. Preserve units, placements and rational geometry. Verify another reader independently. |
| v36 Workshop and motion | 1. connected bends, hems, relief and linked flats. 2. curved members, end trims and joint plates. 3. interacting drives, traces, contact and interference. | Change a cabinet and its frame, unfold, verify clearances throughout travel and compare stock groups and hole positions. |
| v37 Drawings | 1. visibility and hidden lines. 2. associative sections, details and dimensions. 3. BOM, title blocks, tables and vector delivery. | Regenerate a drawing package after a configuration change. Check projected geometry, quantities, dimensions and SVG, DXF and PDF output. |

## Release gates

A capability stays open until it can be created and changed, checked
against independent quantities, replayed and exchanged where applicable.
Use the same typed operations for interactive and AI input. Retain
localized preview, repair and cancellation paths. Keep the model as
authority. Display, simulation and manufacturing candidates remain
derived siblings. Do not silently polygonize or substitute a prior body.
Track numeric limits and unresolved cases beside the evidence. Run the
repository checks and both demos for compiler changes, plus generated
module and browser checks for workbench paths.

## v31 construction record

### Typed inputs and compilation

The native v3 form `["Freeform", construction]` accepts the three
[construction variants](../../cad/brep/freeform_build.mbt). Wrap it in
`Feature` for stable ownership. A section is an ordered, closed array
of rational curves. Its first vertex defines the seam. Align seam
positions and orient profiles counterclockwise looking back along
the direction of travel. The compiler keys the complete construction
by value. A failed solve reports the producer path.

- `Through(parameters, sections, guides)` interpolates entire profiles.
  With unequal edge counts the union of normalized edge indices
  preserves corners. Guides are optional, one per resulting vertex.
  Each must meet every corresponding section at its station.
- `Spine(parameters, sections, curve, x, twist, tolerance)` takes local
  XY sections. An initial transverse X direction sets orientation.
  Successive tangent rotations carry the section without a Frenet
  flip at an inflection. Apply absolute twist in degrees over the
  unit interval. Include all stations and rail knots, refining where
  quarter, half or three-quarter checks miss the target controls by
  more than the supplied tolerance in mm. A constant section is a
  sweep. Different sections produce a centreline loft.
- `NetworkPad(u, sections, v, guides)` uses the full Gordon surface,
  closing a monotone graph to the datum. Open networks are also
  available directly as `@nurbs.network`.

[Curve compatibility and construction](../../cad/nurbs/construction.mbt)
use degree elevation, knot insertion and a tridiagonal solve for
natural C2 interpolation. The Gordon sum adds the two interpolated
families and subtracts the crossing grid once. Check both whole
families between crossings. For a matched boundary, solve clamped
endpoint rows in homogeneous coordinates to match position and up to
two derivatives. This supplies a parametric form of G0/G1/G2.
Retain rational weights when lofting. Preserve lines, quarter arcs
and cubic spans. For other boundary spans, bound the Bernstein
coefficients of the homogeneous difference before admitting a cubic
to the shared trace. A failed fit cannot fall back to a mesh.

### Independent example

[The grip](../../fixtures/kernel/grip.scene.json) has five elliptical
stations, a spatial cubic centreline, 25° twist and a 0.015 mm fitting
target. Edit a station or a path pole in the source. Use the native
`exchange` command followed by `import-step` in a fresh directory.
Native volume was 43270.777903210954 mm³, reopened volume
43270.777903210925 mm³. The independent Open CASCADE check reported
one valid root and 43270.77790321104 mm³. The maximum sampled trim
residual was 1.081e-11 mm. This tests edge incidence on the generated
surface. It does not bound the entire sweep against an ideal pipe.

### Scope left open

The Gordon blend requires polynomial inputs with compatible crossing
parameters. Generated caps must be planar. A folded or self-intersecting
spine needs a separate global check. Sampled sweep refinement does
not certify such a check. The workbench exposes scaled sections and
spline sweeps. Independently sketched section families, explicit
guides, seam continuity and networks remain native controls until
they have dedicated editing and repair interactions.

### Replay evidence

Desktop Chrome exercised a live local proposal changing 15° to 20°.
The saved action retained 20° and the new scale. The manual
[spine](../../fixtures/geometry/spine.design.json) records the 15°
case. [Stations](../../fixtures/geometry/stations.design.json) also
ran on touch. The journal suite reopens both offline and exchanges
their compiled bodies through STEP.
