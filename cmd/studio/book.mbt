///|
#derive(FromJson, ToJson)
priv struct Book {
  sheets : Array[Leaf]
  revision : Int32
}

///|
#derive(FromJson, ToJson)
priv struct Leaf {
  title : String
  part : String?
  views : Array[Placement]
  marks : Array[Mark]
}

///|
#derive(FromJson, ToJson)
priv struct Placement {
  direction : Int32
  x : Double
  y : Double
  scale : Double
}

///|
#derive(FromJson, ToJson)
priv struct Mark {
  x : Double
  y : Double
  view : Int32
  item : Symbol
}

///|
#derive(FromJson, ToJson)
priv enum Symbol {
  HoleTable
  BoreViews
  Note(String)
  Balloon(@brep.Reference)
  Leader(@brep.Reference, String)
  Center(@brep.Reference)
  Size(@brep.Reference, @brep.Reference, Bool)
  ListParts
  Section(@brep.Reference, Double)
  Detail(@brep.Reference)
  Control(@brep.Reference, @brep.Reference?, Double)
}

///|
fn Placement::project(a : Placement, p : Vec) -> Vec {
  match a.direction {
    0 => p
    1 => v(p.x, p.z, -p.y)
    2 => v(p.y, p.z, p.x)
    _ =>
      v(
        (p.x + p.y) / 2.0.sqrt(),
        (-p.x + p.y + 2 * p.z) / 6.0.sqrt(),
        (p.x - p.y + p.z) / 3.0.sqrt(),
      )
  }
}

///|
priv struct Area {
  x : Double
  y : Double
  right : Double
  bottom : Double
}

///|
priv struct Layout {
  paper : @scene.Paper
  areas : Array[Area]
  conflicts : Array[String]
}

///|
fn Layout::reserve(
  l : Layout,
  x : Double,
  y : Double,
  w : Double,
  h : Double,
) -> Unit {
  let n = (l.areas.length() + 1).to_string()
  if x < 8 || y < 8 || x + w > 412 || y + h > 263 {
    l.conflicts.push("Margin " + n)
  }
  for i, a in l.areas {
    if x < a.right + 1 && x + w + 1 > a.x && y < a.bottom + 1 && y + h + 1 > a.y {
      l.conflicts.push("Clash " + (i + 1).to_string() + " / " + n)
    }
  }
  l.areas.push({ x, y, right: x + w, bottom: y + h, })
}

///|
fn Leaf::components(leaf : Leaf, d : Design) -> Array[Part] raise {
  let parts = d.parts.filter(p => {
    !p.presentation && (leaf.part is None || leaf.part == Some(p.id))
  })
  guard !parts.is_empty() else { fail("Choose an engineering component") }
  parts
}

///|
fn Placement::extent(
  a : Placement,
  parts : Array[Part],
) -> (Vec, Double, Double) raise {
  guard a.scale > 0 && a.direction >= 0 && a.direction <= 3 else {
    fail("Check view scale and direction")
  }
  let mut x = 1.0e300
  let mut y = 1.0e300
  let mut u = -1.0e300
  let mut w = -1.0e300
  for part in parts {
    for vertex in part.view.mesh.vertices {
      let q = a.project(vertex)
      x = x.min(q.x)
      y = y.min(q.y)
      u = u.max(q.x)
      w = w.max(q.y)
    }
  }
  guard u > x && w > y else { fail("No drawing extent") }
  (v((x + u) / 2, (y + w) / 2, 0), u - x, w - y)
}

///|
fn template(d : Design, part : String?, detail : Bool) -> Leaf raise {
  let leaf : Leaf = {
    title: part.unwrap_or("Assembly"),
    part,
    views: [],
    marks: [],
  }
  let parts = leaf.components(d)
  let positions : Array[(Int32, Double, Double)] = if detail {
    [(1, 210, 132)]
  } else {
    [(0, 108, 71), (1, 108, 195), (2, 305, 195), (3, 305, 71)]
  }
  let mut scale = 1000.0
  for (direction, x, y) in positions {
    let a : Placement = { direction, x, y, scale: 1, }
    let (_, w, h) = a.extent(parts)
    scale = scale
      .min((if detail { 360.0 } else { 165.0 }) / w)
      .min((if detail { 220.0 } else { 94.0 }) / h)
    leaf.views.push(a)
  }
  let standard = if scale >= 1 {
    scale.floor()
  } else {
    1.0 / (1.0 / scale).ceil()
  }
  { ..leaf, views: leaf.views.map(a => { ..a, scale: standard, }), }
}

///|
fn Leaf::layout(
  leaf : Leaf,
  d : Design,
  number : Int32,
  total : Int32,
  rev : Int32,
  cache~ : Map[(String?, Int32), (@scene.Linework, Vec, Double, Double)] = Map([]),
) -> Layout raise {
  let parts = leaf.components(d)
  guard !leaf.views.is_empty() else { fail("Place a view") }
  let p = @scene.Paper::new()
  let l : Layout = { paper: p, areas: [], conflicts: [], }
  p.box(6, 6, 408, 285)
  p.line(6, 266, 414, 266)
  p.label(12, 281, leaf.title, 6)
  if leaf.title.length() > 65 {
    l.conflicts.push("Title too long")
  }
  p.label(
    263,
    281,
    "A3   mm   REV " +
    rev.to_string() +
    "    SHEET " +
    number.to_string() +
    " / " +
    total.to_string(),
    5,
  )
  let origins = []
  for a in leaf.views {
    let key = (leaf.part, a.direction)
    let (lines, origin, w, h) = if cache.get(key) is Some(data) {
      data
    } else {
      let (origin, w, h) = a.extent(parts)
      let lines = @scene.Linework::new(parts.map(q => q.view), q => a.project(q))
      let data = (lines, origin, w, h)
      cache[key] = data
      data
    }
    origins.push(origin)
    let width = w * a.scale
    let height = h * a.scale
    let name = ["TOP", "FRONT", "RIGHT", "ISO"][a.direction] +
      "   x" +
      distance_text(a.scale)
    l.reserve(
      a.x - width.max(45) / 2,
      a.y - height / 2,
      width.max(45),
      height + 9,
    )
    p.place(lines, v(a.x, a.y, 0), origin, a.scale)
    p.label(a.x - 18, a.y + height / 2 + 7, name, 3.5)
  }
  let groups = Map([])
  let names = []
  for part in d.parts {
    if part.presentation ||
      (leaf.part is Some(id) && d.definition_id(id) != d.definition_id(part.id)) {
      continue
    }
    let key = d.definition_id(part.id)
    if !groups.contains(key) {
      names.push(key)
    }
    groups[key] = groups.get(key).unwrap_or(0) + 1
  }
  for m in leaf.marks {
    let x = m.x
    let y = m.y
    fn label(t : String) -> Unit raise {
      l.reserve(x, y - 5, t.length().to_double() * 2.55, 6)
      p.label(x, y, t, 4)
    }
    fn anchor(k : @brep.Reference) -> Vec raise {
      guard parts.any(q => q.id == k.occurrence) &&
        leaf.views.get(m.view) is Some(a) else {
        fail("Pick is outside this view")
      }
      let z = a.project(d.datum(k).origin).sub(origins[m.view])
      v(a.x + z.x * a.scale, a.y - z.y * a.scale, 0)
    }
    match m.item {
      BoreViews => {
        guard leaf.part is Some(id) &&
          leaf.views.get(m.view) is Some(view) &&
          view.direction == 0 &&
          parts is [part] else {
          fail("Choose a part top view")
        }
        let holes = d.schedule(id).holes
        let (lo, hi) = part.body.bounds()
        let (point, name) = if holes is [first, ..] {
          let mut i = 0
          for j, h in holes {
            if h.diameter < holes[i].diameter {
              i = j
            }
          }
          (
            if i == 0 {
              first.centre
            } else {
              holes[i].centre
            },
            "BORE " + (i + 1).to_string(),
          )
        } else {
          (lo.add(hi).scale(0.5), "CENTRE")
        }
        let scale = view.scale * 2
        p.detail(
          cache[(leaf.part, 0)].0,
          v(x, y, 0),
          view.project(point),
          scale,
          30,
        )
        p.label(x - 30, y + 36, name + "   x" + distance_text(scale), 3.5)
        let t = (point.y - lo.y) / (hi.y - lo.y)
        let ratio = p.section(
          part.body,
          part.view,
          v(0, 1, 0),
          t,
          v(x + 77, y, 0),
          30,
        )
        p.label(x + 47, y + 36, "A-A   x" + distance_text(ratio), 3.5)
        let line = view.y - (point.y - origins[m.view].y) * view.scale
        let dx = (hi.x - lo.x) * view.scale / 2
        for sign in [-1.0, 1.0] {
          let edge = view.x + sign * dx
          p.line(edge, line, edge + sign * 6, line)
          p.label(edge + sign * 10 - 1, line + 1, "A", 3.5)
        }
        l.reserve(x - 30, y - 30, 137, 68)
      }
      HoleTable => {
        guard leaf.part is Some(id) &&
          leaf.views.get(m.view) is Some(view) &&
          view.direction == 0 else {
          fail("Choose the part top view for the hole table")
        }
        l.schedule(d.schedule(id), x, y, view, origins[m.view])
      }
      Note(t) => label(t)
      Detail(k) => {
        let at = anchor(k)
        let view = leaf.views[m.view]
        let center = v(x, y, 0)
        let scale = view.scale * 2
        p.detail(
          cache[(leaf.part, view.direction)].0,
          center,
          view.project(d.datum(k).origin),
          scale,
          30,
        )
        p.line(at.x, at.y, x, y - 30)
        p.label(x - 29, y + 36, "DETAIL   x" + distance_text(scale), 3.5)
        l.reserve(x - 30, y - 30, 60, 68)
      }
      Section(k, t) => {
        ignore(anchor(k))
        let part = parts[parts.search_by(q => q.id == k.occurrence).unwrap()]
        let view = leaf.views[m.view]
        let normal = match view.direction {
          0 => v(0, 0, 1)
          1 => v(0, 1, 0)
          2 => v(1, 0, 0)
          _ => fail("Select an orthographic parent view")
        }
        let scale = p.section(part.body, part.view, normal, t, v(x, y, 0), 30)
        p.label(
          x - 30,
          y + 36,
          "CUT " + distance_text(t * 100) + "%   x" + distance_text(scale),
          3.5,
        )
        l.reserve(x - 30, y - 30, 60, 68)
      }
      Control(k, datum, zone) => {
        let point = anchor(k)
        guard zone > 0 && zone.is_finite() && k.kind is Face else {
          fail("Select a face and a positive tolerance in mm")
        }
        let (body, i) = d.resolve(k)
        let control = match body.faces[i].surface {
          Plane(_, n) =>
            if datum is Some(plane_key) {
              let (other, j) = d.resolve(plane_key)
              guard plane_key.occurrence == k.occurrence &&
                j != i &&
                plane_key.kind is Face &&
                other.faces[j].surface is Plane(_, axis) else {
                fail("Choose another datum plane on this part")
              }
              let cosine = n.unit().dot(axis.unit()).abs()
              let target = anchor(plane_key)
              p.line(target.x, target.y, x, y + 6)
              p.label(x, y + 10, "A", 3)
              if cosine < 1.0e-7 {
                "PERP | A"
              } else if cosine > 1 - 1.0e-7 {
                "PARALLEL | A"
              } else {
                fail("Pick parallel or perpendicular planes")
              }
            } else {
              "FLATNESS"
            }
          Cylinder(_, _) =>
            if datum is None {
              "CYLINDRICITY"
            } else {
              fail("Clear the datum for a cylinder")
            }
          _ => fail("Choose a planar or cylindrical face")
        }
        let text = control + " | " + zone.to_string()
        let w = text.length().to_double() * 2.6 + 4
        l.reserve(x, y - 6, w, 17)
        p.box(x, y - 6, w, 9)
        p.line(point.x, point.y, x, y)
        p.label(x + 2, y, text, 4)
      }
      ListParts => {
        let h = 8.0 * (names.length() + 1).to_double()
        let width = names
          .fold(init=22, fn(n, q) { n.max(q.length() + 14) })
          .to_double() *
          2.5
        l.reserve(x, y, width, h)
        p.box(x, y, width, h)
        p.label(x + 2, y + 6, "ITEM  QTY  DEFINITION", 4)
        for i, q in names {
          let at = y + 8 * (i + 1).to_double()
          p.line(x, at, x + width, at)
          p.label(
            x + 2,
            at + 6,
            (i + 1).to_string() + "     " + groups[q].to_string() + "    " + q,
            4,
          )
        }
      }
      Center(k) => {
        let q = anchor(k)
        p.line(q.x - 4, q.y, q.x + 4, q.y)
        p.line(q.x, q.y - 4, q.x, q.y + 4)
        l.areas.push({
          x: q.x - 4,
          y: q.y - 4,
          right: q.x + 4,
          bottom: q.y + 4,
        })
      }
      Leader(k, t) => {
        let q = anchor(k)
        p.line(q.x, q.y, x, y + 1)
        label(t)
      }
      Balloon(k) => {
        let q = anchor(k)
        let index = names
          .search_by(b => b == d.definition_id(k.occurrence))
          .unwrap() +
          1
        p.line(q.x, q.y, x, y)
        l.reserve(x, y - 6, 12, 9)
        p.box(x, y - 6, 12, 9)
        p.label(x + 3, y, index.to_string(), 4)
      }
      Size(k, r, vertical) => {
        let a = anchor(k)
        let b = anchor(r)
        let view = leaf.views[m.view]
        guard view.direction != 3 else { fail("Use an orthographic dimension") }
        let delta = if vertical { b.y - a.y } else { b.x - a.x }
        guard delta.abs() > 1.0e-7 else {
          fail("Choose distinct projected datums")
        }
        if vertical {
          p.line(x - 2, a.y, x - 2, b.y)
          for q in [a, b] {
            p.line(q.x, q.y, x, q.y)
            p.line(x - 4, q.y + 2, x, q.y - 2)
          }
        } else {
          p.line(a.x, y + 2, b.x, y + 2)
          for q in [a, b] {
            p.line(q.x, q.y, q.x, y + 4)
            p.line(q.x - 2, y + 4, q.x + 2, y)
          }
        }
        label(distance_text(delta.abs() / view.scale))
      }
    }
  }
  l
}
