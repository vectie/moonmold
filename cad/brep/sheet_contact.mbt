///|
/// An isolated contact. The common normal points towards
/// the side occupied locally by the first sheet relative to the second.
#derive(ToJson)
pub struct SheetTouch {
  point : Vec
  normal : Vec
}

///|
/// Regular intersection curves and isolated point contacts.
#derive(ToJson)
pub struct SheetIntersection {
  curves : Array[Curve]
  touches : Array[SheetTouch]
  // Isolated intersections on a trim with distinct support normals.
  boundary_points : Array[Vec]
}

///|
// Equal projected poles and proportional weights in a common basis
// make the two sheets graphs over exactly the same parameter chart.
fn matching_projection(
  a : @nurbs.Surface,
  b : @nurbs.Surface,
  axis : Vec,
) -> Bool {
  let ratio = a.net[0][0].weight / b.net[0][0].weight
  for i, row in a.net {
    for j, p in row {
      let q = b.net[i][j]
      if (p.weight - ratio * q.weight).abs() > 1.0e-13 * p.weight ||
        p.point.sub(q.point).cross(axis).length() > 1.0e-12 {
        return false
      }
    }
  }
  true
}

///|
// The signed determinant of each pair of control directions has
// to agree throughout the projection. This excludes multiple sheets
// above the same projected point, including between samples.
fn injective_projection(a : @nurbs.Surface, axis : Vec) -> Bool raise {
  let us = chart_directions(a).rays
  let vs = chart_directions(a.transpose()).rays
  let direction = if us[0].cross(vs[0]).dot(axis) > 0 {
    axis
  } else {
    axis.scale(-1)
  }
  us.all(u => vs.all(w => u.cross(w).dot(direction) > 1.0e-10))
}

///|
/// Intersect two tensor sheets with a shared one-to-one parallel
/// projection. Resolve parameter swaps, reversal and basis differences.
/// Independent XY grids are restricted to their common rectangle.
/// Singular curves, coincident cells and uncertain contacts raise.
///
/// ```mbt check
/// test {
///   let f : (@nurbs.Surface, @nurbs.Surface) -> @brep.SheetIntersection raise = @brep.sheet_intersection
///   ignore(f)
/// }
/// ```
pub fn sheet_intersection(
  left : @nurbs.Surface,
  right : @nurbs.Surface,
) -> SheetIntersection raise {
  left.validate()
  right.validate()
  if !same_footprint(spline_limits(left), spline_limits(right)) &&
    (try {
      graph_grid(left)
      graph_grid(right)
      true
    } catch {
      _ => false
    }) {
    guard roof_overlap(left, right) is Some((a, b)) else {
      return { curves: [], touches: [], boundary_points: [], }
    }
    guard shared_chart(a.net, b.net, v(0, 0, 1)) is Some(field) else {
      fail("Sheets need a shared regular projection and distinct supports")
    }
    let touches = []
    let contacts = []
    let curves = field.window_sections(touches, contacts)
    return {
      curves,
      touches,
      boundary_points: contacts.filter(c => !c.interior).map(c => c.point),
    }
  }
  let sides : Array[@nurbs.Side] = [U0, U1, V0, V1]
  for side in sides {
    for flip in [false, true] {
      let oriented = right.oriented(side, true, flip)
      let mut delta = v(0, 0, 0)
      for u in [0.0, 1] {
        for w in [0.0, 1] {
          let d = left.at(u, w).point.sub(oriented.at(u, w).point)
          if d.length() > delta.length() {
            delta = d
          }
        }
      }
      if delta.length() <= 1.0e-12 {
        let (a, b) = left.aligned(oriented)
        for i, row in a.net {
          for j, p in row {
            let d = p.point.sub(b.net[i][j].point)
            if d.length() > delta.length() {
              delta = d
            }
          }
        }
      }
      if delta.length() <= 1.0e-12 {
        continue
      }
      let axis = delta.unit()
      guard shared_chart(left, oriented, axis) is Some(field) &&
        injective_projection(left, axis) else {
        continue
      }
      let touches = []
      let curves = field.traces(touches~)
      return { curves, touches, boundary_points: [], }
    }
  }
  fail("Sheets need a shared regular projection and distinct supports")
}

///|
// Hull bounds for d²H/du² and |d²H/dudv| of a scalar B-spline.
// The quotient denominator of the signed gap is strictly positive.
// At a double zero, H therefore has the same contact type as the gap.
fn second_bounds(s : @nurbs.Surface, sign : Double) -> (Double, Double)? {
  let p = s.u.degree
  let q = s.v.degree
  let u = s.u.knots
  let w = s.v.knots
  let mut lower = 1.0e80
  let mut mixed = 0.0
  let mut lo = 1.0e80
  let mut hi = -lo
  let previous = Array::make(s.net[0].length(), 0.0)
  for i in 1..<s.net.length() {
    let factor = p.to_double() / (u[i + p] - u[i])
    let mut left = 0.0
    for j, pole in s.net[i] {
      let du = (pole.point.z - s.net[i - 1][j].point.z) * factor
      lo = lo.min(du)
      hi = hi.max(du)
      if i > 1 {
        let span = u[i + p - 1] - u[i]
        let step = du - previous[j]
        if span > 0 {
          lower = lower.min(sign * (p - 1).to_double() * step / span)
        } else if step.abs() > 1.0e-13 {
          // A derivative jump at a fully segmented knot requires
          // separate one-sided analysis.
          return None
        }
      }
      if j > 0 {
        mixed = mixed.max((du - left).abs() * q.to_double() / (w[j + q] - w[j]))
      }
      previous[j] = du
      left = du
    }
  }
  if lo > 1.0e-14 || hi < -1.0e-14 || lower <= 0 {
    None
  } else {
    Some((lower, mixed))
  }
}

///|
// Newton supplies a candidate. Strict definiteness over the entire
// cell is what allows us to retire it without losing another branch.
fn SectionField::isolated(
  g : SectionField,
  s : @nurbs.Surface,
  x : Double,
  y : Double,
  width : Double,
  rim : Bool,
) -> SheetTouch? raise {
  guard s.u.degree >= 2 && s.v.degree >= 2 && g.other is Spline(other) else {
    return None
  }
  let sign = if s.net[0][0].point.z +
    s.net[s.net.length() - 1][s.net[0].length() - 1].point.z >=
    0 {
    1.0
  } else {
    -1.0
  }
  guard second_bounds(s, sign) is Some((a, c)) &&
    second_bounds(s.transpose(), sign) is Some((b, _)) &&
    a * b - c * c > 1.0e-12 * (a + b) * (a + b) else {
    return None
  }
  let mut u = 0.5
  let mut t = 0.5
  for _ in 0..<16 {
    let f = s.at(u, t)
    let det = f.duu.z * f.dvv.z - f.duv.z * f.duv.z
    guard det > 0 else { return None }
    let du = (f.du.z * f.dvv.z - f.dv.z * f.duv.z) / det
    let dv = (f.dv.z * f.duu.z - f.du.z * f.duv.z) / det
    if du.abs() + dv.abs() < 1.0e-12 {
      let r = x + width * u
      let w = y + width * t
      guard rim ||
        (r > 1.0e-10 && r < 1 - 1.0e-10 && w > 1.0e-10 && w < 1 - 1.0e-10) else {
        return None
      }
      let p = g.net.at(r, w)
      let q = other.at(r, w)
      let residual = p.point.sub(q.point).length()
      guard residual <= 1.0e-12 else { return None }
      guard residual <= 1.0e-14 else {
        fail("Unresolved separation at a stationary point")
      }
      let normal = p.normal()
      guard normal.cross(q.normal()).length() <= 1.0e-10 else { return None }
      let direction = if normal.dot(g.axis) > 0 { sign } else { -sign }
      return Some({ point: p.point, normal: normal.scale(direction), })
    }
    u = (u - du).clamp(min=0, max=1)
    t = (t - dv).clamp(min=0, max=1)
  }
  None
}
