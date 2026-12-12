# Native MoonBit CAD

MoonMold owns the reusable `cad/solid`, `cad/recipe`, `cad/format` and `cad/batch`
packages. They evaluate finite editable solid recipes, mesh boolean operations,
validate topology and export 3MF and PNG without OpenSCAD, Python, JavaScript,
Blender or a sibling source dependency. Existing adapters remain independent.
This is engineering-review tessellation, not an exact B-rep or a fabrication
authority. MoonRobo owns robot simulation/execution. MoonLink owns integration.

Build the component:

```sh
moon build --target native --release cmd/native_cad
moon run --target native cmd/native_cad -- version
```

The executable is `_build/native/release/build/cmd/native_cad/native_cad.exe`.
Its bounded operations are:

```text
native_cad version
native_cad scene-version
native_cad scene REQUEST.json EMPTY_OUTPUT_DIRECTORY
native_cad batch REQUEST.json EMPTY_OUTPUT_DIRECTORY
native_cad verify REQUEST.json OUTPUT_DIRECTORY
native_cad verify-editable REQUEST.json OUTPUT_DIRECTORY
native_cad preview SELECTION.json MESHES.json
native_cad recipe INPUT.recipe.json OUTPUT.3mf
```

See [Native scenes](NATIVE_SCENE.md) for named multi-material assemblies,
camera views, building-plan conversion, runtime packaging and rebuild checks.

`version` returns `vectie.moonmold.native-cad.batch.v1`. `batch` accepts that exact
schema, millimetres, a project identifier, 1–512 part records, up to 128 dimensional
envelopes, and a `vectie.moonmold.assembly.v1` assembly with 1–4096 instances.
Part records contain `part`, positive integer `quantity`, positive
`density_kg_per_mm3`, and `shape`. Instance records contain `part` and a rigid
`frame` with `x`, `y`, `z` basis vectors and `origin`. Vectors have numeric
`x/y/z` coordinates. Reflection is explicit and preserves mesh winding.

Names contain only ASCII letters, digits, `-` and `_`, up to 64 characters.
Recipes have at most 64 nesting levels and 20,000 operation nodes. Dimensions
are finite and bounded to 10,000 mm. Cylinders use 3–1024 facets. There are no
script, expression, subprocess, URL-fetch or device operations in this contract.
The CLI only reads supplied local request files and writes declared local exports.

Shapes serialize as arrays with a constructor followed by its arguments:

| Shape | Arguments |
| --- | --- |
| `Box` | width, depth, height |
| `Cylinder` | lower diameter, upper diameter, height, facet count |
| `Rounded` | width, depth, height, corner radius |
| `Capsule` | two XY vectors at Z0, diameter, extrusion height |
| `Hull` | XY vectors at Z0, extrusion height |
| `Rod` | start vector, end vector, diameter |
| `Join` | array of child shapes |
| `Cut` | base shape, array of tool shapes |
| `Transform` | rigid frame, child shape |

Standalone recipes use `vectie.moonmold.shape.v1`, `part`, `units: "mm"` and
`shape`. The old `vectie.moonlink.shape.v1` spelling remains an input alias.
New output uses the MoonMold schema. This new contract does not alter existing
MoonMold semantic-operation schemas or the Blender authority boundary.

Outputs include named 3MF meshes, PNG previews, derived recipe snapshots,
assembly data and `vectie.moonmold.native-cad.report.v1`. No success manifest is
written until the whole export finishes. `verify` binds the request and output
bytes with CRC32, verifies quantities/densities, volume/mass arithmetic, recipe
identity and closed, consistently oriented manifold parts. CRC32 detects
accidental changes. It is not cryptographic provenance. MoonLink separately pins
the Git revision and records the installed executable's SHA-256 digest.

Use `verify-editable` for a delivery that must reopen. In addition to the
existing checks it requires each part recipe and verifies that the parsed
`assembly.json` equals the assembly in the input. Retain the original request
alongside the delivery. Assembly JSON alone lacks shape and envelope definitions.
The original `verify` keeps its v1 coverage for existing callers.

The [design workbench](EDITABLE_DESIGN.md) uses `preview` via a fixed local
adapter. The input has two fields, `request` holding the batch and `names`
holding unique part or envelope names. An empty list only validates the
request. Results map requested names to local meshes and, for parts, volume and
numerical repair diagnostics. The limit is 500,000 returned triangles per
selection. Preview creates no delivery manifest or approval.

Mesh cleanup welds within 0.00001 mm, cancels coincident triangles and seals only
isolated numerical boundary loops spanning at most 0.001 mm. Repairs are reported.
Larger openings and remaining topology defects reject output. Presentation and
manufacturing candidates remain derived siblings of editable intent. Volume
agreement does not prove dimensional equivalence or physical qualification.

The archived T1 acceptance export belongs to the historical MoonMold
evidence tree under `evidence/native-cad/t1-r03/exports`. Its authored
models remain in [MoonLink](https://github.com/vectie/moonlink/tree/main/models/t1).
Historical R02/R03 geometry and generating scripts are preserved byte-for-byte
under that archive's `legacy/` directory for existing evidence hashes.
The current CAD kernel runs independently of the archive.
No T1-specific model generation or actuator control code is part of this kernel.

Consumers should exchange the versioned JSON and pin this component's Git
revision. Do not add local sibling-repository imports. Local development source,
test, input and output artifacts stay under `/Users/kq/moonsuite`.
