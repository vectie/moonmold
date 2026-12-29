///|
let path_axes : Array[(String, @sketch.Axis)] = [
  ("fx", X),
  ("fy", Y),
  ("fz", Z),
]

///|
// Edit the sketch, not the solved curve. Construction points can be
// absent from the ordered rail, and rail IDs need not be consecutive.
fn edit_path(
  plan : @sketch.Spatial,
  solved : @sketch.Path,
  i : Int32,
  action : String,
  fields : Map[String, String],
  field : (String) -> String raise,
  value : (String) -> Double raise,
) -> @sketch.Spatial raise {
  fn number(key : String) -> Int32 raise {
    @string.parse_int(field(key))
  }
  if action == "point" {
    let id = solved.points[i].0
    let points = plan.points.copy()
    points[i] = (id, @solid.v(value("px"), value("py"), value("pz")))
    let free = plan.free.filter(pair => pair.0 != id)
    for (key, axis) in path_axes {
      if fields.contains(key) {
        free.push((id, axis))
      }
    }
    let rail = match plan.rail {
      Rational(ids, d, knots, weights) => {
        let ws = weights.copy()
        for j, k in ids {
          if k == id {
            ws[j] = value("w\{j}")
          }
        }
        @sketch.Rational(ids, d, knots, ws)
      }
      other => other
    }
    return { ..plan, points, free, rail, }
  }
  let rules = plan.rules.copy()
  if action == "relation" {
    let a = number("a")
    let b = number("b")
    let rule : @sketch.Relation = match field("kind") {
      "x" => Offset(a, b, X, value("d"))
      "y" => Offset(a, b, Y, value("d"))
      "z" => Offset(a, b, Z, value("d"))
      "length" => Length(a, b, value("d"))
      "angle" => Angle(a, b, number("c"), value("d"))
      "coincident" => Coincident(a, b)
      "midpoint" => Midpoint(a, b, number("c"))
      "line" => OnLine(a, b, number("c"))
      "plane" => OnPlane(a, b, number("c"), number("e"))
      _ => fail("Unknown path constraint")
    }
    rules.push(rule)
  } else {
    let k = number("rule") - 1
    guard rules.get(k) is Some(rule) else { fail("Unknown path constraint") }
    if action == "dimension" {
      rules[k] = rule.with_value(value("d"))
    } else {
      ignore(rules.remove(k))
      return { ..plan, points: solved.points, rules, }
    }
  }
  { ..plan, rules, }
}

///|
fn path_rules(
  plan : @sketch.Spatial,
  solution : @sketch.Path,
  l : (String, String) -> String,
  put : (String) -> Unit,
  start : () -> Unit,
  button : (String, String, String) -> Unit,
  field : (String, String, Double) -> Unit,
) -> Unit {
  put(
    "<details><summary>" +
    l("Path constraints", "路径约束") +
    " · \{plan.rules.length()}</summary>",
  )
  for i, rule in plan.rules {
    let (name, measure) : (String, Double?) = match rule {
      Offset(a, b, axis, d) =>
        ("P\{a} → P\{b} · Δ" + axis_name(axis), Some(d))
      Length(a, b, d) => (l("Length", "距离") + " · P\{a} P\{b}", Some(d))
      Angle(a, b, c, d) => ("∠ P\{a} P\{b} P\{c}", Some(d))
      Midpoint(a, b, c) =>
        (l("Midpoint", "中点") + " · P\{a} (P\{b} P\{c})", None)
      Coincident(a, b) => (l("Coincident", "重合") + " · P\{a} P\{b}", None)
      OnLine(a, b, c) =>
        (l("On line", "在线上") + " · P\{a} (P\{b} P\{c})", None)
      OnPlane(a, b, c, d) =>
        (l("On plane", "在面上") + " · P\{a} (P\{b} P\{c} P\{d})", None)
    }
    start()
    put("<input type=hidden name=rule value='\{i+1}'><p>#\{i+1} · \{name}</p>")
    if solution.redundant.contains(i + 1) {
      put("<p>" + l("Redundant", "冗余约束") + "</p>")
    }
    if measure is Some(v) {
      field("d", if rule is Angle(_, _, _, _) { "°" } else { "mm" }, v)
      button("dimension", l("Update", "修改尺寸"), "")
    }
    button(
      "unrule",
      l("Remove #", "移除 #") + (i + 1).to_string(),
      "formnovalidate",
    )
    put("</form>")
  }
  put(
    "</details><details><summary>" +
    l("Add constraint", "添加约束") +
    "</summary>",
  )
  start()
  put(
    "<select name=kind aria-label='" +
    l("Relation", "约束类型") +
    "' style='width:100%'>",
  )
  for
    (k, text) in [
      ("x", "ΔX · A → B"),
      ("y", "ΔY · A → B"),
      ("z", "ΔZ · A → B"),
      ("length", l("Length AB", "距离 AB")),
      ("angle", "∠ ABC"),
      ("coincident", l("Coincident A = B", "重合 A = B")),
      ("midpoint", l("A bisects BC", "A 为 BC 中点")),
      ("line", l("A on line BC", "A 在直线 BC 上")),
      ("plane", l("A in plane BCD", "A 在平面 BCD 上")),
    ] {
    put("<option value='\{k}'>\{text}</option>")
  }
  put(
    "</select><p>" +
    l(
      "Use only the points named above.", "仅使用上方关系中列出的点。",
    ) +
    "</p>",
  )
  for j, (k, title) in [("a", "A"), ("b", "B"), ("c", "C"), ("e", "D")] {
    put("<label>\{title}<select name='\{k}'>")
    for i, (id, _) in plan.points {
      let state = if i == j { "selected" } else { "" }
      put("<option value='\{id}' \{state}>P\{id}</option>")
    }
    put("</select></label>")
  }
  field("d", "mm / °", 0)
  button("relation", l("Solve", "求解"), "class=primary")
  put("</form></details>")
}

///|
fn axis_name(axis : @sketch.Axis) -> String {
  match axis {
    X => "X"
    Y => "Y"
    Z => "Z"
  }
}
