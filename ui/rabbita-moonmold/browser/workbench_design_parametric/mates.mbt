///|
// Column vectors in a right-handed frame. Composition is parent after child.
#derive(Eq, FromJson, ToJson)
priv struct V3 {
  x : Double
  y : Double
  z : Double
}

///|
fn vec(x : Double, y : Double, z : Double) -> V3 {
  { x, y, z, }
}

///|
fn V3::plus(a : V3, b : V3) -> V3 {
  vec(a.x + b.x, a.y + b.y, a.z + b.z)
}

///|
fn V3::times(a : V3, s : Double) -> V3 {
  vec(a.x * s, a.y * s, a.z * s)
}

///|
fn V3::dot(a : V3, b : V3) -> Double {
  a.x * b.x + a.y * b.y + a.z * b.z
}

///|
fn V3::cross(a : V3, b : V3) -> V3 {
  vec(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x)
}

///|
fn V3::valid(a : V3) -> Bool {
  [a.x, a.y, a.z].iter().all(n => n.abs() <= 2000000)
}

///|
#derive(Eq, FromJson, ToJson)
priv struct Pose {
  origin : V3
  x : V3
  y : V3
  z : V3
}

///|
fn identity() -> Pose {
  { origin: vec(0, 0, 0), x: vec(1, 0, 0), y: vec(0, 1, 0), z: vec(0, 0, 1), }
}

///|
fn Pose::rotate(a : Pose, p : V3) -> V3 {
  a.x.times(p.x).plus(a.y.times(p.y)).plus(a.z.times(p.z))
}

///|
fn Pose::point(a : Pose, p : V3) -> V3 {
  a.origin.plus(a.rotate(p))
}

///|
fn Pose::compose(a : Pose, b : Pose) -> Pose {
  {
    origin: a.point(b.origin),
    x: a.rotate(b.x),
    y: a.rotate(b.y),
    z: a.rotate(b.z),
  }
}

///|
fn Pose::inverse(a : Pose) -> Pose {
  fn row(v : V3) -> V3 {
    vec(a.x.dot(v), a.y.dot(v), a.z.dot(v))
  }
  let i = identity()
  { origin: row(a.origin).times(-1), x: row(i.x), y: row(i.y), z: row(i.z), }
}

///|
#derive(FromJson, ToJson)
priv enum Joint {
  Fixed
  Coincident
  Concentric
  Parallel
  Perpendicular
  Distance(Double)
  Angle(Double)
  Revolute(Double, Double, Double)
  Slider(Double, Double, Double)
}

///|
#derive(FromJson, ToJson)
priv enum SizeDrive {
  Independent
  Follow(String, String, Double, Double)
}

///|
#derive(FromJson, ToJson)
priv struct Coupling {
  parent : String
  source : String
  target : String
  joint : Joint
  offset : V3
  clocking : Double
  size : SizeDrive
}

///|
#derive(FromJson, ToJson)
priv enum Placement {
  Ground
  Attach(Coupling)
  Release
}

///|
#derive(FromJson, ToJson)
priv struct MateEdit {
  kind : String
  id : String
  placement : Placement
}

///|
priv struct Component {
  peers : Map[String, Peer]
  grouped : Bool
  seed : Json?
  geometry : Geometry?
  id : String
  name : String
  pose : Pose
  tree : Tree?
}

///|
fn Component::extent(c : Component) -> V3 {
  match c.tree {
    Some({ base: Box(w, d, h), .. }) => vec(w, d, h)
    Some({ base: Cylinder(d, _, h, _), .. }) => vec(d, d, h)
    None => vec(0, 0, 0)
  }
}

///|
fn Component::centre(c : Component) -> V3 {
  let e = c.extent()
  if c.tree is Some({ base: Cylinder(_, _, _, _), .. }) {
    vec(0, 0, e.z / 2)
  } else {
    e.times(0.5)
  }
}

///|
priv struct MountPoint {
  key : String
  label : String
  frame : Pose
}

///|
fn Component::base_shape(c : Component) -> Json? raise {
  if c.tree is Some(t) {
    Some(build(t))
  } else {
    c.seed
  }
}

///|
fn Component::shape(c : Component) -> Json raise {
  let seed = c.base_shape()
  if c.geometry is Some(g) {
    return compile_geometry(
        g,
        seed,
        c.tree,
        session=SectionCompiler::new(peers=c.peers),
      ).0
  }
  guard seed is Some(shape) else { fail("Missing support geometry") }
  shape
}

///|
fn Component::anchors(c : Component) -> Array[MountPoint] raise {
  let out = c.stock_anchors()
  if c.geometry is Some(g) {
    if g.layers.any(s => {
        s.drawing is Some(_) ||
        s.links is Some(_) ||
        s.anchor.has_prefix("topo:")
      }) {
      return compile_geometry(
          g,
          c.base_shape(),
          c.tree,
          session=SectionCompiler::new(peers=c.peers),
        ).1
    }
    for s in g.layers {
      out.append(s.datums(section_frame(s, out)))
    }
  }
  out
}

///|
fn Component::stock_anchors(c : Component) -> Array[MountPoint] raise {
  let i = identity()
  let out : Array[MountPoint] = [
    { key: "origin", label: l("Local origin", "局部原点"), frame: i, },
  ]
  guard c.tree is Some(t) else { return out }
  let centre = c.centre()
  let e = c.extent()
  let axes = [i.x, i.y, i.z]
  for k, a in ["X", "Y", "Z"] {
    let u = axes[(k + 1) % 3]
    let n = axes[k]
    let mid : Pose = { origin: centre, x: u, y: n.cross(u), z: n, }
    out.push({ key: a, label: a + l(" centre axis", " 中心轴"), frame: mid, })
    if k != 2 && t.base is Cylinder(_, _, _, _) {
      continue
    }
    for (prefix, sign) in [("+", 1.0), ("-", -1.0)] {
      let z = n.times(sign)
      out.push({
        key: prefix + a,
        label: prefix + a + l(" face", " 面"),
        frame: {
          origin: centre.plus(z.times(e.dot(n) / 2)),
          x: u,
          y: z.cross(u),
          z,
        },
      })
    }
  }
  for f in t.steps {
    guard f.enabled && sketch(f.operation) is Some(s) else { continue }
    let p = plane(t.base, s.face)
    let u = axes[(p.axis + 1) % 3]
    let v = axes[(p.axis + 2) % 3]
    let z = axes[p.axis].times(if p.positive { 1 } else { -1 })
    for j, pos in placements(p, s) {
      let origin = centre
        .plus(z.times(p.span / 2))
        .plus(u.times(pos.u - p.width / 2))
        .plus(v.times(pos.v - p.height / 2))
      let x = u.times(@math.cos(pos.angle)).plus(v.times(@math.sin(pos.angle)))
      let key = f.id.to_string() + ":" + j.to_string()
      let label = f.id.to_string() +
        " · " +
        name(f.operation) +
        " #" +
        (j + 1).to_string() +
        " · " +
        s.face
      let frame : Pose = { origin, x, y: z.cross(x), z, }
      out.push({ key, label, frame, })
      if f.operation is Through(_) {
        out.push({
          key: key + ":mid",
          label: l("Mid · ", "中点 · ") + label,
          frame: { ..frame, origin: origin.plus(z.times(-p.span / 2)), },
        })
      }
    }
  }
  out
}

///|
fn Component::mount_point(c : Component, key : String) -> Pose raise {
  if key.has_prefix("topo:") {
    return resolved_pose(c.shape(), c.id, key)
  }
  let points = if key.has_prefix("g") { c.anchors() } else { c.stock_anchors() }
  for a in points {
    if a.key == key {
      return a.frame
    }
  }
  fail(
    "Constraint · " +
    c.name +
    l(
      " · Missing datum. Edit or release its mate.", " · 基准丢失，请修改或解除配合。",
    ),
  )
}

///|
fn Joint::travel(j : Joint) -> (Double, Double, Double)? {
  match j {
    Revolute(a, b, x) | Slider(a, b, x) => Some((a, b, x))
    _ => None
  }
}

///|
fn Coupling::transform(m : Coupling) -> Pose raise {
  let j = m.joint
  if j.travel() is Some((a, b, x)) {
    let span = if j is Revolute(_, _, _) { 360.0 } else { 2000000.0 }
    guard a < b && a.abs() <= span && b.abs() <= span && x >= a && x <= b else {
      fail(
        "Constraint · " +
        l(
          "Check limits and joint position.", "请检查上下限和关节位置。",
        ),
      )
    }
  }
  let tilt = match j {
    Coincident | Distance(_) => 180.0
    Perpendicular => 90.0
    Angle(x) => x
    _ => 0.0
  }
  let spin = match j {
    Revolute(_, _, x) => x
    _ => m.clocking
  }
  let gap = match j {
    Distance(d) | Slider(_, _, d) => d
    _ => m.offset.z
  }
  guard m.offset.valid() &&
    tilt.abs() <= 360 &&
    m.clocking.abs() <= 360 &&
    gap.abs() <= 2000000 &&
    (!(j is (Coincident | Distance(_) | Slider(_, _, _))) || m.offset.z == 0) &&
    (
      !(j is (Revolute(_, _, _) | Concentric | Slider(_, _, _))) ||
      (m.offset.x == 0 && m.offset.y == 0)
    ) &&
    (!(j is Revolute(_, _, _)) || m.clocking == 0) else {
    fail(
      "Constraint · " +
      l("Check mate offsets and angles.", "请核对配合偏移与角度。"),
    )
  }
  // Preserve exact orthogonal bases at cardinal angles.
  fn trig(d : Double) -> (Double, Double) {
    if d == 0 || d.abs() == 360 {
      (1, 0)
    } else if d.abs() == 180 {
      (-1, 0)
    } else if d == 90 || d == -270 {
      (0, 1)
    } else if d == -90 || d == 270 {
      (0, -1)
    } else {
      let r = d * @math.PI / 180
      (@math.cos(r), @math.sin(r))
    }
  }
  let (c, s) = trig(spin)
  let (ct, st) = trig(tilt)
  let x = vec(c, s, 0)
  let y = vec(-s * ct, c * ct, st)
  { origin: { ..m.offset, z: gap, }, x, y, z: x.cross(y), }
}

///|
fn Component::driven(
  c : Component,
  parent : Component,
  size : SizeDrive,
) -> Component raise {
  guard size is Follow(source, target, ratio, extra) else { return c }
  guard c.tree is Some(t) &&
    parent.tree is Some(p) &&
    ratio > 0 &&
    ratio <= 2000000 &&
    extra.abs() <= 2000000 else {
    fail(
      "Constraint · " +
      l("Choose a valid size link.", "请选择有效的尺寸联动。"),
    )
  }
  let dims = dimensions(p)
  guard dims.search_by(d => d.key == source && !d.key.contains(".")) is Some(k) &&
    !t.rules.any(r => drivers(r).contains(target)) else {
    fail(
      "Constraint · " +
      l(
        "Use an independent stock dimension.", "请选择独立的基体尺寸。",
      ),
    )
  }
  let x = dims[k].value * ratio + extra
  let base = resize(t.base, { op: target, args: [x], })
  let updated = solve({ ..t, base, }, previous=Some(t))
  ignore(build(updated))
  { ..c, tree: Some(updated), }
}

///|
// One incoming locator per occurrence. Always start from named local frames,
// so repeated changes do not accumulate incremental transforms.
fn resolve_mates(
  parts : Array[Component],
  mates : Array[MateEdit],
) -> Array[Component] raise {
  let solved = parts.copy()
  let index : Map[String, Int32] = Map([])
  let incoming : Map[String, Placement] = Map([])
  for i, c in parts {
    index[c.id] = i
  }
  for a in mates {
    guard a.kind == "mate" &&
      index.contains(a.id) &&
      !parts[index[a.id]].grouped &&
      !incoming.contains(a.id) &&
      !(a.placement is Release) else {
      fail(
        "Constraint · " +
        l(
          "Missing part or duplicate mate. Release it first.", "零件缺失或配合重复，请先解除配合。",
        ),
      )
    }
    incoming[a.id] = a.placement
  }
  let visited : Map[String, Bool] = Map([])
  fn visit(id : String) -> Component raise {
    guard index.get(id) is Some(i) else {
      fail(
        "Constraint · " +
        l("Choose an available parent.", "请重新选择父零件。"),
      )
    }
    if visited.get(id) is Some(done) {
      guard done else {
        fail(
          "Constraint · " +
          l(
            "Mate cycle. Choose a different parent.", "配合循环，请选择其他父零件。",
          ),
        )
      }
      return solved[i]
    }
    visited[id] = false
    let mut c = parts[i]
    let peers : Map[String, Peer] = Map([])
    if c.geometry is Some(g) {
      for dep in g.dependencies() {
        guard index.contains(dep) else { fail("Missing part · " + dep) }
        guard visited.get(dep) != Some(false) else {
          fail("Circular geometry dependency · " + id + " → " + dep)
        }
        let source = visit(dep)
        peers[dep] = { shape: source.shape(), pose: source.pose, }
      }
    }
    fn at(pose : Pose) -> Map[String, Peer] {
      let result = Map([])
      for k, peer in peers {
        result[k] = { ..peer, pose: pose.inverse().compose(peer.pose), }
      }
      result
    }
    c = { ..c, peers: at(c.pose), }
    if incoming.get(id) is Some(Attach(m)) {
      let p = visit(m.parent)
      guard !p.grouped else { fail("Choose an independent mate parent") }
      c = c.driven(p, m.size)
      let target = c.mount_point(m.target)
      let pose = p.pose
        .compose(p.mount_point(m.source))
        .compose(m.transform())
        .compose(target.inverse())
      guard pose.origin.valid() else {
        fail(
          "Constraint · " +
          l("Placement out of range.", "放置位置超出范围。"),
        )
      }
      c = { ..c, pose, peers: at(pose), }
      if !peers.is_empty() && c.mount_point(m.target) != target {
        fail("The mate drives its own datum. Choose a stock datum")
      }
    }
    solved[i] = c
    visited[id] = true
    solved[i]
  }
  for a in mates {
    ignore(visit(a.id))
  }
  for part in parts {
    if part.geometry is Some(g) && !g.dependencies().is_empty() {
      ignore(visit(part.id))
    }
  }
  solved
}
