///|
// Evaluate a broken journal without opening its final assembly. Only the
// diagnostic report leaves this function, never a partially rebuilt design.
fn Journal::isolate(j : Journal) -> Json raise {
  guard j.schema == BOOK else { fail("Choose a Studio journal") }
  let error = try {
    ignore(rebuild(j.design, None))
    ""
  } catch {
    err => err.to_string()
  }
  let previous = try {
    guard j.undo.last() is Some(t) else { fail("No saved predecessor") }
    let d = rebuild(t, None)
    Json(d.parts.map(p => p.measure()))
  } catch {
    _ => Json::null()
  }
  let t = j.design.measured(None).definition_space() catch {
      err =>
        return {
          "stage": "inputs",
          "error": err.to_string(),
          "previous": previous,
          "issuable": false,
        }
    }
  let blocked : Map[Int32, Int32] = Map([])
  let failed : Map[String, Int32] = Map([])
  let steps = t.steps.copy()
  let records : Array[Json] = []
  let mut last : Design? = None
  for i, f in t.steps {
    guard i < t.cursor && f.enabled else { continue }
    let index = i + 1
    let base : Json = { "step": index, "part": f.part, "key": f.id }
    let mut root = if blocked.contains(i) {
      blocked.get(i)
    } else {
      failed.get(f.part)
    }
    if f.op is Repeat(r) && failed.contains(r.source) {
      root = failed.get(r.source)
    }
    for k in t.supports(i) {
      if failed.contains(k.occurrence) {
        root = failed.get(k.occurrence)
      }
    }
    if root is None {
      let branch = Timeline::{
        ..t,
        cursor: index,
        steps: steps.copy(),
        materials: None,
      }
      try {
        let d = evaluate(branch, branch.source(), last)
        records.push({
          "at": base,
          "state": "built",
          "volume_mm3": d.body(f.part).properties().volume_mm3,
        })
        last = Some(d)
      } catch {
        err => {
          root = Some(index)
          records.push({
            "at": base,
            "state": "failed",
            "error": err.to_string(),
            "supports": Json(t.supports(i)),
          })
        }
      }
    } else {
      records.push({ "at": base, "state": "blocked", "cause": root.unwrap() })
    }
    if root is Some(k) {
      failed[f.part] = k
      steps[i] = { ..f, enabled: false, }
      for child in t.dependents(i) {
        blocked[child] = k
      }
    }
  }
  let attempts : Array[Json] = []
  for i, step in steps {
    if step.enabled || !t.steps[i].enabled {
      continue
    }
    let repair : RevisionEdit = Enable(step.part, step.id, false)
    if (try {
        ignore(rebuild(repair.on_definition(j.design), None))
        true
      } catch {
        _ => false
      }) {
      attempts.push(Json(repair))
    }
  }
  {
    "stage": if error == "" {
      "complete"
    } else if failed.is_empty() {
      "assembly-or-checks"
    } else {
      "features"
    },
    "error": error,
    "branches": Json(records),
    "previous": previous,
    "verified_suppressions": Json(attempts),
    "issuable": false,
  }
}

///|
// Save to a new path. Keep the broken source for diagnosis and never put
// an unbuildable timeline on the recovered project's undo stack.
fn Journal::recover(j : Journal, part : String, key : String) -> Journal raise {
  let choice = RevisionEdit::Enable(part, key, false)
  guard j.isolate() is { "verified_suppressions": Array(edits), .. } &&
    edits.contains(Json(choice)) else {
    fail("Select a verified suppression from diagnose")
  }
  let t = choice.on_definition(j.design)
  ignore(rebuild(t, None))
  { ..j, design: t, redo: [], }
}
