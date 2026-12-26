# Factory 01 board transfer

MoonMold builds the bench, stock tray, four-point supports, bare PCB, open
receiver, recesses and screw proxies, inspection pad, camera assembly and
mounting allocation. The trial asks whether the two stations fit on the deck
and whether a centred pickup encounters a known component. MoonRobo owns the
motion screen. The files contain no device instructions.

## Run and inspect

Build from a pinned MoonMold revision. Check the protocol string before
invoking the generator. Each export needs a new or empty output directory.

```sh
moon build --target native --release cmd/native_cad
cad=_build/native/release/build/cmd/native_cad/native_cad.exe
test "$("$cad" factory-version)" = vectie.moonmold.factory.v1
mkdir -p evidence/generated
"$cad" factory fixtures/factory-01/job.json evidence/generated/t2-cell
"$cad" factory fixtures/factory-01/console.json evidence/generated/r01-cell
"$cad" scene evidence/generated/t2-cell/cell-1/model.scene.json evidence/generated/replay
diff -rq evidence/generated/t2-cell/cell-1 evidence/generated/replay
```

Start with `cell-1/workcell.png`. The pale connector blocks and orange
pickup obstruction illustrate future component locations. The source and
seated boards show two states of the same operation. `clearance.png` shows
the plan view with +40 mm access guides. `seat.png` isolates the bare
substrate, standoffs, screws and receiver. Open `model.scene.json` using
**Open design** in the [MoonMold workbench](EDITABLE_DESIGN.md) to inspect,
move or edit individual parts. Keep edited designs in a fresh revision.
For a new scored trial edit the job and regenerate. Editing a scene directly
does not update the report or the associated motion inputs.

Every scene uses [native scene v1](NATIVE_SCENE.md). The component
manifest records topology, volume, file sizes and CRCs. GLB, STL and 3MF
exclude presentation guides. An overlap can leave two individually closed
solids. Check the report even if every solid exported successfully.

## Exchange contract

The [T2 job](../fixtures/factory-01/job.json) and
[console job](../fixtures/factory-01/console.json) show the portable
`moonsuite.factory.job.v1` fields. The native command accepts one
`factory-01` job with 1–64 distinct case IDs. Extra metadata is ignored.
The payload is a trial input in kg. MoonMold does no load analysis.
Coordinates are mm with X forward, Y left and Z up from the floor.
`pick_mm` and `place_mm` locate the top centre of an axis-aligned PCB.
The approach yaw in degrees is a robot parameter. Each layout uses one
bench specification. Substituting a wrist or platform preserves the bench.

| Field | Accepted values |
| --- | --- |
| Product and revision | `t2-compute` / `rev-n`, `robot-console` / `r01` |
| Population | `bare` by default, `populated` tests centred pickup |
| Layout | `standard`, `near` |
| Platform and wrist | `manual`, `dedicated`, `fixed-arm` at 0 mm or `t1` at 66 or 110 mm |
| Trial bounds | X/Y ±2000 mm, Z 790–920 mm, yaw ±180°, payload above 0 through 50 kg |

`parameters.json` retains the consumed parameters with explicit defaults.
Identical pick and place triples reuse a single scene. Each distinct pair
gets a new `cell-N` directory in first appearance order. The command writes
`geometry.json` last after all native scenes have passed solid evaluation.
Failure to write that file leaves an incomplete run. Discard the partial
output and rerun to a fresh destination.

In `moonsuite.factory.geometry.v1`, match each case ID and its `input`
fields to the motion candidate. Use `scene` and `manifest` relative to the
report directory. Read `fits`, `gap_mm`, `reason`, `limiting_pair` and all
`checks`. The report includes world-space station bounds and board-local
mounting centres. The output always declares `measured`, `released` and
`physical_effects` false.

## Geometry and evidence

| Source | Incorporated dimensions in mm |
| --- | --- |
| MoonWatt `0eada018`, `public/t2-n/T2.kicad_pcb`, `T2.json`, `T2.placement.csv` | T2 Edge.Cuts 122 × 111.5 × 1.6. H1–4 Ø3.2 at pitch 113 × 102.5. H5–8 Ø2.2 at X 13.5/59.5 and Y 31/95 from top left. |
| MoonLink `a3cef47f`, `products/robot-console/r01/{console.json,BUILD.md}`, `engineering/t1-console-r2/carrier/t1-console-r2-carrier.pcb.json`, `scripts/build-robot-console-r01.mbtx` | R01 carrier 84 × 63 × 1.6. Mounts Ø3.2 on 76 × 50. Rear housing footprint allocation 232.30 × 115.69. |

Both are conservative rectangular stock envelopes. The R01 hole rows at
6 and 56 mm put their mean 0.5 mm above the outline centre. The rear bore
rows are −44 and +6 mm from the housing centre. This trial locates the
housing 19.5 mm above the board centre along Y to align those axes. The
existing R01 assembly places the carrier 19 mm below the housing centre.
Review this discrepancy before making a fixture.

Provisional station dimensions include a 670 × 500 deck at Z 780, a
112 × 112 mounting plate, tray outer allowance 12 with 4 mm walls and
T2 receiver allowance 8 with 2 mm walls. The R01 open receiver uses 2 mm
straight walls in place of the sculpted rear surface. The seat includes
a 2 mm floor and 4 mm supports on R01. T2 reserves 8.5 mm for a nominal
6.5 mm rear J35 allocation and 2 mm margin at Z 800. Lower datums can
reduce the available support height, recorded as `supports_mm` for pickup
and placement. Fasteners use a Ø3 × 5 shaft and Ø5.5 head. These are
engineering assumptions, with no purchased part or thread claim.

## Read the result

- Station clearance is the larger of the two signed axis gaps. A negative
  value means overlapping footprints. Diagonal separation is conservative.
  Board fit uses the smallest side gap to straight inner walls. Deck edge
  checks use the rectangular boundary. The score is the minimum over the
  reported tests. Zero contact fails. Corner radii, fastening tolerances,
  seal quality and collision-free motion need separate checks.
- The T2 fixture leaves 2 mm on each side in both nominal layouts. The
  shifted tray at [300, 200, 800] intersects the receiver by 31.5 mm.
  Shifting the standard tray to [285, 285, 800] instead overlaps the
  inspection pad by 12 mm.
- For a populated trial the report includes the signed distance between
  a centred Ø24 cup and one known obstruction. J5 blocks T2 by 10.02 mm.
  The Feather envelope blocks R01 by 23.5 mm. This disqualifies that pickup
  method across the compared platforms. A proposed off-centre cup or edge
  grip needs its own geometry and motion evidence.
- No PCB seal, connector, wire, optics, process, guarding, structural load,
  human access or assembled product has been qualified. Workcell meshes
  are review artifacts. No fabrication or equipment operation is released.
