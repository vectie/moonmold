# Native scene builds

MoonMold evaluates a finite solid model, validates each component, and renders
an orthographic view using a MoonBit CPU rasterizer. The native executable
needs no Blender, OpenSCAD, Python, or GPU. The building adapter additionally
uses Node 20+ and the local MoonBit build toolchain. From a checkout run

```sh
node bin/moonmold.mjs build --workspace-root "$PWD" \
  --input fixtures/habitat-a.json --output evidence/generated/native-habitat
moon run --target native --release cmd/native_cad -- scene \
  evidence/generated/native-habitat/model.scene.json evidence/generated/rebuilt-habitat
```

Use an empty destination for the scene CLI. For an image-referenced plan
set the workspace root to the directory containing `inputs/`, and give paths
under that workspace. The building adapter checks the image digest and uses
the supplied dimensions. It never infers scale from image pixels. Building
plans contain 2–32 boxes and cylinders, with centered positions in mm.
A repeated build verifies the original files. A changed input or artifact
requires a fresh destination.

The [workbench](EDITABLE_DESIGN.md) opens either the input plan or the
editable scene. Use `npm run demo` and `npm run demo:transfer` for the two
native fixture builds. The original deterministic semantic checks are
`npm run demo:reference` and `npm run demo:reference:transfer`.

## Analytic exchange

Use the [example scene](../fixtures/compiler.scene.json) or download
`model.scene.json` from a review. Give each export an empty destination.

```sh
moon run --target native --release cmd/native_cad -- exchange \
  fixtures/compiler.scene.json .tmp/plate-exchange
```

- `model.step` contains named, placed solids in mm. A single product holds
  the engineering occurrences. It carries the result, without feature history,
  mates, colors or a parametric assembly tree.
- `part-N.svg` shows each part in local XY and XZ with nominal dimensions
  and through-hole coordinates. The views are for review. They do not define
  tolerances, a scale for printing or a machining sequence.
- `exchange.json` records source ids, frames, material names, analytical
  volumes and drawing paths. The original bytes are in `model.scene.json`.
  Presentation-only objects stay in the source and are excluded from exchange.

The [compiler](project/DESIGN_COMPILER.md) accepts blocks, straight cylinders,
positive axis-aligned rectangular section extrusions, right-handed placements
and separated straight cylindrical through holes along local +Z. Holes must
fit inside the perimeter. Circular surfaces come from cylinder diameters,
independent of display segment counts. Tessellated volume can therefore differ
from analytical volume. Never substitute one for the other in a study.

A live unsupported operation, such as a fillet, taper, blind cut or arbitrary
loft, stops the exchange before files are written. Use the scene command for
the ordinary digital review. Keep the editable journal for subsequent changes.

## Source and representation boundaries

`model.scene.json` retains the exact input to the CLI. Its schema is
`vectie.moonmold.native-scene.v1` or `vectie.moonmold.native-scene.v2`.
Units are `mm` and the coordinate frame is
`z-up-right-handed`. For example

```json
{
  "schema": "vectie.moonmold.native-scene.v1",
  "units": "mm",
  "coordinate_frame": "z-up-right-handed",
  "objects": [
    {"id":"housing","material":"blue","rgb":3368601,"presentation_only":false,
     "shape":["Rounded",120,70,15,4,32]}
  ],
  "views": [
    {"name":"front","width":640,"height":480,"eye":{"x":1,"y":-2,"z":1},
     "up":{"x":0,"y":0,"z":1},"hide":[]}
  ]
}
```

Use 1–128 uniquely named objects and 1–4 named cameras. The eye is a
direction toward the viewer. The rasterizer fits visible geometry and uses
depth testing and 2×2 supersampling. Views are 64–2048 pixels per side with
at most two million pixels each. A scene allows 6,000 shape nodes, depth 48
and at most 500,000 triangles.

| Shape tag | Arguments in order |
| --- | --- |
| Box | Width, depth, height from the lower corner |
| Cylinder | Bottom diameter, top diameter, height, segment count. XY centered at Z=0 |
| Rounded | Width, depth, height, corner radius and segment count. XY centered at Z=0 |
| Loft | Two matching counterclockwise horizontal rings of XYZ points |
| Move | XYZ offset and child |
| Transform | Rigid frame with x, y, z and origin vectors, then child |
| Cut | Base and a list of cutters |
| Join | List of solids |

Every component must have positive volume and pass closure and winding checks.
The report records any numerical gap repairs. These checks do not establish
assembly clearances, physical behavior or manufacturing suitability.
Overlapping component envelopes remain separate. Do not sum their volumes
as a union. `presentation_only` objects appear solely in the requested PNGs
and source, outside the 3MF, colored GLB, STL and assembly bounds. GLB uses
metres and Y-up. The 3MF and STL use millimetres and Z-up. STL part numbering
uses the original zero-based object index. The final `scene-manifest.json`
records object topology, volumes, assembly bounds, byte counts and CRCs.
The building adapter adds `input-plan.json` and `native-evidence.json` with
SHA-256 identities, input references and an explicit digital-only claim.

## Section operations in v2

Version 2 accepts the original forms and the four tags below. Version 1
rejects these tags, including inside a transform or boolean. A profile
ring is a counterclockwise array of 3–256 XYZ points with no repeated end.
For a different working frame wrap the form in `Transform`.

| Tag | Arguments in order | Meaning |
| --- | --- | --- |
| Blend | Lower and upper horizontal rings | Pair corresponding samples, split warped sides and cap both ends. Equal counts and positive height are required. |
| Revolve | XY ring at Z = 0, degrees, sectors | X is radius, Y is axial height. Rotate clockwise around +Z viewed from above. A full turn shares its seam. |
| Sweep | XY ring at Z = 0, array of 2–64 XYZ stations | Transport the section from the first tangent along an open polyline. Miter adjoining spans. |
| Common | Left solid, right solid | Keep their volumetric intersection. An empty result cannot be exported as a component. |

Revolutions allow 0.01–360 degrees and 1–256 sectors with at most 90
degrees per sector. Sweeps and revolutions allow up to 8,192 sample
positions per operation. Blends check seven intermediate rings. Sweeps
check local folds. These checks do not prove global separation in a
self-approaching rail or continuous validity between samples.

The scene retains the evaluated section samples. Keep the v13 design
to recover editable curves, reference identities and driving dimensions.

## Integrations

- MCP exposes `moonmold_native_building` with the existing bounded request
  fields. The default CLI command is `build`, with `native-build` as an
  alias. These paths never probe Blender.
- Flow uses `native-building`, input `moonmold-building-plan-v1`, output
  `moonmold.native-building-result.v1`, and authority `workspace-mutation`.
  The one input must match the ordered artifact digest. Attestation checks the
  retained draft and artifact identities without regenerating missing evidence.
- The building adapter accepts native requests only. Unsupported .blend
  files and provider-specific proof requests are rejected. Existing evidence
  keeps its original classification. No project conversion is performed.
- Package the standalone native CLI and the Node layout/drawing clients with
  `moon run scripts/package_native_scene.mbtx -- /Users/kq/moonsuite/development/dependencies/<fresh-directory>`.
  Supply the package as a whole. The consumer pins the SHA-256 of
  `scene-runtime.json`, then verifies each listed file before use. A different
  compiler, host or source revision may change the digest. Review the new
  runtime before updating a pin. The consumer never imports sibling source.
- Compare an old and a regenerated console layout with
  `moon run scripts/compare_console_layouts.mbtx -- ORIGINAL.layout.json REBUILT.layout.json`.
  This checks ordered IDs, world bounds and signed volumes for STL instances.
  It does not compare surfaces point by point. R1 label artwork is flagged
  separately and subject to the same bounds and volume checks.
