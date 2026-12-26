# AI-native modeling in MoonMold

## Decision

Translate what someone wants to make into the same editable geometry they
can change by hand. [Claude 3D Builds](https://support.claude.com/en/articles/19151300-get-started-with-claude-3d-builds)
shows the value of starting with a description and pointing out a change.
Our starting point is the [feature history](PARAMETRIC_PLAN.md), native
projection, affected-check preview and explicit user choice.

| Phase | Delivery | Exit test |
| --- | --- | --- |
| 1. Intent | Define a bounded, local planner protocol for creation, face operations and edits to selected features. | Unknown operations, vague requests and invalid dimensions cannot silently become confirmed geometry. |
| 2. Inference | Use a local model with structured output. Limit context to the brief, stock, local face and feature parameters. | Run real inference. Handle a missing model, cancellation or an incomplete answer without changing the design. |
| 3. Construction | Compile the proposed steps into stock, sketches, patterns and ordered operations. Keep user references intact. | Generate a mounting plate, an enclosure and a bracket. Resize, edit a selected hole and re-evaluate its pattern. |
| 4. Workbench | Offer creation from blank and edits on a selected part. Show dimensions, provenance, native preview and affected checks. | Revise the proposal manually or discard it. Apply once, undo once. |
| 5. Replay and qualification | Retain the resolved tree and request with the accepted revision. | Reopen offline across chapters, continue by hand and compare native outputs. Exercise English and Chinese on desktop and phone. |

Only the local operator calls a fixed on-device model. There is no arbitrary
endpoint, executable content, file access for the model, hardware connection
or model-driven approval. The user controls which proposal is saved. Keep
the scope to one stock-based part at a time. Cloud providers, drawing
recognition, simultaneous assembly synthesis and simulation remain separate.

## Implemented workflow

```mermaid
flowchart TD
  A[Brief and selected target] --> B[Operator and local Ollama]
  B --> C{Structured proposal}
  C -->|Question or failure| A
  C --> D[MoonBit compiler]
  D -->|Invalid| A
  D --> E[Editable stock and ordered features]
  E --> F[Native preview and affected checks]
  F -->|Edit request| A
  F -->|Edit features| E
  F -->|Cancel| G[Unchanged design]
  F -->|Apply| H[One journal revision]
  H -->|Reopen without inference| E
```

[Workbench instructions](../EDITABLE_DESIGN.md#describe-a-part-or-a-change).
The browser sends `request`, `base`, `feature`, `face` and `focus` to
`POST /api/design/intent` only on explicit generation. The operator calls
Ollama's local [chat API](https://docs.ollama.com/api/chat) using a
[structured output schema](https://docs.ollama.com/capabilities/structured-outputs)
and a fixed model. The model receives the operation vocabulary, a short
description, stock dimensions, a datum and at most one selected feature.
It receives no project files, paths, complete assembly or prior conversation.
The operator does not write a prompt log. Inference can be cancelled and
has a 60 second limit. There is no cloud fallback.

### Proposal contract

`moonmold.model-plan.v1` identifies the model and a plan of up to 12 steps.
Each step has only `op` and numeric `args`. An optional nonempty `question`
stops compilation. The selected mode limits the operation vocabulary.
The [compiler](../../ui/rabbita-moonmold/browser/workbench_design_parametric/intent.mbt)
checks the entire result against the bound target and native feature rules
before opening review. Dimensions are absolute millimetres.

| Target | Accepted operations |
| --- | --- |
| New part | Start with `box(w,d,h)`, `cylinder(diameter,h)` or `bracket(w,d,totalHeight,t)`. Continue on +Z. |
| Add on datum, focus −1 | `corner_holes(diameter,inset)`, `hole_ring(diameter,radius,count)`, `hole(diameter,u,v)`, `slot(length,width,u,v)`, `pocket(w,d,h,u,v)`, `pad(w,d,h,u,v)`. On +Z only, apply `round(r)` or `chamfer(setback)` before `shell(t)` and sketches. |
| Stock, focus 0 | Set the box width, depth or height, or the diameter or height of a cylinder. |
| Selected feature, positive focus | Set a compatible diameter, width, depth, height, inset, radius or thickness. Suppress, resume or remove that feature. |

The model cannot pick a different part, face or feature id. Adding a
feature retains the existing ordered history. Editing a linked hole updates
the pattern. The compiler can reject an infeasible sketch or invalid order.
A valid plan can still miss the user's intent. Review both the proposed
dimensions and the resulting geometry. A model's suggestions never count
as engineering evidence or approval.

### Revision and replay

A confirmed `assistedFeatures` action records `id`, the resolved `tree`
and an `intent` receipt containing `request`, `model`, `face`, `focus` and
`manual`. The last field records manual edits to the preview before
acceptance. A new stock action precedes it in the same revision. Editing the
description replaces the draft from the last applied design. Only accepted
descriptions enter history. The resolved tree drives replay. The request
is provenance and is never executed again. Assisted history requires at least
`moonmold.editable-design.v7`. The [constraint extension](CONSTRAINT_PLAN.md)
adds v8 for both manual and assisted driven parts. A new `fit_box` step
supplies item width, depth, height, side clearance and wall. The item
target (focus −2) edits width, depth, height or clearance. Unconstrained
parts keep their earlier wire format.

## Qualification

- The MoonBit package tests cover the three creation workflows, cylinder
  patterns, face cuts, reference-preserving edits, suppression and removal.
  They reject extra fields, unknown operations, incompatible targets,
  partial answers and invalid dimensions without changing the original.
- The operator and journal tests reject extra endpoint fields, invalid
  targets, undeclared receipt fields and downgraded journals. A combined
  creation survives a chapter boundary and a subsequent width edit.
- The opt-in Chrome test runs actual local inference. It cancels a request,
  asks for missing dimensions, previews the L bracket and regenerates it as
  a plate. It edits Ø5 to Ø4.5 manually, then uses the local model to set
  Ø4. A new −Z hole is previewed and discarded. The plate has zero boundary
  edges, nonmanifold edges and orientation errors. With inference blocked,
  the reopened scene matches the original export. Widening the plate from
  100 to 120 moves the far hole centre from 92 to 112. A Chinese touch
  viewport creates an 80 × 50 × 30 enclosure with a 2 mm shell.
- These are checks of particular requests on this local model. They do
  not estimate general language accuracy or qualify parts for manufacture.

Run the deterministic checks from the checkout root and the last command
with Ollama, the model, Playwright and Chrome available.

```sh
(cd ui/rabbita-moonmold && moon test browser/workbench_design_parametric --target js)
node --test adapter/design-studio.test.mjs adapter/native-design.test.mjs
node --test tests/ai-browser.test.mjs
```
