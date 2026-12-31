///|
#derive(ToJson)
priv struct Effect {
  part : String
  feature : String
  copy_key : String
  status : String
  faces : Array[Int32]
  depth_mm : Double?
}

///|
fn Series::count(r : Series) -> Int32 {
  if r.columns < 1 || r.rows < 1 || r.columns > 128 / r.rows {
    return 0
  }
  match r.kind {
    0 => r.rows * r.columns
    1 | 3 | 5 => r.columns
    _ => 1
  }
}

///|
// A complete cylindrical wall has two closed rims. Split charts share
// internal edges, which must not contribute to either rim.
fn bore_effect(
  b : @brep.Body,
  faces : Array[Int32],
  h : @brep.Hole,
) -> (String, Double?) {
  let walls = faces.filter(i => {
    b.faces[i].surface is Cylinder(_, r) &&
    (2.0 * r - h.diameter).abs() < 1.0e-7
  })
  guard walls.get(0) is Some(first) &&
    b.faces[first].surface is Cylinder(axis, _) else {
    return (if faces.is_empty() { "missing" } else { "changed-wall" }, None)
  }
  let levels : Array[Double] = []
  let sweeps : Array[Double] = []
  let openings : Array[Bool] = []
  for i in walls {
    for wire in b.faces[i].loops {
      for u in wire {
        let edge = b.edges[u.edge]
        if edge.faces.all(j => walls.contains(j)) {
          continue
        }
        guard edge.curve is Arc(c, _, _, angle) else {
          return ("breakout", None)
        }
        let height = c.sub(axis.origin).dot(axis.z)
        let k = levels
          .search_by(n => (n - height).abs() < 1.0e-7)
          .unwrap_or(levels.length())
        if k == levels.length() {
          levels.push(height)
          sweeps.push(0)
          openings.push(false)
        }
        sweeps[k] = sweeps[k] + angle.abs()
        for j in edge.faces {
          if !walls.contains(j) &&
            b.faces[j].loops.any(w => w.any(edge_use => edge_use.edge == u.edge)) {
            let rings = b.faces[j].loops
            if rings.length() > 1 &&
              !rings[0].any(edge_use => edge_use.edge == u.edge) {
              openings[k] = true
            }
          }
        }
      }
    }
  }
  guard levels.length() == 2 &&
    sweeps.all(a => (a - 2.0 * @math.PI).abs() < 1.0e-6) else {
    return ("breakout", None)
  }
  let depth = (levels[0] - levels[1]).abs()
  if h.depth is Some(n) {
    if (n - depth).abs() > 1.0e-6 || openings.all(x => x) {
      return ("changed-depth", Some(depth))
    }
  } else if !openings.all(x => x) {
    return ("closed-exit", Some(depth))
  }
  ("complete", Some(depth))
}

///|
fn Design::effects(d : Design) -> Array[Effect] {
  let t = d.timeline
  let result = []
  for p in d.parts {
    let id = d.definition_id(p.id)
    for j, f in t.steps {
      if j >= t.cursor || !f.enabled || f.part != id {
        continue
      }
      let (count, hole) = match f.op {
        Direct(_, Drill(h)) if h.entry is Plain => (1, Some(h))
        Row(_, r) if r.entry is Plain =>
          (
            if r.style == 3 {
              2
            } else {
              r.count
            },
            Some({
              u: 0,
              v: 0,
              diameter: r.diameter,
              depth: None,
              entry: Plain,
            }),
          )
        Repeat(r) => {
          let drill = if r.mode == Subtract &&
            r.features is [key] &&
            t.steps.search_by(g => g.part == r.source && g.id == key) is Some(s) &&
            t.steps[s].op is Direct(_, Drill(h)) &&
            h.entry is Plain {
            Some(h)
          } else {
            None
          }
          (r.count(), drill)
        }
        _ => continue
      }
      for k in 0..<count {
        let copy_key = if f.op is Repeat(r) {
          r.copy_key(f.id, k)
        } else if f.op is Row(_, _) {
          f.id + "-hole-" + k.to_string()
        } else {
          f.id
        }
        let indices = []
        for index, face in p.body.faces {
          if face.sources.any(s => s.has_prefix(copy_key + "/")) {
            indices.push(index)
          }
        }
        let (status, depth_mm) = if hole is Some(h) {
          bore_effect(p.body, indices, h)
        } else {
          (if indices.is_empty() { "no-boundary" } else { "present" }, None)
        }
        result.push(Effect::{
          part: p.id,
          feature: f.id,
          copy_key,
          status,
          faces: indices.map(i => i + 1),
          depth_mm,
        })
      }
    }
  }
  result
}

///|
fn Effect::review(e : Effect) -> Bool {
  e.status != "complete" && e.status != "present"
}

///|
fn check_planar_wall(b : @brep.Body, key : String, mm : Double) -> Unit raise {
  let mut seen = 0
  for face in b.faces {
    for tag in face.sources {
      guard tag.has_prefix(key + "/inner/") || tag.has_prefix(key + "/outer/") else {
        continue
      }
      let source = tag[key.length() + 7:].to_owned()
      guard face.surface is Plane(p, n) &&
        b.faces.any(f => {
          f.sources.contains(source) &&
          f.surface is Plane(q, m) &&
          n.unit().cross(m.unit()).length() < 1.0e-7 &&
          (p.sub(q).dot(n.unit()).abs() - mm).abs() < 1.0e-6
        }) else {
        fail(tag + " · verify planar wall offset")
      }
      seen += 1
    }
  }
  guard seen > 0 else { fail("No matching planar walls for " + key) }
}

///|
fn check_round_radius(b : @brep.Body, key : String, mm : Double) -> Unit raise {
  let mut seen = 0
  for face in b.faces {
    if face.sources.any(s => {
        s.has_prefix(key + "/edge/") ||
        s.has_prefix(key + "/rim/") ||
        s.has_prefix(key + "/round/")
      }) {
      let radius = match face.surface {
        Cylinder(_, r) | Torus(_, _, r) | Sphere(_, r) => r
        _ => fail("Check non-analytic round " + key)
      }
      guard (mm - radius).abs() < 1.0e-6 else { fail("Check radius of " + key) }
      seen += 1
    }
  }
  guard seen > 0 else { fail("No matching round for " + key) }
}
