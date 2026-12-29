///|
/// An interior edit on one directed edge. Indices belong to the current
/// revision only. Persist the ordered profile, never the edit index.
pub(all) enum RadiusEdit {
  InsertRadius(Double, Double)
  MoveRadius(Int32, Double)
  RemoveRadius(Int32)
}

///|
pub fn RadiusEdit::apply(
  edit : RadiusEdit,
  points : Array[(Double, Double)],
) -> Array[(Double, Double)] raise {
  let next = points.copy()
  match edit {
    InsertRadius(t, r) => {
      guard r > 0 && r.is_finite() else { fail("Enter a positive radius") }
      guard t > 0 &&
        t < 1 &&
        next.search_by(p => p.0 >= t) is Some(k) &&
        next[k].0 != t else {
        fail("Choose a free station between 0 and 1")
      }
      next.insert(k, (t, r))
    }
    MoveRadius(i, _) | RemoveRadius(i) => {
      guard i > 0 && i < next.length() - 1 else {
        fail("Select an interior station")
      }
      match edit {
        MoveRadius(_, u) => next[i] = (u, next[i].1)
        _ => ignore(next.remove(i))
      }
    }
  }
  guard next.length() >= 2 && next[0].0 == 0 && next[next.length() - 1].0 == 1 else {
    fail("Radius stations must span the full path")
  }
  for k in 1..<next.length() {
    guard next[k - 1].0 < next[k].0 else {
      fail("Keep the station between its neighbours")
    }
  }
  next
}
