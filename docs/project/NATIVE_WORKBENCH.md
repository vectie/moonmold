# Native MoonMold

The main branch runs MoonBit on the native target. The previous browser
application and its adapter tests are preserved at
[c108707](https://github.com/vectie/moonmold/tree/c108707). Reports about
canvas gestures, agents or the force worker in older documents describe
that implementation. Keep old journals and their source files intact.

## What runs

| Program | Input | Output |
| --- | --- | --- |
| [moonmold](../../cmd/workbench) | An exact scene, supported STEP part or building plan | Local workbench or a new directory of digital artifacts |
| [moonmold-native-cad](../../cmd/native_cad) | Native scenes, recipes, assemblies, tables and drawing plans | Native scene, exchange and analysis results |
| [moonmold-moonflow](../../cmd/moonflow_adapter) | Versioned MoonFlow requests | Capability, health, invocation and reconciliation receipts |

The workbench serves one model on IPv4 loopback. It prints the address
after binding. A browser displays ordinary HTML, CSS and a MoonBit-rendered
PNG. The page accepts same-origin form submissions. Each form refers to
one revision. A stale tab must reload before editing. Keep the service
local. Stop it with Ctrl+C.

```mermaid
flowchart LR
  Input[Scene, building plan or STEP] --> Source[Native scene JSON]
  Source --> Check[Exact MoonBit boundary checks]
  Check --> Accepted[Accepted model]
  Accepted --> Preview[Derived PNG and measurements]
  Accepted --> Files[Scene JSON and STEP]
  Preview --> Form[HTML form]
  Form --> Draft[Proposed change]
  Draft --> Check
  Check -->|Failure| Error[Show error and keep accepted model]
  Accepted -->|Undo or redo| Source
```

**Creation and revision.** Start with a plate, box or cylinder. Select a
part to edit a primitive size, translated cylindrical cutter diameter or
translation. Use the view selector to check the result from four angles.
The source editor also accepts the full exact scene grammar supported by
the kernel. Undo and redo are in memory with up to 40 previous edits.
Save the scene to keep the model. Session history is not serialized.

**Scope.** The building reader converts the dimensions and centred positions
of box and cylinder components. The command preserves the original input
in `source.txt`. It does not verify reference images, infer scale or issue
the old operator's review receipts. Use the dedicated native assembly
import command for a STEP product tree. A workbench import reads the
analytic parts. A scene with only presentation geometry or a shape that
cannot pass exact exchange checks cannot become the active model.

**Temporarily unavailable.** The previous browser journal, pointer-driven
feature and assembly editors, WebGL navigation, AI proposals, force studies,
reference-layout and DXF conversion clients, Node MCP server and their
browser tests are outside this build. The native CLI still provides
configuration, drawing, assembly and motion operations. These do not imply
equivalent interactive controls.

## Build and verify

From the repository root, choose a fresh directory under the suite root.
The native toolchain needs a C compiler. No package-manager installation
for a browser or script runtime is involved.

```sh
moon fmt
moon info --target native
moon check --target native --warn-list +unnecessary_annotation
moon test --target native --release --strip
run=$(mktemp -d /Users/kq/moonsuite/moonmold.XXXXXX)
moon run scripts/package_native_scene.mbtx "$run/package"
moon run scripts/verify_native.mbtx "$run/package/bin" "$run/checks"
"$run/package/bin/moonmold" serve 8080
```

The package includes the three executables and their digests. The verifier
checks the checkout, compiles both demo fixtures, compares four derived
files to an independent cold rebuild from each saved scene, and reopens
both STEP files to verify the object counts. The two original plans produce
three and four objects respectively. The workbench tests check a hole edit,
STEP reopening, rejection without mutation, undo and redo, translation,
localized pages, projection changes and building placement.

## Restoration order

1. Restore direct geometry selection and visible feature history. Verify
   each saved pick and its owner before accepting a revision.
2. Connect native configuration and assembly commands to the same form
   review. Compare adjacent sizes and show the first broken reference.
3. Restore force and AI through typed native contracts. Verify study
   lineage against the source revision. Keep proposals separate from
   accepted edits.
4. Port reference workflows with their fixtures and independent geometry
   checks. Restore a capability only after it works from the packaged
   application without a script runtime.
