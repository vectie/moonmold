import { parameters } from "./document.mjs";
import {
  local as l,
  fieldName,
  element,
  field,
  button,
  select,
} from "./controls.mjs";

// Bind names inside one journal. A fresh source starts without aliases.
export function featureEditor(group, state, def, id, values) {
  const params = parameters(state, def);
  if (!params.length) return;
  const ids = state.ids.filter(
    (key, i) => state.request.assembly.instances[i].part === def.part,
  );
  if (ids.length > 1) {
    element(group, "p", l("Shared by ", "共享实例 ") + ids.join(", "));
    if (
      state.type === "batch" &&
      state.request.parts.includes(def) &&
      def.quantity > 1
    ) {
      const variant = element(group, "details");
      element(variant, "summary", l("Make a local variant", "创建单件变体"));
      element(
        variant,
        "p",
        l(
          "Assign one unit to a new definition before editing its shape. Total quantity stays the same.",
          "从原清单分配一件给新定义，再修改其形状。总数量不变。",
        ),
      );
      const name = field(
        variant,
        l("New part identifier", "新零件标识"),
        "",
        "text",
      );
      values.push(() =>
        name.value.trim()
          ? { kind: "variant", id, value: name.value.trim() }
          : null,
      );
    }
  }
  const bindings = state.features.filter((f) => f.part === def.part);
  const aliases = new Map(bindings.map((f) => [f.field, f.name]));
  const changes = new Map(),
    names = new Map();
  const opts = params.map((p, i) => [i, i + 1 + " · " + fieldName(p.label)]);
  const search =
    params.length > 12
      ? field(group, l("Find a parameter", "搜索参数"), "", "search")
      : null;
  if (bindings.length) {
    const pins = element(group, "div", undefined, "d-row");
    for (const f of bindings)
      button(pins, f.name + " · " + f.unit, () => {
        if (search) {
          search.value = "";
          filter();
        }
        choose.value = String(f.field);
        sync();
      });
  } else if (search)
    element(
      group,
      "p",
      l(
        "No named dimensions yet. Select a source parameter to name it.",
        "尚无命名尺寸。选择源参数后可为其命名。",
      ),
    );
  const choose = select(group, l("Parameter", "参数"), opts);
  const value = field(group, l("New value", "新数值"), params[0].value);
  const label = element(group, "details");
  element(label, "summary", l("Name this dimension", "为此尺寸命名"));
  const name = field(label, l("Dimension name", "尺寸名称"), "", "text");
  const count = element(group, "small");
  function sync() {
    const missing = choose.selectedIndex < 0;
    value.disabled = name.disabled = missing;
    if (missing) {
      value.value = name.value = "";
      return;
    }
    const i = Number(choose.value);
    value.value = changes.get(i) ?? params[i].value;
    name.value = names.get(i) ?? aliases.get(i) ?? "";
  }
  function filter() {
    const q = search.value.trim().toLowerCase();
    const list = opts.filter(([i, text]) =>
      (text + " " + (aliases.get(i) ?? "")).toLowerCase().includes(q),
    );
    choose.replaceChildren(...list.map(([i, text]) => new Option(text, i)));
    choose.disabled = !list.length;
    if (!list.length)
      choose.add(new Option(l("No matching parameter", "没有匹配参数"), ""));
    choose.selectedIndex = list.length ? 0 : -1;
    sync();
  }
  if (search) search.oninput = filter;
  if (bindings.length) choose.value = String(bindings[0].field);
  choose.onchange = sync;
  sync();
  function changed() {
    const indexes = [...new Set([...names.keys(), ...changes.keys()])];
    count.textContent = indexes.length
      ? l("Changed parameters · ", "已修改参数 · ") +
        indexes.map((i) => i + 1).join(", ")
      : "";
  }
  name.oninput = () => {
    const i = Number(choose.value),
      v = name.value.trim();
    if (v === (aliases.get(i) ?? "")) names.delete(i);
    else names.set(i, v);
    changed();
  };
  value.oninput = () => {
    const i = Number(choose.value);
    if (value.valueAsNumber === params[i].value) changes.delete(i);
    else changes.set(i, value.value);
    changed();
  };
  values.push(() => [
    ...[...names].map(([field, value]) => ({
      kind: "feature",
      id,
      field,
      value,
    })),
    ...[...changes].map(([field, v]) => ({
      id,
      kind: "parameter",
      field,
      value: v === "" ? NaN : Number(v),
    })),
  ]);
}
