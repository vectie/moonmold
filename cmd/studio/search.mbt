///|
// A finite, inspectable brief. Ranking is deterministic in input order.
#derive(FromJson, ToJson)
priv enum Objective {
  MinimumVolume
  TargetSpan(String, Int32, Double)
  MinimumMass(Array[(String, Double)])
}

///|
#derive(FromJson, ToJson)
priv struct Brief {
  schema : String
  inputs : Array[(String, Array[Double])]
  requirements : Array[Requirement]
  objective : Objective
  motion : MotionPlan?
}

///|
fn Objective::score(goal : Objective, d : Design) -> Double raise {
  let mut sum = 0.0
  match goal {
    MinimumVolume =>
      for p in d.parts {
        if !p.presentation {
          sum += p.volume
        }
      }
    TargetSpan(id, k, target) => {
      guard k >= 0 && k <= 2 && target > 0 else {
        fail("Choose an axis and positive span")
      }
      sum = (span_mm(d.body(id), k) - target).abs()
    }
    MinimumMass(densities) =>
      for p in d.parts {
        guard !p.presentation else { continue }
        let rows = densities.filter(row => row.0 == p.id)
        guard rows is [(_, rho)] && rho > 0 else {
          fail("Supply density in g/cm3 for " + p.id)
        }
        sum += p.volume * rho / 1000
      }
  }
  guard sum.is_finite() else { fail("Check objective") }
  sum
}

///|
fn Brief::evaluate(b : Brief, d : Design) -> (Double, Json) raise {
  let intent = d.intent_report()
  guard intent is { "status": "evaluated", .. } else {
    guard intent is { "checks_for_review": checks, .. } else {
      fail("Missing design review")
    }
    fail(
      "Complete the timeline and resolve design checks · " + checks.stringify(),
    )
  }
  if d.timeline.book is Some(_) {
    guard d.drawing_review() is { "sheets": Array(rows), .. } &&
      rows.all(r => r is { "conflicts": [], .. }) else {
      fail("Review drawing links or layout")
    }
  }
  let motion = if b.motion is Some(plan) {
    let r = plan.run(d)
    guard r
      is {
        "target_found": true,
        "stopped": false,
        "first_contact_sample_s": Null,
        "sweep_contact_s": Null,
        "last_clear_or_requested": ["Position", _, _],
        "sweeps": Array(sweeps),
        ..
      } &&
      sweeps.all(s => {
        s is { "fraction_of_travel": { "unresolved": [], .. }, .. }
      }) else {
      fail("Motion target, end pose or travel clearance unresolved")
    }
    r
  } else {
    Json::null()
  }
  (b.objective.score(d), motion)
}

///|
#derive(ToJson)
priv struct Candidate {
  score : Double
  index : Int32
  revision : Json
}

///|
fn Brief::rank(b : Brief, d : Design) -> (Array[Candidate], Array[Json]) raise {
  guard b.schema == "vectie.moonmold.search.v1" && !b.inputs.is_empty() else {
    fail("Provide a design search brief with independent inputs")
  }
  let mut grid : Array[Array[(String, Double)]] = [[]]
  let names = Map([])
  for (name, values) in b.inputs {
    guard !names.contains(name) &&
      !values.is_empty() &&
      values.length() <= 1000 / grid.length() &&
      d.timeline.table().rows.any(p => p.name == name && p.source is Fixed(_)) else {
      fail("Choose distinct independent inputs and 1–1000 combinations")
    }
    names[name] = true
    let next = []
    for row in grid {
      for value in values {
        next.push(row + [(name, value)])
      }
    }
    grid = next
  }
  let ranked : Array[Candidate] = []
  let rejected : Array[Json] = []
  let checks = b.requirements.map(r => RevisionEdit::Expect(r))
  for i, row in grid {
    let edits = [RevisionEdit::Assign(row)] + checks
    try {
      let design = d.revise(edits)
      let (score, _) = b.evaluate(design)
      ranked.push({
        score,
        index: i,
        revision: {
          "schema": "vectie.moonmold.revision.v1",
          "edits": Json(edits),
        },
      })
    } catch {
      e =>
        rejected.push({
          "index": i,
          "inputs": Json(row),
          "reason": e.to_string(),
        })
    }
  }
  ranked.sort_by((x, y) => {
    if x.score == y.score {
      x.index.compare(y.index)
    } else {
      x.score.compare(y.score)
    }
  })
  (ranked, rejected)
}

///|
fn Brief::search(b : Brief, s : Studio, dir : String) -> Unit raise {
  guard !@fs.path_exists(dir) else { fail("Choose a new search directory") }
  let (ranked, rejected) = b.rank(s.design)
  @fs.create_dir(dir)
  let mut selected = Json::null()
  for item in ranked {
    let (winner, checked) = try {
      let session = Studio::new(s.journal(), s.width, s.height)
      let j = session.propose(item.revision, true)
      let cold = Studio::new(@json.parse(j.stringify()), s.width, s.height)
      let (score, trace) = b.evaluate(cold.design)
      guard cold.design.source == session.design.source && score == item.score else {
        fail("Cold rebuild mismatch")
      }
      let verified = cold.checked_delivery()
      selected = {
        "index": item.index,
        "motion": trace,
        "comparison": verified.2,
        "score": score,
      }
      (cold, verified)
    } catch {
      e => {
        rejected.push({
          "index": item.index,
          "stage": "replay",
          "reason": e.to_string(),
        })
        continue
      }
    }
    winner.write_delivery(dir + "/winner", checked)
    save_record(dir + "/revision.json", item.revision)
    break
  }
  save_record(dir + "/search.json", {
    "schema": "vectie.moonmold.search-result.v1",
    "brief": Json(b),
    "scope": s.design.timeline.scope_report(),
    "ranked": Json(ranked),
    "rejected": Json(rejected),
    "selected": selected,
    "manufacturing_authority": false,
  })
}
