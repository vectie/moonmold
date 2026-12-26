# From a design brief to an editable product

## Decision

Today a maker can describe one part or one linked assembly, add local
features, then connect parts manually. They must decide which editor to
open first, retype the same sizes, and check that later steps preserved
earlier decisions. A useful assistant should carry those decisions across
steps. The user still decides whether the result meets the brief.

```
personal brief or one selected MoonProj task
    → editable brief → local MoonClaw text turn → ordered numeric plan
                             ↑                         ↓
                    correction request ← diagnostics + dimensional review
                                                       ↓
                              MoonMold compiler → ordinary parts and mates
                                                       ↓
                                preview → Apply → local journal → reopen
                                  ↓                    ↓
                             revise/discard       edit native geometry
```

MoonProj owns the project goal, owner and acceptance. A portable task
reference gives a design context without importing an entire project into
a model session. MoonClaw supplies a bounded local planning turn. MoonMold
owns every dimension, target identity, dependency, validation and revision.
No task completion, workflow engine, fabrication authority or sibling
source dependency is needed for this loop.

## Delivery phases and exit criteria

1. **Intake.** Start from plain language or select a task from an exported
   MoonProj v1 plan. Show the exact editable brief before inference. Only
   the selected description goes to the local model. Preserve a compact
   task reference with an accepted design.
2. **Planning.** Invoke MoonClaw through a text-only local MoonCode v1
   session. Ask about missing dimensions, allow cancellation and report
   missing runtime or incomplete answers. Keep existing focused tools.
3. **Composition.** Compile a small ordered vocabulary into existing
   feature, context and placement operations. Demonstrate both a linked
   enclosure with posts, a wall port and driven vents, and an unrelated
   multi-part design with a dimensional dependency and a mate.
4. **Review and correction.** Show parts, operations, editable dimensions,
   checks and unresolved scope before a single preview. Reject disconnected
   or impossible plans. Permit local correction and explicit replanning.
   Keep preview, revise, discard and apply separate.
5. **Continuity.** Keep one undoable journal change. Replay offline with
   strict version and instruction checks. Preserve downstream native edits
   and older journals. Verify with compiler tests, real local inference,
   browser interaction, saved-file replay and the project validation suite.

## Limits

A valid construction proves that the represented operations regenerate.
It cannot certify every requirement in the prose, motion clearance, structural
safety or manufacturing readiness. Inspect the step list against the brief.
Use the existing engineering checks for follow-up evidence.
