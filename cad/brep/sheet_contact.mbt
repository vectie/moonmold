///|
/// An isolated contact. The common normal points towards
/// the side occupied locally by the first sheet relative to the second.
#derive(ToJson)
pub struct SheetTouch {
  point : Vec
  normal : Vec
}

///|
/// Intersection branches and isolated point contacts. A branch
/// stops at a crossing so its continuation is unambiguous.
#derive(ToJson)
pub struct SheetIntersection {
  curves : Array[Curve]
  touches : Array[SheetTouch]
  // Isolated intersections on a trim with distinct support normals.
  boundary_points : Array[Vec]
}

///|
/// Find shared branch endpoints with four incident ends. The two
/// artificial vertices of an ordinary closed section have only two.
///
/// ```mbt check
/// test {
///   let f : (@brep.SheetIntersection) -> Array[@solid.Vec] = @brep.SheetIntersection::junctions
///   ignore(f)
/// }
/// ```
pub fn SheetIntersection::junctions(hit : SheetIntersection) -> Array[Vec] {
  let ends : Array[Vec] = []
  let degree = []
  for c in hit.curves {
    for p in [c.at(0), c.at(1)] {
      if ends.search_by(q => near(q, p)) is Some(i) {
        degree[i] += 1
      } else {
        ends.push(p)
        degree.push(1)
      }
    }
  }
  let result = []
  for i, p in ends {
    if degree[i] == 4 {
      result.push(p)
    }
  }
  result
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
  // A heavily refined offset can have thousands of rays on each
  // axis. Bound the dot product against the entire V box first.
  // A loose bound still gets the original pairwise test.
  let mut low = vs[0]
  let mut high = vs[0]
  for w in vs {
    low = v(low.x.min(w.x), low.y.min(w.y), low.z.min(w.z))
    high = v(high.x.max(w.x), high.y.max(w.y), high.z.max(w.z))
  }
  let margin = 1.0e-10 + 1.0e-14 * direction.length()
  for u in us {
    let n = direction.cross(u)
    let bound = (n.x * low.x).min(n.x * high.x) +
      (n.y * low.y).min(n.y * high.y) +
      (n.z * low.z).min(n.z * high.z)
    if bound > margin {
      continue
    }
    for w in vs {
      if !(u.cross(w).dot(direction) > 1.0e-10) {
        return false
      }
    }
  }
  true
}

///|
/// Intersect two tensor sheets. Resolve parameter swaps, reversal and
/// basis differences on a shared projection when one is available.
/// Matching projected rims also permit independent parameter speeds
/// for regular sections, including closed components between knots.
/// Curved rims need matching profiles over every knot interval.
/// With different footprints a verified height on one surface can
/// also be restricted to its own projected boundary. The other may fold.
/// For two open sheets a transverse cut can also change the local
/// tracing coordinate across patch pairs, including inside a closed loop.
/// An isolated interior contact can accompany the cut when relative
/// normal curvature has one strict sign on the local tangent plane.
/// Independent XY grids are restricted to their common rectangle.
/// A resolved saddle gives four branches ending at the same point.
/// Singular lines, coincident cells and uncertain contacts raise.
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
    let field = match shared_chart(a.net, b.net, v(0, 0, 1)) {
      Some(g) => g
      None => SectionField::new(a.net, Spline(b.net))
    }
    if field.separators() is Some(edges) {
      return { curves: edges, touches: [], boundary_points: [], }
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
  guard section_chart(left, right) is Some(field) else {
    if partial_section(left, right) is Some(result) {
      guard result.contacts.is_empty() else {
        fail("Use sheet division for contact arcs")
      }
      return {
        curves: result.cuts,
        touches: result.touches,
        boundary_points: [],
      }
    }
    guard periodic_axis(left) == 0 && periodic_axis(right) == 0 else {
      fail("Periodic sheets need a shared regular projection")
    }
    let touches = []
    return {
      curves: joint_sections(left, right, touches~).map(s => s.edge),
      touches,
      boundary_points: [],
    }
  }
  if field.separators() is Some(edges) {
    return { curves: edges, touches: [], boundary_points: [], }
  }
  let touches = []
  let curves = field.traces(touches~)
  { curves, touches, boundary_points: [], }
}

///|
// This inspection contract cannot encode a tangent seam. Keep that
// case for Sheet::divide, where it has a distinct classification.
fn SectionField::separators(field : SectionField) -> Array[Curve]? raise {
  guard field.singular_branches() is Some(paths) && paths.all(p => p.crossing) else {
    return None
  }
  Some(paths.map(p => p.edge))
}

///|
// Both open-face trimming and contact inspection need the same
// certified chart to classify a stationary four-way junction.
fn section_chart(
  left : @nurbs.Surface,
  right : @nurbs.Surface,
) -> SectionField? raise {
  let mut independent : SectionField? = None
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
      if independent is None {
        independent = independent_chart(left, oriented, delta)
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
      return Some(field)
    }
  }
  independent
}

///|
priv struct SecondBounds {
  low : Double
  high : Double
  mixed_low : Double
  mixed_high : Double
}

///|
// Hull bounds for d²H/du² and d²H/dudv of a scalar B-spline.
// The quotient denominator of the signed gap is strictly positive.
// At a double zero, H therefore has the same contact type as the gap.
fn second_bounds(s : @nurbs.Surface) -> SecondBounds? {
  let p = s.u.degree
  let q = s.v.degree
  let u = s.u.knots
  let w = s.v.knots
  let mut lower = if p == 1 { 0.0 } else { 1.0e80 }
  let mut upper = -lower
  let mut mixed_low = 1.0e80
  let mut mixed_high = -mixed_low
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
          let value = (p - 1).to_double() * step / span
          lower = lower.min(value)
          upper = upper.max(value)
        } else if step.abs() > 1.0e-13 {
          // A derivative jump at a fully segmented knot requires
          // separate one-sided analysis.
          return None
        }
      }
      if j > 0 {
        let mixed = (du - left) * q.to_double() / (w[j + q] - w[j])
        mixed_low = mixed_low.min(mixed)
        mixed_high = mixed_high.max(mixed)
      }
      previous[j] = du
      left = du
    }
  }
  if lo > 1.0e-14 || hi < -1.0e-14 || lower > upper {
    None
  } else {
    Some({ low: lower, high: upper, mixed_low, mixed_high, })
  }
}

///|
// Retire a cell only after proving strict definiteness of the Hessian
// or a definite higher-order gap along its flat direction. Both paths
// must agree with the original supports and normals.
fn SectionField::isolated(
  g : SectionField,
  s : @nurbs.Surface,
  x : Double,
  y : Double,
  width : Double,
  rim : Bool,
  flat_only~ : Bool = false,
) -> SheetTouch? raise {
  guard s.u.degree >= 2 && s.v.degree >= 2 else { return None }
  let sign = if s.net[0][0].point.z +
    s.net[s.net.length() - 1][s.net[0].length() - 1].point.z >=
    0 {
    1.0
  } else {
    -1.0
  }
  guard second_bounds(s) is Some(u_bound) &&
    second_bounds(s.transpose()) is Some(v_bound) else {
    return None
  }
  let a = if sign > 0 { u_bound.low } else { -u_bound.high }
  let b = if sign > 0 { v_bound.low } else { -v_bound.high }
  let c = u_bound.mixed_low.abs().max(u_bound.mixed_high.abs())
  let point = if flat_only {
    homogeneous_extremum(s, sign)
  } else if a > 0 && b > 0 && a * b - c * c > 1.0e-12 * (a + b) * (a + b) {
    stationary_uv(s)
  } else if b > 0 {
    flat_extremum(s, sign)
  } else if a > 0 {
    flat_extremum(s.transpose(), sign).map(p => v(p.y, p.x, 0))
  } else {
    homogeneous_extremum(s, sign)
  }
  guard point is Some(uv) else { return None }
  let r = x + width * uv.x
  let w = y + width * uv.y
  guard rim ||
    (r > 1.0e-10 && r < 1 - 1.0e-10 && w > 1.0e-10 && w < 1 - 1.0e-10) else {
    return None
  }
  let p = g.net.at(r, w)
  let (residual, other_normal, direction_axis) = match g.other {
    Spline(other) if g.common => {
      let q = other.at(r, w)
      (p.point.sub(q.point).length(), q.normal(), g.axis)
    }
    Plane(origin, n) => (p.point.sub(origin).dot(n).abs(), n, n)
    _ => return None
  }
  guard residual <= 1.0e-12 else { return None }
  guard residual <= 1.0e-14 else {
    fail("Unresolved separation at a stationary point")
  }
  let normal = p.normal()
  guard normal.cross(other_normal).length() <= 1.0e-10 else { return None }
  let direction = if normal.dot(direction_axis) > 0 { sign } else { -sign }
  Some({ point: p.point, normal: normal.scale(direction), })
}
