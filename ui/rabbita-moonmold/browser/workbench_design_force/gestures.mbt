///|
fn connect(
  view : View,
  fixed : V,
  load : () -> Vec,
  change : (Vec) -> Unit,
  paint : () -> Unit,
  invalidate : () -> Unit,
) -> Unit {
  let c = view.canvas
  let mut down = undef()
  let mut moving = false
  let mut arrow = false
  let mut start = load()
  let mut yaw = view.yaw
  let mut pitch = view.pitch
  let mut scale = 1.0
  set(
    c,
    "onpointerdown",
    v(fn(e : V) {
      if exists(down) || scalar(e, "button") != 0 {
        return
      }
      down = e
      moving = false
      start = load()
      scale = view.arrow_scale
      yaw = view.yaw
      pitch = view.pitch
      arrow = (scalar(e, "offsetX") - view.tip.x).abs() < 22 &&
        (scalar(e, "offsetY") - view.tip.y).abs() < 22
      view.dragging_load = arrow
      call_void(c, "setPointerCapture", [prop(e, "pointerId")])
    }),
  )
  set(
    c,
    "onpointermove",
    v(fn(e : V) {
      if !exists(down) || !same(prop(e, "pointerId"), prop(down, "pointerId")) {
        return
      }
      let x = scalar(e, "clientX") - scalar(down, "clientX")
      let y = scalar(e, "clientY") - scalar(down, "clientY")
      if x.abs() + y.abs() < 4 && !moving {
        return
      }
      moving = true
      if arrow {
        change(plus(plus(start, view.right, x / scale), view.up, -y / scale))
        invalidate()
      } else {
        view.yaw = yaw + x / 120.0
        view.pitch = (pitch + y / 120.0).max(-1.52).min(1.52)
        paint()
      }
    }),
  )
  set(
    c,
    "onpointerup",
    v(fn(e : V) {
      if !exists(down) || !same(prop(e, "pointerId"), prop(down, "pointerId")) {
        return
      }
      down = undef()
      view.dragging_load = false
      if moving && arrow {
        paint()
      }
      if !moving && !arrow {
        let name = view.hit(scalar(e, "offsetX"), scalar(e, "offsetY"))
        if name != "" && text(fixed, "value") != name {
          set(fixed, "value", v(name))
          invalidate()
        }
      }
    }),
  )
  set(
    c,
    "onpointercancel",
    v(fn(_ : V) {
      down = undef()
      view.dragging_load = false
      paint()
    }),
  )
}

///|
fn mesh_name(c : V) -> String {
  if text(c, "resolution") == "fine" {
    l("Fine", "精细")
  } else {
    l("Standard", "标准")
  }
}

///|
fn report(out : V, result : V, previous : V) -> Unit {
  call_void(out, "replaceChildren", [])
  let c = prop(result, "case")
  let compare = exists(previous) && encode(prop(previous, "case")) != encode(c)
  if compare {
    let old = prop(previous, "case")
    let dims = string(call(prop(old, "size_mm"), "join", [v(" × ")]))
    element(
      out,
      "p",
      l("Recorded → current", "历史 → 当前") +
      " · " +
      dims +
      " mm · " +
      text(old, "fixed_face") +
      " · " +
      string(call(prop(old, "force_n"), "join", [v(", ")])) +
      " N · E " +
      fmt(scalar(old, "young_mpa")) +
      " MPa · ν " +
      fmt(scalar(old, "poisson")) +
      " · " +
      mesh_name(old),
      "",
    )
    |> ignore
  }
  for
    (key, label, unit) in [
      ("max_mm", l("Max displacement", "最大位移"), "mm"),
      ("peak_mpa", l("Peak von Mises", "峰值等效应力"), "MPa"),
    ] {
    let row = element(out, "div", "", "fa-metric")
    element(row, "span", label, "") |> ignore
    let before = if compare { fmt(scalar(previous, key)) + " → " } else { "" }
    element(row, "strong", before + fmt(scalar(result, key)) + " " + unit, "")
    |> ignore
  }
  if compare && text(previous, "case.resolution") != text(c, "resolution") {
    let other = merge([
      obj([]),
      prop(previous, "case"),
      obj([("resolution", prop(c, "resolution"))]),
    ])
    if encode(other) == encode(c) {
      fn delta(key : String) -> String {
        fmt(100 * (scalar(result, key) / scalar(previous, key) - 1)) + "%"
      }
      element(
        out,
        "p",
        l("Mesh change only · displacement ", "仅改变网格 · 位移 ") +
        delta("max_mm") +
        l(" · peak stress ", " · 峰值应力 ") +
        delta("peak_mpa") +
        l(
          ". Check clamp sensitivity.", "。留意固定端的网格敏感性。",
        ),
        "",
      )
      |> ignore
    }
  }
  if truthy(prop(result, "linear_range_warning")) {
    element(
      out,
      "p",
      l(
        "Large response. Check the small-strain assumption before interpreting results.",
        "响应较大，请先复核小变形假设。",
      ),
      "fa-warn",
    )
    |> ignore
  }
  let detail = element(out, "details", "", "")
  element(
    detail,
    "summary",
    l("Evidence & export", "计算依据与导出"),
    "",
  )
  |> ignore
  let reaction = vec(prop(result, "reaction_n"))
  let forces = [reaction.x, reaction.y, reaction.z].map(x => {
    if x.abs() < 1.0e-9 {
      "0"
    } else {
      fmt(x)
    }
  })
  element(
    detail,
    "p",
    l("Reaction XYZ · ", "支反力 XYZ · ") + forces.join(" / ") + " N",
    "",
  )
  |> ignore
  element(
    detail,
    "p",
    text(result, "solver") +
    " · " +
    l("Relative residual ", "相对残差 ") +
    fmt(scalar(result, "relative_residual")),
    "",
  )
  |> ignore
  element(
    detail,
    "p",
    l(
      "Peak at integration points. Clamp stresses depend on mesh. Check with a finer mesh.",
      "峰值取自积分点。固定端应力受网格影响，请用精细网格复查。",
    ),
    "",
  )
  |> ignore
  if text(c, "shape") == "cylinder" {
    element(
      detail,
      "p",
      l(
        "Circular section approximated by a polygon.", "圆形截面采用多边形近似。",
      ),
      "",
    )
    |> ignore
  }
  element(detail, "small", text(c, "revision"), "") |> ignore
  for
    (key, label, data) in [
      ("force-case", l("Export case", "导出工况"), c),
      ("force-result", l("Export result", "导出结果"), result),
    ] {
    on(btn(detail, label), "click", fn() {
      dom("download", [v(text(c, "part") + "." + key + ".json"), data])
      |> ignore
    })
  }
}
