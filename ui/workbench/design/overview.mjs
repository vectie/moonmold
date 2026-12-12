// Conservative display boxes from validated native recipes. A cut never
// enlarges its base. These boxes must never enter measurements or exports.
const axes = ["x", "y", "z"];
const xyz = (p) => axes.map((k) => p[k]);
export const transform = (v, f) =>
  axes.map((k) => f.origin[k] + f.x[k] * v[0] + f.y[k] * v[1] + f.z[k] * v[2]);
function corners(points) {
  if (!points.length) throw Error("Empty definition has no bounds.");
  const lo = [Infinity, Infinity, Infinity],
    hi = [-Infinity, -Infinity, -Infinity];
  for (const p of points)
    for (let k = 0; k < 3; k++) {
      lo[k] = Math.min(lo[k], p[k]);
      hi[k] = Math.max(hi[k], p[k]);
    }
  return Array.from({ length: 8 }, (_, i) =>
    lo.map((x, k) => (i & (1 << k) ? hi[k] : x)),
  );
}
function bounds([op, a, b, c, d]) {
  switch (op) {
    case "Box":
      return corners([
        [0, 0, 0],
        [a, b, c],
      ]);
    case "Rounded":
      return corners([
        [-a / 2, -b / 2, 0],
        [a / 2, b / 2, c],
      ]);
    case "Cylinder": {
      const r = Math.max(a, b) / 2;
      return corners([
        [-r, -r, 0],
        [r, r, c],
      ]);
    }
    case "Hull":
      return corners(
        a.flatMap((v) => [
          [v.x, v.y, 0],
          [v.x, v.y, b],
        ]),
      );
    case "Capsule":
    case "Rod":
      return corners(
        [a, b].flatMap((p) =>
          [-1, 1].map((sign) =>
            xyz(p).map((v, k) =>
              op === "Capsule" && k === 2
                ? sign < 0
                  ? 0
                  : d
                : v + (sign * c) / 2,
            ),
          ),
        ),
      );
    case "Transform":
      return corners(bounds(b).map((v) => transform(v, a)));
    case "Cut":
      return bounds(a);
    case "Join":
      return corners(a.flatMap(bounds));
    default:
      throw Error("Unsupported overview shape");
  }
}
export function overview(shape) {
  return {
    overview: true,
    vertices: bounds(shape),
    triangles: [
      [0, 2, 3],
      [0, 3, 1],
      [4, 5, 7],
      [4, 7, 6],
      [0, 1, 5],
      [0, 5, 4],
      [2, 6, 7],
      [2, 7, 3],
      [0, 4, 6],
      [0, 6, 2],
      [1, 3, 7],
      [1, 7, 5],
    ],
  };
}
