///|
fn rule_types() -> Array[(@sketch.Kind, String, String, String)] {
  [
    (Distance, l("Distance", "距离"), "PP", "mm"),
    (Horizontal, l("Horizontal", "水平"), "PP", ""),
    (Vertical, l("Vertical", "垂直"), "PP", ""),
    (Coincident, l("Coincident", "重合"), "PP", ""),
    (Length, l("Length", "长度"), "L", "mm"),
    (Radius, l("Radius", "半径"), "R", "mm"),
    (Diameter, l("Diameter", "直径"), "R", "mm"),
    (Angle, l("Angle", "角度"), "LL", "°"),
    (Equal, l("Equal", "相等"), "EE", ""),
    (Parallel, l("Parallel", "平行"), "LL", ""),
    (Perpendicular, l("Perpendicular", "垂直于"), "LL", ""),
    (Collinear, l("Collinear", "共线"), "LL", ""),
    (Concentric, l("Concentric", "同心"), "RR", ""),
    (
      TangentLeft,
      l("Tangent · centre left", "相切 · 圆心在左"),
      "LR",
      "",
    ),
    (
      TangentRight,
      l("Tangent · centre right", "相切 · 圆心在右"),
      "LR",
      "",
    ),
    (External, l("External tangent", "外切"), "RR", ""),
    (Internal, l("Internal tangent", "内切"), "RR", ""),
    (Midpoint, l("Midpoint", "中点"), "PL", ""),
    (On, l("Point on curve", "点在曲线上"), "PE", ""),
    (Offset, l("Signed offset", "有向偏移"), "PE", "mm"),
    (Symmetry, l("Symmetry", "对称"), "PPL", ""),
  ]
}

///|
fn rule_title(rule : @sketch.Rule) -> String {
  for (kind, name, uses, _) in rule_types() {
    if kind != rule.kind {
      continue
    }
    let ids = [rule.a, rule.b, rule.axis]
    let labels = []
    for i in 0..<uses.length() {
      labels.push((if uses[i] == 'P' { "P" } else { "E" }) + ids[i].to_string())
    }
    return name + " · " + labels.join(" / ")
  }
  ""
}

///|
fn SectionEditor::rule_fields(
  e : SectionEditor,
  bar : V,
  p : @sketch.Plan,
) -> Unit {
  let options = rule_types()
  let group = el(bar, "details", "", "geo-datum")
  el(group, "summary", l("Add constraint", "添加约束"), "") |> ignore
  set(group, "open", v(p.rules.is_empty() || e.board.relation != 0))
  let form = el(group, "div", "", "geo-stack sketch-start")
  section_choices(
    form,
    l("Constraint type", "约束类型"),
    options.map(x => x.1),
    e.board.relation,
    fn(i) {
      e.board.relation = i
      e.render()
      let details = call(e.fields, "querySelector", [v(".sketch-box details")])
      set(details, "open", v(true))
    },
  )
  let (kind, _, uses, unit) = options[e.board.relation]
  let fields = []
  let labels = [
    l("First", "第一项"),
    l("Second", "第二项"),
    l("Axis", "对称轴"),
  ]
  for i in 0..<uses.length() {
    let allowed = if uses[i] == 'P' {
      e.nodes().map(n => (n.id.to_string(), "P" + n.id.to_string()))
    } else {
      p.entities
      .filter(g => {
        match g.shape {
          Line(_, _) => uses[i] != 'R'
          Circle(_, _) | Arc(_, _, _) => uses[i] != 'L'
          _ => false
        }
      })
      .map(g => (g.id.to_string(), sketch_name(g)))
    }
    if allowed.is_empty() {
      el(
        form,
        "small",
        l(
          "Draw the required points or curves first.", "请先绘制所需的点或曲线。",
        ),
        "",
      )
      |> ignore
      break
    }
    let j = if i == 1 && uses[0] == uses[1] && allowed.length() > 1 {
      1
    } else {
      0
    }
    fields.push(choice(form, labels[i], allowed, allowed[j].0))
  }
  if fields.length() == uses.length() {
    let amount = if unit == "" {
      None
    } else {
      Some(
        field(
          form,
          l("Value ", "数值 ") + unit,
          if unit == "°" {
            45
          } else {
            10
          },
        ),
      )
    }
    button(form, l("Apply constraint", "应用约束"), fn() {
      fn id(i : Int32) -> Int32 {
        if i < fields.length() {
          @host.number(prop(fields[i], "value")).to_int()
        } else {
          0
        }
      }
      let rule : @sketch.Rule = {
        kind,
        a: id(0),
        b: id(1),
        axis: id(2),
        value: if amount is Some(f) {
          num(f)
        } else {
          0
        },
      }
      let plan = e.current().drawing.unwrap().plan
      e.revise_plan({ ..plan, rules: plan.rules + [rule], })
    })
    |> ignore
  }
  el(
    form,
    "small",
    l(
      "Release coordinates or a radius in Geometry to let a rule move them.", "在「几何」中释放坐标或半径，使其可由约束调整。",
    ),
    "",
  )
  |> ignore
  for i, r in p.rules {
    let tag = "#" + (i + 1).to_string()
    let row = el(bar, "div", "", "sketch-rule")
    let title = tag + " · " + rule_title(r)
    if r.kind is (Distance | Length | Radius | Diameter | Angle | Offset) {
      e.sketch_num(
        row,
        title + (if r.kind is Angle { " °" } else { " mm" }),
        r.value,
        fn(x) {
          let plan = e.current().drawing.unwrap().plan
          let rules = plan.rules.copy()
          rules[i] = { ..r, value: x, }
          e.revise_plan({ ..plan, rules, }, redraw=false)
        },
      )
    } else {
      el(row, "span", title, "") |> ignore
    }
    let remove = button(row, l("Remove", "移除"), fn() {
      let plan = e.current().drawing.unwrap().plan
      let rules = plan.rules.copy()
      ignore(rules.remove(i))
      e.revise_plan({ ..plan, rules, })
    })
    set(remove, "ariaLabel", v(l("Remove ", "移除 ") + tag))
  }
}
