///|
// Store only named references. An incident edge supplies orientation
// again after each rebuild, even if the underlying face order changed.
fn seam_targets(
  body : @brep.Body,
  key : @brep.Reference,
) -> Array[@brep.Reference] {
  let result = []
  let i = body.locate(key.occurrence, key) catch { _ => return result }
  for ring in body.faces[i].loops {
    for u in ring {
      for j in body.edges[u.edge].faces {
        if j == i || !(body.faces[j].surface is Spline(_)) {
          continue
        }
        try {
          let other = body.bind(key.occurrence, Face, j)
          ignore(body.seam_report(key, other))
          result.push(other)
        } catch {
          _ => ()
        }
      }
    }
  }
  result
}

///|
fn seam_reading(
  b : @brep.Body,
  key : @brep.Reference,
  target : @brep.Reference,
  box : V,
  title : String,
) -> Unit {
  let data = b.seam_report(key, target) catch {
    _ => {
      el(
        box,
        "small",
        l("Choose a shared spline edge", "请选择共用样条边"),
        "",
      )
      |> ignore
      return
    }
  }
  fn side(edge : @nurbs.Side) -> String {
    match edge {
      U0 => "U0"
      U1 => "U1"
      V0 => "V0"
      V1 => "V1"
    }
  }
  let m = data.residual
  el(
    box,
    "strong",
    title +
    " · " +
    side(data.follower) +
    " ← " +
    side(data.reference) +
    (if data.reversed { l(" · reversed", " · 反向") } else { "" }),
    "",
  )
  |> ignore
  fn reading(n : Double) -> String {
    if n == 0 {
      "0"
    } else if n < 0.000001 {
      "<0.000001"
    } else {
      ((n * 1000000).round() / 1000000).to_string()
    }
  }
  el(
    box,
    "div",
    l("Gap ", "间隙 ") +
    reading(m.gap_mm) +
    " mm · " +
    l("Angle ", "夹角 ") +
    reading(m.angle_deg) +
    "°",
    "",
  )
  |> ignore
  el(
    box,
    "div",
    l("Curvature difference ", "曲率差 ") +
    reading(m.curvature_per_mm) +
    " mm⁻¹",
    "",
  )
  |> ignore
}

///|
fn FaceView::seam_fields(
  view : FaceView,
  panel : V,
  op : @brep.Edit,
  refs : Array[@brep.Reference],
  change : (@brep.Edit, Bool) -> Unit,
) -> Unit {
  guard op is (MatchFace(target, k, r) | MatchBand(target, k, r, _, _, _)) else {
    return
  }
  let key = view.key.reference
  let body = view.source
  let mut first = r
  let mut second = if op is MatchBand(_, _, _, _, _, t) { t } else { 1.0 }
  fn apply(order : Int32, other : Int32, render : Bool) {
    if op is MatchBand(_, _, _, b, _, _) {
      change(MatchBand(target, order, first, b, other, second), render)
    } else {
      change(MatchFace(target, order, first), render)
    }
  }
  let h = if op is MatchBand(_, _, _, _, n, _) { n } else { k }
  fn controls(end : Bool, face : @brep.Reference) {
    let order = if end { h } else { k }
    section_choices(
      panel,
      if end {
        l("End continuity", "末端连续性")
      } else {
        l("Continuity", "连续性")
      },
      [
        l("G0 · Position", "G0 · 位置"),
        l("G1 · Tangent", "G1 · 相切"),
        l("G2 · Curvature", "G2 · 曲率"),
      ],
      order,
      n => {
        if end {
          if n == 0 {
            second = 1
          }
          apply(k, n, true)
        } else {
          if n == 0 {
            first = 1
          }
          apply(n, h, true)
        }
      },
    )
    if order > 0 {
      let amount = field(
        panel,
        if end {
          l("End tangent scale", "末端切向比例")
        } else {
          l("Tangent scale", "切向比例")
        },
        if end {
          second
        } else {
          first
        },
      )
      view.inputs.push(amount)
      set(
        amount,
        "oninput",
        v(fn() {
          if end {
            second = num(amount)
          } else {
            first = num(amount)
          }
          apply(k, h, false)
        }),
      )
    }
    el(
      panel,
      "small",
      l(
        "Sampled maxima along the shared edge", "共享边上的采样最大值",
      ),
      "",
    )
    |> ignore
    seam_reading(
      body,
      key,
      face,
      el(panel, "div", "", "seam-before"),
      l("Before", "修改前"),
    )
    let output = el(panel, "div", "", "seam-after")
    set(output, "ariaLive", v("polite"))
    view.measures.push((face, output))
  }
  controls(false, target)
  if op is MatchBand(_, _, _, b, _, _) {
    el(
      panel,
      "strong",
      l("Opposite face · ", "对边参考面 · ") + owner_label(b),
      "",
    )
    |> ignore
    controls(true, b)
    button(panel, l("Match one edge", "仅匹配单边"), fn() {
      change(MatchFace(target, k, first), true)
    })
    |> ignore
  } else {
    let start = body.seam_report(key, target) catch { _ => return }
    for b in refs {
      let finish = body.seam_report(key, b) catch { _ => continue }
      if (start.follower, finish.follower)
        is ((U0, U1) | (U1, U0) | (V0, V1) | (V1, V0)) {
        button(
          panel,
          l("Blend both edges", "双边过渡") + " · " + owner_label(b),
          fn() { change(MatchBand(target, k, first, b, k, 1), true) },
        )
        |> ignore
      }
    }
  }
}
