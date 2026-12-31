///|
// External observations supplied independently of the project. Names are
// optional for exchanges whose product identifiers have changed.
#derive(FromJson, ToJson)
priv struct Benchmark {
  origin : String
  bodies : Array[Observation]
}

///|
#derive(FromJson, ToJson)
priv struct Observation {
  name : String?
  volume_mm3 : Double
  area_mm2 : Double
  centroid_mm : Vec
  topology : (Int32, Int32, Int32, Int32)?
}

///|
fn Observation::agrees(a : Observation, b : SolidMeasure) -> Bool {
  fn close(x : Double, y : Double) {
    (x - y).abs() <= 1.0e-6 + x.abs() * 1.0e-7
  }
  (a.name is None || a.name == Some(b.name)) &&
  close(a.volume_mm3, b.volume_mm3) &&
  close(a.area_mm2, b.area_mm2) &&
  a.centroid_mm.sub(b.centroid_mm).length() <= 1.0e-5 &&
  (
    a.topology is None ||
    a.topology == Some((b.vertices, b.edges, b.faces, b.euler))
  )
}

///|
fn Benchmark::verify(r : Benchmark, d : Design) -> (Bool, Json) raise {
  guard !r.origin.trim().is_empty() && !r.bodies.is_empty() else {
    fail("Provide independent measurements and provenance")
  }
  let actual = d.parts.filter(p => !p.presentation).map(p => p.measure())
  let assigned = Array::make(actual.length(), -1)
  fn place(i : Int32, seen : Array[Bool]) -> Bool {
    for k, item in actual {
      guard !seen[k] && r.bodies[i].agrees(item) else { continue }
      seen[k] = true
      if assigned[k] < 0 || place(assigned[k], seen) {
        assigned[k] = i
        return true
      }
    }
    false
  }
  let missing = []
  for i in 0..<r.bodies.length() {
    if !place(i, Array::make(actual.length(), false)) {
      missing.push(i)
    }
  }
  let ok = missing.is_empty() && !assigned.contains(-1)
  (
    ok,
    {
      "agree": ok,
      "baseline": Json(r),
      "observed": Json(actual),
      "reference_per_body": Json(assigned),
      "unmatched": Json(missing),
    },
  )
}
