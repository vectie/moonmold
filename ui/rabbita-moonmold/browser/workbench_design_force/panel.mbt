///|
fn fmt(x : Double) -> String {
  string(v(number(call(v(x), "toPrecision", [v(5)]))))
}

///|
fn element(p : V, tag : String, content : String, cls : String) -> V {
  dom("element", [p, v(tag), v(content), v(cls)])
}

///|
fn set(el : V, key : String, x : V) -> Unit {
  ignore(put(el, key, x))
}

///|
fn caption(el : V, s : String) -> Unit {
  set(el, "textContent", v(s))
}

///|
fn btn(p : V, s : String) -> V {
  dom("button", [p, v(s), undef()])
}

///|
fn on(el : V, event : String, run : () -> Unit) -> Unit {
  call_void(el, "addEventListener", [v(event), v(run)])
}

///|
fn choices(p : V, s : String, items : Array[(String, String)]) -> V {
  dom("select", [p, v(s), list(items.map(t => sequence([v(t.0), v(t.1)])))])
}

///|
fn input(p : V, s : String, x : Double) -> V {
  dom("field", [p, v(s), v(x)])
}

///|
fn opposite(s : String) -> String {
  (if s.has_prefix("-") { "+" } else { "-" }) + ["X", "Y", "Z"][axis(s)]
}

///|
fn panel(
  book : Book,
  geom : V,
  history : Array[V],
  log : V,
  refresh : V,
) -> Unit {
  let dlg = element(
    prop(global_value("document"), "body"),
    "dialog",
    "",
    "design force-study",
  )
  let title = l("Force analysis", "受力分析")
  set(dlg, "ariaLabel", v(title))
  let top = element(dlg, "header", "", "wb-topbar")
  let back = btn(top, l("Back to model", "返回模型"))
  element(top, "strong", title, "") |> ignore
  let name = text(geom, "part") + " · " + text(geom, "occurrence")
  element(top, "span", name, "wb-title") |> ignore
  let circle = text(geom, "shape") == "cylinder"
  let size = vec(prop(geom, "size_mm"))
  let main = element(dlg, "div", "", "fa-main")
  let stage = element(main, "div", "", "fa-stage")
  let bar = element(stage, "div", "", "fa-bar")
  let stress = btn(bar, l("Stress", "应力"))
  let displacement = btn(bar, l("Displacement", "位移"))
  let actual = btn(bar, l("True scale", "实际比例"))
  let reset = btn(bar, l("Reset view", "重置视角"))
  let canvas = element(stage, "canvas", "", "")
  let hint = l(
    "Tap a face to fix it. Drag the arrow to load. Drag elsewhere to rotate.", "点选固定面，拖动箭头加载，拖动其他区域旋转。",
  )
  set(canvas, "ariaLabel", v(hint))
  let legend = element(stage, "div", "", "fa-legend")
  let guidance = element(stage, "p", hint, "fa-tip")
  let inspector = element(main, "div", "", "wb-inspector")
  let output = element(inspector, "div", "", "fa-result")
  set(output, "role", v("status"))
  let form = element(inspector, "form", "", "d-section")
  let summary = (if circle {
      "Ø" + fmt(size.x)
    } else {
      fmt(size.x) + " × " + fmt(size.y)
    }) +
    " × " +
    fmt(size.z) +
    " mm"
  element(form, "h2", summary, "") |> ignore
  let material = choices(
    form,
    l("Material · illustrative", "材料 · 示例值"),
    [
      ("aluminium", l("Aluminium", "铝")),
      ("steel", l("Steel", "钢")),
      ("custom", l("Custom isotropic", "自定义各向同性")),
    ],
  )
  let constants = element(form, "div", "", "fa-pair")
  let young = input(
    constants,
    l("Young’s E · MPa", "弹性模量 · MPa"),
    70000,
  )
  let poisson = input(constants, l("Poisson’s ν", "泊松比 ν"), 0.33)
  let faces = if circle {
    ["-Z", "+Z"]
  } else {
    ["-X", "+X", "-Y", "+Y", "-Z", "+Z"]
  }
  let fixed = choices(
    form,
    l("Fixed face", "固定面"),
    faces.map(s => (s, s)),
  )
  let load_label = element(form, "h3", "", "")
  let row = element(form, "div", "", "wb-axis-row")
  let loads = [input(row, "X", 0), input(row, "Y", 0), input(row, "Z", -10)]
  let resolution = choices(form, l("Mesh", "网格"), [
    ("standard", l("Standard · 192 elements", "标准 · 192 单元")),
    ("fine", l("Fine · 864 elements", "精细 · 864 单元")),
  ])
  element(
    form,
    "p",
    l(
      "One solid, linear elasticity. No joints, impact or strength rating.", "单实体线弹性估算。未考虑接头和冲击，不能判定承载能力。",
    ),
    "",
  )
  |> ignore
  let records = element(inspector, "div", "", "d-section")
  let foot = element(dlg, "footer", "", "fa-foot")
  let note = element(
    foot,
    "span",
    l("Digital estimate only", "仅数字估算"),
    "",
  )
  let save = btn(foot, l("Record study", "记录工况"))
  let solve = btn(foot, l("Solve", "求解"))
  set(solve, "className", v("primary"))
  let zero : Vec = { x: 0, y: 0, z: 0, }
  let view : View = {
    canvas,
    size,
    circle,
    yaw: 0.53,
    pitch: 0.42,
    right: zero,
    up: zero,
    tip: zero,
    dragging_load: false,
    arrow_scale: 1,
    faces: [],
  }
  let mut tiles = outlines(view)
  let mut result = undef()
  let mut baseline = undef()
  let mut stress_mode = true
  let mut scaled = true
  let mut selected = history.last().unwrap_or(undef())
  let mut busy = false
  fn load_vec() -> Vec {
    let n = loads.map(el => number(prop(el, "value")))
    { x: n[0], y: n[1], z: n[2], }
  }
  fn paint() {
    view.paint(tiles, text(fixed, "value"), load_vec(), exists(result))
  }
  fn draw() {
    let done = exists(result)
    for el in [stress, displacement, actual] {
      set(el, "disabled", v(!done))
    }
    set(stress, "ariaPressed", v(stress_mode.to_string()))
    set(displacement, "ariaPressed", v((!stress_mode).to_string()))
    set(actual, "ariaPressed", v((!scaled).to_string()))
    set(
      save,
      "disabled",
      v(!done || history.any(c => encode(c) == encode(opt(result, "case")))),
    )
    set(legend, "hidden", v(!done))
    caption(
      load_label,
      l("Total force · local ", "均布合力 · 局部 ") +
      opposite(text(fixed, "value")) +
      " · N",
    )
    if done {
      let max_mm = scalar(result, "max_mm")
      let scale = if scaled {
        (length(size) * 0.07 / max_mm).max(1.0).min(100000.0)
      } else {
        1.0
      }
      tiles = surface(result, scale, stress_mode)
      call_void(legend, "replaceChildren", [])
      element(legend, "span", "0", "") |> ignore
      element(legend, "i", "", "") |> ignore
      element(
        legend,
        "span",
        if stress_mode {
          fmt(scalar(result, "peak_mpa")) + " MPa"
        } else {
          fmt(max_mm) + " mm"
        },
        "",
      )
      |> ignore
      caption(
        guidance,
        l("Deformation ×", "变形 ×") +
        fmt(scale) +
        l(" · dashed original", " · 虚线为原形"),
      )
    } else {
      tiles = outlines(view)
      caption(guidance, hint)
    }
    paint()
  }
  fn invalidate() {
    book.stop()
    busy = false
    set(solve, "disabled", v(false))
    result = undef()
    call_void(output, "replaceChildren", [])
    draw()
  }
  fn set_load(f : Vec) {
    for i, x in [f.x, f.y, f.z] {
      set(loads[i], "value", v(fmt(x)))
    }
  }
  fn restore(c : V) {
    set(material, "value", prop(c, "material"))
    set(young, "value", prop(c, "young_mpa"))
    set(poisson, "value", prop(c, "poisson"))
    set(resolution, "value", prop(c, "resolution"))
    set(fixed, "value", prop(c, "fixed_face"))
    let fs = prop(c, "force_n")
    for i, field in loads {
      set(field, "value", lookup(fs, v(i)))
    }
  }
  fn run() {
    if busy {
      return
    }
    invalidate()
    if !truthy(call(form, "reportValidity", [])) {
      return
    }
    let force = load_vec()
    let e = scalar(young, "valueAsNumber")
    let nu = scalar(poisson, "valueAsNumber")
    if length(force) == 0 || e <= 0 || nu <= -0.9 || nu > 0.45 {
      caption(
        output,
        l(
          "Enter a nonzero load, E > 0 and −0.9 < ν ≤ 0.45.", "请输入非零合力、正弹性模量和 −0.9 < ν ≤ 0.45。",
        ),
      )
      return
    }
    let face = text(fixed, "value")
    let study = merge([
      obj([]),
      geom,
      obj([
        ("material", prop(material, "value")),
        ("young_mpa", v(e)),
        ("poisson", v(nu)),
        ("fixed_face", v(face)),
        ("loaded_face", v(opposite(face))),
        ("force_n", sequence([v(force.x), v(force.y), v(force.z)])),
        ("resolution", prop(resolution, "value")),
      ]),
    ])
    busy = true
    set(solve, "disabled", v(true))
    caption(output, l("Solving with MoonMoon…", "MoonMoon 求解中…"))
    book.compute(study, fn(res) {
      busy = false
      set(solve, "disabled", v(false))
      if !exists(res) {
        caption(
          output,
          l(
            "No solution. Check the dimensions (aspect ≤ 100), material and load, then retry.",
            "求解失败，请检查尺寸（长宽比 ≤ 100）、材料和载荷后重试。",
          ),
        )
        return
      }
      result = res
      report(output, result, baseline)
      set(inspector, "scrollTop", v(0))
      draw()
    })
  }
  fn compare(c : V) {
    invalidate()
    selected = c
    restore(c)
    baseline = undef()
    caption(
      output,
      l("Recomputing recorded case…", "正在复算已记录工况…"),
    )
    book.compute(c, fn(previous) {
      baseline = previous
      run()
    })
  }
  on(solve, "click", run)
  set(
    form,
    "onsubmit",
    v(fn(ev : V) {
      call_void(ev, "preventDefault", [])
      run()
    }),
  )
  on(stress, "click", fn() {
    stress_mode = true
    draw()
  })
  on(displacement, "click", fn() {
    stress_mode = false
    draw()
  })
  on(actual, "click", fn() {
    scaled = !scaled
    draw()
  })
  on(reset, "click", fn() {
    view.yaw = 0.53
    view.pitch = 0.42
    paint()
  })
  on(form, "input", invalidate)
  for field in [young, poisson] {
    on(field, "input", fn() { set(material, "value", v("custom")) })
  }
  on(material, "change", fn() {
    let preset = text(material, "value")
    if preset != "custom" {
      set(young, "value", v(if preset == "steel" { 200000 } else { 70000 }))
      set(poisson, "value", v(if preset == "steel" { 0.3 } else { 0.33 }))
    }
    invalidate()
  })
  on(back, "click", fn() { call_void(dlg, "close", []) })
  on(save, "click", fn() {
    if !exists(result) {
      return
    }
    let cases = active_cases(book, log)
    if cases.length() >= 32 {
      caption(note, l("32 studies recorded", "已记录 32 个工况"))
      return
    }
    cases.push(prop(result, "case"))
    book.cases = cases
    book.stamp += 1
    call_void(dlg, "close", [])
  })
  if history.is_empty() {
    set(records, "hidden", v(true))
  } else {
    element(
      records,
      "h3",
      l("Compare with a recorded case", "选择历史工况对比"),
      "",
    )
    |> ignore
    for i, c in history {
      let desc = "#" +
        (i + 1).to_string() +
        " · " +
        string(call(prop(c, "size_mm"), "join", [v(" × ")])) +
        " mm · " +
        fmt(length(vec(prop(c, "force_n")))) +
        " N · " +
        text(c, "fixed_face") +
        " · " +
        mesh_name(c)
      let item = btn(records, desc)
      set(item, "title", prop(c, "revision"))
      on(item, "click", fn() { compare(c) })
    }
  }
  connect(view, fixed, load_vec, set_load, paint, invalidate)
  let observer = create("ResizeObserver", [v(paint)])
  call_void(observer, "observe", [canvas])
  on(dlg, "close", fn() {
    book.stop()
    call_void(observer, "disconnect", [])
    call_void(dlg, "remove", [])
    invoke(refresh, []) |> ignore
  })
  call_void(dlg, "showModal", [])
  draw()
  if exists(selected) {
    compare(selected)
  }
}
