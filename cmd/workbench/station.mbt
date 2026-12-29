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
fn Loft::sampled(s : Loft, marks : Array[Double]) -> Loft raise {
  if marks.is_empty() {
    return s
  }
  let sample = Loft::read(s.source().sample_sections(marks))
  { ..s, authored: None, ts: sample.ts, rows: sample.rows, }
}

///|
fn Editor::edited_sections(e : Editor, next : Loft) -> Json {
  let materialized = next.assembled()
  guard e.stations is Some(set) &&
    !set.marks.is_empty() &&
    e.grid is Sections(old) else {
    return materialized
  }
  // Whole-path edits and changes to the passage list operate directly
  // on drivers. Recompute the samples on that new source at the next read.
  if next.ts == set.driver.ts {
    return with_stations(materialized, set.marks)
  }
  if materialized == old.assembled() {
    return with_stations(set.base, set.marks)
  }
  materialized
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
