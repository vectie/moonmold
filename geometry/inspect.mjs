import { nearest, solidRelation } from "./proximity.mjs";

export function inspectSurfaces(a, b, check) {
  const { best, indexA, indexB, examined } = nearest(a, b);
  const relation = solidRelation(a, b);
  return interpret(
    {
      distance_mm: best.distance,
      relation,
      examined,
      a: { triangle: indexA, point: best.a },
      b: { triangle: indexB, point: best.b },
    },
    check,
  );
}

export function interpret(result, check) {
  const { distance_mm: distance, relation } = result;
  let finding = "observed";
  if (check.purpose === "clearance") {
    if (distance < check.minimum) finding = "below minimum";
    else if (check.kind === "range" && distance > check.maximum)
      finding = "above maximum";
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
      distance > 0
        ? "surfaces apart"
        : relation === "contact"
          ? "touching"
          : relation === "unknown"
            ? "contact or crossing unresolved"
            : "overlap";
  }
  return { ...result, finding };
}
