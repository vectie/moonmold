///|
/// Nominal face controls for design review. The zone is a total width in
/// millimetres. Angularity carries its basic acute angle in degrees.
#derive(Eq, FromJson, ToJson)
pub(all) enum SurfaceRule {
  Profile
  Flatness
  Cylindricity
  Parallelism
  Perpendicularity
  Angularity(Double)
}

///|
#derive(Eq, FromJson, ToJson)
pub(all) struct SurfaceControl {
  object : String
  face : @brep.Reference
  rule : SurfaceRule
  zone_mm : Double
  datum : @brep.Reference?
}

///|
pub fn SurfaceRule::name(rule : SurfaceRule) -> String {
  match rule {
    Profile => "Profile"
    Flatness => "Flatness"
    Cylindricity => "Cylindricity"
    Parallelism => "Parallelism"
    Perpendicularity => "Perpendicularity"
    Angularity(_) => "Angularity"
  }
}

///|
fn SurfaceRule::angle(rule : SurfaceRule) -> Double? {
  match rule {
    Parallelism => Some(0)
    Perpendicularity => Some(90)
    Angularity(deg) => Some(deg)
    _ => None
  }
}

///|
fn read_controls(value : Json) -> Array[SurfaceControl] raise {
  let entries : Array[SurfaceControl] = @json.from_json(value)
  guard Json(entries) == value else {
    fail("Unexpected surface control fields")
  }
  for c in entries {
    guard valid_id(c.object) &&
      c.zone_mm.is_finite() &&
      c.zone_mm > 0 &&
      c.zone_mm / 2 > 0 else {
      fail("Invalid tolerance zone")
    }
    if c.rule is Angularity(a) {
      guard a > 0 && a < 90 else { fail("Invalid basic angle") }
    }
    guard (c.rule.angle() is Some(_)) == (c.datum is Some(_)) else {
      fail("Check control datum")
    }
    for r in [Some(c.face), c.datum] {
      if r is Some(f) {
        guard f.kind is Face && f.occurrence == "part" else {
          fail("Choose a face reference")
        }
      }
    }
  }
  entries
}

///|
// A planar loft wall can be represented by a rational net. A single
// tangent or three corners cannot establish that the entire net is flat.
fn plane_direction(face : @brep.Face) -> Vec? {
  match face.surface {
    Plane(_, normal) => Some(normal.unit())
    Spline(s) => {
      let origin = s.net[0][0].point
      let mut axis = v(0, 0, 0)
      for row in s.net {
        for p in row {
          let d = p.point.sub(origin)
          if d.length() > axis.length() {
            axis = d
          }
        }
      }
      guard axis.length() > 1.0e-7 else { return None }
      let x = axis.unit()
      let mut normal = v(0, 0, 0)
      for row in s.net {
        for p in row {
          let d = x.cross(p.point.sub(origin))
          if d.length() > normal.length() {
            normal = d
          }
        }
      }
      guard normal.length() > 1.0e-7 else { return None }
      let n = normal.unit()
      for row in s.net {
        for p in row {
          guard p.point.sub(origin).dot(n).abs() <= 1.0e-7 else { return None }
        }
      }
      Some(n)
    }
    _ => None
  }
}

///|
priv struct ResolvedControl {
  source : SurfaceControl
  target : Int32
  members : Array[Int32]
  reference : Int32?
  datum_label : String?
  angle : Double?
}

///|
fn resolve_controls(
  controls : Array[SurfaceControl],
  objects : Array[String],
  bodies : Array[@brep.Body],
  issues : Map[Int32, String],
) -> Map[String, Array[ResolvedControl]] raise {
  let groups = Map([])
  let datums = Map([])
  let seen = Map([])
  for i, c in controls {
    guard objects.search_by(id => id == c.object) is Some(part) else {
      issues[i] = "part"
      continue
    }
    let body = bodies[part]
    let target = body.locate("part", c.face) catch {
      _ => {
        issues[i] = "target"
        continue
      }
    }
    let face = body.faces[target]
    let mut reference = None
    let mut datum_label = None
    let mut angle = None
    if c.rule is Cylindricity {
      guard face.surface is Cylinder(_, _) else {
        issues[i] = "cylinder"
        continue
      }
    } else if !(c.rule is Profile) {
      guard plane_direction(face) is Some(n) else {
        issues[i] = "plane"
        continue
      }
      if c.datum is Some(d) && c.rule.angle() is Some(wanted) {
        let j = body.locate("part", d) catch {
          _ => {
            issues[i] = "datum"
            continue
          }
        }
        guard j != target && plane_direction(body.faces[j]) is Some(z) else {
          issues[i] = "datum"
          continue
        }
        let actual = plane_angle(n, z)
        guard (wanted - actual).abs() <= 1.0e-7 else {
          issues[i] = "angle"
          continue
        }
        angle = Some(actual)
        reference = Some(j)
        let names = datums.get(part).unwrap_or([])
        if !names.contains(j) {
          names.push(j)
        }
        datums[part] = names
        let k = names.search_by(a => a == j).unwrap()
        datum_label = Some("D" + (k + 1).to_string())
      }
    }
    let members = if c.rule is Cylindricity {
      cylinder_faces(body, target)
    } else {
      [target]
    }
    let key = (part, members[0], c.rule.name(), reference)
    guard !seen.contains(key) else { fail("Duplicate surface control") }
    seen[key] = true
    let group = groups.get(c.object).unwrap_or([])
    group.push({ source: c, target, members, reference, datum_label, angle, })
    groups[c.object] = group
  }
  groups
}

///|
fn plane_angle(n : Vec, z : Vec) -> Double {
  @math.atan2(n.cross(z).length(), n.dot(z).abs()) * 180 / @math.PI
}

///|
/// Read the nominal acute angle from the current model. The calling
/// editor must commit a specific angle, never a live measurement.
pub fn DrawingReview::basic_angle(
  r : DrawingReview,
  object : String,
  face : @brep.Reference,
  datum : @brep.Reference,
) -> Double raise {
  guard r.objects.search_by(id => id == object) is Some(i) &&
    face.kind is Face &&
    datum.kind is Face else {
    fail("Choose a face reference")
  }
  let body = r.bodies[i]
  let a = body.locate("part", face)
  let b = body.locate("part", datum)
  guard plane_direction(body.faces[a]) is Some(n) else { fail("Control plane") }
  guard a != b && plane_direction(body.faces[b]) is Some(z) else {
    fail("Control datum")
  }
  plane_angle(n, z)
}

///|
// A cylindrical surface can cross the periodic seam. Follow shared
// edges only, so disconnected bores on the same axis stay separate.
fn cylinder_faces(body : @brep.Body, start : Int32) -> Array[Int32] {
  let seed = body.faces[start]
  guard seed.surface is Cylinder(frame, radius) else { return [start] }
  let members = [start]
  let visited = Map([])
  let mut i = 0
  while i < members.length() {
    let current = body.faces[members[i]]
    i += 1
    for loop_ in current.loops {
      for edge in loop_ {
        for j in body.edges[edge.edge].faces {
          if j == start || visited.contains(j) {
            continue
          }
          visited[j] = true
          let f = body.faces[j]
          if f.surface is Cylinder(g, r) &&
            f.positive == seed.positive &&
            (r - radius).abs() <= 1.0e-7 &&
            g.z.cross(frame.z).length() <= 1.0e-12 &&
            g.origin.sub(frame.origin).cross(frame.z).length() <= 1.0e-7 {
            members.push(j)
          }
        }
      }
    }
  }
  members.sort()
  members
}
