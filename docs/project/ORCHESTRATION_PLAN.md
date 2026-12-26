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

## Implemented contract

**Input.** The optional file picker reads the task projection of
`moonproj.project-plan-artifact.v1` from
`moonproj/project.plan.prepare@0.1.0`. It checks the operation, output
schema, digital claim ceiling, unique task ids and reference fields. It
copies the chosen name into the editable brief. It does not validate the
whole project, authenticate its digest or send project data back to
MoonProj. The only project fields retained separately are plan request
id, attempt id, request digest, task id and owner id.

**Inference.** `POST /api/design/orchestrate` accepts just a request
string. An initial brief can contain up to 1,500 characters. A repair
can include steps and a diagnostic within a 4,000 character request.
The operator runs one private MoonClaw 0.1.7 process per turn, with
a text-only catalog and an empty book. The supported build line starts
at 2869. Both the runtime and provider run on loopback. The browser
cannot specify endpoints, models, tools or paths. The operator checks a
matching `mooncode.v1` session, command, model and completed finish result,
then closes the process and removes its temporary directory. Running
another turn always requires an explicit user action.

**Compilation.** A `moonmold.design-plan.v1` reply includes session, model
and a plan of up to twelve operations with numeric arguments. Only the
expected MoonCode discriminator may accompany the plan. A question
discards any proposed steps. The browser validates operation names, arity,
feature geometry, dimensions and references before native preview.

| Scope | Operations | Dependency |
| --- | --- | --- |
| Linked family | enclosure or plates, optional mounts, right wall slot on a case, lid vent row | Existing family owns members and support axes. The slot follows wall thickness. Vent pitch follows base width. |
| Independent stock | box, cylinder, bracket | New stock starts a part. Ground the first part in a multi-part design. |
| Top features | shell, round, chamfer, hole, corner holes, hole ring, slot, pocket, pad | Reuse feature compilation on the latest part. |
| Connections | stack, hinge_x, slide_z, optional follow_width | One earlier parent per child. A contradictory starting width blocks preview. |

**Review.** Literal mentions of common missing features produce advisory
hints. A stock box overlap between new independent parts produces a
warning unless a nominal through bore accounts for the shaft. Checks do
not cover arbitrary language, existing neighbouring geometry or continuous
motion. A user may change numbers, send one repair request, reword the
brief or cancel. Adjusting the brief clears the previous candidate.

**Replay.** A single `designPlan` action upgrades an editable scene to
v12. It stores the next allocated id, accepted instructions, brief, optional
task reference, model and session id, and whether dimensions were revised
by hand. It never stores a second competing set of generated geometry.
Replay expands the plan to stock, feature, assembly, member and mate actions
using the original allocator. It checks the group and rebuilds without
starting a model. Keep this vocabulary stable for v12 files. Any future
change to its semantics needs a versioned migration.

## Reproduce the trials

Run the checks in AGENTS.md and both demos. In `ui/rabbita-moonmold` run
`moon check --target js` and
`moon test browser/workbench_design_parametric --target js`.
At the repository root with Chrome, Playwright, local Ollama and a
text-only capable MoonClaw on PATH, run

```sh
MOONMOLD_CLAW_TRIAL=1 node --test tests/ai-browser.test.mjs
node --test --test-concurrency=1 tests/*-browser.test.mjs
```

The first run selects the live orchestration paths. The normal AI browser
run exercises the focused tools. The live model can vary across runs.
The [enclosure](../../fixtures/vented-case.design.json) and
[plate pair](../../fixtures/linked-plates.design.json) are saved Chrome
trial outputs for repeatable offline checks. The case uses a synthetic
MoonProj task projection and a manual wall revision from 2 to 2.5 mm.
The model turns used real local MoonClaw and Ollama. No project task
was created, accepted or updated.

## Validation at 2367123

- Chrome, English desktop. The local planner returned the case, four
  posts, right port and seven vents. A 9 mm bore in an 8 mm post disabled
  preview. Explicit repair returned a 3 mm bore. Revising the wall to
  2.5 mm placed the interior end of the cut at X = 97.5 mm. Undo and
  redo preserved the head. With inference blocked, replay produced an
  identical scene. Changing width to 130 moved the last vent to X = 115.
- Chrome, Chinese touch layout, 390 × 844. The second brief produced a
  drilled base, upper plate, 8 mm stack and half-width link. The journal
  test resized the base to 130 after a chapter boundary and replayed an
  upper width of 65. Both example files also opened in Node offline.
- Earlier live runs produced partial replies or individual holes in place
  of the four-corner pattern. The case prompt uses symbolic fields and
  the general prompt explains pattern and parent ordering. Treat the
  successful trials as examples. Always inspect model output.
- Root format, interface generation, all-target checks and tests passed
  (45 each on wasm, wasm-gc and JS, 48 native). Both native demos ran.
  Node passed 611 tests, including 46 checks rerun with the assembly
  trial enabled. The UI passed 30 parametric tests, all six existing
  Chrome suites, the dedicated live design trial, 230 generated module
  checks and the production build. An operator without MoonClaw returned
  an unavailable result and rejected an extra request field.
