import { rectangle } from "./datums.mjs";
// A local revision is an exact source and a chain of typed changes. Meshes,
// handoff decisions and renderer state never enter the editable source.
export const DESIGN = "moonmold.editable-design.v1";
export const INTENT = "moonmold.editable-design.v3";
export const REVIEW = "moonmold.editable-design.v2";
export const BATCH = "vectie.moonmold.native-cad.batch.v1";
export const ASSEMBLY = "vectie.moonmold.assembly.v1";
export const RECIPE = "vectie.moonmold.shape.v1";
const profiles = new Set([
  "moonmold.reference-profile-extrusion.v1",
  "moonmold.reference-profile-extrusion.v2",
]);
const encoder = new TextEncoder();
export async function digest(text) {
  const bytes = await crypto.subtle.digest("SHA-256", encoder.encode(text));
  return Array.from(new Uint8Array(bytes), (b) =>
    b.toString(16).padStart(2, "0"),
  ).join("");
}
function expect(ok, message = "Invalid editable design") {
  if (!ok) throw Error(message);
}
export function keys(value, names) {
  expect(
    value &&
      typeof value === "object" &&
      !Array.isArray(value) &&
      Object.keys(value).length === names.length &&
      names.every((n) => Object.hasOwn(value, n)),
    "Unexpected or missing revision field",
  );
}
export function kind(doc) {
  if (doc?.contract_id === "moonmold.reference-layout.v1") return "reference";
  if ([DESIGN, REVIEW, INTENT].includes(doc?.schema)) return "design";
  if (doc?.schema === ASSEMBLY) return "snapshot";
  if (doc?.schema === BATCH) return "batch";
  if (doc?.schema === RECIPE || doc?.schema === "vectie.moonlink.shape.v1")
    return "recipe";
  if (profiles.has(doc?.contract_id)) return "profile";
  return null;
}
const frame = () => ({
  origin: { x: 0, y: 0, z: 0 },
  x: { x: 1, y: 0, z: 0 },
  y: { x: 0, y: 1, z: 0 },
  z: { x: 0, y: 0, z: 1 },
});
function initial(text, sourceHash) {
  const raw = JSON.parse(text.replace(/^\uFEFF/, ""));
  const type = kind(raw);
  if (type === "snapshot") {
    const names = [...new Set(raw.instances?.map((p) => p.part))];
    throw Error(
      "Assembly snapshot · " +
        names.length +
        " unresolved definitions (" +
        names.slice(0, 6).join(", ") +
        (names.length > 6 ? "…" : "") +
        "). Open the original batch request to recover parts and envelopes.",
    );
  }
  expect(
    ["batch", "recipe", "profile", "reference"].includes(type),
    "Open a native batch, part recipe, profile or design.",
  );
  let request = raw;
  if (type === "reference") {
    expect(
      Array.isArray(raw.instances) && raw.instances.length <= 16,
      "Expected a reference layout",
    );
    const parts = raw.instances.map((item) => ({
      part: item.id,
      reference: item,
    }));
    const instances = raw.instances.map((item) => {
      const [x, y, z] = item.transform?.translation_mm ?? [0, 0, 0];
      return { part: item.id, frame: { ...frame(), origin: { x, y, z } } };
    });
    request = {
      project: raw.name,
      units: "mm",
      parts,
      envelopes: [],
      assembly: { schema: ASSEMBLY, construction_release: false, instances },
    };
  } else if (type !== "batch") {
    const part = type === "profile" ? raw.name : raw.part;
    if (type === "recipe")
      expect(raw.units === "mm", "Native recipes require millimetres.");
    request = {
      schema: BATCH,
      project: part,
      units: "mm",
      parts: [{ part, shape: raw.shape, quantity: 1, density_kg_per_mm3: 1 }],
      envelopes: [],
      assembly: {
        schema: ASSEMBLY,
        construction_release: false,
        instances: [{ part, frame: frame() }],
      },
    };
  }
  expect(
    request.units === "mm" &&
      request.assembly?.schema === ASSEMBLY &&
      request.assembly.construction_release === false &&
      Array.isArray(request.parts) &&
      Array.isArray(request.envelopes) &&
      Array.isArray(request.assembly.instances) &&
      request.assembly.instances.length > 0 &&
      request.assembly.instances.length <= 4096,
    "Invalid digital assembly or units",
  );
  // Keys belong to the immutable imported source. Reordering changes the view,
  // never the original slot. An unrelated import starts new identities.
  const ids = request.assembly.instances.map((_, i) => "i" + (i + 1));
  return {
    type,
    request,
    profile: type === "profile" ? raw : null,
    ids,
    sourceHash,
    checks: [],
    roles: {},
    datums: {},
    features: [],
    decisions: [],
  };
}

export function definitions(state) {
  return new Map(
    [...state.request.parts, ...state.request.envelopes].map((p) => [
      p.part,
      p,
    ]),
  );
}
export function occurrence(state, id) {
  const i = state.ids.indexOf(id);
  expect(i >= 0, "Missing occurrence. Select it again.");
  return state.request.assembly.instances[i];
}
const fields = {
  Box: ["Width", "Depth", "Height"],
  Rounded: ["Width", "Depth", "Height", "Radius"],
  Cylinder: ["Base diameter", "Top diameter", "Height", "Facets"],
  Rod: ["Start", "End", "Diameter"],
  Capsule: ["Start", "End", "Diameter", "Height"],
  Hull: ["Points", "Height"],
};
// Only existing, numeric shape leaves are editable. No user-supplied property
// names, formulas or paths are evaluated.
export function parameters(state, definition) {
  if (state.type === "reference") return [];
  const out = [];
  function add(object, key, label) {
    if (Number.isFinite(object[key]))
      out.push({
        label,
        value: object[key],
        set: (v) => {
          object[key] = v;
        },
      });
  }
  function vector(v, label) {
    for (const k of ["x", "y", "z"]) add(v, k, label + " " + k.toUpperCase());
  }
  function shape(s, label, depth = 0) {
    expect(depth <= 64 && Array.isArray(s), "Invalid shape");
    const op = s[0];
    if (op === "Cut") {
      shape(s[1], label + "Base · ", depth + 1);
      s[2].forEach((child, i) =>
        shape(child, label + "Cut " + (i + 1) + " · ", depth + 1),
      );
    } else if (op === "Join")
      s[1].forEach((child, i) =>
        shape(child, label + "Join " + (i + 1) + " · ", depth + 1),
      );
    else if (op === "Transform") {
      vector(s[1].origin, label + "Local");
      shape(s[2], label, depth + 1);
    } else if (Object.hasOwn(fields, op))
      fields[op].forEach((field, i) => {
        const value = s[i + 1],
          name = label + op + " · " + field;
        if (field === "Points")
          value.forEach((p, k) => vector(p, name + " " + (k + 1)));
        else if (typeof value === "object") vector(value, name);
        else add(s, i + 1, name);
      });
  }
  if (state.profile) {
    add(state.profile, "height", "Height (" + state.profile.units + ")");
    for (const key of ["vertices", "cutout"])
      state.profile[key]?.forEach((v, i) => {
        for (let k = 0; k < 2; k++)
          add(v, k, key + " " + (i + 1) + " " + "XY"[k]);
      });
  } else shape(definition.shape, "");
  return out;
}

const validLabel = (v) =>
  typeof v === "string" && v.trim().length > 0 && v.length <= 80;
const legacy = (a) =>
  ["measure", "move", "inventory", "parameter", "reorder"].includes(a.kind);
function apply(state, action) {
  const id = action?.id,
    item = occurrence(state, id);
  const def = definitions(state).get(item.part);
  expect(def, "Missing definition");
  const value = action.value;
  if (action.kind === "decision") {
    keys(action, ["kind", "id", "value"]);
    expect(
      typeof value === "string" && value.trim().length && value.length <= 320,
      "Give a short reason for this choice",
    );
    state.decisions.push(value);
    return;
  }
  if (action.kind === "feature") {
    keys(action, ["kind", "id", "field", "value"]);
    const p = parameters(state, def)[action.field];
    expect(
      Number.isInteger(action.field) &&
        p &&
        (value === "" || validLabel(value)),
      "Select a scalar and supply a short name",
    );
    state.features = state.features.filter(
      (f) => f.part !== def.part || f.field !== action.field,
    );
    if (value) {
      expect(
        !state.features.some((f) => f.part === def.part && f.name === value),
        "Choose a unique name for this definition",
      );
      state.features.push({
        part: def.part,
        field: action.field,
        label: p.label,
        name: value,
        unit: p.label.endsWith("Facets")
          ? "count"
          : (state.profile?.units ?? "mm"),
      });
    }
    return;
  }
  if (action.kind === "variant") {
    keys(action, ["kind", "id", "value"]);
    const parts = state.request.parts;
    expect(
      state.type === "batch" &&
        parts.includes(def) &&
        parts.length < 512 &&
        def.quantity > 1 &&
        state.request.assembly.instances.filter((i) => i.part === def.part)
          .length > 1,
      "A local variant needs a repeated part with spare inventory",
    );
    expect(
      typeof value === "string" &&
        /^[a-zA-Z0-9_-]{1,64}$/.test(value) &&
        !definitions(state).has(value),
      "Choose a new part identifier",
    );
    parts.push({ ...structuredClone(def), part: value, quantity: 1 });
    def.quantity--;
    item.part = value;
    state.features.push(
      ...state.features
        .filter((f) => f.part === def.part)
        .map((f) => ({ ...f, part: value })),
    );
    return;
  }
  if (action.kind === "role") {
    keys(action, ["kind", "id", "value"]);
    expect(
      ["model", "outline", "section", "envelope", "unspecified"].includes(
        value,
      ),
      "Invalid representation role",
    );
    state.roles[id] = value;
    return;
  }
  if (action.kind === "datum" || action.kind === "axisGap") {
    const { axis, name } = action;
    expect(
      ["x", "y", "z"].includes(axis) && validLabel(name),
      "Name the datum or gap and select an axis",
    );
    if (action.kind === "datum") {
      keys(action, ["kind", "id", "name", "axis", "level", "extent"]);
      expect(
        rectangle(action.extent) && Number.isFinite(action.level),
        "Enter a valid plane and coverage rectangle",
      );
      state.datums[id] ??= {};
      state.datums[id][axis] = {
        name,
        level: action.level,
        extent: action.extent,
        origin: { ...item.frame.origin },
      };
    } else {
      keys(action, [
        "kind",
        "id",
        "other",
        "name",
        "basis",
        "axis",
        "footprint",
        "purpose",
        "minimum",
      ]);
      occurrence(state, action.other);
      expect(
        id !== action.other &&
          ["boxes", "nominal"].includes(action.basis) &&
          action.purpose === "clearance" &&
          rectangle(action.footprint) &&
          Number.isFinite(action.minimum) &&
          action.minimum >= 0,
        "Invalid directional goal or footprint",
      );
      state.checks = state.checks.filter(
        (c) => checkKey(c) !== checkKey(action),
      );
      state.checks.push(action);
    }
    return;
  }
  if (action.kind === "retire") {
    keys(action, ["kind", "id", "other"]);
    const i = state.checks.findIndex(
      (c) => surface(c) && c.id === id && c.other === action.other,
    );
    expect(i >= 0, "Unknown goal");
    state.checks.splice(i, 1);
    return;
  }
  if (surface(action)) {
    const range = action.kind === "range";
    keys(action, [
      "kind",
      "id",
      "other",
      "purpose",
      "minimum",
      ...(range ? ["maximum", "preferred"] : []),
    ]);
    if (range)
      expect(
        action.purpose === "clearance" &&
          Number.isFinite(action.maximum) &&
          action.maximum >= action.minimum &&
          (action.preferred === null ||
            (Number.isFinite(action.preferred) &&
              action.preferred >= action.minimum &&
              action.preferred <= action.maximum)),
        "Expected a valid interval and a preference within it",
      );
    occurrence(state, action.other);
    expect(
      id !== action.other &&
        ["observe", "clearance", "contact"].includes(action.purpose) &&
        Number.isFinite(action.minimum) &&
        action.minimum >= 0,
      "Invalid inspection intent",
    );
    state.checks = state.checks.filter(
      (c) => !surface(c) || c.id !== id || c.other !== action.other,
    );
    state.checks.push(action);
    return;
  }
  keys(action, ["kind", "id", "value", "field"]);
  const field = action.field;
  if (action.kind === "reorder") {
    expect(
      field === "position" &&
        Number.isInteger(value) &&
        value >= 0 &&
        value < state.ids.length,
    );
    const index = state.ids.indexOf(id);
    for (const list of [state.request.assembly.instances, state.ids])
      list.splice(value, 0, list.splice(index, 1)[0]);
    return;
  }
  expect(Number.isFinite(value), "Expected a finite number");
  switch (action.kind) {
    case "move":
      expect(
        ["x", "y", "z"].includes(field) &&
          Math.abs(value) <= (state.type === "reference" ? 1e9 : 10000),
        "Offset outside the model range",
      );
      item.frame.origin[field] = value;
      break;
    case "parameter": {
      const p = parameters(state, def);
      expect(
        Number.isInteger(field) && field >= 0 && field < p.length,
        "Unknown parameter",
      );
      if (value !== p[field].value)
        for (const key of state.ids)
          if (occurrence(state, key).part === item.part)
            delete state.datums[key];
      p[field].set(value);
      break;
    }
    case "inventory":
      expect(state.type === "batch" && state.request.parts.includes(def));
      expect(
        (field === "quantity" &&
          Number.isInteger(value) &&
          value > 0 &&
          value <= 100000) ||
          (field === "density_kg_per_mm3" && value > 0 && value <= 1),
        "Invalid quantity or density",
      );
      def[field] = value;
      break;
    default:
      throw Error("Unsupported design change");
  }
}
const nextHash = (parent, actions) => digest(JSON.stringify([parent, actions]));
function applyGroup(state, actions) {
  expect(
    Array.isArray(actions) && actions.length > 0 && actions.length <= 24,
    "Select a bounded set of changes",
  );
  for (const action of actions) apply(state, action);
}
export async function openDesign(text) {
  const raw = JSON.parse(text.replace(/^\uFEFF/, ""));
  const wrapped = kind(raw) === "design";
  const v3 = raw?.schema === INTENT;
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
    ]);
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
  const hash = await digest(source);
  const log = wrapped
    ? raw
    : {
        schema: DESIGN,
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
  expect(
    Array.isArray(log.changes) && log.changes.length <= 128,
    "Too many revisions",
  );
  const state = initial(source, hash);
  let head = hash;
  for (const row of log.changes) {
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
    applyGroup(state, row.actions);
  }
  expect(head === log.head, "Revision head mismatch");
  if (v2) {
    const heads = new Set(log.changes.map((row) => row.digest));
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

const needsIntent = (a) => a.kind === "range";
export async function revise(doc, actions, parent) {
  expect(doc.log.head === parent, "Stale design. Reopen the current revision.");
  expect(
    doc.log.changes.length < 128,
    "Revision limit reached. Export the source to start a new history.",
  );
  const state = structuredClone(doc.state);
  const copy = structuredClone(actions);
  applyGroup(state, copy);
  const head = await nextHash(parent, copy);
  return {
    state,
    log: {
      ...doc.log,
      ...(copy.some(needsIntent)
        ? { schema: INTENT, observations: doc.log.observations ?? [] }
        : copy.every(legacy) || doc.log.schema === INTENT
          ? {}
          : { schema: REVIEW, observations: doc.log.observations ?? [] }),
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
      head: changes.at(-1)?.digest ?? doc.log.source_sha256,
    }),
  );
}
export function impacts(before, after) {
  const result = [],
    previous = definitions(before);
  for (const [name, d] of definitions(after)) {
    const old = previous.get(name);
    const ids = after.ids.filter(
      (_, i) => after.request.assembly.instances[i].part === name,
    );
    if (!old) {
      result.push({
        part: name,
        ids,
        change: "variant",
        recheck: ["inventory", "assembly", "surface checks"],
      });
      continue;
    }
    if (
      JSON.stringify(before.profile || old.shape) !==
      JSON.stringify(after.profile || d.shape)
    )
      result.push({
        part: name,
        ids,
        change: "shape",
        recheck: ["geometry", "sections", "assembly", "surface checks", "mass"],
      });
    if (old.quantity !== d.quantity)
      result.push({
        part: name,
        ids,
        change: "quantity",
        recheck: ["inventory", "placed count", "mass totals"],
      });
    if (old.density_kg_per_mm3 !== d.density_kg_per_mm3)
      result.push({
        part: name,
        ids,
        change: "density",
        recheck: ["mass", "mass totals"],
      });
  }
  const prior = new Map(
    before.ids.map((id, i) => [id, before.request.assembly.instances[i]]),
  );
  for (const [i, id] of after.ids.entries()) {
    const current = after.request.assembly.instances[i];
    if (
      before.roles[id] !== after.roles[id] ||
      JSON.stringify(before.datums[id]) !== JSON.stringify(after.datums[id])
    )
      result.push({
        part: current.part,
        ids: [id],
        change: "scope",
        recheck: ["surface checks"],
      });
    if (JSON.stringify(prior.get(id).frame) !== JSON.stringify(current.frame))
      result.push({
        part: current.part,
        ids: [id],
        change: "placement",
        recheck: ["assembly", "sections", "surface checks"],
      });
  }
  if (before.ids.join() !== after.ids.join())
    result.push({ change: "order", ids: [], recheck: ["assembly order"] });
  return result;
}

// A proposal can only supply the same scalar edits exposed in the inspector.
// Bind it to one occurrence and revision so a preview cannot switch targets.
export function proposal(text, doc, id) {
  expect(text.length <= 16000, "Proposal is too large");
  const input = JSON.parse(text);
  keys(input, ["schema", "parent", "actions"]);
  expect(
    input.schema === "moonmold.design-proposal.v1" &&
      input.parent === doc.log.head,
    "Stale or unsupported proposal. Supply the current revision.",
  );
  expect(
    Array.isArray(input.actions) &&
      input.actions.length > 0 &&
      input.actions.length <= 24,
    "Expected 1–24 changes",
  );
  const seen = new Set();
  for (const action of input.actions) {
    keys(action, ["kind", "id", "field", "value"]);
    expect(
      action.id === id &&
        ["move", "parameter", "inventory"].includes(action.kind),
      "Select the proposed instance first. Only numeric edits are supported.",
    );
    const key = action.kind + " " + action.field;
    expect(!seen.has(key), "Duplicate parameter");
    seen.add(key);
  }
  return input.actions;
}

export const surface = (c) => c.kind === "measure" || c.kind === "range";
export function checkKey(c) {
  return [surface(c) ? "measure" : c.kind, c.id, c.other, c.name ?? ""].join(
    "|",
  );
}
export function affectedChecks(state, changes) {
  const impacted = new Set(
    changes
      .filter((d) => d.recheck.includes("surface checks"))
      .flatMap((d) => d.ids),
  );
  return state.checks.filter(
    (c) => impacted.has(c.id) || impacted.has(c.other),
  );
}
