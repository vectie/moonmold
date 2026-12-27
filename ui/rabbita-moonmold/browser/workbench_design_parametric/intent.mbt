///|
#derive(Eq, FromJson, ToJson)
priv struct Instruction {
  op : String
  args : Array[Double]
}

///|
#derive(FromJson, ToJson)
priv struct Proposal {
  steps : Array[Instruction]
  question : String
}

///|
#derive(FromJson, ToJson)
priv struct Intent {
  request : String
  model : String
  face : String
  focus : Int32
  manual : Bool
}

///|
fn receipt(raw : Json) -> Intent raise {
  let r : Intent = @json.from_json(raw)
  guard Json(r) == raw &&
    string(call(v(r.request), "trim", [])).length() > 0 &&
    r.request.length() <= 1500 &&
    r.model == "qwen3:4b-instruct" &&
    r.focus >= -2 &&
    r.face is ("+Z" | "-Z" | "+Y" | "-Y" | "+X" | "-X") else {
    fail("Invalid modeling intent")
  }
  r
}

///|
fn proposal(raw : Json) -> Proposal raise {
  let normalized = match raw {
    Object(o) if o.contains("steps") && o.length() == 1 =>
      ({ "steps": o["steps"], "question": "" } : Json)
    _ => raw
  }
  let p : Proposal = @json.from_json(normalized)
  guard Json(p) == normalized &&
    p.steps.length() <= 12 &&
    p.question.length() <= 500 else {
    fail("Invalid plan")
  }
  p
}

///|
fn centred(face : String, profile : Profile, u : Double, v : Double) -> Sketch {
  { face, profile, u, v, anchor_u: "mid", anchor_v: "mid", pattern: Single, }
}

///|
fn addition(face : String, a : Instruction) -> Operation raise {
  match (a.op, a.args) {
    ("round", [r]) if face == "+Z" => Round(r)
    ("chamfer", [r]) if face == "+Z" => Chamfer(r)
    ("shell", [t]) if face == "+Z" => Shell(t)
    ("corner_holes", [d, m]) =>
      Through({
        ..centred(face, Circle(d), m, m),
        anchor_u: "min",
        anchor_v: "min",
        pattern: Four,
      })
    ("hole_ring", [d, r, n]) if n >= 2 &&
      n <= 32 &&
      n.to_int().to_double() == n &&
      size_ok(r) =>
      Through({
        ..centred(face, Circle(d), r, 0),
        pattern: Circular(n.to_int()),
      })
    ("hole", [d, u, v]) => Through(centred(face, Circle(d), u, v))
    ("slot", [w, d, u, v]) => Through(centred(face, Slot(w, d), u, v))
    ("pocket", [w, d, h, u, v]) =>
      Pocket(centred(face, Rectangle(w, d), u, v), h)
    ("pad", [w, d, h, u, v]) => Extrude(centred(face, Rectangle(w, d), u, v), h)
    _ => fail("Check the selected face, operation and dimensions")
  }
}

///|
fn resize(base : Stock, a : Instruction) -> Stock raise {
  match (base, a.op, a.args) {
    (Box(_, d, h), "width", [x]) => Box(x, d, h)
    (Box(w, _, h), "depth", [x]) => Box(w, x, h)
    (Box(w, d, _), "height", [x]) => Box(w, d, x)
    (Cylinder(_, _, h, n), "diameter", [x]) => Cylinder(x, x, h, n)
    (Cylinder(d, _, _, n), "height", [x]) => Cylinder(d, d, x, n)
    _ => fail("Check the selected target and dimensions")
  }
}

///|
fn adjust(op : Operation, a : Instruction) -> Operation raise {
  guard a.args is [x] && size_ok(x) else {
    fail("Check the selected target and dimensions")
  }
  match (op, a.op) {
    (Round(_), "radius") => Round(x)
    (Chamfer(_), "inset") => Chamfer(x)
    (Shell(_), "thickness") => Shell(x)
    (Pocket(s, _), "height") => Pocket(s, x)
    (Extrude(s, _), "height") => Extrude(s, x)
    _ => {
      guard sketch(op) is Some(s) else {
        fail("Check the selected target and dimensions")
      }
      let updated = match (s.profile, a.op) {
        (Circle(_), "diameter") => { ..s, profile: Circle(x), }
        (Rectangle(_, d), "width") => { ..s, profile: Rectangle(x, d), }
        (Rectangle(w, _), "depth") => { ..s, profile: Rectangle(w, x), }
        (Slot(w, _), "width") => { ..s, profile: Slot(w, x), }
        (_, "inset") if s.pattern is Four &&
          s.anchor_u == "min" &&
          s.anchor_v == "min" => { ..s, u: x, v: x, }
        _ => fail("Check the selected target and dimensions")
      }
      replace_sketch(op, updated)
    }
  }
}

///|
// The caller binds the part, datum and feature identity before inference.
// -1 appends to a face, 0 edits stock, a positive id edits that one feature.
fn compile_plan(
  source : Tree?,
  face : String,
  focus : Int32,
  p : Proposal,
  context~ : Context? = None,
) -> Tree raise {
  guard p.question == "" && !p.steps.is_empty() && p.steps.length() <= 12 else {
    fail("Specify the part and its dimensions in mm")
  }
  let mut tree : Tree = match source {
    Some(t) => { ..t, steps: t.steps.copy(), rules: t.rules.copy(), }
    None => {
      guard focus == -1 && face == "+Z" else {
        fail("Start with a box or cylinder")
      }
      let first = p.steps[0]
      match (first.op, first.args) {
        ("fit_box", [w, d, h, gap, wall]) if p.steps.length() == 1 =>
          fit_box(w, d, h, gap, wall)
        ("box", [w, d, h]) =>
          { base: Box(w, d, h), steps: [], next_id: 1, rules: [], }
        ("cylinder", [d, h]) =>
          { base: Cylinder(d, d, h, 48), steps: [], next_id: 1, rules: [], }
        ("bracket", [w, d, h, t]) if t < d && t < h => {
          let sk = {
            ..centred("+Z", Rectangle(w, t), 0, t / 2),
            anchor_v: "max",
          }
          {
            base: Box(w, d, t),
            steps: [{ id: 1, enabled: true, operation: Extrude(sk, h - t), }],
            next_id: 2,
            rules: [],
          }
        }
        _ => fail("Start with a box or cylinder")
      }
    }
  }
  ignore(plane(tree.base, face))
  for index, a in p.steps {
    if source is None && index == 0 {
      continue
    }
    if focus == -1 {
      guard tree.steps.length() < 32 && tree.next_id < 2147483647 else {
        fail("Feature limit reached")
      }
      let key = tree.next_id.to_string() + "."
      let operation = match (context, a.op, a.args) {
        (Some(c), "wall_slot", [length, width, u, v]) if c.index == 0 &&
          face is ("+X" | "-X") &&
          c.members[0].tree.steps is [{ operation: Shell(wall), .. }] => {
          tree.rules.push(Link(key + "distance", "1.wall", 1, 0))
          Pocket(centred(face, Slot(length, width), u, v), wall)
        }
        (Some(c), "vent_row", [d, n, inset, y]) if c.index == 1 &&
          face is ("+Z" | "-Z") &&
          n >= 2 &&
          n <= 32 &&
          n.to_int().to_double() == n &&
          size_ok(inset) &&
          tree.base is Box(w, _, _) &&
          w - 2 * inset >= (n - 1) * d => {
          tree.rules.push(
            Reference(
              key + "du",
              c.id(0),
              "width",
              1 / (n - 1),
              -2 * inset / (n - 1),
            ),
          )
          Through({
            ..centred(face, Circle(d), inset, y),
            anchor_u: "min",
            pattern: Linear(n.to_int(), (w - 2 * inset) / (n - 1), 0),
          })
        }
        _ => addition(face, a)
      }
      tree.steps.push({ id: tree.next_id, enabled: true, operation, })
      tree = { ..tree, next_id: tree.next_id + 1, }
    } else if focus == -2 {
      guard tree.rules.search_by(r => r is Fit(_, _, _, _, _)) is Some(i) &&
        tree.rules[i] is Fit(id, w, d, h, g) &&
        a.args is [x] else {
        fail("Check the selected target and dimensions")
      }
      tree.rules[i] = match a.op {
        "width" => Fit(id, x, d, h, g)
        "depth" => Fit(id, w, x, h, g)
        "height" => Fit(id, w, d, x, g)
        "clearance" => Fit(id, w, d, h, x)
        _ => fail("Check the selected target and dimensions")
      }
    } else if focus == 0 {
      tree = { ..tree, base: resize(tree.base, a), }
    } else {
      guard tree.steps.search_by(f => f.id == focus) is Some(i) else {
        fail("Select a feature")
      }
      let f = tree.steps[i]
      match (a.op, a.args) {
        ("remove", []) if p.steps.length() == 1 =>
          tree.steps.remove(i) |> ignore
        ("suppress", []) => tree.steps[i] = { ..f, enabled: false, }
        ("resume", []) => tree.steps[i] = { ..f, enabled: true, }
        _ => tree.steps[i] = { ..f, operation: adjust(f.operation, a), }
      }
    }
  }
  tree = match context {
    None => solve(tree, previous=source)
    Some(c) => {
      if source is Some(t) {
        let old = dimensions(t)
        for d in dimensions(tree) {
          if driven(tree, d.key) &&
            old.any(x => x.key == d.key && x.value != d.value) {
            constraint_error(
              l(
                "Edit the driving rule in Constraints.", "请在约束中修改驱动来源。",
              ),
            )
          }
        }
      }
      resolve_group(c, tree)[c.index]
    }
  }
  guard !(source is Some(t) && Json(tree) == Json(t)) else {
    fail("No dimension changed")
  }
  ignore(build(tree))
  tree
}
