///|
// Inspect the actual network supports on request, before Boolean
// trimming. Only the canvas polylines below are discretized.
priv struct GridContact {
  output : V
  overlap : Array[V3]
  curves : Array[Array[V3]]
  points : Array[V3]
}

///|
fn SectionEditor::grid_sheet(
  e : SectionEditor,
  s : Section,
) -> @nurbs.Surface raise {
  guard e.compiler.values.get(s.id) is Some(value) && value.source == s else {
    fail("Refresh the network before inspection")
  }
  value.grid_sheet()
}

///|
fn SectionValue::grid_sheet(value : SectionValue) -> @nurbs.Surface raise {
  let part = @scene.boundary(["Transform", Json(value.frame), value.shape])
  let patches = part.faces.filter(f => f.surface is Spline(_))
  guard patches is [patch] && patch.surface is Spline(net) else {
    fail("Select two untrimmed network pads")
  }
  net
}

///|
fn SectionEditor::inspect_grids(
  e : SectionEditor,
  other : Section,
  output : V,
) -> Unit {
  let label = try {
    guard !truthy(prop(e.submit, "disabled")) else {
      fail("Refresh the network before inspection")
    }
    let current = e.current()
    let value = e.grid_sheet(current)
    let fixed = e.grid_sheet(other)
    let report = @brep.sheet_intersection(value, fixed)
    let inv = e.compiler.values[current.id].frame.inverse()
    let curves = report.curves.map(c => {
      Array::makei(129, i => inv.point(local_vec(c.at(i.to_double() / 128))))
    })
    let world = report.touches.map(t => t.point) +
      report.boundary_points +
      report.junctions()
    let points = world.map(p => inv.point(local_vec(p)))
    let overlap = []
    let items = []
    if !curves.is_empty() {
      items.push(
        l("Intersection edges ", "交线边数 ") + curves.length().to_string(),
      )
    }
    for i, p in world {
      items.push(
        (if i < report.touches.length() {
          l("Point contact (", "点接触 (")
        } else if i >= report.touches.length() + report.boundary_points.length() {
          l("Four-way junction (", "四支交点 (")
        } else {
          l("Boundary contact (", "边界接触 (")
        }) +
        [p.x, p.y, p.z].map(x => snap(x).to_string()).join(", ") +
        ") mm",
      )
    }
    if items.is_empty() {
      items.push(l("No surface contact", "曲面未接触"))
    }
    let earlier = e.compiler.values[other.id].frame
    if inv.x == identity().x &&
      inv.y == identity().y &&
      earlier.x == identity().x &&
      earlier.y == identity().y {
      let p = value.at(0, 0).point
      let q = value.at(1, 1).point
      let a = fixed.at(0, 0).point
      let b = fixed.at(1, 1).point
      let x = p.x.max(a.x)
      let y = p.y.max(a.y)
      let r = q.x.min(b.x)
      let t = q.y.min(b.y)
      if r > x &&
        t > y &&
        (p.x != a.x || p.y != a.y || q.x != b.x || q.y != b.y) {
        for corner in [vec(x, y, 0), vec(r, y, 0), vec(r, t, 0), vec(x, t, 0)] {
          overlap.push(inv.point(corner))
        }
        items.push(
          l("XY overlap ", "XY 重叠区 ") +
          snap(r - x).to_string() +
          " × " +
          snap(t - y).to_string() +
          " mm",
        )
      }
    }
    e.contact = Some({ output, curves, points, overlap, })
    items.join(" · ")
  } catch {
    err => {
      // A diagnostic also belongs to this revision. Clear it on edit.
      e.contact = Some({ output, curves: [], points: [], overlap: [], })
      message(err)
    }
  }
  set(output, "textContent", v(label))
  e.paint()
}

///|
fn SectionEditor::contact_controls(e : SectionEditor) -> Unit {
  let previous = e.g.layers[:e.index]
    .to_owned()
    .filter(s => s.form is HeightGrid(_, _, _))
  if previous.is_empty() {
    return
  }
  let panel = el(e.fields, "div", "", "geo-stack")
  let mut other = previous[previous.length() - 1]
  let output = el(panel, "output", "", "grid-contact")
  set(output, "ariaLive", v("polite"))
  if previous.length() > 1 {
    section_choices(
      panel,
      l("Earlier surface", "先前曲面"),
      previous.map(s => s.title()),
      previous.length() - 1,
      i => {
        other = previous[i]
        e.contact = None
        set(output, "textContent", v(""))
        e.paint()
      },
    )
  }
  button(panel, l("Inspect surface contact", "检查曲面接触"), fn() {
    e.inspect_grids(other, output)
  })
  |> ignore
  el(
    panel,
    "small",
    if previous.length() == 1 {
      l("Before trimming · ", "裁剪前 · ") + other.title()
    } else {
      l("Before trimming", "裁剪前")
    },
    "",
  )
  |> ignore
}
