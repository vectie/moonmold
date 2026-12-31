///|
// A seed, family and input record are sufficient to restore either end
// of an experiment. Never infer agreement from a matching failure.
fn Experiment::model(
  c : Experiment,
  family : Int32,
  after : Bool,
) -> (Timeline, Double) raise {
  let r = if after { c.resized } else { c.diameter }
  let h = c.height
  let t = Timeline::read(blank())
  match family {
    0 | 1 => {
      let mut stock = c.journal(after)
      let v = (
          c.width * c.depth -
          c.holes.length().to_double() * @math.PI * r * r / 4
        ) *
        h
      if family == 1 {
        stock = {
          ..stock,
          instances: Some([
            {
              slot: "second",
              group: 0,
              source: Shared("mount"),
              pose: @solid.translation(@solid.v(c.pitch, c.depth + 5, 0)),
            },
          ]),
        }
      }
      (stock, v)
    }
    2 => {
      let angle = 45.0 + c.pitch
      let stock = t.add(
        "clip",
        Formed(Fold(c.width, c.depth, r, 1, angle, 3, 0.4, false, false)),
      )
      (stock, (c.width + c.depth + angle * @math.PI / 180 * 3.5) * r)
    }
    _ => {
      let profiles = [0.0, c.width].map(x => {
        empty_profile(XY)
        .draw(Path, [v(x, 0, 0)])
        .draw(Path, [v(x, c.depth, 0)])
      })
      let patch = Patch::{
        tool: Loft,
        first: 0,
        count: 2,
        wall: r,
        extension: 0,
        pole: 0,
        shift: v(0, 0, 0),
        order: 0,
      }
      let sheets : Array[SheetEdit] = [Open(patch), Crop(0, 0.1, 0.9, 0.2, 0.8)]
      let panel = Timeline::{
        ..t,
        profiles: Some(profiles),
        sheets: Some(sheets),
      }.add("panel", Thicken(0, r))
      (panel, 0.8 * 0.6 * c.width * c.depth * r)
    }
  }
}

///|
fn Experiment::trial(
  c : Experiment,
  family : Int32,
  exchange : Bool,
) -> (String, String) {
  let mut stage = "initial"
  try {
    let (t, v0) = c.model(family, false)
    let d = rebuild(t, None)
    stage = "edit"
    let (t1, v1) = c.model(family, true)
    let warm = rebuild(t1, Some(d))
    stage = "clean"
    let cold = rebuild(@json.from_json(@json.parse(Json(t1).stringify())), None)
    stage = "compare"
    if cold.source != warm.source ||
      cold.grid != warm.grid ||
      cold.parts.length() != warm.parts.length() ||
      warm.parts.length() != (if family == 1 { 2 } else { 1 }) {
      return ("difference", "rebuild")
    }
    for i, p in warm.parts {
      let a = p.body.catalog(p.id)
      let b = cold.parts[i].body.catalog(p.id)
      if Json(p.measure()) != Json(cold.parts[i].measure()) ||
        a.faces != b.faces ||
        a.edges != b.edges ||
        a.vertices != b.vertices {
        return ("difference", "topology")
      }
      if (p.volume - v1).abs() > 1.0e-6 + v1 * 1.0e-8 ||
        (d.parts[i].volume - v0).abs() > 1.0e-6 + v0 * 1.0e-8 {
        return ("difference", "analytic volume")
      }
    }
    if family == 1 {
      let shift = warm.parts[1].body.properties().centroid_mm.sub(
        warm.parts[0].body.properties().centroid_mm,
      )
      if shift.sub(v(c.pitch, c.depth + 5, 0)).length() > 1.0e-6 {
        return ("difference", "position")
      }
    }
    if exchange {
      stage = "exchange"
      let other = from_step(warm.exchange_step(), 800, 600)
      let (ok, _, _) = warm.compare_exchange(other.design)
      if !ok {
        return ("difference", "STEP")
      }
    }
    ("agree", "")
  } catch {
    err =>
      (
        if stage == "compare" || stage == "exchange" {
          "unknown"
        } else {
          "rejected"
        },
        stage + " · " + err.to_string(),
      )
  }
}

///|
fn campaign(first : Int32, n : Int32, dir : String) -> Unit raise {
  guard first >= 0 && n > 0 && n <= 2147483647 - first && !@fs.path_exists(dir) else {
    fail("Choose seeds and a new directory")
  }
  @fs.create_dir(dir)
  let counts = Map([
    ("agree", 0),
    ("unknown", 0),
    ("rejected", 0),
    ("difference", 0),
  ])
  let names = ["drilled", "assembly", "fold", "trim"]
  let breakdown = Array::make(4, 0)
  let cases : Array[Json] = []
  let mut exchanged = 0
  let kinds = Map([])
  for i in first..<(first + n) {
    let family = i % 4
    let c = generate_case(i)
    let check = i % 100 < 4
    if check {
      exchanged += 1
    }
    let (status, detail) = c.trial(family, check)
    counts[status] = counts[status] + 1
    breakdown[family] += 1
    if status != "agree" {
      cases.push({
        "seed": i,
        "input": Json(c),
        "family": names[family],
        "outcome": status,
        "detail": detail,
      })
      let label = names[family] + "-" + status
      if !kinds.contains(label) {
        kinds[label] = true
        let small = c.reduce(q => q.trial(family, check) == (status, detail))
        save_record(dir + "/" + label + ".json", {
          "seed": i,
          "family": family,
          "input": Json(small),
          "exchange": check,
        })
      }
    }
  }
  save_record(dir + "/results.json", {
    "schema": "vectie.moonmold.campaign.v1",
    "first": first,
    "count": n,
    "totals": Json(counts),
    "families": Json(names),
    "distribution": Json(breakdown),
    "step_attempts": exchanged,
    "exceptions": Json(cases),
  })
  guard counts["agree"] == n else { fail("Review exceptions in " + dir) }
}
