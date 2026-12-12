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
   leg mesh is reused. Preview shows 72 → 68 mm, 2 mm short of the target.
   Cancel keeps 72 mm. Apply keeps the 68 mm result and its witnesses.
   A current observation can still miss its target.
3. Change the leg width to see the difference. Both occurrences depend on
   that shape. Quantity and density are separate inputs under **Inventory
   and density**. Quantity changes no placement.
4. **Save design** downloads the original text, revision chain and saved check
   definitions with available observations. Reopen it through **Open design**. **Changes** compares the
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
| Editable design v1 or v2 | Original input and ordered operations | Opening checks the source, parent chain, action digests and current head, then projects the result. |

**Continue in design** from the profile editor starts with the current
extrusion recipe. Both bridges start independent local histories. Back returns
to the previous workspace. Import errors leave the previous workspace in place.

An occurrence key such as `i2` identifies an original slot within one source
history. Reordering carries the key with it. A newly imported batch starts
a different history. Never infer matching occurrences between files by name.
The workbench edits existing scalar leaves and translation. It preserves
basis vectors and does not synthesize missing design features from a mesh.

## Pick the quantity that matters

**Observe distance**, **Minimum gap** and **Intended contact** use the nearest
points on the represented triangle surfaces. Surface witnesses can sit on a
display outline. They do not establish clearance across an entire footprint.
In **Edit → Representation and datums**, declare whether an instance represents
a full model, envelope, outline, cropped section or an unspecified reference.
Native parts start as models, envelopes as envelopes and references as
unspecified. The role belongs to this occurrence. It does not change the mesh.

Use **Inspect → Directional gap** for a signed distance along a world axis.
Name the goal and give its required footprint as four millimetre values in
the order shown. For Z, enter X minimum, Y minimum, X maximum, Y maximum.
Both reference surfaces must cover that whole rectangle.

- **Full box faces** uses the positive face of A and negative face of B on
  the selected axis. Both need a full-model role and verified closed,
  axis-aligned rectangular geometry. A gap can be negative. The signed
  result is scoped to these faces.
- **Declared nominal planes** uses explicit design datums. On each instance,
  enable **Define nominal plane**, enter its name, normal axis, world
  coordinate and coverage. Preview and apply. This defines one plane per
  occurrence and axis. Translations move it with the occurrence. Shape edits
  clear its binding. The answer describes the supplied nominal dimensions.
  It proves neither the source shape nor a real specimen conforms to them.

For example, declare two Z planes at 11.5 and 14.6 with coverage
`-12, -20, 12, 20`. A footprint of `-10, -10, 10, 10` gives 3.10 mm.
A wider footprint beyond either boundary gives an unresolved check. A wire
or cropped section alone can never establish this nominal result.

Reversed surface pairs ask which goal to keep. Directional checks preserve
order and distinguish names. Repeating a named directional check on the same
ordered pair replaces its goal. Original decisions remain in the journal.

## Edit a shared definition

Use the parameter search on long recipes. **Name this dimension** binds a
human name to the exact source field in this history. The named buttons show
units and lead back to the original field. Naming never links equal values
or transfers bindings to a different imported source. Clear a name to remove it.

For a repeated native part with at least two inventory units, **Make a local
variant** assigns one unit and the selected placement to a new identifier.
The variant copies the definition, density and existing parameter names before
applying its edits. All other occurrences retain their definition. Review the
quantity and placement counts when a view contains only part of an inventory.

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
uses the original field number displayed beside a parameter minus one. A changed parent
requires a fresh proposal. The editor accepts no executable content.

### Compare alternatives

With the example legs measured at 72 mm and a 70 mm minimum, choose
**Compare moves to target** in Inspect. The workbench offers translations of
A, B or both for full boxes separated on exactly one world axis. For the side
effects, first save two additional surface observations from i2 and i3 to the
space envelope i4. Compare the two moves with the equal split. X7 and X85
leave 5 mm on each side. Only saved questions enter this comparison.

Use **Download alternatives** to exchange the proposals with a reviewer or
assistant. Import the file in **Review a proposed edit**. Each option uses the
same current head. Edit values are absolute. Every action names its previous
numeric value in `from`. Select an option and preview the entire edit before
applying. The name and optional reason appear under **Changes**. Undo removes
the group as one revision. Local generation uses geometric rules. The
workbench does not call a language model or send designs to another service.

```json
{
  "schema": "moonmold.design-proposal.v2",
  "parent": "<full current SHA-256 from Changes>",
  "alternatives": [
    {"name":"Move left","actions":[
      {"kind":"move","id":"i2","field":"x","from":6,"value":8}
    ]},
    {"name":"Split equally","actions":[
      {"kind":"move","id":"i2","field":"x","from":6,"value":7},
      {"kind":"move","id":"i3","field":"x","from":86,"value":85}
    ]}
  ]
}
```

The file limit stays at 16,000 bytes. V2 supports 1–4 options with 1–23
numeric edits each, reserving a journal slot for the choice. Duplicate writes
to the same shared scalar are rejected, even through different occurrences.
An option that fails projection is unavailable. An incomplete check remains
visible so an exploratory decision cannot be mistaken for verification.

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
  Diff --> Pair
  Report --> Apply{"Apply?"}
  Report --> Saved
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
  witnesses. Cyan identifies A and pink identifies B. Individual observation
  downloads remain available. Directional observations use
  `moonmold.axis-observation.v1` and report the planes and footprint.
  Mesh hashes cover JSON-serialized placed vertices and triangles before GPU
  normalization. Reference losses and available native loop repairs travel
  with the inputs.
- Only closed, consistently wound axis-aligned rectangular shells with full
  face coverage receive a solid relation. Other meshes report **unknown**.
  A positive surface distance can occur inside a larger object. Zero can
  represent touching or crossing. Views, witnesses and manufacturing candidates
  carry no physical authority. Construction release stays false.

## Recover and verify evidence

Design v1 remains readable. New metadata or observations use
`moonmold.editable-design.v2` with a separate `observations` array beside the
original revision chain. The latest 256 receipts travel with the design.
Each stores SHA-256 of the serialized observation, including source, originating
revision, roles, inputs, measurement policy and outcome. The journal remains
the authority for goals, bindings and changes. Checksums detect drift. They
do not certify an author or create an approval.

Opening validates receipt checksums and ancestry, then compares the current
detailed geometry, poses, scope and policy. Bounds cannot verify a witness.
Large assemblies defer verification until detail is loaded for the pair.
Missing or mismatched observations leave a question available for measurement.
A new threshold may reinterpret a surface distance. A quantity edit leaves a
matching distance usable. Reused results identify the originating revision
and receipt digest. A fresh observation supersedes a previous one for the
same inputs. History restoration drops receipts from later revisions.

Preview evaluates affected checks with a budget of 12 new pair computations
per candidate. **Stop calculation** discards the candidate. Budget exhaustion
or unavailable geometry produces no partial answer. **Measure & remember**
allows an explicit repeat on a selected pair. Choosing a new revision never
transfers an earlier human review or construction release.

See the [intent plan](project/INTENT_PLAN.md) and [earlier assembly
acceptance record](project/DESIGN_PLAN.md) for tested cases.
