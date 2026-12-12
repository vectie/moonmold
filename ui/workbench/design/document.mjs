import { STUDIO, EMPTY, structural } from "./objects.mjs";
import { isChoice, validateChoice, choiceLabel } from "./proposals.mjs";
import {
  initial,
  apply,
  legacy,
  expect,
  keys,
  digest,
  kind,
  DESIGN,
  REVIEW,
  INTENT,
  RELATIONS,
} from "./model.mjs";
export {
  BATCH,
  ASSEMBLY,
  RECIPE,
  SCENE,
  BUILDING,
  DESIGN,
  REVIEW,
  INTENT,
  RELATIONS,
  definitions,
  occurrence,
  parameters,
  proposal,
  impacts,
  affectedChecks,
  checkKey,
  surface,
  kind,
  keys,
  digest,
} from "./model.mjs";
const encoder = new TextEncoder();
const nextHash = (parent, actions) => digest(JSON.stringify([parent, actions]));
async function applyGroup(state, actions, parent) {
  expect(
    Array.isArray(actions) && actions.length > 0 && actions.length <= 24,
    "Select a bounded set of changes",
  );
  await validateChoice(state, parent, actions);
  for (const action of actions) {
    if (isChoice(action)) state.decisions.push(choiceLabel(action));
    else apply(state, action);
  }
}
export async function openDesign(text) {
  const raw = JSON.parse(text.replace(/^\uFEFF/, ""));
  const wrapped = kind(raw) === "design";
  const v5 = raw?.schema === STUDIO;
  const v4 = v5 || raw?.schema === RELATIONS;
  const v3 = v4 || raw?.schema === INTENT;
  const v2 = v3 || raw?.schema === REVIEW;
  if (wrapped)
    keys(raw, [
      "schema",
      "source",
      "source_sha256",
      "changes",
      "head",
      "construction_release",
      ...(v2 ? ["observations"] : []),
      ...(v3 ? ["chapters"] : []),
    ]);
  if (v3)
    expect(
      Array.isArray(raw.chapters) && raw.chapters.length <= 32,
      "Invalid design chapters",
    );
  if (v2)
    expect(
      Array.isArray(raw.observations) && raw.observations.length <= 256,
      "Invalid observation list",
    );
  const source = wrapped ? raw.source : text;
  expect(
    typeof source === "string" && encoder.encode(source).length <= 20_000_000,
    "Invalid source size",
  );
  expect(!wrapped || source !== EMPTY || v5, "Blank designs require v5");
  const hash = await digest(source);
  const log = wrapped
    ? raw
    : {
        ...(source === EMPTY
          ? { schema: STUDIO, observations: [], chapters: [] }
          : { schema: DESIGN }),
        source,
        source_sha256: hash,
        changes: [],
        head: hash,
        construction_release: false,
      };
  expect(
    log.construction_release === false && log.source_sha256 === hash,
    "Source digest or authority mismatch",
  );
  const state = initial(source, hash);
  const heads = new Set();
  let head = hash;
  for (const chapter of [...(log.chapters ?? []), log]) {
    const archived = chapter !== log;
    if (archived) keys(chapter, ["changes", "ids", "digest", "previous"]);
    expect(
      Array.isArray(chapter.changes) &&
        chapter.changes.length <= 128 &&
        (!archived || chapter.changes.length > 0),
      "Invalid revision count",
    );
    for (const row of chapter.changes) {
      keys(row, ["parent", "actions", "digest"]);
      expect(row.parent === head, "Revision parent mismatch");
      head = await nextHash(head, row.actions);
      expect(row.digest === head, "Change digest mismatch");
      expect(
        v2 || row.actions.every(legacy),
        "New operations require editable design v2",
      );
      expect(
        v3 || !row.actions.some(needsIntent),
        "New operations require editable design v3",
      );
      expect(
        v4 || !row.actions.some(needsRelations),
        "Relationship actions require editable design v4",
      );
      expect(v5 || !row.actions.some(structural), "Object changes require v5");
      await applyGroup(state, row.actions, row.parent);
      heads.add(head);
    }
    if (archived) {
      expect(
        JSON.stringify(state.ids) === JSON.stringify(chapter.ids) &&
          typeof chapter.previous === "string" &&
          /^[a-f0-9]{64}$/.test(chapter.previous),
        "Continuation mapping mismatch",
      );
      head = await chapterHead(head, chapter.ids, chapter.previous);
      expect(head === chapter.digest, "Continuation digest mismatch");
      heads.add(head);
    }
  }
  expect(head === log.head, "Revision head mismatch");
  if (v2) {
    const valid = [];
    for (const entry of log.observations) {
      const o = entry?.observation;
      if (
        o?.source_sha256 !== hash ||
        !heads.has(o.revision) ||
        o.physical_authority !== false ||
        entry.sha256 !== (await digest(JSON.stringify(o)))
      )
        continue;
      valid.push({ observation: o, sha256: entry.sha256 });
    }
    log.observations = valid;
  }
  return { state, log };
}

const needsRelations = (a) =>
  ["balance", "removeBalance", "trialChoice"].includes(a.kind);
function envelope(log, actions) {
  if (
    log.schema === STUDIO ||
    actions.some(structural) ||
    log.schema === RELATIONS ||
    actions.some(needsRelations)
  )
    return {
      schema:
        log.schema === STUDIO || actions.some(structural) ? STUDIO : RELATIONS,
      observations: log.observations ?? [],
      chapters: log.chapters ?? [],
    };
  if (log.schema === INTENT || actions.some(needsIntent))
    return {
      schema: INTENT,
      observations: log.observations ?? [],
      chapters: log.chapters ?? [],
    };
  return actions.every(legacy)
    ? {}
    : { schema: REVIEW, observations: log.observations ?? [] };
}
const needsIntent = (a) => a.kind === "range" || a.kind === "choice";
const chapterHead = (parent, ids, previous) =>
  digest(JSON.stringify(["continue-v1", parent, ids, previous]));
export async function continueDesign(doc) {
  const { log, state } = doc;
  const chapters = log.chapters ?? [];
  expect(
    log.changes.length > 0 && chapters.length < 32,
    "Cannot start another chapter",
  );
  const previous = await digest(JSON.stringify(log));
  const ids = state.ids.slice();
  const head = await chapterHead(log.head, ids, previous);
  return openDesign(
    JSON.stringify({
      ...log,
      schema: [STUDIO, RELATIONS].includes(log.schema) ? log.schema : INTENT,
      head,
      changes: [],
      chapters: [
        ...chapters,
        { changes: log.changes, ids, previous, digest: head },
      ],
      observations: log.observations ?? [],
    }),
  );
}
export async function revise(doc, actions, parent) {
  expect(doc.log.head === parent, "Stale design. Reopen the current revision.");
  expect(
    doc.log.changes.length < 128,
    "Revision limit reached. Start a chapter in Changes.",
  );
  const state = structuredClone(doc.state);
  const copy = structuredClone(actions);
  await applyGroup(state, copy, parent);
  const head = await nextHash(parent, copy);
  return {
    state,
    log: {
      ...doc.log,
      ...envelope(doc.log, copy),
      head,
      changes: [...doc.log.changes, { parent, actions: copy, digest: head }],
    },
  };
}
export function restore(doc, count = 0) {
  expect(
    Number.isInteger(count) && count >= 0 && count <= doc.log.changes.length,
  );
  const changes = doc.log.changes.slice(0, count);
  return openDesign(
    JSON.stringify({
      ...doc.log,
      changes,
      head:
        changes.at(-1)?.digest ??
        doc.log.chapters?.at(-1)?.digest ??
        doc.log.source_sha256,
    }),
  );
}
