///|
fn profile_choices() -> Array[(String, @sketch.Kind, String, String)] {
  [
    ("length", Length, "Edge length", "边长"),
    ("radius", Radius, "Arc radius", "圆弧半径"),
    ("diameter", Diameter, "Arc diameter", "圆弧直径"),
    ("distance", Distance, "Vertex distance", "顶点距离"),
    ("horizontal", Horizontal, "Vertices horizontal", "顶点水平"),
    ("vertical", Vertical, "Vertices vertical", "顶点竖直"),
    ("angle", Angle, "Line angle °", "直线夹角 °"),
    ("equal", Equal, "Equal lengths or radii", "等长或等半径"),
    ("parallel", Parallel, "Parallel lines", "平行"),
    ("perpendicular", Perpendicular, "Perpendicular lines", "垂直"),
    ("collinear", Collinear, "Collinear", "共线"),
    ("concentric", Concentric, "Concentric arcs", "圆弧同心"),
    (
      "left",
      TangentLeft,
      "Tangent · centre left",
      "线弧相切 · 圆心在左",
    ),
    (
      "right",
      TangentRight,
      "Tangent · centre right",
      "线弧相切 · 圆心在右",
    ),
    ("external", External, "External tangency", "圆弧外切"),
    ("internal", Internal, "Internal tangency", "圆弧内切"),
    ("on", On, "Vertex on line or circle", "点在线或圆上"),
    ("offset", Offset, "Vertex offset", "点到线或圆的偏移"),
    ("midpoint", Midpoint, "Line midpoint", "点在线段中点"),
    ("symmetry", Symmetry, "Mirror vertices", "顶点关于直线对称"),
    ("coincident", Coincident, "Coincident vertices", "顶点重合"),
  ]
}

///|
fn Outline::revise_rules(
  s : Outline,
  action : String,
  field : (String) -> String raise,
  value : (String) -> Double raise,
) -> @sketch.SectionPlan raise {
  let p = s.plan
  let a = s.edge + 1
  if action == "allow" {
    let item : @sketch.Variable = match field("axis") {
      "x" => X(a)
      "y" => Y(a)
      "rise" => Size(a)
      _ => fail("Unknown coordinate")
    }
    let free = if p.free.contains(item) {
      p.free.filter(v => v != item)
    } else {
      p.free + [item]
    }
    return { ..p, free, }
  }
  let rules = p.rules.copy()
  if action == "relate" {
    let choices = profile_choices()
    let key = field("kind")
    guard choices.search_by(c => c.0 == key) is Some(k) else {
      fail("Unknown constraint")
    }
    let kind = choices[k].1
    let b = if kind is (Length | Radius | Diameter) {
      0
    } else {
      @string.parse_int(field("b"))
    }
    let axis = if kind is Symmetry {
      @string.parse_int(field("mirror"))
    } else {
      0
    }
    let r : @sketch.Rule = { kind, a, b, axis, value: 0, }
    rules.push(if r.dimension() { { ..r, value: value("d"), } } else { r })
  } else {
    let n = @string.parse_int(field("rule"))
    guard n > 0 && rules.get(n - 1) is Some(r) else {
      fail("Unknown constraint")
    }
    if action == "unrelate" {
      ignore(rules.remove(n - 1))
    } else {
      guard r.dimension() else { fail("Choose a dimension") }
      rules[n - 1] = { ..r, value: value("d"), }
    }
  }
  { ..p, rules, }
}

///|
fn profile_rules(
  s : Outline,
  l : (String, String) -> String,
  put : (String) -> Unit,
  start : () -> Unit,
  button : (String, String, String) -> Unit,
  field : (String, String, Double) -> Unit,
) -> Unit {
  let a = s.edge + 1
  let p = s.plan
  let c = s.edges[s.edge]
  let opts = profile_choices()
  put(
    "<h2>" +
    l("Constraints", "截面约束") +
    "<small>\{p.rules.length()}</small></h2>",
  )
  let extra = if p.active() {
    let (_, layout) = p.solve(s.edges) catch { _ => return }
    put(
      "<p>" +
      l("Degrees of freedom", "自由度") +
      "<b>\{layout.freedom}</b></p>",
    )
    layout.redundant
  } else {
    []
  }
  put(
    "<p>" +
    l("Solver may move", "允许求解器调整") +
    " · P\{a}</p><div class=axes>",
  )
  fn toggle(v : @sketch.Variable, key : String, label : String) {
    start()
    put("<input type=hidden name=axis value='\{key}'>")
    button("allow", label, "aria-pressed='\{p.free.contains(v)}'")
    put("</form>")
  }
  toggle(X(a), "x", "X")
  toggle(Y(a), "y", "Y")
  if @sketch.arc_rise(c) is Some(_) {
    toggle(Size(a), "rise", l("Arc rise", "弓高"))
  }
  put("</div>")
  for i, r in p.rules {
    guard opts.search_by(o => o.1 == r.kind) is Some(k) else { continue }
    let refs = if r.b == 0 {
      "\{r.a}"
    } else if r.axis == 0 {
      "\{r.a}, \{r.b}"
    } else {
      "\{r.a}, \{r.b} / \{r.axis}"
    }
    start()
    put(
      "<input type=hidden name=rule value='\{i+1}'><p>#\{i+1} " +
      l(opts[k].2, opts[k].3) +
      " · \{refs}</p>",
    )
    if extra.contains(i + 1) {
      put("<p>" + l("Redundant", "冗余约束") + "</p>")
    }
    if r.dimension() {
      field("d", if r.kind is Angle { "°" } else { "mm" }, r.value)
      button("dimension", l("Update", "修改尺寸"), "")
    }
    button(
      "unrelate",
      l("Remove #", "移除 #") + (i + 1).to_string(),
      "formnovalidate",
    )
    put("</form>")
  }
  start()
  put(
    "<label>" +
    l("Edge or start vertex", "边或其起点") +
    " A · \{a}<select name=kind>",
  )
  for o in opts {
    put("<option value='\{o.0}'>" + l(o.2, o.3) + "</option>")
  }
  put("</select></label>")
  fn pick(name : String, label : String) {
    put("<label>" + label + "<select name='\{name}'>")
    for i in 1..<=s.edges.length() {
      let sel = if i == a % s.edges.length() + 1 { " selected" } else { "" }
      put("<option\{sel}>\{i}</option>")
    }
    put("</select></label>")
  }
  pick("b", l("Target B", "对象 B"))
  pick("mirror", l("Axis edge", "对称轴边"))
  let length = c.at(1).point.sub(c.poles[0].point).length()
  put(
    "<label class=measure>" +
    l("Dimension", "尺寸") +
    " · mm / °<input type=number step=any name=d value='\{length}'></label>",
  )
  button("relate", l("Add constraint", "添加约束"), "")
  put("</form>")
}
