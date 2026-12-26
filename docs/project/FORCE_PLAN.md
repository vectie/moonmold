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
