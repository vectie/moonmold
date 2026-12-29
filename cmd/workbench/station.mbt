///|
// A parameter is sufficient to reproduce a reference. Keep the authored
// source intact, including solver seeds, unequal edge counts and path.
priv struct StationSet {
  base : Json
  marks : Array[Double]
  driver : Loft
}

///|
fn with_stations(base : Json, marks : Array[Double]) -> Json {
  if marks.is_empty() {
    base
  } else {
    ["Stations", Json(marks), base]
  }
}

///|
fn Loft::sampled(s : Loft, times : Array[Double]) -> Loft raise {
  let marks = times.filter(t => !s.ts.contains(t))
  if marks.is_empty() {
    return s
  }
  let sample = Loft::read(s.source().sample_sections(marks))
  { ..s, ts: sample.ts, rows: sample.rows, }
}

///|
fn Editor::edited_sections(e : Editor, next : Loft) -> Json {
  guard e.stations is Some(set) && e.grid is Sections(old) else {
    return next.assembled()
  }
  // Route changes and adding or filling passages already use raw drivers.
  if next.ts != old.ts ||
    next.group.map(g => g.holes.length()) !=
    old.group.map(g => g.holes.length()) {
    return with_stations(next.assembled(), set.marks)
  }
  if next.assembled() == old.assembled() {
    return with_stations(set.base, set.marks)
  }
  // When a solver moves existing drivers it must hold the explicit
  // intermediate profiles fixed. Direct edits only promote changed rows.
  // A neighbouring contour may display this parameter without owning it.
  let promoted = []
  fn keep(change : Loft, before : Loft, driver : Loft) -> Loft {
    let ts = []
    let rows = []
    let solving = change.bindings != before.bindings ||
      change.links != before.links
    for i, t in change.ts {
      if driver.ts.contains(t) ||
        (solving && set.marks.contains(t)) ||
        change.rows[i] != before.rows[i] ||
        change.bindings.any(p => p.station == t) ||
        change.links.any(link => link.first == t || link.second == t) {
        ts.push(t)
        rows.push(change.rows[i])
        if set.marks.contains(t) {
          promoted.push(t)
        }
      }
    }
    { ..change, ts, rows, }
  }
  let selected = keep(next, old, set.driver)
  let edited = if next.group is Some(group) &&
    old.group is Some(previous) &&
    set.driver.group is Some(raw) &&
    group.active == 0 {
    // "Include passages" is the only operation that moves sibling rows.
    let holes = group.holes.mapi((i, h) => {
      if h.1.authored is Some(_) {
        h
      } else {
        (h.0, keep(h.1, previous.holes[i].1, raw.holes[i].1))
      }
    })
    { ..selected, group: Some({ ..group, holes, }), }
  } else {
    selected
  }
  with_stations(
    edited.assembled(),
    set.marks.filter(t => !promoted.contains(t)),
  )
}

///|
fn Editor::revise_station(e : Editor, t : Double, remove : Bool) -> Json raise {
  guard e.stations is Some(set) && e.grid is Sections(s) else {
    fail("Select a loft or sweep")
  }
  let marks = set.marks.copy()
  if remove {
    guard marks.search_by(x => x == t) is Some(k) else {
      fail("Select a reference section")
    }
    ignore(marks.remove(k))
  } else {
    guard t > 0 && t < 1 && !s.ts.contains(t) else {
      fail("Choose a new station strictly between 0 and 1")
    }
    marks.insert(marks.filter(x => x < t).length(), t)
  }
  (e.wrap)(with_stations(set.base, marks))
}
