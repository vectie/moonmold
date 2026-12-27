///|
// Edits work on the visible solved geometry. Trimming one line detaches
// its edited end so another curve sharing the old point stays in place.
fn Section::edit_geometry(
  s : Section,
  layout : @sketch.Layout,
  id : Int32,
  action : Int32,
  amount : Double,
  other : Int32,
) -> Section raise {
  guard s.drawing is Some(d) &&
    layout.entities.search_by(g => g.id == id) is Some(i) else {
    fail("Missing sketch entity")
  }
  let g = layout.entities[i]
  let p = d.plan
  let nodes = s.nodes.copy()
  let entities = p.entities.copy()
  let mut cursor = s.cursor
  fn add(q : V3) -> Int32 raise {
    guard q.valid() && nodes.length() < 96 else { fail("Invalid sketch point") }
    nodes.push(knot(cursor, q.x, q.y))
    cursor += 1
    cursor - 1
  }
  fn point(key : Int32) -> V3 raise {
    guard s.nodes.search_by(n => n.id == key) is Some(j) else {
      fail("Missing sketch point")
    }
    local_vec(layout.points[j])
  }
  fn insert(shape : @sketch.Shape) {
    entities.push({ ..g, id: p.next, shape, })
  }
  fn change(shape : @sketch.Shape) {
    entities[i] = { ..g, shape, }
  }
  if action == 0 {
    fn mirror(k : Int32) -> Int32 raise {
      let q = point(k)
      add({ ..q, x: 2.0 * amount - q.x, })
    }
    insert(
      match g.shape {
        Line(a, b) => Line(mirror(a), mirror(b))
        Arc(a, b, n) => Arc(mirror(a), mirror(b), -n)
        Circle(a, r) => Circle(mirror(a), r)
        Oval(a, u, t) => Oval(mirror(a), u, t)
        Cubic(a, b, c, q) => Cubic(mirror(a), mirror(b), mirror(c), mirror(q))
      },
    )
  } else if action == 1 {
    match g.shape {
      Circle(a, r) => insert(Circle(a, r + amount))
      Line(a, b) => {
        let offset = point(b).minus(point(a)).unit().left().times(amount)
        insert(Line(add(point(a).plus(offset)), add(point(b).plus(offset))))
      }
      _ => fail("Choose a line or circle")
    }
  } else {
    guard g.shape is Line(a, b) else { fail("Choose a line") }
    let start = point(a)
    let delta = point(b).minus(start)
    if action == 2 {
      guard amount > 0 && amount < 1 else {
        fail("Use a fraction between 0 and 1")
      }
      let k = add(start.plus(delta.times(amount)))
      change(Line(a, k))
      insert(Line(k, b))
    } else {
      guard layout.entities.search_by(h => h.id == other && h.id != id)
        is Some(j) &&
        layout.entities[j].shape is Line(x, y) else {
        fail("Choose a second line")
      }
      let p0 = point(x)
      let u = point(y).minus(p0)
      let den = delta.cross(u).z
      guard den.abs() > 1.0e-10 else { fail("The lines are parallel") }
      let t = p0.minus(start).cross(u).z / den
      guard (if action == 3 { t > 0 && t < 1 } else { t < 0 || t > 1 }) else {
        fail("Choose a different trim or extension")
      }
      let k = add(start.plus(delta.times(t)))
      change(
        if (action == 3 && amount == 0) || (action == 4 && t < 0) {
          Line(k, b)
        } else {
          Line(a, k)
        },
      )
    }
  }
  let plan = {
    ..p,
    entities,
    next: p.next + entities.length() - p.entities.length(),
  }
  { ..s, nodes, cursor, drawing: Some({ ..d, plan, }), }
}

///|
fn SectionEditor::edit_tools(
  e : SectionEditor,
  box : V,
  p : @sketch.Plan,
  g : @sketch.Entity,
) -> Unit {
  let menu = el(box, "details", "", "geo-datum")
  el(menu, "summary", l("Edit curve", "编辑曲线"), "") |> ignore
  let form = el(menu, "div", "", "geo-stack sketch-start")
  let names = [l("Mirror about U", "按 U 坐标镜像")]
  if g.shape is (Line(_, _) | Circle(_, _)) {
    names.push(l("Offset copy", "偏移副本"))
  }
  let others = p.entities.filter(h => h.id != g.id && h.shape is Line(_, _))
  if g.shape is Line(_, _) {
    names.push(l("Split line", "打断直线"))
    if !others.is_empty() {
      names.append([
        l("Trim to line", "修剪至直线"),
        l("Extend to line", "延伸至直线"),
      ])
    }
  }
  let inputs = el(form, "div", "", "geo-stack")
  fn draw(i : Int32) {
    call_void(inputs, "replaceChildren", [])
    let n = match i {
      0 => field(inputs, l("Mirror axis U", "镜像轴 U"), 0)
      1 => field(inputs, l("Offset mm", "偏移 mm"), 2)
      2 => field(inputs, l("Split fraction", "分割比例"), 0.5)
      3 =>
        choice(
          inputs,
          l("Trim end", "修剪端"),
          [("0", l("Start", "起点")), ("1", l("End", "终点"))],
          "1",
        )
      _ => undef()
    }
    let other = if i >= 3 {
      choice(
        inputs,
        l("Boundary line", "边界直线"),
        others.map(h => (h.id.to_string(), sketch_name(h))),
        others[0].id.to_string(),
      )
    } else {
      undef()
    }
    button(inputs, l("Apply curve edit", "应用曲线编辑"), fn() {
      guard e.view_sketch() is Some(hit) else { return }
      let amount = if i == 3 {
        scalar(n, "selectedIndex")
      } else if i == 4 {
        0.0
      } else {
        num(n)
      }
      let target = if i >= 3 {
        @host.number(prop(other, "value")).to_int()
      } else {
        0
      }
      let next = e.current().edit_geometry(hit.layout, g.id, i, amount, target) catch {
          err => {
            set(e.status, "textContent", v(message(err)))
            return
          }
        }
      e.change_drawing(next)
    })
    |> ignore
  }
  section_choices(form, l("Curve operation", "曲线操作"), names, 0, draw)
  call_void(form, "appendChild", [inputs])
  draw(0)
}
