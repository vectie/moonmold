import { local as l, element, field, select, fieldName } from "./controls.mjs";
import { role, planeAxes, placedDatum } from "./datums.mjs";
export const axes = ["x", "y", "z"].map((k) => [k, k.toUpperCase()]);
export function readRect(input) {
  if (!input.value.trim()) return [];
  return input.value
    .trim()
    .split(/[,，\s]+/)
    .map(Number);
}
export function extent(parent, axis, label) {
  const input = field(parent, label, "", "text");
  const hint = element(parent, "small");
  const update = () => {
    const [u, v] = planeAxes(axis.value).map((x) => x.toUpperCase());
    hint.textContent =
      [u + " min", v + " min", u + " max", v + " max"].join(", ") + " · mm";
  };
  axis.addEventListener("change", update);
  update();
  return input;
}
export function scopeFields(group, state, id) {
  const details = element(group, "details");
  element(
    details,
    "summary",
    l("Representation and datums", "几何用途与基准面"),
  );
  const roles = ["model", "envelope", "outline", "section", "unspecified"];
  const names = l(
    ["Full model", "Envelope", "Outline", "Cropped section", "Unspecified"],
    ["完整模型", "占位体", "轮廓示意", "局部剖面", "未指定"],
  );
  const pick = select(
    details,
    l("Use as", "几何用途"),
    roles.map((k, i) => [k, names[i]]),
  );
  pick.value = role(state, id);
  for (const [axis, d] of Object.entries(state.datums[id] ?? {})) {
    const origin =
      state.request.assembly.instances[state.ids.indexOf(id)].frame.origin;
    let coordinate;
    try {
      coordinate = placedDatum(d, origin, axis).level + " mm";
    } catch {
      coordinate = l("Redefine datum", "请重新定义基准面");
    }
    element(
      details,
      "p",
      d.name + " · " + axis.toUpperCase() + " = " + coordinate,
    );
  }
  const add = field(
    details,
    l("Define nominal plane", "定义名义基准面"),
    "",
    "checkbox",
  );
  const plane = element(details, "div");
  plane.hidden = true;
  add.onchange = () => (plane.hidden = !add.checked);
  element(
    plane,
    "p",
    l(
      "Use declared world dimensions. The plane follows translation. Editing its shape clears it.",
      "按世界坐标输入设计值。基准面跟随平移，形状改变后需重新定义。",
    ),
  );
  const name = field(plane, l("Datum name", "基准名称"), "", "text");
  const axis = select(plane, l("Normal axis", "法向轴"), axes);
  axis.value = "z";
  axis.dispatchEvent(new Event("change"));
  const level = field(plane, l("Plane coordinate · mm", "平面坐标 · mm"), 0);
  level.required = false;
  const rect = extent(plane, axis, l("Coverage", "覆盖矩形"));
  return () => {
    const list = [];
    if (pick.value !== role(state, id))
      list.push({ kind: "role", id, value: pick.value });
    if (add.checked)
      list.push({
        kind: "datum",
        id,
        axis: axis.value,
        name: name.value.trim(),
        level: level.valueAsNumber,
        extent: readRect(rect),
      });
    return list;
  };
}
