# Exact geometry, from v23 through v29

Baseline is [v22](TOPOLOGY_REPAIR.md), commit 4c9884a. The comparison
uses [SolidCraft.mbt](https://github.com/bobzhang/solidcraft.mbt/blob/1b197968d4761364c674c164e6c174843701f52a/README.md#L99-L118)
as a reference for capabilities and differential testing. Keep an
independent MoonBit implementation.

## Decision

A designer needs to author, edit, verify and exchange the same part.
At baseline all 19 editable designs under fixtures/geometry render.
Only 15 can be exported as STEP. The other four stop in the analytic
compiler. The rib and drafted extrusion lower to rings outside its
four-sided translation case. Blend and Sweep lack boundary lowering.
This has higher priority than increasing the command count.

Compile typed feature inputs into named trimmed supports. Preserve local
producers through rebuilding and placement. Evaluate geometry once per
distinct input. Use boundary properties for engineering quantities.
Rendering, simulation, manufacturing candidates and exchange are derived
consumers. A display approximation cannot create engineering authority.
A failed revision retains the previous usable design. Do not infer a
smooth original from a polygon or a triangle index.

## Delivery phases and release checks

The numbers identify engineering milestones. Advance serialized schema
versions only when the wire contract changes.

1. **v23 · Exact geometry compilation.** Close the gaps for concave
   profiles, ribs, draft, corresponding sections, path sweeps and turns.
   Share station transport and section validation across backends. Check
   all 19 journals through regeneration, boundary, STEP, reimport and
   a second evaluation. Compare volume, area, incidence, live and cold
   builds. Test unsupported and invalid geometry separately.
2. **v24 · Rational curves and surfaces.** Evaluate weighted splines,
   derivatives, curvature and projection. Preserve coordinates through
   knot insertion, subdivision, degree elevation and fitting. Integrate
   NURBS into the boundary, tessellation, measurements and STEP. Test
   a weighted conic, a curved control net, continuity and exchange.
3. **v25 · Surface modeling.** Construct sheets from curves and control
   nets. Provide parameter-space trims, intersections, extensions,
   patches, matching, offsets, sewing and thickening. Test open versus
   closed results and reject crossed or collapsed thickness.
4. **v26 · Freeform Boolean operations.** Intersect trimmed spline and
   analytic supports, including spline pairs. Construct shared edges,
   classify material, stitch and validate union, difference and common
   solids. Check complement volumes, orientation and replay.
5. **v27 · Advanced features.** Build shell, rounds and connected
   junctions on the same geometry. Exercise variable radii and downstream
   edits, with explicit failures when the geometry cannot be verified.
6. **v28 · Continuous motion.** Resolve first contact and minimum gap
   over a joint interval, including collisions strictly between sampled
   poses. Support joint coupling, closed mechanisms, traces and linkage
   to load studies. Preserve unresolved intervals.
7. **v29 · Engineering workflows.** Carry editable sheet-metal bends
   and holes through folding and unfolding, produce frames and cut
   lists, and associate drawing views and dimensions with live models.
   Check geometry and annotations after upstream edits and reopen.

At each stage add independent analytic or external comparisons,
deterministic generated cases and minimal regression inputs. Compare
incremental work with cold compilation. Run the two MoonBit module
checks, browser, adapter and demo gates on changes to shared contracts.
Keep the capability matrix explicit, including remaining unsupported
cases. Preserve local review and never authorize physical effects.

## v23 evidence

The compiler lowers every native shape instruction explicitly. Primitive
support does not guarantee that every composition is regular. A failed
boundary carries a scoped diagnostic through preview and exchange.
The exact cache discards display density only after validation.

| Editable design | New boundary support | Volume in mm³ |
| --- | --- | ---: |
| rib | concave prism with a single wire per cap | 3780 |
| draft | ruled sides between polygon offsets | 11050.46768105 |
| blend | corresponding rings with a fixed diagonal on twisted sides | 29520 |
| rail | parallel transport with a bisecting plane at each bend | 86319.57285763 |

OpenCascade 7.4 read all four files as valid solids. Adaptive volume
integration agreed within 0.000000001 mm³. The journal test in
`adapter/design-studio.test.mjs` rebuilds the whole fixture directory
(19 designs), checks incidence and mass properties after STEP and writes
a second STEP. The station tests compare eight incremental edits with
cold builds, closed-form volumes and independent polygon calculations.
They also exercise a returning rail and a cached turn with invalid density.

The legacy polygon offset of the cubic in draft is part of the existing
construction. Its chord error relative to a smooth offset is outside
the STEP comparison. Keep the journal to edit that cubic. The turn
operation now uses analytic radial supports, so coarse rendering no
longer changes exported volume. Workbench section producers own their
cap and span faces. A polygon side index still depends on the declared
vertex order.
