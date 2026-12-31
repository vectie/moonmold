///|
// An oriented support also supplies its origin and the normal axis.
#derive(Eq, FromJson, ToJson)
priv enum WorkBasis {
  LocalFrame
  OnDatum
  Middle
  Tilt
  ThreePoints
  TwoPoints
  FaceAxis
  TwoPlanes
  Tangency
  EdgePoint
  Corner
  Crossing
}

///|
#derive(FromJson, ToJson)
priv struct WorkPlane {
  basis : WorkBasis
  keys : Array[@brep.Reference]
  delta : Vec
  degrees : Double
  fraction : Double
}

///|
fn local_frame(o : Vec, n : Vec, u : Vec) -> @solid.Frame raise {
  guard n.length() > 1.0e-9 else { fail("Coincident or parallel supports") }
  let z = n.unit()
  let y = z.cross(u)
  guard y.length() > 1.0e-9 else { fail("Undefined frame X direction") }
  { origin: o, x: y.unit().cross(z), y: y.unit(), z, }
}

///|
fn normal_x(z : Vec) -> Vec {
  if z.unit().x.abs() < 0.9 {
    v(1, 0, 0)
  } else {
    v(0, 1, 0)
  }
}

///|
fn WorkPlane::frame(w : WorkPlane, d : Design) -> @solid.Frame raise {
  fn key(i : Int32) -> @brep.Reference raise {
    guard w.keys.get(i) is Some(k) else {
      fail("Pick support " + (i + 1).to_string())
    }
    k
  }
  fn point(i : Int32) -> Vec raise {
    d.datum(key(i)).origin
  }
  fn plane(i : Int32) -> @solid.Frame raise {
    Support::Attached(key(i)).frame(d)
  }
  let f : @solid.Frame = match w.basis {
    LocalFrame => @solid.identity()
    OnDatum => d.datum(key(0))
    Middle => {
      let a = plane(0)
      let b = plane(1)
      guard a.z.cross(b.z).length() < 1.0e-8 else {
        fail("Select parallel planes")
      }
      {
        ..a,
        origin: a.origin.add(a.z.scale(b.origin.sub(a.origin).dot(a.z) / 2)),
      }
    }
    Tilt => plane(0).then(@solid.rx(w.degrees))
    ThreePoints => {
      let o = point(0)
      let u = point(1).sub(o)
      local_frame(o, u.cross(point(2).sub(o)), u)
    }
    TwoPoints => {
      let z = point(1).sub(point(0))
      guard z.length() > 1.0e-9 else { fail("Choose distinct points") }
      local_frame(point(0), z, normal_x(z))
    }
    FaceAxis | Tangency => {
      let k = key(0)
      let (body, j) = d.resolve(k)
      guard k.kind == Face else { fail("Select a round face") }
      let (axis, r) = match body.faces[j].surface {
        Cylinder(g, r) => (g, r)
        Cone(g, _, _) | Torus(g, _, _) if w.basis == FaceAxis => (g, 0.0)
        Sphere(g, r) => (g, r)
        _ => fail("Choose a cylinder or sphere for a tangent, or a round axis")
      }
      if w.basis == FaceAxis {
        axis
      } else {
        let dir = axis.then(@solid.rz(w.degrees)).x
        local_frame(axis.origin.add(dir.scale(r)), dir, axis.z)
      }
    }
    TwoPlanes | Corner => {
      let a = plane(0)
      let b = plane(1)
      let z = a.z.cross(b.z)
      guard z.length() > 1.0e-8 else { fail("Planes are parallel") }
      let u = z.cross(a.z)
      let o = a.origin.add(
        u.scale(b.origin.sub(a.origin).dot(b.z) / u.dot(b.z)),
      )
      if w.basis == Corner {
        let c = plane(2)
        guard z.dot(c.z).abs() > 1.0e-8 else { fail("No unique intersection") }
        local_frame(
          o.add(z.scale(c.origin.sub(o).dot(c.z) / z.dot(c.z))),
          z,
          a.z,
        )
      } else {
        local_frame(o, z, a.z)
      }
    }
    EdgePoint | Crossing => {
      let k = key(0)
      let (body, i) = d.resolve(k)
      guard k.kind == Edge else { fail("Choose an edge first") }
      let c = body.edges[i].curve
      let t = if w.basis == Crossing {
        guard c is Line(a, b) else { fail("Select a straight edge") }
        let g = plane(1)
        guard b.sub(a).dot(g.z).abs() > 1.0e-9 else {
          fail("Line and plane are parallel")
        }
        g.origin.sub(a).dot(g.z) / b.sub(a).dot(g.z)
      } else {
        w.fraction
      }
      guard t >= 0 && t <= 1 else { fail("Point must lie within the edge") }
      let z = c.derivative(t)
      guard z.length() > 1.0e-9 else { fail("No tangent at this point") }
      local_frame(c.at(t), z, normal_x(z))
    }
  }
  let rotation = if w.basis is (Tilt | Tangency) { 0.0 } else { w.degrees }
  f.then(@solid.translation(w.delta)).then(@solid.rz(rotation))
}

///|
fn bases() -> Array[WorkBasis] {
  [
    LocalFrame,
    OnDatum,
    Middle,
    Tilt,
    ThreePoints,
    TwoPoints,
    FaceAxis,
    TwoPlanes,
    Tangency,
    EdgePoint,
    Corner,
    Crossing,
  ]
}

///|
fn Station::work(a : Station, s : Studio) -> Design raise {
  let t = s.design.timeline
  let basis = bases()[a.choices[0]]
  let count = match basis {
    LocalFrame => 0
    Middle | TwoPoints | TwoPlanes | Crossing => 2
    ThreePoints | Corner => 3
    _ => 1
  }
  let keys = Array::makei(count, i => a.key_at(s, i))
  let rule : WorkPlane = {
    basis,
    keys,
    delta: v(a.number(0), a.number(1), a.number(2)),
    degrees: a.number(3),
    fraction: a.number(4),
  }
  ignore(rule.frame(s.design))
  let j = if a.number(5) == 0 { t.sketches().length() } else { a.index(5) }
  let p = if j == t.sketches().length() {
    empty_profile(XY)
  } else if t.sketches().get(j) is Some(p) {
    p
  } else {
    fail("Choose an existing sketch or zero")
  }
  rebuild(t.sketch(j, { ..p, plane: Work(rule), }), Some(s.design))
}

///|
fn Station::work_preview(a : Station, d : Design) -> Overlay? raise {
  let i = if a.number(5) == 0 {
    d.timeline.sketches().length() - 1
  } else {
    a.index(5)
  }
  let f = d.timeline.sketches()[i].plane.frame(d)
  let p = [v(-10, -10, 0), v(10, -10, 0), v(10, 10, 0), v(-10, 10, 0)].map(u => {
    f.point(u)
  })
  let strokes = p.mapi((i, u) => (u, p[(i + 1) % 4]))
  strokes.push((f.origin, f.point(v(12, 0, 0))))
  strokes.push((f.origin, f.point(v(0, 0, 16))))
  Some({ colors: [], strokes, zebra: false, })
}
