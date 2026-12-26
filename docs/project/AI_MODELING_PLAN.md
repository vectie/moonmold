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
