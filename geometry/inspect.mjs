import { verdict, meshPrecision } from "./criteria.mjs";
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
  const { assessment: prior, ...measurement } = result;
  let finding = "observed";
  if (check.purpose === "clearance") {
    const precision = meshPrecision(
      distance,
      result.a.point,
      result.b.point,
      relation === "separated",
    );
    const decision = verdict(check, distance, precision);
    if (decision.assessment.status === "within") {
      if (relation === "unknown")
        decision.finding = "surface minimum met · solid relation unknown";
      else if (relation !== "separated")
        decision.finding = "check solid overlap or contact";
    }
    return { ...measurement, ...decision };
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
  return { ...measurement, finding };
}
