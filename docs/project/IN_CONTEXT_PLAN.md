# In-context parametric modeling

## Decision

Keep designing after assembly creation. On a5b5394 a linked case could
resize its lid and posts, but adding a connector cut required unlinking
all six parts. The user then had to maintain the hole pattern manually.
This blocks ordinary design iteration and makes additional templates
less useful.

[Claude 3D Builds](https://support.claude.com/en/articles/19151300-get-started-with-claude-3d-builds)
connects targeted changes, inspection, simulation and delivery. Its public
guide does not specify how cross-part references work. MoonMold's priority
is to preserve user intent when local and shared edits alternate. After
this come general assembly mates, coordinated AI tasks, richer profiles,
analysis of edited solids, motion, reference interpretation, STEP exchange,
build planning and optimization. Each requires separate evidence. In
particular, the six cut solids in the enclosure example remain outside
the current primitive-only force study.

## Phases and exit criteria

1. **Separate ownership.** The assembly owns the stock, shell and mounting
   pattern. Each occurrence owns its added features and local constraints.
   Keep stable ids and protect generated geometry. Preserve v9 replay.
2. **Resolve references.** Use named stock datums and feature identities
   in assembly coordinates. Support dimension links, face and axis
   alignment, offsets, ratios and patterned centres. Recompute dependent
   parts before preview. Reject broken references and cycles with a
   recovery path. Never persist tessellation indices.
3. **Author in place.** Keep Assembly, Features and AI edit on a linked
   member. Show ownership, editable inputs and the affected parts.
   Use one evaluator for manual and local AI edits, revisions and grips.
4. **Preserve history.** Log one reviewable change per edit. Reopen
   offline, undo and redo. On explicit unlink or independent copy retain
   resolved geometry and local rules while releasing outside references.
5. **Verify the workflow.** Create a 100 × 60 × 30 mm case with posts.
   Cut a connector opening through one wall. Add a vent array to the
   cover. Widen the case to 140 mm and increase the mounting bore from
   3 to 4 mm. Verify the actual native solids, the opening, vent pitch,
   four aligned axes, preserved ids and replay. Exercise invalid edits,
   Chinese touch and desktop controls and existing project regressions.

Scope is the current axis-aligned assembly families. External references
are explicit design decisions within one assembly. General mating, motion,
assembly contact and fabrication approval are outside this change.
