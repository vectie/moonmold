# MoonMold product contract

Class: domain pack
Maturity: early digital-model alpha
Last reviewed: 2026-12-29

## Outcome

MoonMold converts governed spatial intent, references and constraints into
editable digital models with explicit representation lineage and validation
evidence.

## Ownership

MoonMold owns semantic spatial operations, editable model artifacts,
representation transformations, validation findings and manufacturing-candidate
preparation. It does not own arbitrary scripts, general CAD claims, structural
certification, machine control, robot control or fabrication authority.

## Capability status

| Capability | Status |
| --- | --- |
| Backend-neutral artifact and lineage contracts | available |
| Bounded semantic operation validation | available |
| In-process mock backend | available; fixture/reference evidence |
| Durable MoonFlow v2 invoke/reconcile/health | available |
| [Local native workbench](project/NATIVE_WORKBENCH.md) | form-based creation, dimensions, translations, selection and undo |
| [Native building plans and scenes](NATIVE_SCENE.md) | geometry conversion, scene export and native rendering |
| [Native CAD](NATIVE_CAD.md) | recipes, analytic solids, assemblies and derived projections |
| [Freeform modeling](project/FREEFORM_TO_DELIVERY.md) | native kernel cases with documented limits |
| [Returning sections](project/FREEFORM_TO_DELIVERY.md#follow-a-section-through-a-reversal) | form a closed window, shorten its cutter to leave an imprint, or divide two transverse periodic sheets and thicken selected regions |
| [Twisted cuts](project/FREEFORM_TO_DELIVERY.md#find-winding-cuts-from-the-rails) | intersect a periodic sleeve and a transverse sheet, reshape the middle of [both surfaces](project/FREEFORM_TO_DELIVERY.md#bend-both-surfaces), keep and thicken a winding strip |
| [Spiral strips](project/FREEFORM_TO_DELIVERY.md#cut-a-spiral-across-multiple-turns) | draw a closed outline spanning several turns, split it repeatedly, select individual visits to a cutting plane and export a sewn solid |
| [Winding bands](project/FREEFORM_TO_DELIVERY.md#join-winding-rims-through-multiple-crossings) | edit two single-turn rims on a periodic sheet, cut, restore openings and thicken with STEP verification |
| [Editable radius stations](project/FREEFORM_TO_DELIVERY.md#edit-the-radius-stations) | add, move and remove interior radii on a size override or a spatial intersection round, retain the directed pick through repair |
| [Blind loft and sweep passages](project/FREEFORM_TO_DELIVERY.md#stop-a-passage-at-a-planar-floor) | editable opening side and floor station, planar floors with verified clearance |
| [Geometric drawing controls](project/FREEFORM_TO_DELIVERY.md#geometric-controls-on-freeform-parts) | profile, flatness, connected analytic cylinders and three plane orientation rules with one datum, for review |
| Prior browser journals, AI controls, interactive force studies, reference tools and Node services | retired pending native migration |
| Fabrication authorization | excluded |

## Representation truth

Editable source, presentation, simulation and manufacturing-candidate artifacts
are related siblings with explicit known losses. A rendered or printable output
cannot silently replace engineering geometry. Reference fixtures and native
CAD builds retain distinct evidence classes.

## Pack and adapter contract

`pack.json` is the installable product boundary. Public operations stay semantic
and typed, and no shell, arbitrary Python, expression, or URL execution is part
of the pack API. The native MoonFlow adapter handles typed requests.
The standalone workbench preserves local geometry separately from pack
operation receipts.

## Authority and evidence

The current authority ceiling is digital artifact creation. Every adapter
receipt records backend qualification, input digests, operation, outputs,
validation and concrete unknowns. A manufacturing candidate is analysis data,
not authority to start a printer, machine or robot.

## Verification

Run the [native build, tests and portable package checks](project/NATIVE_WORKBENCH.md#build-and-verify).

## Release gates and next milestones

- Expand beyond primitive/building procedures without adding arbitrary code
  execution.
- Exercise interrupted native builds and concurrent-writer exclusion.
- Keep manufacturing and physical effects behind separate product-owned
  authority.
