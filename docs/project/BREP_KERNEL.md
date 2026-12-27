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
