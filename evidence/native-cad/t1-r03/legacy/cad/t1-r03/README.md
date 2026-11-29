# T1 R03 editable CAD

This directory preserves the historical OpenSCAD baseline. Use the
[MoonBit implementation](../../design/README.md) and its
[native exports](../t1-moonbit/README.md) for the current software pipeline.

Open **`integrated.scad`** for the current body/sole/tool integration study.
`body.scad` supplies datums/helpers and preserves the rejected separate-adapter
study; its direct preview is not the current assembly. The old R02 files remain
historical part definitions. R03 overrides the sole, tool and purchased motor
envelopes in its assembly so old placeholder soles/gripper boxes are not stacked
under the new design.

All original pieces are actual parametric solids. Purchased actuators, cells,
bearings, bushings and hand workspace are dimensional envelopes. They are not
factory detailed CAD, a texture or evidence of manufacturability. The battery,
equipment rack/camera mounts, cooling and guards are unfinished, so this is not
a complete assembly of a build-ready robot.

- `integrated.scad`: current21 frame solids plus DECK; `qbody` indexes the28
  named joints from R02 wiring. Angles are planning coordinates, not calibrated
  physical zeros. `show_harness=true` displays estimated centerlines.
- `foot.scad`: current four-cell sole, independent selectable original pieces.
- `tool.scad`: separatedP30/P36 plates and posts; factory frame shown as a datum.
- `harness-paths.scad`: generated planning overlay; not validated cable geometry.
- `exports/I-*.3mf`: current frame piece meshes in assembly coordinates.
- `exports/foot-*.3mf`, `tool-*.3mf`: original sole/tool pieces in local coordinates.
- `exports/integrated.3mf`, `foot.3mf`, `tool.3mf`: review assemblies.

Regenerate using the commands in [the engineering entry point](../../engineering/r03/README.md).
The3MF meshes use millimetres. NativeSCAD preserves dimensions; a mesh does not
define the finalH7/g6 fits, thread standards, surface finishes, cutter fillets,
datums or inspection instructions. These remain part of the unreleased
manufacturing package. Do not machine/print a whole robot from this study.
