///|
// Anchor a cylindrical passage on the first named bore, in the assembled
// coordinate system. References are occurrence and feature keys, never indices.
#derive(FromJson, ToJson)
priv struct Passage {
  holes : Array[(String, String)]
  diameter : Double
  radial : Double
  allowance : Double
}

///|
priv struct Barrel {
  axis : Vec
  start : Vec
  end : Vec
  radius : Double
}

///|
fn barrel(b : @brep.Body, key : String) -> Barrel raise {
  let ids = []
  for i, f in b.faces {
    if f.sources.any(s => s.has_prefix(key + "/")) &&
      f.surface is Cylinder(_, _) {
      ids.push(i)
    }
  }
  guard ids.get(0) is Some(i) && b.faces[i].surface is Cylinder(f, r) else {
    fail("Missing cylindrical feature " + key)
  }
  let (status, _) = bore_effect(b, ids, {
    u: 0,
    v: 0,
    diameter: r * 2,
    depth: None,
    entry: Plain,
  })
  guard status == "complete" else { fail(key + " · " + status) }
  let mut lo = 1.0e100
  let mut hi = -1.0e100
  for j in ids {
    guard b.faces[j].surface is Cylinder(g, s) &&
      (s - r).abs() < 1.0e-7 &&
      f.z.cross(g.z).length() < 1.0e-7 &&
      g.origin.sub(f.origin).cross(f.z).length() < 1.0e-7 else {
      fail("Ambiguous bore " + key)
    }
    for ring in b.faces[j].loops {
      for side in ring {
        if b.edges[side.edge].curve is Arc(c, _, _, _) {
          let t = c.sub(f.origin).dot(f.z)
          lo = lo.min(t)
          hi = hi.max(t)
        }
      }
    }
  }
  guard hi > lo else { fail("Missing bore extent") }
  {
    axis: f.z,
    start: f.origin.add(f.z.scale(lo)),
    end: f.origin.add(f.z.scale(hi)),
    radius: r,
  }
}

///|
#derive(ToJson)
priv struct FitReport {
  start : Vec
  end : Vec
  grip_mm : Double
  minimum_radial_mm : Double
  residual_mm : Double
  layers : Array[Json]
}

///|
fn Passage::measure(
  p : Passage,
  body : (String) -> @brep.Body raise,
) -> FitReport raise {
  guard p.holes.length() >= 2 &&
    p.diameter > 0 &&
    p.radial >= 0 &&
    p.allowance >= 0 else {
    fail("Choose a pin, two through bores and nonnegative radial limits")
  }
  let layers : Array[Json] = []
  let mut low = 1.0e100
  let mut high = -1.0e100
  let mut minimum = 1.0e100
  let first = barrel(body(p.holes[0].0), p.holes[0].1)
  let z = first.axis
  let origin = first.start
  let seen = Map([])
  for i, (part, key) in p.holes {
    guard !seen.contains(part) else { fail("Repeated layer " + part) }
    seen[part] = true
    let q = if i == 0 { first } else { barrel(body(part), key) }
    guard q.axis.cross(z).length() < 1.0e-8 else {
      fail("Skew bore · " + part + " / " + key)
    }
    let delta = q.start.sub(origin)
    let offset = delta.cross(z).length()
    let a = delta.dot(z)
    let b = q.end.sub(origin).dot(z)
    low = low.min(a.min(b))
    high = high.max(a.max(b))
    let margin = q.radius - p.diameter / 2 - offset
    minimum = minimum.min(margin)
    layers.push({
      "part": part,
      "key": key,
      "diameter_mm": q.radius * 2,
      "offset_mm": offset,
      "radial_mm": margin,
      "length_mm": (b - a).abs(),
    })
  }
  let a = origin.add(z.scale(low))
  let b = origin.add(z.scale(high))
  let forward = barrel(body(p.holes[1].0), p.holes[1].1).start
    .sub(origin)
    .dot(z) >=
    0
  {
    start: if forward {
      a
    } else {
      b
    },
    end: if forward {
      b
    } else {
      a
    },
    grip_mm: high - low,
    minimum_radial_mm: minimum,
    residual_mm: minimum - p.allowance - p.radial,
    layers,
  }
}

///|
fn FitReport::check(r : FitReport) -> Unit raise {
  guard r.residual_mm >= -1.0e-8 else {
    fail(
      "Pin fit · radial shortfall " +
      (-r.residual_mm).to_string() +
      " mm · " +
      Json(r.layers).stringify(),
    )
  }
}

///|
fn Design::passage(d : Design, p : Passage) -> FitReport raise {
  p.measure(id => d.body(id))
}
