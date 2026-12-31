///|
fn Command::shop(c : Command) -> Bool {
  c is (Flange | Member | Plastic | Library)
}

///|
fn stock_forms() -> Array[ShopForm] {
  [Channel, Jog, Bead, ArcStock, Plate, PathStock]
}

///|
fn Station::recipe(a : Station) -> Stock raise {
  if a.op == Library {
    Catalog({
      form: stock_forms()[a.choices[0]],
      a: a.number(0),
      b: a.number(1),
      c: a.number(2),
      t: a.number(3),
      angle: a.number(4),
      radius: a.number(5),
      notch: a.number(6),
      k: a.number(7),
    })
  } else if a.op == Member {
    Beam(
      a.number(0),
      a.number(1),
      a.number(2),
      a.number(3),
      a.number(4),
      a.number(5),
    )
  } else {
    let edge = a.choices[0]
    Fold(
      a.number(0),
      a.number(1),
      a.number(2),
      a.number(3),
      a.number(4),
      a.number(5),
      a.number(6),
      edge == 1 || edge == 3,
      edge >= 2,
    )
  }
}

///|
fn Station::shop_edit(a : Station, s : Studio) -> Unit {
  guard s.focus is Some(i) &&
    s.design.timeline.steps.get(i) is Some(step) &&
    step.enabled &&
    i < s.design.timeline.cursor else {
    return
  }
  let fields = match (a.op, step.op) {
    (Library, Formed(Catalog(r))) => {
      a.choices[0] = stock_forms().search_by(f => f == r.form).unwrap()
      [r.a, r.b, r.c, r.t, r.angle, r.radius, r.notch, r.k]
    }
    (Flange, Formed(Fold(u, w, span, t, angle, r, k, notch, trim))) => {
      a.choices[0] = (if notch { 1 } else { 0 }) + (if trim { 2 } else { 0 })
      [u, w, span, t, angle, r, k]
    }
    (Member, Formed(Beam(length, w, h, t, left, right))) =>
      [length, w, h, t, left, right]
    (Plastic, Mold(key, r)) => {
      a.choices[0] = match r.kind {
        Rib => 0
        Boss => 1
        Clip => 2
        Lip => 3
        Groove => 4
      }
      a.support = Some(key)
      [r.span, r.rise, r.wall, r.u, r.w]
    }
    _ => return
  }
  for j, n in fields {
    a.values[j] = n.to_string()
  }
  a.editing = Some(i)
}

///|
fn Station::shop_build(a : Station, s : Studio) -> Design raise {
  let d = s.design
  let t = d.timeline
  let (part, op) = if a.op == Plastic {
    let key = if a.picks.is_empty() && a.support is Some(k) {
      k
    } else {
      a.key_at(s, 0)
    }
    let recipe : Molding = {
      kind: [Detail::Rib, Boss, Clip, Lip, Groove][a.choices[0]],
      span: a.number(0),
      rise: a.number(1),
      wall: a.number(2),
      u: a.number(3),
      w: a.number(4),
    }
    (key.occurrence, Op::Mold(key, recipe))
  } else {
    ("part-" + t.next_id(), Formed(a.recipe()))
  }
  let next = if a.editing is Some(i) {
    if a.op == Plastic && part != t.steps[i].part {
      fail("Pick the same component")
    }
    t.change(i, Redefine(op))
  } else {
    t.add(part, op)
  }
  let after = rebuild(next, Some(d))
  if a.op == Plastic {
    let prior = if a.editing is Some(i) {
      rebuild({ ..t, cursor: i, }, Some(d))
    } else {
      d
    }
    let formed = if a.editing is Some(i) {
      rebuild({ ..next, cursor: i + 1, }, Some(prior))
    } else {
      after
    }
    let before = prior.body(part).properties().volume_mm3
    let delta = formed.body(part).properties().volume_mm3 - before
    guard (if a.choices[0] == 4 { delta < -1.0e-8 } else { delta > 1.0e-8 }) &&
      formed.body(part).shells.length() == prior.body(part).shells.length() else {
      fail("Detail must intersect the selected solid")
    }
  }
  after
}

///|
fn Stock::review(r : Stock, timeline? : Timeline) -> (Json, Design?) raise {
  let (form, details) = r.compile(false, timeline?)
  let made = Studio::new(stock(form, "formed"), 500, 400).design
  let body = made.parts[0].body
  let (lo, hi) = body.bounds()
  let pattern = if r is Fold(_, _, _, _, _, _, _, _, _) ||
    (r is Catalog(q) && q.develops()) {
    let flat = r.compile(true, timeline?).0
    Some(Studio::new(stock(flat, "development"), 500, 400).design)
  } else {
    None
  }
  let report : Json = {
    "schema": "vectie.moonmold.stock-review.v1",
    "authority": "review-only",
    "stock": details,
    "formed_span_mm": Json(hi.sub(lo)),
    "formed_volume_mm3": made.parts[0].volume,
    "flat_span_mm": Json(
      pattern.map(d => {
        let (a, b) = d.bounds()
        b.sub(a)
      }),
    ),
    "flat_volume_mm3": Json(pattern.map(d => d.parts[0].volume)),
    "flat_scene": Json(pattern.map(d => d.source)),
  }
  (report, pattern)
}
