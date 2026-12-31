///|
fn Profile::corner(
  p : Profile,
  i : Int32,
  j : Int32,
  size : Double,
  rounded : Bool,
) -> Profile raise {
  guard i != j &&
    p.shape(i) is Line(a, b) &&
    p.shape(j) is Line(c, d) &&
    size > 0 else {
    fail("Select adjoining lines and a positive size")
  }
  let k = if a == c || a == d { a } else { b }
  guard (k == c || k == d) && !p.links.any(l => l.id == k) else {
    fail("Select a shared editable corner")
  }
  let first = if a == k { b } else { a }
  let last = if c == k { d } else { c }
  let origin = p.point(k)
  let u = p.point(first).sub(origin)
  let w = p.point(last).sub(origin)
  let cosine = u.unit().dot(w.unit())
  guard cosine.abs() < 1 - 1.0e-10 else { fail("Corner needs an angle") }
  let run = if rounded {
    size * ((1.0 + cosine) / (1.0 - cosine)).sqrt()
  } else {
    size
  }
  guard run < u.length() && run < w.length() else {
    fail("Corner exceeds an edge")
  }
  let (q, new_id) = p.add_point(origin.add(w.unit().scale(run)), snap=false)
  let points = q.points.map(row => {
    if row.0 == k {
      (k, origin.add(u.unit().scale(run)))
    } else {
      row
    }
  })
  let entities = q.plan.entities.copy()
  entities[j] = {
    ..entities[j],
    shape: if c == k {
      Line(new_id, d)
    } else {
      Line(c, new_id)
    },
  }
  let rules = q.plan.rules.map(r => {
    if r.kind is (Vertical | Horizontal) &&
      ((r.a == k && r.b == last) || (r.b == k && r.a == last)) {
      {
        ..r,
        a: if r.a == k {
          new_id
        } else {
          last
        },
        b: if r.b == k {
          new_id
        } else {
          last
        },
      }
    } else {
      r
    }
  })
  let result : Profile = { ..q, points, plan: { ..q.plan, entities, rules, }, }
  if !rounded {
    return result.entity(Line(k, new_id))
  }
  let rise = size * (1 - ((1.0 - cosine) / 2).sqrt())
  let arc = result.entity(
    Arc(k, new_id, if u.cross(w).z > 0 { rise } else { -rise }),
  )
  let id = result.plan.next
  let center = origin.add(
    u.unit().add(w.unit()).unit().scale((size * size + run * run).sqrt()),
  )
  let tangent : Array[@sketch.Rule] = []
  for edge in [i, j] {
    guard entities[edge].shape is Line(x, y) else { fail("Missing edge") }
    let start = arc.point(x)
    let side = arc.point(y).sub(start).cross(center.sub(start)).z
    tangent.push({
      kind: if side > 0 {
        TangentLeft
      } else {
        TangentRight
      },
      a: entities[edge].id,
      b: id,
      axis: 0,
      value: 0,
    })
  }
  { ..arc, plan: { ..arc.plan, rules: rules + tangent, }, }
}

///|
fn Profile::slot(p : Profile, i : Int32, r : Double) -> Profile raise {
  guard p.shape(i) is Line(a, b) && r > 0 else {
    fail("Choose a centerline and positive radius")
  }
  let x = p.point(a)
  let y = p.point(b)
  let offset = v(0, 0, 1).cross(y.sub(x).unit()).scale(r)
  let entities = p.plan.entities.copy()
  entities[i] = { ..entities[i], construction: true, }
  let base : Profile = { ..p, plan: { ..p.plan, entities, }, }
  let (q, h) = base.add_point(x.add(offset))
  let (s, k) = q.add_point(y.add(offset))
  let (t, m) = s.add_point(y.sub(offset))
  let (u, n) = t.add_point(x.sub(offset))
  u
  .entity(Line(h, k))
  .entity(Arc(k, m, r))
  .entity(Line(m, n))
  .entity(Arc(n, h, r))
}

///|
fn Profile::cut_circle(p : Profile, i : Int32, j : Int32) -> Profile raise {
  guard p.shape(i) is Circle(id, r) && p.shape(j) is Line(a, b) else {
    fail("Select a circle then a crossing line")
  }
  let center = p.point(id)
  let start = p.point(a)
  let dir = p.point(b).sub(start)
  let axis = dir.unit()
  let mid = center.sub(start).dot(axis)
  let offset = axis.cross(center.sub(start)).z
  guard offset.abs() < r else { fail("The line misses the circle") }
  let half = (r * r - offset * offset).sqrt()
  guard mid - half >= 0 && mid + half <= dir.length() else {
    fail("Both crossings must lie on the segment")
  }
  let (q, x) = p.add_point(start.add(axis.scale(mid - half)))
  let (s, y) = q.add_point(start.add(axis.scale(mid + half)))
  let entities = s.plan.entities.copy()
  entities[i] = { ..entities[i], shape: Arc(x, y, r + offset), }
  let free = s.plan.free.filter(f => f != Size(entities[i].id))
  { ..s, plan: { ..s.plan, entities, free, }, }
}

///|
fn Profile::infer_segment(p : Profile, previous : Int32) -> Profile raise {
  guard p.shape(previous) is Line(a, b) else { return p }
  let delta = p.point(b).sub(p.point(a))
  let tol = delta.length() * 0.015
  let kind : @sketch.Kind = if delta.x.abs() < tol {
    Vertical
  } else if delta.y.abs() < tol {
    Horizontal
  } else {
    return p
  }
  let rule : @sketch.Rule = { kind, a, b, axis: 0, value: 0, }
  { ..p, plan: { ..p.plan, rules: p.plan.rules + [rule], }, }
}

///|
fn Pad::dimension_anchor(p : Pad, r : @sketch.Rule) -> (Int32, Int32)? {
  guard r.kind is (Length | Diameter | Radius) &&
    p.layout.curves.search_by(pair => pair.0 == r.a) is Some(k) else {
    return None
  }
  let (x, y) = p.screen(p.layout.curves[k].1.at(0.5))
  Some((x, y - 18))
}

///|
fn Profile::reflect(p : Profile, i : Int32, j : Int32) -> Profile raise {
  guard i != j && p.shape(j) is Line(a, b) else {
    fail("Choose the geometry then its mirror line")
  }
  let origin = p.point(a)
  let u = p.point(b).sub(origin).unit()
  let kind = p.shape(i)
  if kind is (Ellipse(_, _, _) | Oval(_, _, _)) {
    guard (u.x * u.y).abs() < 1.0e-9 else {
      fail("Use a horizontal or vertical axis for an ellipse")
    }
  }
  p.copy_entity(i, Reflect(origin, u))
}

///|
// Straight stroke labels use a 3 by 3 grid. Each stroke is editable
// construction geometry, excluded from material regions.
fn Profile::lettering(
  p : Profile,
  origin : Vec,
  height : Double,
  text : String,
) -> Profile raise {
  let glyphs = [
    "6028 35", "602586 35", "2068", "601586", "2068 35", "206 35", "206854", "06 28 35",
    "02 17 68", "02576", "06 32 38", "068", "60428", "6082", "02860", "60253", "02860 48",
    "60253 48", "203586", "02 17", "0682", "072", "06482", "08 26", "04 24 47", "0268",
    "02860", "17", "025368", "02586 35", "035 28", "203586", "206853", "026", "02860 35",
    "862035",
  ]
  guard height > 0 && !text.trim().is_empty() else {
    fail("Enter a label and a positive height")
  }
  let mut model = p
  for i, ch in text.to_upper().to_array() {
    if ch == ' ' {
      continue
    }
    let n = ch.to_int()
    let index = if n >= 65 && n <= 90 {
      n - 65
    } else if n >= 48 && n <= 57 {
      n - 48 + 26
    } else {
      fail("Use A–Z, 0–9 and spaces")
    }
    for stroke in glyphs[index].split(" ") {
      let mut prior = -1
      for mark in stroke.to_owned().to_array() {
        let k = mark.to_int() - 48
        let pt = origin.add(
          v((3 * i + k % 3).to_double(), (2 - k / 3).to_double(), 0).scale(
            height / 2,
          ),
        )
        let (next, id) = model.add_point(pt)
        model = if prior < 0 {
          next
        } else {
          next.entity(Line(prior, id), construction=true)
        }
        prior = id
      }
    }
  }
  model
}
