import { STUDIO } from "./objects.mjs";
import {
  balances,
  trackActions,
  dependencies,
  participants,
} from "./balance.mjs";
import { trialFor } from "./reuse.mjs";
import { coverage } from "./coverage.mjs";
import { directional, role } from "./datums.mjs";
import {
  digest,
  REVIEW,
  INTENT,
  RELATIONS,
  surface,
  checkKey,
  affectedChecks,
  impacts,
  revise,
} from "./document.mjs";
import { inputIdentities, inspectionReport, project } from "./projection.mjs";
import { interpret } from "../../../geometry/inspect.mjs";

// One receipt records one computation. Reinterpretation never rewrites its origin.
import { POLICY as policy } from "../../../geometry/criteria.mjs";
const previousPolicy = "placed-binary64-bvh-v1";
const same = (a, b) => JSON.stringify(a) === JSON.stringify(b);
export const entryFor = (doc, c) =>
  doc.reviews?.find((row) => checkKey(row.check) === checkKey(c));
export function reverseGoal(state, c) {
  return (
    surface(c) &&
    state.checks.find((x) => surface(x) && x.id === c.other && x.other === c.id)
  );
}
export function detailMissing(view, check) {
  return [check.id, check.other].some(
    (id) => view.world.get(id).local.overview,
  );
}
function validResult(view, check, r) {
  if (!Number.isFinite(r?.distance_mm) || r.distance_mm < 0) return false;
  return [
    [r.a, check.id],
    [r.b, check.other],
  ].every(
    ([p, id]) =>
      Number.isInteger(p?.triangle) &&
      p.triangle >= 0 &&
      p.triangle < view.world.get(id).triangles.length &&
      Array.isArray(p.point) &&
      p.point.length === 3 &&
      p.point.every(Number.isFinite),
  );
}
function scope(state, c) {
  return [c.id, c.other].map((id) => role(state, id));
}
async function recover(doc, view, check, entries) {
  const options = entries.filter(
    ({ observation: o }) =>
      (o.policy === policy || o.policy === previousPolicy) &&
      o.source_sha256 === doc.log.source_sha256 &&
      o.check &&
      checkKey(o.check) === checkKey(check) &&
      same(o.roles, scope(doc.state, check)),
  );
  if (!options.length) return;
  const inputs = await inputIdentities(view, check);
  for (const { observation: o, sha256 } of options.reverse()) {
    if (!same(inputs, o.inputs)) continue;
    if (o.policy !== policy && check.kind === "axisGap") continue;
    if (check.kind === "axisGap") {
      if (
        !same(o.check, check) ||
        !same(o.result, directional(doc.state, view, check))
      )
        continue;
    } else if (!validResult(view, check, o.result)) continue;
    const report = {
      ...o,
      policy,
      ...(o.policy !== policy
        ? {
            reinterpreted_from: {
              policy: o.policy,
              finding: o.result.finding,
              sha256,
            },
          }
        : {}),
      check,
      revision: doc.log.head,
      result: check.kind === "axisGap" ? o.result : interpret(o.result, check),
    };
    if (
      o.policy !== policy ||
      o.revision !== report.revision ||
      !same(o.check, check)
    )
      report.reused_from = { revision: o.revision, sha256 };
    return report;
  }
}

// A new document owns its reports. The parent remains unchanged even if a
// preview is cancelled or the worker runs out of budget.
export async function review(
  doc,
  view,
  { run, send, targets = [], force = false, signal, trial } = {},
) {
  const observations = [...(doc.log.observations ?? [])],
    reviews = [];
  const requested = new Set(targets.map(checkKey));
  let selected = view,
    remaining = 12;
  for (const check of doc.state.checks) {
    signal?.throwIfAborted();
    const row = { check };
    reviews.push(row);
    const wanted = requested.has(checkKey(check));
    try {
      let detailed = view;
      if (detailMissing(detailed, check)) {
        if (!wanted) {
          row.deferred = true;
          continue;
        }
        if (remaining <= 0)
          throw Error("Preview limit reached. Inspect this pair separately.");
        detailed = await project(doc.state, selected, send, [
          check.id,
          check.other,
        ]);
        selected = detailed;
      }
      if (!wanted || !force)
        row.report = await recover(doc, detailed, check, observations);
      if (
        !row.report &&
        check.kind === "axisGap" &&
        observations.some(
          ({ observation: o }) =>
            o.policy === previousPolicy &&
            o.check &&
            checkKey(o.check) === checkKey(check),
        )
      )
        row.legacyAxis = true;
      if (!wanted || row.report) continue;
      const matched =
        trial && !force && (await recover(doc, detailed, check, trial.entries));
      if (!matched && remaining-- <= 0)
        throw Error("Preview limit reached. Inspect this pair separately.");
      signal?.throwIfAborted();
      const result =
        matched?.result ??
        (check.kind === "axisGap"
          ? directional(doc.state, detailed, check)
          : await run(detailed, check));
      signal?.throwIfAborted();
      const report = {
        ...(matched
          ? {
              compared_at: {
                ...matched.reused_from,
                index: trial.index,
                proposal_sha256: trial.proposal_sha256,
              },
            }
          : {}),
        ...(await inspectionReport(doc, detailed, check, result)),
        ...(check.kind === "axisGap"
          ? {
              schema: "moonmold.axis-observation.v1",
              scope:
                check.basis === "nominal"
                  ? "Declared nominal planes only"
                  : "Verified box faces over the stated rectangle",
            }
          : {}),
        policy,
        roles: scope(doc.state, check),
      };
      const sha256 = await digest(JSON.stringify(report));
      if (!observations.some((e) => e.sha256 === sha256))
        observations.push({ observation: report, sha256 });
      row.report = report;
    } catch (e) {
      signal?.throwIfAborted();
      row.error = e.message;
    }
  }
  signal?.throwIfAborted();
  const log = observations.length
    ? {
        ...doc.log,
        schema: [INTENT, RELATIONS, STUDIO].includes(doc.log.schema)
          ? doc.log.schema
          : REVIEW,
        observations: observations.slice(-256),
      }
    : doc.log;
  return {
    doc: {
      ...doc,
      log,
      reviews,
      balances: await balances(doc.state, view, reviews),
    },
    view: selected,
  };
}
export async function candidate(doc, view, actions, options) {
  const next = await revise(doc, actions, doc.log.head);
  const affected = impacts(doc.state, next.state);
  const targets = affectedChecks(next.state, affected);
  const scope =
    options.scope ??
    actions.find((a) => a.kind === "trialChoice")?.proposal.scope;
  const focus = [
    ...new Set([
      ...actions.map((a) => a.id),
      ...(scope ? participants(scope) : []),
    ]),
  ];
  // A label or declared datum cannot change a validated mesh. Keep all
  // detailed occurrences and avoid a native projection for metadata alone.
  const metadataOnly = actions.every((a) =>
    ["feature", "role", "datum", "decision"].includes(a.kind),
  );
  const p = metadataOnly
    ? { ...view, requested: [] }
    : await project(next.state, view, options.send, focus);
  options.signal?.throwIfAborted();
  const reviewed = await review(next, p, {
    ...options,
    targets,
    trial: trialFor(actions),
  });
  const before = [];
  for (const check of actions.filter((a) => a.kind === "measure")) {
    // This disposable inspection provides the comparison only. It never
    // writes an extra revision or an observation into the applied parent.
    // A newly added occurrence has no baseline surface.
    if (
      view.world.has(check.id) &&
      view.world.has(check.other) &&
      !doc.state.checks.some((c) => checkKey(c) === checkKey(check))
    ) {
      before.push((await inspect(doc, view, check, options)).row);
    }
  }
  return {
    next: reviewed.doc,
    p,
    targets,
    before,
    coverage: coverage(next.state, affected, view, p),
  };
}
export async function inspect(doc, view, check, options) {
  if (["balance", "removeBalance"].includes(check.kind)) {
    const actions = trackActions(doc.state, check);
    const next = actions.length
      ? await revise(doc, actions, doc.log.head)
      : doc;
    const targets =
      check.kind === "balance"
        ? dependencies(next.state, check).filter(Boolean)
        : [];
    const p =
      targets.length && view.large
        ? await project(next.state, view, options.send, participants(check))
        : view;
    const result = await review(next, p, { ...options, targets });
    return {
      ...result,
      row: targets.length ? entryFor(result.doc, targets[0]) : {},
    };
  }
  if (check.kind === "retire") {
    const next = await revise(doc, [check], doc.log.head);
    return { ...(await review(next, view)), row: {} };
  }
  // Observing a saved pair must never demote its requirement. Legacy
  // journal replay remains literal. Use the original order for witnesses.
  if (check.kind === "measure" && check.purpose === "observe") {
    const saved =
      doc.state.checks.find((c) => checkKey(c) === checkKey(check)) ??
      reverseGoal(doc.state, check);
    if (saved) check = saved;
    options = { ...options, replaceReverse: false };
  }
  const existing = doc.state.checks.some((c) => same(c, check));
  const reverse = reverseGoal(doc.state, check);
  const actions =
    options.replaceReverse && reverse
      ? [{ kind: "retire", id: reverse.id, other: reverse.other }, check]
      : [check];
  const next =
    existing && actions.length === 1
      ? doc
      : await revise(doc, actions, doc.log.head);
  const result = await review(next, view, {
    ...options,
    targets: [check],
    force: existing,
  });
  return { ...result, row: entryFor(result.doc, check) };
}
