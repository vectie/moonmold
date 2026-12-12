import { nearest, solidRelation } from "./proximity.mjs";

export function inspectSurfaces(a, b, check) {
  const { best, indexA, indexB, examined } = nearest(a, b);
  const relation = solidRelation(a, b);
  let finding = "observed";
  if (check.purpose === "clearance") {
    if (best.distance < check.minimum) finding = "below minimum";
    else if (relation === "unknown")
      finding = "surface minimum met · solid relation unknown";
    else
      finding =
        relation === "separated"
          ? "meets minimum"
          : "check solid overlap or contact";
  }
  if (check.purpose === "contact") {
    finding =
      best.distance > 0
        ? "surfaces apart"
        : relation === "contact"
          ? "touching"
          : relation === "unknown"
            ? "contact or crossing unresolved"
            : "overlap";
  }
  return {
    distance_mm: best.distance,
    relation,
    finding,
    examined,
    a: { triangle: indexA, point: best.a },
    b: { triangle: indexB, point: best.b },
  };
}
