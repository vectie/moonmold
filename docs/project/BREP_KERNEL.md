# General boundary representation kernel

## Why this precedes more feature commands

A design edit has to preserve its meaning, resolve the same references, and
produce geometry that another engineering tool can check. At 782902c a
120 × 60 × 5 mm plate with a 6 mm bore reports 35865 mm³ with 12 display
segments and 35858.68509794 mm³ with 128. Both STEP files are identical
and give 35858.62833059 mm³. An arched profile passes mesh checks but the
analytic target rejects it. Curves have already become samples at that point.
The old exchange body holds a rim, height and list of drill positions. It
cannot express the general output of cutting two solids.

The [SolidCraft port comparison](https://github.com/bobzhang/solidcraft.mbt/tree/1b197968d4761364c674c164e6c174843701f52a)
motivates separating [topology and history](https://github.com/bobzhang/solidcraft.mbt/blob/1b197968d4761364c674c164e6c174843701f52a/brep/pkg.generated.mbti),
[references](https://github.com/bobzhang/solidcraft.mbt/blob/1b197968d4761364c674c164e6c174843701f52a/build/pkg.generated.mbti)
and [geometry checks](https://github.com/bobzhang/solidcraft.mbt/blob/1b197968d4761364c674c164e6c174843701f52a/README.md).
Its modelling coverage also includes a wider set of face edits, curve
constraints, STEP import, joints, drawings and specialist features. Our first
dependency is a solid that all those consumers can trust. Retain the editable
journal, explicit review and the shared compiler for manual and AI proposals.

## Implementation and acceptance sequence

0. **Conformance.** Record dimensional references and real edit sequences.
   Check shape and placement independently of display density. Use external
   STEP readback alongside in-process tests.
1. **Geometry IR.** Keep authored curves, producer ids, ordered Boolean
   operands and rigid frames through lowering. Separate visual quality
   from geometry identity. Preserve the exact allowlist of operations.
2. **Topology.** Build a common model of vertices, parameterized shared
   edges, oriented uses, wires, trimmed faces, connected shells and solids.
   Check incidence, loop closure, orientation and geometric consistency.
   Exercise malformed bodies and cavities.
3. **Persistent references.** Carry source identity through transformations,
   intersections and regeneration. Resolve by occurrence and producer.
   Report modified, generated, split, merged and deleted entities. Block
   ambiguous references. Verify edits, insertions, reordering, cold replay
   and common subexpression reuse.
4. **Solid operations.** Evaluate union, difference, intersection and split
   on the boundary. Test planar cuts, cylinders, blind and intersecting
   bores, curved profiles, disjoint components and coincident boundaries.
   Reuse shared intersections as edges. Report unsupported degeneracies.
5. **Derived representations.** Measure the boundary, derive display meshes
   and drawings, and serialize trimmed surfaces to STEP. Compare independent
   mass properties and topology. Keep presentation-only objects out of
   engineering exchange. Never advertise a sampled substitute as exact.
6. **Product integration.** Exercise the complete journal → scene → compiler
   → review → export loop. Check incremental products against cold ones.
   Re-run MoonBit, adapter, browser, generated-code and fixture checks.
   Record limitations and reproducible evidence.

The kernel delivers geometry, references and evidence. Follow-on product
work can use them for face editing, more general sketch constraints, STEP
import, assembly clearance and study bindings. Sheet metal and CAM are
separate domains. An export carries no physical authority.

## Implementation

The kernel is an independent MoonBit implementation. SolidCraft is a design
reference. It supplies no source, package, binary or runtime service. The
only geometry dependency of [cad/brep](../../cad/brep/moon.pkg) is MoonMold's
own vector, frame and mesh package.

```mermaid
flowchart TD
  A[Reviewed journal or manual edit] --> B[Constrained sketch and feature ids]
  B --> C[Scene v3 with curves, names and placements]
  C --> D[Validated typed SSA and live occurrence roots]
  D --> E[Geometry values independent of display density]
  E --> F[Profile and surface intersections]
  F --> G[Oriented trims, shared topology and solid groups]
  G --> H[Mass properties and world bounds]
  G --> I[STEP, SVG and boundary tables]
  G --> J[Sample shared edges and mesh each face]
  D -->|Unavailable analytic path| K[Explicit polygon evaluation and reason]
  J --> L[Preview, mesh checks and user review]
  K --> L
  L -->|Apply or revise| A
  G --> M[Occurrence catalog]
  N[Previous scene replay] --> M
  M --> O[Resolved references or explicit rebind]
```

| Phase | Implementation and observable result |
| --- | --- |
| 0 | [Seven-part fixture](../../fixtures/brep.scene.json), [kernel tests](../../cad/brep/kernel_wbtest.mbt), browser profile and driven plate. Reproduce both precision failures above before judging new commands. |
| 1 | [Lowering](../../cad/scene/program.mbt) validates producer scopes and builds a typed value graph. [Shape evaluation](../../cad/scene/boundary.mbt) remaps live operands and interns values independently of segment counts. The browser emits named section edges, individual pattern tools and shell cutters. |
| 2 | [Stitching](../../cad/brep/topology.mbt) interns vertices within 10⁻⁷ mm, checks edge geometry and opposite uses, follows one fan at every vertex and finds connected shells. Signed boundary integrals separate external shells from voids. |
| 3 | [Catalog and history](../../cad/brep/identity.mbt) use occurrence, kind and sets of incident source names. [Cold comparison](../../cad/scene/history.mbt) uses independent compilation for each revision. Shape slots and SSA numbers stay local. |
| 4 | [Profile overlays](../../cad/brep/arrangement.mbt), [event layers](../../cad/brep/region.mbt), [planar intersections](../../cad/brep/planes.mbt), [oblique cuts](../../cad/brep/bore.mbt), [crossing cylinders](../../cad/brep/crossing.mbt) and [revolutions](../../cad/brep/revolution.mbt) produce oriented patches. Split returns difference and common. |
| 5 | [Moments](../../cad/brep/measure.mbt) integrate the boundary in mm using closed-form planar triangles and numerical quadrature on curved supports. The centroidal inertia order is xx, yy, zz, xy, xz, yz. [Meshing](../../cad/brep/triangulate.mbt) shares samples across incident faces. [STEP](../../cad/scene/step.mbt) shares edge entities and encodes cavities. |
| 6 | [Scene and exchange guide](../NATIVE_SCENE.md#analytic-exchange) describes review, export and history. The CLI consumes scenes downloaded from reviewed manual and AI designs. |

### Identity contract

A face keeps its generating support names. An edge uses its incident faces
and a vertex uses the faces in its link. Periodic seams also carry an
orientation relative to their named support. Cross-drilled faces retain
the intersecting producers, axial interval and half. An unchanged ring
continues across a depth event on another ring, so adding a blind pocket
does not split the exterior faces.

Source paths are opaque. Persist the entire reference, including occurrence
and seam signatures. For a pattern, the instance number
belongs to the pattern's local order. Each feature has its own independent
id. Use a new producer id for replacement geometry.

History groups connected matches between the old and new catalogs. It
reports preservation, modification, generation, deletion, split, merge and
ambiguity. A split retains all candidates. A merged group does not silently
inherit a selection. `Catalog::resolve` requires one exact match. Anonymous
secondary operands and multiple seam or split candidates need an explicit
choice. Reusing a common subexpression never transfers an occurrence binding.
Revisions can be compared from two source files without loading a session.

### Initial intersection families at 14a3b2a

The [surface Boolean kernel](SURFACE_BOOLEAN.md) extends this initial
scope to general face-pair processing. The following describes the
original fast paths and the limitations that motivated that work.

- Parallel prismatic layers support line, circular and cubic profile edges,
  blind and through cuts, pockets, cavities, multiple islands, overlapping
  cutters and coincident spans. Curved intersections use finite-precision
  root solving. Tolerances do not depend on display density.
- For polyhedra in arbitrary rigid frames, intersect the support planes,
  split traces, classify material on both sides and stitch surviving wires.
  A stock whose planes are parallel or perpendicular to the tool axis can
  be sliced along that axis. This keeps a side port on a hollow case analytic.
- Cylinders can enter and exit convex planar stock on full elliptical
  sections. Equal-radius cylinders with intersecting axes away from the
  ends support common and union. Two perpendicular circular through holes
  can share the same intersection arcs. Subtracting one such cylinder from
  the other leaves components touching at the poles and fails the vertex
  fan check.
- Supported revolutions use line and circular meridians, including partial
  turns, poles and periodic seams. Spheres, ring tori and cones are surface
  supports. Arbitrary surface pairs, skew or unequal-radius crossing bores,
  clipped oblique sections spanning a stock edge, general NURBS, freeform
  blends, fillets and rail sweeps have no general intersection solver here.
  The checks establish the implemented incidence and support invariants.
  They do not certify arbitrary user-supplied surfaces against self-contact.

The polygon target remains available for sampled operations and reports
the unavailable boundary. A failure meshing an evaluated boundary fails
review. Engineering exchange requires every included occurrence to produce
an analytic body. The study and manufacturing gates are unchanged.

## Independent checks

For the bored 120 × 60 × 5 plate, both 12 and 128 segments gave
35858.62833058841 mm³ and 16237.699111843074 mm². Their mesh volumes remain
35865 and 35858.68509794 mm³. The two STEP files were byte-identical.
The browser arch and the external solid reader both gave 25081.363279204 mm³
to nine decimal places. Raising the arch changed 46 entities and preserved
11, with one matching reference per entity in each revision.

Export the fixture to a fresh directory. Gmsh 4.15.2 with OpenCASCADE was
used only for verification. These commands query the imported solids before
meshing. Use absolute paths when invoking Gmsh on macOS.

```sh
moon run --target native --release cmd/native_cad -- exchange fixtures/brep.scene.json .tmp/brep-test
cd .tmp/brep-test
gmsh "$PWD/model.step" -nopopup -parse_and_exit -string 'SetFactory("OpenCASCADE"); v()=ShapeFromFile("'"$PWD"'/model.step");
For i In {1:7}
  c()=CenterOfMass Volume{i};
  s() = Boundary { Volume{i}; };
  area=0;
  For j In {0:#s()-1}
    area+=Mass Surface{Abs(s(j))};
  EndFor
  Printf("solid %g %.14g %.14g %.14g %.14g %.14g", i, Mass Volume{i}, area, c(0), c(1), c(2));
EndFor'
gmsh "$PWD/model.step" -3 -o "$PWD/model.msh"
```

| Occurrence | Boundary volume (mm³) | Independent solid volume (mm³) |
| --- | ---: | ---: |
| Oblique drill | 12683.916840689 | 12683.916840689 |
| Sphere | 268.082573106 | 268.082573106 |
| Torus | 552.697846461 | 552.697846461 |
| Enclosed cavity | 924.601776314 | 924.601776314 |
| Cubic extrusion | 514 | 514 |
| Oblique slot | 12652.198331087 | 12652.198331087 |
| Cross-drilled block | 7540.011842092 | 7540.011807659 |

The last case has the largest absolute discrepancy, 0.00003444 mm³. The
independent closed form is 8000 − 160π + 128/3 mm³. All seven volumes meshed
in one file. A second export produced byte-identical exchange files.
The largest area difference was below 0.000052 mm² and each centroid
coordinate agreed within 0.00000001 mm.

### Reference checks

Comparing the seven-part fixture to a second cold evaluation preserved
all 248 face, edge and vertex references. In the six-occurrence browser
assembly, widening the case preserved 70 and modified 159. Every entity
mapped one-to-one in that revision. The initial implementation grouped 44
sets of entities as ambiguous on the same edit. Periodic seam orientation
and continuous outside walls removed those artificial ties.

[Identity tests](../../cad/brep/identity_wbtest.mbt) also cut a slot that
really splits a face. They require a rebind and retain both descendants.
Reversing the two through drills verifies that corresponding vertices
and edge midpoints occupy the same positions. A separate compiler test
changes the placement order, inserts a cutter, edits its neighbour and
checks that deleting the old feature is distinguishable from a resize.

### Reproduce the integration checks

Run the [repository checks](../../AGENTS.md) and both native demos into
fresh output directories. For browser prerequisites see the
[geometry trial](GENERAL_GEOMETRY_PLAN.md). Build the CLI before starting
the timed UI flows.

```sh
moon build --target native --release cmd/native_cad
(cd ui/rabbita-moonmold && moon info --target js && moon check --target js --warn-list +unnecessary_annotation && moon test --target js)
npm run check:generated
npm run ui:build
MOONMOLD_ASSEMBLY_TRIAL=1 node --test --test-concurrency=1 tests/*-browser.test.mjs
MOONMOLD_GEOMETRY_TRIAL=1 node --test tests/parametric-browser.test.mjs
```

The assembly trial prints its output directory. Use its `assembly.scene.json`
and `assembly-wide.scene.json` as the two inputs to
[history](../NATIVE_SCENE.md#persistent-references). Compare each returned
index against the matching occurrence and kind in the two exchange exports.

The kernel run passed 79 tests each on Wasm, Wasm GC and JS, and 82 on
native. All 618 Node tests passed. The browser package reported 116
passing tests. Four optional bridge checks lacked their fixtures
(retained state, materials, HTTP reader and brief). Generation verified 230
modules. Both native demos built fresh deliveries. Six Chrome suites and
the separate desktop and touch geometry trial passed. The final diagnostic
test checks that a sampled rail sweep produces a polygon review with the
same operation path as the rejected engineering export. It emits no STEP.
