# Open, revise and inspect a digital assembly

Start the operator from a MoonMold checkout under `/Users/kq/moonsuite`.
Use Node 20+, a WebGL2 browser and a local MoonBit installation with the native
target for solid recipes. A profile or reference branch uses the existing Node
reader. No Blender process is needed for this workflow.

```sh
mkdir -p .tmp/design
npm run operator -- --workspace "$PWD/.tmp/design" --port 4193
```

Open [the local workbench](http://127.0.0.1:4193/). Choose **Try an assembly**
or **Open design**. The existing reference tools remain available. Use
`/index.html` for the separately built semantic operator.

## Try one change

1. In the example, select **leg · i2**. In **Inspect**, select **leg · i3**,
   choose **Minimum gap**, enter 70 mm and choose **Measure & remember**.
   The represented surfaces are 72 mm apart. Download the observation.
2. In **Edit**, change X from 6 to 10 and preview. Only i2 moves. The shared
   leg mesh is reused. The two-instance check needs another measurement.
   Cancel to revert, or apply and rerun the saved check. The new gap is 68 mm.
3. Change the leg width to see the difference. Both occurrences depend on
   that shape. Quantity and density are separate inputs under **Inventory
   and density**. Quantity changes no placement.
4. **Save design** downloads the original text, revision chain and saved check
   definitions. Reopen it through **Open design**. **Changes** compares the
   current state with the original, exposes digests and lets you restore any
   earlier revision. Redo is local to the session and clears on a new branch.
   Save a copy before branching if both histories matter.
5. Use **Current batch request** for the [native builder](NATIVE_CAD.md).
   Store the exact request with its output and run `verify-editable`. Review
   of a prior delivery stays with that delivery.

## What each input retains

| Input | Local scope | Recovery |
|---|---|---|
| Native batch v1 | Parts, envelopes, frames, repeated occurrences, quantity and density | Keep the complete request. A standalone assembly lists unresolved definitions. |
| Native shape v1 | Editable scalar dimensions and one local placement | Exporting the recipe alone omits placement. The CLI's legacy shape alias is also read when it has a part name. |
| Extrusion v1 or v2 | Height, outline, cutout if present and local translation | Save the design for both pose and recipe. Retain any original drawing separately. |
| Reference layout v1 | Embedded sources, existing transforms and translation edits | Use **Export → Continue in design** from the layout. A derived OBJ may identify a recipe by digest only. Open the source recipe for shape edits. |
| Editable design v1 | Original input and ordered operations | Opening checks the source, parent chain, action digests and current head, then projects the result. |

**Continue in design** from the profile editor starts with the current
extrusion recipe. Both bridges start independent local histories. Back returns
to the previous workspace. Import errors leave the previous workspace in place.

An occurrence key such as `i2` identifies an original slot within one source
history. Reordering carries the key with it. A newly imported batch starts
a different history. Never infer matching occurrences between files by name.
The workbench edits existing scalar leaves and translation. It preserves
basis vectors and does not synthesize missing design features from a mesh.

## Propose a change for review

Change one or more values, expand **Review a proposed edit** and choose
**Download proposed changes**. A reviewer opens the same design revision,
selects the same occurrence and loads that JSON. Review the values and
affected occurrences before applying. The file itself grants no approval.

```json
{
  "schema": "moonmold.design-proposal.v1",
  "parent": "<full current SHA-256 from Changes>",
  "actions": [{"kind": "move", "id": "i2", "field": "x", "value": 10}]
}
```

An assistant can produce the same file. Use 1–24 distinct numeric fields on a
single selected occurrence, up to 16,000 bytes. `move` uses absolute x/y/z in
millimetres. `inventory` uses `quantity` or `density_kg_per_mm3`. `parameter`
uses the zero-based index in the displayed parameter list. A changed parent
requires a fresh proposal. The editor accepts no executable content.

## Architecture and evidence

```mermaid
flowchart LR
  Input["Batch / recipe / profile / layout"] --> Read["Source text + SHA-256"]
  Saved["Saved design"] --> Read
  Read --> Doc["Definitions + occurrences + check intent"]
  Proposal["Typed proposal or manual change"] --> Preview["Candidate revision"]
  Doc --> Preview
  Preview --> Validate["Native CAD / profile / layout reader"]
  Validate --> Mesh["Local meshes + placement"]
  Mesh --> View["View or isolate"]
  Mesh --> Pair["Two detailed surfaces"]
  Pair --> Report["Observation + witnesses + limits"]
  Report --> Decide["Human review"]
  Decide --> Proposal
  Preview --> Diff["Affected instances and checks"]
  Diff --> Apply{"Apply?"}
  Apply -->|yes| Doc
  Apply -->|cancel| View
  Doc --> Saved
  Doc --> Export["Current source"]
  Export --> Build["Batch + verify-editable"]
```

- `moonmold.editable-design.v1` embeds source text up to 20 MB. The initial
  head is SHA-256 of that UTF-8 text. Each row hashes UTF-8
  `JSON.stringify([parent, actions])` in stored key order. Limit 128 rows.
  Digests support replay and mismatch detection. They authenticate no author.
- Opening more than 32 definitions or placements, or a serialized native
  request longer than 350,000 characters, uses conservative display bounds.
  Select **Load detailed geometry** and **Isolate** to see one source mesh.
  Measurement loads both detailed occurrences. Small assemblies use full
  geometry. The local preview caps placed geometry at 750,000 triangles.
- A shape change rebuilds its definition on demand. Translation reuses the
  local shape and repositions the occurrence. Native validation still runs.
  Camera motion never triggers a rebuild. A worker indexes only the measured
  pair. [Surface search](REFERENCE_SEPARATION.md) stops on budget exhaustion
  and returns no partial minimum. The two surfaces may contain at most
  200,000 triangles in total.
- `moonmold.design-observation.v1` binds source and revision, local definition
  or reference identity, placed mesh digests, poses, intent and triangle
  witnesses. Cyan identifies A and pink identifies B. The observation is a
  separate download. Reopen and rerun a saved check for the current revision.
  Mesh hashes cover JSON-serialized placed vertices and triangles before GPU
  normalization. Reference losses and available native loop repairs travel
  with the inputs.
- Only closed, consistently wound axis-aligned rectangular shells with full
  face coverage receive a solid relation. Other meshes report **unknown**.
  A positive surface distance can occur inside a larger object. Zero can
  represent touching or crossing. Views, witnesses and manufacturing candidates
  carry no physical authority. Construction release stays false.

See the [plan and acceptance record](project/DESIGN_PLAN.md) for tested cases.
