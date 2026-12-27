# From direct edits to reusable models

Baseline [v18](DIRECT_MODELING.md). Build independently in MoonBit. The
authoritative model consists of editable operations, stable references
and engineering geometry. Rendering, measurements and export are derived.
A failed edit leaves the last accepted revision usable.

## Delivery order and gates

1. **Shared regions.** Let one solved sketch feed several additive,
   subtractive and intersection operations. Each owns its material
   choices, workplane and depth. Verify independent selection, one
   upstream dimension edit, stale selections, replay and duplication.
2. **Assembly clearance.** Evaluate placed solids in their actual frames.
   Distinguish separation, touch, volumetric overlap and unresolved
   cases. Show witnesses and recompute after moving or editing either
   part. Include a shaft inside a bore with overlapping bounds.
3. **Selected edges.** Persist edge picks and treatment dimensions,
   rebuild adjacent supports and trims, and report broken chains. Verify
   chamfers and rounds on changing stock and after prior face edits.
   Exercise blends at junctions, repair after changes and curved supports.
4. **Model history.** Navigate sketches, solids, direct edits, features
   and assembly changes together. Inspect earlier states and revise
   inputs with downstream diagnostics. Confirm undo, redo and reopen.
5. **STEP input.** Parse geometry, placement, units and topology into
   editable, validated parts. Preserve provenance. Test real exchange,
   independent selections, edits after import and export/reimport.
   Report unsupported records before acceptance.

Track freeform surface editing and automatic repair of complex rounds
alongside edge work and STEP interoperability. Testing planar blocks
alone cannot substantiate either capability.

## 1. Shared regions in editable design v19

[Open the example](../../fixtures/geometry/shared-link.design.json) and
[edit the centre distance](../EDITABLE_DESIGN.md#reuse-sketch-regions).
The compile session takes the solved arrangement of an earlier sketch
on this part. A reuse layer stores its producer and cell keys. Solved
points and cells are transient. Each operation can choose an independent
plane, direction, height or associative end condition.

A browser run applied a 2 mm pad to the 628.319 mm² left ring and a
2 mm cut to the 263.894 mm² right ring, changed the span to 90 mm and
reopened the same scene bytes. A duplicate changed to 76 mm without
changing the original. A Chinese touch run deselected a circle and
restored it with sketch undo. Kernel-backed workbench tests compare
volumes across three spans and check stale cells, missing producers,
mixed records, rollback and intersection.
