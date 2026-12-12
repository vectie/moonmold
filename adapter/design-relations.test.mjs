import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import {
  openDesign,
  revise,
  continueDesign,
  occurrence,
  digest,
} from "../ui/workbench/design/document.mjs";
import {
  review,
  candidate,
  inspect,
  entryFor,
} from "../ui/workbench/design/review.mjs";
import { project } from "../ui/workbench/design/projection.mjs";
import { nativePreview } from "./native-preview.mjs";
import { inspectSurfaces, interpret } from "../geometry/inspect.mjs";
import { POLICY, criterion, ticks } from "../geometry/criteria.mjs";
const send = async (_, body) =>
  JSON.parse(await nativePreview(process.cwd(), body));
const faces = (p) => p.triangles.map((t) => t.map((i) => p.vertices[i]));
const run = (v, c) =>
  inspectSurfaces(faces(v.world.get(c.id)), faces(v.world.get(c.other)), c);
const options = { send, run };
const move = (id, value, field = "x") => ({ kind: "move", id, field, value });
async function open(file = "ui/workbench/design/example.json") {
  const doc = await openDesign(readFileSync(file, "utf8"));
  return { doc, view: await project(doc.state, null, send) };
}
const datum = (id, level) => ({
  kind: "datum",
  id,
  level,
  axis: "z",
  name: id,
  extent: [-12, -12, 12, 12],
});
async function verifyPlanes({ doc, view }, id, other) {
  const base = await candidate(
    doc,
    view,
    [
      datum(id, 11.5),
      datum(other, 14.6),
      { kind: "role", id: other, value: "outline" },
    ],
    options,
  );
  const check = {
    kind: "axisGap",
    id,
    other,
    basis: "nominal",
    axis: "z",
    footprint: [-10, -10, 10, 10],
    name: "LCD",
    purpose: "clearance",
    minimum: 3.1,
  };
  const initial = await inspect(base.next, base.p, check, options);
  assert.equal(initial.row.report.result.distance_mm, 3.1);
  assert.equal(initial.row.report.result.finding, "meets minimum");
  const both = await candidate(
    initial.doc,
    initial.view,
    [id, other].map((key) =>
      move(key, occurrence(doc.state, key).frame.origin.z + 1.5, "z"),
    ),
    options,
  );
  const copy = await review(
    await openDesign(JSON.stringify(both.next.log)),
    both.p,
  );
  const result = entryFor(copy.doc, check).report;
  assert.equal(result.policy, POLICY);
  assert.deepEqual(
    result.result.planes.map((x) => x.level),
    [13, 16.1],
  );
  assert.equal(result.result.distance_mm, 3.1);
  assert.equal(result.result.assessment.margin, 0);
  for (const minimum of [3.0999, 3.1001, 3.3]) {
    const { row } = await inspect(
      copy.doc,
      both.p,
      { ...check, minimum },
      options,
    );
    assert.equal(
      row.report.result.finding,
      minimum > 3.1 ? "below minimum" : "meets minimum",
    );
  }
  const old = structuredClone(initial.doc.log);
  const entry = old.observations[0];
  entry.observation.policy = "placed-binary64-bvh-v1";
  entry.observation.result.finding = "below minimum";
  entry.sha256 = await digest(JSON.stringify(entry.observation));
  const historic = await review(await openDesign(JSON.stringify(old)), base.p);
  assert.equal(
    historic.doc.log.observations[0].observation.result.finding,
    "below minimum",
  );
  assert.equal(entryFor(historic.doc, check).report, undefined);
  assert.equal(entryFor(historic.doc, check).legacyAxis, true);
}
test("declared decimal comparisons survive translation, source recovery and explicit remeasurement", async () =>
  verifyPlanes(await open(), "i2", "i3"));
if (process.env.MOONMOLD_ASSEMBLY_TRIAL === "1")
  test("Aqua R03 translation leaves the illustrative nominal gap at 3.10 mm", async () =>
    verifyPlanes(await open(".tmp/aqua.json"), "i5", "i15"));
test("numeric ambiguity is separate from lower, upper and preferred limits", () => {
  const c = {
    kind: "range",
    purpose: "clearance",
    minimum: 3.1,
    maximum: 4.1,
    preferred: 4,
  };
  assert.throws(() => ticks(1.00000000001));
  for (const bound of [3.1, 4.1]) {
    const r = interpret(
      {
        distance_mm: bound,
        relation: "unknown",
        a: { point: [1, 2, 3] },
        b: { point: [1, 2, 3 + bound] },
      },
      c,
    );
    assert.equal(r.assessment.status, "uncertain");
    assert.equal(criterion(c, bound).status, "within");
  }
  assert.equal(criterion(c, 4.10000001, 1e-13).status, "above");
  assert.equal(criterion(c, 3.09999999, 1e-13).status, "below");
});

const range = {
  kind: "range",
  id: "i2",
  other: "i3",
  purpose: "clearance",
  minimum: 70,
  maximum: 73,
  preferred: 70,
};
const rule = {
  kind: "balance",
  id: "i2",
  other: "i3",
  middle: "i4",
  axis: "x",
  tolerance: null,
};
async function desk(tolerance = null) {
  const { doc, view } = await open();
  const base = await candidate(
    doc,
    view,
    [move("i2", 7), move("i3", 85)],
    options,
  );
  const saved = await inspect(base.next, base.p, range, options);
  assert.deepEqual(saved.doc.balances, []);
  return inspect(saved.doc, saved.view, { ...rule, tolerance }, options);
}
test("ordered balance needs all three measurements and survives common translation", async () => {
  const { doc, view } = await desk(0);
  const [b] = doc.balances;
  const duplicate = await revise(
    doc,
    [{ ...range, id: "i3", other: "i2" }],
    doc.log.head,
  );
  assert.equal(
    (await review(duplicate, view)).doc.balances[0].problem,
    "ambiguous",
  );
  assert.equal(b.status, "within", JSON.stringify(b));
  assert.deepEqual([b.left, b.right], [5, 5]);
  assert.ok(b.bindings.every((x) => x.mesh && x.definition));
  const { next, p } = await candidate(doc, view, [move("i4", 22)], options);
  const copy = (await review(await openDesign(JSON.stringify(next.log)), p))
    .doc;
  const [c] = copy.balances;
  assert.deepEqual(
    [c.status, c.left, c.right, c.difference, c.offset],
    ["outside", 7, 3, 4, 2],
  );
  const shifted = await candidate(
    copy,
    p,
    [move("i2", 9), move("i3", 87), move("i4", 24)],
    options,
  );
  assert.deepEqual({ ...shifted.next.balances[0], bindings: c.bindings }, c);
  const changed = await inspect(
    copy,
    p,
    { ...range, minimum: 69 },
    { ...options, run: () => assert.fail("unexpected search") },
  );
  assert.equal(changed.doc.balances[0].goal.minimum, 69);
  const lost = await inspect(
    copy,
    p,
    { kind: "retire", id: "i2", other: "i4" },
    options,
  );
  assert.equal(lost.doc.balances[0].problem, "missing");
  const restored = await inspect(
    lost.doc,
    p,
    { ...rule, tolerance: 4 },
    options,
  );
  assert.equal(restored.doc.balances[0].status, "within");
  const free = await inspect(copy, p, rule, options);
  assert.equal(free.doc.balances[0].status, "preference");
  const { tolerance, ...identity } = rule;
  const removed = await inspect(
    free.doc,
    p,
    { ...identity, kind: "removeBalance" },
    options,
  );
  assert.deepEqual(removed.doc.balances, []);
  assert.equal(removed.doc.state.checks.length, 3);
  await assert.rejects(
    openDesign(
      JSON.stringify({ ...doc.log, schema: "moonmold.editable-design.v3" }),
    ),
    /v4/,
  );
});
test("incompatible roles, crossed supports and absent common coverage stay unresolved", async () => {
  const { doc, view } = await desk();
  for (const [action, problem] of [
    [{ kind: "role", id: "i4", value: "outline" }, "roles"],
    [move("i4", 110), "order"],
    [move("i4", 110, "y"), "coverage"],
  ]) {
    const result = await candidate(doc, view, [action], options);
    assert.equal(result.next.balances[0].problem, problem);
  }
});

import {
  alternatives,
  restrictGroup,
  GROUP,
} from "../ui/workbench/design/proposals.mjs";
import { movement } from "../ui/workbench/design/movement.mjs";
const fixed = movement(rule, ["i2", "i3"], 0.25, "independent");
async function shiftedDesk(tolerance = null) {
  const { doc, view } = await desk(tolerance);
  const { next, p } = await candidate(doc, view, [move("i4", 22)], options);
  return { doc: next, view: p };
}
test("movement scope filters legacy groups before projection and rejects out-of-scope edits on reimport", async () => {
  const { doc } = await shiftedDesk();
  const restore = {
    name: "Restore",
    actions: [{ ...move("i4", 20), from: 22 }],
  };
  const legs = {
    name: "Legs",
    actions: [
      { ...move("i2", 9), from: 7 },
      { ...move("i3", 87), from: 85 },
    ],
  };
  const old = {
    schema: GROUP,
    parent: doc.log.head,
    alternatives: [restore, legs],
  };
  const { proposal, excluded } = restrictGroup(doc, old, fixed);
  assert.deepEqual(excluded, ["Restore"]);
  assert.equal(alternatives(proposal, doc).length, 1);
  assert.equal(alternatives(old, doc).length, 2);
  assert.deepEqual(
    restrictGroup(doc, old, { ...fixed, movable: ["i4"] }).excluded,
    ["Legs"],
  );
  for (const action of [
    restore.actions[0],
    { ...move("i2", 9, "y"), from: 5 },
    { kind: "parameter", id: "i2", field: 0, from: 8, value: 9 },
  ]) {
    assert.throws(
      () =>
        alternatives(
          {
            ...proposal,
            alternatives: [{ name: "illegal", actions: [action] }],
          },
          doc,
        ),
      /Fixed/,
    );
  }
  for (const scope of [
    { ...fixed, shift: -1 },
    { ...fixed, mode: "script" },
    { ...fixed, movable: ["i2", "i4"] },
    { ...fixed, extra: true },
  ]) {
    assert.throws(() => alternatives({ ...proposal, scope }, doc));
  }
  assert.throws(
    () => restrictGroup(doc, { ...old, parent: "stale" }, fixed),
    /Stale/,
  );
});

import { plan, evaluate } from "../ui/workbench/design/planning.mjs";
import {
  compare,
  selectionActions,
} from "../ui/workbench/design/alternatives.mjs";
test("intersect permitted moves with range, fit, preference and worst-case balance", async () => {
  const { doc, view } = await shiftedDesk();
  const { interval, proposal, current } = plan(doc, fixed);
  assert.deepEqual(interval, [70.5, 72.5]);
  assert.equal(current.span.margin, -0.5);
  assert.deepEqual(current.span.shifts, [0.25, -0.25]);
  assert.deepEqual(
    proposal.alternatives.map((x) => x.actions.map((a) => a.value)),
    [
      [8.75, 87.25],
      [8.25, 87.75],
    ],
  );
  const rows = await compare(doc, view, proposal, options);
  assert.deepEqual(
    rows.map((row) => row.balances[0].gap),
    [70.5, 71.5],
  );
  for (const [i, row] of rows.entries()) {
    const trial = evaluate(row.balances[0], fixed);
    assert.equal(trial.span.margin, i);
    assert.equal(trial.balance.difference, 0.5);
    assert.equal(trial.passes, true);
  }
  assert.equal(occurrence(doc.state, "i4").frame.origin.x, 22);
  const linked = plan(doc, { ...fixed, mode: "linked" });
  assert.deepEqual(linked.interval, [70, 73]);
  assert.equal(linked.current.span.margin, 0);
  assert.equal(linked.current.balance.difference, 4.5);
  assert.equal(plan(doc, { ...fixed, movable: ["i4"] }).conflict, "fixed");
  const center = plan(doc, { ...fixed, mode: "linked", movable: ["i4"] });
  assert.equal(center.proposal.alternatives.length, 1);
  assert.equal(center.proposal.alternatives[0].actions[0].value, 20);
  for (const id of ["i2", "i3"]) {
    const single = plan(doc, { ...fixed, movable: [id] });
    assert.deepEqual(
      single.proposal.alternatives.map((a) => a.actions.map((x) => x.id)),
      [[id], [id]],
    );
  }
  assert.equal(plan(doc, { ...fixed, shift: 1 }).conflict, "span");
  const exact = await inspect(doc, view, { ...rule, tolerance: 0 }, options);
  for (const mode of ["independent", "linked"]) {
    const impossible = plan(exact.doc, { ...fixed, mode });
    assert.equal(impossible.conflict, "difference");
    assert.equal(impossible.required, 0.5);
  }
  const bound = await inspect(doc, view, { ...rule, tolerance: 0.5 }, options);
  assert.deepEqual(plan(bound.doc, fixed).interval, [70.5, 72.5]);
  assert.equal(
    plan(bound.doc, { ...fixed, movable: ["i2"] }).conflict,
    "fixed",
  );
});

import { rerun } from "../ui/workbench/design/trial-history.mjs";
test("scoped choice binds evidence to the selected revision, keeps live reuse and reruns on changed positions", async () => {
  const { doc, view } = await shiftedDesk();
  const { proposal } = plan(doc, fixed);
  const [first] = await compare(doc, view, proposal, options);
  const actions = selectionActions(
    first,
    "Nearest preference with no negative margin",
  );
  const choice = actions.at(-1);
  assert.equal(choice.kind, "trialChoice");
  const result = await candidate(doc, view, actions, {
    ...options,
    run: () => assert.fail("must reuse"),
  });
  assert.equal(
    result.next.reviews.every((x) => x.report != null),
    true,
  );
  const chapter = await continueDesign(result.next);
  const saved = await openDesign(JSON.stringify(chapter.log));
  const recovered = (await review(saved, result.p)).doc;
  const recorded = saved.log.chapters.at(-1).changes.at(-1).actions.at(-1);
  assert.deepEqual(recorded, choice);
  assert.deepEqual(rerun(recovered, recorded).current, recorded.trial);
  assert.equal(
    rerun(recovered, recorded, "linked").current.outcome.span.margin,
    0.5,
  );
  const moved = await candidate(recovered, result.p, [move("i4", 23)], options);
  assert.equal(
    rerun(moved.next, recorded).current.outcome.balance.difference,
    2.5,
  );
  const updated = await inspect(
    moved.next,
    moved.p,
    { ...range, minimum: 69 },
    options,
  );
  assert.equal(rerun(updated.doc, recorded).changed, true);
  const replaced = await candidate(
    recovered,
    result.p,
    [{ kind: "parameter", id: "i4", field: 0, value: 59 }],
    options,
  );
  assert.deepEqual(rerun(replaced.next, recorded), { rebind: true });
  for (const mutate of [
    (a) => (a.trial.outcome.span.margin = 2),
    (a) => (a.trial.left = 6),
    (a) => (a.kind = "choice"),
    (a) => (a.values[1][0] = 72),
    (a) => (a.trial.script = "invalid"),
  ]) {
    const edits = structuredClone(actions);
    mutate(edits.at(-1));
    await assert.rejects(revise(doc, edits, doc.log.head));
  }
});

test("boundary policy reinterprets legacy surface witnesses without overwriting their receipt", async () => {
  const { doc, view } = await desk();
  const log = structuredClone(doc.log);
  const entry = log.observations.find(
    (e) => e.observation.check.kind === "range",
  );
  const o = entry.observation;
  o.policy = "placed-binary64-bvh-v1";
  delete o.result.assessment;
  o.result.finding = "below minimum";
  entry.sha256 = await digest(JSON.stringify(o));
  const reopened = (await review(await openDesign(JSON.stringify(log)), view))
    .doc;
  const result = entryFor(reopened, range).report;
  assert.equal(result.reinterpreted_from.sha256, entry.sha256);
  assert.equal(result.reinterpreted_from.finding, "below minimum");
  assert.equal(result.result.assessment.status, "within");
  assert.equal(result.result.assessment.margin, 0);
  assert.equal(
    JSON.stringify(reopened.log.observations),
    JSON.stringify(log.observations),
  );
});
test("decimal translations and exact parity survive trial selection and replay", async () => {
  const { doc, view } = await shiftedDesk();
  const decimal = await inspect(
    doc,
    view,
    { ...range, preferred: 70.8 },
    options,
  );
  const { proposal } = plan(decimal.doc, fixed);
  const [first] = await compare(decimal.doc, view, proposal, options);
  const saved = await revise(
    decimal.doc,
    selectionActions(first),
    decimal.doc.log.head,
  );
  await openDesign(JSON.stringify(saved.log));
  const odd = await inspect(
    doc,
    view,
    { ...range, minimum: 70.000000001, maximum: 70.000000001, preferred: null },
    options,
  );
  const exact = await inspect(
    odd.doc,
    view,
    { ...rule, tolerance: 0 },
    options,
  );
  assert.equal(plan(exact.doc, { ...fixed, shift: 0 }).conflict, "grid");
});

test("native CAD scene trials preserve placed evidence while reusing local definitions across translations", async (t) => {
  const { compileNativeScene, nativeDesignReview } = await import(
    "./native-building.mjs"
  );
  const { mkdtemp, rm } = await import("node:fs/promises");
  const root = await mkdtemp(process.cwd() + "/.moonmold-preview-");
  t.after(() => rm(root, { recursive: true, force: true }));
  const source = compileNativeScene(
    JSON.parse(readFileSync("fixtures/primitive-pair.json", "utf8")),
  );
  const box = (id, x, width) => ({
    ...source.objects[0],
    id,
    shape: ["Move", { x, y: 0, z: 0 }, ["Box", width, 50, 24]],
  });
  source.objects = [
    box("left", 7, 8),
    { ...box("art", 5, 1), presentation_only: true },
    box("right", 85, 8),
    box("middle", 22, 60),
  ];
  const doc = await openDesign(JSON.stringify(source));
  const native = {
    run,
    send: (_, input) => nativeDesignReview(root, input.source),
  };
  const view = await project(doc.state, null, native.send);
  assert.equal(view.world.size, 3);
  const setup = await inspect(
    doc,
    view,
    { ...range, id: "i1", other: "i2" },
    native,
  );
  const b = { ...rule, id: "i1", middle: "i3", other: "i2" };
  const tracked = await inspect(setup.doc, view, b, native);
  assert.equal(tracked.doc.balances[0].offset, 2);
  const scope = movement(b, ["i1", "i2"], 0.25, "independent");
  const { proposal } = plan(tracked.doc, scope);
  const [row] = await compare(tracked.doc, view, proposal, native);
  assert.equal(row.trial.outcome.span.margin, 0);
  const actions = selectionActions(row);
  const selected = await candidate(tracked.doc, view, actions, native);
  const moved = await candidate(
    selected.next,
    selected.p,
    [move("i3", 23)],
    native,
  );
  const rerunTrial = rerun(moved.next, actions.at(-1));
  assert.equal(rerunTrial.current.outcome.balance.difference, 2.5);
  assert.notEqual(
    rerunTrial.current.bindings[1].mesh,
    row.trial.bindings[1].mesh,
  );
  assert.equal(moved.next.log.construction_release, false);
});
