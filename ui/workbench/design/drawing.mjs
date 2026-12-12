import { bounds } from "./coverage.mjs";
import { axes, dimensions, coordinates } from "./direct.mjs";
import { button, number, local as l } from "./controls.mjs";
export const xyz = (p) => axes.map((k) => p[k]);
const svgNS = "http://www.w3.org/2000/svg";
export function frameFor(viewer, canvas) {
  return coordinates(
    viewer.camera,
    viewer.prepared,
    canvas.clientWidth,
    canvas.clientHeight,
  );
}
function limits(b) {
  const c = b.kind === "cylinder",
    o = xyz(b.origin),
    r = c ? b.diameter / 2 : 0;
  return [
    o.map((n, i) => n - (i === 2 ? 0 : r)),
    [o[0] + (r || b.width), o[1] + (r || b.depth), o[2] + b.height],
  ];
}
export function boundsShape(p) {
  const { lo, hi } = bounds(p);
  return {
    kind: "box",
    origin: { x: lo[0], y: lo[1], z: lo[2] },
    width: hi[0] - lo[0],
    depth: hi[1] - lo[1],
    height: hi[2] - lo[2],
  };
}
export function outline(b) {
  const [lo, hi] = limits(b);
  const ring = (z) =>
    b.kind === "box"
      ? [
          [lo[0], lo[1], z],
          [hi[0], lo[1], z],
          [hi[0], hi[1], z],
          [lo[0], hi[1], z],
        ]
      : Array.from({ length: 48 }, (_, i) => [
          b.origin.x + (Math.cos((i * Math.PI) / 24) * b.diameter) / 2,
          b.origin.y + (Math.sin((i * Math.PI) / 24) * b.diameter) / 2,
          z,
        ]);
  const bottom = ring(lo[2]),
    top = ring(hi[2]);
  return [
    [...bottom, bottom[0]],
    [...top, top[0]],
    ...bottom.flatMap((p, i) =>
      i % (bottom.length / 4) === 0 ? [[p, top[i]]] : [],
    ),
  ];
}
// Measured surface witnesses and declared plane footprints have distinct sources.
export function witnessLines(r) {
  if (r?.a?.point && r?.b?.point) return [[r.a.point, r.b.point]];
  if (!r?.planes) return [];
  const [u, v, s, t] = r.footprint,
    k = axes.indexOf(r.axis);
  const at = (plane, x, y) => {
    const point = [x, y];
    point.splice(k, 0, plane.level);
    return point;
  };
  return [
    ...r.planes.map((p) =>
      [
        [u, v],
        [s, v],
        [s, t],
        [u, t],
        [u, v],
      ].map(([x, y]) => at(p, x, y)),
    ),
    r.planes.map((p) => at(p, (u + s) / 2, (v + t) / 2)),
  ];
}
export function overlay(layer, viewer, canvas, handle) {
  const svg = document.createElementNS(svgNS, "svg");
  layer.append(svg);
  const buttons = new Map();
  return function draw({ b, tool, active, ghost = [], face, handles = true }) {
    const f = frameFor(viewer, canvas),
      w = canvas.clientWidth,
      h = canvas.clientHeight;
    svg.replaceChildren();
    function path(points, style) {
      const line = document.createElementNS(svgNS, "path");
      const coords = points.map(f.screen);
      if (coords.some((p) => !p)) return;
      line.setAttribute("d", "M" + coords.join("L"));
      line.setAttribute("class", style);
      svg.append(line);
    }
    if (tool === "box" || tool === "cylinder" || !viewer.scene) {
      const scale = 10 ** Math.floor(Math.log10(f.span / 6)),
        extent = scale * 16;
      for (let i = -16; i <= 16; i++) {
        path(
          [
            [-extent, i * scale, 0],
            [extent, i * scale, 0],
          ],
          i ? "grid" : "axis-x",
        );
        path(
          [
            [i * scale, -extent, 0],
            [i * scale, extent, 0],
          ],
          i ? "grid" : "axis-y",
        );
      }
      const p = f.screen([0, 0, 0]);
      if (p) {
        const label = document.createElementNS(svgNS, "text");
        label.textContent = "0 · XY";
        label.setAttribute("x", p[0] - 18);
        label.setAttribute("y", p[1] + 18);
        svg.append(label);
      }
    }
    for (const shape of ghost) for (const line of shape) path(line, "ghost");
    if (face) path([...face, face[0]], "marked");
    const keys = new Set(),
      taken = [];
    function pin(label, text, point, k, sign, name) {
      const p = f.screen(point);
      if (!p || p[0] < 0 || p[1] < 0 || p[0] > w || p[1] > h) return;
      let x = Math.max(31, Math.min(w - 31, p[0])),
        y = Math.max(19, Math.min(h - 19, p[1]));
      const crowded = () =>
        taken.some(([u, v]) => Math.abs(u - x) < 56 && Math.abs(v - y) < 36);
      if (crowded()) {
        const initial = y;
        for (const offset of [-40, 40, -80, 80, -120, 120]) {
          y = initial + offset;
          if (!crowded() && y > 20 && y < h - 20) break;
        }
        if (crowded() || y <= 20 || y > h - 20) return;
        const leader = document.createElementNS(svgNS, "path");
        leader.setAttribute("d", "M" + p + "L" + [x, y]);
        leader.setAttribute("class", "leader");
        svg.append(leader);
      }
      taken.push([x, y]);
      keys.add(label);
      let el = buttons.get(label);
      if (!el) {
        el = button(layer, "", () => {});
        el.setAttribute("aria-label", label);
        el.title = label;
        el.dataset.grip = label;
        el.onpointerdown = (e) => handle(e, el.spec);
        el.onclick = (e) => {
          if (!e.detail) handle(null, el.spec);
        };
        buttons.set(label, el);
      }
      el.spec = { k, sign, point, name };
      el.style.left = x + "px";
      el.style.top = y + "px";
      el.textContent = text;
    }
    if (b) {
      const origin = xyz(b.origin);
      const move = ["move", "duplicate"].includes(tool);
      if (dimensions(b.kind).length)
        for (const line of outline(b))
          path(line, active ? "sketch" : "selected");
      if (handles && move) {
        for (const [i, k] of axes.entries()) {
          const end = origin.map((n, j) => n + (j === i ? f.span * 0.32 : 0));
          path([origin, end], "axis-" + k);
          pin(
            l("Move ", "移动 ") + k.toUpperCase(),
            k.toUpperCase(),
            end,
            i,
            1,
            k,
          );
        }
      } else if (handles && dimensions(b.kind).length) {
        const [lo, hi] = limits(b);
        const middle = lo.map((n, i) => (n + hi[i]) / 2);
        for (const sign of [1, -1])
          for (const k of [2, 0, 1]) {
            if (
              (!active && sign < 0) ||
              (b.kind === "cylinder" && (k === 1 || sign < 0))
            )
              continue;
            const point = middle.map((n, i) =>
              i === k ? (sign === 1 ? hi[i] : lo[i]) : n,
            );
            const key =
              b.kind === "cylinder" && k === 0
                ? "diameter"
                : ["width", "depth", "height"][k];
            const axis = (sign > 0 ? "+" : "−") + axes[k].toUpperCase();
            pin(
              l("Resize ", "调整 ") + axis,
              sign > 0
                ? (key === "diameter" ? "Ø" : "") + number(b[key])
                : axis,
              point,
              k,
              sign,
              key,
            );
          }
      }
    }
    for (const [label, el] of buttons)
      if (!keys.has(label)) {
        el.remove();
        buttons.delete(label);
      }
  };
}
