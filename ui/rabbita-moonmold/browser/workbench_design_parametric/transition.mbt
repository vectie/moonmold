///|
// Imported parents are embedded open-sheet recipes. The built-in
// pair follows the current sketch rectangle and remains editable.
#derive(Eq, FromJson, ToJson)
priv struct BridgeEnd {
  live : LiveTrim?
  parent : @brep.Sheet?
  shift : V3
  crown : Double
  bow : Double
  join : @brep.TrimJoin
}

///|
#derive(Eq, FromJson, ToJson)
priv struct TransitionSpec {
  first : BridgeEnd
  last : BridgeEnd
  thickness : Double
}

///|
fn BridgeEnd::initial(end : Bool) -> BridgeEnd {
  {
    live: None,
    parent: None,
    shift: vec(0, 0, if end { 8 } else { 2 }),
    crown: if end {
      -1.5
    } else {
      1.5
    },
    bow: if end {
      -0.12
    } else {
      0.18
    },
    join: {
      loop_name: "rim",
      edge: if end {
        3
      } else {
        1
      },
      from_t: if end {
        1
      } else {
        0
      },
      to_t: if end {
        0
      } else {
        1
      },
      order: 2,
      scale: 0.7,
    },
  }
}

///|
fn TransitionSpec::initial() -> TransitionSpec {
  {
    first: BridgeEnd::initial(false),
    last: BridgeEnd::initial(true),
    thickness: 1,
  }
}

///|
fn TransitionSpec::port(s : TransitionSpec, end : Bool) -> BridgeEnd {
  if end {
    s.last
  } else {
    s.first
  }
}

///|
fn TransitionSpec::replace(
  s : TransitionSpec,
  end : Bool,
  p : BridgeEnd,
) -> TransitionSpec {
  if end {
    { ..s, last: p, }
  } else {
    { ..s, first: p, }
  }
}

///|
fn BridgeEnd::sheet(
  p : BridgeEnd,
  end : Bool,
  trims : Array[(String, Trim)],
) -> @brep.Sheet raise {
  guard p.live is None else {
    fail("Resolve the live trim before constructing the transition")
  }
  guard p.shift.valid() else { fail("Check parent placement") }
  if p.parent is Some(s) {
    return if p.shift == vec(0, 0, 0) {
      s
    } else {
      Shift(s, p.shift.native_vec())
    }
  }
  guard p.crown.abs() <= 10000 && p.bow.abs() <= 0.45 else {
    fail("Keep trim bow between −45% and 45%")
  }
  let marks = rectangle_marks(trims, 0.5, 0.5)
  let a = marks[0]
  let b = marks[8]
  let rows = Array::makei(3, i => {
    let x = a.x +
      (b.x - a.x) * ((if end { 0.6 } else { 0.0 }) + 0.2 * i.to_double())
    let z = if (end && i == 2) || (!end && i == 0) { p.crown } else { 0.0 }
    [a.y, b.y].map(y => @nurbs.Pole::{ point: @solid.v(x, y, z), weight: 1, })
  })
  let patch = @nurbs.surface(@nurbs.bezier(2), @nurbs.bezier(1), rows)
  let u = if end { 0.25 } else { 0.75 }
  let lo = if end { u } else { 0.0 }
  let hi = if end { 1.0 } else { u }
  fn pole(x : Double, y : Double) -> @nurbs.Pole {
    { point: @solid.v(x, y, 0), weight: 1, }
  }
  let corners = [pole(lo, 0), pole(hi, 0), pole(hi, 1), pole(lo, 1)]
  let edges = corners.mapi((i, pt) => {
    let q = corners[(i + 1) % 4]
    if i == (if end { 3 } else { 1 }) {
      @nurbs.curve(@nurbs.bezier(2), [pt, pole(u + p.bow, 0.5), q])
    } else {
      @nurbs.curve(@nurbs.bezier(1), [pt, q])
    }
  })
  Shift(
    Bound(Net(patch), [{ name: "rim", outer: true, edges, }]),
    p.shift.native_vec(),
  )
}

///|
fn TransitionSpec::recipe(
  s : TransitionSpec,
  trims : Array[(String, Trim)],
) -> @brep.Sheet raise {
  guard s.thickness.abs() > PANEL_FIT_MM && s.thickness.abs() <= 10000 else {
    fail("Check the transition thickness")
  }
  BlendTrims(
    s.first.sheet(false, trims),
    s.first.join,
    s.last.sheet(true, trims),
    s.last.join,
  )
}

///|
fn TransitionSpec::revise(
  s : TransitionSpec,
  step : Instruction,
) -> TransitionSpec raise {
  if step.op == "thickness" &&
    step.args is [n] &&
    n.abs() > PANEL_FIT_MM &&
    n.abs() <= 10000 {
    return { ..s, thickness: n, }
  }
  guard step.args is [side, ..] &&
    (side == 1 || side == 2) &&
    step.args.all(n => n.is_finite()) else {
    fail("Choose end 1 or 2")
  }
  let end = side == 2
  let p = s.port(end)
  let q = match (step.op, step.args) {
    ("trim_join", [_, k, r]) if k.floor() == k && k >= 0 && k <= 2 && r > 0 =>
      { ..p, join: { ..p.join, order: k.to_int(), scale: r, }, }
    ("trim_interval", [_, a, b]) if a >= 0 &&
      a <= 100 &&
      b >= 0 &&
      b <= 100 &&
      a != b => { ..p, join: { ..p.join, from_t: a / 100, to_t: b / 100, }, }
    ("trim_bow", [_, v]) if p.live is None && p.parent is None && v.abs() <= 45 =>
      { ..p, bow: v / 100, }
    ("sheet_rise", [_, v]) if p.live is None && v.abs() <= 10000 =>
      { ..p, shift: { ..p.shift, z: v, }, }
    _ => fail("Invalid transition suggestion")
  }
  s.replace(end, q)
}
