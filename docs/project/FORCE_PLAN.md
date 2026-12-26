# Static force studies · delivery plan

The user question is how much one part deflects under a specified load and
what changes after an edit. [Claude 3D Builds](https://support.claude.com/en/articles/19151300-get-started-with-claude-3d-builds)
demonstrates the usefulness of early single-part estimates. In MoonSuite a
study has an explicit owner, numerical assumptions, geometry and revision.
Only MoonMoon runs the mechanics. Only MoonMold edits the design.

| Phase | Deliverable | Acceptance |
| --- | --- | --- |
| 1 | Versioned mm, N, MPa case with part and revision identity, isotropic material, one clamped face and opposite uniformly distributed resultant | Reject incomplete cases, unsupported solids and wrong units. Preserve existing operation schemas. |
| 2 | MoonMoon small-strain 3D elasticity, reactions, stress and displacement fields, portable CLI and browser build | Check axial extension, bending trend against beam theory, symmetry, load and modulus scaling, and equilibrium. |
| 3 | MoonMold localized analysis view for the selected solid, face picking, load handle, numerical input and explicit solve | Show load direction, undeformed outline, field legend, scaled deflection and uncertainties. Keep the original design intact. |
| 4 | Keep conditions with the design and compare a revised part with its recorded case | Recompute from inputs. Preserve earlier cases across save and reopen. Stop stale results from appearing on changed geometry. |
| 5 | Integrated verification and documentation | Exercise real generated browser assets and portable exchange, desktop and mobile, then both repositories' regression checks. |

The initial domain is a single native rectangular prism or right circular
cylinder under static traction. Use linear elastic isotropic constants.
No joints, self-weight, contacts, fatigue, impact, fracture prediction,
structural certification or physical authorization. Concentrated support
stresses and coarse geometry need particular care. Never substitute a display
mesh, bounding box or manufacturing candidate for declared engineering input.

## Delivery and acceptance

All five phases are implemented for one part in its local frame. Only an
explicit modeling operation changes the geometry. Recorded inputs live
beside the design journal, while exported results hold the fields.

```mermaid
flowchart LR
  A[Confirmed part and revision] --> B[MoonMold case]
  M[Elastic constants, faces, load, mesh] --> B
  B --> C[MoonMoon worker or native CLI]
  C --> D[Fields, reaction and numerical checks]
  D --> E[Compare in MoonMold]
  B --> F[Recorded case in design file]
  F -->|Recompute baseline| C
  E -->|User edits geometry| A
```

For a 100 × 10 × 10 mm box fixed at −X with 10 N in −Z distributed over
+X, E = 100000 MPa and ν = 0.30, the slender-beam estimate PL³/(3EI)
gives 0.0400 mm. [MIT Mechanics and Materials II, lecture 2](https://ocw.mit.edu/courses/2-002-mechanics-and-materials-ii-spring-2004/bc25a56b5a91ad29ca5c7419616686f7_lec2.pdf#page=9)

| Height in Z | Cells | Max displacement (mm) | Peak von Mises (MPa) |
| --- | ---: | ---: | ---: |
| 10 mm | 192 | 0.039574 | 5.0885 |
| 20 mm | 192 | 0.0050964 | 1.2887 |
| 20 mm | 864 | 0.0051406 | 1.4302 |

The first Chrome export and native CLI produced equal parsed result
objects, including mesh and fields. The Z reaction was +10 N to within
1e−8 N. At 20 mm the finer mesh changed displacement by 0.87% and peak
stress by 11.0%. An equilibrium check alone cannot establish stress convergence.

Automated checks cover three axial directions, beam bending, elastic and
load scaling, cylindrical symmetry and area convergence, invalid cases,
warning behavior and reaction balance. Browser checks cover face selection
and drag, field switching, recording, thickness edits, reopening, undo/redo,
refinement and zero load, plus a Chinese touch layout for cylinders.

See the [workbench walkthrough](../EDITABLE_DESIGN.md#compare-static-loads) and [solver delivery notes](HANDOFF.md#static-force-studies).
