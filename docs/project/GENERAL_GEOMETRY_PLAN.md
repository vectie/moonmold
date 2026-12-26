# General parametric geometry

## Decision after 43cb0a8

The three example designs contain fourteen occurrences. Eleven are cut
solids outside the primitive force solver. The editable feature editor
starts from a box or a cylinder and sketches a circle, rectangle or slot
on stock planes. The separate reference editor already understands
outlines. The native scene kernel can cap concave polygons. Both manual
and assisted work need a common editable section before expanding the
planner or trying to analyze more shapes.

Priorities from the [3D Builds comparison](https://support.claude.com/en/articles/19151300-get-started-with-claude-3d-builds)
are shape expression, continuing an existing design, mechanism behaviour
and analysis of actual solids. Follow with visual intake, CAD exchange,
production planning and requirement checks. Optimize only against
declared measurements. Preserve MoonMold's local replay, explicit review
and separation of engineering, presentation and analysis data.

## Phases and exit criteria

1. **Native solids.** Keep native scene v1 valid. Introduce versioned
   semantic operations for rotated sections, path sweeps, matching
   section lofts and intersection. Exercise analytic volumes, winding,
   concave caps, invalid sections and topology. Keep native CSG and
   export as the path to derived geometry.
2. **Editable sections.** Keep stable ids for sections and sketch
   vertices, directed dimensions, straight segments, circular arcs,
   cubic splines and individual corner treatments. Resolve local
   workplanes from named datums and explicit rigid placement. Reject
   broken dependencies and invalid contours before committing.
3. **Features.** Compose closed profiles into extrusions, boolean
   additions, cuts and intersections, revolutions, rails, lofts, offsets,
   drafts and ribs. Exercise a hook and a second unrelated part. Attach
   later operations to prior local references. Edit early dimensions
   and check that downstream geometry regenerates.
4. **Authoring and review.** Start from blank or add to a selected
   solid. Draw and drag on a scaled canvas, type exact dimensions and
   inspect the section and operation order. Use native candidate
   preview, revise, apply, discard, undo, redo and offline reopen. Keep
   existing workflows and localized controls on desktop and touch.
5. **Evidence.** Verify generated files, both demos, root and browser
   tests. Keep reproducible editable examples, change notes and an
   explicit account of supported geometry and numerical limitations.

## Design contract

The journal owns editable curves, dimensions and references. The native
scene consumes bounded section geometry in local coordinates. Triangle
indices never identify design intent. An unresolved reference is a
diagnostic. Every operation must be reproducible without a model service.
A closed mesh is evidence about the digital representation only. No STEP,
analysis substitution, device control or automatic acceptance is implied.
