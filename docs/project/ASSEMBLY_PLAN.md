# AI-native assembly

This plan records the original v9 workflow. For local edits on linked
members, see [in-context parametric modeling](IN_CONTEXT_PLAN.md).

One description should produce parts that still agree after the next edit.
In the previous workflow a designer could constrain a shell, duplicate parts
and check their positions. The designer still had to transfer every changed
edge, bore and height into the other parts by hand.

## Phases and acceptance criteria

1. **Define shared dimensions.** Start with a lidded enclosure and a pair
   of plates on spacers. Use the same four corner axes for drilled covers,
   plates and hollow supports. Derive seat heights, pitch and clearances
   in millimetres. Reject impossible fits before creating geometry.
2. **Compile native parts.** Give each member a stable occurrence and a
   regular feature tree. Create or revise the set in one preview and one
   journal entry. Replay without inference. Preserve earlier documents.
   Make unlinking explicit and reversible so individual edits remain possible.
3. **Interpret intent locally.** Let the existing local model propose typed
   dimensions or named changes. Bind targets in the editor. Keep model
   output away from identifiers, native operations and approval. Support
   clarification and a complete manual path.
4. **Review the consequences.** Enter from a blank design or any linked
   member. Show dimensions, roles, derived fit and the original request.
   Let the designer revise, cancel or apply. Keep existing geometry checks
   and digital review boundaries.
5. **Prove the workflow.** Exercise both families and invalid fits. Check
   real native geometry, local inference, linked changes, undo, redo,
   offline reopen, independent editing, desktop and narrow layouts. Run
   the project checks and record findings.

The reference case is a 100 × 60 × 30 enclosure with a 2 mm wall, a
3 mm lid and four 8 mm posts bored to 3 mm, inset 8 mm. Widening it to
120 mm must move the far axes by 20 mm, leave the near axes fixed, and
preserve the bore, joint gap and identities. A conflicting edit must
leave the approved design unchanged.

This scope covers dimension-driven, axis-aligned assemblies. Arbitrary
face mates, mechanisms, fastener selection, strength and manufacturing
approval require separate evidence.

## Implementation in bc4201c

[Author an assembly](../EDITABLE_DESIGN.md#create-a-linked-assembly)
or inspect the [compiler](../../ui/rabbita-moonmold/browser/workbench_design_parametric/assembly.mbt)
and [replay logic](../../ui/rabbita-moonmold/browser/workbench_design_parametric/assembly_journal.mbt).

```mermaid
flowchart TD
  R[Description] --> L[Local structured proposal]
  L -->|Question| R
  L --> F[Editable shared dimensions]
  M[Manual input] --> F
  F --> C[Layout and nominal fit checks]
  G[Canvas move or resize] --> C
  C -->|Conflict| F
  C --> P[Native part trees and placements]
  P --> V[Candidate and inside views, review of affected checks]
  V -->|Edit| F
  V -->|Apply| J[One editable design revision]
  J -->|Offline replay| C
  J -->|Unlink and apply| I[Independent parts with feature histories]
```

### 1. Shared geometry

The case and lid share width and depth. The shell has a uniform wall
and floor. Its posts span floor to rim. A plain case has no posts or holes.
In the plate layout the support starts on the bottom plate and its height
sets the distance to the seat. The top piece begins one vertical gap above
the seat. The default gap is zero. The two plate patterns and all supports
use the same four centres. Side clearance measures from the outer post to
the inner case wall or the edge of a plate. A negative gap, nonpositive
cavity, incompatible diameters, crossed edge or overlapping posts stop
the change. Zero side clearance permits contact.

### 2. Native state and journal

The first assembly opts into `moonmold.editable-design.v9`. The action
contains exactly `kind` (assembly), `id` (first occurrence), `mode`
(create, edit or unlink), `spec` and `brief`. The spec contains family,
width, depth, height, base, lid, gap, mounts and origin. Mounts is empty
or a triple of outer diameter, bore and inset. Origin is a world XYZ triple.
The brief is Manual or Local with request, model and manual correction flag.

The scene allocator supplies consecutive ids. Roles follow base, cover,
then the single sketch's near, mirrored U, mirrored V and opposite centres.
Reordering the tree keeps the roles. Edit keeps the family and member count.
Unlink checks the current spec and retains the resolved parts. Independent
duplicates copy feature trees without inheriting membership. Legacy designs
keep their existing version until an assembly is added. The compiled scene
is a separate digital export. An assembly snapshot alone still lacks definitions.

### 3. Local inference

The operator accepts only request and target at `/api/design/assembly`.
The editor supplies the target. The fixed local model returns
`moonmold.assembly-plan.v1`. Creation accepts one enclosure or plates
instruction with six numeric dimensions, then optional mounts. Plates
require mounts. Edits accept one absolute value per named dimension.
The compiler rejects duplicates, unknown operations and mismatched arity.
A question takes precedence over all steps. Always inspect inferred values.
The local model can supply plausible but incorrect dimensions.

### 4. Review

Each preview rebuilds native solids, lists changed occurrences and keeps
the existing relationship coverage visible. **Inside** hides only the
cover in the viewer. A designer can inspect hole locations, revise the
proposal and apply or cancel. A canvas grip translates the group or
changes the shared driver. Raw member-only mutations, including deletion,
are rejected while linked. Unlinking is a separate reviewable revision.
Nominal checks do not resolve unchecked neighbours or certify tolerances.

### 5. Acceptance evidence

- Real local inference extracted the Chinese enclosure request and its
  width and gap edit. An English double-plate request returned 120 × 70,
  5 and 3 mm plates, 20 mm spacers and the specified mounting dimensions.
  An incomplete request returned a clarification.
- In Chrome the case width changed from 100 to 120 mm. The far axes moved
  from 92 to 112 mm. Near axes stayed at 8. Pitch changed from 84 × 44 to
  104 × 44. The gap edit moved the lid to Z 31. Its top was at Z 34.
  Native case volume was 34,112 mm³. The six solids had zero boundary
  edges, nonmanifold edges and orientation errors.
- The assembly survived undo and redo. With inference blocked, the reopened
  scene matched the previous download. A manual 4 mm bore propagated to
  the cover and posts. A canvas change to 140 mm moved the far posts to 132.
  The touch workflow used Chinese controls at 390 × 844 for a plate stack.
- Compiler and journal tests include invalid fits, stale identity, unsupported
  fields, schema downgrade, reordering, chapter continuation, unlink and
  independent editing. Run `moon test browser/workbench_design_parametric
  --target js` from `ui/rabbita-moonmold` and
  `node --test adapter/design-studio.test.mjs` from the root.
  The optional `node --test tests/ai-browser.test.mjs` uses installed
  Chrome, Playwright and the local Ollama model.

### Project verification

The root format, interface generation and all-target checks passed.
MoonBit ran 45 tests each on wasm, wasm-gc and JS and 48 native tests.
The nested parametric package passed 15 tests. Both demo fixtures were
accepted. The final adapter run passed 608 tests. The high-count reference
path download had failed in two earlier runs and passed in isolation.
Its cause remains unconfirmed. The test now reports the visible status
when the link is missing. No assertion, timeout or product behaviour
changed for that case.

The 43 design trials, local-model Chrome workflow and five browser
regressions passed. Generated module verification covered 230 modules
and the production UI built successfully.
