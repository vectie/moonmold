///|
priv struct RootGeometry {
  body : @brep.Body
  bounds : (Vec, Vec)
}

///|
priv struct Entry {
  name : String
  root : String
  pose : @solid.Frame
  low : Vec
  high : Vec
  item : Json
}

///|
priv struct SpatialIndex {
  definitions : Map[String, RootGeometry]
  entries : Map[String, Entry]
  order : Array[Entry]
  reused : Int32
  compiled : Int32
}

///|
fn box_placed(bounds : (Vec, Vec), frame : @solid.Frame) -> (Vec, Vec) raise {
  let f = frame
  guard (f.x.length() - 1).abs() < 1.0e-8 &&
    (f.y.length() - 1).abs() < 1.0e-8 &&
    f.x.cross(f.y).sub(f.z).length() < 1.0e-8 &&
    (f.z.length() - 1).abs() < 1.0e-8 &&
    f.origin.length().is_finite() else {
    fail("Expected a rigid placement")
  }
  let (a, b) = bounds
  let mut lo = f.point(a)
  let mut hi = lo
  for x in [a.x, b.x] {
    for y in [a.y, b.y] {
      for z in [a.z, b.z] {
        let q = f.point(v(x, y, z))
        lo = v(lo.x.min(q.x), lo.y.min(q.y), lo.z.min(q.z))
        hi = v(hi.x.max(q.x), hi.y.max(q.y), hi.z.max(q.z))
      }
    }
  }
  (lo, hi)
}

///|
fn Timeline::index_layout(
  t : Timeline,
  previous : SpatialIndex?,
) -> SpatialIndex raise {
  guard t.exchange.bind(o => o.tree) is None else {
    fail("Use a native layout")
  }
  let timeline = t.measured(None)
  let base = scene_objects(Timeline::{ ..timeline, instances: None, }.source())
  let definitions = Map([])
  let entries = Map([])
  let order = []
  let mut reused = 0
  let mut compiled = 0
  fn add(name : String, item : Json, pose : @solid.Frame) -> Unit raise {
    guard !entries.contains(name) &&
      item is { "shape": shape, "presentation_only": false, .. } else {
      fail("Choose unique engineering occurrences")
    }
    let root = shape.stringify()
    let geometry = if definitions.get(root) is Some(g) {
      g
    } else {
      let g = if previous.bind(p => p.definitions.get(root)) is Some(old) {
        old
      } else {
        let body = @scene.local_geometry(stock(shape, "root").stringify())
        compiled += 1
        { body, bounds: body.bounds(), }
      }
      definitions[root] = g
      g
    }
    let entry = if previous.bind(p => p.entries.get(name)) is Some(old) &&
      old.root == root &&
      old.pose == pose &&
      old.item == item {
      reused += 1
      old
    } else {
      let (low, high) = box_placed(geometry.bounds, pose)
      { name, root, pose, low, high, item, }
    }
    order.push(entry)
    entries[name] = entry
  }
  for item in base {
    guard item is { "id": String(name), .. } else { fail("Missing definition") }
    add(name, item, @solid.identity())
  }
  for c in timeline.copies() {
    add(
      c.name(),
      c.item(base, timeline),
      timeline.placement(c.group).then(c.pose),
    )
  }
  order.sort_by((a, b) => {
    if a.low.x == b.low.x {
      a.name.compare(b.name)
    } else {
      a.low.x.compare(b.low.x)
    }
  })
  SpatialIndex::{ definitions, entries, order, reused, compiled, }.posed(
    timeline,
  )
}

///|
fn Entry::intersects(q : Entry, lo : Vec, hi : Vec) -> Bool {
  q.low.x <= hi.x &&
  q.low.y <= hi.y &&
  q.low.z <= hi.z &&
  q.high.x >= lo.x &&
  q.high.y >= lo.y &&
  q.high.z >= lo.z
}

///|
fn SpatialIndex::window(
  idx : SpatialIndex,
  lo : Vec,
  hi : Vec,
) -> Array[Entry] raise {
  guard lo.x <= hi.x && lo.y <= hi.y && lo.z <= hi.z else {
    fail("Check window bounds")
  }
  let result = []
  for q in idx.order {
    if q.low.x > hi.x {
      break
    }
    if q.intersects(lo, hi) {
      result.push(q)
    }
  }
  result
}

///|
fn SpatialIndex::candidates(idx : SpatialIndex) -> Array[(String, String)] {
  let pairs = []
  for i, q in idx.order {
    for j in (i + 1)..<idx.order.length() {
      let p = idx.order[j]
      if p.low.x > q.high.x {
        break
      }
      if p.intersects(q.low, q.high) {
        pairs.push((q.name, p.name))
      }
    }
  }
  pairs
}

///|
fn SpatialIndex::load(
  idx : SpatialIndex,
  visible : Array[Entry],
) -> Design raise {
  guard visible.length() > 0 && visible.length() <= 128 else {
    fail("Select a window containing 1 to 128 parts")
  }
  guard stock(Json::null(), "root") is Object(fields) else {
    fail("Missing header")
  }
  fields["objects"] = Json(
    visible.map(q => placed_item(q.item, q.name, q.pose)),
  )
  let design = compile(Json::object(fields), None)
  for p in design.parts {
    let entry = idx.entries[p.id]
    let v = idx.definitions[entry.root].body.properties().volume_mm3
    guard (p.volume - v).abs() < 1.0e-6 + v * 1.0e-7 else {
      fail("Local volume changed")
    }
  }
  design
}

///|
fn window_report(path : String, lo : Vec, hi : Vec, dir : String) -> Unit raise {
  let journal : Journal = @json.from_json(
    @json.parse(@fs.read_file_to_string(path), reject_duplicate_keys=true),
  )
  guard journal.schema == BOOK && !@fs.path_exists(dir) else {
    fail("Choose a journal and a new directory")
  }
  let idx = journal.design.index_layout(None)
  let visible = idx.window(lo, hi)
  let report : Json = {
    "scope": if journal.design.joints().is_empty() {
      "static-window-review"
    } else {
      "posed-window-review"
    },
    "pages": (visible.length() + 127) / 128,
    "total": idx.order.length(),
    "definitions": idx.definitions.length(),
    "compiled": idx.compiled,
    "retained": idx.reused,
    "window_candidates": Json(
      SpatialIndex::{ ..idx, order: visible, }.candidates(),
    ),
    "visible": Json(visible.map(q => q.name)),
    "bounds_mm": Json((lo, hi)),
  }
  if !visible.is_empty() {
    let design = idx.load(visible[:visible.length().min(128)].to_owned())
    let s = Studio::loaded(design, 1200 - LEFT - RIGHT, 760 - TOP - FOOT)
    let p = Paint::open(1200, 760)
    defer p.close()
    ignore(s.panel(p))
    @fs.create_dir(dir)
    @fs.write_bytes_to_file(dir + "/window.png", p.canvas.png())
    @fs.write_string_to_file(
      dir + "/window.scene.json",
      design.source.stringify(indent=2),
    )
  } else {
    @fs.create_dir(dir)
  }
  if visible.length() > 128 {
    save_record(dir + "/layout.index.json", Json(idx.cache()))
  }
  @fs.write_string_to_file(dir + "/index.json", report.stringify(indent=2))
}
