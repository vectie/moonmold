# T1 CAD acceptance evidence

MoonMold owns these generated CAD artifacts. T1's authored MoonBit integration
models, dimensions and portable requests remain in
[MoonLink](https://github.com/vectie/moonlink/tree/main/models/t1).

`exports/` contains 51 original part definitions, a neutral mechanical assembly,
3MF files, previews, derived recipe snapshots and the native report. The request
fingerprint is recorded in the report. Geometry matches the pre-migration T1
registers: largest volume difference 0.001239%; no boundary, nonmanifold or
orientation errors in the original part meshes.

`legacy/` preserves the earlier CAD and generating-script bytes. Relative paths
inside historical comments/docs refer to the original MoonLink context. The
archive is evidence, not a standalone current build or an OpenSCAD dependency of
the new native CAD pipeline. MoonLink's historical hash checks resolve through
this archive and keep its original source/mesh SHA-256 values unchanged.

This assembly omits unplaced decks, unresolved equipment mounts and several
bought-in components; motor geometry is dimensional envelopes. It does not
qualify stresses, motion sweeps, harnesses, stop behavior or manufacturing.
The complete robot mass is not closed and the known subtotal already exceeds
40 kg. Construction release is false.
