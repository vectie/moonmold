import {
  local as l,
  fieldName,
  element,
  button,
  field,
  select,
  section,
  number,
  download,
} from "./controls.mjs";

import { entryFor, reverseGoal } from "./review.mjs";
import { summary, pair } from "./review-ui.mjs";
export class Search {
  reset() {
    this.reject?.(new DOMException("Cancelled", "AbortError"));
    this.reject = null;
    this.worker?.terminate();
    this.worker = null;
    this.last = new Map();
  }
  run(view, check) {
    if (!this.worker) {
      this.reset();
      this.worker = new Worker("/workbench/design/search-worker.mjs", {
        type: "module",
      });
    }
    const next = new Map(),
      updates = [];
    for (const id of [check.id, check.other]) {
      const part = view.world.get(id);
      if (part.local.overview)
        throw Error("Original mesh required for inspection.");
      next.set(id, part);
      if (this.last.get(id) !== part)
        updates.push({
          id,
          vertices: part.vertices,
          triangles: part.triangles,
        });
    }
    return new Promise((resolve, reject) => {
      this.reject = reject;
      const fail = (message) => {
        this.reject = null;
        this.reset();
        reject(Error(message));
      };
      this.worker.onerror = (e) => fail(e.message);
      this.worker.onmessage = ({ data }) => {
        if (data.error) return fail(data.error);
        this.reject = null;
        this.last = next;
        resolve(data.result);
      };
      this.worker.postMessage({ check, updates });
    });
  }
}

const zh = {
  separated: "分离",
  unknown: "未判定",
  contact: "接触",
  "a-contains-b": "A 包含 B",
  "b-contains-a": "B 包含 A",
  overlap: "重叠",
  coincident: "重合",
  "below minimum": "低于最小值",
  "surface minimum met · solid relation unknown":
    "表面间距达标，实体关系未判定",
  "meets minimum": "满足最小值",
  "check solid overlap or contact": "检查实体重叠或接触",
  "surfaces apart": "两表面分离",
  touching: "接触",
  "contact or crossing unresolved": "接触或相交未判定",
  observed: "观察值",
};
export function inspectPanel(panel, doc, id, report, measure) {
  const { state } = doc;
  const part = section(panel);
  const options = state.ids.flatMap((key, i) =>
    id === key
      ? []
      : [[key, state.request.assembly.instances[i].part + " · " + key]],
  );
  element(part, "h3", l("Check a relationship", "检查零件关系"));
  if (!options.length) {
    element(
      part,
      "p",
      l(
        "Open an assembly with at least two instances.",
        "请打开至少包含两个实例的装配。",
      ),
    );
    return;
  }
  const other = select(part, l("Second instance", "第二个实例"), options);
  const intent = select(part, l("Purpose", "目标"), [
    ["observe", l("Observe distance", "观察距离")],
    ["clearance", l("Minimum gap", "最小间距")],
    ["contact", l("Intended contact", "预期接触")],
  ]);
  const minimum = field(part, l("Minimum · mm", "最小值 · mm"), 0);
  minimum.min = 0;
  const previous = state.checks.filter((c) => c.id === id);
  function populate() {
    const value = previous.find((c) => c.other === other.value);
    intent.value = value?.purpose || "observe";
    minimum.value = value?.minimum ?? 0;
    minimum.parentElement.hidden = intent.value !== "clearance";
  }
  if (report?.check.id === id) other.value = report.check.other;
  else if (previous.length) other.value = previous.at(-1).other;
  populate();
  const output = section(panel);
  function clear() {
    output.hidden = true;
    measure(null);
  }
  other.onchange = () => {
    populate();
    clear();
  };
  intent.onchange = () => {
    minimum.parentElement.hidden = intent.value !== "clearance";
    clear();
  };
  minimum.oninput = clear;
  button(
    part,
    l("Measure & remember", "测量并记录"),
    () => {
      if (intent.value === "clearance" && !minimum.reportValidity()) return;
      measure({
        kind: "measure",
        id,
        other: other.value,
        purpose: intent.value,
        minimum: intent.value === "clearance" ? minimum.valueAsNumber : 0,
      });
    },
    true,
  );
  if (report?.check.id === id) {
    const { result: r } = report;
    element(
      output,
      "h3",
      l("Surface distance", "表面距离") + " · " + number(r.distance_mm) + " mm",
    );
    element(
      output,
      "p",
      l("Solid relation", "实体关系") + " · " + l(r.relation, zh[r.relation]),
      "d-legend",
    );
    element(output, "p", l(r.finding, zh[r.finding]));
    if (report.reused_from)
      element(
        output,
        "p",
        l("Reused measurement · ", "复用测量 · ") +
          report.reused_from.revision.slice(0, 10),
      );
    for (const k of ["a", "b"])
      element(
        output,
        "p",
        k.toUpperCase() +
          " · " +
          l("triangle ", "三角形 ") +
          r[k].triangle +
          " · " +
          r[k].point.map(number).join(", ") +
          " mm",
      );
    button(output, l("Download observation", "下载观察报告"), () =>
      download("observation-" + report.revision.slice(0, 10) + ".json", report),
    );
  } else output.hidden = true;
  const info = section(panel);
  element(
    info,
    "p",
    l(
      "Cyan and pink show the measured triangles. Solid classification requires two closed axis-aligned boxes. Other meshes can have a positive surface gap while one contains the other.",
      "青色和粉色标出测量三角形。实体判断仅支持两个闭合轴对齐长方体。其他网格即使间距为正也可能互相包含。",
    ),
  );
  if (state.checks.length) {
    element(info, "h3", l("Saved checks", "已保存检查"));
    for (const c of state.checks)
      button(
        info,
        pair(c) +
          " · " +
          fieldName(c.purpose) +
          (c.purpose === "clearance" ? " ≥ " + c.minimum + " mm" : "") +
          " · " +
          summary(entryFor(doc, c)),
        () => measure(c),
      ).className = "d-source";
  }
}
