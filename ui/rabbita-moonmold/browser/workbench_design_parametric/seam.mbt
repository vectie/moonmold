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
