///|
// A drawing plan is a handoff from the applied configuration. Its
// detail reference lives in a part's drawing view, not the assembly.
fn guide_drawing(
  panel : V,
  session : V,
  fields : RailFields,
  pending : () -> Bool,
  alert : V,
) -> Unit {
  if fields.components.is_empty() {
    return
  }
  let box = el(panel, "details", "", "d-section d-drawing")
  set(prop(box, "dataset"), "jump", v(l("Drawing plan", "出图方案")))
  set(box, "tabIndex", v(-1))
  let name = text(session, "selected")
  let size = if name == "" { l("Original", "原始") } else { name }
  el(box, "summary", l("Drawing plan · ", "出图方案 · ") + size, "")
  |> ignore
  let form = el(box, "div", "", "d-guide-fields")
  let number = dom("field", [
    form,
    v(l("Drawing number", "图号")),
    v(""),
    v("text"),
  ])
  let revision = dom("field", [
    form,
    v(l("Drawing revision", "图纸修订号")),
    v(""),
    v("text"),
  ])
  let cut = field(
    form,
    l("Section from minimum Y · %", "从最小 Y 起剖切 · %"),
    50,
  )
  for input in [number, revision, cut] {
    set(input, "oninput", v(fn() { ignore(invoke(alert, [v("")])) }))
  }
  let choices = fields.components.map(c => (c.0, c.0))
  let pick = choice(
    form,
    l("Detail part", "详图零件"),
    choices,
    choices[0].0,
  )
  let note = el(form, "small", "", "")
  set(note, "role", v("status"))
  let actions = el(form, "div", "", "d-guide-actions")
  let details : Map[String, Support] = Map([])
  let reset = button(actions, l("Reset detail", "重置详图"), fn() {  })
  fn refresh() {
    let current = details.get(value(pick))
    set(reset, "disabled", v(current is None))
    set(
      note,
      "textContent",
      v(
        match current {
          Some(s) => owner_label(s.reference)
          None => l("Automatic detail", "自动详图")
        },
      ),
    )
  }
  set(
    reset,
    "onclick",
    v(fn() {
      details.remove(value(pick))
      refresh()
    }),
  )
  set(pick, "onchange", v(refresh))
  refresh()
  button(actions, l("Pick detail face", "选择详图面"), fn() {
    let (id, shape) = fields.components[scalar(pick, "selectedIndex").to_int()]
    let current = details.get(id).map(s => s.key()).unwrap_or("")
    pick_support(
      "part",
      fn() { shape },
      current,
      fn(key) {
        let s = support(key) catch {
          e => {
            ignore(invoke(alert, [v(message(e))]))
            return
          }
        }
        details[id] = s
        refresh()
      },
      faces_only=true,
      detail_name=id,
    )
  })
  |> ignore
  fn valid(id : String, limit : Int32) -> Bool {
    if id.is_empty() || id.length() > limit {
      return false
    }
    for i, c in id {
      if c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9') {
        continue
      }
      if i == 0 || !(c is ('-' | '_' | '.' | ':')) {
        return false
      }
    }
    true
  }
  el(
    form,
    "small",
    l(
      "For native drawings. The plan includes the applied size and detail picks. Export before switching sizes.",
      "用于原生出图，包含已应用的规格和详图选择。请在切换规格前导出。",
    ),
    "",
  )
  |> ignore
  button(form, l("Download drawing plan", "下载出图方案"), fn() {
    if pending() {
      ignore(
        invoke(alert, [
          v(l("Apply the dimension first.", "请先应用尺寸更改。")),
        ]),
      )
      return
    }
    if !valid(value(number), 52) || !valid(value(revision), 25) {
      ignore(
        invoke(alert, [
          v(
            l(
              "Enter a drawing number (up to 52) and revision (up to 25). Start with a letter or digit. Use A–Z, a–z, 0–9, . : _ or -.",
              "请输入图号（最多 52 位）和修订号（最多 25 位）。以英文字母或数字开头，可用英文句点、冒号、下划线和连字符。",
            ),
          ),
        ]),
      )
      return
    }
    if !(num(cut) > 0 && num(cut) < 100) {
      ignore(
        invoke(alert, [
          v(
            l(
              "Use a section strictly between 0 and 100%.", "剖切位置须大于 0% 且小于 100%。",
            ),
          ),
        ]),
      )
      return
    }
    let refs : Array[Json] = []
    for (id, _) in choices {
      if details.get(id) is Some(s) {
        refs.push({ "object": id, "reference": Json(s.reference) })
      }
    }
    let active = prop(session, "active")
    let version = if text(active, "schema") ==
      "vectie.moonmold.guided-assembly.v1" {
      "vectie.moonmold.drawing-plan.v2"
    } else {
      "vectie.moonmold.drawing-plan.v1"
    }
    dom("download", [
      v("drawing-plan.json"),
      obj([
        ("schema", v(version)),
        ("number", v(value(number))),
        ("revision", v(value(revision))),
        ("scene", active),
        ("section_fraction", v(num(cut) / 100)),
        ("details", native(Json(refs))),
      ]),
    ])
    |> ignore
  })
  |> ignore
}
