///|
// All lengths are mm. References are looked up in an enumerated catalogue.
// No source string is interpreted as a property path or an expression.
#derive(FromJson, ToJson)
priv enum Rule {
  Reference(String, String, String, Double, Double)
  Input(String, Double)
  Lock(String, Double)
  Link(String, String, Double, Double)
  Align(Int32, String, Int32, Double)
  Range(String, Double, Double, Double)
  Fit(Int32, Double, Double, Double, Double)
}

///|
priv struct Dimension {
  key : String
  label : String
  value : Double
}

///|
fn dimensions(t : Tree) -> Array[Dimension] {
  let rows = []
  fn add(key : String, label : String, value : Double) {
    rows.push(Dimension::{ key, label, value, })
  }
  match t.base {
    Box(w, d, h) => {
      add("width", l("Width", "宽度"), w)
      add("depth", l("Depth", "深度"), d)
      add("height", l("Height", "高度"), h)
    }
    Cylinder(d, _, h, _) => {
      add("diameter", l("Diameter", "直径"), d)
      add("height", l("Height", "高度"), h)
    }
  }
  for f in t.steps {
    fn dim(key : String, label : String, x : Double) {
      add(
        f.id.to_string() + "." + key,
        f.id.to_string() + " · " + name(f.operation) + " · " + label,
        x,
      )
    }
    match f.operation {
      Round(r) => dim("radius", l("Radius", "半径"), r)
      Chamfer(c) => dim("setback", l("Setback", "边距"), c)
      Shell(w) => dim("wall", l("Wall", "壁厚"), w)
      Through(s) | Pocket(s, _) | Extrude(s, _) => {
        match s.profile {
          Circle(d) => dim("diameter", l("Diameter", "直径"), d)
          Rectangle(w, h) | Slot(w, h) => {
            dim("length", l("Length", "长度"), w)
            dim("width", l("Width", "宽度"), h)
          }
        }
        dim("u", l("U offset", "U 偏移"), s.u)
        dim("v", l("V offset", "V 偏移"), s.v)
        if s.pattern is Linear(_, x, y) {
          dim("du", l("U pitch", "U 间距"), x)
          dim("dv", l("V pitch", "V 间距"), y)
        }
        if f.operation is (Pocket(_, z) | Extrude(_, z)) {
          dim("distance", l("Distance", "距离"), z)
        }
      }
    }
  }
  rows
}

///|
fn materialize(t : Tree, values : Map[String, Double]) -> Tree {
  let base : Stock = match t.base {
    Box(_, _, _) => Box(values["width"], values["depth"], values["height"])
    Cylinder(_, _, _, n) =>
      Cylinder(values["diameter"], values["diameter"], values["height"], n)
  }
  let steps = t.steps.map(f => {
    fn get_dim(key : String) -> Double {
      values[f.id.to_string() + "." + key]
    }
    let operation : Operation = match f.operation {
      Round(_) => Round(get_dim("radius"))
      Chamfer(_) => Chamfer(get_dim("setback"))
      Shell(_) => Shell(get_dim("wall"))
      Through(s) | Pocket(s, _) | Extrude(s, _) => {
        let profile : Profile = match s.profile {
          Circle(_) => Circle(get_dim("diameter"))
          Rectangle(_, _) => Rectangle(get_dim("length"), get_dim("width"))
          Slot(_, _) => Slot(get_dim("length"), get_dim("width"))
        }
        let pattern : Pattern = match s.pattern {
          Linear(n, _, _) => Linear(n, get_dim("du"), get_dim("dv"))
          _ => s.pattern
        }
        let sketch = {
          ..s,
          profile,
          pattern,
          u: get_dim("u"),
          v: get_dim("v"),
        }
        match f.operation {
          Extrude(_, _) => Extrude(sketch, get_dim("distance"))
          Pocket(_, _) => Pocket(sketch, get_dim("distance"))
          _ => Through(sketch)
        }
      }
    }
    { ..f, operation, }
  })
  { ..t, base, steps, }
}

///|
fn drivers(rule : Rule) -> Array[String] {
  match rule {
    Lock(k, _) | Link(k, _, _, _) | Reference(k, _, _, _, _) => [k]
    Align(id, axis, _, _) => [id.to_string() + "." + axis]
    Fit(_, _, _, _, _) => ["width", "depth", "height"]
    _ => []
  }
}

///|
fn driven(t : Tree, key : String) -> Bool {
  t.rules.any(r => drivers(r).contains(key))
}

///|
fn label_for(rows : Array[Dimension], key : String) -> String {
  for row in rows {
    if row.key == key {
      return row.label
    }
  }
  key
}

///|
fn constraint_error(s : String) -> Unit raise {
  fail("Constraint · " + s)
}

///|
fn fit_feature(t : Tree, id : Int32) -> Double raise {
  let active = t.steps.filter(f => f.enabled)
  guard t.base is Box(_, _, _) &&
    active.length() == 1 &&
    active[0].id == id &&
    active[0].operation is Shell(w) else {
    fail(
      "Constraint · " +
      l(
        "Keep just the rectangular shell enabled or remove the fit requirement.",
        "请只启用矩形抽壳，或移除容纳要求。",
      ),
    )
  }
  w
}

///|
fn solve(t : Tree, previous~ : Tree? = None) -> Tree raise {
  if t.rules.is_empty() {
    return t
  }
  guard t.rules.length() <= 64 else {
    fail(
      "Constraint · " +
      l("Use up to 64 rules.", "每个零件最多 64 条规则。"),
    )
  }
  let rows = dimensions(t)
  let values : Map[String, Double] = Map([])
  let old : Map[String, Double] = Map([])
  if previous is Some(p) {
    for d in dimensions(p) {
      old[d.key] = d.value
    }
  }
  for d in rows {
    values[d.key] = d.value
  }
  let alignment : Map[String, (String, Double)] = Map([])
  let parents : Map[String, (String, Double, Double)] = Map([])
  let limits : Map[String, Bool] = Map([])
  let targets : Map[String, Bool] = Map([])
  fn require_dim(key : String) -> Unit raise {
    if !values.contains(key) || key.has_prefix("$") {
      constraint_error(l("Missing dimension ", "缺少尺寸 ") + key)
    }
  }
  for r in t.rules {
    for k in drivers(r) {
      require_dim(k)
      if targets.contains(k) {
        constraint_error(
          label_for(rows, k) +
          l(
            " has two drivers. Remove one.", " 有两个驱动来源，请移除其一。",
          ),
        )
      }
      if old.get(k) is Some(x) && x != values[k] {
        constraint_error(
          label_for(rows, k) +
          l(
            " is driven. Edit its source in Features → Constraints.", " 由约束驱动，请在特征 → 约束修改来源。",
          ),
        )
      }
      targets[k] = true
    }
    match r {
      Reference(_, _, _, _, _) =>
        constraint_error(
          l(
            "Choose a linked member for an external reference.", "跨零件引用需要联动的装配成员。",
          ),
        )
      Input(label, x) => {
        let key = "$" + label
        if label == "" ||
          label.length() > 48 ||
          string(call(v(label), "trim", [])) != label ||
          values.contains(key) ||
          !(x.abs() <= 2000000) {
          constraint_error(
            l(
              "Use a unique variable name and a finite length.", "请使用唯一的变量名和有效长度。",
            ),
          )
        }
        values[key] = x
      }
      Lock(k, x) => values[k] = x
      Link(k, source, factor, offset) => {
        if !(factor.abs() > 0 &&
          factor.abs() <= 2000000 &&
          offset.abs() <= 2000000) {
          constraint_error(
            l(
              "Use a nonzero ratio and a finite offset.", "比例不能为零，偏移必须有效。",
            ),
          )
        }
        parents[k] = (source, factor, offset)
      }
      Align(id, axis, ref_id, delta) => {
        guard axis is ("u" | "v") && delta.abs() <= 2000000 else {
          fail(
            "Constraint · " +
            l(
              "Choose U or V and a valid offset.", "请选择 U 或 V，并输入有效偏移。",
            ),
          )
        }
        let a = sketch_ref(t, id)
        let (ka, sign_a) = datum_terms(a, axis)
        let key = id.to_string() + "." + axis
        let kb = if ref_id == 0 {
          values[key] = delta * sign_a
          0.5
        } else {
          let b = sketch_ref(t, ref_id)
          if a.face != b.face {
            constraint_error(
              l(
                "Align sketches on the same stock face.", "只能对齐同一基准面上的草图。",
              ),
            )
          }
          let (kb, sign_b) = datum_terms(b, axis)
          parents[key] = (
            ref_id.to_string() + "." + axis,
            sign_a * sign_b,
            sign_a * delta,
          )
          kb
        }
        if ka != kb {
          let extent = match a.face {
            "+X" | "-X" => if axis == "u" { "depth" } else { "height" }
            "+Y" | "-Y" => if axis == "u" { "height" } else { "width" }
            _ =>
              if t.base is Cylinder(_, _, _, _) {
                "diameter"
              } else if axis == "u" {
                "width"
              } else {
                "depth"
              }
          }
          alignment[key] = (extent, (kb - ka) * sign_a)
        }
      }
      Range(k, low, high, want) => {
        require_dim(k)
        if limits.contains(k) ||
          !(low >= -2000000 && low <= want && want <= high && high <= 2000000) {
          constraint_error(
            label_for(rows, k) +
            l(
              " needs one range with the preference inside it.", " 只能设置一个范围，偏好值须在范围内。",
            ),
          )
        }
        limits[k] = true
      }
      Fit(id, w, d, h, gap) => {
        ignore(fit_feature(t, id))
        if !(size_ok(w) &&
          size_ok(d) &&
          size_ok(h) &&
          gap >= 0 &&
          gap <= 2000000) {
          constraint_error(
            l(
              "Use positive item dimensions and a nonnegative side clearance.", "物品尺寸必须为正，单侧间隙不能为负。",
            ),
          )
        }
        let wall = id.to_string() + ".wall"
        parents["width"] = (wall, 2, w + 2 * gap)
        parents["depth"] = (wall, 2, d + 2 * gap)
        parents["height"] = (wall, 1, h)
      }
    }
  }
  let done : Map[String, Bool] = Map([])
  let visiting : Map[String, Bool] = Map([])
  fn evaluate(key : String) -> Double raise {
    guard values.get(key) is Some(initial) else {
      fail("Constraint · " + l("Missing source ", "缺少来源 ") + key)
    }
    if done.contains(key) {
      return initial
    }
    if visiting.contains(key) {
      constraint_error(
        l("Dependency cycle at ", "循环依赖位于 ") + label_for(rows, key),
      )
    }
    visiting[key] = true
    let x = match parents.get(key) {
      None => initial
      Some((source, k, b)) => evaluate(source) * k + b
    }
    let x = match alignment.get(key) {
      None => x
      Some((extent, k)) => x + evaluate(extent) * k
    }
    if !(x.abs() <= 2000000) {
      constraint_error(
        label_for(rows, key) +
        l(" is outside the model range.", " 超出建模范围。"),
      )
    }
    done[key] = true
    values[key] = x
    x
  }
  for row in rows {
    ignore(evaluate(row.key))
  }
  for r in t.rules {
    if r is Range(k, low, high, _) {
      let x = values[k]
      if x < low || x > high {
        constraint_error(
          label_for(rows, k) +
          " " +
          x.to_string() +
          l(" mm outside ", " mm 超出范围 ") +
          low.to_string() +
          "–" +
          high.to_string() +
          " mm",
        )
      }
    }
  }
  let result = materialize(t, values)
  for r in t.rules {
    if r is Fit(id, w, d, h, g) {
      let thickness = fit_feature(result, id)
      guard result.base is Box(a, b, c) &&
        ((a - 2 * thickness - w) / 2 - g).abs() < 0.0000001 &&
        ((b - 2 * thickness - d) / 2 - g).abs() < 0.0000001 &&
        (c - thickness - h).abs() < 0.0000001 else {
        constraint_error(
          l(
            "Cavity does not meet the item requirement.", "内腔未满足容纳要求。",
          ),
        )
        return t
      }
    }
  }
  result
}

///|
fn fit_box(
  w : Double,
  d : Double,
  h : Double,
  gap : Double,
  wall : Double,
) -> Tree raise {
  solve({
    base: Box(w, d, h),
    steps: [{ id: 1, enabled: true, operation: Shell(wall), }],
    next_id: 2,
    rules: [Fit(1, w, d, h, gap)],
  })
}

///|
fn verified(tree : Tree) -> Tree raise {
  if !tree.rules.is_empty() && Json(solve(tree)) != Json(tree) {
    constraint_error(
      l(
        "Stored geometry disagrees with its requirements.", "保存的尺寸与约束求解结果不符。",
      ),
    )
  }
  tree
}

///|
fn propagate(tree : V, before : V) -> V {
  try {
    let source = decode(parsed(before))
    native(Json(solve(decode(parsed(tree)), previous=Some(source))))
  } catch {
    e => @host.throw_value(create("Error", [v(message(e))]))
  }
}

///|
// A face coordinate is origin fraction × extent + sign × stored offset.
// Equal anchors cancel the extent dependency, even at the far edge.
fn datum_terms(s : Sketch, axis : String) -> (Double, Double) {
  match (if axis == "u" { s.anchor_u } else { s.anchor_v }) {
    "min" => (0, 1)
    "max" => (1, -1)
    _ => (0.5, 1)
  }
}

///|
fn sketch_ref(t : Tree, id : Int32) -> Sketch raise {
  for f in t.steps {
    if f.id == id && f.enabled && sketch(f.operation) is Some(s) {
      return s
    }
  }
  fail(
    "Constraint · " +
    l("Missing or suppressed sketch ", "草图缺失或已抑制 ") +
    id.to_string(),
  )
}
