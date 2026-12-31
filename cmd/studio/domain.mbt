///|
fn Timeline::assigned(
  t : Timeline,
  changes : Array[(String, Double)],
) -> Timeline raise {
  guard !changes.is_empty() else { fail("Choose parameter inputs") }
  let table = t.table()
  let rows = table.rows.copy()
  let seen = Map([])
  for (name, n) in changes {
    guard n.is_finite() &&
      !seen.contains(name) &&
      rows.search_by(p => p.name == name && p.source is Fixed(_)) is Some(i) else {
      fail(name + " · select a unique independent parameter")
    }
    seen[name] = true
    rows[i] = { ..rows[i], source: Fixed(n), }
  }
  let inputs = { ..table, rows, }
  if t.active_size is Some(name) {
    let sizes = t.family.unwrap_or([])
    guard sizes.search_by(v => v.name == name) is Some(i) else {
      fail("Missing configuration " + name)
    }
    sizes[i].configure(t, inputs~)
  } else {
    { ..t, parameters: Some(inputs), }
  }
}

///|
// A repeated field or a structural edit starts the next ordered operation.
fn group_assignments(raw : Array[Json]) -> Array[RevisionEdit] raise {
  let edits : Array[RevisionEdit] = []
  let mut pending : Array[(String, Double)] = []
  for row in raw {
    let op : RevisionEdit = @json.from_json(row)
    if !pending.is_empty() &&
      !(op is Set(name, _) && !pending.any(p => p.0 == name)) {
      edits.push(Assign(pending))
      pending = []
    }
    if op is Set(name, n) {
      pending.push((name, n))
    } else {
      edits.push(op)
    }
  }
  if !pending.is_empty() {
    edits.push(Assign(pending))
  }
  edits
}

///|
fn Design::revise(
  initial : Design,
  edits : Array[RevisionEdit],
) -> Design raise {
  let mut d = initial
  for edit in edits {
    d = rebuild(edit.plan(d), Some(d))
  }
  d
}

///|
#derive(ToJson)
priv struct Region {
  low : Double
  high : Double
  below : String?
  above : String?
}

///|
// Discover components by sampling. Refine only transitions bracketed by a
// successful and a failed rebuild. A gap between samples is never certified.
fn Design::domain(
  d : Design,
  name : String,
  low : Double,
  high : Double,
  count : Int32,
) -> Json raise {
  guard low.is_finite() &&
    high.is_finite() &&
    high > low &&
    count >= 2 &&
    count <= 4096 &&
    d.timeline.table().rows.any(p => p.name == name && p.source is Fixed(_)) else {
    fail("Choose a fixed input, increasing limits and 2–4096 divisions")
  }
  let current = d.timeline.table().values()[name]
  let attempts : Array[Json] = []
  fn check(x : Double) -> String? {
    let issue = d.probe_value(name, x)
    attempts.push({ "value": x, "rejected": Json(issue) })
    issue
  }
  fn boundary(
    pass : Double,
    rejected : Double,
    why : String,
  ) -> (Double, String) {
    let mut a = pass
    let mut b = rejected
    let mut reason = why
    for _ in 0..<36 {
      if (b - a).abs() < 1.0e-7 {
        break
      }
      let m = (a + b) * 0.5
      if check(m) is Some(msg) {
        b = m
        reason = msg
      } else {
        a = m
      }
    }
    (a, reason)
  }
  let xs = Array::makei(count + 1, i => {
    low + (high - low) * i.to_double() / count.to_double()
  })
  if low < current && current < high && !xs.contains(current) {
    xs.insert(xs.search_by(x => x > current).unwrap(), current)
  }
  let status = xs.map(check)
  let ranges : Array[Region] = []
  let mut i = 0
  while i < xs.length() {
    if status[i] is Some(_) {
      i += 1
      continue
    }
    let start = i
    while i + 1 < xs.length() && status[i + 1] is None {
      i += 1
    }
    let (lo, below) = if start > 0 {
      let (a, r) = boundary(
        xs[start],
        xs[start - 1],
        status[start - 1].unwrap(),
      )
      (a, Some(r))
    } else {
      (low, None)
    }
    let (hi, above) = if i + 1 < xs.length() {
      let (a, r) = boundary(xs[i], xs[i + 1], status[i + 1].unwrap())
      (a, Some(r))
    } else {
      (high, None)
    }
    ranges.push({ low: lo, high: hi, below, above, })
    i += 1
  }
  {
    "schema": "vectie.moonmold.domain.v1",
    "configuration": d.timeline.scope_report(),
    "parameter": name,
    "current": current,
    "intervals": Json(ranges),
    "observations": Json(attempts),
    "coverage": "sampled with refined transitions",
    "unsampled": "unknown",
    "certified": false,
  }
}
