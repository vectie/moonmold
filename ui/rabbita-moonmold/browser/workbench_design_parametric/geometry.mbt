///|
#derive(Eq, FromJson, ToJson)
priv enum ShapeOp {
  Direct(@brep.Edit)
  Prism(Double, Double)
  Turn(Double, Int32)
  Rail(Array[V3])
  SmoothSweep(Array[V3], Double, Double)
  SmoothLoft(Array[V3])
  GuidedLoft(Array[LoftStation], Array[GuideBend])
  PathLoft(Array[LoftStation], Array[GuideBend], LoftPath)
  HeightGrid(Array[Double], Double, Double)
  Panel(Array[Double], Double, Double, PanelSpec)
  Transition(TransitionSpec)
  Sleeve(Double, PanelSpec)
  Loft(Double, Array[Knot])
  Rib(Double, Double)
}

///|
#derive(Eq, FromJson, ToJson)
priv enum Combine {
  Selective(Array[@brep.MaterialChoice])
  Regions(Int32, Array[@brep.RegionPick])
  Follow(Int32, Array[@brep.RegionChoice])
  Modify
  New
  Add
  Remove
  Common
}

///|
#derive(Eq, FromJson, ToJson)
priv struct Section {
  id : Int32
  anchor : String
  shift : V3
  angles : V3
  cursor : Int32
  nodes : Array[Knot]
  system : System?
  drawing : Drawing?
  reuse : RegionUse?
  suggestion : FaceNote?
  links : Links?
  offset : Double
  form : ShapeOp
  combine : Combine
}

///|
#derive(FromJson, ToJson)
priv struct Geometry {
  kind : String
  id : String
  create : Bool
  mut next : Int32
  layers : Array[Section]
}

///|
fn rectangle_nodes(
  x : Double,
  y : Double,
  w : Double,
  h : Double,
) -> Array[Knot] {
  [
    knot(1, x, y),
    { ..knot(2, w, 0), from_u: 1, from_v: 1, },
    { ..knot(3, 0, h), from_u: 2, from_v: 2, },
    { ..knot(4, 0, 0), from_u: 1, from_v: 3, },
  ]
}

///|
fn new_section(id : Int32, combine : Combine) -> Section {
  {
    id,
    anchor: "origin",
    shift: vec(0, 0, 0),
    angles: vec(0, 0, 0),
    cursor: 5,
    system: None,
    drawing: None,
    reuse: None,
    suggestion: None,
    links: None,
    nodes: rectangle_nodes(0, 0, 48, 30),
    offset: 0,
    form: Prism(8, 0),
    combine,
  }
}

///|
fn placement_frame(shift : V3, a : V3) -> Pose raise {
  guard shift.valid() && [a.x, a.y, a.z].iter().all(t => t.abs() <= 360) else {
    fail("Check workplane and angles")
  }
  fn trig(t : Double) -> (Double, Double) {
    match t.abs() {
      90 => (0, t / 90)
      180 => (-1, 0)
      270 => (0, -t / 270)
      360 => (1, 0)
      _ => (@math.cos(t * @math.PI / 180), @math.sin(t * @math.PI / 180))
    }
  }
  let (cx, sx) = trig(a.x)
  let (cy, sy) = trig(a.y)
  let (cz, sz) = trig(a.z)
  let rx = { ..identity(), y: vec(0, cx, sx), z: vec(0, -sx, cx), }
  let ry = { ..identity(), x: vec(cy, 0, -sy), z: vec(sy, 0, cy), }
  let rz = {
    ..identity(),
    x: vec(cz, sz, 0),
    y: vec(-sz, cz, 0),
    origin: shift,
  }
  rz.compose(ry).compose(rx)
}

///|
fn Section::samples(
  s : Section,
  resolved? : Array[V3],
  trims? : Array[(String, Trim)],
) -> Array[V3] raise {
  let solved = match resolved {
    Some(q) => q
    None => s.solve_profile().points
  }
  guard s.offset.abs() <= 10000 else { fail("Check section offset") }
  if s.form is Rib(_, width) {
    guard size_ok(width) &&
      s.nodes.length() >= 2 &&
      s.nodes[s.nodes.length() - 1].edge is Line else {
      fail("Check rib width and open path")
    }
    let path = contour(s.nodes, open=true, resolved=solved)
    return clean_ring(
      parallel_curve(path, s.offset + width / 2, open=true) +
      parallel_curve(path, s.offset - width / 2, open=true).rev(),
    )
  }
  parallel_curve(contour(s.nodes, resolved=solved, trims?), s.offset)
}

///|
fn Section::solid(
  s : Section,
  profile : Array[V3],
  upper : Array[V3],
  raw : Array[V3],
  trims : Array[(String, Trim)],
) -> Json raise {
  let finish = s.nodes.any(p => !(p.rim is Sharp))
  if finish && (!(s.form is Prism(_, 0)) || s.offset != 0) {
    fail("Edge finishes need an extrusion without draft or offset")
  }
  fn raised(points : Array[V3], height : Double) -> Json {
    Json(points.map(p => { ..p, z: height, }))
  }
  fn feature(shape : Json) -> Json {
    ["Feature", "g" + s.id.to_string(), shape]
  }
  match s.form {
    Prism(h, _) | Rib(h, _) => {
      let draft = match s.form {
        Prism(_, a) => a
        _ => 0.0
      }
      guard size_ok(h) && h <= 10000 && draft.abs() < 89 else {
        fail("Check height and draft angle")
      }
      if s.form is Prism(_, 0) && s.offset == 0 && !finish {
        return feature(["Extrude", Json(trims), h])
      }
      let top = parallel_curve(profile, -h * @math.tan(draft * @math.PI / 180))
      let body = feature(["Loft", Json(profile), raised(top, h)])
      if finish {
        ["Cut", body, Json(rim_tools(s.nodes, profile, h, raw))]
      } else {
        body
      }
    }
    Turn(deg, n) => {
      guard deg >= 0.01 &&
        deg <= 360 &&
        n >= 1 &&
        n <= 256 &&
        deg <= 90 * n.to_double() &&
        n * profile.length() <= 8192 &&
        profile.iter().all(p => p.x >= 0) else {
        fail("Use nonnegative radii and a valid turn")
      }
      if s.offset == 0 &&
        trims.all(e => {
          match e.1 {
            Line(_, _) => true
            Arc(o, x, _, _) =>
              o.x.abs() < 1.0e-7 ||
              o.x > (x.x * x.x + x.y * x.y).sqrt() + 1.0e-7
            _ => false
          }
        }) {
        return feature(["Revolved", Json(trims), Json(deg), Json(n)])
      }
      feature(["Revolve", Json(profile), Json(deg), Json(n)])
    }
    Rail(path) => {
      guard path.length() >= 2 &&
        path.length() <= 64 &&
        path.length() * profile.length() <= 8192 else {
        fail("Check rail length")
      }
      for i, p in path {
        guard [p.x, p.y, p.z].iter().all(n => n.abs() <= 10000) else {
          fail("Check rail coordinates")
        }
        if i > 0 {
          ignore(p.minus(path[i - 1]).unit())
        }
      }
      feature(["Sweep", Json(profile), Json(path)])
    }
    SmoothSweep(_, _, _)
    | SmoothLoft(_)
    | HeightGrid(_, _, _)
    | Transition(_)
    | Sleeve(_, _)
    | Panel(_, _, _, _) => {
      guard s.offset == 0 else {
        fail("Set outline offset to zero for a spline feature")
      }
      feature(["Freeform", Json(s.form.freeform(trims))])
    }
    Loft(h, other) => {
      guard other.iter().all(p => p.rim is Sharp && p.id < s.cursor) else {
        fail("Check upper section points")
      }
      let top = upper
      guard size_ok(h) && h <= 10000 && top.length() == profile.length() else {
        fail("Match the two section counts and set height")
      }
      feature(["Blend", Json(profile), raised(top, h)])
    }
    GuidedLoft(_, _) | PathLoft(_, _, _) =>
      fail("Resolve the loft profiles first")
    Direct(_) => fail("Face edit needs an earlier solid")
  }
}

///|
// Datums belong to the authored sketch. They stay addressable when
// sampling density or a downstream boolean changes the face count.
fn Section::datums(
  s : Section,
  frame : Pose,
  resolved? : Array[V3],
) -> Array[MountPoint] raise {
  let raw = match resolved {
    Some(q) => q
    None => s.solve_profile().points
  }
  let key = "g" + s.id.to_string()
  let out : Array[MountPoint] = [
    { key, label: key + l(" · sketch", " · 草图"), frame, },
  ]
  let h = match s.form {
    Prism(x, _) | Rib(x, _) | Loft(x, _) => x
    _ => 0.0
  }
  if h > 0 {
    out.push({
      key: key + ".end",
      label: key + l(" · end plane", " · 末端平面"),
      frame: { ..frame, origin: frame.point(vec(0, 0, h)), },
    })
  }
  for i, node in s.nodes {
    let pt = raw[i]
    let id = key + ".p" + node.id.to_string()
    out.push({
      key: id,
      label: id,
      frame: { ..frame, origin: frame.point(pt), },
    })
    if s.has_regions() || (i + 1 == raw.length() && s.form is Rib(_, _)) {
      continue
    }
    let j = (i + 1) % raw.length()
    let edge = key +
      ".e" +
      node.id.to_string() +
      "-" +
      s.nodes[j].id.to_string()
    let x = frame.rotate(raw[j].minus(pt).unit())
    out.push({
      key: edge,
      label: edge + l(" · chord", " · 弦线"),
      frame: { origin: frame.point(pt), x, y: frame.z.cross(x), z: frame.z, },
    })
  }
  out
}

///|
fn section_frame(s : Section, points : Array[MountPoint]) -> Pose raise {
  guard points.search_by(p => p.key == s.anchor) is Some(k) else {
    fail("Missing or forward workplane reference")
  }
  s.placed_on(points[k].frame)
}

///|
fn Section::placed_on(s : Section, support : Pose) -> Pose raise {
  let frame = support.compose(placement_frame(s.shift, s.angles))
  guard frame.origin.valid() else { fail("Check workplane and angles") }
  frame
}

///|
fn seed_points(base : Tree?) -> Array[MountPoint] raise {
  let component : Component = {
    seed: None,
    peers: Map([]),
    grouped: false,
    geometry: None,
    id: "",
    name: "",
    pose: identity(),
    tree: base,
  }
  component.anchors()
}

///|
fn geometry_record(raw : V) -> Geometry raise {
  let data = parsed(raw)
  let g : Geometry = @json.from_json(data)
  guard data == Json(g) &&
    g.layers.all(s => {
      if s.suggestion
        is Some({ step: { op: "keep_region" | "cut_region", .. }, .. }) {
        return s.combine is Selective(_)
      }
      s.suggestion is None ||
      s.form
      is (Direct(_)
      | SmoothSweep(_, _, _)
      | SmoothLoft(_)
      | GuidedLoft(_, _)
      | PathLoft(_, _, _)
      | HeightGrid(_, _, _)
      | Transition(_)
      | Sleeve(_, _)
      | Panel(_, _, _, _))
    }) &&
    g.kind == "geometry" &&
    g.layers.length() > 0 &&
    g.layers.all(s => {
      if s.form.loft_data() is Some((rows, _)) {
        !s.nodes.is_empty() &&
        !rows.is_empty() &&
        rows.all(r => !r.nodes.is_empty() && r.sketch != Some(0))
      } else {
        true
      }
    }) &&
    (!g.create || g.layers[0].combine is New) else {
    fail("Invalid geometry action")
  }
  g
}

///|
// A cutter is expressed in the edge's local frame. Require an exposed
// supporting edge with a clear strip so it cannot reach a second wall.
fn rim_tools(
  nodes : Array[Knot],
  profile : Array[V3],
  height : Double,
  raw : Array[V3],
) -> Array[Json] raise {
  let tools : Array[Json] = []
  for i, node in nodes {
    let (upper, d) = match node.rim {
      Sharp => continue
      Upper(d) => (true, d)
      Lower(d) => (false, d)
    }
    let r = d.abs()
    let j = (i + 1) % nodes.length()
    guard node.edge is Line &&
      node.corner == 0 &&
      nodes[j].corner == 0 &&
      size_ok(r) &&
      r < height else {
      fail("Choose a straight edge with sharp ends and a smaller finish")
    }
    let a = raw[i]
    let b = raw[j]
    let tangent = b.minus(a).unit()
    let forward = tangent.left()
    let x = if profile.any(p => p.minus(a).dot(forward) > 0.00001) {
      forward
    } else {
      forward.times(-1)
    }
    let y = vec(0, 0, if upper { -1 } else { 1 })
    let z = x.cross(y)
    let mut low = 0.0
    let mut high = 0.0
    for p in profile {
      let dir = p.minus(a)
      guard dir.norm() < 0.000001 ||
        p.minus(b).norm() < 0.000001 ||
        dir.dot(x) > r else {
        fail("Edge finish needs clear space along the whole edge")
      }
      low = low.min(dir.dot(z))
      high = high.max(dir.dot(z))
    }
    let pad = 0.01
    let origin = vec(a.x, a.y, if upper { height } else { 0 }).plus(
      z.times(low - pad),
    )
    let frame : Pose = { origin, x, y, z, }
    let ring = [(-pad, -pad), (r, -pad), (r, 0.0)]
    if d > 0 {
      for k in 1..<8 {
        let t = k.to_double() * @math.PI / 16
        ring.push((r * (1 - @math.sin(t)), r * (1 - @math.cos(t))))
      }
    }
    ring.push((0.0, r))
    ring.push((-pad, r))
    tools.push(["Transform", Json(frame), prism(ring, high - low + 2 * pad)])
  }
  tools
}
