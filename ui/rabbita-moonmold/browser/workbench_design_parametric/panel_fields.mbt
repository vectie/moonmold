///|
fn SectionEditor::panel_fields(e : SectionEditor, spec : PanelSpec) -> Unit {
  let wrapped = e.current().form is Sleeve(_, _)
  fn edit(f : (PanelSpec) -> PanelSpec, render : Bool) {
    let s = e.current()
    guard s.form.panel_spec() is Some(p) else { return }
    let next = { ..s, form: s.form.with_panel(f(p)), suggestion: None, }
    if render {
      e.g.layers[e.index] = next
      e.render()
    } else {
      e.update(next)
    }
  }
  let width = el(e.fields, "div", "", "ft-pair")
  section_num(
    width,
    l("Normal thickness (mm)", "法向厚度（mm）"),
    spec.thickness,
    fn(n) { edit(p => { ..p, thickness: n, }, false) },
  )
  el(
    width,
    "small",
    l("Use a negative value to reverse.", "负值表示反向加厚。"),
    "",
  )
  |> ignore
  el(e.fields, "strong", l("Trim loops", "裁剪环"), "") |> ignore
  el(
    e.fields,
    "small",
    if wrapped {
      l(
        "Drag across either side. X repeats every 100% of the curve parameter. Y is a percentage of height.",
        "拖动开口可跨越左右接缝。X 按曲线参数每 100% 重复，Y 为高度百分比。",
      )
    } else {
      l(
        "Drag a centre or a vertex. X and Y are percentages from the lower left.",
        "拖动中心或顶点。X、Y 从左下角起，按宽、高的百分比计。",
      )
    },
    "",
  )
  |> ignore
  fn add(oval : Bool) {
    edit(
      p => {
        let n = p.loops.filter(w => !w.restored).length()
        let x = if wrapped && n == 0 {
          0.95
        } else if n % 2 == 0 {
          0.28
        } else {
          0.72
        }
        let y = if n < 2 { 0.5 } else if n / 2 % 2 == 1 { 0.22 } else { 0.78 }
        let curve = if oval {
          PanelCurve::Oval(x, y, 0.2, 0.24)
        } else {
          Outline(
            [
              vec(x - 0.1, y - 0.12, 0),
              vec(x + 0.1, y - 0.10, 0),
              vec(x + 0.08, y + 0.12, 0),
              vec(x - 0.1, y + 0.1, 0),
            ],
            false,
          )
        }
        let next = PanelLoop::{
          id: p.next,
          outer: false,
          restored: false,
          curve,
        }
        { ..p, next: p.next + 1, loops: p.loops + [next], }
      },
      true,
    )
  }
  let actions = el(e.fields, "div", "", "ft-pair")
  button(actions, l("Add oval", "添加椭圆"), fn() { add(true) }) |> ignore
  button(actions, l("Add outline", "添加轮廓"), fn() { add(false) })
  |> ignore
  for i, w in spec.loops {
    let id = w.name()
    let row = el(e.fields, "div", "", "geo-stack")
    let heading = el(row, "div", "", "ft-pair")
    let state = if w.restored {
      l("Restored", "已恢复")
    } else if w.outer {
      l("Outer edge", "外边界")
    } else {
      l("Opening", "开口")
    }
    el(heading, "strong", id + " · " + state, "") |> ignore
    fn update(f : (PanelLoop) -> PanelLoop, render : Bool) {
      edit(p => p.replace(i, f(p.loops[i])), render)
    }
    button(
      heading,
      (if w.restored {
        l("Trim again ", "重新裁剪 ")
      } else {
        l("Restore ", "恢复 ")
      }) +
      id,
      fn() { update(a => { ..a, restored: !a.restored, }, true) },
    )
    |> ignore
    if w.restored {
      continue
    }
    let box = el(row, "details", "", "geo-datum")
    el(box, "summary", l("Edit ", "编辑 ") + id, "") |> ignore
    let body = el(box, "div", "", "geo-stack")
    if !wrapped || w.outer {
      section_choices(
        body,
        id + l(" boundary", " 边界"),
        [l("Opening", "开口"), l("Outer edge", "外边界")],
        if w.outer {
          1
        } else {
          0
        },
        fn(j) { update(a => { ..a, outer: j == 1, }, true) },
      )
    }
    match w.curve {
      Oval(x, y, b, h) => {
        let grid = el(body, "div", "", "ft-pair")
        for
          k, (name, value) in [
            ("X", x),
            ("Y", y),
            (l("Width", "宽"), b),
            (l("Height", "高"), h),
          ] {
          section_num(grid, id + " " + name + " %", snap(100 * value), fn(d) {
            update(
              a => {
                guard a.curve is Oval(px, py, s, t) else { return a }
                let q = d / 100
                let curve = match k {
                  0 => PanelCurve::Oval(q, py, s, t)
                  1 => Oval(px, q, s, t)
                  2 => Oval(px, py, q, t)
                  _ => Oval(px, py, s, q)
                }
                { ..a, curve, }
              },
              false,
            )
          })
        }
      }
      Outline(ps, smooth) => {
        section_choices(
          body,
          id + l(" edges", " 边线"),
          [l("Straight", "直线"), l("Smooth", "平滑")],
          if smooth {
            1
          } else {
            0
          },
          fn(j) {
            update(
              a => {
                if a.curve is Outline(points, _) {
                  { ..a, curve: Outline(points, j == 1), }
                } else {
                  a
                }
              },
              false,
            )
          },
        )
        for k, p in ps {
          let name = id + " P" + (k + 1).to_string()
          let grid = el(body, "div", "", "ft-pair")
          for (axis, value) in [("X", p.x), ("Y", p.y)] {
            section_num(grid, name + " " + axis + " %", snap(100 * value), fn(
              d,
            ) {
              update(
                a => {
                  let old = a.curve.handles()[k]
                  let q = if axis == "X" {
                    { ..old, x: d / 100, }
                  } else {
                    { ..old, y: d / 100, }
                  }
                  { ..a, curve: a.curve.with_point(k, q), }
                },
                false,
              )
            })
          }
        }
        let pair = el(body, "div", "", "ft-pair")
        fn resize(insert : Bool) {
          update(
            a => {
              guard a.curve is Outline(points, b) else { return a }
              let next = points.copy()
              if insert {
                next.push(
                  points[0].plus(points[points.length() - 1]).times(0.5),
                )
              } else {
                ignore(next.pop())
              }
              { ..a, curve: Outline(next, b), }
            },
            true,
          )
        }
        set(
          button(pair, l("Add point", "添加点"), fn() { resize(true) }),
          "disabled",
          v(ps.length() >= 96),
        )
        set(
          button(pair, l("Remove last", "移除末点"), fn() { resize(false) }),
          "disabled",
          v(ps.length() <= 3),
        )
      }
    }
    button(body, l("Remove loop ", "移除裁剪环 ") + id, fn() {
      edit(p => { ..p, loops: p.loops.filter(a => a.id != w.id), }, true)
    })
    |> ignore
  }
  let example = if spec.loops is [first, ..] {
    (if first.restored {
      l("Trim again ", "重新裁剪 ")
    } else {
      l("Restore ", "恢复 ")
    }) +
    first.name()
  } else {
    l("Set thickness to 2 mm", "厚度改为 2 mm")
  }
  e.edit_assistant(
    if wrapped {
      "sleeve"
    } else {
      "panel"
    },
    l("Ask AI to edit the sheet", "让 AI 修改曲面"),
    example,
    "/api/design/freeform",
    "moonmold.freeform-plan.v1",
    freeform_suggestion,
  )
  e.check_sheet_copy(spec)
}
