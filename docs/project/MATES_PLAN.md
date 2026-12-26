# General assembly and mates

## Decision at 0406390

The [Claude 3D Builds demonstration](https://claude.com/resources/articles/claude-3d-builds)
shows coordinated moving parts. Its [guide](https://support.claude.com/en/articles/19151300-get-started-with-claude-3d-builds)
also describes localized edits, simulation, CAD exchange and build guidance.
The public examples do not establish a particular mate solver. MoonMold already
keeps local features linked across edits inside two assembly families. A designer
still cannot express how a new set of independent parts should move together.

Prioritize reusable placement and joint intent. It unlocks both manual design
and later AI planning. Follow with multi-part AI proposals, richer profiles,
solid motion checks, force studies on edited geometry, visual references,
STEP exchange, build guidance and optimization. Keep engineering geometry,
motion previews and downstream evidence separate.

## Delivery and acceptance

1. **Frames and ownership.** Identify occurrences by stable id. Build named
   local frames from origins, stock and feature axes. Ground a root, attach
   components in a forest and diagnose cycles or conflicting drivers.
2. **Placement and sizing.** Resolve rigid, flush, coaxial, parallel,
   perpendicular, distance and angle placements. Support a limited hinge
   and slide. Carry children through motion. Recompute stock anchors and
   shared lengths after edits. Preserve the existing assembly families.
3. **Review and history.** Route changes through native candidate review.
   Persist typed intent, restore it offline and support release, independent
   copies, undo and redo. Guard the journal version and the source of truth.
4. **Manipulation.** Select a component, choose a reference and drag or
   type a joint position. Display remaining mobility, limits, conflicts and
   sampled overlap warnings. Keep the selected part visible on touch screens.
5. **Evidence.** Build an adjustable stand from ordinary components without
   a stand operation. Change the phone width from 65 to 90 mm, move a hinge
   from 20° to 75°, inspect a pin and a charging opening, verify descendants,
   replay and release. Exercise a sliding joint and invalid requests.
   Recheck existing design, AI, native geometry and delivery workflows.

Start with directed frame placements. A mate specifies all residual offsets
and orientation explicitly. Avoid hidden choices in underconstrained loops.
Stock overlap is screening evidence. Closed-chain solving, continuous solid
collision detection, load capacity and fabrication approval require separate work.
