import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import {
  openDesign,
  revise,
  restore,
} from "../ui/workbench/design/document.mjs";
import {
  review,
  candidate,
  inspect,
  entryFor,
} from "../ui/workbench/design/review.mjs";
import { project } from "../ui/workbench/design/projection.mjs";
import { nativePreview } from "./native-preview.mjs";
import { inspectSurfaces } from "../geometry/inspect.mjs";
const send = async (_, body) =>
  JSON.parse(await nativePreview(process.cwd(), body));
const faces = (p) => p.triangles.map((t) => t.map((i) => p.vertices[i]));
const run = (v, c) =>
  inspectSurfaces(faces(v.world.get(c.id)), faces(v.world.get(c.other)), c);
const options = { send, run };
const source = readFileSync("ui/workbench/design/example.json", "utf8");
const goal = {
  kind: "measure",
  id: "i2",
  other: "i3",
  purpose: "clearance",
  minimum: 70,
};
const move = { kind: "move", id: "i2", field: "x", value: 10 };
async function desk() {
  const doc = await openDesign(source);
  return inspect(doc, await project(doc.state, null, send), goal, options);
}
test("ad hoc observations keep either orientation of a saved goal, explicit retirement is reversible", async () => {
  const { doc, view } = await desk();
  const observe = { ...goal, purpose: "observe", minimum: 0 };
  for (const check of [observe, { ...observe, id: "i3", other: "i2" }]) {
    const measured = await inspect(doc, view, check, options);
    assert.equal(measured.doc.log.head, doc.log.head);
    assert.deepEqual(measured.row.check, goal);
    const { next, p } = await candidate(measured.doc, view, [move], options);
    const saved = (await review(await openDesign(JSON.stringify(next.log)), p))
      .doc;
    assert.equal(entryFor(saved, goal).report.result.finding, "below minimum");
    const retired = await inspect(
      saved,
      p,
      { kind: "retire", id: "i2", other: "i3" },
      options,
    );
    assert.equal(retired.doc.state.checks.length, 0);
    assert.deepEqual((await restore(retired.doc, 2)).state.checks, [goal]);
  }
  // A previous journal that explicitly replaced the minimum must replay literally.
  const old = await revise(doc, [observe], doc.log.head);
  assert.deepEqual((await openDesign(JSON.stringify(old.log))).state.checks, [
    observe,
  ]);
});

test("old and new bounds suggest the deck neighbours, tracking is opt-in and uses detailed surfaces", async () => {
  const { doc, view } = await desk();
  const lift = { kind: "move", id: "i1", field: "z", value: 29 };
  const result = await candidate(doc, view, [lift], options);
  assert.equal(result.targets.length, 0);
  assert.deepEqual(result.coverage.uncovered, ["i1"]);
  assert.deepEqual(
    result.coverage.hints.map((h) => [h.other, h.was, h.now]),
    [
      ["i2", true, false],
      ["i3", true, false],
    ],
  );
  const tracked = await candidate(
    doc,
    view,
    [
      lift,
      ...result.coverage.hints.map(({ id, other }) => ({
        kind: "measure",
        id,
        other,
        purpose: "contact",
        minimum: 0,
      })),
    ],
    options,
  );
  assert.deepEqual(
    tracked.before.map((r) => r.report.result.distance_mm),
    [0, 0],
  );
  assert.deepEqual(
    tracked.targets.map(
      (c) => entryFor(tracked.next, c).report.result.distance_mm,
    ),
    [5, 5],
  );
  assert.equal(tracked.coverage.hints.length, 0);
  assert.equal(doc.state.checks.length, 1);
  const lowered = await candidate(
    result.next,
    result.p,
    [{ ...lift, value: 24 }],
    options,
  );
  assert.ok(lowered.coverage.hints.every((h) => !h.was && h.now));
});

import { limits, study } from "../ui/workbench/design/limits.mjs";
import {
  boxSpan,
  gapOptions,
  compare,
  selectionActions,
} from "../ui/workbench/design/alternatives.mjs";
test("a preferred value guides the move without changing the inclusive interval or the minimum", async () => {
  const { doc, view } = await desk();
  const interval = { ...goal, kind: "range", maximum: 73, preferred: 71 };
  const change = await inspect(doc, view, interval, {
    send,
    run() {
      throw Error("unneeded search");
    },
  });
  assert.equal(change.doc.log.schema, "moonmold.editable-design.v3");
  assert.equal(change.row.report.result.finding, "meets minimum");
  assert.deepEqual(limits(interval, 72), {
    margin: 1,
    above: false,
    offset: 1,
  });
  assert.equal(
    gapOptions(change.doc, view, interval).alternatives[0].actions[0].value,
    7,
  );
  const exact = { ...interval, maximum: 70, preferred: null };
  const { doc: fixed, row } = await inspect(change.doc, view, exact, options);
  assert.equal(row.report.result.finding, "above maximum");
  const saved = await openDesign(JSON.stringify(fixed.log));
  assert.deepEqual(saved.state.checks, [exact]);
  await assert.rejects(
    openDesign(
      JSON.stringify({
        ...fixed.log,
        chapters: undefined,
        schema: "moonmold.editable-design.v2",
      }),
    ),
    /v3/,
  );
  await assert.rejects(
    revise(doc, [{ ...interval, preferred: 80 }], doc.log.head),
    /interval/,
  );
  const initial = boxSpan(doc, view, goal);
  const choices = await compare(
    doc,
    view,
    gapOptions(doc, view, goal),
    options,
  );
  const c = choices[2].reviews[0].span;
  assert.equal(Math.min(...study(initial, goal, 0.25).map((r) => r.gap)), 71.5);
  assert.deepEqual(
    study(c, goal, 0.25).filter((t) => t.margin < 0),
    [
      {
        a: 0.25,
        b: -0.25,
        gap: 69.5,
        margin: -0.5,
        above: false,
        offset: null,
      },
    ],
  );
  assert.ok(study(c, goal, 50).some((x) => x.gap === null));
  assert.equal(study(undefined, goal, 1), undefined);
  assert.equal(doc.log.changes.length, 1);
});

import { continueDesign, digest } from "../ui/workbench/design/document.mjs";
test("revision 128 continues with the original identity, scoped evidence and compared alternatives", async () => {
  const { doc, view } = await desk();
  const input = gapOptions(doc, view, goal);
  const rows = await compare(doc, view, input, options);
  const actions = selectionActions(rows[2], "Nominal 70 and equal sides");
  const chosen = await candidate(doc, view, actions, options);
  const bad = structuredClone(actions);
  bad[0].value += 1;
  await assert.rejects(revise(doc, bad, doc.log.head), /match/);
  const altered = structuredClone(actions);
  altered.at(-1).proposal.alternatives[0].name = "Other";
  await assert.rejects(revise(doc, altered, doc.log.head), /digest/);
  const labels = [
    { kind: "feature", id: "i2", field: 0, value: "Leg width" },
    { kind: "role", id: "i4", value: "outline" },
    {
      kind: "datum",
      id: "i2",
      axis: "z",
      level: 24,
      name: "Top",
      extent: [7, 5, 15, 55],
    },
    { kind: "reorder", id: "i2", field: "position", value: 0 },
  ];
  let last = await revise(chosen.next, labels, chosen.next.log.head);
  while (last.log.changes.length < 128)
    last = await revise(
      last,
      [
        {
          kind: "inventory",
          id: "i2",
          field: "quantity",
          value: 2 + (last.log.changes.length % 2),
        },
      ],
      last.log.head,
    );
  await assert.rejects(revise(last, [move], last.log.head), /chapter/);
  const resumed = await continueDesign(last);
  assert.deepEqual(resumed.state, last.state);
  assert.equal(resumed.log.changes.length, 0);
  assert.equal(
    resumed.log.chapters[0].previous,
    await digest(JSON.stringify(last.log)),
  );
  const choice = resumed.log.chapters[0].changes[1].actions.at(-1);
  assert.deepEqual(choice.proposal, input);
  assert.deepEqual(choice.values, [[72], [70], [70], [70]]);
  assert.equal(choice.index, 2);
  const current = await review(
    resumed,
    await project(resumed.state, null, send),
  );
  assert.equal(entryFor(current.doc, goal).report.result.distance_mm, 70);
  const edited = await candidate(current.doc, current.view, [move], options);
  const reopened = await openDesign(JSON.stringify(edited.next.log));
  assert.deepEqual(reopened.state.decisions, [
    "Split equally · Nominal 70 and equal sides",
  ]);
  assert.deepEqual((await restore(reopened)).state, last.state);
  const broken = structuredClone(edited.next.log);
  broken.chapters[0].ids.reverse();
  await assert.rejects(openDesign(JSON.stringify(broken)), /mapping/);
  const changed = structuredClone(edited.next.log);
  changed.chapters[0].previous = "0".repeat(64);
  await assert.rejects(openDesign(JSON.stringify(changed)), /digest/);
  const other = await openDesign(JSON.stringify(resumed.state.request));
  assert.equal(other.state.checks.length, 0);
  assert.equal(other.state.features.length, 0);
});

import { MeshCache } from "../ui/workbench/design/reuse.mjs";
test("choosing a compared edit revalidates the batch without repeating searches, serialized rows cannot inject measurements", async () => {
  let { doc, view } = await desk();
  for (const id of ["i2", "i3"])
    doc = (
      await inspect(
        doc,
        view,
        { ...goal, id, other: "i4", purpose: "observe", minimum: 0 },
        options,
      )
    ).doc;
  let searches = 0,
    validations = 0;
  const counted = {
    send(...args) {
      validations++;
      return send(...args);
    },
    run(...args) {
      searches++;
      return run(...args);
    },
  };
  const rows = await compare(doc, view, gapOptions(doc, view, goal), counted);
  assert.equal(searches, 7);
  const next = await candidate(
    doc,
    view,
    selectionActions(rows[2], "Nominal"),
    counted,
  );
  assert.equal(searches, 7);
  assert.equal(validations, 4);
  assert.ok(
    next.next.reviews.every(
      (r) => r.report.compared_at?.proposal_sha256 === rows[2].record.sha256,
    ),
  );
  const saved = await openDesign(JSON.stringify(next.next.log));
  assert.equal(
    entryFor((await review(saved, next.p)).doc, goal).report.result.distance_mm,
    70,
  );
  await candidate(
    doc,
    view,
    selectionActions(structuredClone(rows[2])),
    counted,
  );
  assert.equal(searches, 10);
  const changed = await project(doc.state, null, send);
  changed.world.get("i2").local.vertices[0][0] += 0.1;
  await candidate(doc, changed, selectionActions(rows[2]), counted);
  // Both occurrences use this one local definition. All three pairs change.
  assert.equal(changed.world.get("i2").local, changed.world.get("i3").local);
  assert.equal(searches, 13);
});
test("mesh retention obeys byte limits, recency and shape identity", () => {
  const item = { key: "a", vertices: [[1, 2, 3]], triangles: [[0, 0, 0]] };
  const bytes = new TextEncoder().encode(JSON.stringify(item)).length;
  const cache = new MeshCache("source", bytes * 2);
  for (const key of ["a", "b"]) cache.put(key, item);
  assert.deepEqual(cache.get("a", "a"), item);
  cache.put("c", item);
  assert.equal(cache.bytes, bytes * 2);
  assert.equal(cache.get("b", "a"), undefined);
  assert.equal(cache.get("a", "different"), undefined);
  cache.put("d", { ...item, key: "a".repeat(512) });
  assert.equal(cache.get("d", item.key), undefined);
  assert.equal(cache.bytes, bytes);
});
test("switching focus retains exact detail, changing a definition or replacing the source requires projection", async () => {
  const batch = JSON.parse(source);
  while (batch.assembly.instances.length < 33)
    batch.assembly.instances.push(batch.assembly.instances[3]);
  const { state } = await openDesign(JSON.stringify(batch));
  const a = await project(state, null, send, ["i1"]);
  const b = await project(state, a, send, ["i2"]);
  assert.ok(b.world.get("i1").local.overview);
  const again = await project(state, b, send, ["i1"]);
  assert.deepEqual(again.requested, []);
  assert.deepEqual(again.world.get("i1").vertices, a.world.get("i1").vertices);
  const edited = structuredClone(state);
  edited.request.parts[0].shape[1]++;
  assert.deepEqual((await project(edited, b, send, ["i1"])).requested, [
    "deck",
  ]);
  const other = await openDesign(JSON.stringify(batch, null, 2));
  assert.deepEqual(
    (await project(other.state, again, send, ["i1"])).requested,
    ["deck"],
  );
});
