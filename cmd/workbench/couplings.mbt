///|
fn link_metrics() -> Array[(String, @sketch.Metric, String, String)] {
  [
    ("length", Length, "Line length", "直线长度"),
    ("radius", Radius, "Arc radius", "圆弧半径"),
    ("chord", Chord, "Chord length", "弦长"),
    ("x", X, "Vertex X", "顶点 X"),
    ("y", Y, "Vertex Y", "顶点 Y"),
    ("turn", Turn, "Line angle °", "直线夹角 °"),
  ]
}

///|
fn Loft::edit_links(
  s : Loft,
  row : Int32,
  edge : Int32,
  action : String,
  replace : Bool,
  field : (String) -> String raise,
  value : (String) -> Double raise,
) -> Loft raise {
  let links = s.links.copy()
  if action == "couple" {
    let other = @string.parse_int(field("other"))
    let b = @string.parse_int(field("end"))
    guard other > 0 &&
      other <= s.ts.length() &&
      other != row + 1 &&
      b > 0 &&
      b <= s.rows[other - 1].length() else {
      fail("Choose another section and a valid edge")
    }
    let key = field("metric")
    let opts = link_metrics()
    guard opts.search_by(x => x.0 == key) is Some(k) else {
      fail("Unknown measure")
    }
    let metric = opts[k].1
    let link : @sketch.Coupling = {
      first: s.ts[row],
      second: s.ts[other - 1],
      a: edge + 1,
      b,
      metric,
      scale: if metric is Turn {
        1
      } else {
        value("factor")
      },
      offset: value("delta"),
    }
    links.push(link)
    if replace {
      let plan = s.binding(other - 1)
      let kept = plan.rules.filter(r => {
        !(r.a == b &&
        (
          (metric is Length && r.kind is Length) ||
          (metric is Radius && r.kind is (Radius | Diameter))
        ))
      })
      guard kept.length() + 1 == plan.rules.length() else {
        fail("Choose one matching length or radius on B")
      }
      return { ..s.with_plan({ ..plan, rules: kept, }), links, }
    }
  } else {
    let i = @string.parse_int(field("link"))
    guard i > 0 && links.get(i - 1) is Some(rule) else {
      fail("Unknown section link")
    }
    if action == "uncouple" {
      ignore(links.remove(i - 1))
    } else {
      let scale = if rule.metric is Turn { 1.0 } else { value("factor") }
      links[i - 1] = { ..rule, scale, offset: value("delta"), }
    }
  }
  // The current rows and rails are the accepted solution. Removing
  // a joint starts the newly released coordinate at its last value.
  { ..s, links, }
}

///|
fn section_links(
  s : Loft,
  i : Int32,
  j : Int32,
  l : (String, String) -> String,
  put : (String) -> Unit,
  start : () -> Unit,
  button : (String, String, String) -> Unit,
  field : (String, String, Double) -> Unit,
) -> Unit {
  let items = link_metrics()
  let n = s.links.length()
  put(
    (if n == 0 {
      "<details class=joins>"
    } else {
      "<details class=joins open>"
    }) +
    "<summary>" +
    l("Link sections", "跨截面约束") +
    " · \{n}</summary>",
  )
  if n > 0 {
    put(
      "<p>" +
      l("Total degrees of freedom", "总自由度") +
      "<b>\{s.status.0}</b></p>",
    )
  }
  for k, c in s.links {
    guard items.search_by(item => item.1 == c.metric) is Some(m) else {
      continue
    }
    let label = l(items[m].2, items[m].3)
    let a = diagram_number(c.first)
    let b = diagram_number(c.second)
    put(
      "<p>#\{k+1} · \{label}</p><p>t=\{a} · \{c.a} → t=\{b} · \{c.b}</p>",
    )
    if s.status.1.contains(k + 1) {
      put("<p>" + l("Redundant", "冗余约束") + "</p>")
    }
    start()
    put("<input type=hidden name=link value='\{k+1}'>")
    if c.metric is Turn {
      field("delta", l("Angle °", "夹角 °"), c.offset)
    } else {
      field("factor", l("Scale", "比例"), c.scale)
      field("delta", l("Offset · mm", "偏移 · mm"), c.offset)
    }
    button("relink", l("Update #", "修改 #") + (k + 1).to_string(), "")
    button(
      "uncouple",
      l("Remove #", "删除 #") + (k + 1).to_string(),
      "formnovalidate",
    )
    put("</form>")
  }
  put(
    "<h2>" +
    l("New link", "新建关联") +
    "</h2><p>" +
    l("A · section / edge", "A · 截面 / 边") +
    "<b>\{i+1} / \{j+1}</b></p>",
  )
  start()
  put("<label>" + l("Measure", "度量") + "<select name=metric>")
  for item in items {
    put("<option value='\{item.0}'>" + l(item.2, item.3) + "</option>")
  }
  put(
    "</select></label><label>" +
    l("Section B", "截面 B") +
    "<select name=other>",
  )
  for k, t in s.ts {
    if i == k {
      continue
    }
    let sel = if k == (i + 1) % s.ts.length() { " selected" } else { "" }
    put(
      "<option value='\{k+1}'\{sel}>\{k+1} · t=" +
      diagram_number(t) +
      "</option>",
    )
  }
  put("</select></label><label>" + l("Edge B", "边 B") + "<select name=end>")
  for k in 1..<=s.rows[i].length() {
    let sel = if k == j + 1 { " selected" } else { "" }
    put("<option\{sel}>\{k}</option>")
  }
  put(
    "</select></label><div class=scalar><p>" +
    l("B = A × scale + offset", "B = A × 比例 + 偏移") +
    "</p>",
  )
  field("factor", l("Scale", "比例"), 1)
  put("</div>")
  field("delta", l("Offset · mm / °", "偏移 · mm / °"), 0)
  if s.bindings.any(p => {
      p.station != s.ts[i] &&
      p.rules.any(r => r.kind is (Length | Radius | Diameter))
    }) {
    put(
      "<label class=exchange><input type=checkbox name=replace value=yes>" +
      l(
        "Replace the matching length or radius on B", "替换 B 的对应边长或半径尺寸",
      ) +
      "</label>",
    )
  }
  put(
    "<p>" +
    l(
      "Use Edit profile to release a coordinate or arc rise in either section. Keep one driving dimension.",
      "在「编辑轮廓」中允许调整任一截面的坐标或弓高。保留一个驱动尺寸。",
    ) +
    "</p>",
  )
  button("couple", l("Link A and B", "关联 A 和 B"), "")
  put("</form></details>")
}
