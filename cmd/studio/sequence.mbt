///|
#derive(FromJson, ToJson)
priv enum Trial {
  Edit(RevisionEdit)
  Reject(RevisionEdit, String)
  Undo
  Redo
  Reopen
  Volume(String, Double)
  Reference(Benchmark)
  Effect(String, String, String)
  Exchange
}

///|
fn sequence(project : Json, trials : Array[Trial]) -> (String, Json) {
  let mut phase = "open"
  let mut index = 0
  let log : Array[Json] = []
  try {
    let mut s = Studio::new(project, 800, 600)
    for i, action in trials {
      index = i + 1
      phase = "edit"
      let mut evidence = Json::null()
      match action {
        Edit(edit) => s.accept(rebuild(edit.plan(s.design), Some(s.design)))
        Reject(edit, expected) => {
          phase = "expected rejection"
          let before = s.journal()
          let message = try {
            ignore(rebuild(edit.plan(s.design), Some(s.design)))
            ""
          } catch {
            err => err.to_string()
          }
          guard !expected.is_empty() &&
            message.contains(expected) &&
            before == s.journal() else {
            fail("Expected " + expected + " · observed " + message)
          }
          evidence = Json(message)
        }
        Reopen =>
          s = Studio::new(@json.parse(s.journal().stringify()), 800, 600)
        Undo | Redo => {
          guard !(if action is Undo { s.undo } else { s.redo }).is_empty() else {
            fail("No history")
          }
          s.restore(action is Redo)
        }
        Effect(id, key, status) => {
          phase = "feature effect"
          let results = s.design.effects()
          guard results.any(row => {
            row.part == id && row.copy_key == key && row.status == status
          }) else {
            fail(Json(results).stringify())
          }
          evidence = Json(results)
        }
        Reference(reference) => {
          phase = "independent measurements"
          let (ok, report) = reference.verify(s.design)
          guard ok else { fail(report.stringify()) }
          evidence = report
        }
        Volume(id, expected) => {
          phase = "measurement"
          let actual = s.design.body(id).properties().volume_mm3
          guard (actual - expected).abs() < 1.0e-6 + expected.abs() * 1.0e-8 else {
            fail("Measured " + actual.to_string())
          }
          evidence = Json(actual)
        }
        Exchange => {
          phase = "exchange"
          let returned = from_step(s.design.exchange_step(), 800, 600)
          let (ok, report, _) = s.design.compare_exchange(returned.design)
          guard ok else { fail(report.stringify()) }
          evidence = report
        }
      }
      phase = "clean replay"
      let warm = s.design
      let cold = Studio::new(@json.parse(s.journal().stringify()), 800, 600).design
      guard warm.source == cold.source &&
        warm.grid == cold.grid &&
        warm.bom() == cold.bom() &&
        warm.intent_report() == cold.intent_report() &&
        warm.drawing_links() == cold.drawing_links() &&
        warm.findings.map(f => f.evidence) == cold.findings.map(f => f.evidence) else {
        fail("Divergent derived results")
      }
      phase = "topology"
      for p in warm.parts {
        guard !p.presentation else { continue }
        let a = p.body.catalog(p.id)
        let b = cold.body(p.id).catalog(p.id)
        guard a.faces == b.faces &&
          a.edges == b.edges &&
          a.vertices == b.vertices &&
          Json(p.measure()) ==
          Json(
            cold.parts[warm.parts.search_by(x => x.id == p.id).unwrap()].measure(),
          ) else {
          fail(p.id)
        }
      }
      log.push({ "index": index, "action": Json(action), "result": evidence })
    }
    ("pass", { "steps": Json(log) })
  } catch {
    err =>
      (phase, { "index": index, "error": err.to_string(), "steps": Json(log) })
  }
}

///|
// Keep the failing observation and reduce only its prerequisites.
fn sequence_report(project : Json, events : Array[Trial]) -> (Bool, Json) raise {
  guard !events.is_empty() else { fail("Choose at least one change") }
  let (phase, result) = sequence(project, events)
  if phase == "pass" {
    return (true, { "outcome": phase, "evidence": result })
  }
  guard result is { "index": Number(n, ..), .. } else {
    fail("Missing failure index")
  }
  let mut reduced = events[:n.to_int()].to_owned()
  let mut i = 0
  while i + 1 < reduced.length() {
    let subset = reduced.copy()
    ignore(subset.remove(i))
    let (failure, data) = sequence(project, subset)
    if failure == phase &&
      data is { "index": Number(k, ..), .. } &&
      k.to_int() == subset.length() {
      reduced = subset
      i = 0
    } else {
      i += 1
    }
  }
  (false, { "outcome": phase, "evidence": result, "reduced": Json(reduced) })
}
