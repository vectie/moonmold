///|
// A transverse plane meets every ruling of a ruled V net at most
// once. The signed distances of the two homogeneous rails give the
// numerator and denominator of V(U) directly. Use the construction only
// when its entire image lies strictly inside the untrimmed planar tool.
fn SheetFace::ruling_section(
  f : SheetFace,
  tool : SheetFace,
  reverse : Bool,
) -> SheetSeam? raise {
  let s = f.support
  let t = tool.support
  guard s.net[0].length() == s.v.degree + 1 &&
    t.net.length() == 2 &&
    t.net[0].length() == 2 &&
    tool.loops is [{ name: "", .. }] else {
    return None
  }
  let o = t.net[0][0].point
  let x = t.net[1][0].point.sub(o)
  let y = t.net[0][1].point.sub(o)
  let normal = x.cross(y)
  guard normal.length() > EPS &&
    t.net.all(row => row.all(p => p.weight == t.net[0][0].weight)) &&
    t.net[1][1].point.sub(o.add(x).add(y)).length() < 1.0e-11 else {
    return None
  }
  let n = normal.unit()
  let numerators = []
  let denominators = []
  for row in s.net {
    let a = o.sub(row[0].point).dot(n) * row[0].weight
    let end = row[s.v.degree]
    for j in 1..<s.v.degree {
      let u = j.to_double() / s.v.degree.to_double()
      let l = row[0].weight * (1 - u)
      let r = end.weight * u
      let p = row[0].point.scale(l).add(end.point.scale(r)).scale(1 / (l + r))
      guard row[j].point.sub(p).length() < 1.0e-11 &&
        (row[j].weight - l - r).abs() < 1.0e-12 * row[j].weight else {
        return None
      }
    }
    let b = end.point.sub(o).dot(n) * end.weight
    guard a * b > 0 && (a + b).abs() > EPS else { return None }
    numerators.push(a)
    denominators.push(a + b)
  }
  let sign = if denominators[0] > 0 { 1.0 } else { -1.0 }
  guard denominators.all(d => d * sign > 0) else { return None }
  let vcurve = @nurbs.curve(
    s.u,
    numerators.mapi((i, a) => {
      point: v(0, a / denominators[i], 0),
      weight: sign * denominators[i],
    }),
  )
  // Multiplying the denominator by the linear U coordinate raises the
  // degree once. Elevate the remaining homogeneous coordinates in step.
  let d = s.u.degree + 1
  let knots = Array::make(d + 1, 0.0)
  let controls : Array[@nurbs.Pole] = []
  for (a, b, row) in vcurve.spans(0, 1) {
    for i in 0..<=d {
      if i == 0 && !controls.is_empty() {
        continue
      }
      let q = i.to_double() / d.to_double()
      let l = row[(i - 1).max(0)]
      let r = row[i.min(d - 1)]
      let left = q * l.weight
      let right = (1.0 - q) * r.weight
      let weight = left + right
      controls.push({
        weight,
        point: v(
          (b * left + a * right) / weight,
          (l.point.y * left + r.point.y * right) / weight,
          0,
        ),
      })
    }
    knots.append(Array::make(d, b))
  }
  knots.push(1)
  let uv = @nurbs.curve(@nurbs.basis(d, knots), controls)
  // A previous division can leave a nonrectangular active domain.
  // Use the whole section only when no physical rim cuts it. A curve
  // meeting an active edge in its interior needs the clipping path.
  if !(f.loops is [{ name: "", .. }]) {
    let candidate = Curve::Rational(uv, 0, 1)
    for loop_ in f.loops {
      let boundary = loop_.edges.map(c => Side::{
        curve: Rational(c, 0, 1),
        sources: [],
      })
      guard inside(boundary, candidate.at(0.5)) == loop_.outer else {
        return None
      }
      for i, side in boundary {
        // U itself is the curve parameter. A meridian on the edge
        // of this tile can only meet the first or last point.
        let poles = loop_.edges[i].poles
        if poles.all(p => p.point.x == 0) || poles.all(p => p.point.x == 1) {
          continue
        }
        let mut cut = false
        crossings(candidate, side.curve, _ => cut = true)
        if cut {
          return None
        }
      }
    }
  }
  let delta = s.net[0][s.v.degree].point.sub(s.net[0][0].point)
  let space = if s.net.all(row => {
      row[0].weight == row[s.v.degree].weight &&
      row[s.v.degree].point.sub(row[0].point).sub(delta).length() < 1.0e-11
    }) {
    @nurbs.curve(
      s.u,
      s.net.mapi((i, row) => {
        ..row[0],
        point: row[0].point.add(delta.scale(numerators[i] / denominators[i])),
      }),
    )
  } else {
    lift_trim(s, uv)
  }
  let flat = space.poles.map(p => {
    let q = p.point.sub(o)
    let k = normal.dot(normal)
    {
      ..p,
      point: v(q.cross(y).dot(normal) / k, x.cross(q).dot(normal) / k, 0),
    }
  })
  guard flat.all(p => {
    p.point.x > EPS &&
    p.point.x < 1 - EPS &&
    p.point.y > EPS &&
    p.point.y < 1 - EPS
  }) else {
    return None
  }
  let planar = @nurbs.curve(space.basis, flat)
  let p = uv.at(0.5).point
  let dir = s.at(p.x, p.y).normal().cross(n)
  let flip = (dir.dot(space.at(0.5).tangent) < 0) != reverse
  let a = if flip { reversed_uv(uv) } else { uv }
  let b = if flip { reversed_uv(planar) } else { planar }
  let edge = Curve::Rational(
    if flip {
      reversed_uv(space)
    } else {
      space
    },
    0,
    1,
  )
  Some(
    if reverse {
      { edge, first: b, second: a, }
    } else {
      { edge, first: a, second: b, }
    },
  )
}
