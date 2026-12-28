///|
// The height of a regular Bernstein lattice is polynomial in X,Y.
// Geometric sequences of weights change only the parameter speeds.
fn polynomial_roof(s : @nurbs.Surface) -> Bool {
  let m = s.u.degree
  let n = s.v.degree
  guard s.net.length() == m + 1 && s.net[0].length() == n + 1 else {
    return false
  }
  let base = s.net[0][0]
  let last = s.net[m][n].point
  let dx = (last.x - base.point.x) / m.to_double()
  let dy = (last.y - base.point.y) / n.to_double()
  guard dx > EPS && dy > EPS else { return false }
  let u = s.net[1][0].weight / base.weight
  let t = s.net[0][1].weight / base.weight
  let mut row_weight = base.weight
  for i, row in s.net {
    let mut w = row_weight
    for j, p in row {
      if (p.point.x - base.point.x - i.to_double() * dx).abs() > 1.0e-12 ||
        (p.point.y - base.point.y - j.to_double() * dy).abs() > 1.0e-12 ||
        (p.weight - w).abs() > 1.0e-13 * p.weight {
        return false
      }
      w *= t
    }
    row_weight *= u
  }
  true
}

///|
// Homogeneous de Casteljau substitution along a line or circular span.
// Multiply each coordinate by W so no division is needed for isolation.
fn Path::roof(p : Path, s : @nurbs.Surface, base : Double) -> Poly {
  let a = s.net[0][0].point
  let b = s.net[s.u.degree][s.v.degree].point
  fn blend(row : Array[Poly], t : Poly) -> Poly {
    let u = p.weight.plus(t.scale(-1))
    for i in 1..<row.length() {
      for j in 0..<(row.length() - i) {
        row[j] = row[j].times(u).plus(row[j + 1].times(t))
      }
    }
    row[0]
  }
  let x = p.relative(a, v(1, 0, 0)).scale(1 / (b.x - a.x))
  let y = p.relative(a, v(0, 1, 0)).scale(1 / (b.y - a.y))
  blend(s.net.map(row => blend(row.map(q => Poly([q.point.z - base])), y)), x)
}

///|
// Intersect the two authored roofs on the original wall. Piercing
// a fitted cubic instead can turn a double root into two false cuts.
fn Body::rim_events(
  b : Body,
  edge : Edge,
  target : Surface,
) -> Array[Vec]? raise {
  guard edge.faces is [i, j] else { return None }
  let (s, wall) = match (b.faces[i].surface, b.faces[j].surface) {
    (Spline(a), Spline(d)) => return wall_stations(a, d, target, edge.curve)
    (Spline(a), w) | (w, Spline(a)) => (a, w)
    _ => return None
  }
  guard target is Spline(other) else { return None }
  guard polynomial_roof(s) && polynomial_roof(other) else {
    return wall_stations(s, other, wall, edge.curve)
  }
  let paths = []
  match wall {
    Cylinder(f, r) if f.z.cross(v(0, 0, 1)).length() < 1.0e-12 => {
      let mut x = v(r, 0, 0)
      for _ in 0..<4 {
        let y = v(-x.y, x.x, 0)
        paths.push(Path::{
          coeff: [f.origin.add(x), y.scale(2), f.origin.sub(x)],
          weight: Poly([1, 0, 1]),
        })
        x = y
      }
    }
    Plane(o, n) if n.z.abs() < 1.0e-12 => {
      // Both ends of the fitted trace can be slightly outside a
      // tangent wall. Project onto the authored plane first.
      fn on_wall(p : Vec) {
        p.sub(n.scale(p.sub(o).dot(n)))
      }
      let a = on_wall(edge.curve.at(0))
      paths.push({
        coeff: [a, on_wall(edge.curve.at(1)).sub(a)],
        weight: Poly([1]),
      })
    }
    _ => return wall_stations(s, other, wall, edge.curve)
  }
  let result = []
  let k = s.u.degree + s.v.degree
  let l = other.u.degree + other.v.degree
  for path in paths {
    let base = s.net[0][0].point.z
    let mut a = path.roof(s, base)
    let mut d = path.roof(other, base)
    for _ in k..<l {
      a = a.times(path.weight)
    }
    for _ in l..<k {
      d = d.times(path.weight)
    }
    let delta = a.plus(d.scale(-1))
    guard delta.0.any(z => z.abs() > 1.0e-12) else {
      fail("Coincident spline trims")
    }
    for t in delta.roots() {
      let w = path.weight.value(t)
      let mut h = a.value(t)
      for _ in 0..<k.max(l) {
        h /= w
      }
      let p = v(
        path.dot(v(1, 0, 0)).value(t) / w,
        path.dot(v(0, 1, 0)).value(t) / w,
        base + h,
      )
      if edge.curve.parameter(p) is Some(_) && Surface::Spline(other).on(p) {
        result.push(p)
      }
    }
  }
  Some(result)
}
