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
