///|
// Keep a single sweep and station list. Only the active editing view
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
  ["Passages", outer, Json(holes)]
}

///|
fn Loft::insert_all(s : Loft, t : Double) -> Loft raise {
  fn add(row : Loft) -> Loft raise {
    let next = Loft::read(row.source().insert_section(t))
    { ..row, authored: None, ts: next.ts, rows: next.rows, }
  }
  guard s.group is Some(g) else { return add(s) }
  WireGroup::{
    ..g,
    shell: add(g.shell),
    holes: g.holes.map(h => (h.0, add(h.1))),
  }.view()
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
