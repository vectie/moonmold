///|
// Witness is the nearest point on the outside wire of a supporting plane.
// Each planar opening is considered separately, including both ends.
#derive(ToJson)
priv struct Rim {
  part : String
  copy_key : String
  centre : Vec
  diameter_mm : Double
  edge_mm : Double?
  web_mm : Double?
  witness : Vec?
  face : Int32
}

///|
fn closest_on_wire(c : Vec, e : @brep.Curve) -> Vec? {
  match e {
    Line(a, b) => {
      let u = b.sub(a)
      guard u.length() > 1.0e-12 else { return None }
      Some(a.add(u.scale((c.sub(a).dot(u) / u.dot(u)).min(1).max(0))))
    }
    Arc(o, x, y, a) => {
      let delta = c.sub(o)
      let u = delta.dot(x)
      let w = delta.dot(y)
      let mut t = @math.atan2(w, u)
      if a < 0 && t > 0 {
        t -= 2 * @math.PI
      }
      if a > 0 && t < 0 {
        t += 2 * @math.PI
      }
      if a.abs() > 1.0e-12 && t.abs() <= a.abs() {
        Some(e.at(t / a))
      } else if c.sub(e.at(0)).length() < c.sub(e.at(1)).length() {
        Some(e.at(0))
      } else {
        Some(e.at(1))
      }
    }
    _ => None
  }
}

///|
fn Design::rims(
  d : Design,
  id : String,
  all? : Array[Effect],
) -> Array[Rim] raise {
  let b = d.body(id)
  let effects = match all {
    Some(rows) => rows
    None => d.effects()
  }
  let out = []
  for e in effects {
    guard e.part == id && e.status != "present" else { continue }
    let mut found = false
    let mut rim = Rim::{
      part: id,
      copy_key: e.copy_key,
      centre: v(0, 0, 0),
      diameter_mm: 0,
      edge_mm: None,
      web_mm: None,
      witness: None,
      face: 0,
    }
    let mut known = true
    let mut web_known = true
    for fi in e.faces {
      guard e.status == "complete" &&
        b.faces[fi - 1].surface is Cylinder(_, radius) else {
        continue
      }
      for wire in b.faces[fi - 1].loops {
        for side in wire {
          let arc = b.edges[side.edge]
          guard arc.curve is Arc(centre, _, _, _) else { continue }
          for j in arc.faces {
            let support = b.faces[j]
            guard support.surface is Plane(_, _) &&
              support.loops.search_by(r => r.any(u => u.edge == side.edge))
              is Some(k) &&
              k > 0 else {
              continue
            }
            found = true
            for i, ring in support.loops {
              if i == k {
                continue
              }
              for side_ref in ring {
                guard closest_on_wire(centre, b.edges[side_ref.edge].curve)
                  is Some(q) else {
                  if i == 0 {
                    known = false
                  } else {
                    web_known = false
                  }
                  continue
                }
                let gap = q.sub(centre).length() - radius
                if i == 0 && gap < rim.edge_mm.unwrap_or(1.0e100) {
                  rim = {
                    ..rim,
                    centre,
                    diameter_mm: 2 * radius,
                    face: fi,
                    edge_mm: Some(gap),
                    witness: Some(q),
                  }
                }
                if i != 0 && gap < rim.web_mm.unwrap_or(1.0e100) {
                  rim = { ..rim, web_mm: Some(gap), }
                }
              }
            }
          }
        }
      }
    }
    if !found || !known {
      rim = { ..rim, edge_mm: None, witness: None, }
    }
    if !web_known {
      rim = { ..rim, web_mm: None, }
    }
    if e.status != "no-boundary" {
      out.push(rim)
    }
  }
  out
}

///|
fn Design::survey_walls(d : Design, pull : Vec) -> Json raise {
  guard pull.length() > 1.0e-9 else { fail("Choose a tool direction") }
  let rows : Array[Json] = []
  for p in d.parts {
    if p.presentation {
      continue
    }
    let samples : Array[Json] = []
    let mut wall : Double? = None
    let mut radius : Double? = None
    for i, f in p.body.faces {
      match f.surface {
        Cylinder(_, r) | Sphere(_, r) | Torus(_, _, r) =>
          radius = Some(r.min(radius.unwrap_or(r)))
        _ => ()
      }
      let row : Json = try {
        let k = p.body.bind(p.id, Face, i)
        let q = p.body.probe(p.id, k, pull)
        if q.thickness_mm is Some(w) {
          wall = Some(w.min(wall.unwrap_or(w)))
        }
        {
          "face": i + 1,
          "key": Json(k),
          "point": Json(q.point),
          "tool_ray": Json(q.access),
          "wall_mm": Json(q.thickness_mm),
          "principal_per_mm": Json(q.principal_abs_per_mm),
        }
      } catch {
        err => { "face": i + 1, "unknown": err.to_string() }
      }
      samples.push(row)
    }
    rows.push({
      "part": p.id,
      "local_samples": Json(samples),
      "minimum_sample_mm": Json(wall),
      "minimum_analytic_radius_mm": Json(radius),
      "planar_openings": Json(d.rims(p.id)),
    })
  }
  {
    "scope": "planar rim distances, analytic radii and sampled normal walls",
    "global_minimum_certified": false,
    "tool_envelope_certified": false,
    "parts": Json(rows),
  }
}

///|
// The union of a round flat-ended tool translated along its own axis
// is another cylinder. Its two limiting end planes define the envelope.
fn Design::envelope(
  d : Design,
  a : Vec,
  b : Vec,
  radius : Double,
) -> Json raise {
  let delta = b.sub(a)
  guard delta.length() > 1.0e-8 && radius > 0 else {
    fail("Choose two distinct end planes and a positive radius")
  }
  let z = delta.unit()
  let y = z.cross(normal_x(z)).unit()
  let pose = @solid.Frame::{ origin: a, x: y.cross(z), y, z, }
  let tool = @brep.frustum("tool", radius, radius, delta.length())
    .body()
    .transform(pose)
  let results : Array[Json] = []
  let mut blocked = false
  let mut unknown = false
  for p in d.parts {
    guard !p.presentation else { continue }
    try {
      let gap = tool.clearance(p.body)
      if gap.contact != Separated {
        blocked = true
      }
      results.push({ "part": p.id, "result": Json(gap) })
    } catch {
      err => {
        unknown = true
        results.push({ "part": p.id, "unknown": err.to_string() })
      }
    }
  }
  guard !results.is_empty() else { fail("Choose a solid assembly") }
  {
    "scope": "axial cylinder",
    "from": Json(a),
    "to": Json(b),
    "radius_mm": radius,
    "state": if blocked {
      "contact"
    } else if unknown {
      "unknown"
    } else {
      "separated"
    },
    "parts": Json(results),
    "manufacturing_authority": false,
  }
}
