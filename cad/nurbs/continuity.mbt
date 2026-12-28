///|
/// Fixed parameter on a clamped sheet. The free parameter increases
/// along the boundary, independently of any trimming wire.
#derive(Eq, Hash, FromJson, ToJson)
pub(all) enum Side {
  U0
  U1
  V0
  V1
}

///|
fn Surface::reverse_u(s : Surface) -> Surface raise {
  surface(basis(s.u.degree, s.u.knots.rev().map(t => 1 - t)), s.v, s.net.rev())
}

///|
/// Put the selected edge at U0 (start) or U1 (end), optionally
/// reversing the along-seam parameter.
/// ```mbt check
/// test {
///   let f : (@nurbs.Surface, @nurbs.Side, Bool, Bool) -> @nurbs.Surface raise = @nurbs.Surface::oriented
///   ignore(f)
/// }
/// ```
pub fn Surface::oriented(
  s : Surface,
  edge : Side,
  start : Bool,
  flip : Bool,
) -> Surface raise {
  s.validate()
  let t = if edge is (V0 | V1) { s.transpose() } else { s }
  let q = if (edge is (U0 | V0)) == start { t } else { t.reverse_u() }
  if flip {
    q.transpose().reverse_u().transpose()
  } else {
    q
  }
}

///|
/// Impose G0, G1 or G2 by matching homogeneous endpoint derivatives
/// under a positive constant transverse parameter scale. Elevate when
/// needed to keep the opposite boundary fixed. Return the original axes.
///
/// ```mbt check
/// test {
///   let f : (
///     @nurbs.Surface,
///     @nurbs.Side,
///     @nurbs.Surface,
///     @nurbs.Side,
///     Bool,
///     Int32,
///     Double,
///   ) -> @nurbs.Surface raise = @nurbs.Surface::match_boundary
///   ignore(f)
/// }
/// ```
pub fn Surface::match_boundary(
  s : Surface,
  edge : Side,
  reference : Surface,
  other : Side,
  flip : Bool,
  order : Int32,
  ratio : Double,
) -> Surface raise {
  guard order >= 0 && order <= 2 && ratio > 0 && ratio.is_finite() else {
    fail("Choose G0, G1 or G2 and a positive tangent scale")
  }
  let prev = reference.oriented(other, false, flip)
  let mut t = s.oriented(edge, true, false)
  while t.u.degree < order || t.net.length() <= order + 1 {
    let cols = t.transpose().net.map(row => curve(t.u, row).elevate())
    t = surface(t.v, cols[0].basis, cols.map(c => c.poles)).transpose()
  }
  t.match_rows(prev, order, ratio).from_start(edge)
}

///|
/// Undo the transverse reorientation after a match or a blend.
/// ```mbt check
/// test {
///   let f : (@nurbs.Surface, @nurbs.Side) -> @nurbs.Surface raise = @nurbs.Surface::from_start
///   ignore(f)
/// }
/// ```
pub fn Surface::from_start(s : Surface, edge : Side) -> Surface raise {
  let q = if edge is (U1 | V1) { s.reverse_u() } else { s }
  if edge is (V0 | V1) {
    q.transpose()
  } else {
    q
  }
}

///|
/// One endpoint of a bridge. The side and reversal apply to the
/// neighbouring sheet. Scale relates its transverse derivative to
/// the bridge parameter, which runs from zero to one.
#derive(Eq, Hash, FromJson, ToJson)
pub(all) struct Join {
  side : Side
  reversed : Bool
  order : Int32
  scale : Double
}

///|
/// Construct the minimal-degree transverse Hermite bridge. The first
/// and last rows of constraints have disjoint support. A knot change
/// along the second boundary preserves the first endpoint derivatives.
/// ```mbt check
/// test {
///   let f : (@nurbs.Surface, @nurbs.Join, @nurbs.Surface, @nurbs.Join) -> @nurbs.Surface raise = @nurbs.Surface::bridge
///   ignore(f)
/// }
/// ```
pub fn Surface::bridge(
  left : Surface,
  start : Join,
  right : Surface,
  finish : Join,
) -> Surface raise {
  for j in [start, finish] {
    guard j.order >= 0 && j.order <= 2 && j.scale > 0 && j.scale.is_finite() else {
      fail("Choose G0, G1 or G2 and a positive tangent scale")
    }
  }
  let a = left.oriented(start.side, false, start.reversed)
  let b = right.oriented(finish.side, false, finish.reversed)
  let degree = 1 + start.order + finish.order
  let seed = surface(
    bezier(degree),
    a.v,
    Array::make(degree + 1, a.iso(1).poles),
  )
  seed
  .match_rows(a, start.order, start.scale)
  .reverse_u()
  .match_rows(b, finish.order, finish.scale)
  .reverse_u()
}

///|
/// Sampled maxima over both sets of boundary knot spans. Curvature
/// measures the largest absolute normal curvature change in any
/// direction in seam-aligned orthonormal frames, in inverse mm.
#derive(ToJson)
pub struct Continuity {
  gap_mm : Double
  angle_deg : Double
  curvature_per_mm : Double
}

///|
// Express the second fundamental form in transverse and tangential
// unit directions, removing the component of du parallel to dv.
fn Frame::bending(f : Frame, n : Vec) -> (Double, Double, Double) {
  let length = f.dv.length()
  let skew = f.du.dot(f.dv) / (length * length)
  let width = f.du.sub(f.dv.scale(skew)).length()
  let a = n.dot(f.duu)
  let b = n.dot(f.duv)
  let c = n.dot(f.dvv)
  (
    (a - 2 * skew * b + skew * skew * c) / (width * width),
    (b - skew * c) / (width * length),
    c / (length * length),
  )
}

///|
/// Compare actual derivatives on corresponding boundaries.
/// ```mbt check
/// test {
///   let f : (@nurbs.Surface, @nurbs.Side, @nurbs.Surface, @nurbs.Side, Bool) -> @nurbs.Continuity raise = @nurbs.Surface::continuity
///   ignore(f)
/// }
/// ```
pub fn Surface::continuity(
  s : Surface,
  edge : Side,
  reference : Surface,
  other : Side,
  flip : Bool,
) -> Continuity raise {
  let a = s.oriented(edge, true, false)
  let b = reference.oriented(other, false, flip)
  seam_error(a, [a.v.breaks(), b.v.breaks()], t => b.at(1, t))
}

///|
/// Compare a transition end to the original support along a directed
/// UV interval. Use the chain rule in both tangent directions.
///
/// ```mbt check
/// test {
///   let f : (@nurbs.Surface, Bool, @nurbs.Surface, @nurbs.Curve, @solid.Vec) -> @nurbs.Continuity raise = @nurbs.Surface::trim_continuity
///   ignore(f)
/// }
/// ```
pub fn Surface::trim_continuity(
  s : Surface,
  finish : Bool,
  parent : Surface,
  uv : Curve,
  outward : Vec,
) -> Continuity raise {
  let a = if finish { s.reverse_u() } else { s }
  seam_error(a, [a.v.breaks()], t => {
    let j = uv.at(t)
    // If the trim follows a crease, inspect its retained side.
    let f = parent.one_sided(j.point.x, j.point.y, outward.x > 0, outward.y > 0)
    fn first(x : Vec) {
      f.du.scale(x.x).add(f.dv.scale(x.y))
    }
    fn second(x : Vec, y : Vec) {
      f.duu
      .scale(x.x * y.x)
      .add(f.duv.scale(x.x * y.y + x.y * y.x))
      .add(f.dvv.scale(x.y * y.y))
    }
    {
      point: f.point,
      du: first(outward),
      dv: first(j.tangent),
      duu: second(outward, outward),
      duv: second(outward, j.tangent),
      dvv: second(j.tangent, j.tangent).add(first(j.acceleration)),
    }
  })
}

///|
fn seam_error(
  a : Surface,
  intervals : Array[Array[Double]],
  reference : (Double) -> Frame,
) -> Continuity raise {
  let mut gap = 0.0
  let mut angle = 0.0
  let mut curvature = 0.0
  for knots in intervals {
    for i in 1..<knots.length() {
      for j in 0..<=8 {
        let t = if j == 8 {
          knots[i]
        } else {
          knots[i - 1] + (knots[i] - knots[i - 1]) * j.to_double() / 8
        }
        let p = a.at(0, t)
        let q = reference(t)
        let x = p.normal()
        let y = q.normal()
        gap = gap.max(p.point.sub(q.point).length())
        angle = angle.max(@math.atan2(x.cross(y).length(), x.dot(y)))
        let (e, f, g) = p.bending(x)
        let (h, k, l) = q.bending(y)
        let mean = (e - h + g - l) / 2
        let half = (e - h - g + l) / 2
        curvature = curvature.max(
          mean.abs() + (half * half + (f - k) * (f - k)).sqrt(),
        )
      }
    }
  }
  {
    gap_mm: gap,
    angle_deg: angle * 180 / @math.PI,
    curvature_per_mm: curvature,
  }
}
