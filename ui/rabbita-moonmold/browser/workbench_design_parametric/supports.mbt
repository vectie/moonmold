///|
// Both workplanes and mate slots already carry a datum key. Reserve one
// namespace for canonical, typed names. Neither a coordinate nor a mesh
// index is a permissible substitute for a lost name.
#derive(Eq, FromJson, ToJson)
priv struct Support {
  reference : @brep.Reference
  role : @brep.Role
}

///|
fn Support::key(s : Support) -> String {
  "topo:" + Json(s).stringify()
}

///|
fn support(key : String) -> Support raise {
  guard key.has_prefix("topo:") else { fail("Expected a topology datum") }
  let s : Support = @json.from_json(@json.parse(key[5:].to_owned()))
  guard key == s.key() else { fail("Invalid topology datum") }
  s
}

///|
fn local_vec(p : @solid.Vec) -> V3 {
  vec(p.x, p.y, p.z)
}

///|
fn role_label(role : @brep.Role) -> String {
  match role {
    Planar => l("Plane", "平面")
    Cylindrical => l("Cylinder axis", "圆柱轴")
    Conical => l("Cone axis", "圆锥轴")
    Spherical => l("Sphere centre", "球心")
    Toroidal => l("Torus axis", "圆环轴")
    Swept => l("Tangent plane", "切平面")
    Tangent => l("Edge tangent", "边切线")
    ArcAxis => l("Arc axis", "圆弧轴")
    Point => l("Vertex", "顶点")
  }
}

///|
fn owner_label(r : @brep.Reference) -> String {
  r.owners.map(row => row.join(" + ")).join(" · ")
}

///|
fn anchor_label(key : String) -> String {
  if !key.has_prefix("topo:") {
    return key
  }
  let s = support(key) catch {
    _ => return l("Invalid support", "基准无效")
  }
  role_label(s.role) + " · " + owner_label(s.reference)
}

///|
fn resolved_pose(shape : Json, id : String, key : String) -> Pose raise {
  try {
    let s = support(key)
    let d = @scene.boundary(shape).datum(id, s.reference)
    guard d.role == s.role else { fail("Support type changed") }
    let f = d.frame
    {
      origin: local_vec(f.origin),
      x: local_vec(f.x),
      y: local_vec(f.y),
      z: local_vec(f.z),
    }
  } catch {
    err =>
      fail(
        l("Pick the support again", "请重新选择基准") +
        " · " +
        message(err),
      )
  }
}

///|
priv struct Resolved {
  shape : Json
  id : String
  key : String
  pose : Pose
}

///|
fn SectionCompiler::resolve(
  self : SectionCompiler,
  id : String,
  s : Section,
  shape : Json?,
) -> Resolved raise {
  guard shape is Some(body) else {
    fail("A topology workplane needs an earlier solid")
  }
  if self.supports.get(s.id) is Some(r) &&
    r.key == s.anchor &&
    r.id == id &&
    r.shape == body {
    return r
  }
  { shape: body, id, key: s.anchor, pose: resolved_pose(body, id, s.anchor), }
}

///|
fn SectionEditor::prefix(e : SectionEditor) -> (Json?, Array[MountPoint]) raise {
  if e.index == 0 {
    return (e.seed, seed_points(e.tree))
  }
  let g = { ..e.g, layers: e.g.layers[:e.index].to_owned(), }
  // Read frozen hits without committing the shorter history over the
  // active editor's last good result.
  let session = { ..e.compiler, }
  let (body, points) = compile_geometry(g, e.seed, e.tree, session~)
  (Some(body), points)
}
