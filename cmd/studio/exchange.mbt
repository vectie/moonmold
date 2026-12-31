///|
#derive(FromJson, ToJson)
priv struct Origin {
  tree : Json?
  millimetres : Double
  radians : Double
}

///|
fn from_step(text : String, width : Int32, height : Int32) -> Studio raise {
  let (scene, tree, millimetres, radians) = @scene.read_transfer(text)
  let s = Studio::new(scene, width, height)
  let exchange = Some(Origin::{ tree, millimetres, radians, })
  s.design = { ..s.design, timeline: { ..s.design.timeline, exchange, }, }
  s
}

///|
fn Design::origin(d : Design) -> Origin raise {
  if d.timeline.exchange is Some(source) {
    if source.tree is Some(_) ||
      (d.rig is None && d.timeline.copies().is_empty()) {
      return source
    }
  }
  let tree = if !d.timeline.copies().is_empty() {
    Some(d.product_tree())
  } else if d.rig is Some(rig) && d.rest is Some(raw) {
    Some(@scene.transfer_tree(raw.source, rig.poses))
  } else {
    None
  }
  {
    tree,
    millimetres: d.timeline.exchange.map(f => f.millimetres).unwrap_or(1),
    radians: d.timeline.exchange.map(f => f.radians).unwrap_or(1),
  }
}

///|
fn Design::exchange_step(d : Design) -> String raise {
  guard d.revision is Some(rev) && !rev.needs_sheet_copy() else {
    fail("Use sheet exchange to retain high-degree support data")
  }
  if d.timeline.exchange is None &&
    d.rig is None &&
    d.timeline.copies().is_empty() {
    return rev.step
  }
  let source = d.origin()
  let scene = if d.timeline.exchange.bind(o => o.tree) is None &&
    source.tree is Some(tree) {
    @scene.assembly_scene(tree.stringify())
  } else {
    d.source
  }
  @scene.write_transfer(scene, source.tree, source.millimetres, source.radians)
}

///|
#derive(ToJson)
priv struct SolidMeasure {
  name : String
  vertices : Int32
  edges : Int32
  faces : Int32
  shells : Int32
  euler : Int32
  volume_mm3 : Double
  area_mm2 : Double
  centroid_mm : Vec
  low : Vec
  high : Vec
}

///|
fn Part::measure(p : Part) -> SolidMeasure raise {
  let b = p.body
  b.validate()
  let props = b.properties()
  let (low, high) = b.bounds()
  let vertices = b.vertices.length()
  let edges = b.edges.length()
  let euler = b.faces.fold(init=vertices - edges, fn(n, f) {
    n + 2 - f.loops.length()
  })
  {
    name: p.id,
    vertices,
    edges,
    faces: b.faces.length(),
    shells: b.shells.length(),
    euler,
    volume_mm3: props.volume_mm3,
    area_mm2: props.area_mm2,
    centroid_mm: props.centroid_mm,
    low,
    high,
  }
}

///|
fn SolidMeasure::fits(a : SolidMeasure, b : SolidMeasure) -> Bool {
  fn near(x : Double, y : Double) {
    (x - y).abs() <= 1.0e-6 + x.abs() * 1.0e-7
  }
  a.shells == b.shells &&
  a.euler == b.euler &&
  near(a.volume_mm3, b.volume_mm3) &&
  near(a.area_mm2, b.area_mm2) &&
  a.centroid_mm.sub(b.centroid_mm).length() <= 1.0e-5 &&
  a.low.sub(b.low).length() <= 1.0e-5 &&
  a.high.sub(b.high).length() <= 1.0e-5
}

///|
#derive(FromJson)
priv struct LinkRecord {
  id : String
  child : String
  pose : @solid.Frame
}

///|
fn structure(
  tree : Json?,
) -> Map[(String, String), (String, @solid.Frame)] raise {
  let result = Map([])
  if tree is Some({ "root": String(name), "definitions": Array(defs), .. }) {
    result[("", "")] = (name, @solid.identity())
    for p in defs {
      guard p
        is {
          "id": String(id),
          "slots": Array(items),
          "parts": Array(parts),
          ..
        } else {
        fail("Incomplete product definition")
      }
      for row in items {
        let slot : LinkRecord = @json.from_json(row)
        result[(id, slot.id)] = (slot.child, slot.pose)
      }
      for part in parts {
        guard part is { "id": String(part_id), .. } else {
          fail("Missing definition id")
        }
        result[(id, part_id)] = ("", @solid.identity())
      }
    }
  }
  result
}

///|
fn Origin::same_structure(a : Origin, b : Origin) -> Bool raise {
  let left = structure(a.tree)
  let right = structure(b.tree)
  if left.length() != right.length() {
    return false
  }
  for key, edge in left {
    guard right.get(key) is Some((child, pose)) && child == edge.0 else {
      return false
    }
    let f = edge.1
    if pose.origin.sub(f.origin).length() > 1.0e-6 ||
      pose.z.sub(f.z).length() > 1.0e-8 ||
      pose.x.sub(f.x).length() > 1.0e-8 {
      return false
    }
  }
  true
}

///|
fn Design::compare_exchange(
  d : Design,
  other : Design,
) -> (Bool, Json, Json?) raise {
  let expected = d.parts.filter(p => !p.presentation).map(p => p.measure())
  let actual = other.parts.filter(p => !p.presentation).map(p => p.measure())
  let used = Array::make(actual.length(), -1)
  fn assign(i : Int32, seen : Array[Bool]) -> Bool {
    for j, measure in actual {
      if seen[j] || !expected[i].fits(measure) {
        continue
      }
      seen[j] = true
      if used[j] < 0 || assign(used[j], seen) {
        used[j] = i
        return true
      }
    }
    false
  }
  let mut matched = 0
  for i in 0..<expected.length() {
    if assign(i, Array::make(actual.length(), false)) {
      matched += 1
    }
  }
  let same = matched == expected.length() &&
    matched == actual.length() &&
    matched > 0
  let incidence = same &&
    used
    .mapi((j, i) => {
      let a = expected[i]
      let b = actual[j]
      a.vertices == b.vertices && a.edges == b.edges && a.faces == b.faces
    })
    .all(x => x)
  let a = d.origin()
  let b = other.origin()
  let units = (a.millimetres - b.millimetres).abs() < 1.0e-10 &&
    (a.radians - b.radians).abs() < 1.0e-10
  let named = a.same_structure(b)
  let hierarchy = named &&
    (
      a.tree is None ||
      (
        same &&
        used
        .mapi((j, i) => {
          let key = expected[i].name
          let path = if d.timeline.exchange.bind(src => src.tree) is None {
            d.product_path(key)
          } else {
            key
          }
          let label = if other.timeline.exchange.bind(src => src.tree) is None {
            other.product_path(actual[j].name)
          } else {
            actual[j].name
          }
          path == label || !unique_measurement(expected[i], actual)
        })
        .all(x => x)
      )
    )
  let pass = same && incidence && units && hierarchy
  let unique = same && actual.all(m => unique_measurement(m, expected))
  let recovery = if !hierarchy &&
    incidence &&
    units &&
    unique &&
    a.tree is Some(src) &&
    b.tree is Some(dst) {
    Some(@scene.recover_names(src, dst, used)) catch {
      _ => None
    }
  } else {
    None
  }
  (
    pass,
    {
      "schema": "vectie.moonmold.step-comparison.v1",
      "matched": matched,
      "source": Json(expected),
      "returned": Json(actual),
      "source_index_by_return": Json(used),
      "measurements_and_euler": same,
      "topology_counts": incidence,
      "same_product_paths_and_poses": hierarchy,
      "same_structure_and_poses_ignoring_names": hierarchy ||
      recovery is Some(_),
      "names_recoverable": recovery is Some(_),
      "same_unit_scales": units,
      "source_mm_per_unit": a.millimetres,
      "returned_mm_per_unit": b.millimetres,
      "source_radians_per_unit": a.radians,
      "returned_radians_per_unit": b.radians,
      "passed": pass,
    },
    recovery,
  )
}

///|
fn unique_measurement(m : SolidMeasure, rows : Array[SolidMeasure]) -> Bool {
  rows.filter(p => p.fits(m)).length() == 1
}
