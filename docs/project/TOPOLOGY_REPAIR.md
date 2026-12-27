# Repair after topology changes

[Roadmap](MODELING_ROADMAP.md#what-to-prioritize-after-v21) · independent MoonBit implementation.

A pick means a particular piece of a named engineering support. A split
can preserve that piece while changing the number and order of faces.
A round can also fail even if its edge still resolves. Treat these as
two separate questions in one regeneration. Keep the authored operations,
dimensions and occurrence identities. The last accepted design remains
usable until the entire replacement passes preview.

## Phases and acceptance gates

1. **Capture intent.** Keep ordinary producer names, incident owners and
   periodic seam direction. Record a local interior point and oriented
   geometry for new picks. Reopen old files without manufacturing
   evidence for them. Exercise a real Boolean split and a divided face.
2. **Rebind at evaluation.** Prefer the unambiguous persistent name.
   For changed names prove lineage, geometric compatibility and strict
   membership in exactly one trimmed descendant. Test missing material,
   boundaries, siblings, merges, repeated cuts, changed roles, copies
   and cold replay. Never rank by distance, area, display quality or order.
3. **Rebuild the treatment.** Recompute rails and end trims from the
   sharp support, including unequal round sizes. Move a bore toward
   a fillet. Check closed geometry and volume, and reject incompatible
   intersections without changing a dimension or dropping the finish.
4. **Review locally.** Apply the same resolver to direct operands, linked
   geometry, workplanes and mates. Show recovered references or the first
   broken pick with affected consumers. Offer an explicit replacement
   on the correct prefix, with local preview before acceptance.
5. **Replay and ship.** Compare live edits with a cold rebuild, undo,
   redo and saved design reopen. Exercise browser and native paths,
   run module and repository validation, then publish to main.

## Delivered in editable design v22

[Try the plate](../EDITABLE_DESIGN.md#repair-a-selection-after-a-cut) ·
[Fixture](../../fixtures/geometry/repair.design.json) ·
[Kernel](../../cad/brep/repair.mbt) ·
[Editor](../../ui/rabbita-moonmold/browser/workbench_design_parametric/repair.mbt)

```mermaid
flowchart TD
  P[Part and operation prefix] --> B[Exact local boundary]
  B --> C[Producer catalog and trim domains]
  C --> W[Pick with role and local evidence]
  W --> J[Authored geometry and mates]
  J --> R[Regenerate in dependency order]
  R --> B
  C --> Q{Can the original name resolve?}
  Q -->|Unique name and compatible role| T[Rebuild consumer]
  Q -->|Changed or restricted| V{One proven descendant?}
  V -->|Yes| T
  V -->|No| D[Show first lost pick and consumers]
  D --> L[Inspect the prefix and replace one slot]
  L --> R
  T --> F[Recompute rails, intersections and placements]
  F --> A[Review complete candidate]
  A -->|Apply| J
  A -->|Cancel| H[Keep accepted history]
```

### 1. Pick and persist

A displayed triangle supplies a pointer hint. The kernel checks a point
on the selected surface or curve in local part coordinates. List picks
try the chart centre and then points inside its outer boundary. An edge
defaults to its midpoint. The picker displays the resulting coordinates.
A patch with no verified sample can retain a strict unique name.

`Body::bind` adds an optional witness to the existing reference. It stores
the point, role, orientation and whether there were competing siblings.
The orientation is the outward face normal, oriented edge datum direction
or the part Z axis for a vertex. A repeated seam still carries its sense.
A copy changes occurrence scope. The point stays in the part frame.
Meshes, candidate indices, cached bodies and solver output stay out of
the design. Old references serialize without a witness. The reader rejects
a downgraded document containing new picks.

### 2. Resolve on the actual prefix

`Catalog::resolve` remains the strict name-only API. `Body::binding`
returns the current slot and whether repair was used. `Body::locate`
is the slot-only form. Slots expire with the evaluated body.

| Situation | Result |
| --- | --- |
| Unique exact name and unchanged role | Follow the producer, including normal stock resizing. The old point does not pin a dimension. |
| Several same-owner pieces, a subdivision suffix or changed seam endpoints | Match occurrence, kind, incident owner lineage and seam sense. Require exactly one compatible piece containing the point with the saved orientation. |
| Original selection made among siblings | Check the witness again, even if only one candidate remains. |
| Same lineage coalesces back to its parent | Allow a unique compatible support containing the point. |
| Independent author enters a merged patch, role changes, material disappears under a split, point falls on a new boundary or proof is missing | Stop. Keep the last accepted design and offer an explicit selection. |

A face must contain the point inside its actual trimmed domain, excluding
holes and borders. An edge must contain the point away from both ends.
A vertex must coincide with the point and retain its incidence. Parent
ordering orients a subdivided edge. A suffix changing sort order must
never flip an attached frame. These tests are conservative. There is
no inferred map for a simultaneous split and arbitrary deformation.

### 3. Rebuild the finish

[Rail construction](../../cad/brep/blend.mbt) keeps each operation's
own radius, name and sharp input. For two unequal convex rounds meeting
at a right angle, the smaller radius limits their common depth. Intersect
the cylinders up to that depth, verify a shared cubic trace against both
surfaces and close the larger strip with a circular arc on the side
plane. The same solution works in either authoring order.

When a rail crosses an isolated circular through bore, the cap loses its
inner loop. [Recover the cutting tool](../../cad/brep/junction.mbt) from
the original wall charts and their owners. Check the two openings against
stock extrema, fill the hole, rebuild the finish and intersect the tool
again. Only this evaluation order changes. Moving the hole later still
edits the original input. The evaluator does not shrink a radius, remove
a feature or replace a solid with triangles to make a preview succeed.

Unequal three-way corners, arbitrary angles between unequal rounds,
variable-radius rails, tangent contact without a regular intersection
and blind or stepped openings that interrupt a rail can still block a
revision. The underlying surface and Boolean solvers must support the
resulting intersections.

### 4. Inspect and replace

The profile editor resolves primary and secondary operands on the body
before their own step. Linked profiles, end conditions and measured
dimensions resolve in their source occurrence. Peers and mates referencing
the edited part use its finished shape. A draft can reuse a boundary only
when the entire input shape matches. Closing the editor discards the cache.

A failure takes priority over a successful repair. The notice stays
visible as the inspector scrolls and names the first affected slot and
consumers. Inspect the selected fragment or explicitly replace that slot.
The original parameters stay in place. Editing a suggested operation
clears its old suggestion receipt. Explicit changes to dependent parts and
mates travel with the source geometry in one journal row. Multiple mate
replacements solve together after all locators are available. The normal
assembly preview still decides whether the full candidate is viable.

### 5. Evidence and replay

- [Kernel cases](../../cad/brep/repair_wbtest.mbt) exercise a second cut,
  divided faces, projected edges, disconnected pieces, oriented shaft
  seams, foreign owners, lost points, mixed radii in both orders, resize
  and a bore moving into and out of a round. Volume checks include
  independent section integration for the mixed corner and comparison
  with cutting already rounded stock for the bore.
- [Workbench cases](../../ui/rabbita-moonmold/browser/workbench_design_parametric/repair_wbtest.mbt)
  check a workplane, a depth stop, a peer separation drive and a round
  sharing a split with a mate. The mate follows the surviving fragment
  to X = 21 mm. A failed pick leaves the previous compiled result intact.
- [Journal tests](../../ui/rabbita-moonmold/browser/adapter_design_studio_test/features.mbt)
  reopen a copy and change its slot independently. The two-child test
  rejects a partial change and reopens the complete one.
- [Chrome](../../ui/rabbita-moonmold/browser/tests_parametric_browser_test/repair.mbt)
  moves the slot to X = 42 mm and checks the original edge reference is
  byte-identical. At X = 18 mm both picks need replacement. Undo and redo
  reproduce the log, and reopening reproduces the downloaded native scene.
  Chinese touch checks the notice, inspection, blocked preview and cancel.

The following independent readback used Open CASCADE 7.4 through
opencascade.js in a temporary test workspace. Each native STEP export
transferred one root and passed BRepCheck. Volumes are in mm³, with
adaptive integration tolerance 1e-10 in the external reader.

| Case | MoonMold | Open CASCADE |
| --- | ---: | ---: |
| 24 × 15 × 8, R3 front and R1 right on top | 2830.8525447987 | 2830.8525447984 |
| 40 × 24 × 8, Ø4 at (21, 4) crossing R3 | 7502.3109751242 | 7502.3109751239 |
| Repaired slotted plate alone, 18 mm left fragment | 27596.1371669411 | 27596.1371669412 |

These checks cover the examples above. They establish no manufacturing
authority. The application has no runtime dependency on Open CASCADE.


## Validation record

The release checks ran on the independent MoonBit kernel and generated
workbench modules. The root workspace passed formatting, interface
generation, all-target checks with unnecessary annotations enabled and
tests on JS, Wasm and Wasm GC (138 each) and native (143). The browser
workspace reported 277 passing tests. Four optional host bridges reported
that they had no external fixture. They do not count as live host evidence.
The generated module check verified 230 modules. The UI build and all
626 npm tests passed. Both native demos were idempotent. Fresh builds
produced three habitat objects and four tower objects with physical
effects disabled.
