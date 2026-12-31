///|
#derive(FromJson, ToJson)
priv struct Experiment {
  width : Double
  depth : Double
  height : Double
  pitch : Double
  diameter : Double
  resized : Double
  holes : Array[Int32]
  reverse : Bool
}

///|
fn generate_case(seed : Int32) -> Experiment {
  let mut state = seed % 65521
  fn next(bound : Int32) -> Double {
    state = (state * 25173 + 13849) % 65521
    (state % bound).to_double()
  }
  let width = 90.0 + next(48)
  let depth = 40.0 + next(31)
  let height = 4.0 + next(16)
  let pitch = 19.0 + next(12)
  let diameter = 4.0 + next(7)
  let resized = diameter + 0.25 + next(6) * 0.5
  let holes = if seed % 2 == 0 { [-1, 1] } else { [-1, 0, 1] }
  { width, depth, height, pitch, diameter, resized, holes, reverse: true, }
}

///|
fn Experiment::journal(c : Experiment, after : Bool) -> Timeline raise {
  let doc = stock(
    ["Feature", "plate", ["Box", Json(c.width), Json(c.depth), Json(c.height)]],
    "mount",
  )
  let base = compile(doc, None)
  let body = base.body("mount")
  guard body.faces.search_by(f => f.sources.contains("plate/top")) is Some(i) else {
    fail("Missing support")
  }
  let key = body.bind("mount", Face, i).plain()
  let mut t = base.timeline
  let mut table = t
    .table()
    .assign({
      name: "Bore",
      unit: Millimetres,
      source: Fixed(if after { c.resized } else { c.diameter }),
    })
  for col in c.holes {
    let op : Op = Direct(
      key,
      Drill({
        u: col.to_double() * c.pitch,
        v: 0,
        diameter: c.diameter,
        depth: None,
        entry: Plain,
      }),
    )
    table = table.bind(
      FeatureField("mount", t.next_id(), op.category(), 0),
      Some("Bore"),
    )
    t = t.add("mount", op)
  }
  if after && c.reverse && t.cursor > 1 {
    t = t.change(0, Reorder(t.cursor - 1))
  }
  { ..t, parameters: Some(table), }
}

///|
fn Experiment::compare(c : Experiment) -> (String, Json) {
  let mut phase = "initial"
  try {
    let original = rebuild(c.journal(false), None)
    let edit = c.journal(true)
    phase = "incremental"
    let warm = rebuild(edit, Some(original))
    phase = "replay"
    let cold = rebuild(
      @json.from_json(@json.parse(Json(edit).stringify())),
      None,
    )
    let a = warm.parts[0].measure()
    let b = cold.parts[0].measure()
    guard warm.source == cold.source &&
      Json(a) == Json(b) &&
      warm.exchange_step() == cold.exchange_step() else {
      return ("regeneration", { "incremental": Json(a), "cold": Json(b) })
    }
    phase = "references"
    // Compare the actual evaluated topology in addition to replaying
    // consumer prefixes, which are deliberately independent of caches.
    let current = warm.parts[0].body.catalog("mount")
    let clean = cold.parts[0].body.catalog("mount")
    guard current.faces == clean.faces &&
      current.edges == clean.edges &&
      current.vertices == clean.vertices else {
      return (
        "catalog",
        {
          "incremental": Json((current.faces, current.edges, current.vertices)),
          "cold": Json((clean.faces, clean.edges, clean.vertices)),
        },
      )
    }
    let refs = warm.timeline.trace_references()
    guard refs == cold.timeline.trace_references() &&
      refs is { "features": Array(features), .. } &&
      features.length() == c.holes.length() &&
      features.all(row => {
        row is { "references": [{ "status": "retained", .. }], .. }
      }) else {
      return ("references", refs)
    }
    phase = "analytic"
    let n = c.holes.length().to_double()
    let removed = n * @math.PI * c.resized * c.resized / 4
    let expected = (c.width * c.depth - removed) * c.height
    let area = 2.0 *
      (c.width * c.depth - removed + (c.width + c.depth) * c.height) +
      n * @math.PI * c.resized * c.height
    guard (a.volume_mm3 - expected).abs() < 1.0e-6 + expected * 1.0e-8 &&
      (a.area_mm2 - area).abs() < 1.0e-6 + area * 1.0e-8 &&
      a.euler == 2 - 2 * c.holes.length() else {
      return (
        "analytic",
        { "expected_mm3": expected, "expected_mm2": area, "observed": Json(a) },
      )
    }
    phase = "step"
    let replay = from_step(warm.exchange_step(), 800, 600).design
    let (ok, report, _) = warm.compare_exchange(replay)
    if !ok {
      return ("step", report)
    }
    ("pass", { "measure": Json(a), "references": refs, "step": report })
  } catch {
    err => (phase, { "error": err.to_string() })
  }
}

///|
fn Experiment::reduce(
  c : Experiment,
  fails : (Experiment) -> Bool,
) -> Experiment {
  let mut small = c
  let simple = { ..small, reverse: false, }
  if fails(simple) {
    small = simple
  }
  let mut i = 0
  while i < small.holes.length() && small.holes.length() > 1 {
    let holes = small.holes.copy()
    ignore(holes.remove(i))
    let next = { ..small, holes, }
    if fails(next) {
      small = next
      i = 0
    } else {
      i += 1
    }
  }
  let same = { ..small, resized: small.diameter, }
  if fails(same) {
    small = same
  }
  small
}

///|
fn lab(seed : Int32, count : Int32, dir : String) -> Unit raise {
  guard seed >= 0 &&
    count > 0 &&
    count <= 2147483647 - seed &&
    !@fs.path_exists(dir) else {
    fail("Choose a nonnegative seed, positive count and new folder")
  }
  @fs.create_dir(dir)
  let results : Array[Json] = []
  let mut failed = 0
  for i in seed..<(seed + count) {
    let c = generate_case(i)
    let (phase, evidence) = c.compare()
    if phase != "pass" {
      failed += 1
      let minimal = c.reduce(candidate => candidate.compare().0 == phase)
      let stem = dir + "/case-" + i.to_string()
      @fs.write_string_to_file(
        stem + ".json",
        Json(minimal).stringify(indent=2),
      )
      for after in [false, true] {
        let record : Json = Json(Journal::{
          schema: BOOK,
          design: minimal.journal(after),
          undo: [],
          redo: [],
        }) catch {
          _ => continue
        }
        @fs.write_string_to_file(
          stem + (if after { ".after" } else { ".before" }) + ".mold.json",
          record.stringify(indent=2),
        )
      }
    }
    results.push({
      "seed": i,
      "input": Json(c),
      "outcome": phase,
      "evidence": evidence,
    })
  }
  let report : Json = {
    "schema": "vectie.moonmold.differential.v1",
    "count": count,
    "failed": failed,
    "cases": Json(results),
  }
  @fs.write_string_to_file(dir + "/results.json", report.stringify(indent=2))
  guard failed == 0 else { fail("See reduced cases in " + dir) }
}
