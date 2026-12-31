///|
// The feature family is resolved on every layout. It can grow or shrink
// between configurations without leaving dangling references on a sheet.
#derive(ToJson)
priv struct HoleNote {
  key : String
  centre : Vec
  x : Double
  y : Double
  diameter : Double
  depth : Double
  pitch : Double?
  reference : @brep.Reference
}

///|
#derive(ToJson)
priv struct Schedule {
  material : String
  holes : Array[HoleNote]
  missing : Array[String]
  suggestions : Array[String]
}

///|
fn Design::schedule(d : Design, id : String) -> Schedule raise {
  let b = d.body(id)
  let base = b.bounds().0
  let material = if local_item(scene_objects(d.source), id)
    is { "material": String(m), .. } {
    m
  } else {
    "?"
  }
  let missing = []
  let suggestions = []
  let holes : Array[HoleNote] = []
  let effects = d.effects()
  let covered = Map([])
  for r in d.rims(id, all=effects) {
    guard r.face > 0 &&
      b.faces[r.face - 1].surface is Cylinder(f, _) &&
      f.z.z.abs() > 1 - 1.0e-8 &&
      effects.search_by(e => e.part == id && e.copy_key == r.copy_key)
      is Some(i) &&
      effects[i].depth_mm is Some(depth) else {
      missing.push(r.copy_key)
      continue
    }
    for n in effects[i].faces {
      covered[n - 1] = true
    }
    let delta = r.centre.sub(base)
    let pitch = holes
      .last()
      .bind(h => {
        if (delta.y - h.y).abs() < 1.0e-7 {
          Some((delta.x - h.x).abs())
        } else {
          None
        }
      })
    holes.push({
      key: r.copy_key,
      centre: r.centre,
      x: delta.x,
      y: delta.y,
      diameter: r.diameter_mm,
      depth,
      pitch,
      reference: b.bind(id, Face, r.face - 1),
    })
    if depth + 1.0e-7 < span_mm(b, 2) {
      suggestions.push("Section · " + r.copy_key)
    }
  }
  for i, face in b.faces {
    if face.surface is Cylinder(_, _) && !covered.contains(i) {
      suggestions.push("Review cylindrical face " + (i + 1).to_string())
    }
  }
  if !holes.is_empty() && holes.any(h => h.diameter < 0.03 * span_mm(b, 0)) {
    suggestions.push("Detail · small holes")
  }
  { material, holes, missing, suggestions, }
}

///|
fn Layout::schedule(
  l : Layout,
  table : Schedule,
  x : Double,
  y : Double,
  view : Placement,
  origin : Vec,
) -> Unit raise {
  let p = l.paper
  let count = table.holes.length()
  let h = 10.0 * count.to_double() + 31
  l.reserve(x, y, 137, h)
  p.box(x, y, 137, h)
  p.label(
    x + 3,
    y + 7,
    "MATERIAL  " +
    table.material +
    "   /   " +
    count.to_string() +
    (if count == 1 { " BORE" } else { " BORES" }),
    3.5,
  )
  p.label(x + 3, y + 16, "DATUM A   MIN X / Y   UNITS mm", 3)
  p.line(x, y + 20, x + 137, y + 20)
  for i, name in ["ID", "X", "Y", "DIA", "DEPTH", "PITCH"] {
    p.label(x + 3 + i.to_double() * 22, y + 27, name, 3)
  }
  for i, hole in table.holes {
    let row = y + 30 + i.to_double() * 10
    let number = (i + 1).to_string()
    p.line(x, row, x + 137, row)
    for
      j, label in [
        number,
        distance_text(hole.x),
        distance_text(hole.y),
        distance_text(hole.diameter),
        distance_text(hole.depth),
        hole.pitch.map(distance_text).unwrap_or("-"),
      ] {
      if label.length() > 10 {
        l.conflicts.push("Hole table · " + number)
      }
      p.label(x + 3 + j.to_double() * 22, row + 7, label, 3.1)
    }
    let q = view.project(hole.centre).sub(origin)
    let px = view.x + q.x * view.scale
    let py = view.y - q.y * view.scale
    p.line(px - 2, py, px + 2, py)
    p.line(px, py - 2, px, py + 2)
    p.label(px + 2, py - hole.diameter * view.scale / 2 - 2, number, 3)
  }
  if !table.missing.is_empty() || !table.suggestions.is_empty() {
    p.label(
      x,
      y + h + 6,
      "REVIEW   " +
      (table.missing.length() + table.suggestions.length()).to_string() +
      " ITEMS",
      3,
    )
    l.reserve(x, y + h + 1, 100, 6)
  }
}
