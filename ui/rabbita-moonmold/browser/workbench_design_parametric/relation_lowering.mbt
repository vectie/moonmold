///|
fn profile_key(r : @brep.Reference) -> String {
  // Keep the same projected wall name if the wire order changes.
  let out = StringBuilder()
  out.write_string("e")
  for
    c in r.owners.map(row => row.join("+")).join("|") + ":" + r.seams.join("|") {
    match c {
      'a'..<='z' | 'A'..<='Z' | '0'..<='9' => out.write_char(c)
      _ => out.write_string("_" + c.to_int().to_string() + "_")
    }
  }
  out.to_string()
}

///|
priv struct LinkedSection {
  ring : Array[V3]
  voids : Array[Array[V3]]
  trims : Array[(String, Trim)]
  solution : Solution
  solid : (Double) -> Json raise
}

///|
fn linked_profile(
  q : Inputs,
  s : Section,
  p : LinkedProfile,
  frame : Pose,
) -> LinkedSection raise {
  let tag = "g" + s.id.to_string()
  let empty : Solution = { points: [], freedom: 0, redundant: [], }
  if !(p is Sketch) {
    guard s.offset == 0 && s.system is None && s.nodes.all(n => n.rim is Sharp) else {
      fail("Clear sketch constraints, offset and rim finishes first")
    }
  }
  match p {
    Sketch => {
      let solution = s.solve_profile()
      let trims = []
      let ring = s.samples(resolved=solution.points, trims~)
      {
        ring,
        voids: [],
        trims,
        solution,
        solid: h => {
          let effective = { ..s, form: s.form.at_height(h), }
          effective.solid(ring, [], solution.points, trims)
        },
      }
    }
    Hole(d, _) => {
      guard size_ok(d) && s.combine is Remove else {
        fail("Use a positive diameter and Cut for a hole")
      }
      let ring = Array::makei(64, i => {
        let t = @math.PI * i.to_double() / 32
        vec(d / 2 * @math.cos(t), d / 2 * @math.sin(t), 0)
      })
      {
        ring,
        voids: [],
        trims: [],
        solution: empty,
        solid: h => ["Feature", tag, profile_solid(Circle(d), h)],
      }
    }
    Outline(a) => {
      let id = a.reference.occurrence
      ignore(q.datum(a))
      let plane = q.peer(id).pose.inverse().compose(frame)
      let loops = q.body(id).project_face(id, a.reference, plane.native_frame())
      let rings = []
      let wires : Array[Array[(String, @brep.Curve)]] = []
      for loop_ in loops {
        let ring = []
        let wire = []
        for (key, curve) in loop_ {
          let label = profile_key(key)
          guard label.length() <= 128 else {
            fail("Projected edge name is too long")
          }
          wire.push((label, curve))
          let steps = if curve is Line(_, _) { 1 } else { 32 }
          for j in 0..<steps {
            ring.push(local_vec(curve.at(j.to_double() / steps.to_double())))
          }
        }
        rings.push(ring)
        wires.push(wire)
      }
      guard !wires.is_empty() else { fail("No projected outline") }
      {
        ring: rings[0],
        voids: rings[1:].to_owned(),
        trims: [],
        solution: empty,
        solid: h => {
          let outer : Json = [
            "Feature",
            tag,
            ["Extrude", Json(wires[0]), Json(h)],
          ]
          if wires.length() == 1 {
            outer
          } else {
            let holes : Array[Json] = []
            for i in 1..<wires.length() {
              let labels = wires[i].map(row => row.0)
              labels.sort()
              holes.push([
                "Feature",
                tag + "." + labels[0],
                ["Extrude", Json(wires[i]), Json(h)],
              ])
            }
            ["Cut", outer, Json(holes)]
          }
        },
      }
    }
  }
}

///|
priv struct Span {
  bottom : Double
  top : Double
  stop : Double
  clip : (Json, Pose, Double)?
}

///|
// The cutting plane is expressed in sketch space. Only an inclined
// termination needs a bounded half-space tool. Size it from the profile.
fn stop_plane(
  f : Pose,
  sign : Double,
  ring : Array[V3],
  tag : String,
) -> Span raise {
  guard f.z.z.abs() > 1.0e-8 else {
    fail("Target plane is parallel to the extrusion direction")
  }
  let z = f.z.dot(f.origin) / f.z.z
  if f.z.x.abs() + f.z.y.abs() < 1.0e-9 {
    guard z * sign >= 0.001 else {
      fail("Target is behind the profile. Reverse direction")
    }
    return { bottom: z.min(0), top: z.max(0), stop: z, clip: None, }
  }
  let mut reach = 0.0
  let mut radius = 0.0
  for p in ring {
    let d = z - p.dot(f.z) / f.z.z
    guard d * sign >= 0.001 else {
      fail("Target cuts across the starting profile")
    }
    reach = reach.max(d.abs())
    radius = radius.max(p.dot(p).sqrt())
  }
  let width = (radius + 1) * 2
  let h = reach + width / f.z.z.abs()
  let size = 2.0 * (width + h + z.abs() + 1)
  let side = if f.z.z * sign > 0 { -size } else { 0.0 }
  let clip = {
    ..f,
    origin: vec(0, 0, z).plus(f.rotate(vec(-size, -size, side))),
  }
  let tool : Json = [
    "Transform",
    Json(clip),
    [
      "Feature",
      tag + ".limit",
      ["Box", Json(2.0 * size), Json(2.0 * size), Json(size)],
    ],
  ]
  let stop = { ..f, origin: vec(0, 0, z), }
  {
    bottom: (sign * h).min(0),
    top: (sign * h).max(0),
    stop: z,
    clip: Some((tool, stop, sign * reach)),
  }
}

///|
fn Links::span(
  r : Links,
  q : Inputs,
  s : Section,
  f : Pose,
  ring : Array[V3],
) -> Span raise {
  guard s.form is (Prism(h, _) | Rib(h, _)) else {
    fail("Choose Extrude or Rib")
  }
  let sign = if r.reverse { -1.0 } else { 1.0 }
  match r.end {
    Blind => {
      guard size_ok(h) else { fail("Check extrusion depth") }
      let z = h * sign
      { bottom: z.min(0), top: z.max(0), stop: z, clip: None, }
    }
    ThroughAll => {
      guard s.combine is Remove else { fail("Through all requires Cut") }
      let (lo, hi) = q.body(q.owner).bounds()
      let mut a = 1.0e30
      let mut b = -1.0e30
      for x in [lo.x, hi.x] {
        for y in [lo.y, hi.y] {
          for z in [lo.z, hi.z] {
            let t = vec(x, y, z).minus(f.origin).dot(f.z)
            a = a.min(t)
            b = b.max(t)
          }
        }
      }
      {
        bottom: a - 0.001,
        top: b + 0.001,
        stop: if r.reverse {
          a
        } else {
          b
        },
        clip: None,
      }
    }
    Next => {
      let body = q.body(q.owner)
      let mut centre = vec(0, 0, 0)
      for p in ring {
        centre = centre.plus(p)
      }
      centre = centre.times(1.0 / ring.length().to_double())
      let (i, d) = body.next_boundary(
        f.point(centre).native_vec(),
        f.z.times(sign).native_vec(),
      )
      guard body.faces[i].surface is Plane(_, n) else {
        fail("Next surface is curved. Choose a planar limit")
      }
      let normal = f.inverse().rotate(local_vec(n))
      let x = (if normal.x.abs() < 0.9 { vec(1, 0, 0) } else { vec(0, 1, 0) })
        .cross(normal)
        .unit()
      stop_plane(
        {
          origin: { ..centre, z: d * sign, },
          x,
          y: normal.cross(x),
          z: normal,
        },
        sign,
        ring,
        "g" + s.id.to_string(),
      )
    }
    ToFace(a, extra) => {
      guard a.role is Planar && extra.abs() <= 10000 else {
        fail("Choose a planar end face and check its offset")
      }
      let target = f.inverse().compose(q.datum(a).1)
      let offset = {
        ..target,
        origin: target.origin.plus(target.z.times(extra)),
      }
      stop_plane(offset, sign, ring, "g" + s.id.to_string())
    }
  }
}

///|
fn SectionCompiler::associate(
  self : SectionCompiler,
  id : String,
  s : Section,
  r : Links,
  frame : Pose,
  prefix : Json?,
  shared? : SketchView,
) -> SectionValue raise {
  let q : Inputs = { owner: id, prefix, peers: self.peers, bodies: Map([]), }
  let inputs : Array[Peer] = [
    { shape: prefix.unwrap_or(Json::null()), pose: frame, },
  ]
  for a in r.references() {
    if a.reference.occurrence != id {
      inputs.push(q.peer(a.reference.occurrence))
    }
  }
  if self.values.get(s.id) is Some(old) &&
    old.source == s &&
    (
      shared is None ||
      (
        shared is Some(src) &&
        old.sketch is Some(prior) &&
        src.input == prior.input &&
        src.plan == prior.plan
      )
    ) &&
    inputs == old.inputs {
    // A failed draft may have evicted the live solve. Restore the view
    // paired with the accepted shape when undo returns to that draft.
    if old.sketch is Some(view) {
      self.sketches[s.id] = view
    }
    return old
  }
  let dimensions = []
  let (section, profile, pose) = r.dimensions(q, s, frame, dimensions)
  let data = if section.reuse is Some(refs) && shared is Some(view) {
    self.sketches[s.id] = view
    view.profile(s.id, refs.selected)
  } else if section.drawing is Some(d) {
    guard profile is Sketch else { fail("Choose the sketch profile") }
    self.region_profile(section, d)
  } else {
    linked_profile(q, section, profile, pose)
  }
  // Depth selection must not depend on the number of plotted samples.
  // The exact unit extrusion supplies a conservative profile envelope.
  let footprint = if r.end is (Next | ToFace(_, _)) {
    let (lo, hi) = @scene.boundary((data.solid)(1)).bounds()
    [
      vec(lo.x, lo.y, 0),
      vec(hi.x, lo.y, 0),
      vec(hi.x, hi.y, 0),
      vec(lo.x, hi.y, 0),
    ]
  } else {
    []
  }
  let span = r.span(q, section, pose, footprint)
  let h = span.top - span.bottom
  guard size_ok(h) && h <= 10000 else { fail("Check extrusion depth") }
  let solid = (data.solid)(h)
  let tool = if span.bottom == 0 {
    solid
  } else {
    moved(0, 0, span.bottom, solid)
  }
  let (shape, stop, extent) : (Json, Pose, (Double, Double)) = match span.clip {
    Some((clip, plane, reach)) =>
      (
        ["Common", tool, clip],
        pose.compose(plane),
        (reach.min(0), reach.max(0)),
      )
    None =>
      (
        tool,
        { ..pose, origin: pose.point(vec(0, 0, span.stop)), },
        (span.bottom, span.top),
      )
  }
  let effective = {
    ..section,
    form: section.form.at_height(h),
    nodes: if shared is Some(view) {
      view.input
    } else if profile is Sketch {
      section.nodes
    } else {
      []
    },
  }
  let datums = effective.datums(pose, resolved=data.solution.points)
  datums[1] = { ..datums[1], frame: stop, }
  self.sampled += 1
  self.lowered += 1
  self.placed += 1
  {
    source: s.freeze(),
    handles: [],
    edited: None,
    sketch: if s.has_regions() {
      self.sketches.get(s.id)
    } else {
      None
    },
    solution: data.solution,
    trims: data.trims,
    ring: data.ring,
    voids: data.voids,
    upper: [],
    shape,
    frame: pose,
    datums,
    inputs,
    extent: Some(extent),
    dimensions,
  }
}
