import { nearest, PAIR_LIMIT } from "../geometry/proximity.mjs";
import { AdapterRejection } from "./protocol.mjs";
import { composeReferenceLayout } from "./reference-layout.mjs";

export const SEPARATION_CONTRACT = "moonmold.reference-surface-separation.v1";
export const SEPARATION_MAX_TRIANGLE_PAIRS = PAIR_LIMIT;
const reject = (message) => {
  throw new AdapterRejection("invalid-reference-separation", message);
};
const sub = (a, b) => a.map((n, i) => n - b[i]);

function witness(composed, part, localIndex, coordinates) {
  const index = part.triangle_range.start + localIndex;
  return {
    instance_id: part.id,
    triangle_index: localIndex,
    layout_triangle_index: index,
    local_vertex_indices: composed.triangles[index].map(
      (n) => n - part.vertex_range.start,
    ),
    coordinates_mm: coordinates,
    source_name: part.source_name,
    source_format: part.source_format,
    source_units: part.source_units,
    source_sha256: part.source_sha256,
    ...(part.source_encoding ? { source_encoding: part.source_encoding } : {}),
    ...(part.selection
      ? {
          selection: structuredClone(part.selection),
          source_face_index: part.triangle_source_faces[localIndex],
        }
      : {}),
    ...(part.glb_nodes ? { glb_nodes: structuredClone(part.glb_nodes) } : {}),
    transform: structuredClone(part.transform),
    losses: [...part.losses],
  };
}

export function measureReferenceSeparation(input) {
  const fields = [
    "layout",
    "instance_a",
    "instance_b",
    "expected_layout_sha256",
    "expected_geometry_sha256",
  ];
  if (
    !input ||
    typeof input !== "object" ||
    Array.isArray(input) ||
    Object.keys(input).some((k) => !fields.includes(k))
  )
    reject(
      "Separation accepts only layout, two instance IDs and expected layout/geometry hashes",
    );
  for (const key of ["expected_layout_sha256", "expected_geometry_sha256"])
    if (!/^[a-f0-9]{64}$/.test(input[key] ?? ""))
      reject(`${key} must bind the instance choices to the inspected layout`);
  const composed = composeReferenceLayout(input.layout);
  if (
    composed.layout_sha256 !== input.expected_layout_sha256 ||
    composed.geometry_sha256 !== input.expected_geometry_sha256
  )
    reject(
      "Stale layout or geometry identity; inspect and select the two instances again",
    );
  const a = composed.parts.find((p) => p.id === input.instance_a),
    b = composed.parts.find((p) => p.id === input.instance_b);
  if (!a || !b || a === b) reject("Choose two different existing instances");
  const pairCount = a.triangle_range.count * b.triangle_range.count;
  const triangles = (p) =>
    composed.triangles
      .slice(
        p.triangle_range.start,
        p.triangle_range.start + p.triangle_range.count,
      )
      .map((face) => face.map((i) => composed.vertices[i]));
  const ta = triangles(a),
    tb = triangles(b);
  let result;
  try {
    result = nearest(ta, tb);
  } catch (error) {
    reject(error.message);
  }
  const { best, indexA, indexB, examined } = result;
  if (
    !Number.isFinite(best.distance) ||
    [...best.a, ...best.b].some((n) => !Number.isFinite(n))
  )
    reject(
      "Separation is unavailable for these represented numeric coordinates",
    );
  return {
    contract_id: SEPARATION_CONTRACT,
    layout_name: composed.layout.name,
    layout_sha256: composed.layout_sha256,
    geometry_sha256: composed.geometry_sha256,
    measurement_kind: "minimum-triangle-surface-distance",
    units: "mm",
    frame: "placed layout XYZ; Z is the grounding axis",
    instance_a: a.id,
    instance_b: b.id,
    distance_mm: best.distance,
    witness_a: witness(composed, a, indexA, best.a),
    witness_b: witness(composed, b, indexB, best.b),
    delta_b_minus_a_mm: sub(best.b, best.a),
    triangle_counts: [ta.length, tb.length],
    triangle_pair_count: pairCount,
    triangle_pairs_examined: examined,
    maximum_triangle_pairs: SEPARATION_MAX_TRIANGLE_PAIRS,
    transform_order: composed.transform_order,
    physical_authority: false,
    qualification:
      "Minimum distance between represented triangle surfaces only. Not solid collision, containment, engineering clearance or physical suitability evidence.",
    limitations: [
      "Open surfaces are allowed. Contained closed shells can have positive surface separation despite overlapping solid interiors; no inside/outside or penetration depth is computed.",
      "Unreferenced vertices are ignored. Existing importer rejection of degenerate input and transform rejection of triangles collapsed by placement precision remain unchanged. No welding, topology repair or source modification is performed.",
      "IEEE double precision, source triangulation and import losses apply. No tolerance, accuracy guarantee or deliberate positive-gap snapping is used; near-degenerate and nearly coplanar geometry may be numerically unstable.",
      "One closest witness pair is reported. Equal minima choose the first encountered candidate; triangle indices refer to the current imported and selected order.",
      "A zero result is represented surface contact/intersection, not proof of a valid assembly. Recalculate after edits and retain the editable layout with this read-only observation.",
    ],
  };
}
