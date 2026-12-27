# MoonMold design compiler

An editable revision is the program. Geometry is a compiled value. A review,
measurement or study is evidence about specific inputs and a specific result.
The workbench owns consent and history. The compiler owns meaning, dependencies
and diagnostics. Backends own numerical operations and explicit representation
losses. No source-language evaluator, plugin execution or sibling checkout.

## Baseline and reference

At 9362770, a section refresh lowers every layer, then samples the current
section again to paint it. Regeneration walks every profile definition after
mates. Native review starts a fresh executable for every candidate. Recursive
evaluation has no common subexpression table. Two placed copies of the same
cut each run the boolean. A scene with three such copies visits three boxes,
three cylinders, three differences and three placements.

The [MoonBit SolidCraft port](https://github.com/bobzhang/solidcraft.mbt/tree/1b197968d4761364c674c164e6c174843701f52a)
separates sketch solving, boundary topology, tessellation and STEP. Its
[constraint tests](https://github.com/bobzhang/solidcraft.mbt/blob/1b197968d4761364c674c164e6c174843701f52a/sketch/solve_test.mbt)
check degrees of freedom and rollback. Its [comparison harness](https://github.com/bobzhang/solidcraft.mbt/blob/1b197968d4761364c674c164e6c174843701f52a/demo/check.mjs)
checks edits against recorded reference results. Use these ideas independently.
Measure our own cold and warm compilers on identical revisions. A vendor parity
claim would require separate verification.

## Implementation sequence and gates

0. Freeze representative parts, repeated occurrences, dimensions and edits.
   Measure actual work. Compare geometry and identity, including placement.
1. Separate validated source from typed local operations, references and roots.
   Preserve units, frames, operand order and occurrence identity.
2. Build incremental queries from local inputs and resolved dependencies.
   Check edits to dimensions, workplanes, stock, mates and unrelated parts.
3. Intern immutable instructions in dependency order. Share local geometry,
   keep placement and material per occurrence. Retain only live results.
   Compare incremental and fresh products across edits, cancellation and errors.
4. Trace errors to object, operation or sketch. Expose compiler decisions and
   counts independently of deterministic artifact hashes. Repair and retry.
5. Solve coupled sketch constraints with rank and conflict diagnostics.
   Keep the inexpensive directed path for simple offsets and alignments.
6. Give exact geometry its own boundary representation and backend capability
   checks. A sampled approximation must never silently become precise geometry.
7. Fold identities, eliminate provable redundant computation, share subgraphs
   and propagate unchanged results without changing floating-point evaluation
   order, tolerance policy or authored identity.
8. Use the resulting program for display, engineering exchange and analysis
   eligibility. Exercise STEP and drawing output from eligible geometry and
   preserve source attribution. Unsupported requests must say why.
9. Route manual and AI proposals through the same compiler. Evaluate alternatives
   against explicit requirements. Validate selection, replay and rejection
   without letting a planner apply changes.

For each phase add focused tests and record limitations. Finish with root and
browser checks, both demo builds, generated module verification, the existing
workbench regressions and a commit and remote check on main.
