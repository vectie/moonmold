// Scene structure is journal data. The native compiler only receives nonempty scenes.
export const STUDIO = "moonmold.editable-design.v5";
export const EMPTY = '{"schema":"moonmold.blank.v1","units":"mm"}';
export function emptyScene() {
  return {
    schema: "vectie.moonmold.native-scene.v1",
    units: "mm",
    coordinate_frame: "z-up-right-handed",
    objects: [],
    views: [
      {
        name: "render",
        width: 640,
        height: 480,
        eye: { x: 1.2, y: -1.5, z: 0.9 },
        up: { x: 0, y: 0, z: 1 },
        hide: [],
      },
    ],
  };
}
export const structural = (a) =>
  ["addBox", "addCylinder", "duplicate", "removeObject"].includes(a.kind);
export const nextId = (state) => "i" + (state.serial + 1);
export function related(state, id) {
  return [...state.checks, ...state.balances].filter((c) =>
    [c.id, c.middle, c.other].includes(id),
  );
}
export function mutateObjects(s, a, { keys, expect, frame }) {
  expect(s.type === "scene", "Native scenes only");
  const { ids, request, nativeSource } = s;
  const instances = request.assembly.instances;
  const { objects, views } = nativeSource;
  if (a.kind === "removeObject") {
    keys(a, ["kind", "id"]);
    const index = ids.indexOf(a.id);
    expect(index >= 0, "Missing occurrence");
    const { part } = instances[index];
    let slot = -1;
    objects.splice(
      objects.findIndex((o) => !o.presentation_only && ++slot === index),
      1,
    );
    for (const view of views)
      view.hide = view.hide.filter((name) => name !== part);
    ids.splice(index, 1);
    instances.splice(index, 1);
    request.parts = request.parts.filter((d) => d.part !== part);
    s.features = s.features.filter((f) => f.part !== part);
    const lost = related(s, a.id);
    s.detached.push(...lost.map((rule) => ({ id: a.id, part, rule })));
    s.checks = s.checks.filter((c) => !lost.includes(c));
    s.balances = s.balances.filter((c) => !lost.includes(c));
    delete s.datums[a.id];
    delete s.roles[a.id];
    return;
  }
  const copy = a.kind === "duplicate",
    box = a.kind === "addBox";
  keys(a, [
    "kind",
    "id",
    "origin",
    ...(copy
      ? ["source"]
      : box
        ? ["width", "depth", "height"]
        : ["diameter", "height"]),
  ]);
  expect(
    objects.length < 128 && a.id === nextId(s),
    "Scene limit or stale object identity",
  );
  keys(a.origin, ["x", "y", "z"]);
  expect(
    Object.values(a.origin).every(
      (n) => Number.isFinite(n) && Math.abs(n) <= 2e6,
    ),
    "Invalid placement",
  );
  let shape,
    material = "porcelain",
    rgb = 0x8bb9c5;
  if (copy) {
    const instance = instances[ids.indexOf(a.source)];
    expect(instance, "Missing duplicate source");
    const d = request.parts.find((p) => p.part === instance.part);
    shape = structuredClone(d.shape);
    ({ material, rgb } = d.record);
  } else {
    const size = box ? [a.width, a.depth, a.height] : [a.diameter, a.height];
    expect(
      size.every((n) => Number.isFinite(n) && n > 0 && n <= 2e6),
      "Positive dimensions required",
    );
    shape = box
      ? ["Box", ...size]
      : ["Cylinder", a.diameter, a.diameter, a.height, 48];
  }
  const base = (copy ? "copy" : box ? "box" : "cylinder") + "-" + ++s.serial;
  let part = base,
    n = 0;
  while (objects.some((o) => o.id === part)) part = base + "-" + ++n;
  const record = { id: part, material, rgb, presentation_only: false, shape };
  objects.push(record);
  request.parts.push({ record, shape, part, moved: true });
  ids.push(a.id);
  instances.push({ part, frame: { ...frame(), origin: { ...a.origin } } });
  if (copy && s.roles[a.source]) s.roles[a.id] = s.roles[a.source];
}
