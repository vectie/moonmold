///|
// Unit-density moments in millimetres. Inertia is about the centroid,
// expressed in world axes (xx, yy, zz, xy, xz, yz).
#derive(ToJson)
pub struct Properties {
  volume_mm3 : Double
  area_mm2 : Double
  centroid_mm : Vec
  inertia_mm5 : Array[Double]
}

///|
// Gauss-Legendre nodes mapped to [0,1]. Four radial samples integrate the
// polynomial moments of a ruled surface. Split angular intervals to keep
// the trigonometric factors well resolved.
let gl4 : Array[(Double, Double)] = [
  (0.06943184420297371, 0.17392742256872693),
  (0.33000947820757187, 0.32607257743127307),
  (0.6699905217924281, 0.32607257743127307),
  (0.9305681557970262, 0.17392742256872693),
]

///|
let gl8 : Array[(Double, Double)] = [
  (0.0198550717512319, 0.0506142681451881),
  (0.101666761293187, 0.1111905172266872),
  (0.2372337950418355, 0.1568533229389437),
  (0.4082826787521751, 0.181341891689181),
  (0.5917173212478249, 0.181341891689181),
  (0.7627662049581645, 0.1568533229389437),
  (0.898333238706813, 0.1111905172266872),
  (0.9801449282487681, 0.0506142681451881),
]

///|
priv struct Integral {
  origin : Vec
  moments : Array[Double]
}

///|
fn Integral::add(
  acc : Integral,
  p : Vec,
  normal : Vec,
  weight : Double,
) -> Unit {
  let d = p.sub(acc.origin)
  let flux = weight * d.dot(normal)
  let a = acc.moments
  a[0] += flux / 3
  a[1] += flux * d.x / 4
  a[2] += flux * d.y / 4
  a[3] += flux * d.z / 4
  a[4] += flux * d.x * d.x / 5
  a[5] += flux * d.y * d.y / 5
  a[6] += flux * d.z * d.z / 5
  a[7] += flux * d.x * d.y / 5
  a[8] += flux * d.x * d.z / 5
  a[9] += flux * d.y * d.z / 5
}

///|
// Integrate an oriented wire by extending each trim to a common reference
// on its support. Internal radial contributions cancel, including across
// holes. The signs of the loops, not triangle orientation, carry the flux.
fn Integral::strip(
  acc : Integral,
  s : Surface,
  p : Vec,
  d : Vec,
  w : Double,
) -> Double {
  let (q, derivative, normal) = match s {
    Plane(o, n) => (o, v(0, 0, 0), n)
    Extrusion(c, axis) => {
      let q = p.sub(axis.scale(axis.dot(p.sub(c.at(0)))))
      let dp = d.sub(axis.scale(axis.dot(d)))
      if dp.length() < 1.0e-14 {
        return 0.0
      }
      (q, dp, s.normal(p))
    }
    Cylinder(f, r) | Cone(f, r, _) => {
      let m = match s {
        Cone(_, _, a) => a
        _ => 0.0
      }
      let height = f.z.dot(p.sub(f.origin))
      let radial = p.sub(f.origin).sub(f.z.scale(height))
      let len = radial.length()
      if len < EPS {
        return 0.0
      }
      let u = radial.scale(1 / len)
      let dp = d
        .sub(f.z.scale(d.dot(f.z)))
        .sub(u.scale(d.dot(u)))
        .scale(r / len)
      (f.origin.add(u.scale(r)), dp, u.sub(f.z.scale(m)).unit())
    }
    Sphere(_, _) | Torus(_, _, _) | Spline(_) => return 0.0
  }
  let step = q.sub(p)
  let mut area = 0.0
  for node in gl4 {
    let tangent = d.scale(1 - node.0).add(derivative.scale(node.0))
    let n = tangent.cross(step)
    acc.add(p.add(step.scale(node.0)), n, w * node.1)
    area += n.dot(normal) * w * node.1
  }
  area
}

///|
// Closed form for an oriented planar triangle and its signed tetrahedron
// relative to the integration origin. This preserves integral stock volumes.
fn Integral::triangle(
  acc : Integral,
  p : Vec,
  q : Vec,
  r : Vec,
  n : Vec,
) -> Double {
  let a = p.sub(acc.origin)
  let b = q.sub(acc.origin)
  let c = r.sub(acc.origin)
  let cross = q.sub(p).cross(r.sub(p))
  let vol = a.dot(cross) / 6
  let m = acc.moments
  let sum = a.add(b).add(c)
  m[0] += vol
  m[1] += vol * sum.x / 4
  m[2] += vol * sum.y / 4
  m[3] += vol * sum.z / 4
  for x in [a, b, c, sum] {
    m[4] += vol * x.x * x.x / 20
    m[5] += vol * x.y * x.y / 20
    m[6] += vol * x.z * x.z / 20
    m[7] += vol * x.x * x.y / 20
    m[8] += vol * x.x * x.z / 20
    m[9] += vol * x.y * x.z / 20
  }
  n.dot(cross) / 2
}

///|
// A rational rim can traverse the same planar wall at very different
// parameter speeds. One fixed Gauss rule per knot span can give the
// right volume but different first and second moments after a reweight.
fn Integral::rational_strip(
  acc : Integral,
  surface : Surface,
  edge : Curve,
  start : Double,
  width : Double,
) -> Double raise {
  fn sample(a : Double, w : Double) -> Array[Double] {
    let cell : Integral = { origin: acc.origin, moments: Array::make(11, 0.0), }
    for (x, k) in gl8 {
      let t = a + x * w
      cell.moments[10] += cell.strip(
        surface,
        edge.at(t),
        edge.derivative(t),
        k * w,
      )
    }
    cell.moments
  }
  fn refine(
    a : Double,
    w : Double,
    whole : Array[Double],
    depth : Int32,
  ) -> Double raise {
    let half = w / 2
    let left = sample(a, half)
    let right = sample(a + half, half)
    for i, y in whole {
      if (left[i] + right[i] - y).abs() > 1.0e-9 * (1 + y.abs()) {
        guard depth < 12 else { fail("Unresolved rational edge integration") }
        return refine(a, half, left, depth + 1) +
          refine(a + half, half, right, depth + 1)
      }
    }
    for i in 0..<10 {
      acc.moments[i] += left[i] + right[i]
    }
    left[10] + right[10]
  }
  refine(start, width, sample(start, width), 0)
}

///|
fn Body::integrate(
  body : Body,
  indices : Array[Int32],
  origin : Vec,
) -> (Double, Array[Double]) raise {
  let acc : Integral = { origin, moments: Array::make(10, 0.0), }
  let mut area = 0.0
  for i in indices {
    let face = body.faces[i]
    if face.surface is Spline(net) {
      area += acc.spline(net, body.patch(face))
      continue
    }
    if face.surface is (Sphere(_, _) | Torus(_, _, _)) {
      area += if body.structured(face) {
        acc.revolved(body, face)
      } else {
        acc.angular(body.patch(face).domain())
      }
      continue
    }
    let mut a = 0.0
    for wire in face.loops {
      for u in wire {
        let c = body.trim(u)
        if face.surface is Plane(p, n) && c is Line(q, r) {
          a += acc.triangle(p, q, r, n)
          continue
        }
        let count = match c {
          Line(_, _) => 1
          Arc(_, _, _, angle) => (angle.abs() * 2).ceil().to_int().max(1)
          Bezier(_, _, _, _) => 12
          Trace(poles) => poles.length() / 3
          Rational(_, _, _) => 1
        }
        let stops = c.partitions(count)
        for j in 1..<stops.length() {
          let width = stops[j] - stops[j - 1]
          if c is Rational(_, _, _) {
            a += acc.rational_strip(face.surface, c, stops[j - 1], width)
            continue
          }
          for node in gl8 {
            let t = stops[j - 1] + width * node.0
            a += acc.strip(
              face.surface,
              c.at(t),
              c.derivative(t),
              node.1 * width,
            )
          }
        }
      }
    }
    let signed = if face.positive { a } else { -a }
    guard signed > 1.0e-14 else {
      fail("Degenerate or inverted face " + face.sources.join("+"))
    }
    area += signed
  }
  (area, acc.moments)
}

///|
pub fn Body::properties(body : Body) -> Properties raise {
  guard !body.vertices.is_empty() else { fail("Empty boundary") }
  let origin = body.vertices[0]
  let (area, m) = body.integrate(
    Array::makei(body.faces.length(), i => i),
    origin,
  )
  let vol = m[0]
  guard vol > 1.0e-15 else { fail("Inverted or empty boundary") }
  let c = v(m[1] / vol, m[2] / vol, m[3] / vol)
  let xx = m[4] - vol * c.x * c.x
  let yy = m[5] - vol * c.y * c.y
  let zz = m[6] - vol * c.z * c.z
  {
    volume_mm3: vol,
    area_mm2: area,
    centroid_mm: c.add(origin),
    inertia_mm5: [
      yy + zz,
      xx + zz,
      xx + yy,
      vol * c.x * c.y - m[7],
      vol * c.x * c.z - m[8],
      vol * c.y * c.z - m[9],
    ],
  }
}

///|
// Cavities carry negative oriented volume. Associate each void with
// the smallest containing outer shell by trimmed boundary parity.
pub fn Body::solids(b : Body) -> Array[Array[Int32]] raise {
  let groups = []
  let volumes = []
  let voids = []
  for k, indices in b.shells {
    let (_, m) = b.integrate(indices, b.vertices[0])
    if m[0] > 0 {
      groups.push([k])
      volumes.push(m[0])
    } else {
      voids.push(k)
    }
  }
  if voids.is_empty() {
    return groups
  }
  let (lo, hi) = b.bounds()
  let span = hi.sub(lo).length() + 1
  let shells = groups.map(g => {
    b.shells[g[0]].map(j => b.patch(b.faces[j]).domain())
  })
  for k in voids {
    let probe = b.faces[b.shells[k][0]]
    let point = b.trim(probe.loops[0][0]).at(0.5)
    let mut owner = -1
    for i, shell in shells {
      if (owner < 0 || volumes[i] < volumes[owner]) &&
        occupied(shell, point, span) {
        owner = i
      }
    }
    guard owner >= 0 else { fail("Uncontained or inverted shell") }
    groups[owner].push(k)
  }
  groups
}

///|
// Direct surface quadrature avoids branch cuts on a periodic meridian.
fn Integral::revolved(acc : Integral, b : Body, face : Face) -> Double raise {
  let wire = face.loops[0]
  guard b.trim(wire[0]) is Arc(o, x, y, angle) else { fail("Missing parallel") }
  let z = x.cross(y).unit()
  let c = b.trim(wire[wire.length() - 1]).reverse()
  let mut area = 0.0
  for i in 0..<8 {
    for t in gl8 {
      let u = (i.to_double() + t.0) / 8
      let p = c.at(u)
      let n = z.cross(p.sub(o)).scale(angle).cross(c.derivative(u))
      area += n.length() * t.1 / 8
      for j in 0..<6 {
        for w in gl8 {
          let a = angle * (j.to_double() + w.0) / 6
          acc.add(spin(p, o, z, a), spin(n, v(0, 0, 0), z, a), w.1 * t.1 / 48)
        }
      }
    }
  }
  area
}

///|
// Sweep from a common chart pole to each trim on a sphere, or from
// the reference parallel on a torus. Internal meridians cancel by
// orientation. The area element multiplies the same flux moments as for
// the ruled faces, including holes and reversed cavity walls.
fn Integral::angular(acc : Integral, d : Domain) -> Double raise {
  let f = d.basis
  let mut area = 0.0
  for w in d.patch.loops {
    for c in w {
      let count = c.intervals()
      for i in 0..<count {
        for (t, wt) in gl8 {
          let u = (i.to_double() + t) / count.to_double()
          let p = f.inverse().point(c.at(u))
          let v0 = f.inverse().direction(c.derivative(u))
          let h = (p.x * p.x + p.y * p.y).sqrt()
          if h < 1.0e-13 {
            continue
          }
          let radial = f.direction(v(p.x / h, p.y / h, 0))
          let rate = (p.x * v0.y - p.y * v0.x) / (h * h)
          let (r, tube, start, sweep) = match d.patch.surface {
            Sphere(_, r) => (0.0, r, @math.PI / 2, -@math.atan2(h, p.z))
            Torus(_, r, t) =>
              (r, t, d.meridian, unwrap(@math.atan2(p.z, h - r) - d.meridian))
            _ => fail("Expected an angular support")
          }
          for j in 0..<4 {
            for (a, wa) in gl8 {
              let b = start + sweep * (j.to_double() + a) / 4
              let n = radial.scale(@math.cos(b)).add(f.z.scale(@math.sin(b)))
              let q = f.origin.add(radial.scale(r)).add(n.scale(tube))
              let weight = -rate *
                sweep *
                tube *
                (r + tube * @math.cos(b)) *
                wt *
                wa /
                (4 * count.to_double())
              area += weight
              acc.add(q, n, weight)
            }
          }
        }
      }
    }
  }
  let signed = if d.patch.positive { area } else { -area }
  guard signed > 1.0e-14 else { fail("Inverted angular trim") }
  signed
}
