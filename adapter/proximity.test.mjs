import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { composeReferenceLayout } from "./reference-layout.mjs";
import { nearest, solidRelation } from "../geometry/proximity.mjs";
import { trianglePair } from "../geometry/triangles.mjs";

function compare(a, b) {
  const { best, indexA, indexB, examined } = nearest(a, b);
  let min = Infinity,
    pair = [];
  outer: for (let i = 0; i < a.length; i++)
    for (let j = 0; j < b.length; j++) {
      const d = trianglePair(a[i], b[j]).distance;
      if (d < min) {
        min = d;
        pair = [i, j];
      }
      if (d === 0) break outer;
    }
  assert.deepEqual([best.distance, indexA, indexB], [min, ...pair]);
  return examined;
}
function triangles(model) {
  return model.parts.map(({ triangle_range: r }) =>
    model.triangles
      .slice(r.start, r.start + r.count)
      .map((t) => t.map((i) => model.vertices[i])),
  );
}
test("indexed ties, small gaps at large offsets, near-coplanar and sparse over-budget inputs", () => {
  const strip = (z, n) =>
    Array.from({ length: n }, (_, i) => [
      [i * 4 + 1e6, 0, z],
      [i * 4 + 1e6, 1, z],
      [i * 4 + 1 + 1e6, 1, z + 1e-14],
    ]);
  compare(strip(0, 75), strip(1e-9, 75).reverse());
  const a = strip(0, 501),
    b = strip(0, 501).reverse();
  const result = nearest(a, b);
  assert.deepEqual(
    [result.indexA, result.indexB, result.best.distance],
    [0, 500, 0],
  );
  assert.ok(result.examined < 250000);
});
test("box relation is separate from the distance and open surfaces stay unknown", () => {
  const source = {
    input_format: "obj",
    units: "mm",
    name: "cube",
    text: readFileSync("fixtures/reference-section-cube.obj", "utf8"),
  };
  for (const [x, d, relation] of [
    [25, 5, "separated"],
    [5, 5, "a-contains-b"],
    [20, 0, "contact"],
    [15, 0, "overlap"],
  ]) {
    const [a, b] = triangles(
      composeReferenceLayout({
        contract_id: "moonmold.reference-layout.v1",
        name: "pair",
        instances: [
          { id: "a", source },
          {
            id: "b",
            source,
            transform: { scale: 0.5, translation_mm: [x, 5, 5] },
          },
        ],
      }),
    );
    assert.equal(nearest(a, b).best.distance, d);
    assert.equal(solidRelation(a, b), relation);
    assert.equal(solidRelation(a.slice(1), b), "unknown");
  }
});

if (process.env.MOONMOLD_CONSOLE_TRIAL === "1")
  test("local R01 differential across the entire assembly", () => {
    const parts = triangles(
      composeReferenceLayout(JSON.parse(readFileSync(".tmp/console.json"))),
    );
    let tested = 0,
      total = 0,
      peak = 0;
    for (let i = 0; i < parts.length; i++)
      for (let j = i + 1; j < parts.length; j++) {
        const count = compare(parts[i], parts[j]);
        tested++;
        total += count;
        peak = Math.max(peak, count);
      }
    assert.equal(tested, 120);
    console.log({ tested, total, peak });
  });
