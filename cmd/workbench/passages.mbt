///|
// Keep one sweep and a common list of visible locations. Only the active editing view
// borrows the outer path. Inner sources are local Through contours.
priv struct WireGroup {
  shell : Loft
  holes : Array[(String, Loft)]
  active : Int32
}

///|
fn WireGroup::view(g : WireGroup) -> Loft {
  let s = if g.active == 0 { g.shell } else { g.holes[g.active - 1].1 }
  { ..s, group: Some(g), sweep: g.shell.sweep, }
}

///|
fn Loft::inner(s : Loft) -> Bool {
  s.group is Some(g) && g.active != 0
}

///|
fn Loft::assembled(s : Loft) -> Json {
  guard s.group is Some(g) else { return s.node() }
  // Retain the original solver seeds and edge correspondence of the
  // other loops when one contour changes.
  fn saved(row : Loft) -> Json {
    if row.authored is Some(node) {
      node
    } else {
      row.node()
    }
  }
  let outer = if g.active == 0 { s.node() } else { saved(g.shell) }
  if g.holes.is_empty() {
    return outer
  }
  let holes = g.holes.mapi((i, h) => {
    let node = if i + 1 == g.active {
      Loft::{ ..s, sweep: None, }.node()
    } else {
      saved(h.1)
    }
    (h.0, node)
  })
  ["IndependentPassages", outer, Json(holes)]
}

///|
fn Loft::without_passage(s : Loft) -> Loft raise {
  guard s.group is Some(g) && g.active > 0 else { fail("Select a passage") }
  let holes = g.holes.copy()
  ignore(holes.remove(g.active - 1))
  WireGroup::{ ..g, holes, active: 0, }.view()
}

///|
// Draft coordinates are in the first section plane. Follow the
// displacement of its vertex centre, leaving the hole size editable.
fn Loft::add_passage(
  s : Loft,
  edges : Array[@nurbs.Curve],
  plan : @sketch.SectionPlan,
) -> Loft raise {
  guard !s.inner() else { fail("Select the outer profile") }
  let g = s.group.unwrap_or({ shell: s, holes: [], active: 0, })
  let first = @sketch.profile_plane(s.rows[0]).inverse().point(s.centre(0))
  let rows = s.rows.mapi((i, row) => {
    let frame = @sketch.profile_plane(row)
    let delta = frame.inverse().point(s.centre(i)).sub(first)
    let place = frame.then(@solid.translation(@solid.v(delta.x, delta.y, 0)))
    edges.map(c => c.placed(place))
  })
  let rails = Array::makei(edges.length(), j => {
    @nurbs.spline(s.ts, rows.map(row => row[j].poles[0].point))
  })
  let bindings = if plan.active() { s.ts.map(t => plan.at(t, 1)) } else { [] }
  let hole = Loft::{
    rows,
    rails,
    ts: s.ts,
    links: [],
    bindings,
    status: (0, []),
    stop: None,
    authored: None,
    group: None,
    sweep: None,
  }
  let holes = g.holes.copy()
  let mut i = 1
  while holes.any(h => h.0 == "bore" + i.to_string()) {
    i += 1
  }
  holes.push(("bore" + i.to_string(), hole))
  WireGroup::{ ..g, holes, active: holes.length(), }.view()
}

///|
fn Loft::references(s : Loft, i : Int32) -> Array[Array[@nurbs.Curve]] {
  let out = []
  if s.group is Some(g) {
    if g.active > 0 {
      out.push(g.shell.rows[i])
    }
    for j, h in g.holes {
      if j + 1 != g.active {
        out.push(h.1.rows[i])
      }
    }
  }
  out
}

///|
// Changing a floor must leave even the selected solver seed untouched.
fn Editor::limit_passage(e : Editor, stop : @brep.PassageStop?) -> Json raise {
  guard e.stations is Some(set) &&
    set.driver.group is Some(g) &&
    g.active > 0 &&
    set.base is ["Passages" | "IndependentPassages", shell, Array(entries)] &&
    entries[g.active - 1] is [id, node] else {
    fail("Select a passage")
  }
  let original = if node is ["Blind", _, child] { child } else { node }
  let revised : Json = match stop {
    Some(limit) => ["Blind", Json(limit), original]
    None => original
  }
  if node == revised {
    return (e.wrap)(with_stations(set.base, set.marks))
  }
  let holes = entries.copy()
  holes[g.active - 1] = [id, revised]
  (e.wrap)(
    with_stations(["IndependentPassages", shell, Json(holes)], set.marks),
  )
}
