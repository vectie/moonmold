///|
fn Studio::journal(s : Studio) -> Json {
  Json(Journal::{
    schema: BOOK,
    undo: s.undo,
    design: s.design.timeline,
    redo: s.redo,
  })
}

///|
extern "c" fn process_id() -> Int32 = "getpid"

///|
#borrow(src, dst)
extern "c" fn replace_file(src : Bytes, dst : Bytes) -> Int32 = "rename"

///|
fn fresh_file(stem : String, ext : String) -> String {
  let mut serial = 1
  let mut path = stem + ext
  while @fs.path_exists(path) || @fs.path_exists(path + ".tmp") {
    serial += 1
    path = stem + "-" + serial.to_string() + ext
  }
  path
}

///|
fn Studio::checkpoint(s : Studio) -> Unit {
  guard s.recovery is Some(path) else { return }
  try {
    let temp = path + ".tmp"
    @fs.write_file(
      temp,
      @utf8.encode(s.journal().stringify())[:],
      create_mode=CreateNew,
      sync=Full,
    )
    guard replace_file(
        @utf8.encode(temp + "\u0000"),
        @utf8.encode(path + "\u0000"),
      ) ==
      0 else {
      fail(s.l("Could not install recovery copy", "无法更新恢复文件"))
    }
  } catch {
    err =>
      s.message(
        s.l(
          "Edited in memory. Save a copy. ", "已在内存中修改，请另存。",
        ) +
        err.to_string(),
        problem=true,
      )
  }
}

///|
fn Studio::focus_step(s : Studio, i : Int32) -> Unit {
  s.select(None)
  if s.design.timeline.steps.get(i) is Some(f) {
    s.focus = Some(i)
    for k, p in s.design.parts {
      if p.id == f.part {
        s.tree = k
      }
    }
  }
}

///|
fn Studio::modify(s : Studio, m : Change) -> Unit raise {
  guard s.focus is Some(i) else { fail("Select a feature") }
  let t = s.design.timeline.change(i, m)
  let d = rebuild(t, Some(s.design))
  let page = s.page
  s.accept(d)
  let index = match m {
    Duplicate => i + 1
    Reorder(k) => k
    _ => i
  }
  let (notice, problem) = (s.notice, s.problem)
  s.focus_step(index.min(t.steps.length() - 1))
  s.page = page
  s.message(notice, problem~)
}

///|
fn Op::numbers(op : Op) -> Array[Double] {
  match op {
    BevelPair(_, _, x, y) => [x, y]
    Perimeter(_, n, _) => [n]
    Repeat(r) =>
      match r.kind {
        0 | 4 => [r.pitch, r.spacing]
        1 => [r.pitch]
        _ => []
      }
    Thicken(_, w) => [w]
    Skin(p) => if p.tool == Stitch { [] } else { [p.wall] }
    Routed(r) => if r.kind == PathCut { [r.span] } else { [r.span, r.angle] }
    Formed(recipe) => recipe.sizes()
    Mold(_, r) => [r.span, r.rise, r.wall]
    Row(_, r) => [r.diameter, r.pitch, r.shift]
    Build(r) =>
      if r.tool is (Thin | Taper | Both) {
        [r.amount, r.second]
      } else if r.tool is (ToFace | Through) {
        []
      } else {
        [r.amount]
      }
    Direct(_, Drill(h)) => [h.diameter, h.u, h.v]
    Direct(
      _,
      Offset(n)
      | Diameter(n)
      | Fillet(n, _)
      | Chamfer(n, _)
      | Hollow(n, _),
    )
    | Finish(_, Shell(n)) => [n]
    _ => []
  }
}

///|
fn Op::replace(op : Op, field : Int32, n : Double) -> Op raise {
  guard n.is_finite() && op.numbers().get(field) is Some(_) else {
    fail("Invalid dimension")
  }
  match op {
    Perimeter(k, _, round) => Perimeter(k, n, round)
    BevelPair(e, f, x, y) =>
      if field == 0 {
        BevelPair(e, f, n, y)
      } else {
        BevelPair(e, f, x, n)
      }
    Routed(r) =>
      Routed(if field == 0 { { ..r, span: n, } } else { { ..r, angle: n, } })
    Formed(recipe) => Formed(recipe.resize(field, n))
    Repeat(r) =>
      Repeat(if field == 0 { { ..r, pitch: n, } } else { { ..r, spacing: n, } })
    Thicken(i, _) => Thicken(i, n)
    Skin(p) => Skin({ ..p, wall: n, })
    Mold(k, r) =>
      Mold(
        k,
        match field {
          0 => { ..r, span: n, }
          1 => { ..r, rise: n, }
          _ => { ..r, wall: n, }
        },
      )
    Row(k, r) =>
      Row(
        k,
        match field {
          0 => { ..r, diameter: n, }
          1 => { ..r, pitch: n, }
          _ => { ..r, shift: n, }
        },
      )
    Build(r) =>
      Build(if field == 0 { { ..r, amount: n, } } else { { ..r, second: n, } })
    Direct(k, Drill(h)) =>
      Direct(
        k,
        Drill(
          match field {
            0 => { ..h, diameter: n, }
            1 => { ..h, u: n, }
            _ => { ..h, v: n, }
          },
        ),
      )
    Direct(k, Offset(_)) => Direct(k, Offset(n))
    Direct(k, Diameter(_)) => Direct(k, Diameter(n))
    Direct(k, Fillet(_, a)) => Direct(k, Fillet(n, a))
    Direct(k, Chamfer(_, a)) => Direct(k, Chamfer(n, a))
    Direct(k, Hollow(_, a)) => Direct(k, Hollow(n, a))
    Finish(k, Shell(_)) => Finish(k, Shell(n))
    _ => fail("Unsupported dimension")
  }
}

///|
fn Studio::submit(s : Studio) -> Unit raise {
  guard s.field is Some(field) && s.focus is Some(i) else { return }
  if field < 0 {
    s.modify(Rename(s.typed))
  } else {
    let op = s.design.timeline.steps[i].op
    s.modify(Redefine(op.replace(field, @string.parse_double(s.typed))))
  }
}
