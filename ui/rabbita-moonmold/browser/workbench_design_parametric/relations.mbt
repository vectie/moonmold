///|
// Every input is either authored here or a persistent name on a declared
// occurrence. Resolved dimensions, placements and samples stay off the wire.
#derive(Eq, FromJson, ToJson)
priv enum EndCondition {
  Blind
  ThroughAll
  Next
  ToFace(Support, Double)
}

///|
#derive(Eq, FromJson, ToJson)
priv enum LinkedProfile {
  Sketch
  Hole(Double, Support?)
  Outline(Support)
}

///|
#derive(Eq, FromJson, ToJson)
priv enum Measure {
  Length
  Radius
  Diameter
  Separation(Support)
  ProjectU
  ProjectV
}

///|
#derive(Eq, FromJson, ToJson)
priv enum Destination {
  Depth
  Bore
  OffsetX
  OffsetY
  OffsetZ
  PointU(Int32)
  PointV(Int32)
}

///|
#derive(Eq, FromJson, ToJson)
priv struct Drive {
  target : Destination
  source : Support
  measure : Measure
  ratio : Double
  extra : Double
}

///|
#derive(Eq, FromJson, ToJson)
priv struct Links {
  profile : LinkedProfile
  end : EndCondition
  reverse : Bool
  drives : Array[Drive]
}

///|
fn Links::new() -> Links {
  { profile: Sketch, end: Blind, reverse: false, drives: [], }
}

///|
fn Links::references(r : Links) -> Array[Support] {
  let out = []
  match r.profile {
    Hole(_, Some(a)) | Outline(a) => out.push(a)
    _ => ()
  }
  if r.end is ToFace(a, _) {
    out.push(a)
  }
  for d in r.drives {
    out.push(d.source)
    if d.measure is Separation(b) {
      out.push(b)
    }
  }
  out
}

///|
fn Geometry::dependencies(g : Geometry) -> Array[String] {
  let ids = []
  for layer in g.layers {
    for link in layer.form.trim_links() {
      let id = link.face.occurrence
      if !ids.contains(id) {
        ids.push(id)
      }
    }
    if layer.links is Some(r) {
      for a in r.references() {
        let id = a.reference.occurrence
        if id != g.id && !ids.contains(id) {
          ids.push(id)
        }
      }
    }
  }
  ids
}

///|
#derive(Eq)
priv struct Peer {
  shape : Json
  pose : Pose
}

///|
priv struct Inputs {
  owner : String
  prefix : Json?
  peers : Map[String, Peer]
  bodies : Map[String, @brep.Body]
}

///|
fn Inputs::peer(q : Inputs, id : String) -> Peer raise {
  if id == q.owner {
    guard q.prefix is Some(shape) else { fail("Choose an earlier solid") }
    return { shape, pose: identity(), }
  }
  guard q.peers.get(id) is Some(peer) else { fail("Missing part · " + id) }
  peer
}

///|
fn Inputs::body(q : Inputs, id : String) -> @brep.Body raise {
  if q.bodies.get(id) is Some(b) {
    return b
  }
  let b = @scene.boundary(q.peer(id).shape)
  q.bodies[id] = b
  b
}

///|
fn Inputs::datum(q : Inputs, a : Support) -> (@brep.Datum, Pose) raise {
  let id = a.reference.occurrence
  let d = q.body(id).datum(id, a.reference)
  guard a.role == d.role else { fail("Support type changed") }
  let f = d.frame
  let pose : Pose = {
    origin: local_vec(f.origin),
    x: local_vec(f.x),
    y: local_vec(f.y),
    z: local_vec(f.z),
  }
  (d, q.peer(id).pose.compose(pose))
}

///|
fn V3::native_vec(p : V3) -> @solid.Vec {
  @solid.v(p.x, p.y, p.z)
}

///|
fn Pose::native_frame(f : Pose) -> @solid.Frame {
  {
    origin: f.origin.native_vec(),
    x: f.x.native_vec(),
    y: f.y.native_vec(),
    z: f.z.native_vec(),
  }
}

///|
fn Drive::value(d : Drive, q : Inputs, frame : Pose) -> Double raise {
  let (datum, a) = q.datum(d.source)
  let x = match d.measure {
    Radius | Diameter => {
      guard datum.radius_mm is Some(r) else { fail("Choose a round source") }
      if d.measure is Diameter {
        2.0 * r
      } else {
        r
      }
    }
    Length => {
      guard datum.length_mm is Some(n) else { fail("Choose an edge") }
      n
    }
    Separation(other) => {
      let b = q.datum(other).1
      guard d.source.role is Planar &&
        other.role is Planar &&
        a.z.dot(b.z).abs() > 1 - 1.0e-10 else {
        fail("Choose two parallel faces")
      }
      b.origin.minus(a.origin).dot(a.z).abs()
    }
    ProjectU | ProjectV => {
      let point = frame.inverse().point(a.origin)
      if d.measure is ProjectU {
        point.x
      } else {
        point.y
      }
    }
  }
  let y = x * d.ratio + d.extra
  guard y.abs() <= 2000000 && d.ratio != 0 else {
    fail("Check dimension scale and offset")
  }
  y
}

///|
fn ShapeOp::at_height(form : ShapeOp, h : Double) -> ShapeOp {
  match form {
    Rib(_, w) => Rib(h, w)
    _ => Prism(h, 0)
  }
}

///|
fn Section::driven(s : Section, t : Destination) -> Bool {
  s.links is Some(r) && r.drives.any(d => d.target == t)
}

///|
fn Links::dimensions(
  r : Links,
  q : Inputs,
  s : Section,
  frame : Pose,
  values : Array[(Destination, Double)],
) -> (Section, LinkedProfile, Pose) raise {
  let mut h = match s.form {
    Prism(height, 0) => height
    Rib(height, _) if r.profile is Sketch => height
    _ => fail("Relations require a straight extrusion or rib")
  }
  let mut profile = r.profile
  let nodes = s.nodes.copy()
  let mut shift = s.shift
  let mut plane = frame
  let seen = []
  // Resolve placement first. Projected node coordinates live in the
  // resulting plane. An offset cannot depend on its own projected value.
  for pass in 0..<2 {
    for d in r.drives {
      let point = d.target is (PointU(_) | PointV(_))
      if point != (pass == 1) {
        continue
      }
      guard !seen.contains(d.target) else {
        fail("A dimension has two drivers")
      }
      seen.push(d.target)
      let n = d.value(q, plane)
      values.push((d.target, n))
      match d.target {
        Depth => {
          guard r.end is Blind else { fail("Depth already follows a boundary") }
          h = n
        }
        Bore => {
          guard profile is Hole(_, axis) else {
            fail("Choose a hole for a diameter")
          }
          profile = Hole(n, axis)
        }
        OffsetX | OffsetY | OffsetZ => {
          guard !(d.measure is (ProjectU | ProjectV)) else {
            fail("A projection cannot drive its own plane")
          }
          shift = match d.target {
            OffsetX => { ..shift, x: n, }
            OffsetY => { ..shift, y: n, }
            _ => { ..shift, z: n, }
          }
        }
        PointU(id) | PointV(id) => {
          guard profile is Sketch && nodes.search_by(p => p.id == id) is Some(i) else {
            fail("Missing driven sketch point")
          }
          let u = d.target is PointU(_)
          if s.drawing is Some(g) &&
            g.plan.free.contains(if u { X(id) } else { Y(id) }) {
            fail("A solved coordinate cannot also follow geometry")
          }
          let input : Adjustable = if u { U(id) } else { V(id) }
          guard !(s.system is Some(sys) && sys.free.contains(input)) else {
            fail("A solved coordinate cannot also follow geometry")
          }
          let p = nodes[i]
          if d.measure is (ProjectU | ProjectV) &&
            (if u { p.from_u } else { p.from_v }) != 0 {
            fail("Project onto an absolute sketch coordinate")
          }
          nodes[i] = if u { { ..p, u: n, } } else { { ..p, v: n, } }
        }
      }
    }
    if pass == 0 && shift != s.shift {
      plane = frame
        .compose(placement_frame(s.shift, s.angles).inverse())
        .compose(placement_frame(shift, s.angles))
    }
  }
  if profile is Hole(_, Some(axis)) {
    let a = q.datum(axis).1
    guard axis.role is (Cylindrical | Conical | ArcAxis) &&
      a.z.dot(plane.z).abs() > 1 - 1.0e-10 else {
      fail("Choose an axis normal to the workplane")
    }
    guard !seen.contains(OffsetX) && !seen.contains(OffsetY) else {
      fail("The axis already locates the hole")
    }
    plane = {
      ..plane,
      origin: a.origin.plus(
        plane.z.times(plane.origin.minus(a.origin).dot(plane.z)),
      ),
    }
  }
  (
    { ..s, shift, nodes, form: s.form.at_height(h), links: None, },
    profile,
    plane,
  )
}
