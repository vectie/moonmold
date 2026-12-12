import { offerBalance, savedBalances } from "./balance-ui.mjs";
import { checkKey, surface } from "./document.mjs";
import { gapOptions, boxSpan } from "./alternatives.mjs";
import { axes, readRect, extent } from "./scope-ui.mjs";
import { role } from "./datums.mjs";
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

import { entryFor, reverseGoal, detailMissing } from "./review.mjs";
import { summary, pair, goalText, trialPanel } from "./review-ui.mjs";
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
  "numeric boundary unresolved": "数值精度不足，临界值未判定",
  "above maximum": "高于最大值",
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
export function inspectPanel(panel, doc, id, report, measure, view, compare) {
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
    ["range", l("Allowed range", "允许区间")],
    ["contact", l("Intended contact", "预期接触")],
    ["axisGap", l("Directional gap", "定向间距")],
  ]);
  const minimum = field(part, l("Minimum · mm", "最小值 · mm"), 0);
  minimum.min = 0;
  const rangeFields = element(part, "div");
  const maximum = field(rangeFields, l("Maximum · mm", "最大值 · mm"), 0);
  const preferred = field(
    rangeFields,
    l("Preferred · mm (optional)", "偏好值 · mm（可选）"),
    "",
  );
  preferred.required = false;
  element(
    rangeFields,
    "p",
    l(
      "Inclusive limits. Equal limits specify an exact nominal. A preference is optional.",
      "含上下限。两端相等表示指定名义值。偏好值仅供比较。",
    ),
  );
  const axisFields = element(part, "div");
  const name = field(axisFields, l("Goal name", "目标名称"), "", "text");
  const basis = select(axisFields, l("Reference surfaces", "参考面"), [
    ["boxes", l("Full box faces", "完整长方体表面")],
    ["nominal", l("Declared nominal planes", "已定义的名义基准面")],
  ]);
  const axis = select(axisFields, l("Gap axis", "间距方向"), axes);
  const rect = extent(
    axisFields,
    axis,
    l("Required footprint", "要求覆盖的矩形"),
  );
  element(
    axisFields,
    "p",
    l(
      "B minus A along the world axis. Both faces must span the rectangle. Define nominal planes in Edit.",
      "沿世界坐标轴从 A 到 B。两面均需覆盖指定矩形。名义基准面可在编辑中定义。",
    ),
  );
  const note = element(part, "p");
  const previous = state.checks.filter((c) => c.id === id);
  const current = report?.check ?? previous.at(-1);
  if (current) other.value = current.other;
  const changes = element(part, "p");
  function update() {
    const saved = previous.find(
      (c) => surface(c) && c.other === other.value && c.purpose !== "observe",
    );
    changes.hidden = !saved || intent.value !== "observe";
    changes.textContent = l(
      "Measuring again keeps the saved requirement.",
      "再次测量会保留已存要求。",
    );
    const directional = intent.value === "axisGap";
    rangeFields.hidden = intent.value !== "range";
    minimum.parentElement.hidden =
      !directional && rangeFields.hidden && intent.value !== "clearance";
    axisFields.hidden = !directional;
    note.textContent = [id, other.value]
      .map((k) => k + " · " + fieldName(role(state, k)))
      .join(" → ");
  }
  function populate(value) {
    intent.value =
      value?.kind === "range"
        ? "range"
        : value?.kind === "axisGap"
          ? "axisGap"
          : (value?.purpose ?? "observe");
    maximum.value = value?.maximum ?? value?.minimum ?? 0;
    preferred.value = value?.preferred ?? "";
    minimum.value = value?.minimum ?? 0;
    name.value = value?.name ?? "";
    basis.value = value?.basis ?? "boxes";
    axis.value = value?.axis ?? "z";
    axis.dispatchEvent(new Event("change"));
    rect.value = value?.footprint?.join(", ") ?? "";
    update();
  }
  populate(current);
  const output = section(panel);
  const clear = () => {
    if (!output.hidden) {
      output.hidden = true;
      measure(null);
    }
  };
  other.onchange = () => {
    populate(previous.findLast((c) => c.other === other.value));
    clear();
  };
  intent.onchange = () => {
    update();
    clear();
  };
  minimum.oninput = clear;
  rangeFields.oninput = clear;
  axisFields.oninput = clear;
  button(
    part,
    l("Measure & remember", "测量并记录"),
    () => {
      if (!minimum.parentElement.hidden && !minimum.reportValidity()) return;
      const directional = intent.value === "axisGap";
      const range = intent.value === "range";
      if (range) {
        maximum.min = minimum.value;
        preferred.min = minimum.value;
        preferred.max = maximum.value;
        if (!maximum.reportValidity() || !preferred.reportValidity()) return;
      }
      const check = range
        ? {
            kind: "range",
            id,
            other: other.value,
            purpose: "clearance",
            minimum: minimum.valueAsNumber,
            maximum: maximum.valueAsNumber,
            preferred: preferred.value === "" ? null : preferred.valueAsNumber,
          }
        : directional
          ? {
              kind: "axisGap",
              id,
              other: other.value,
              name: name.value.trim(),
              axis: axis.value,
              basis: basis.value,
              footprint: readRect(rect),
              purpose: "clearance",
              minimum: minimum.valueAsNumber,
            }
          : {
              kind: "measure",
              id,
              other: other.value,
              purpose: intent.value,
              minimum: intent.value === "clearance" ? minimum.valueAsNumber : 0,
            };
      const saved = state.checks.find((c) => checkKey(c) === checkKey(check));
      if (
        check.purpose !== "observe" &&
        saved &&
        saved.purpose !== "observe" &&
        JSON.stringify(saved) !== JSON.stringify(check) &&
        !confirm(
          l("Change requirement? ", "更改要求？ ") +
            goalText(saved) +
            " → " +
            goalText(check),
        )
      )
        return;
      const reverse = check.purpose !== "observe" && reverseGoal(state, check);
      if (
        reverse &&
        !confirm(
          l("Replace the reversed goal? ", "替换反向目标？ ") +
            pair(reverse) +
            " · " +
            fieldName(reverse.purpose) +
            " " +
            reverse.minimum +
            " mm",
        )
      )
        return;
      measure(check, !!reverse);
    },
    true,
  );
  if (report?.check.id === id) {
    const { result: r } = report;
    element(
      output,
      "h3",
      (r.planes
        ? r.axis.toUpperCase() + l(" gap", " 向间距")
        : l("Surface distance", "表面距离")) +
        " · " +
        number(r.distance_mm) +
        " mm",
    );
    if (r.planes) {
      element(
        output,
        "p",
        r.basis === "nominal"
          ? l("Declared planes only", "仅依据声明的名义平面")
          : l("Verified box faces", "已验证的长方体表面"),
      );
      element(
        output,
        "p",
        r.planes
          .map((p) => p.name + " · " + number(p.level) + " mm")
          .join(" → "),
      );
    } else {
      element(
        output,
        "p",
        l("Solid relation", "实体关系") + " · " + l(r.relation, zh[r.relation]),
        "d-legend",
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
      element(
        output,
        "p",
        detailMissing(view, report.check)
          ? l(
              "Measure to load the detailed witness meshes.",
              "请重新测量以载入详细见证网格。",
            )
          : l(
              "Cyan and pink mark the measured surfaces. A mesh gap cannot establish clearance over a footprint.",
              "青色和粉色标记测量表面。网格最近距离无法证明整个区域的净空。",
            ),
      );
    }
    element(output, "p", l(r.finding, zh[r.finding]));
    if (r.assessment?.status === "uncertain")
      element(
        output,
        "p",
        l("Roundoff estimate · ", "舍入误差估计 · ") +
          number(r.assessment.uncertainty_mm) +
          " mm",
      );
    if (report.reinterpreted_from)
      element(
        output,
        "p",
        l(
          "Current policy reapplied to earlier measurement",
          "已按当前规则重新判读旧测量",
        ),
      );
    if (report.reused_from)
      element(
        output,
        "p",
        l("Reused measurement · ", "复用测量 · ") +
          report.reused_from.revision.slice(0, 10),
      );
    trialPanel(output, [
      { check: report.check, report, span: boxSpan(doc, view, report.check) },
    ]);
    const options = gapOptions(
      doc,
      view,
      report.check,
      l(
        ["Move A", "Move B", "Split equally"],
        ["移动 A", "移动 B", "两侧平分"],
      ),
    );
    if (
      options &&
      report.check.kind === "measure" &&
      r.assessment?.status === "within"
    )
      element(
        output,
        "p",
        l(
          "Minimum already met. Compare moves only to reach the boundary.",
          "已满足下限。如需恰好达到下限，可比较位移方案。",
        ),
      );
    if (options)
      button(
        output,
        l("Compare moves to target", "比较达到目标的位移"),
        () => compare(options),
        false,
      );
    offerBalance(
      output,
      doc,
      report.check,
      boxSpan(doc, view, report.check),
      measure,
    );
    button(output, l("Download observation", "下载观察报告"), () =>
      download("observation-" + report.revision.slice(0, 10) + ".json", report),
    );
  } else output.hidden = true;
  savedBalances(panel, doc, measure, compare);
  if (state.checks.length) {
    const info = section(panel);
    element(info, "h3", l("Saved checks", "已保存检查"));
    for (const c of state.checks) {
      const reverse = reverseGoal(state, c);
      button(info, goalText(c) + " · " + summary(entryFor(doc, c)), () => {
        if (
          reverse &&
          !confirm(
            l(
              "Keep this goal and retire the reverse?",
              "保留此目标并移除反向目标？",
            ),
          )
        )
          return;
        measure(c, !!reverse);
      }).className = "d-source";
      if (surface(c) && c.purpose !== "observe") {
        const remove = button(info, l("Retire requirement", "移除要求"), () => {
          if (confirm(l("Retire requirement? ", "移除要求？ ") + goalText(c)))
            measure({ kind: "retire", id: c.id, other: c.other });
        });
        remove.setAttribute("aria-label", remove.textContent + " · " + pair(c));
      }
      if (reverse)
        element(
          info,
          "p",
          l(
            "Conflicting pair. Choose the goal to keep.",
            "配对目标重复，选择要保留的目标。",
          ),
        );
    }
  }
}
