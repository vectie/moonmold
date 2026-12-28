///|
// A station of the rolling ball lies on both signed offsets. Their
// tangent planes have the original normals until an offset folds.
priv struct RollSide {
  net : @nurbs.Surface
  sign : Double
}

///|
priv struct RollContact {
  point : Vec
  normal : Vec
  center : Vec
  du : Vec
  dv : Vec
}

///|
fn RollSide::contact(s : RollSide, uv : Vec, r : Double) -> RollContact raise {
  guard uv.x >= 0 && uv.x <= 1 && uv.y >= 0 && uv.y <= 1 else {
    fail("Round leaves its supporting patch")
  }
  let f = s.net.at(uv.x, uv.y)
  let cross = f.du.cross(f.dv)
  let n = f.normal().scale(s.sign)
  fn offset(t : Vec, derivative : Vec) -> Vec {
    t.sub(
      derivative
      .sub(n.scale(n.dot(derivative)))
      .scale(s.sign * r / cross.length()),
    )
  }
  let du = offset(f.du, f.duu.cross(f.dv).add(f.du.cross(f.duv)))
  let dv = offset(f.dv, f.duv.cross(f.dv).add(f.du.cross(f.dvv)))
  guard du.cross(dv).dot(cross) > 0 && du.dot(f.du) > 0 else {
    fail("Round crosses a focal point")
  }
  { point: f.point, normal: n, center: f.point.sub(n.scale(r)), du, dv, }
}

///|
fn RollContact::step(f : RollContact, p : Vec) -> Vec {
  let d = p.sub(f.center)
  let n = f.du.cross(f.dv)
  v(d.cross(f.dv).dot(n), f.du.cross(d).dot(n), 0).scale(1 / n.dot(n))
}

///|
priv struct BallSection {
  poles : Array[@nurbs.Pole]
  sphere : (Vec, Double)?
}

///|
// The cutting plane fixes progression along the offset intersection.
// Solve both support parameters simultaneously. No mesh is consulted.
fn ball_section(
  a : RollSide,
  b : RollSide,
  seed : Vec,
  plane : Vec,
  origin : Vec,
  r : Double,
  motion? : (Double, Vec, Vec),
) -> BallSection raise {
  let mut u = trim_coordinates(a.net, seed)
  let mut v0 = trim_coordinates(b.net, seed)
  let mut center = seed
  for _ in 0..<16 {
    let x = a.contact(u, r)
    let y = b.contact(v0, r)
    let tangent = x.normal.cross(y.normal)
    let det = tangent.dot(plane)
    guard det * (if r > 0 { 1.0 } else { -1.0 }) > 1.0e-6 else {
      fail("Singular rolling intersection")
    }
    let dx = x.center.sub(center)
    let dy = y.center.sub(center)
    let dz = origin.sub(center).dot(plane)
    if dx.length() < 2.0e-12 && dy.length() < 2.0e-12 && dz.abs() < 2.0e-12 {
      if motion is Some(rates) {
        return {
          poles: canal_arc(center, x, y, plane, origin, r, rates),
          sphere: Some((center, r)),
        }
      }
      // Rational quadratic in the normal plane through the centre.
      let w = ((1.0 + x.normal.dot(y.normal)) * 0.5).sqrt()
      guard w > 1.0e-5 else { fail("Opposed contact normals") }
      return {
        sphere: None,
        poles: [
          { point: x.point, weight: 1, },
          {
            point: center.add(x.normal.add(y.normal).scale(r / (2 * w * w))),
            weight: w,
          },
          { point: y.point, weight: 1, },
        ],
      }
    }
    center = center.add(
      y.normal
      .cross(plane)
      .scale(x.normal.dot(dx))
      .add(plane.cross(x.normal).scale(y.normal.dot(dy)))
      .add(tangent.scale(dz))
      .scale(1 / det),
    )
    u = u.add(x.step(center))
    v0 = v0.add(y.step(center))
  }
  fail("Rolling intersection did not converge")
}

///|
// Fit all three rows at common knots in homogeneous coordinates.
// The intermediate pole weight controls the angle of the circular arc.
fn roll_controls(
  samples : Array[Array[@nurbs.Pole]],
) -> Array[Array[@nurbs.Pole]]? {
  let net : Array[Array[@nurbs.Pole]] = samples.map(_ => [])
  for j in 0..<3 {
    let weights = bernstein_controls(samples.map(row => v(row[j].weight, 0, 0)))
    let xyz = bernstein_controls(
      samples.map(row => row[j].point.scale(row[j].weight)),
    )
    for i, p in xyz {
      let weight = weights[i].x
      guard weight > 0 else { return None }
      net[i].push({ point: p.scale(1 / weight), weight, })
    }
  }
  Some(net)
}

///|
// A positive-weight Bezier advances strictly in angle if every ordered
// pair of projected poles spans a positive sector below a half-turn.
// In the numerator of the angular derivative each pair contributes its
// signed area times a positive Bernstein factor. Subdivide inconclusive
// hulls before using a radial plane as a one-to-one station.
fn rolling_sweep(c : Curve, origin : Vec, axis : Vec) -> Double raise {
  fn sector(ps : Array[@nurbs.Pole], depth : Int32) -> Double raise {
    let rays = ps.map(p => p.point.sub(origin).cross(axis))
    for j, b in rays {
      for i in 0..<j {
        let a = rays[i]
        if a.cross(b).dot(axis) <= 0 || a.dot(b) <= 0 {
          guard depth > 0 else { fail("Round needs a single radial crossing") }
          let part = @nurbs.curve(@nurbs.bezier(ps.length() - 1), ps)
          let (u, v0) = part.split(0.5)
          return sector(u.poles, depth - 1) + sector(v0.poles, depth - 1)
        }
      }
    }
    let a = rays[0]
    let b = rays[rays.length() - 1]
    @math.atan2(a.cross(b).dot(axis), a.dot(b))
  }
  let mut angle = 0.0
  for (_, _, ps) in planar_edge(c).spans(0, 1) {
    angle += sector(ps, 10)
  }
  angle
}

///|
// Drive a closed intersection by monotonically advancing radial planes.
// The supplied edge is only a seed. Each contact is on the original
// surfaces even when the sharp edge is an approximated cubic trace.
fn roll_strip(
  a : RollSide,
  b : RollSide,
  guide : Curve,
  origin : Vec,
  axis : Vec,
  r : Double,
  sweep : Double,
  law : RollLaw?,
) -> @nurbs.Surface raise {
  let x = guide.at(0).sub(origin).cross(axis).unit()
  let y = axis.cross(x)
  guard sweep < 2 * @math.PI else { fail("Repeated rolling interval") }
  let period = 2.0 * @math.PI
  let phase = match law {
    Some(profile) => {
      let delta = profile.anchor.sub(origin)
      guard delta.cross(axis).length() > EPS else { fail("Lost radius anchor") }
      @math.atan2(delta.dot(x), delta.dot(y)) / period
    }
    None => 0.0
  }
  let cuts = [0.0, 1]
  if law is Some(profile) {
    for row in profile.rows {
      let turn = row.0 - phase
      let t = (turn - turn.floor()) * period / sweep
      if t > 1.0e-12 && t < 1 - 1.0e-12 {
        cuts.push(t)
      }
    }
  }
  fn station(t : Double) -> BallSection raise {
    let angle = t * sweep
    let plane = x.scale(-@math.cos(angle)).sub(y.scale(@math.sin(angle)))
    let mut lo = 0.0
    let mut hi = 1.0
    for _ in 0..<44 {
      let m = (lo + hi) / 2
      let q = guide.at(m).sub(origin)
      let phi = @math.atan2(q.dot(x), q.dot(y))
      let phi = if phi < 0 { -phi } else { 2 * @math.PI - phi }
      if phi < angle {
        lo = m
      } else {
        hi = m
      }
    }
    let seed = guide.at(if t == 0 || t == 1 { t } else { (lo + hi) / 2 })
    if law is Some(profile) {
      let turn = phase + angle / period
      let (size, slope) = profile.at(turn - turn.floor(), r)
      let rate = x.scale(@math.sin(angle)).sub(y.scale(@math.cos(angle)))
      return ball_section(
        a,
        b,
        seed,
        plane,
        origin,
        size,
        motion=(slope / period, rate, v(0, 0, 0)),
      )
    }
    ball_section(a, b, seed, plane, origin, r)
  }
  fit_rolling_band(station, cuts)
}

///|
// The two drivers share an adaptive, positive-weight rational fit.
// Each interval is bounded by a pair of station planes.
fn fit_rolling_band(
  station : (Double) -> BallSection raise,
  cuts : Array[Double],
) -> @nurbs.Surface raise {
  let degree = 8
  let basis = @nurbs.bezier(degree)
  let arc = @nurbs.bezier(2)
  let net = []
  let knots = Array::make(degree + 1, 0.0)
  fn fit(lo : Double, hi : Double) -> Array[Array[@nurbs.Pole]]? raise {
    let dt = (hi - lo) / degree.to_double()
    let samples = Array::makei(degree + 1, i => station(lo + dt * i.to_double()))
    // A positive arc at every station need not give a positive
    // interpolating net across a wide bend. Retry on shorter spans.
    guard roll_controls(samples.map(s => s.poles)) is Some(controls) else {
      return None
    }
    let span = @nurbs.surface(basis, arc, controls)
    for i in 0..<degree {
      let t = (i.to_double() + 0.5) / degree.to_double()
      let reference = station(lo + t * (hi - lo))
      let section = span.iso(t)
      for j, p in reference.poles {
        if section.poles[j].point.sub(p.point).length() > 1.0e-10 ||
          (section.poles[j].weight - p.weight).abs() > 1.0e-10 {
          return None
        }
      }
      // An accurate position fit alone can still turn inside out
      // when a rapid change in radius folds the canal.
      if reference.sphere is Some((center, r)) {
        for w in [0.0, 0.25, 0.5, 0.75, 1] {
          let f = span.at(t, w)
          if f.normal().add(f.point.sub(center).scale(1 / r)).length() > 1.0e-6 {
            return None
          }
        }
      }
    }
    Some(controls)
  }
  fn build(lo : Double, hi : Double, depth : Int32) -> Unit raise {
    guard fit(lo, hi) is Some(controls) else {
      guard depth > 0 else { fail("Unresolved rolling fit") }
      let m = (lo + hi) / 2
      build(lo, m, depth - 1)
      build(m, hi, depth - 1)
      return
    }
    for i, row in controls {
      if i > 0 || lo == 0 {
        net.push(row)
      }
    }
    knots.append(Array::make(degree, hi / cuts[cuts.length() - 1]))
  }
  cuts.sort()
  let mut start = 0.0
  for end in cuts {
    if end > start + 1.0e-13 {
      build(start, end, 8)
      start = end
    }
  }
  knots.push(1)
  @nurbs.surface(@nurbs.basis(degree, knots), arc, net)
}

///|
fn Body::rolling_rim(
  body : Body,
  indices : Array[Int32],
  tag : String,
  radius : Double,
  law? : RollLaw,
) -> Body raise {
  let first = body.edges[indices[0]].faces
  let i = first[0]
  let j = first[1]
  let patches = body.patches()
  let left = patches[i]
  let right = patches[j]
  guard left.surface is Spline(s) && right.surface is Spline(t) else {
    fail("Select the intersection of two spline faces")
  }
  let a = RollSide::{ net: s, sign: if left.positive { 1 } else { -1 }, }
  let b = RollSide::{ net: t, sign: if right.positive { 1 } else { -1 }, }
  guard body.rim_pair(indices[0]) is Some((l, m)) else {
    return body.open_round(indices, tag, radius, a, b, law)
  }
  guard indices.all(k => body.faces[i].loops[l].any(u => u.edge == k)) else {
    fail("Round requires a complete intersection loop")
  }
  let guides = left.loops[l]
  let mut origin = v(0, 0, 0)
  let mut axis = v(0, 0, 0)
  for c in guides {
    for k in 0..<32 {
      origin = origin.add(c.at(k.to_double() / 32))
    }
  }
  origin = origin.scale(1 / (32 * guides.length().to_double()))
  for c in guides {
    for k in 0..<32 {
      axis = axis.add(
        c
        .at(k.to_double() / 32)
        .sub(origin)
        .cross(c.at((k + 1).to_double() / 32).sub(origin)),
      )
    }
  }
  guard axis.length() > EPS else { fail("No regular rolling axis") }
  axis = axis.unit()
  let p = guides[0].at(0.5)
  let r = if left
    .outward(p)
    .cross(right.outward(p))
    .dot(guides[0].derivative(0.5)) >
    0 {
    radius
  } else {
    -radius
  }
  let outer = []
  let mut turn = 0.0
  let inner = []
  for k, c in guides {
    let sweep = rolling_sweep(c, origin, axis)
    turn += sweep
    let strip = roll_strip(a, b, c, origin, axis, r, sweep, law)
    let edges = spline_wire(strip)
    for h in 0..<=8 {
      let u = h.to_double() / 8
      for (face, w) in [(left, 0.0), (right, 1.0)] {
        let f = strip.at(u, w)
        guard f.normal().dot(face.outward(f.point)) < -0.9999999999 &&
          face.domain().contains(f.point) else {
          fail("Invalid rolling contact")
        }
      }
    }
    outer.push(edges[0])
    inner.push(edges[2])
    patches.push({
      surface: Spline(strip),
      positive: false,
      loops: [edges.rev().map(e => e.reverse())],
      sources: [tag + "/round/" + k.to_string()],
    })
  }
  guard (turn - 2 * @math.PI).abs() < EPS else { fail("Repeated rolling path") }
  left.loops[l] = outer
  right.loops[m] = inner.rev()
  stitch(patches)
}

///|
// A complete closed intersection is one boundary on each face. A
// transverse cut can leave the same two producers on an open chain.
fn Body::rim_pair(body : Body, k : Int32) -> (Int32, Int32)? {
  let faces = body.edges[k].faces
  let a = body.faces[faces[0]]
  let b = body.faces[faces[1]]
  guard a.surface is Spline(_) &&
    b.surface is Spline(_) &&
    a.loops.search_by(w => w.any(u => u.edge == k)) is Some(l) else {
    return None
  }
  let wire = a.loops[l]
  guard b.loops.search_by(w => {
      w.length() == wire.length() && w.all(u => wire.any(s => s.edge == u.edge))
    })
    is Some(m) else {
    return None
  }
  Some((l, m))
}

///|
/// Find a directed station on a revised closed rolling path. This
/// operation follows the entire wire. Ordinary point picks still require
/// membership at their original location.
pub fn Body::rolling_station(
  body : Body,
  key : Reference,
) -> (Int32, Vec) raise {
  guard key.kind is Edge &&
    key.stable() &&
    !key.occurrence.is_empty() &&
    key.witness is Some(w) &&
    w.restricted &&
    w.role is Tangent &&
    (w.direction.length() - 1).abs() <= EPS else {
    fail("Select a witnessed spatial intersection")
  }
  let names = body.catalog(key.occurrence)
  let family = names.family(key)
  guard family.get(0) is Some(first) && body.rim_pair(first) is Some((l, _)) else {
    fail("Review the interrupted rolling path")
  }
  let loop_ = body.faces[body.edges[first].faces[0]].loops[l]
  guard family.length() == loop_.length() &&
    family.all(k => names.edges[k] == key.plain() && loop_.any(u => u.edge == k)) else {
    fail("Select a unique rolling path")
  }
  let mut result = None
  for k in family {
    let curve = body.edges[k].curve
    for t in curve.pierce(Plane(w.point, w.direction)) {
      let q = curve.at(t)
      let tangent = body.orientation(key, k, q)
      if tangent.dot(w.direction) <= 0 {
        continue
      }
      guard !near(q, curve.at(0)) && !near(q, curve.at(1)) else {
        fail("Pick falls on a rolling interval boundary")
      }
      if result is Some((old, p)) {
        guard old == k && near(p, q) else { fail("Ambiguous rolling interval") }
      }
      result = Some((k, q))
    }
  }
  guard result is Some(station) else { fail("Lost rolling interval") }
  station
}

///|
/// Each entry selects a complete sharp intersection between two
/// named spline faces. The witness is saved in the construction.
pub fn Body::rolling_loops(
  body : Body,
  occurrence : String,
) -> Array[(Reference, Array[Curve])] {
  let result = []
  for k, e in body.edges {
    guard e.curve is (Trace(_) | Rational(_, _, _) | Bezier(_, _, _, _)) &&
      body.rim_pair(k) is Some((l, _)) else {
      continue
    }
    let i = e.faces[0]
    let j = e.faces[1]
    if body.faces[i].loops[l][0].edge != k {
      continue
    }
    let q = e.curve.at(0.5)
    if body
      .patch(body.faces[i])
      .outward(q)
      .cross(body.patch(body.faces[j]).outward(q))
      .length() <=
      1.0e-5 {
      continue
    }
    let key = body.bind(occurrence, Edge, k) catch { _ => continue }
    result.push((key, body.faces[i].loops[l].map(u => body.trim(u))))
  }
  result
}
