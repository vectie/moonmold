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

## What shipped

| Phase | Result | Check |
| --- | --- | --- |
| 1 | Native scene v2 adds Blend, Revolve, Sweep and Common in the existing solid path. | Analytical volumes for a full, partial and hollow revolution, a bent rail, a tapered loft and an intersection. Legacy scenes reject nested v2 forms. |
| 2 | A v13 geometry action stores ordered sections, signed U/V dimensions, curves, local frames and stable references. | A 48 mm edge edited to 60 moves its aligned neighbour. Cycles, crossed contours, collapsed offsets and stale datums block the candidate. |
| 3 | The feature history composes additions, cuts and intersections. A profile can start a part or extend a native definition. | Raising a plate from 12 to 14 mm moves the pocket start from 8 to 10 mm. In a separate replay, a mated child moves from 12 to 16 mm. Changing a duplicate to 19 leaves that child at 16. |
| 4 | The bilingual editor supports sketching, snapping, dragging, numeric input, native previews and editing a rejected candidate. | Chrome draws a 14-point hook on a rotated plane and builds a 270° turn on a touch viewport. A disjoint intersection can be revised without redrawing. Undo, redo, cancel, import and offline reopen are exercised. |
| 5 | Ten editable [examples](../../fixtures/geometry) and a [walkthrough](../EDITABLE_DESIGN.md#draw-a-profile-solid) accompany the tests. | The journal test reopens every example. The browser round-trip compares the complete native scene before and after reopening the design. |

## Ownership and regeneration

```mermaid
flowchart LR
  A[Blank or native part] --> B[Local section editor]
  B --> C[Proposed geometry action]
  D[Stock features and mate drives] --> E[Resolve datums and sections]
  C --> E
  E --> F[Native scene and solid checks]
  F --> G[Review candidate]
  G -->|Revise| B
  F -->|Failed build| B
  G -->|Apply| H[Versioned design journal]
  H -->|Reopen or undo| E
  F --> I[Derived mesh, images and reports]
```

The action contains `kind`, `id`, `create`, `next` and `layers`. Section
identity is independent of list position. `g1` is the sketch plane,
`g1.p2` is an authored vertex and `g1.e2-3` is the directed chord
between adjacent points. `g1.end` is the extrusion, rib or loft end
plane. These references also appear in mates. A section can use an
earlier section or a stock datum. The two coordinates of a vertex have
independent directed dependencies within their own outline.

A native stock feature tree remains the seed. Other existing solids
retain their original local form. The resolved profile is rebuilt after
stock edits and mate-driven resizing. Saving a native scene alone retains
the operation inputs at sample resolution. The editable design also
retains curve handles, references, signed dimensions and revision history.

## Numerical scope

- Each history has 1–24 sections. Each section has one outline with
  at most 96 authored vertices and 256 sampled ring points. Use a
  separate cut for a hole. A rib starts from an open path.
- Curves and rounds become polygonal samples for native CSG. Upper and
  lower rim tools apply to exposed straight edges on plain extrusions.
  Sketch corners need adjacent straight segments. There is no selection
  of arbitrary post-boolean edges or exact B-rep surface editing.
- Loft pairs two parallel sections by sample order. Sweep uses a
  piecewise-linear rail with mitered corners. Local fold and sampled
  ring tests cannot certify the absence of all global self-intersections.
  See [native limits](../NATIVE_SCENE.md#section-operations-in-v2).
- The directed dimensions support alignment and signed distances.
  Simultaneous nonlinear sketch solving, general NURBS, direct AI
  generation of these new actions and force analysis on arbitrary
  profile solids remain outside this delivery.

## Reproduce

Run the root checks from [AGENTS.md](../../AGENTS.md), then run the
following with Chrome and Playwright available. The geometry trial
prints the directory holding its screenshots, downloads and reports.

```sh
(cd ui/rabbita-moonmold && moon check --target js && moon test browser/workbench_design_parametric --target js)
npm run check:generated
npm run ui:build
npm run demo
npm run demo:transfer
MOONMOLD_GEOMETRY_TRIAL=1 node --test tests/parametric-browser.test.mjs
```

Eight downloaded component reports all showed zero boundary edges,
nonmanifold edges, winding errors and sealed numerical loops.

| Example | Volume in mm³ | Triangles |
| --- | ---: | ---: |
| Hook | 13322.186 | 84 |
| Mitered sweep | 86319.573 | 20 |
| Loft | 29520 | 12 |
| Rib | 3780 | 28 |
| Boss union | 12159.2 | 36 |
| Intersection | 320 | 12 |
| Drafted cubic outline with offset | 11050.468 | 104 |
| Upper fillet and lower chamfer | 11329.116 | 48 |

## Verification at 35a319f

Root formatting, interface generation and all-target checks passed.
The root tests passed on Wasm, Wasm GC and JS (51 each) and native
(54). The editor package passed 33 tests. All 612 adapter tests and the
separate 47-test design run passed. The generated check verified 230
modules and the UI build completed. Both demo inputs were verified in
place and built into fresh output directories.

The focused profile trial passed on desktop and touch. All ten checked-in
designs matched the browser downloads byte for byte. The six existing
Chrome suites passed on a full rerun, including the local Ollama test.
An earlier Chrome process failed during launch while loading its framework,
before the existing feature test ran. No assertion was relaxed.
