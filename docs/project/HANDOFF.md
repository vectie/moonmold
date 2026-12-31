# Working notes

## Native runtime

- [v100](V100.md) addresses the two v89 cases below. Old journals can have identical geometry under several rules. Activate a row explicitly before treating its rules as live. When updating or duplicating a structural row, copy its declared inputs only. Capturing all fixed parameters added Diameter and Minimum to a Pilot row that shared only Pitch, breaking the next family preview. The desktop action and SaveInputs now share the row update.

- Cropping a network can remap an interior knot one floating-point step away from the requested split. Dividing at 0.5 after a 0.1–0.9 crop produced a sliver and a singular evaluation. Reuse an interior knot within 1e-14 in normalized parameter space. Keep checking both regenerated supports and their common boundary.

- A layout verification describes a particular set of solved poses. A later edit invalidates its result, even when it reused every compiled definition. Read the final passed field as true, false or null. The older domain observations encode an optional rejection as a one-element array or null. Check the actual serialized reports with the installed CLI.

- v89 at `30ba5e4`, configuration scope. Apply [the two sizes](../../fixtures/studio/rails.configuration.json) to the mounting rails. From Pilot, `Set("Pitch",24)` keeps the suppressed row (one brass bore per rail). `ConfigureInputs("Pilot",[("Pitch",24)])` reapplies EnableAt (four). Both deliveries match two STEP bodies. Family output still selects the saved 16 mm Pilot. The domain probe uses Set, so even its explicit sample at 28 mm passes while the configured override rejects a tangent bore. Distinguish current state, temporary overrides and saved rows when interpreting a range.

- v89, assembly function. Start from [the 4 mm edge checks](../../fixtures/studio/rails.margin.json). Use separate layout sessions to Shift module-2.rear by (0,−40,18) and (0.5,−40,18) mm. Both full deliveries have no intent review items. Run envelope from (16,12,−1) to (16,12,25) with radius 3.8. The first has 0.2 mm radial clearance. The second interferes with the rear body. CompleteBores, EndMargin and Gap impose no shared pin axis. Keep the explicit envelope observation distinct from a persisted functional requirement.

- Automatically generated drawing labels must use the characters supported by the existing PDF writer. Parentheses around the hole table unit caused the whole issue to fall back to SVG only. Check the actual PDF, DXF and SVG for both [rail configurations](../../fixtures/studio/rails.configuration.json). Preserve user labels and the explicit format list.

- [v89](V89.md) solves a run of distinct Set edits together. A repeated input or any structural operation starts a new step. The same grouping must run before both desktop preview and CLI planning. Keep the [near-edge example](../../fixtures/studio/rails.near.json) as a regression for the three v78 observations below. Its measured web is 19.99 mm. The 13.99 mm value is the surplus above the 6 mm requirement.

- The large layout keeps rest frames in the journal and solved frames in the index. Never bake an already posed window back into a mated parent. Compare placed coordinates with geometry tolerance. Equivalent transforms in the indexed and full paths produced Z = 25 and 25.000000000000004 mm. Preserve exact equality for names and topology.

- Keep the 128-object native scene limit at the page boundary. A layout review only examines requested pairs or overlap candidates. Regenerate derived pages after a shared definition or mate changes. A journal saved by layout still needs the applicable engineering checks.

- v78 rail review at `57aec88`. Apply [the four-bore checks](../../fixtures/studio/rails.require.json) to the mounting rails and set Pitch to 27.99 mm. Both occurrences pass, both STEP bodies match and the web margin is 13.99 mm. The last bore has just 104 − (16 + 3 × 27.99) − 4 = 0.03 mm of end material. Increasing Diameter to 8.08 mm breaks out. Neither complete bores nor the web limit specifies an end margin.

- From that 27.99 mm state, previewing Diameter 10 then Pitch 24 fails on the first edit and produces no report. Reversing those edits succeeds. The revision protocol rebuilds every intermediate state. One undo entry does not imply simultaneous parameter assignment.

- In [the configuration example](../../fixtures/studio/rails.configuration.json), Mounting has four bores per rail and Pilot has one. Both automatic sheets dimension only the 104 × 24 × 6 mm envelope. A conflict-free link report checks existing marks and cannot establish that all distinguishing dimensions were supplied.

- [v68–v78](V78.md) keep copy identity outside the copied STEP entity table. A local face named `step/1` may occur in every tool. Resolve references in the occurrence before lowering a Finish to part-local keys, including the second and subsequent openings. A structural size must provide the same settings columns as its siblings or the previously selected row can leak into the next preview.

- In a sheet division, the Boolean in `Keep` selects the **second** operand when true. Passing it for a key taken from the first operand rejects a valid choice as stale. Preserve the recipe until thickening. Building just the underlying net would discard the trim.

- For a window merge use the exact original window scene and pick the changed instance names explicitly. Undo the occurrence pose before storing the independent shape or the parent will place it twice. Preserve the original stock on STEP refold and review the inferred bend hand and K.

- [V67 mounting rails](../../fixtures/studio/mounting-rails.mold.json) constrain web and assembly gap. Change only the fixed Pitch input from 24 mm. The fourth Ø8 centre is at X = 16 + 3 × Pitch on 104 mm stock. At 28 mm the cut fails at tangency. At 29 mm it breaks out and at 32 mm it misses the stock. Both latter deliveries passed STEP readback with no intent review items in v67. At 32 mm impact reported ambiguous faces and the web margin rose from 10 to 18 mm. From v68, review the individual effects and use [complete bore requirements](../../fixtures/studio/rails.require.json) when four are required per occurrence.

- [Reference replay](V59.md) must resolve parameter bindings before excluding mates and instances from a definition-only build. The vise used to lose Opening at the two reference cursors even though the whole assembly rebuilt. Inspect every lineage row. A diagnostic report may contain failures even when writing it succeeded. The same ordering applies to upstream extents.

- [Travel evidence](V60.md) uses distance from the start internally. For a decreasing drive, subtract that distance to get the input. Encode an absent contact as JSON null. MoonBit's derived option encoding otherwise wraps a present number in an array, which prevents report consumers from reading it as a number.

- [Sheet poles](V63.md) are indexed in the evaluated net. Even two straight paths can produce a 4 × 4 net. Do not assume that a four-point edit translates the whole patch. Check the signed wall against both bounds of a thickened sheet.

- [Nested placement](V64.md) keeps an internal occurrence key through reparenting. STEP needs the entire slot path. Compose parent frames before solving and convert world poses back to parent space for export. Build all links before serializing module slots or a child can disappear from a parent already written.

- [Tolerance frames](V65.md) preserve the entered numeric precision. The three-decimal viewport formatter can turn a positive zone into zero. Keep the sub-micron regression in the drawing suite.

- [V56 vise](V56.md) exercises Opening at fixed margins and jaw sizes. In a copy of the saved family, change only V44 Margin from 6 to 10. The left hole moves but bolt1 stays at X = 6. Binding InstanceOffset("bolt1", 0) to Margin eliminated that interference in the experiment. Independently try V52 BearingWidth = 14 or V68 Jaw = 16. Both caused bearing/slide interference at full opening. All three STEP comparisons matched 11 parts and the family marked travel for review. Exchange fidelity and assembly fit answer different questions.

- To reproduce a missed interval, add a fixed 2 mm cube with minimum corner (183, 14, 25) to V44 and a handle/cube clearance check. Compare slider Drive(0) with Drive(-2). The measured gap changes from 13.341 mm to 8 mm³ of overlap. Both family traces report zero sampled overlaps because they start at the upper stop and first advance 8.8 mm. Preserve the samples-only distinction. The interval checks in cad/scene/motion.mbt require a valid speed bound before reuse with coupled joints.

- [Vise](V56.md) uses the rest assembly to place shared jaws, then solves the spindle and handle. Bind both the mate gap and slider stop. A full-turn-only sampling sequence can hide handle rotation. Check intermediate angles. A lower limit greater than the upper one must reject the edit before replacing the journal.

- [Stock](V55.md) lowering depends on the step offset and on the referenced path for a path member. A change to either can move geometry without changing the stock sizes. Keep stock quantity in sync with shared occurrences.

- [Components](V53.md) supplies diameters to both end fields of Cylinder. A radius in either position changes the physical envelope. Keep the measured fastener diameter assertion and compare the shared STEP tree after poses are applied.

- [Project parameters](V47.md) link to a feature by occurrence, producer, operation and slot. The editor must show the proposed value alongside the geometry, including before acceptance. In this Moon toolchain pass a test filename as a positional path. The `-f` option filters test names and can succeed with zero tests.

- [Incremental lowering](V48.md) needs the referenced part at the feature's cursor. Looking only at the profile misses changes to its support and projected geometry. Keep the clean-build comparison.

- [STEP transfer](V46.md) scales spatial lengths, angular coordinates and parameter curves separately. Generic STEP writers may rename every occurrence even with intact geometry. Preserve the strict discrepancy before explicit identifier recovery. Keep the 900 x 600 layout test so that Delivery cannot cover Sketch.

- [Stock](V45.md) compares the neutral development with the formed middle radius. An open hem is a half turn. A preview of the flat scene must never be committed as a replacement body.

- [Drawings](V44.md) keeps visibility caches scoped to one board session. Resolve anchors and check all sheets before creating the issue. Preserve Unicode in SVG and disclose the portable label subset.

- [Inspection](V43.md) must key reuse on every contributing root. A wall sample and a clear ray describe one location, and missing probe results remain unresolved.

- [Assembly](V42.md) resolves mate frames on the rest geometry before applying solved poses. Keep pose transforms out of the next solve. Sampled travel does not certify a continuous path.

- [Solid features](V41.md) use SDL3 text symbols. A 12 mm through depth can evaluate to 12.000000000000002. Snap the near-integer thread span count within 1e-12 before rounding up. Keep the measured depth. An extra Hermite segment changed volume after translating a hole.

- [Sketches](V40.md) can precede all solids. Disable geometry export until a real body exists. A projected vertex stays fixed to its source. Keep exact conic spans separate from the legacy cubic oval.

- [Project files](V39.md) carry the journal. Keep the feature label
  independent from the reference key. Rebind from the earlier cursor
  when the final body hides the required support. Only checkpoint an
  accepted revision, including after undo or redo.

- [Studio](V38.md) and the form workbench are separate native hosts.
  Build the Apple silicon window with the package script's `--studio`
  switch. Check the relocated SDL install name and both signatures
  from the unzipped copy. The three existing programs remain usable
  without the desktop library.
- Never persist raster indices. Capture the selected occurrence and
  resolve its exact topology before applying a change. A new failed
  preview must clear the previous draft. The mounting plate needs
  through drilling. A finite cylinder ending at Z = 14 leaves a blind
  hole after changing the plate thickness from 12 to 15 mm.
- The macOS window receives coordinates in logical points. Use the
  actual canvas offset before unprojecting, and keep the target under
  the pointer on wheel zoom. Check the minimum 900 × 600 window in
  both languages. Latin labels use Helvetica Neue for ² and ³.

- Run the [flat and grazing checks](V37.md#flat-points-and-grazing-sections)
  when changing plane cuts. One isolated point can lie on a
  one-sided face. It has no stroke or area. A narrow strip between
  two curves still needs both wall crossings. Keep the event order
  from the plane pair to avoid reordering unrelated sheets.
- Keep the power-basis input in `verify_branch_factors.mbtx --high-orders`.
  Evaluating the Bernstein product in the kernel and in a test fixture
  can hide the same rounding error. On the ninth-order wall, the
  independently built simple root missed the roof endpoint by
  4.5 × 10⁻⁷ mm. Check the entire factored row before using the root
  sum. Do not enlarge the stitching tolerance. Test near misses both
  on explicit graphs and on the multiplied height net. The latter
  loses information as the stationary roots approach each other.

- Check [one shared crest](V37.md#one-stroke-along-a-shared-crest)
  after editing fold clipping or ray classification. A visible
  physical rim already owns its coincident interval. A seam on
  the same support has no stroke. Preserve the contour on one
  incident face and use the same source root for both ray tests.
  Otherwise one face can hide the other at their shared tangent.
  Run `scripts/verify_rim_contact.mbtx` with the CAD executable
  and a fresh directory. Compare the front views of both the
  assembly and the part before and after STEP.

- On a returning spline a closest point selects at most one of
  several valid addresses. Split at actual extrema before matching.
  On a steep shared outline the reverse problem occurs. A control
  polygon can turn even when the coordinate increases everywhere.
  Preserve the order check for surface pullback. In the profile
  comparison use the monotone image spans and verify the full
  substitution in a well-conditioned direction. Rerun the
  [screen move](V37.md#move-a-screen-in-front-of-two-roofs)
  with `scripts/verify_high_profiles.mbtx` as well as the
  [shared rim verifier](../../scripts/verify_trim_overlap.mbtx).

- Keep drawing-plan v8 when changing view policies, editing older
  controls in a mixed plan or applying a revised scene. V7 must
  reject axis controls. A second patch on the same cylinder can
  name the same datum. Use connected faces to group the patches
  and fix the axis from the same member for every selection.
- A world-top repair image showed only a narrow edge on the rotated
  [plate revision](V37.md#ordered-datums-position-and-runout).
  Project the controlled bore and its two centres in the primary
  datum view. Run the [axis verifier](../../scripts/verify_axis_controls.mbtx)
  and open `moved-bore.drawings.json` to check it. Keep the basic
  coordinates fixed across a model edit until the designer previews
  and accepts a new requirement.

- Run the [partially shared rim check](NATIVE_WORKBENCH.md#draw-partially-shared-rims)
  after changing curve conversion, trim visibility or sightline
  tolerances. A STEP cubic trace uses equal time per segment.
  Clipping it first changes the timing of the shortened pieces.
  Preserve the addresses before intersecting knot spans. Check
  the complete spatial difference on each common interval. Five
  matching sample points can hide a bulge between them.
- In the staggered assembly, checking the common edge and section
  alone missed a 4.12 mm leak on the **opposite** underside after
  a second STEP writer rounded the projected rims apart by about
  8 × 10⁻¹⁴ mm. A Newton step outside the support can still land
  on a real rim within rounding error. Check its sightline, depth
  and retained domain. A subdivision boundary is not a support
  rim. Compare projected stops, since 3D depths at the same
  apparent fold can differ. Before the fold fix, even the nested
  case gained a short hidden contour in two views.

- In `meeting`, reversing a knot address twice created a tiny
  extra span on the wrong side of the cut. Recover the original
  knot at an exact address match. The independently rewritten
  right panel also hid its own front contour. A parent view cell
  can converge to a double root inside an already isolated fold.
  Check the proposed UV point against that region and continue
  searching the rest of the cell.
- Run the [two-panel drawing](FREEFORM_TO_DELIVERY.md#draw-the-shared-cut-in-an-assembly)
  with `scripts/verify_turning_pair.mbtx` and `--delivery`. On
  [this pair](../../fixtures/kernel/turning-mixed.sheet-pair.json)
  a single shared cut accounts for four edge/support overlaps.
  Certify the entire spatial trim before treating a pair as
  coincident. The two fitted copies differ even before STEP.
  The second writer also reverses one edge and renames both parts.
  Compare projected transitions by part and visibility, allowing
  reversed direction. Counting intervals misses short splits near
  a fold. The assembly section is page 2, the front view is on
  page 3 and pages 4 and 5 show the separate parts.
- A front contour ending close to the neighbouring skin can leave
  a positive gap below the Newton residual threshold. Check the
  separating plane on the final box before reporting an unresolved
  intersection. A small residual alone does not prove a crossing.

- On [nested turning walls](FREEFORM_TO_DELIVERY.md#distinguish-an-isolated-touch-from-a-cut),
  a small Newton update in local parameters can still leave a
  resolvable gap. Requiring a small update alone and then rejecting
  the candidate for its residual caused subdivision to run out of
  depth on the neighbouring patch. Continue until the spatial gap
  also converges. Changing the sweep clearance margin did not fix it.
- Two open 270° walls at centre spacing 8.6 mm touch at an internal
  angular knot on both sheets. All four adjacent cell pairs can
  report the same point. Check both UV trims and the direction of
  the relative curvature before merging. A common normal by itself
  does not distinguish a tangent line, a saddle or a narrow lens.

- For [two turning supports](FREEFORM_TO_DELIVERY.md#follow-both-turning-surfaces),
  subdividing both grids at identical fractions repeatedly put a
  transverse branch on artificial corners. Stagger the second grid.
  A rail and an end face may report the same exit. Compare both
  lifts at a common end station only after proving uniqueness there.
  Normalized cell distances change as the cells shrink.
- At 8.599 mm centre spacing on the open barrels, a UV extremum
  differed from the neighbouring knot by about 8 × 10⁻¹⁴ in one
  coordinate. The extra loop index event broke a valid lens. Require
  agreement in both UV coordinates and in the stationary ordinate
  when filtering events. Preserve the curve, its knots and both lifts.

- A [periodic tile](../../cad/brep/wrap_divide.mbt) has open-looking
  sides even when the parent sheet closes in both directions. Testing
  the tile alone clipped the equatorial and tilted torus cuts at an
  artificial seam and opened the diagonal band in the workbench.
  Carry the parent domain axes through division. Only a pair with
  both axes zero has four natural sides on each support.

- With [different natural rims](FREEFORM_TO_DELIVERY.md#cut-different-natural-footprints),
  the verified equation can extend past the target. Clip its branches
  against the four actual projected sides before applying active trims.
  On the narrow saddle interval [0.45, 0.59], extrapolation across the
  remote end spans lost the central contact. Exclude whole knot strips
  only on positive-weight hull separation.

- A folded tracing surface can return the wrong UV even for a point on
  the surface. At (3.6, 4, 2.18) the central seed converged near u = 0.2,
  almost 0.03 mm away. The active trim silently dropped the second cut.
  [Seed both sides of a reversal](../../cad/nurbs/surface.mbt), compare
  residuals and check [both operand orders](../../cad/brep/partial_chart_wbtest.mbt).
  A single selected region downloads as `/a.sheet.json` or `/b.sheet.json`.
  The plural routes are for selections of several regions.
  The division report omits `tangencies` when there are no contact
  arcs. Both imprint arrays can be present even when one is empty.

- [Two trims on a bowed saddle](FREEFORM_TO_DELIVERY.md#compare-curved-projected-rims)
  can share a fold of their full support. The front ray at x ≈ 1.417 mm
  never enters the right wedge. Tracing that fold against the untrimmed
  support exhausted the ray budget. Check the forward ray against the
  retained body's bounds. Keep the projected crossings. Two disjoint
  bodies can still obscure one another.

- [Curved projected rims](FREEFORM_TO_DELIVERY.md#compare-curved-projected-rims)
  can meet at both ends and the midpoint while diverging between them.
  Split at the union of the projected knot stations and verify both
  complete curves. On the bowed saddle a triangular polynomial fit
  extrapolated into the last cell and lost a repeated root. Include
  both far rims in the QR fit for cubics and higher powers. Keep the
  direct plane and quadric interpolation. Fitting the straight saddle
  by QR changed the trims enough for its front view to lose a projected
  contact. In the combined projection, the correct speed pair (1, 0.8)
  was absent because the U rim has quadratic weights. Include identity
  separately on each axis. A short window also leaves a quadratic
  trim beside a fitted cubic. Use the full parabolic separation test
  there. Initial curvature alone misses a second meeting at x = 0.5
  in the [regression](../../cad/brep/projected_rims_wbtest.mbt).

- [Rational heights](FREEFORM_TO_DELIVERY.md#cut-a-rational-height-field)
  couple the rim weights to the geometry. The first weight ratio alone
  gave the wrong branch speeds after a projective change of space.
  Keep the full product test on each proposed speed. Choosing a square
  subset of the rational interpolation rows turned the cubic-denominator
  valley into a crossing with both ends at x = 0. Using all stations
  in the QR fit recovers one tangent from x = 0 to 10 mm. Require the
  denominator proof even for a zero numerator. Keep one homogeneous
  scale across all cells of a composed gap.

- [Drawing both wedges](FREEFORM_TO_DELIVERY.md#draw-both-end-regions)
  exercises three distinct cases. Disjoint bodies can retain a common
  support. A reversed edge can round across its own knot. A fitted
  contour can also run beside the natural rim. Keep projected occlusion
  active even when the world bounds exclude a depth swap. Preserve
  exact knots for fitted image spans as well as independent profiles.
  An interior trim still requires the spatial clipping test.

- [Curved parameter grids](FREEFORM_TO_DELIVERY.md#transfer-a-cut-between-curved-grids)
  can change the apparent side of a tangential return. With a roof
  weight ratio of 0.8, fitting only positions gave slopes 0.16163059
  and 0.16163198 at the same saddle tip. Preserve both endpoint
  derivatives and verify the lifted span. The mirrored grid bends
  the two arms to the same side of the tangent. Keep the later
  intersection regression when changing the parabolic separator.
  A triangular interpolation grid can miss an interior bump, so
  check every original and transferred homogeneous cell. Only use the
  transfer to look for shared branches in open-face division. Replacing
  the inspection chart changed the isolated critical contact in
  `hidden_pair(8.0 / 45)` from unresolved to accepted. Keep the
  [independent inspection test](../../cad/brep/independent_sections_wbtest.mbt)
  alongside the saddle cases.

- [A shorter cutter](FREEFORM_TO_DELIVERY.md#move-a-cutter-through-a-junction)
  can normalize a common knot to two different floating-point
  values. Unioning the knot vectors first created a spurious
  UV span about 10⁻¹⁶ wide. Reuse one partition only on axes
  whose interior knots all have full multiplicity, with matching
  projected poles and proportional weights. Leave an identical
  basis alone. Moving an ordinary internal knot can change the
  surface. A cutter ending at the merge has two arms even when
  the overlap contains just one longitudinal span.

- [An arc shared by two cuts](FREEFORM_TO_DELIVERY.md#follow-a-shared-arc)
  can have one root on the knot and two roots inside the same
  span. Take the multiplicities inside each strip and conserve
  their sum across the knot. Keep the knot fixed when recovering
  a pure power gap after STEP rounding. Interpolating the two
  separated roots independently lost the first rewritten part.
  Compare the multi-span volume against the per-span integral
  and adaptive integration. The fixed external volume differed
  by 0.02014 mm³ even on a valid six-face solid.
  Keep the single-turn shortcut on complete supports. Applying
  it before clipping the trimmed `recut-slot` roof produced a
  spurious short hidden interval. Run both `verify_fold.mbtx` and
  `verify_shared_arc.mbtx` when changing this path.

- [Higher-order contacts](FREEFORM_TO_DELIVERY.md#follow-a-higher-order-contact)
  need a well-conditioned estimate **before** the product check.
  The weighted cubic at x = 5.7 mm passed the coefficient check
  with a root at 5.6992153 mm when the simple root was reconstructed
  by itself. Prefer the sum of roots in the physical chart. Always
  verify the resulting product on the original cells. Compare the
  signed gap on every paired trim span, including the interior knots.
  In the inverted quartic, a stationary inflection defeats the
  convexity test for an otherwise unique visible maximum. Carry
  the verified single turn through to visibility. A second face
  on the same ray can still hide the rear edge.
  A second STEP writer rounded the height controls to 12 decimal
  places. That was enough to lose the cubic even after recovery
  by the sum of roots. For a pure power gap, check the geometric
  progression against every original control and the observed
  variation of the leading coefficient. Keep the signed near-miss
  tests alongside the exchange cases.
  In the weighted quartic at t = 0.57 the adjacent wall hit
  y = 3.040729539 mm instead of 3.04 mm. The edge was a single
  Bezier span. Use Bernstein stations for single and subdivided
  cubic or higher rims so the wall closes against the roof.

- [Multiple cuts and a pinched strip](FREEFORM_TO_DELIVERY.md#separate-multiple-cuts-and-a-pinched-strip)
  need different treatment of vertex count and material direction.
  A curve passing two other curves at the same point has one split
  and two changes of side. Deduplicating the parameters before
  counting the changes opens the section. A quadratic contact
  has one split and no change of side. The wire validator must
  also separate the arms when one lies along the common tangent.
  Use a strictly monotone common coordinate and check the full
  signed gap. Checking only the departing tangent can hide a
  second intersection farther along the trim.

- [Two crossing cuts](FREEFORM_TO_DELIVERY.md#split-two-crossing-cuts)
  need a common station on both branches. Reversing either entire
  curve leaves half of the section pointing out of the material.
  Check the adjacent wall too. Inserting a knot at v = 0.42 on the
  weighted roof moved a rim event from y = 1.2 to 1.199884709 mm
  when solved in powers, even though both heights rounded to 3 mm.
  Use the same Bernstein span solver on the rim and on the slice.
  The factor identity still has to hold on every original knot span.
  Check degree as well as area on imported copies. Interpolating
  all interior degrees before trying endpoint slopes once turned
  a 31-pole section into a 106-pole curve with the same area.

- [Second-writer STEP copies](FREEFORM_TO_DELIVERY.md#recover-a-repeated-curve-after-a-second-step-writer)
  retained the end derivatives while rounding interior controls.
  At z = 3 mm the original slice proposals failed for all eight
  copies. Recheck each homogeneous coefficient in model units.
  `SectionField::numerator` folds the weight into z. To exercise
  the same proof as a real plane cut, preserve the original weights
  as `Pair::singular_section` does, especially for column speed 1.25.

- [A cut meeting a contact](FREEFORM_TO_DELIVERY.md#follow-a-cut-through-a-tangent-curve)
  produces a fifth-order image contact even for straight parameter
  traces. The two derivative roots met at x = 5 mm but solving in
  the projected coordinates moved the transition by 0.014 mm.
  Splitting the 3D curves alone still let a second image comparison
  create a hidden sliver. Only skip that comparison for a proven
  pair on the same face. Keep comparisons against all trim edges and
  other bodies. Check the screen example as well as the clear view.

- [Mixed stationary branches](FREEFORM_TO_DELIVERY.md#separate-mixed-stationary-branches)
  can have zero derivative at both a crossing and a contact. For
  projection, classify the roots of the image determinant separately.
  Its stored transverse degree is 3m − 1. Under a projective speed
  change the derivative consumes two powers of the denominator in
  W³. Restore the missing powers up to 3m − 2, then elevate once.
  Using 3m − 1 factors passed the unit weight case and lost the
  weighted silhouettes. Compare all original knot spans before
  accepting a factorisation. Station values alone miss local edits.

- [High degree profiles](FREEFORM_TO_DELIVERY.md#intersect-high-degree-profiles)
  can have different parameters at the same image point. Split both
  at a common image coordinate. A knot on one curve can be closer
  than the modelling tolerance to a distinct curve. Treating it as
  a contact creates false visibility changes. On a reversed span,
  mapping 0.33 back from local time can give 0.33000000000000007
  and introduce an extra piece. Restore the original knot address.
- A single height polynomial can fail on coincident rational outlines.
  Check both homogeneous residuals on every subinterval before accepting
  the overlap. Independent degree six profiles can agree at both ends
  and every quarter station and still enclose four distinct lobes.
- Converting a degree 12 rim to powers before intersecting a line
  created a hidden sliver just before x = 10 mm. The same conversion
  can lose a degree 32 turning point. Preserve homogeneous Bernstein
  rows for image extrema, lines and ellipses. Run the paired drawing
  check as well as the curve tests. Count every contour interval.
- The two tips in the plan of `edited-a0.json` can run out of X
  precision before Y is resolved. For monotone branches going in
  the same direction use X + Y or X − Y so every change in either
  coordinate counts. Replay both ring drawings after this change.
- Keep same-shell tolerances on fitted edges. Applying independent
  profile tests to them moved an oblique visibility change by about
  1.19 mm at a 2 mm gap, even though the section and plan checks
  still passed. Compare the unit normal of the nominal torus with
  the assembly sightline at both contacts. Check the full drawing
  output as well as the count of contours.
- [Dividing a surface closed in U and V](FREEFORM_TO_DELIVERY.md#divide-a-sheet-with-two-periods)
  requires the tile origin in both coordinates. Use the integer
  displacement of a lifted rim to distinguish an axial cut from an
  equatorial one. Two reversed lines a unit apart in V may be real
  end rims on a sleeve. Applying the two-period link rule to them
  loses the window in `window.sheet-pair.json`.
- A side cut at y = 15 mm leaves a punctured exterior. Its symmetric
  opening put a clear chart cut at 0.24999999999999806. The residual
  knot span produced coincident mesh vertices. Choose the exact nearby
  support knot for both neighbours before mapping the opening. Keep
  the real boundary intact and leave triangulation tolerances alone.
- A straight UV locus can run at cubic speed. The first ring-pair
  export had a valid volume but a 0.0132 mm same-parameter gap in
  Open CASCADE. Compare homogeneous differences on the common spans
  before shortening a p-curve to a line. Preserve the inverse trim's
  knot times or fit against the spatial parameter. Check reversed
  edges too. A boundary comparison that allows retiming cannot
  establish STEP parameter agreement.
- [Hidden lines on the edited ring pair](FREEFORM_TO_DELIVERY.md#reuse-geometry-across-sightlines)
  repeatedly query the same trim from opposite sides. Cache exact
  stations per oriented edge. Sharing a parity result or a fixed
  polyline can erase a narrow opening. A single-hit certificate is
  directional. Keep it with its view and use the eye directly to
  avoid subtracting translated endpoints. Endpoint boxes apply only
  after splitting at both image extrema. Replay both drawing plans
  from the package check when changing this traversal.

- The pierced winding band exposes twelve rim paths. Source and
  offset endpoints can project to nearly the same point. Do not
  deduplicate by screen position. Each path maps to a separate
  edit. Share one set of label centers per board, keep draft buttons
  farther apart than SVG labels, and draw the numbers after all the
  paths. Check both 390 and 1440 px with browser scripting disabled.

- [Trims covering both periods](FREEFORM_TO_DELIVERY.md#cut-through-both-parameter-seams)
  may have no clear cut in U or V. Test the actual wire against
  its lattice copies. Include the V coordinates of all U crossings
  before choosing the V cuts. An artificial link in a winding band
  closes its planar walk for point containment only. Crossing that
  link is legal. Keep both links out of rim collision and wall
  generation, including when the support is transposed.
  In the diagonal belt, independent lifts produced wall knots at
  0.4545454545454545 and 0.4545454545454547. A second writer printed
  both as 0.454545454545. Align the source and fitted grids before
  clipping. A second failure on the wider (2, 1) band came from
  cutting at 0.18749999999999978 next to a fitted knot at 3/16.
  Apply the half-turn knot rule in both directions. Keep the
  strict STEP reader. Test the complement area
  with the UV wires, since reconstructing a slanted wire from space
  loses accuracy on a folded patch.
  After alignment a projected quadratic can carry a cubic basis.
  Check both inverse elevation equations before using the conic
  implicit equation. Otherwise the cubic determinant degenerates
  and a tangential degree-six trim can exhaust box subdivision.

- [Two closed parameters](FREEFORM_TO_DELIVERY.md#close-a-surface-in-both-directions)
  need independent tests. `periodic_axis` returns the first match.
  A value of 1 does not tell you whether the other direction closes.
  Check the transpose too. Keep the whole opening on the continuous
  parameter cover and translate all its controls by the same integer
  pair. Wrapping each control separately can cut out the complement.
  Fit a single offset on the original support before making matching
  tiles. Counting a chart border as a physical rim adds spurious
  walls. For a 13 × 4 mm ring expect 4 faces for a solid, 8 for the
  sealed skin and 12 for the skin with a four-edge opening. Check the
  fitted surface volume independently of the ideal torus formula.
  Put newly editable revolution profiles after existing branches.
  The high-degree window opens on a net with 33 distant poles.
  Selecting its cutter first bypassed the initial viewport fit.

- [External periodic STEP](FREEFORM_TO_DELIVERY.md#move-one-occurrence-of-a-closed-spline-part)
  can use exterior knots on both a surface and its rim. Normalize
  UV by the active knot range. A seam has two p-curves on the same
  face. Check each one. Reuse the cap's actual rim edges on the two
  charts, with the opposite sense. Keep the product tree to edit
  one occurrence without duplicating the part definition.
  AP203 used different local numbers from AP214 and AP242 for
  the same pair. Compare shared child identity within each tree
  and compare transforms and mass properties across trees.
  A normal section exactly at half height can lie along a cell
  divider. Check both complete rail signs and every pole of the
  candidate isocurve before using it. Keep the same section plane
  when testing the second placement. Moving the part off the
  divider hid the original failure.

- [Degree-limited STEP copies](FREEFORM_TO_DELIVERY.md#send-a-high-degree-window-to-a-second-kernel)
  need the original edge to recover UV. Inverting a reduced spatial
  curve can lose the integer relationship between the lift and its
  parent degrees. Recheck both uses on the copy and retain the
  original source for recovery. On a long strip compare the entire
  net in local intervals before attempting a global knot alignment.
  High-degree controls can be metres outside a small trim. Use the
  actual part bounds to decide whether to show them on opening.
  On a stale plug the recovery fallback spent minutes in
  `knot_cells` and `Domain::contains`. Before subdividing internal
  joins, check vertices and edge midpoints in both directions.
  A trim point beyond the other body's bounds and tolerance rules
  out the match. Unequal conservative boxes alone prove nothing.
  A change to an interior pole can leave every boundary intact,
  so continue the full comparison when the check is inconclusive.
  For the original quadratic plug, merging near-coincident events
  by taking the first station lost an exact UV knot. Prefer the
  knot over a nearby computed crossing. Test both regions and
  the radial edit. Only the unshifted inner region failed here.

- [Stationary corners](FREEFORM_TO_DELIVERY.md#close-a-turn-at-a-knot-corner)
  can surface as an open interior section in the fallback. Check
  the first trace. Reuse a transverse endpoint before searching
  the adjacent rail for a multiple root. Subdivision can hide the
  original control span. Preserve it for the physical roundoff
  check and keep the residual and isolation checks. Register
  events in traversal order or the last bits of an existing
  vertex may change. A reversed STEP spline can still have an
  increasing interval. Check the reflected rail point in 3D
  before paying for projection on each sample.

- [A steep cutter](FREEFORM_TO_DELIVERY.md#fit-and-reopen-the-two-window-patches)
  can exhaust the offset grid by repeatedly splitting a straight
  generator. Use edge errors to find the varying parameter and
  check every interior sample again. For STEP, a nearly stationary
  cubic can have a control outside the support even when its whole
  image passes the UV test. Apply the same parameter tolerance in
  the extrema check and the subsequent lift. Keep the original
  controls and check the complete edge in model space.
  On a ruled side, independently scaled rail weights can concentrate
  a whole thickness near one end of the chart. Use the Euclidean
  ruling for quadrature only. Keep the original rail parameter for
  sewing. A degree-39 edge and wall on B1 exceed Open CASCADE 7.9.3's
  degree limit of 25 even when STEP parsing succeeds.

- [Contact order](FREEFORM_TO_DELIVERY.md#derive-the-contact-order-from-the-patches)
  can exceed every individual spline degree. Restrict the proposed
  edge step before applying it in the surface parameters. Otherwise
  the edge stays at its endpoint while the surface drifts on every
  iteration. A cone test guarantees a graph but says little about
  its speed. Stage all arcs and isolated corners before retrying a
  steep graph in another direction. Use the original edge parameter
  for matching and positive weight balancing only for root isolation.

- [Fourth-order window](FREEFORM_TO_DELIVERY.md#keep-a-window-at-fourth-order-contact).
  Test the serialized net as well as inserting the knot in memory.
  Rounding a pole differently exposed a microscopic reversal at the
  opposite, unsplit extremum. A cubic Hermite fit to t⁴ overshoots at
  every scale. Shorten the common tangent on both parameter curves,
  then check both complete lifts. Keep the collapsed-trim check.
  For a rational change of speed, scale the three isolation columns
  separately. The leading normal term scales with speed to the power
  of the contact order.

- [A straight generator](FREEFORM_TO_DELIVERY.md#follow-the-straight-edge-on-a-weighted-wall)
  between rails of different weights is generally nonlinear in UV
  time. Comparing endpoints, matching faces and reopening the STEP
  file all missed an invalid weighted B1 sidewall. Check the lifted
  point against the line at the same parameter on both uses. Restrict
  the degree-one span first, then exchange the endpoint weights.
  Measure the fitted skin separately from the ideal normal offset.

- [Turning at a knot](FREEFORM_TO_DELIVERY.md#keep-the-window-when-a-knot-touches-its-edge)
  is a curve–surface contact within a regular surface–surface cut.
  Keep the contact flag when another face of the same box reports
  the point first. Carry an exact zero into the stationary UV handle.
  A tiny residual slope caused an extra extremum beside the knot
  and `Cannot isolate a sheet trim at a knot` during lifting. Check
  both saved piece keys after refinement. A second simple crossing
  on the same rational boundary must survive.

- [Radius stations](FREEFORM_TO_DELIVERY.md#edit-the-radius-stations)
  cross two naming scopes. A selected edge can belong to the
  occurrence `crown`. A finish resolves the same reference in `part`.
  Change only the occurrence and retain the tangent witness. Keep
  the law through path repair, including after reopening a saved
  variant. Apply pending cell values before changing the array
  length. An inserted spatial point resets the transition slope
  there. Sampling the old value alone cannot preserve that surface.
  Compare the complete profile and STEP bytes. At three decimals
  all five tested crowns display 90.830 mm³.

- [Geometric controls](FREEFORM_TO_DELIVERY.md#geometric-controls-on-freeform-parts)
  bind the face and datum before drawing any views. The anonymous
  `~tool` name cannot distinguish repeated cutters. Keep both
  producers named when changing the default plate. A cylinder can
  span two faces. Inspect the highlight and both caption names
  in the exported files. A direct JSON conversion of an optional
  value wrapped D1 and its angle in one-element arrays. Insert
  resolved scalar fields explicitly. Test a moved floor where
  the producer still exists but its required angle has changed.

- [Blind floors](FREEFORM_TO_DELIVERY.md#stop-a-passage-at-a-planar-floor)
  need their own sweep station before fitting. Keep the full
  profiles for edits and clip only the boundary used for sewing.
  After the split, each retained wall again runs from 0 to 1.
  Neither endpoint alone identifies the cap it touches. Match the
  ring as well, or opposed holes can meet undetected. Exercise the
  unequal-radius pair, a floor between fitted stations and a size
  change. At t = 0.375 the twisted bore gave 1551.423820 mm³ by
  fixed quadrature in Open CASCADE and 1551.438715 mm³ by adaptive
  integration. Check convergence before recording a reference.

- The native release check writes complete drawings, STEP and mesh
  outputs for both demo fixtures and the regression scenes. A failed
  drawing command can leave partial sheets without drawings.json.
  Check the producing command's exit code before reading a manifest.
  If storage is tight, run the test build and package verification
  sequentially and clean the temporary build directory between them.

- [Independent passage edits](FREEFORM_TO_DELIVERY.md#change-one-wall-without-refitting-its-neighbours)
  align the editor on the union of station parameters. Keep the
  authored nodes on sampled sibling loops. Distinguish removable
  marks from positions owned by another loop. A rule endpoint can
  require a driver even if its current coordinates stay fixed.
  Changing section rules or couplings must also pin the explicit
  intermediate rows on that contour. Check both a constrained end
  and a coupled pair. Retain the fit mode in the instruction key.
  Compare archived STEP for spatial grips and through passages
  before switching an older design to independent grids.
  A sampled Gordon row can already carry every denominator factor.
  Multiplying by those weights again raised the bore wall degree
  from 6 to 18 and then 72. Check multiple edits of the same bore.
  Compare complete rational nets and knots after save and reopen.
  Equal span indices on two different grids have no geometric
  significance. Test cross-loop contacts over the whole domain.
  On a spatial path, accumulating frame rotations at each contour's
  own knots creates relative twist. Anchor rotations on the path.

- [Reference sections](FREEFORM_TO_DELIVERY.md#insert-a-section-without-refitting)
  belong to the editable scene. Keep the original drivers until an
  actual profile, guide or relation change. Always draw a reference
  on the fitted wall. Repeatedly inserting interpolated rows into a
  transported sweep changes the shape even when all shells stay
  valid. Compare the STEP bytes after a cold rebuild. Use
  `moonmold build` for this check. `moonmold-native-cad scene` only
  writes scene and display artifacts.

- [Through passages](FREEFORM_TO_DELIVERY.md#carry-through-passages-between-sections)
  share the same path. Fit walls together within each contour and
  check all contours together. The last edge of one and first of the next
  are never adjacent, even if their flattened indices differ by one.
  Test both directions of containment when inserting another hole.
  A first point inside the outer contour does not certify clearance.
  Test an intermediate guide outside the material with both ends
  valid. Preserve the other loops' source seeds when editing one.
  Sample local sections before transport. Recheck every wall after
  promoting the references, even when the user changed just one bore.
  Expose occurrence-space guides for through lofts only. Check the
  full driven curves again after solving any translated constraints.

- For [coupled sections](FREEFORM_TO_DELIVERY.md#solve-linked-sections-together),
  determine local freedom in the profile draft and global freedom
  after applying. A row with no local plan can still anchor another.
  The order A, B defines a signed equation. Either side may move.
  When testing an inserted row on a displaced guide, use the
  quintic station basis. Linear interpolation gives the wrong
  expected width even when the axis looks straight. Preserve the
  exact parameters when inserting or removing an unrelated row.

- [Section constraints](FREEFORM_TO_DELIVERY.md#drive-the-section-and-path-together)
  use the exact station parameter and the directed edge order.
  Inserting a row changes row numbers. Inserting a seam changes
  edge references. Never infer an arc from three samples of a
  NURBS edge. Compare its complete construction. A semicircle is
  stationary in radius with respect to rise. Seed the intended
  branch analytically before running the coupled solve. Preserve
  the sweep path wrapper when editing a constrained section and
  preserve section plans when replacing the path.

- A linked radius must retain its signed rise. Even a valid closed
  STEP solid can have the two bulges on opposite sides of a chord.
  Propagate known radii before iterating. Check a reversed chain
  at a semicircle and at a shallow radius. Compare to the signed
  segment volume as well as the topological checks.

- A [drawn section](FREEFORM_TO_DELIVERY.md#draw-and-revise-a-section)
  is a loop of directed curves. One half circle has two spans and
  one wall. Inserting a knot keeps that wall. Splitting the edge
  creates a new seam on every row. For a bent guide, derive the seam
  from the local wall before path transport. Preserve unedited poles
  through plane changes to avoid microscopic guide edits. Existing
  wall names are positional, so never renumber them beneath a consumer.
  Keep grid scale and the image submit coordinates in sync at both
  display sizes. Only the pointer path snaps to the grid.

- For a [path sweep](FREEFORM_TO_DELIVERY.md#edit-a-path-sweep), insert
  sections in the local profile plane before transport. Draw them on
  the final walls. When removing a sketch relation, seed released
  coordinates from the solution to avoid snapping back to old inputs.
  Even a straight STEP edge can have a nonlinear UV parameter. Compare
  the speed along every span before using a linear p-curve. A 30 mm
  constrained extrusion passed native volume checks but failed the
  external edge check after lengthening.

- [Through shells](FREEFORM_TO_DELIVERY.md#open-both-ends) retain
  the two original cap keys. Keep the finish inside placement and
  dimension wrappers. A generic parallel fit perturbs a round bore.
  Check the whole circle and translated control rows before using
  an exact radial offset. Changing the path can invalidate that test.

- When [inserting a loft section](FREEFORM_TO_DELIVERY.md#author-a-guided-loft),
  take an isocurve from every built wall. Interpolating neighboring
  section vertices misses guide motion between them. Keep local
  coordinates under placement and persist the directed edge plus
  start vertex when linking a guide. A fixed integration rule read
  982.7485 mm³ for the bent 984 mm³ example. Both adaptive checks
  reproduced the analytic volume. Show section controls before the
  four candidate edge rounds so they stay in reach.

- A [rounded corner](FREEFORM_TO_DELIVERY.md#keep-the-angle-at-a-rounded-corner)
  can survive native STEP reimport with the correct volume and still
  fail another reader's edge check. Compare the two representations
  at the same angle on both incident faces. Checking only endpoints
  and the midpoint misses the speed difference on a rational arc.

- [Size changes](FREEFORM_TO_DELIVERY.md#author-a-size-in-the-native-table)
  must save the original producers. Using the selected, evaluated
  scene here silently freezes every other size. Releasing the last
  binding restores a v1 table. Keep the directed source edge and its
  start vertex together when recreating a v2 table. A radius override
  owns the whole station list even though it has several numeric cells.

- A low control point can sit below a [valid roof](FREEFORM_TO_DELIVERY.md#check-the-roof-against-its-floor).
  Use the upper bound of the downward projection to approve clearance.
  The witness alone can miss a narrow penetration. Keep the same
  test for Boolean operands or the next operation can refuse a pad
  that the editor just accepted.

- [A cusp](FREEFORM_TO_DELIVERY.md#cut-through-a-cusp) has zero
  speed at its tip. Preserve it inside one edge and obtain orientation
  from the signed equation. The control polygon can leave the UV box
  while the actual path stays inside. Clip using curve extrema and
  wall crossings. The [flared roof](FREEFORM_TO_DELIVERY.md#carry-a-singular-seam-between-two-sheets)
  crosses a flat sheet in a cusp. Check the flat area against a solid
  section. The corresponding roof area includes slope.

- On the [quartic roof](FREEFORM_TO_DELIVERY.md#cut-a-variable-width-cusp),
  a small height residual at the tip says little about the position
  of the seam. Bound the ordinate separately. A repeated UV pole
  can drift after inversion on a weighted chart. Check the whole
  lift after restoring the stationary endpoint. Two arms on opposite
  sides of a tangent can stay within tolerance after leaving the
  vertex. Test the control hulls before declaring a self-crossing.

- The [coupled cut](FREEFORM_TO_DELIVERY.md#cut-an-asymmetric-cusp)
  has different widths on either side of the tangent. Integrating
  twice the upper width gives the wrong section even at unit weights.
  Reversing the skew reflects the region without changing its area.
  A local double point alone says nothing about other roots in the
  chart. The [returning edge](FREEFORM_TO_DELIVERY.md#follow-a-returning-branch)
  crosses the same vertical line three times. A near-stationary
  corner can spoil the lower derivative bound for a whole chart.
  Subdivide the chart before fitting more spans. Preserve the
  actual tangent at cell boundaries or the inverse trim may gain
  two nearby extrema.

- [Two tangent lobes](../../fixtures/kernel/touch-cut.drawings.json)
  share a tangent but separate at second order. Preserve the first
  three end poles when fitting each arm. Order departures by signed
  curvature in the traversal direction, including on the reversed
  incoming curve. The section has two loops. The matching sheets
  have four regions **each**. Never double one lobe's area after
  changing column weights. At weight ratio 1.5 the side view has
  a cusp. Regular subdivision alone can exhaust the silhouette
  solver, even with a valid section. If it stalls, discard the
  partial traces and check the determinant's whole zero set.

- [Equal-curvature branches](FREEFORM_TO_DELIVERY.md#separate-branches-with-equal-curvature)
  can separate at third or fourth order. A 4 × 10⁻¹⁵ perturbation
  in the third UV pole created a false extremum at t ≈ 4.2 × 10⁻¹¹.
  Restore consecutive runs per coordinate before checking the
  complete lift. On tilted arms, nonadjacent knot spans can have
  overlapping boxes long after leaving the contact. Check the
  entire pair against the tangent, including the interior knots.
  On the tilted third-order example, stopping Newton iteration at
  a step below 10⁻¹² left the tip about 9 × 10⁻¹³ from the inserted
  knot at u = 0.375. Finish locating the tip before choosing the
  end spans. The coefficient tolerance alone cannot do that.
  At r = 0.8, summing translated power coefficients without their
  domain factors overestimates the omitted terms. Use the actual
  distance to each end. Keep the off-level regression.

- The [middle region](FREEFORM_TO_DELIVERY.md#keep-the-region-between-two-contacts)
  has an empty rim key. A missing rim here is valid when incidence
  distinguishes exactly one island. With half-spacing 0.375 a
  translated polynomial gave a tiny positive minimum at the second
  contact. Check the unshifted tangent before accepting a single
  tip. Join the two local fits at a regular point using the implicit
  slope, including when the slope is zero. Otherwise a short extra
  trim may appear at the join. At weight ratio 1.25 the right-view
  determinant loses repeated roots in power form. Keep the original
  Bernstein coefficients when isolating complete stationary lines.

- At the [curved ridge](FREEFORM_TO_DELIVERY.md#follow-a-curved-ridge)
  the two tangents differ. Constrain the end controls using the
  degree-elevated centre polynomial. Sampling the centre at control
  abscissas changes the second derivative. Geometric column weights
  turn that polynomial into a rational function. Only strip the
  substitution when the complete Bezier net and height field agree.

- The bent panel has two ordinary outer cuts and one isolated
  point at 2.001953125 mm. The sheet solver already found this
  point. Plane tracing used to disable its definiteness test by
  omitting the contact output. Collect contacts locally until the
  trace succeeds. A point can retain lineage without entering
  the hatch or outline. Never copy the old face number to STEP.

- On the [varying-scale panel](FREEFORM_TO_DELIVERY.md#separate-arms-on-a-rational-ridge)
  the stationary ordinate is rational. A cubic through the contact
  positions and slopes can still separate the arms. Check the sign
  of the remaining factor throughout each strip. Matching both end
  tangents alone can leave the separator outside the arms. At a
  half-spacing of 0.375, Newton steps oscillated near 10⁻¹⁴ at
  u = 0.6875. Keep the best proposal and require the same residual
  and lift checks.

- On the [returning branch](FREEFORM_TO_DELIVERY.md#a-third-transverse-branch)
  the transverse proof works on a narrow band. The rest of the
  chart contains two folds that join the arms back together. A
  real contact can have two incoming and two outgoing paths.
  Reserve one-to-one stitching for the artificial cuts. The two
  rimless pieces have opposite signs and distinct keys.
  A single contact can also have an entire closed return. Its
  chord has length zero and the displacement to the far point
  can be normal to the curve. Search the coordinate projections
  and verify the full point when recovering its parameter.

- At 2.1 mm the upper rim has two fourth-order contacts. Rounding
  can give an interpolated end the wrong sign of curvature. When
  the other edge is straight, inspect the departing control hull.
  Constrain controls to the chart before testing the full span
  residual. A tiny overshoot caused a fitted inverse and a false
  self-intersection on the rim. Test missing picks even when the
  number of regions is unchanged.

- Keep the two [contact tests](FREEFORM_TO_DELIVERY.md#isolated-quartic-contacts)
  separate. At 1.948559670781893 mm the Hessian loses rank. Verify
  the whole transverse term and both incident cells. A perturbation
  to 1.948559670782093 mm still requires explicit sampling. These
  inputs look identical at the displayed precision.

- At 2.001953125 mm, refining the section root alone left two UV
  stations less than 9 × 10⁻¹² apart. Interior interpolation had
  tilted a stationary handle. Restore axial tangencies from the
  spatial source, then verify the whole lift. Form the derivative
  numerator in local coordinates to avoid introducing an extra
  extremum next to a knot. Keep the collapsed trim check.

- At weights 1.25 and 0.8 the separator also worked directly on
  a reparameterized bent panel. It changed 24 drawing files while
  the areas barely moved. Defer it to the common polynomial chart
  when available. Compare page 2 DXF at all three parameter speeds.
  The detail page can include parameter-dependent data.

- A drawing with a high-degree rational edge once emitted over
  60,000 SVG lines for one section. Extract the directed knot
  spans and bound their chord error on paper. Keep the original
  curve for hatching, quantities and the profile download. A
  saturated full span already has its Bezier poles. The endpoint
  test must include both limits before skipping the blossom.

- A shared projection may reverse one sheet's parameter axes. Orient
  a stationary cut using the signed gap and both original charts.
  Normals can be parallel everywhere on a separating edge. Check
  parity before classifying a repeated curve as a contact. Reconnect
  chart spans before clipping the seam against perforations.

- [Stationary sections](FREEFORM_TO_DELIVERY.md#follow-a-stationary-line)
  can enclose area with parallel surface normals. Check the signed
  gap on each side. In a view, use the projected Jacobian instead.
  A cubic can round to its endpoint over a range of parameters.
  Preserve an exact image endpoint before inverting a monotone
  span or the report can acquire an extra zero-length interval.
  Also run `verify_stationary.mbtx` with the displaced crossings.
  At (0.1, 0.6), the old locator gave a plausible single transition
  displaced by 0.000037 mm. When the two cubics share an injective
  image coordinate, solve the weighted gap on the original poles
  before restricting to image spans. The shared axis and weights
  must match exactly, including after reversing either rim.

- [Two close profiles](FREEFORM_TO_DELIVERY.md#separate-two-close-silhouettes)
  can exhaust two different searches. After solving the projected
  crossing, a sightline near a straight rim can still overlap many
  surface boxes. Use the monotone profile only when its coordinate
  is fixed along the ray. Check the full interval list. The plotted
  strokes may be much wider than the geometric separation.

- [Cuts through a floor or saddle](FREEFORM_TO_DELIVERY.md#cut-through-a-floor-or-saddle)
  use the closed solid. Nudging the plane changes the answer at a
  blind floor or the base of a boss. Classify the whole edge and
  compare both face uses. At an isolated saddle, fix all successors
  before walking loops. Stopping on the first return to the start
  point can join opposite material sectors.

- [Boundary sections](FREEFORM_TO_DELIVERY.md#section-a-trimmed-solid)
  use signed areas about the positive cutting normal. Paper Y is
  inverted, so an ascending hatch in the drawing uses the model axis
  `right - up`. Use the same endpoint at both ends of each join in
  the half-open crossing test. Summing a single quadrature over the
  equal-time cubic trace can miss the change in speed at every knot.
  Integrate each span. Keep an empty section distinct from failure
  and preserve older plans' explicit display path on revision.

- [Folds crossing trims](FREEFORM_TO_DELIVERY.md#clip-a-fold-at-an-opening)
  meet the rim tangentially on paper even at a transverse spatial
  crossing. Clip in space. Shortened first and last cubics still
  occupy one interval each, so rescale each station separately.
  Accepting any point in the edge tolerance as a wall hit hid
  short visible spans beside the vent and at the dome–bowl seam.
  Test the material side of the shared edge. At roundoff require
  trim membership. Run both the vent and the recut cases in
  `scripts/verify_fold.mbtx` after changing sightline decisions.

- [Folded spline visibility](FREEFORM_TO_DELIVERY.md#visibility-on-folded-spline-faces)
  must test other parts of the source face. A tangent ray starts
  at a known root and can meet a second sheet of that face. Keep
  exact evaluation stations alongside the equal-time fitted cubics.
  A whole rim where the projected Jacobian vanishes can also have
  a branch leaving it. Factor out that rim and preserve internal
  knot contours once. Directional splitting changed near-grazing
  intervals on the right view of the linked grip. Compare the
  recorded spans as well as projection counts before switching.

- On an [inclined ring](FREEFORM_TO_DELIVERY.md#visibility-through-an-inclined-ring)
  classify from the analytic tangent point and factor the known double
  root out of the ray equation on every matching torus chart. Sending
  adjacent fitted branches through generic curve intersection at a cusp
  can exhaust subdivision. Keep the cusp and double tangent as separate
  events. Each Trace cubic occupies an equal parameter interval even
  when the generating angles differ.

- [Boundary visibility](NATIVE_WORKBENCH.md#inspect-hidden-lines)
  uses a vector pointing towards the viewer. Split at projected
  silhouettes, trims and changes in depth order before outlining a
  curve. Internal seams can be events without being drawn. Carry
  dash phase across paper chords. Restarting it at every chord makes
  small hidden arcs look solid. Keep section sampling separate from
  the visibility policy and preserve per-view fallback reasons.

- For [shared cuts and dimension limits](NATIVE_WORKBENCH.md#cut-an-assembly-and-check-dimension-limits)
  keep one world-space offset and one scale on the assembly sheet.
  Hatch each occurrence independently. A plane outside a part can be
  valid for the assembly. Suppress the off-sheet trace on that part.
  Persist signed deviations by occurrence, measurement kind and name.
  A sheet number or a T index can change when another row is removed.

- For an [inclined section](NATIVE_WORKBENCH.md#cut-an-inclined-section)
  label the unit normal with square brackets. Parentheses display in
  SVG but fail the literal-string rules of the PDF writer, which also
  prevents the ZIP from being served. Exercise the complete download.

- [Drawing repair](NATIVE_WORKBENCH.md#repair-a-drawing-detail) needs a
  valid plan with a missing pick to open. Keep the failing owner visible
  until the user replaces or removes the pick. Only serve a draft SVG at
  the versioned proof URL. A stable download must use the applied plan
  or return 404. Carry the authored guided assembly into v2 plans.
  On narrow screens align an enlarged sheet to the start of the scroll
  area. Centering can put the left margin beyond scroll reach.

- [Size tables](NATIVE_WORKBENCH.md#edit-a-size-table) can contain
  failed rows. Never serve the underlying desk model for an invalid
  selection. Use the compiled row for display and its authored document
  for download. For a v2 assembly, flattening the evaluated geometry
  loses both rail links. The checkbox fill is one edit across a single
  revision. Numeric indices are local to that revision.

- The [native workbench](NATIVE_WORKBENCH.md) replaces the browser
  toolchain. Use the native validation commands in the root guide.
  Instructions below involving generated client bundles, Node,
  browser workers or browser test runners are historical. The old
  sources and tests are available at `c108707`.
- The workbench shares one in-memory revision between local tabs.
  Submit edits only against their rendered revision. Rebuild before
  changing history. A model projection cannot determine dimensions,
  placement or export geometry.
- Preserve the distinction between a centred building component and
  the base plane or lower corner of a scene primitive. Verify both
  the centres and the derived files when porting an import path.
- A NURBS pole is generally off the surface. Use the same viewport fit
  for its button and the PNG. Never write projected points back to the
  scene. A graph pad or a vertical sheet needs separable weights.
- In [follow-trim](../../fixtures/kernel/follow-trim.scene.json) the hill
  centre weighs 2.25 and the basin centre weighs 1. Submitting a default
  weight of 1 on both can delete two regions. Retain the authored values
  and require review when boundary keys change. A rejected request keeps
  the current revision, so retry with the same version.

## Exact geometry

- A [curved end wall](FREEFORM_TO_DELIVERY.md#stop-a-round-on-a-curved-wall)
  needs the actual wall residual. A tangent plane can leave one rail
  floating. A bounded spline projection can also stop at a chart edge.
  Verify the point on the support and on its retained trim. Clip the
  highlight using the band boundary because the neighbouring surface
  can be tangent along an entire seam.
- On a bore, omitting the STEP wall p-curve let a reader reconstruct
  the correct locus at a different speed. Use the writer's 3D knot
  times, unwrap angles across the seam and use axial height on both
  straight and tapered walls. Using slant distance failed the external
  exact check on the tapered sample.

- For [variable spatial rounds](FREEFORM_TO_DELIVERY.md#vary-the-ball-radius)
  the sphere's envelope circle usually misses its centre. A constant
  radius arc evaluated at a different radius per station gets both
  rails right but loses tangency inside the strip. Differentiate the
  driving plane as well as the two offsets. Keep the open driver
  speed continuous at chord joins and split the fit at law stations.
  On the crown use the saved pick to locate the seam. Review and replay
  must carry all three radii even when changing the selected path.

- During [cutter repair](FREEFORM_TO_DELIVERY.md#repair-rounds-inside-cutters)
  the next step may belong to a different cutter. Preview the current
  operand in its local coordinates until the entire cut compiles.
  Overlaying the local paths on a world-space blank places them on
  the wrong pocket. On the inverted saddle pair, each cutter extends
  0.5 mm above the entry face. Exclude that collar from removed volume.

- For [dependent rounds](FREEFORM_TO_DELIVERY.md#replay-dependent-rounds)
  replay the stock in construction order. A second round may have
  one path both before and after two loops merge. Its saved point
  can still lie on the enlarged loop. The saddle's original pick
  uses the local occurrence `part`, while a later workbench pick
  uses `bridge`. Matching those names misses the dependency. Review
  later changed rounds after the first repair. Removing a round
  shifts its successor into the same slot.

- For [open rounds](FREEFORM_TO_DELIVERY.md#round-an-open-chain-to-its-end-faces)
  use separate trim parameters for the two contacts at an oblique end.
  The strip's full middle isocurve can overshoot the wall. Clip its
  display to the incident end curves. On a split cap, preserve the seam
  and both source patches. A second cut can append a fragment suffix
  to a support name. Use the same producer coverage rules as reference
  repair to offer alternatives. A candidate still needs a new witness.

- For [external STEP checks](FREEFORM_TO_DELIVERY.md#independent-open-round-measurements)
  compare the 3D trace and both lifted trims at identical parameters.
  An isoparametric line can cover the same points too quickly. Share
  the chord knots across faces and retain their times when fitting.
  On import check the original knot spacing before switching to the
  internal equal-duration trace. Otherwise a valid folded bore can
  fail on readback. To test geometric damage, perturb a curved trim.
  Moving a control point along a straight trim may preserve its locus.
  Exact Open CASCADE checks caught errors hidden by closest-point
  projection and successful meshing. Request adaptive volume on the
  original solid. Fixed quadrature overwhelms the small round and
  subdividing with Boolean boxes introduces warnings.

- The [saddle](FREEFORM_TO_DELIVERY.md#repair-a-split-spatial-round)
  has two successors with identical names and almost equal volumes.
  Check path count before accepting even a valid local pick. Compare
  the selected side after STEP import. A wide interpolating span can
  have a negative control weight despite valid circular sections.
  Subdivide the fit and retain the contact checks. Never clamp weights.
  Recover the paths before any later cut. Counting edges of the
  finished part loses the interrupted path. Bring only the preview
  mesh back into the local frame and keep the uncut footprint in the
  camera fit so buttons stay aligned as the remaining extent changes.

- For [spatial rounds](FREEFORM_TO_DELIVERY.md#roll-a-ball-around-a-spatial-intersection)
  follow the complete wire. A change of operand order can move the
  split between cubic traces. The directed station is specific to
  this operation. Keep ordinary cursor binding strict. For concave
  joins, identify contact supports by incidence. A third spline
  patch can survive elsewhere on the same body.

- [Shared sheets](FREEFORM_TO_DELIVERY.md#reuse-a-shared-sheet) need
  two different checks. Use the stricter coincidence tolerance throughout
  chart substitution. STEP association permits a larger error. Clip
  trims in the emitting window before inversion. Even matching UV
  rectangles on identical supports can cut two different holes.
  Preserve both parents for replay and keep the compiled face private.
  An island index cannot identify a patch across edits.

- For [open-sheet contacts](FREEFORM_TO_DELIVERY.md#distinguish-contact-from-a-cut),
  keep point, tangent and area evidence separate from transverse cuts.
  A point and a transverse seam can coexist. Test active trim membership
  on both sides. A common graph window must be established before
  finding a repeated root on a shortened cutter. Restore both parameter
  curves on the authored supports before recording the result.
- Clip coincident sheets in one common chart before integrating the
  area. Subtracting the areas of the two inputs' openings independently
  double-counts shared holes. A reflection reverses material orientation.
  A common point or tangent alone gives no solid Boolean authority.

- Keep the shared spatial edge when dividing two open sheets. Their
  p-curves can run at different speeds. Compare complete lifted images.
  Use the certified common chart for saddle junctions when available.
  Compute trim extrema on the original parameter range before isolating
  Bezier spans for pairwise checks. Recomputing extrema independently
  on the local spans can create a false collapsed interval at a knot.
- Classify [imprints](FREEFORM_TO_DELIVERY.md#follow-a-partial-intersection)
  independently on the two supports before pairing periodic rims. A
  single bridge to a hole has no loose endpoint yet both directions
  belong to one walk. Rebuild the rim stations after removing bridges
  from the material boundary. Keep the original seam indices and both
  p-curves in the pair. Replaying a whole selection must restore the
  original implicit perimeter, including on a closed sleeve.
- In a v1 sheet pair, absent picks are omitted. In a v1 division report a
  missing output is null. A selected output must decode directly as a
  Sheet. Check both directions through the packaged commands.
- The [v2 contract](../NATIVE_SCENE.md#open-sheet-pairs) stores an array
  on each side. Join only opposite directed uses of a shared section.
  Two sectors can touch at a saddle and still belong to different parts.
  Reconstruct consecutive fragments of a rim from the original parameter
  interval, even across the starting point of the walk. A full selection
  restores the unnamed natural perimeter implicitly. Passing that loop
  back as a named trim can duplicate the rim or invalidate a later restore.
- For [periodic sections](FREEFORM_TO_DELIVERY.md#follow-a-cut-through-a-periodic-seam)
  translate whole parameter curves across the seam. Keep section IDs
  paired after splitting at integer turns. Two meridian connectors
  close the diagram of a winding band but must generate no wall.
  Filling the projected outline alone can make a sleeve look capped.
  Project the occupied UV strips and draw only the physical outlines.
- For [returning sections](FREEFORM_TO_DELIVERY.md#follow-a-section-through-a-reversal),
  the midpoint of a subdivision can be tangent to a regular closed
  curve. On the window, cutting again at z = 2 mm hits just such an
  extremum. Check the proposed interface and move the split when
  its crossings cannot be isolated. A missed iteration never proves
  the component absent.
  On two pipes, put the transverse start at (−14, 2, 4). The first
  arc midpoint of a hole has U near −4 × 10⁻¹⁷. Adding one gives
  exactly 1. Neither copy is a usable interior probe at the diagram
  cut. Choose a point between extrema off the cut. With start
  (−14, 3, 4), sharing the endpoint without its handle introduced
  a spurious extremum 10⁻¹¹ before a knot. Move both controls together
  and verify the joined lifts on the original tensor cells.
  A cubic UV path on the spiral's bilinear saddle now lifts to a
  sixth-degree edge. Test the homogeneous implicit residuals instead
  of assuming a unit-weight cubic. The native package check reuses
  earlier model.scene.json files for the final cross sections. Leave
  those scenes available until the entire command exits.
- For [two curved sheets](FREEFORM_TO_DELIVERY.md#bend-both-surfaces),
  a boundary root can occur in multiple child boxes and on more
  than one box face. Merge in parameter space, including the tool
  station. Merging by spatial point alone can erase a later turn.
  Retain the full pair of UV paths. Projecting a folded tool back
  from the spatial edge can fail even on a valid intersection.
  In independent area checks, double the integration density on
  both sides of an inserted knot. A fixed four panels on each span
  gave the same inaccurate result at both requested resolutions.
  On the two-turn spiral cut by an axial plane, localizing a sector
  from an extremum just past a quarter knot created a 4.44 × 10⁻¹⁶
  parameter span. Snap both lifted endpoints to nearby knot copies
  before deriving the window and the UV remap. Keep the integration
  tolerance and check the three joined neighbours against 24π mm².
  The first pole after the positive Y start of the outer rail moves
  towards negative X on a positive twist. Check this on reopening
  both a ruled tool and a bowed net.
- For [unequal rims](FREEFORM_TO_DELIVERY.md#vary-the-two-rims),
  an upper weight of 1.6 places mid-height at UV height 1/2.6.
  Interpolate the physical position first, then invert the weights.
  Using the lower tangent throughout also fails when the upper
  profile rotates. The two-turn asymmetric test spent most of its
  time checking distant periodic copies. Bound monotone fragments
  after extrema splitting, retain wire order and shift the query.
  A box overlap still needs a curve test. Check all partition areas
  and both UV lifts, even if the spatial edge looks unchanged.
- For [winding cuts](FREEFORM_TO_DELIVERY.md#find-winding-cuts-from-the-rails),
  translate the ruled cutter by +1 mm in Z. A rim corner appears in
  two chart copies. Solve the unit coordinate equation once or the
  duplicate event can produce a sliver. Expect two marks on the
  unseparated sleeve. Scaling one complete rail's weights by 1.25
  changes parameters while preserving the image. Integrate from
  the saved UV curves because projection can recover another turn.
  For a 0.06 × 0.06 window centred at (0.25, 0.5), the second turn
  crosses two trim sides. An intersection box alone leaves a gap
  above the loop tolerance. Refine both UV parameters together
  before splitting. Expect three section arcs, including two marks on B.
  The preset must disappear on a pole edit to avoid replacing the rails.
  The asymmetric quadrant in `ruling_trace_wbtest.mbt` used to acquire
  a false extremum within 10⁻⁷ of a knot. Interpolate endpoint jets and
  check the whole interval. Dropping short edges indiscriminately can
  hide a genuine neighbouring extremum.
- For [spiral strips](FREEFORM_TO_DELIVERY.md#cut-a-spiral-across-multiple-turns)
  a narrow outline may fit on one face, yet an intersection can close
  around the support before clipping. Split the support for tracing.
  If a plane contains a chart generator, move the artificial cut away
  from that line. Collapsing every periodic rim interval to (0, 0)
  made repeated visits indistinguishable. Keep the source interval
  ranks where the boundary has a fixed start.
- When a rational span ends a few ulps inside a root box, differences
  between its clipped controls can round to zero. The regression is
  a spiral starting at 0 or a quarter turn, cut at Z = 4. Enclose
  directions over a larger interval for the uniqueness test while
  keeping the original root box, residual and orientation checks.
- Check the aligned skin too. A normal offset can add knots after
  the chart split was chosen. On the three joined axial pieces an
  extra U interval of 1.94 × 10⁻¹⁶ survived the native round trip.
  Open CASCADE rewrote adjacent controls to identical coordinates.
  Reimport then found a zero tangent with zero point residual.
  Reuse the coincident knot at the artificial boundary. Increasing
  the point tolerance cannot repair a collapsed derivative.
- For [folded bands](FREEFORM_TO_DELIVERY.md#join-winding-rims-through-multiple-crossings),
  collect extrema at joins too. Two individually monotone arcs may
  reverse direction exactly at their shared endpoint. A chart split
  there looked like touching trims on the weighted V case. Preserve
  traversal order, sort only the meridian hits and use the entire
  lifted extent for clipping, containment and display. The opening
  at (0.60, 0.15) tests a returning strip. Editing the number of
  holes changes selection keys, so pick the retained regions again.
- The [elliptic V seam](../../fixtures/kernel/elliptic-band.sheet-pair.json)
  can pair a constant-weight spline on one chart with weights differing
  by a few ulps on the next. Converting just one to a cubic trace
  changes the parameter of a nonuniform sequence of spans. It can fail
  sewing despite coincident geometry. Keep the rational stations at
  internal chart cuts. Leave edge comparison and closure checks intact.
- With the original folded `slot` recipe and a rewritten STEP of
  the taller unperforated part, `restore-sheet` rejected the wrong
  source without writing a scene. This negative comparison took
  about 53 seconds while the native tests ran. The partition search
  still has to rule out splits and merges. A face count mismatch
  alone is insufficient to reject a rewrite.
- For [another cut through a winding band](FREEFORM_TO_DELIVERY.md#cut-a-perforated-band-twice),
  keep the directed order even when U reverses. Clip a window and
  the occupied band together. A seam window needs copies on both
  sides of the drawing but has one name. Place the region button on
  retained material in a clipped chart. A point inside the unwrapped
  outline may land inside the other half of the window.
- Filling a window removes its active boundary, while its name remains
  in the input recipe. Skip those names when suggesting a new opening
  after a fill. After a division the retained loops start a new scope.
- For a complete transverse ruling section, a tile limit at constant
  U = 0 or 1 can only meet an endpoint. Inspect its controls before
  curve intersection. Numeric noise near the endpoint can otherwise
  force a full surface trace on every replay. Check actual trims and
  the midpoint before taking the complete section.
- A normalized knot can fall within rounding distance of a subdivision
  point. Reinserting a nearly coincident knot can leave zero control
  directions in the curve hit test or split a trim into microscopic
  spans. Reuse the existing knot and verify both lifted images.

- A seam can become a knot inside a STEP face without moving any
  material. If a whole-face comparison fails, [compare knot cells](FREEFORM_TO_DELIVERY.md#recovering-a-join-inside-a-face)
  and map the verified pairs back to the authors' original faces.
  Keep the original spatial edges. A parameter curve can have a
  different speed, so relocate a knot crossing in 3D before splitting
  the edge and its other use. Clip each knot line against the retained
  material. A full grid of rectangles would fill a hole. When a
  neighbour projects a vertex back onto a rational edge, check both
  ends against the original knots before normalizing the interval.
  A tiny extra span at a repeated knot broke eight reverse comparisons
  after an independent rewrite while all direct transfers passed.
- For a shared affine coordinate, choose each basis vector from the
  largest remaining chord deviation. On a placed eighth-degree seam
  after STEP rewriting, using two nearly parallel leading deviations
  amplified rounding enough to miss the common axis. Spatial subdivision
  then reported a cluster around one crossing. Keep the same tolerance
  and check the axis against every coefficient on both curves.
- Matching position and tangent across a seam does not imply one
  Bézier surface. In the [joined crown](FREEFORM_TO_DELIVERY.md#keeping-a-curvature-break)
  two different sets of vertices divide a real curvature break.
  Use positive-area pairs only to propose components. Require unique
  directed rims, verify each interior and recompute the same owners.
  The negative control changes just one span and preserves the join.
- Identical rails, corners and even the centre can hide an interior
  change. Recover transverse sections in local homogeneous coordinates.
  Normalize each section to the denominator on the starting rail before
  interpolating it. Check all children against the reconstructed net.
  See the [weighted replay](FREEFORM_TO_DELIVERY.md#rebuilding-the-interior-from-transverse-sections).
- Across a return the normal can turn past 90 degrees. Compare normals
  at corresponding points. Reuse the loft cell checks to distinguish a
  folded projection from a true self-intersection. For the placed return
  rotate the 3D nets of the caps too, leaving their 2D trims alone.
- A cubic chart can yield a higher-degree rational seam. A cubic root
  solver can miss the narrow overlap. Bound the homogeneous difference
  on the shared station interval. If the return has no linear station,
  try a supporting plane and verify its roots on both spatial curves.
- A face split can remove the parent net from both STEP files. Even
  the opposite rails can acquire different vertices. Recover their
  parameter widths from one-sided speeds and try the widest span.
  This proposes a common chart. Only accept after testing every
  child against it and matching all directed wires. A pole can move
  without changing the seam or its tangent. Check the [two-way
  grid replay](FREEFORM_TO_DELIVERY.md#recovering-faces-after-the-parent-surface-disappears)
  before relying on a recovered opening.
- Two cubic dividers can share thousands of tiny bounding boxes at
  tangency. Increasing the subdivision budget only moves the failure.
  Check for a common affine coordinate on all poles. Isolate the
  separation roots and stationary points in that coordinate, then
  check both 3D points. Exercise the two sides of contact as well as
  exact tangency. Only one side has an extra pair of material owners.

- A knot crossing can be invisible on a straight 3D trim. After a
  chart speed change, repeatedly halving the edge missed the derivative
  break in both integration and STEP parameter fitting. Use the same
  [spatial split station](FREEFORM_TO_DELIVERY.md#crossing-an-interior-knot-in-another-chart)
  and verify the two pieces. On a grid, pin only exterior boundaries.
  The same internal control row must serve both adjacent maps.
- Keep the longitude seam and both poles outside a spherical corner.
  A pole inside the trimmed triangle caused Open CASCADE to insert
  an approximate seam on rewrite. All 19 such solids passed its
  validity check but failed our edge-on-surface check on return.
  [Orient the sphere from the rim](FREEFORM_TO_DELIVERY.md#revising-a-rounded-corner-after-a-cut)
  and test both directions without loosening tolerances.
- Rebuild consecutive round profiles from the same sharp body. A
  shared endpoint changes the available span and the end derivative
  of the previous strip. Scaling its axial setback by the radius
  moves the trim off the adjacent round.
- A writer can [change both surface coordinates](FREEFORM_TO_DELIVERY.md#changing-both-surface-coordinates)
  while retaining every 3D edge. Interpolation only proposes a map.
  Verify orientation, the complete composed patch and each directed
  trim. A redundant knot removed by continuation and the final fit
  must share a single distance budget.
- A valid STEP solid in another reader can acquire a UV fit that
  exceeds our import tolerance when written back. For an edge with
  no exact inverse, retain the original time at every cubic split.
  Joining adaptive pieces at equal times can move a wall in the
  receiving program. Keep the spatial curve authoritative and run
  [the nine-size replay](../../scripts/verify_sheet_revisions.mbtx).
  When a picked opening closes, a drawing needs a new detail pick
  or explicit removal of that detail.

- [Linked editing](FREEFORM_TO_DELIVERY.md#edit-guides-and-configurations-in-the-workbench)
  has three distinct values. Keep the table for future edits, the
  active authored scene for exchange with dependencies and the
  resolved scene for native review. Hash the actual review files.
  A shared link can work on a copy and break the original that opens
  first. Resolve both before accepting the edit.
- A guide change affects the assembly and has no single occurrence
  ID. Compare all original bounds. Show the affected feature in
  review and preserve its guide number when localizing a conflict.
  The edge index in a suggestion is local to the picker. Replay the
  checked owner and start references.

- [Configuration rows with links](FREEFORM_TO_DELIVERY.md#size-a-linked-assembly)
  edit the original source, then resolve the edges. Saving only
  the evaluated scene loses dependencies. Keep the plate length
  separate from the shell's total length. Normal offsets on a slope
  can extend past both station planes.

- For [assembly guide links](FREEFORM_TO_DELIVERY.md#follow-an-edge-on-another-part)
  compose transforms from the outside in. Here `a.then(b).point(p)`
  means `a.point(b.point(p))`. Translation-only tests cannot detect
  the reversed order. Retain a nested rotation and a nonzero offset
  in the regression. Rebuild from the unmodified source, otherwise
  an edit can compound displacement or erase the link from drawings.

- Check [both closing ribbons](FREEFORM_TO_DELIVERY.md#contact-at-a-sleeve-opening)
  in the same pass as the fitted walls. At a radial join, changing
  every weight of one profile by a common factor can change the
  parameter speed along the same straight segment. Compare its
  directed endpoints and still prove separation of the interiors.

- In a [hollow handle](FREEFORM_TO_DELIVERY.md#first-contact-inside-a-hollow-handle),
  two inner walls can touch while both pass the distance check
  against the outer skin. Compare the complete ring of fitted
  offsets before sewing. Preserve the generated face owners in the
  diagnostic. To see the effect of the recess in a section, use
  Y = −2.5 mm. At −3 mm a change in bottom wall thickness alone
  can fill the cutting plane.

- When [both STEP copies have fitted edges](FREEFORM_TO_DELIVERY.md#comparing-two-fitted-step-bodies),
  one file may have no reusable analytic trim for the other. Keep each
  inverse local to its own support. Split the spatial span at the same
  times as the lift when crossing a knot. The rim, midlines and signed
  volume can all agree despite an interior change. Bound the complete
  rational difference on every common cell. Imported face numbers can
  identify a match but cannot reconstruct a missing thickness recipe.
  On dense fits check which integration direction failed before
  subdividing an already short edge.

- For [independently fitted STEP edges](FREEFORM_TO_DELIVERY.md#recovering-independently-fitted-edges),
  vary the knot clock as well as the control points. A writer can
  preserve the spatial locus and volume but introduce an out-of-tolerance
  UV fit. Inspect the lift before assigning a face. Never use the fit
  samples to grant a reference. When triangulating the pullback, clipping
  the last corner opposite a nearly straight chain can leave a fan with
  no valid diagonal. Prefer a wider remainder before retrying thin ears.
  Reuse the sewn part only inside the read transaction, keyed by the
  complete face list. Apply the placement through the compiler as usual.

- For [a drawing detail near an outline](FREEFORM_TO_DELIVERY.md#a-detail-near-the-edge-of-a-curved-part),
  reserve the half-width of the detail on the plan before placing
  dimensions. Render the PDF as well as checking the vector files.
  A valid PDF and DXF can both put a frame over a dimension value.

- For [slanted trims on coupled surfaces](FREEFORM_TO_DELIVERY.md#recovering-a-curved-trim-on-a-coupled-surface),
  include interior UV extrema. Recover the weight of the parameter
  curve before interpolating its poles. Check the entire lift before
  restricting a support. A STEP writer can also fit a cubic at a
  different speed. Compare both knot partitions in the file before
  converting a cubic to equal-time trace spans. Keep the sampled fit
  check local to import. A fit cannot establish face identity.

- On a [STEP copy with larger supports](FREEFORM_TO_DELIVERY.md#changing-the-support-beyond-the-trim),
  keep adjacent trims on the same chart during correspondence.
  Independent bounding boxes for oblique pieces can introduce false
  boundaries. A planar projection needs ordered control rows and
  separable weights. Use the complete oriented outer wire for a
  rectangular restriction of a coupled surface. Equal volume and
  even four identical edges can hide a changed interior.

- For [changed and subdivided trims](FREEFORM_TO_DELIVERY.md#changing-the-bend-and-the-partition-together),
  matching endpoints and tangents can hide a different interior. Check
  the complete homogeneous rows across a suspected split. A common
  weight multiplier cancels on each individual surface, yet it can
  change a blend when the two ends supply different rows. Normalize
  each complete support and UV curve before restricting its interval.
  Scaling each derivative row separately would change the end conditions.
  Check interior stations and volume even if both G2 reports pass.
  A new point in a smooth panel also changes its neighbouring cubics.
  Preserve the equal parameter spacing of the original interpolation.

- A [dense STEP file](FREEFORM_TO_DELIVERY.md#reopening-a-dense-insert)
  can parse and sew successfully, then fail at scene decoding or at
  native review. Measure the original file, canonical face payload
  and complete request separately. Preserve the ordinary scene limit
  on commands surrounding an imported body, including nested edits.
  Test a rewrite in the CLI and in the workbench.

- A [linked transition](FREEFORM_TO_DELIVERY.md#following-a-cut-on-a-solid)
  can be the only relation in an assembly. Check both ends before
  skipping regeneration on a design with no mates. Use relative pose
  and the current producer shape for invalidation. A sheet rim ordinal
  may resolve after a split but point at a different segment. For
  [named sheet edges](FREEFORM_TO_DELIVERY.md#following-a-trim-through-a-split)
  validate the current incident walls and resolve the directed UV path
  before using any ordinal. Draw physical edges for picking even when
  the solver uses a different segmentation. In legacy designs without
  a path require explicit picks when wire size changes. Check numeric
  index zero as a number, since host text defaults falsy values to "".
  When both ends use one face, their projected edges tie at every
  pointer position. Prioritize the active end and test a real tap.

- [Trim blends](FREEFORM_TO_DELIVERY.md#blend-independent-trim-edges)
  use the verified loop order. Reversing the interval changes traversal.
  Keep the transverse derivative on the same material side. Along a
  crease, use the retained cell both for construction and inspection.
  When a partial bowed interval has an oblique chord the end curves
  can move in both X and Y. A width-only area calculation then gives
  a false discrepancy. Compare the full Jacobian, the fitted offset
  and the STEP copy separately. A valid transition can still collide
  with a parent away from the seam.

- [Moving a meridian](FREEFORM_TO_DELIVERY.md#changing-the-partition-on-both-sides)
  can change every vertex of a rim. Split at a verified common point.
  Snap a projected station to an existing knot only when its parameter
  and 3D point agree. Do this for trim curves as well as support
  patches. A near-duplicate knot can collapse on restriction.
  Check the tangent plane before propagating a station. A transverse
  wall may touch a chart edge only on one side of the comparison.
  Match disconnected islands separately after removing unchanged faces.
  Distinguish a tangent extremum from two nearby crossings. Treating
  roundoff on either side as two roots produced a fictitious strip.
  Count incident faces on the same side of a coincident seam. A shared
  edge or endpoint by itself gives no positive-area correspondence.

- For [a divided wall](FREEFORM_TO_DELIVERY.md#recovering-an-opening-after-a-face-split),
  the last edge in one perimeter can start in the middle of its
  counterpart. Start at a shared vertex before splitting the longer
  segment. Recover connected groups before comparing staggered grids.
  A v2 row represents one pair, so count unique STEP indices per loop.
  A projective change of speed can change every interior weight.
  Check the full geometric progression in both directions, including
  the interior of each span. Matching the four sides misses a moved
  interior pole.

- A [wrapped opening](FREEFORM_TO_DELIVERY.md#moving-an-opening-across-a-periodic-seam)
  may touch a chart cut at a vertex or extremum. Move the chart cut,
  keep the loop's unwrapped parameters and leave internal seams
  unlabelled. A seam wall closes the wrong volume. Integrate each
  complete ray between knot breaks before refining. Subdividing
  the moving ray first made the off-centre slot fail to converge.
  STEP face positions changed 464 times across 28 external rewrites.
  Recompute the correspondence from the saved recipe and directed
  wires after any edit. A previously matched file can be stale.

- A valid STEP transfer can preserve the wrong offset to many digits.
  The [two-opening cover](FREEFORM_TO_DELIVERY.md#restoring-a-single-sheet-loop)
  differed from its ideal normal volume by up to 1.43 mm³ with a
  0.005 mm fit. Compare against the independent graph integral when
  changing the panel fit. Keep the UV curves in the editable recipe.
  Simplifying their 3D images to lines or arcs can change parameter
  speed. Use the paired curves in `Sheet::face` for same-parameter
  evaluation. Draw handles last so that an overlapping opening cannot
  hide the drag target needed to separate the two loops.

- A cylindrical seam crossing an open notch can turn two barrel
  fragments into three at 90° or 270°. At 155° and 180° the count
  stays the same but rotating a half-barrel witness loses the cut.
  Use the opposite operand to orient the connected support and check
  its actual rims. Run imported pairs in both orders. Handling only
  the cutter leaves the same four failures when cutting the shaft.
  Preserve the individual faces for subtraction and STEP. See
  the [seam trial](FREEFORM_TO_DELIVERY.md#moving-a-cylindrical-seam).
- [Selective cuts](../../cad/brep/material_regions.mbt) need the
  original chart of each operand before the Boolean splits a face.
  In the [clip](../../fixtures/geometry/clip.design.json), two pieces
  have the same projected area, XY centroid and volume. Retain both
  depths, offset the labels and paint all leaders under the text.
  Include only the geometry and the saved witnesses in the inspection
  cache. Read keep/cut flags from the current draft.
- A ruling on a linked loft can graze the infinite support plane
  beyond the trimmed face. A degree-one direction rules out a definite
  Hessian of the plane-gap numerator. Avoid sending such cells through
  isolated-point subdivision. Replay the browser's linked g1 width
  edit to 46 mm along with the two-crown tangency.
- Use separate local model prompts for choosing a sheet by g number
  and cutting a volume by region number. Mixing examples caused the
  model to exchange the arguments of “Keep region 1 on g2”. Check
  the selected values and the reopened body after the proposal.

- [Boundary choices](../../cad/brep/region_track.mbt) use directed
  rim intervals and closed-loop nesting. Keep fixed-point selections
  as a separate operation when reopening earlier designs. Check the
  pair before a downstream face tries to resolve the changed body.
  A partial repair belongs to the draft until explicitly confirmed.
- On the [displaced quartic](../../fixtures/kernel/follow-trim.scene.json)
  a Newton iteration from the cell centre converges to a peak instead
  of the saddle on the bisector. Check each proposed [divider](../../cad/brep/saddle.mbt)
  for stationary zeros before splitting. On a zero isocurve use the
  transverse derivative. Span parameters from `spans(lo,hi)` are
  relative to that interval. Map them to the full chart only once.
- In [mutual trim](../../cad/brep/sheet_regions.mbt), the centroid
  can lie in a hole or on the next saddle. Keep an interior witness
  with clearance. Check the order of the two heights and one-to-one
  ownership after an edit. Changing the first network must trigger
  that check even while the second network is off screen. Editing a
  saved design sets `create` to false. Check the first layer's `New`
  operation when deciding whether the pair can be selected.
- Splitting two touching holes can put an isocurve station inside a
  trace of the other cap. [Split both uses](../../cad/brep/roof_trim.mbt)
  before sewing. Reproduce with the exterior on the second sheet
  and U weights 1.5ⁱ. A single Gauss rule on a rational wall rim also
  changed the centroid under this reweighting. Compare moments as
  well as volume. With a small opening and weights 0.875ⁱ, opposite
  chord deviations across an inflection can make the display mesher
  bisect a sliver indefinitely. Check the spread of those deviations
  and exercise a full STEP readback at the default display density.
- A [four-way junction](../../cad/brep/saddle.mbt) can sit exactly on
  a bisection. Keep it inside one cell until all four exits are known.
  End each branch there. Two touching holes in the same face need a
  separating isocurve through both holes before sewing. Recheck both
  orders of common, union and the vertex link of the difference.
- When locating a [pinch](../../cad/brep/wall_saddle.mbt), a cylinder
  split into half turns can have different local X and Y axes at the
  seam. Compare its centre, axis, radius and material side. At a spline
  knot check the tangent directions on every incident span. Rotate the
  seam in the test to distinguish a seam artefact from zero thickness.
- Check the failure through the [scene compiler](../../cad/scene/compiler.mbt)
  and the workbench. If a producer has no polygon evaluator, propagate
  `NeedsBoundary` and keep the failing feature's exact diagnostic.
  Otherwise a useful pinch location can disappear behind a generic
  request to check geometry and camera settings. Exercise the recovery
  button too. The draft should keep the rejected value until edited.

- On a [folded lens](../../cad/scene/folded_bore_wbtest.mbt) a single
  height can hide the rear contact. Solve on both original charts and
  use the fitted edge only to bound the answer. If the two tangents
  project weakly or with opposite signs onto a chord, the cubic handles
  can reach the other branch. Subdivide before discarding the brackets.
  Exercise drilling both before and after the common operation.
- Two islands that meet at one point can be valid faces. Remove the
  shared vertex while walking the rings, then check nesting. A hole
  touching its outer wire needs a separating isocurve. A disconnected
  vertex link in the **solid** still invalidates the result.
- STEP pullback of the short edges on the cubic union can leave one
  off-line vertex or a tiny [four-point ring](../../cad/brep/datum_wbtest.mbt).
  Keep an off-line vertex for the rest of the fan. The turn is an area,
  so scale its retry tolerance with the square of the remaining span.
  Check the display mesh after reading both STEP versions.

- In the [inclined bore](../../cad/scene/tilted_wbtest.mbt), the midpoint
  of a short arc can still fall within seam tolerance. Check both
  quarter points and resolve the signed area of the curved UV loop.
  Reversing the operands once split the same trace into 128 cubics
  on one face and 129 on the other. Share the three-surface station
  and snap to an existing breakpoint within tolerance before splitting.
  Check knot insertion and operand reversal together.

- For a [slot tangent to a roof intersection](../../cad/scene/recut_wbtest.mbt),
  project both fitted endpoints onto the original wall before
  restricting the two heights. A plane offset of about 2 × 10⁻¹³ mm
  lost the double root. Open CASCADE accepted the STEP file but
  the rewrite exposed a missing vertex on readback. Check both
  directions. At a shared rim endpoint use the same vertex for
  both ray crossings or a last-bit mismatch can invert containment.

- A fitted intersection can move its midpoint or change its cubic
  spans while a selected point stays on it. Compare the tangent at
  the saved point on the two supports. Keep the midpoint frame for
  ordinary datums and earlier saved directions. Use a serialized
  pick in tests. Producer-only history can legitimately classify
  two arcs of the same loop as ambiguous even on an exact restore.

- For partially overlapping pads, each side of the overlap belongs
  to one or both inputs. Carry wall ownership from the actual limit.
  Match heights on vertical posts before stitching. A regular
  intersection tangent to a trim can leave either an isolated
  boundary point or two branches inside the retained region.
  Check the inward derivative and curvature along the trim.
- A through cut can detach an entire lens. A STEP reader can then
  return two products. Check each shell and sum all volumes. The
  [overlap tests](../../cad/scene/roof_window_wbtest.mbt) would lose
  0.04π mm³ by looking only at the first item.
- At high display density a valid small fan in UV can have every
  ear below a fixed area threshold. If a full pass stalls, scale the
  turn threshold by the remaining span. Preserve edge samples and the
  engineering trim. Repeat the readback at multiple display densities.

- Independent surface parameters can hide a complete closed loop
  between samples despite apparently stable gradients. Keep the
  [pocket](../../fixtures/kernel/independent-pocket.scene.json)
  as a two-edge section. Bound both control hulls and derivative
  signs before terminating a cell. A straight crossing at the
  centre can otherwise lie on the next divider and look singular.
  Check off-centre extrema too. The [inclined bore](../../cad/scene/tilted_wbtest.mbt)
  is tangent at u = 1/2 and v = 4/7. Moving that divider can put
  another extremum on v = 4/9. Test every proposed divider. At the
  resulting narrow cusp scale the remaining material distance by
  the UV span and the turn threshold by its square.
  Check the tilted charts, two disjoint loops, partial windows and
  [collapse and restoration](../../cad/scene/independent_pocket_wbtest.mbt).
- One-sided control heights can still give zero clearance at a
  repeated interior knot. A [pair of network pads](../../fixtures/geometry/contact.design.json)
  touches exactly at the centre. Check interior knot spans even
  when all four corners are strictly separated. A pinched cut
  needs a refusal while intersection retains the lower roof.
  [Tests](../../cad/brep/sheet_contact_wbtest.mbt) cover both
  operand orders and a separate branch during loop collapse.
- A change of parameter speed can move the split vertices of a
  closed trace. Compare both analytic supports, volume and topology
  across algorithms. Require byte replay within the same revision
  sequence. The [rational cut](../../fixtures/kernel/trimmed-pair.scene.json)
  exercises this distinction.

- A shared edge can be V0 on one face and U1 on the other, with
  reversed parameters even when both STEP faces are positive.
  Recover the correspondence from the two charts and compare the
  whole rational rail. Rebuild both uses of changed side trims.
  [The roof case](../../cad/scene/match_face_wbtest.mbt) also catches
  confusing zero curvature difference with tangency and forgetting
  the change of integration variable when rescaling a tangent.
- At unit scale the cubic and quintic in the [three-panel blend](../../fixtures/geometry/band.step)
  have identical integrated volume. Also check height away from the
  midpoint and both end curvatures. Use unequal scales to catch
  swapped references, including when the first edge is V1.

- A double root on a subdivision edge need not be a singular
  surface intersection. The [grazing cases](../../cad/scene/grazing_wbtest.mbt)
  include a regular circle touching y = 5.25. Test each internal
  quadratic edge's extremum before subdividing a regular cell again.
- A small height residual near tangency can hide a large radial
  error. Bound the first UV correction after lifting it through the
  surface derivatives. Check the [off-centre quadratic](../../cad/scene/grazing_wbtest.mbt)
  by radius and edge incidence even if its volume looks unchanged.
- Two curved charts may fail to intersect accurately beyond the
  stock. On retry, remove only parameter strips whose entire control
  hull lies outside one bounding plane. Cropping the working chart
  must preserve the full parent surface on the resulting face.
- When one support of an offset ridge is planar, trace in the
  curved chart. Extrapolating its boundary tangents across an
  oversized plane can fail the section fit outside the stock.
  Verify both face orders with the [curved wing](../../fixtures/kernel/mixed-curved.scene.json).
- For a mixed ridge and valley the sign of a single edge does not
  select the whole roof. Preserve the sign for each pair of supports.
  At an intersection both incident leaves must still contribute
  after combining their subtrees. Testing only the final height can
  add a buried edge. See the [two opposite junctions](../../cad/scene/mixed_seams_wbtest.mbt).
- The face label for a simple imported STEP plane can end at the
  entity number, as in `step/228` on the [mixed stock](../../fixtures/geometry/mixed.step).
  Do not assume the suffix used for a split cylinder.
- A guide can introduce a knot on just two walls, both far from
  wall zero. Seed the transport frames from every wall and the path.
  Keep the authored station when chord normalization gives the same
  parameter within roundoff. See the [remote corner check](../../cad/scene/guided_spine_wbtest.mbt).
- Path loft handles live in the sketch. Resolve the local vertex to
  the corresponding seam index before finding both transported walls
  by source. Comparing a sketch point to the world-space endpoints
  only worked when the path started at the origin with a vertical tangent.
- When one loft guide gains a midpoint, give all guides the same
  interval partition. Evaluate unchanged natural cubics at their own
  midpoints. Otherwise neighbouring Gordon surfaces can represent
  the same curve with different trim spans and fail stitching at
  the next corner. Keep the [unequal-profile tests](../../ui/rabbita-moonmold/browser/workbench_design_parametric/guided_loft_wbtest.mbt).
- A borrowed loft section depends on the solved source trims and
  whether the sketch is still usable. Include both when checking
  the local cache. The layer's own snapshot alone cannot detect a
  moved source vertex. Copy the nested outlines before pointer edits.

- A split from bisection can land one floating-point step away from
  a repeated spline knot. The tiny extra span can pass volume and
  STEP export checks while its repeated UV samples break preview.
  In `roof_split` use the shared knot when the two evaluated supports
  agree with the root within tolerance. Keep the parent surfaces
  under the trims so a later shell can move the ridge. Check both
  mesh densities and the editable [ridge](../../fixtures/geometry/ridge.design.json)
  before changing this path. Dropping samples on only one side of
  the seam can open the mesh.

- Changes in `cad/brep` alone can stale the editor and its generated
  test bundle. The folded-chart change affected both
  `ui/workbench/design/parametric.mjs` and
  `adapter/design-studio.test.mjs`. Run `npm run generate` and
  `npm run check:generated` after the last kernel edit, before
  running the adapter and browser tests.

- A converged curve/surface solve can hide the second trim event
  inside the same parameter box. On two unit-radius bends separated
  by (1.599, 1.2) mm, this lost two of four endpoints. Bound the
  direction triples before accepting a single root. Keep internal
  chart seams out of the authored edge list. See the
  [folded section checks](FREEFORM_TO_DELIVERY.md#surface-contacts).

- A positive volume and consistently oriented station loops can still
  enclose a pinch, a crossing notch or a wall through the start cap.
  Check the fitted cells before stitching. Reversing a taper should
  exchange the offending cap. For weighted sections compare the rail
  parameterizations between stations, even if every endpoint agrees.
  Keep the [paired examples](FREEFORM_TO_DELIVERY.md#wall-and-cap-clearance)
  in the scene tests.

- A failure to bridge a hole on a STEP import can come from the UV
  chart of a periodic wall. Inspect the support and the full rings
  first. For the AP203 plug, two independent circular rims used
  different start angles. Sorting planar loops had no effect. Keep a
  full circle's existing start if a second edge fixes its seam vertex.

- Test the output of a second STEP writer. A local round trip
  misses closed plane p-curves used by Open CASCADE for bounded
  conics. Preserve the distinction between a closed support and a
  closed 3D edge. The four affected AP214 rewrites are recorded in
  [the exchange checks](FREEFORM_TO_DELIVERY.md#independent-step-rewrite).

- The middle pole of a rational quadrant sits outside the circle.
  An initial overlap between sweep hulls may be spurious. Restrict
  the profile spans before rejecting a near pass and check both
  signs of the rise on the overpass fixture.

- Opening a sleeve deletes the selected end face. A drawing detail
  attached to `handle/start` should fail. Resolve the intended rim
  against the finished part, for example `hollow/start/handle/wall/0`.
  Preserve that reference on subsequent path and wall edits.

- Scaling each rational curve to agree at its first crossing does
  not make its denominator agree at other stations. Interpolate the
  Euclidean Gordon sum over common denominators in both directions.
  Check the interior and tangents between crossings, including two
  rails with different weights and an extra knot in only one rail.

- When adjacent shell openings share an edge, shifted rim segments
  can overlap over only part of their length. Split at both sets of
  endpoints and cancel opposed intervals before tracing the rim.
  Opening five box faces leaves a plate. Its opposite opening has
  no rim and must not generate a zero-area face.

- On a nonuniform rational edge, split support checks and integration
  at the actual knots. Equal subdivisions can miss a short span. When
  projecting a detail, a bounding-box centre can lie in empty space on
  a channel or bent rail. Anchor to a resolved pick or visible feature.
  DXF readers may silently repair a missing LTYPE table handle. Require
  a clean audit of the original files.

- A swept cubic can cross its chord exactly at the midpoint. An
  interior chord spanning an inflection then escapes a midpoint-only
  test and the adjacent triangles keep subdividing. Use identical
  quarter probes for boundary and interior chord tests.

- Run live browser tests after `moon test --target all` releases the
  build directory. Native preview starts a release build and can
  queue behind the test runner while Chrome waits at "Opening editable
  source". Check for a pending build before changing UI timeouts.
- A passing UI test count can include four skipped host bridges. Run
  the retained-scene, material-controls, delivery-reader and
  brief-controls adapter tests with their respective
  `MOONMOLD_{RETAINED,MATERIAL,READER,BRIEF}_EVIDENCE_DIR` directories.
  Pass the contents of `snapshots.json`, `snapshots.json`,
  `http-snapshots.json` and `mm/host-brief-ui-bridge.json` as the
  corresponding `_HOST_FIXTURE` variables and check all four PASS
  lines. The brief bridge also accepts the cm and m snapshots.

- The clipped crown needs a named clipping tool. Its merged bottom
  inherits both producers in order. Rebind that opening from the
  evaluated catalog before shelling. Keep anonymous picks rejected.
- Split trimmed integration rays at interior knots. Otherwise the
  quadrature can keep bisecting the transverse direction at each
  derivative break. For the display mesh, refine the longest eligible
  chord first. Selecting the highest sagitta alone can alternate between
  two sides of a thin triangle until STEP reopening hits the depth limit.

- [Construction through delivery](FREEFORM_TO_DELIVERY.md). After
  splitting a NURBS curve, read the next break from the normalized
  remainder. Recomputing it from the original stations can insert
  a second nearly identical knot and make a valid sweep fail.
  Test a multi-span centreline with twist and unequal end scales.
- Keep the requested spine fit in mm separate from the residual of
  the trim on the generated surface. A small trim error says nothing
  about the distance of an intermediate section to the design path.

- [Freeform trims](FREEFORM_TRIMMING.md) use the same space curve on
  both faces. Keep one owner when a section lies on a subdivision line.
  Otherwise a two-branch section can appear to fork. Split the floor
  when a pad wall splits, even if its bottom edge remains straight.
- A clipped crown can lose its global maximum. For dimensions include
  surviving trim extrema and stationary points inside the actual domain.
  Check the 3 mm top of `fixtures/kernel/trimmed-crown.scene.json`.
  The full support still reaches 3.6875 mm. Validate the weighted pair
  through STEP too. Its two incident surfaces have different UV maps.

- A control hull is a conservative rejection box. It is too loose
  for dimensioning. The weighted-pad fixture has a pole at Z = 11
  and a maximum at Z = 3.6875. Refine the hull against an on-surface
  witness for directional extents. Keep the remaining upper bound
  when refinement is exhausted.
- Finish the native release build and wait for root tests to release
  the Moon lock before the browser suite. Editing shared kernel files
  during a run can force compilation during a timed preview.

- Weighted isocurves can trace a straight edge at nonuniform speed.
  A midpoint in parameter space can lie far from the arithmetic
  midpoint of the edge. Share one edge path and invert its samples
  when laying out the spline grid. Never use a full knot rectangle
  for a partially trimmed face.

- [Milestones and evidence](EXACT_GEOMETRY.md). Validate revolution
  sector counts before removing density from the analytic cache key.
  The STEP and live builders share that key.
- A rail can fold back through an earlier span with every miter locally
  valid. An edge in the wall plane has no isolated plane roots. Check
  intersections in the wall chart too.
- The saved draft example offsets a discretized cubic. Its STEP faces
  describe the declared polygon exactly. Preserve the editable curve
  in the journal and do not reconstruct a smooth offset from STEP.

## Topology repair

- [v22 rules and examples](TOPOLOGY_REPAIR.md). A catalog cannot
  check a trim. Use the evaluated body at the consumer's own prefix
  for a witnessed pick. A restricted pick still needs proof after
  every other sibling has disappeared. Sort order can change when a
  subdivision suffix is appended. Preserve the original edge sense.
- Apply explicit replacements in a single revision. Two mates can
  lose their supports together. Solving them one at a time can reject
  the first because the second still has a stale locator.
- A through opening crossing a rail changes wire count. Keep the two
  original wall charts when reconstructing the tool. The scene
  Cylinder takes diameters while the kernel frustum takes radii.
  A Ø2 bore centred 4 mm from the edge just touches an R3 rail. Use
  Ø4 for the transverse intersection regression.
- In the independent STEP check use adaptive volume integration.
  Default quadrature differed by 0.0024 mm³ on the bore. Adaptive
  integration agreed within 0.000001 mm³ on all three cases.

## Editable STEP

- [Supported files and readback](MODELING_ROADMAP.md#5-editable-step-in-v21).
  A full periodic wall can repeat the same edge twice. Split the seam
  and both cap curves together. Preserve face-bound orientation
  independently from the surface sense. Test the external plate as
  well as the MoonMold writer, which already emits two charts.
- Count occurrences after resolving the representation graph. The
  two-plate fixture has one definition and two placements. Retain STEP
  text in the design and return fresh objects from any parse cache.
- The layout input handles JSON and STEP. Dispatch Part 21 before the
  JSON parser. After changing the native kernel, warm the release build
  before timing an interactive trial. A first compile can outlast the
  UI test timeout.

## Timeline

- [Changes](../EDITABLE_DESIGN.md#model-timeline) shows the selected
  occurrence at the current head. Do not submit an old journal action
  as the editable definition. A stock parameter may be driven. Its
  editable input lives under Constraints. The journal does not store
  redo state, and a single jump can skip several restorable prefixes.
- The download controls belong to Model. After opening a mate or
  feature from Changes, return to Model for the scene download.

## Edge treatments

- [Scope](MODELING_ROADMAP.md#3-named-edge-treatments-in-v20). Remap
  secondary edges on duplication and again at the native part boundary.
  A circular edge can name just half of a complete rim. Grow the seam
  before rebuilding the cap. A projected oblique cut needs an ellipse.
- A transformed support under a fillet can move its local datum. Apply
  the edit about the selected pivot and replay the original treatment
  steps. Keep the previous body when the new rails cannot meet.

## Solid clearance

- An unconnected pair at its imported locations can have a positive
  gap while a proposed rigid mate aligns both origins. Check the actual
  placements before solving any new mate. The plate pair trial must
  switch from an 8 mm gap to 6898.407 mm³ interference and back,
  without applying a revision.

- [Implementation and evidence](MODELING_ROADMAP.md#2-solid-clearance).
  Use the regenerated local shape for each occurrence before placement.
  A motion sample can change a driven dimension. Caching by id alone
  can report yesterday's bore diameter with today's shaft location.
- A shared edge or tangent point has no stitchable volume. Keep a
  separate contact result. A failed Boolean alone proves nothing about
  separation. Check the stand for 104 resolved comparisons and 0.5 mm.

## Shared regions

- [Roadmap](MODELING_ROADMAP.md). Resolve the producer from the current
  prefix. A changed internal curve can leave the outer extrusion identical.
  Cache by solved sketch inputs as well as solid and placement. A consumer
  must never serialize a second copy of the defining points and rules.
- The canvas fits a new sketch after switching layers. Tap the actual
  circle in the touch trial. Its centre need not be the viewport centre.

## Direct modeling

- [Plan, limits and tests](DIRECT_MODELING.md). A face edit consumes the
  complete preceding solid. Remap both named faces on copy. Check their
  occurrence before lowering to `part`. A v17 sketch can precede a v18
  face edit, so scan the entire stack for the required version.
- Use one transverse frame for both halves of a periodic wall. A frame
  tied to the selected seam can reverse the same move on the other half.
- A positive volume and a sewn shell can still hide a blind floor that
  crosses the back of the stock. Check nonincident faces. For a parallel
  breakthrough, rebuild the cut so the new exit belongs to the back face.
- With local Ollama available, add `MOONMOLD_FACE_AI=1` to the geometry
  browser trial to check a suggested offset through approval and save.

## Sketch constraints and region modeling

- [Plan, semantics and checks](SKETCH_REGIONS.md). Keep the authored
  sketch, its solved coordinates and the selected material separate.
  Never save canvas tessellation or normalize a free variable to its
  solved value during replay. Reject a coordinate with two drivers.
- At a tangent junction, order outgoing edges by direction then signed
  curvature. Remove bridges before assigning inner loops. A single
  line joining two nested circles must leave a hole in the annulus.
- Keep the view paired with the accepted section. An invalid rule can
  evict a live solve. Undo or removal must restore the cells as well
  as the solid. Check that the touch sketch reports 452.389 mm² again.
- Build `cmd/native_cad` in native release mode before the geometry
  browser trial. Run it apart from cold multi-target builds. The
  browser timeout includes local compilation when the binary is cold.

## Associative parametric modeling

- [Plan and verification](ASSOCIATIVE_MODELING.md). Use the local prefix
  for local names and the regenerated shape plus relative placement for
  peers. Check both placement and geometry edges in the same traversal.
  A stock edit alone can change another part even without a mate.
- The picked boss starts 0.01 mm inside the face. Switching that default
  to a blind hole must start at the face and point inward. A render can
  hide the resulting skin. Test a ray down the bore and the removed volume.
- Derive next-face rays and inclined limits from the analytic profile
  bounds. The number of plotted arc samples must never change a stop.
- Scan every layer for the minimum edition. A topology anchor on the
  first layer can precede a v16 link. In the wire format a present
  optional hole axis is wrapped once at `profile.2.0`. Retarget local
  occurrences when copying and leave external occurrences unchanged.

## Topology-native modeling

- [Plan and verification](TOPOLOGY_MODELING.md). Workplanes read the
  exact prefix. Resolving against the final body introduces a cycle and
  can bind the feature to its own cut. Mate ends read regenerated parts
  in local coordinates before composing occurrence placement.
- A cap triangle can have all three corners on the cylinder too. Test
  the lifted centre against trim interiors and exclude borders. Treat a
  matching viewport triangle as a suggestion requiring confirmation.
- On duplicate, rewrite the occurrence inside each local support as well
  as the geometry id. Keep external mate references and the original
  part untouched. v15 detection must cover both mate ends and all layers.
- The nested UI workspace now includes the repository root. Moon emits
  module-qualified paths under its build directory. Keep the generator
  and bootstrap manifest in sync. A stale unqualified build can mask a
  bad path. Run the JS workspace checks from `ui/rabbita-moonmold`.

## Surface Booleans

- [Plan, tests and independent checks](SURFACE_BOOLEAN.md). Use the
  unequal cross drill to exercise the general path. Equal radii on
  intersecting axes take a different analytical path and change the
  branch topology. Retain explicit ambiguity across this transition.
- A seam may survive in several pieces with the same direction. Use
  incident producer sets at both ends. Include the other operand when
  naming a split island so reordering independent cuts keeps the names.
- Two curved patches with identical boundary vertices can have different
  interiors. Give interior chords face-local vertices. Respect the
  sagitta of shared boundary samples when refining lifted triangles.
- Use chord-length STEP knots for adaptive spans. Reader mass integrals
  can vary with parameterization. Check a separate section integral and
  repeat readback. The four-part surface fixture needs a mesh size fine
  enough to resolve its small holes (`-clmax 0.45` with Gmsh 4.15.2).

## Boundary kernel

- [Plan and measured results](BREP_KERNEL.md). Preserve curve ids and authored
  trims at the sketch boundary. Sampling loses producer and curve information.
  Use native v3 for section histories and named feature tools.
- Box uses its minimum corner. Rounded uses its XY centre. Rebase the latter
  once in lowering. Check all four driven holes against the stock centroid
  and analytic volume, including when display quality changes.
- A ray at a semicircle seam can meet endpoints a few ulps apart. Classify
  coincident endpoint heights consistently. When bridging several holes
  the same vertex may occur twice on the stitched contour. Check the local
  sector at the chosen visit as well as segment visibility.
- Keep meridian and cap splits identical at a pole. Diagonalize conjugate
  radii before writing elliptical STEP curves. Include interior extrema of
  turned surfaces in world bounds.
- A depth event on an inner wire must not renumber or split unchanged
  exterior walls. Paired seams can meet exactly the same faces. Preserve
  the full reference including its seam signatures. Check the cross-drill
  fixture in both operand orders when changing intersection naming.
- Build the release CLI before timed browser flows. Concurrent source edits
  trigger recompilation and lock contention during preview.
- In the large reference-path download test, the loopback server and
  client share a busy event loop. Reusing an expired idle connection can
  reset the next POST. Keep one request per socket in that fixture.

## Design compiler

- [Architecture and checks](DESIGN_COMPILER.md). A sketch system uses v14.
  Update the shared design edition lookup and action minimum together.
  Replay and continuation must carry the same version as the source.
- The form and pointer handlers mutate arrays in place. Freeze knots, top
  sections, rail paths and equation arrays at query commit. Advance the
  section snapshot only after every dependent section succeeds. Rebuild
  stock-driven profiles after their inputs resolve.
- Register numbers are generation-local. Remap operands before reuse.
  Keep counts outside the delivery files. A worker is reusable only in
  the same workspace with the same binary digest. A cancelled process
  cannot serve a later preview.
- Compare OpenCASCADE solid mass properties with analytic volume. A coarse
  tetrahedral mesh gives visibly different values for circular holes.
  Share the boundary between scene and STEP targets. A mesh cannot restore the
  authored analytic curve or the released sketch dimensions.
- The repository demo commands can report an idempotent no-op. Use fresh
  output directories to exercise the current native compiler.

## General parametric geometry

- [Walkthrough](../EDITABLE_DESIGN.md#draw-a-profile-solid) and
  [contract](GENERAL_GEOMETRY_PLAN.md). An unconstrained profile requires
  at least v13. An authored profile scene uses native v3. Preserve the outer
  occurrence Move or Transform when checking a local cutting plane.
- Keep the seed separate from the regenerated result. Rebuild after
  stock and mate drives. Copying the geometry record also copies its
  target id, so rebind it to the new occurrence before editing. A
  retired vertex cannot become the anchor for an unrelated redraw.
- Keep the sketch on a failed native preview. An empty intersection
  can pass local section checks and fail only when both solids meet.
  Restore the submitted action against the last applied definition.
- In browser trials wait for redo and save the resulting head before
  leaving. Back during an active calculation cancels that calculation.
  Wait for the old studio to detach before reopening a downloaded file.
  Use `MOONMOLD_GEOMETRY_TRIAL=1` for the profile workflow.

## AI design orchestration

- [Walkthrough](../EDITABLE_DESIGN.md#plan-a-design-with-moonclaw) and
  [contract](ORCHESTRATION_PLAN.md). The first change must upgrade the
  envelope to v12 as well as select the version. Test a fresh scene,
  chapter, schema downgrade and ordinary native edit after reopening.
- Use an isolated MoonClaw with text-only support. Its sandbox requires
  a canonical workspace and a 32-character instance id. A daemon can
  publish a port before rejecting the first request for invalid configuration.
  The older 0.1.4 binary in some installations lacks this transport.
- Sample numeric plans leaked their dimensions into unrelated briefs.
  Use symbolic arguments, keep corner patterns as one step and return
  questions without accepting partial geometry. Text inference can still
  omit requested details. Run the real trial separately from compiler tests.
- A MoonProj task reference is optional. The MoonBit JSON codec omits
  an absent field. Explicit null does not round-trip here. Project identity
  is a user-supplied reference, never proof of acceptance.

## General assembly and mates

- [Walkthrough](../EDITABLE_DESIGN.md#connect-parts-with-mates) and
  [contract](MATES_PLAN.md). The occurrence frame owns the rigid pose.
  Keep local stock and features unchanged when turning a joint. The old
  native scene projection wrote only Move and lost orientation. Emit
  Transform for rotated frames and project picked triangles back into
  part coordinates. World-axis grips do not describe rotated stock.
- Never compound a rotation on top of a previous preview. Recompute
  from the parent frame and the inverse local attachment. Evaluate after
  feature regeneration too. Preserve orientation on duplicate and release.
- Stock boxes flag even an intentional shaft passing through a hole.
  Report nominal through-bore matches separately. The 13 samples compare
  moving and stationary stock. Never promote them to a clearance verdict.
- The stand fixture uses ordinary v11 actions. Its 89 mm base leaves
  room for both uprights around a 65 mm tray. Verify the post footprints
  on the base as well as the width and hinge centre.

## In-context modeling

- [Walkthrough](../EDITABLE_DESIGN.md#edit-a-part-in-context) and
  [plan and checks](IN_CONTEXT_PLAN.md). Derive member snapshots from
  the assembly and current trees. Serializing a snapshot into each
  member edit would create conflicting sources of truth on replay.
  A generated step keeps its id even if a local corner treatment goes
  before it. Compute ownership from the generated tree.
- A through cut on a shell reaches the opposite wall. Use a pocket
  driven by wall thickness for one port. Check volume and placement.
  Topology counts alone cannot tell which walls were cut.
- A cylinder origin lies on its axis. Convert to stock minimum before
  projecting. Apply offsets in world coordinates before converting to
  the signed sketch anchor. The Constraints tab has no active sketch.
  Follow the reference target there or side edits show the top face.
- Keep `memberFeatures` behind v10. Validate driven values on replay.
  The browser test blocks both inference endpoints while reopening.

## AI-native assembly

- [Walkthrough](../EDITABLE_DESIGN.md#create-a-linked-assembly) and
  [implementation and verification](ASSEMBLY_PLAN.md). Inference only
  fills the form. Keep the two model vocabularies for single parts and
  assemblies separate. A missing-size reply contained both an empty
  enclosure instruction and a question. Give the question precedence.
- The first canvas parameter has numeric field 0. The host text helper
  maps zero to an empty string. Convert the field directly to a string
  when mapping grips, or a width edit will be rejected as a detached edit.
- Occurrence order can change. Resolve from the allocated ids and current
  definitions. Derive the four centres from the drill sketch. Keep the
  case floor intact. The top view can hide the posts under the cover.
  **Inside** operates on viewer visibility only.
- The assembly Chrome test uses the same real operator, native backend
  and local Ollama as the part workflow. Journal and compiler tests
  exercise replay without a provider.

## Reference path test observation

- The high-count reference path UI test twice found no download link in
  a full adapter run. The isolated test and a subsequent full run passed.
  Cause unconfirmed. The assertion now includes the page's path status
  for diagnosis. Keep the original size and exact-byte assertions.

## Dimensional constraints

- [User workflow](../EDITABLE_DESIGN.md#drive-a-part-with-constraints)
  and [implementation notes](CONSTRAINT_PLAN.md). Edit the nested MoonBit
  package, regenerate and check the generated modules. The existing
  parametric and AI Chrome tests now cover the new workflows.
- The original fit regression produced a valid shell with a 76 × 46 × 28
  cavity for an 80 × 50 × 30 item. Keep external dimensions and payload
  dimensions distinct. Test both requests against the real model. A local
  model may repeat the wall thickness for a missing clearance. Show the
  inferred inputs before native preview.
- Restrict the fit prompt to creation. Reusing it for face additions made
  the local model omit both centre offsets on an unrelated hole request.
  Keep the item edit vocabulary small and check the resulting graph.
- Preserve the pre-edit tree once per numeric group. Direct edits to a
  driven field must fail. Editing a source must update every downstream
  field. Verify resolved values on replay before building the native solid.
  Omit empty rules on the wire to preserve v6 and v7 hashes.
- A sketch's stored offset depends on its datum. Convert via the common
  face extent for alignment, including a negative sign on the far edge.
  Equal anchors cancel the shared extent dependency.
- MoonBit failures may include a location before `FAILED:`. Translate
  the reason without exposing that path in the workbench.

## AI modeling

- [User walkthrough](../EDITABLE_DESIGN.md#describe-a-part-or-a-change)
  and [plan, contract and checks](AI_MODELING_PLAN.md). The inference
  test uses real local Ollama and is opt-in. Keep deterministic compiler
  and journal tests runnable without a model.
- In structured generation, requiring a question first made the 4B model
  ask for dimensions already supplied. Keep steps required and the question
  optional. Any nonempty question takes precedence over partial steps.
- The max edge convention is extent minus offset. The rear bracket pad
  needs a **positive** half-thickness inset. A negative value puts its
  footprint outside the face.
- A new part and its tree share one revision. Resolve the new id against
  the candidate state for review. Rebuild both actions if the user edits
  the proposed stock. Regenerate revised descriptions from the applied
  state to avoid duplicating the preview's features.
- A brief and its resolved dimensions can contain identical text. Locate
  the feature row by its pattern or target when asserting the preview.

## Parametric feature histories

- [Plate walkthrough](../EDITABLE_DESIGN.md#build-a-plate-with-linked-holes)
  and [implementation notes](PARAMETRIC_PLAN.md). Edit
  `ui/rabbita-moonmold/browser/workbench_design_parametric/` and regenerate
  the browser modules. Run `moon test browser/workbench_design_parametric --target js`
  in the nested module. Run `node --test adapter/design-studio.test.mjs`
  and `node --test tests/parametric-browser.test.mjs` in the root.
- Box coordinates begin at the lower corner. Rounded prisms and cylinders
  are XY-centred. Translating the rounded stock by half its width and
  depth keeps the existing placement and edge references fixed. The
  sketch always uses a lower-left datum even on a cylinder end.
- Clone trees before applying numeric edits. Sharing the journal action
  would mutate an earlier revision's hash input. Regenerate after the
  whole numeric group so paired cylinder diameters can change together.
  Base grips follow the stock. Measurements and simulation eligibility
  follow the actual generated solid.
- The Front view button is available during geometry validation. Wait for
  the confirmed part tools before picking. In the front view, the centre
  of the canvas can be covered by a resize grip.

## Static force studies

- [Workflow](../EDITABLE_DESIGN.md#compare-static-loads) and
  [phase results](FORCE_PLAN.md). The operator home serves the workbench
  directly. The separate Vite build serves the semantic operations surface.
  Run `node --test tests/force-browser.test.mjs` with Playwright and Chrome
  to exercise actual workbench assets, including the worker.
- Edit `ui/rabbita-moonmold/browser/workbench_design_force` and its
  `_worker` peer, then run `npm run generate` and `npm run check:generated`.
  Keep the force scale fixed through pointer movement. Renormalizing on each
  move causes the tip to slip away from the pointer.
- `moonmold.force-design.v1` wraps the original journal as `design` and
  confirmed inputs as `studies`. Plain journals keep their existing schema.
  Verify historical geometry against its own journal prefix. The current
  height can differ intentionally. Recompute the earlier field before
  comparison. Avoid saving or reusing a field as model geometry.
- `ui/workbench/design/moonmoon-force-v1.mjs` is a standalone Apache-2.0
  release of [MoonMoon 68a584db](https://github.com/vectie/moonmoon/commit/68a584db0f721e43c1fbf1617c662b697b572964).
  SHA-256 is `7dee5e93a830a4667eb39f4159fdac72674984ffdf40ded11883f62973cd76c1`.
  Its license is adjacent. The worker exchanges serialized
  `moonsuite.force-case.v1` and `moonmoon.force-result.v1`. For an update,
  use the [release recipe](https://github.com/vectie/moonmoon/blob/5108eb7b72e141e9f95ced15d7f8dfff37cdd7d8/docs/FORCE.md#browser-release),
  install just the compiled artifact and license, update the digest and
  compare a Chrome export to a native CLI replay. No sibling checkout or
  network access is needed at runtime.

## Factory 01

- [Workcell generation](../FACTORY_01.md) uses board-top centres in a floor
  frame. Convert top-left PCB coordinates before applying the world offset.
  The T2 Rev N Edge.Cuts depth is 111.5 mm. The 113 mm metadata value would
  misplace holes. R01 bores share the specified pitch but their centre is
  0.5 mm off the carrier centre. Locate the nest from the drill pattern.
- Preserve station IDs when changing a workcell. Changing the tray coordinates
  needs fresh geometry even if the layout label is unchanged. The populated
  cup check is a separate obstruction test. A green bare-board result gives
  no authority to handle a populated unit. Only the native scene carries the
  presentation guides. They are absent from the derived mesh exports.
- On macOS, the default `/var/folders` temporary path may resolve under
  `/private/var/folders`. Native design tests correctly reject a workspace
  with a noncanonical root. Create `evidence/generated/test-tmp` and run
  `TMPDIR="$(pwd -P)/evidence/generated/test-tmp" MOONMOLD_LAYOUT_SECTION_TEST_ROOT="$(pwd -P)/evidence/generated/test-tmp" npm test`
  to keep both sets of temporary workspaces under the real checkout.

## Generated adapter and browser entries · 2026-12-13

- Rebuild the checked-in modules using the [root commands](../../README.mbt.md#rebuild-the-adapters-and-workbenches).
  The verified toolchain used Moon 0.1.20261126 and esbuild 0.25.12.
  The script replaces only the module body in each reference HTML document.
  Keep imports relative to the output file. The VM harness sees the layout
  module's `layoutApi` binding. It remains module scoped in a browser.
- Preserve JavaScript value identity across DOM, stream and typed-array calls.
  A missing cutout and a null cutout both mean an empty field. Mesh edge keys
  sort as strings. Keep strict UTF-8 decoding and cancellation checks inside
  `@host.checked` after awaits so an exception reaches the recovery path.
- When testing the Chrome workbench, read properties through Playwright
  handles. A callback serialized into the page cannot see compiled host helpers.
  Finish native builds before running the full adapter suite.
- Bind canvas and inspector callbacks through closures when initialization
  precedes the handler definition. Test dragging a grip, pressing Escape and
  starting another edit. A stale handler leaves the previous tool disabled.
- Keep the right gap in ticks separate from the right check index during
  trial replay. Both are numeric, but only the index selects an observation.

## Canvas authoring and review · 2026-12-13

- [Delivery and QA](STUDIO_PLAN.md). A blank editor has no native projection.
  Keep the exact blank source, v5 envelope and serial through replay and chapter
  changes. Derive the next id from the history, never the visible count.
  A contact check on a new object has no measurement in the parent revision.
  Render its goal before looking up any parent occurrence.
- Invert the rounded camera view and Z-up normalization for picking. A
  transpose alone drifts after pan and zoom. Use CSS pixels. Original and
  candidate need the same centre and scale as well as the same camera.
- Mobile comparison can leave a large canvas and a zero-height inspector
  if the tablet grid wins the cascade. Assert both heights and the bottom
  action position. A second touch must return both pointers to the camera.
- Keep visible bounds, original triangle witnesses and declared planes
  separate. A draft can affect neighbours even when no saved check mentions
  the selection. Test adding an object and tracking contact in one revision.

## Ordered clearances and trials · 2026-12-13

- [Implementation and acceptance](RELATION_PLAN.md) supersedes the baseline
  below. Nominal datums now share a decimal calculation and inclusive verdict.
  Keep raw surface measurements separate. A prior directional observation
  needs remeasurement. JSON drops undefined fields, so compare saved
  receipts in their serialized form.
- A translated instance has a new placed mesh digest even when the definition
  and gap are unchanged. Check live measurements against the new mesh.
  A historical rerun may follow the same definition to its new pose.
  Replacing the part, role or definition requires a new comparison.
  Native scene review keys include placement. For reruns, hash the local
  shape separately and keep the placed STL digest with the observation.
- A comparison's permitted edits and the supports shifted by the trial are
  different inputs. A common support shift preserves span and changes balance.
  Never import a stale v2 group by silently changing its parent after adding
  a relationship. Keep v4 when starting a chapter or refreshing receipts.

## Baseline at 1377e2f · 2026-12-13

- [Design review and exit tests](DESIGN_REVIEW_AFTER_1377E2F.md). Recheck
  nominal boundary decisions after translating both participants. The
  declared pairs 11.5/14.6 and 13/16.1 displayed the same 3.1 mm
  while returning opposite findings at an illustrative inclusive 3.10 mm.
- Two observed gaps do not express a centering goal. Translating only the
  desk envelope by +2 mm changes 5/5 to 7/3 without missing any saved
  check. Fixed references and trial offsets must be supplied separately
  when interpreting a saved choice. Avoid inferring requirements from text.

## Native CAD only · 2026-12-13

- Building requests use [native scenes](../NATIVE_SCENE.md). The workbench,
  CLI, MCP and Flow no longer discover or launch external modeling tools.
  A .blend project cannot be opened or emitted. Preserve all existing
  evidence under its original identity. Never reinterpret old requests.
- Use `native-building` for Flow and `moonmold_native_building` for MCP.
  The semantic protocol now identifies itself as `moonmold.semantic.v1`.
  The governed operation pack remains a separate reference state machine.
  Keep its evidence and any native CAD receipts in separate directories.
- The current STL writer stores the triangle count at byte 80. Older files
  with an 81-byte header need a rebuild from source. Browser review meshes
  already include placement. Applying it again distorts measurements.
  Presentation-only components stay outside the measured set.
- Scene and assembly snapshot files have different contracts. A bare assembly
  lacks shape definitions. Keep the editable scene or full batch alongside
  exports and retain original bytes, including a UTF-8 BOM, in design history.
- Use a fresh output path for an older demo receipt from another workspace.
  A digest conflict protects the original evidence. For the integrated source
  verification see `/Users/kq/moonsuite/development/integration/cad`.
- The first native review can compile the CAD executable. Allow its full
  deadline in browser tests and finish the MoonBit build before running
  the Node suite to avoid contention for the same build directory.

## Decision workflow · 2026-12-13

- [Implementation and acceptance](DECISION_PLAN.md) supersedes the baseline
  immediately below. Preserve literal v1/v2 replay. Protect requirements
  at the point of observation. A named directional gap keeps its own scope.
- A saved design carries the original source, archived chapters and active
  rows. Restore zero means the current chapter start. To compare against
  the original, open the original source. Batch export still omits intent.
- A local definition can supply several occurrences. Changing a shared leg
  mesh invalidates both side distances and the span. Reuse comparisons
  only after checking the detailed placed inputs. Historical numbers in
  the choice record are explanatory.
- Test both leaving and returning to a part and repeating the same focus.
  The 16 MiB limit covers encoded cached payloads. Active meshes, browser
  memory and native jobs are separate. When temporary writes fail with
  ENOSPC, inspect disk availability before interpreting test failures.
  In a long verification run the CLI fixtures under the run's TMPDIR
  accumulate across invocations. One alignment test leaves a 2.9 MiB
  bad.json. Count earlier scratch directories before retrying the
  browser. A failed preview write can surface as a missing Apply
  revision button. Repeat with available space and the same timeout.

## Decision review at 0589b9a · 2026-12-12

- [Review and reproduction](DESIGN_REVIEW_AFTER_0589B9A.md). The desk
  already meets its 70 mm minimum with symmetric sides. Reaching exactly
  70 mm is an additional preference. Include the unchanged design.
- Measure & remember with Observe on the same ordered pair replaces an
  active minimum. A moved occurrence with no checks can change a nearby
  relationship while the affected list is empty. Test both cases.
- Keep the saved design before starting another history. The batch export
  suggested at 128 revisions omits goals, bindings and observations.
- T1 returns to an unfocused definition by rebuilding it. Distinguish
  repeat requests for the same selection from a return after another part.

## Intent-aware previews · 2026-12-12

- [Intent plan](INTENT_PLAN.md) and [operator guide](../EDITABLE_DESIGN.md)
  supersede the baseline notes below. Keep measurement freshness separate
  from goal satisfaction. A missing or mismatched receipt leaves the goal
  recoverable. Never draw a detailed witness on overview triangles.
- A shape change clears nominal plane bindings for every affected placement.
  A translation carries its plane and coverage with it. The signed difference
  is meaningful only over the selected, covered rectangle.
- Shared quantity and shape fields have one target per definition. Even
  distinct occurrence IDs can write the same field in a grouped proposal.
  Check previous values and target uniqueness before previewing any option.
- The full T1 detail journey competes with concurrent builds and the CPU-heavy
  adapter suite. Run it separately when checking interaction latency.

## After 655a130 · baseline findings

- [Follow-up design review](DESIGN_REVIEW_AFTER_655A130.md) records the next
  acceptance cases. The Aqua assembly wire outline and cropped section
  produce different LCD-to-glass surface distances. A selected mesh alone
  cannot establish the intended nominal gap across a footprint.
- Changes lists checks affected since import even after a fresh measurement.
  Save design retains the question. The observation is a separate download.
  Track result freshness independently of the change list and review status.
- The revision engine can group two placements. Proposal v1 deliberately
  accepts one selected occurrence. Preserve that contract when evaluating
  grouped alternatives.

## Editable workbench · 2026-12-12

- [Run the design loop](../EDITABLE_DESIGN.md) and see the
  [acceptance record](DESIGN_PLAN.md). The review below describes the earlier
  baseline. For an editable delivery use `verify-editable` with the exact
  request. Keep `verify` available for v1 consumers.
- A native assembly snapshot has frames but lacks definitions. A reference
  mesh can have a recipe digest without any editable parameters. Never
  guess the source. Use the original request or recipe to branch.
- T1 has 171 placements and about 1.94 million triangles across local
  definitions. Load detail for the requested occurrence or measured pair.
  Overview boxes are display aids. They cannot enter measurement or export.
- Preserve file bytes when reading a design, including a UTF-8 BOM. Keep
  the reference-only form's text input path. Requiring binary input in the
  shared layout loader broke existing text-only consumers.
- The indexed R01 run matched all 120 exhaustive results, including the 17
  above the old limit. The budget now applies to exact tests and traversal.
  The two quantities differ from total possible combinations.
- A stored check represents the question. A separate observation binds the
  answer to a particular revision, posed meshes and triangle indices.
  Preserve unresolved results for unsupported solid relations.

## Reopening and inspecting assemblies · baseline 2b9904e

- [Product review and acceptance cases](MOONMOLD_PRODUCT_REVIEW_2026-12-12.md)
  records the Aqua, console and T1 trials. Route native requests, assembly
  snapshots and editable recipes by document type. The reference layout
  composer rejects all three. A derived OBJ can preserve the recipe digest
  without preserving the editable profile.
- The R01 console fills all 16 reference placements. Its two shells exceed
  the surface-pair budget. Keep the original mesh for inspection. Offline
  pruning results are experimental. Positive surface distance is compatible
  with containment, and zero can indicate either contact or crossing.

## Native MoonBit CAD boundary

- Verification scope at `2b9904e` (2026-12-12). The native batch verifier
  checks the assembly 3MF and PNG but a copy without `assembly.json` still
  passes. Check the delivery ledger and compare the assembly JSON to the
  request before relying on the complete editable handoff. Five Aqua R03
  kits shared identical parts and CAD evidence but carried distinct package
  digests. Bind observations to the actual kit, even on a geometry cache hit.
- `cad/solid`, `cad/recipe`, `cad/format` and `cad/batch` own the reusable CAD
  implementation. `cmd/native_cad` uses the exact JSON contracts documented in
  `docs/NATIVE_CAD.md`. It has no T1 parameters or sibling source imports.
  MoonLink owns T1's declarative integration inputs and artifact links.
- T1 CAD exports and original R02/R03 snapshots belong under
  `evidence/native-cad/t1-r03`. Legacy source/script bytes preserve historical
  SHA-256 evidence. They are not a new OpenSCAD runtime dependency.
- Keep original polygon planes during splitting and rigid transforms. Fresh
  normals from tiny fragments amplified error at body datums. Welding is
  0.00001 mm. Only isolated loops spanning at most 0.001 mm may be sealed.
  Expose repairs and reject residual topology defects. Geometry is tessellated.
- Consumers pin a Git revision, install the native CLI into a managed MoonSuite
  cache and exchange portable JSON. Keep CAD output out of MoonLink. This adds
  no robot execution, Blender claims or fabrication authority to old adapters.

## Console plate profiles

- The v3 extrusion CLI accepts disjoint through cutouts. The v1 and v2 recipe
  formats remain available. Retain the v3 recipes with the assembled layout
  because layout export bakes the triangulations into reference meshes.
- Seam or partial depth slots require separate pieces with positioned profiles.
  Reference layouts and their mesh-separation reports give nominal geometry
  checks. Print tolerances and wiring still need first-article measurements.

## Model workspace and 3D preview

- The legacy reference-layout page exposed every specialist operation as a
  full-height form before the model. Keep source, viewport and selected-object
  controls connected. Disclose occasional tools without removing their native
  handlers, validation or current-state messages.
- Reference wireframes include hidden edges. They are useful for measurements
  and defect overlays but do not provide a readable solid preview of dense CAD
  meshes. Keep both representations and distinguish presentation-only camera
  state from applied geometry and exports.
- The editable layout is the retained source. GLB-to-layout reimport can expand
  coordinates past the compact JSON limit even when the original layout and
  native GLB export fit. Reopen the saved layout instead of routing it through
  GLB. Do not silently simplify the engineering/reference data.
- `/Users/kq/Workspace/moonmold` and the older MoonSuite source checkout are
  distinct repositories. This change is based on the newer workspace commit
  18e7686 in the MoonSuite worktree `moonmold-solid-preview`. Preserve unrelated
  user files such as `adapter/operator-validation.test.mjs` in the original
  checkout.
- Reference forms may publish live results in following siblings, and native
  code can still use hidden help nodes by ID. Move each operation's result and
  downloads with it, and preserve identified nodes when removing legacy prose.
  In particular, removing `source-help` interrupts a successful mesh import
  before its downloads are regenerated.
- The model workspace is the operator server's default `/` route. The advanced
  semantic operator remains at `/operations`. Both use the same server and
  workspace. No new device or semantic execution endpoints were introduced.
- Local verification runs the updated source on port 4193 with the workspace
  `/Users/kq/moonsuite`. The old source checkout and its durable files remain
  intact. A temporary verification server may also be on port 4194.
