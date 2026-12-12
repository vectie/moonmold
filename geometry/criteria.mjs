// Declared mm dimensions have a decimal grid. Transform coordinates can
// already contain arithmetic noise, so resolve their displacement on that grid.
export const POLICY = "placed-bvh-decimal-datums-v2";
const scale = 1e9;
export function ticks(value, translation = false) {
  if (!Number.isFinite(value)) throw Error("Invalid nominal coordinate");
  const rounded = Number(value.toFixed(9));
  const n = Math.round(rounded * scale);
  if (
    !Number.isSafeInteger(n) ||
    (!translation && rounded !== value) ||
    n / scale !== rounded
  )
    throw Error(
      "Nominal dimensions require 0.000000001 mm resolution within the model range.",
    );
  return n;
}
export function mm(units) {
  if (!Number.isSafeInteger(units))
    throw Error("Nominal coordinate out of range");
  return units / scale;
}
export function limits(c, value) {
  const lower = value - c.minimum,
    upper = c.kind === "range" ? c.maximum - value : Infinity;
  return {
    margin: Math.min(lower, upper),
    above: upper < 0,
    offset: c.preferred == null ? null : value - c.preferred,
  };
}
export function criterion(c, value, uncertainty = 0) {
  const assessment = limits(c, value);
  const { margin, above } = assessment;
  const status =
    uncertainty > 0 && Math.abs(margin) <= uncertainty
      ? "uncertain"
      : above
        ? "above"
        : margin < 0
          ? "below"
          : "within";
  return { ...assessment, status, uncertainty_mm: uncertainty };
}
// A roundoff indicator for represented coordinates, not a tolerance on the
// design. The residual tests whether a one-axis box subtraction was exact.
export function meshPrecision(distance, a, b, box) {
  const terms = a.flatMap((x, i) =>
    x === b[i] ? [] : [[Math.max(x, b[i]), Math.min(x, b[i])]],
  );
  if (box && terms.length === 1) {
    const [[hi, lo]] = terms,
      d = hi - lo,
      v = hi - d;
    if (d === distance && hi - (d + v) + (v - lo) === 0) return 0;
  }
  return (
    16 *
    Number.EPSILON *
    Math.max(1, Math.abs(distance), ...a.map(Math.abs), ...b.map(Math.abs))
  );
}
export function verdict(c, value, error = 0) {
  const assessment = criterion(c, value, error);
  const finding = {
    uncertain: "numeric boundary unresolved",
    above: "above maximum",
    below: "below minimum",
    within: "meets minimum",
  }[assessment.status];
  return { assessment, finding };
}
