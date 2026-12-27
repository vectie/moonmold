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
      (q, dp, dp.cross(axis).unit())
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
    Sphere(f, r) | Torus(f, r, _) => {
      // Meridian arcs have constant longitude and zero swept area.
      let (major, tube) = match s {
        Torus(_, _, t) => (r, t)
        _ => (0.0, r)
      }
      let delta = p.sub(f.origin)
      let x = delta.dot(f.x)
      let y = delta.dot(f.y)
      let rho = (x * x + y * y).sqrt()
      if rho < EPS {
        return 0.0
      }
      let lon = (x * d.dot(f.y) - y * d.dot(f.x)) / (rho * rho)
      if lon.abs() < 1.0e-14 {
        return 0.0
      }
      let u = f.x.scale(x / rho).add(f.y.scale(y / rho))
      let phi = @math.atan2(delta.dot(f.z), rho - major)
      let mut area = 0.0
      for j in 0..<6 {
        for node in gl8 {
          let a = phi * (j.to_double() + node.0) / 6
          let n = u.scale(@math.cos(a)).add(f.z.scale(@math.sin(a)))
          let weight = -w *
            node.1 *
            phi *
            lon *
            tube *
            (major + tube * @math.cos(a)) /
            6
          acc.add(f.origin.add(u.scale(major)).add(n.scale(tube)), n, weight)
          area += weight
        }
      }
      return area
    }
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
fn Body::integrate(
  body : Body,
  indices : Array[Int32],
  origin : Vec,
) -> (Double, Array[Double]) raise {
  let acc : Integral = { origin, moments: Array::make(10, 0.0), }
  let mut area = 0.0
  for i in indices {
    let face = body.faces[i]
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
        }
        for j in 0..<count {
          for node in gl8 {
            let t = (j.to_double() + node.0) / count.to_double()
            a += acc.strip(
              face.surface,
              c.at(t),
              c.derivative(t),
              node.1 / count.to_double(),
            )
          }
        }
      }
    }
    // For a spline wall the trim direction supplies its normal.
    let signed = if face.surface is Extrusion(_, _) {
      a.abs()
    } else if face.positive {
      a
    } else {
      -a
    }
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
// Cavities carry negative oriented volume. For a nested set of parallel
// extrusions, an axial ray meets only planar caps. Use exact trim parity
// to associate a void with the smallest containing shell.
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
  for k in voids {
    let probe = b.faces[b.shells[k][0]]
    let point = b.trim(probe.loops[0][0]).at(0.5)
    let mut owner = -1
    for i, g in groups {
      let mut odd = false
      for j in b.shells[g[0]] {
        let face = b.faces[j]
        guard face.surface is Plane(o, n) else { continue }
        let direction = match probe.surface {
          Plane(_, z) => z
          _ => fail("Unsupported cavity classification")
        }
        if n.dot(direction).abs() < 1.0e-10 {
          continue
        }
        let t = o.sub(point).dot(n) / direction.dot(n)
        if t <= EPS {
          continue
        }
        let e = b.trim(face.loops[0][0])
        let f = axis(o, e.derivative(0).unit(), n).inverse()
        let local_point = f.point(point.add(direction.scale(t)))
        for wire in face.loops {
          let sides = wire.map(u => Side::{
            curve: b.trim(u).placed(f),
            sources: face.sources,
          })
          if inside(sides, local_point) {
            odd = !odd
          }
        }
      }
      if odd && (owner < 0 || volumes[i] < volumes[owner]) {
        owner = i
      }
    }
    guard owner >= 0 else { fail("Uncontained or inverted shell") }
    groups[owner].push(k)
  }
  groups
}
