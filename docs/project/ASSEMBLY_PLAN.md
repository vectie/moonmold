# AI-native assembly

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
