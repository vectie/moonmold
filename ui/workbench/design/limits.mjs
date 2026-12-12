import { limits } from "../../../geometry/criteria.mjs";
export { limits };
// Four translations of two verified boxes on their single separating axis.
// At or past contact the separated-box distance formula no longer applies.
export function study(span, c, shift) {
  if (!span || !Number.isFinite(shift) || shift <= 0 || shift > 10000) return;
  return [-shift, shift].flatMap((a) =>
    [-shift, shift].map((b) => {
      const gap = span.gap + span.sign * (b - a);
      return gap > 0 ? { a, b, gap, ...limits(c, gap) } : { a, b, gap: null };
    }),
  );
}
