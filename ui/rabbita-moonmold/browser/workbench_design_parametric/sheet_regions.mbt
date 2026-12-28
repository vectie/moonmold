///|
// Drawing coordinates are derived from the current pair. Only the
// verified part-space picks travel with the editable geometry.
priv struct RegionMark {
  point : V3
  mut screen : V3
  loops : Array[Array[V3]]
  label : String
  second : Bool
}

///|
fn SectionEditor::region_pair(e : SectionEditor) -> Bool {
  e.index == 1 &&
  e.g.layers[0].combine is New &&
  e.g.layers[0].form is HeightGrid(_, _, _) &&
  e.current().form is HeightGrid(_, _, _)
}

///|
fn SectionEditor::choose_regions(e : SectionEditor) -> Unit {
  let current = e.current()
  let saved = try {
    guard e.region_pair() else { fail("Select two network pads") }
    let parent = e.g.layers[0]
    let a = e.grid_sheet(parent)
    let b = e.grid_sheet(current)
    let cells = @brep.sheet_regions(a, b)
    let picks = cells.map(c => {
      if current.combine is Add {
        { ..c.pick, use_second: !c.pick.first_above, }
      } else {
        c.pick
      }
    })
    Combine::Regions(parent.id, picks)
  } catch {
    err => {
      e.render()
      set(e.status, "textContent", v(message(err)))
      set(e.status, "className", v(""))
      return
    }
  }
  e.g.layers[e.index] = { ..current, combine: saved, suggestion: None, }
  e.render()
}

///|
fn SectionEditor::use_region(
  e : SectionEditor,
  i : Int32,
  second : Bool,
) -> Unit {
  let current = e.current()
  guard current.combine is Regions(parent, picks) && picks.get(i) is Some(pick) else {
    return
  }
  let next = picks.copy()
  next[i] = { ..pick, use_second: second, }
  e.update({ ..current, combine: Regions(parent, next), suggestion: None, })
}

///|
fn SectionEditor::review_regions(e : SectionEditor) -> Unit raise {
  guard e.g.layers.get(1) is Some(s) && s.combine is Regions(parent, picks) else {
    return
  }
  let panel = call(e.fields, "querySelector", [v(".sheet-regions")])
  let a = e.grid_sheet(e.g.layers[0])
  let b = e.grid_sheet(s)
  let cells = @brep.sheet_regions(a, b, picks~) catch {
    err => {
      if exists(panel) {
        button(panel, l("Reselect regions", "重新选择区域"), fn() {
          e.choose_regions()
        })
        |> ignore
      }
      fail("Constraint · g" + s.id.to_string() + " · " + message(err))
    }
  }
  guard e.index == 1 && exists(panel) else { return }
  let inv = e.compiler.values[s.id].frame.inverse()
  el(
    panel,
    "small",
    l(
      "Tap a label to switch surfaces · XY area", "点标签切换曲面 · XY 投影面积",
    ),
    "",
  )
  |> ignore
  e.regions = cells.mapi((i, c) => {
    let n = (i + 1).to_string()
    let high = l(" · upper", " · 上方")
    let low = l(" · lower", " · 下方")
    let p = c.pick
    let first = "g" + parent.to_string()
    let second = "g" + s.id.to_string()
    section_choices(
      panel,
      l("Region ", "区域 ") +
      n +
      " · " +
      snap(c.projected_area_mm2).to_string() +
      " mm²",
      [
        first + (if p.first_above { high } else { low }),
        second + (if p.first_above { low } else { high }),
      ],
      if p.use_second {
        1
      } else {
        0
      },
      j => e.use_region(i, j == 1),
    )
    let loops = c.first.map(wire => {
      let points = []
      for edge in wire {
        let count = if edge is Line(_, _) { 1 } else { 96 }
        for j in 0..<count {
          points.push(
            inv.point(local_vec(edge.at(j.to_double() / count.to_double()))),
          )
        }
      }
      points
    })
    RegionMark::{
      loops,
      screen: vec(0, 0, 0),
      point: inv.point(vec(p.x, p.y, 0)),
      label: n + "·" + (if p.use_second { second } else { first }),
      second: p.use_second,
    }
  })
}

///|
fn SectionEditor::paint_regions(
  e : SectionEditor,
  ctx : V,
  raw : Array[V3],
) -> Unit {
  guard !e.regions.is_empty() else { return }
  call_void(ctx, "save", [])
  for mark in e.regions {
    call_void(ctx, "beginPath", [])
    for wire in mark.loops {
      for j, q in wire {
        let p = e.position(q)
        call_void(ctx, if j == 0 { "moveTo" } else { "lineTo" }, [
          v(p.x),
          v(p.y),
        ])
      }
      call_void(ctx, "closePath", [])
    }
    set(
      ctx,
      "fillStyle",
      v(
        if mark.second {
          "rgba(244,181,101,0.30)"
        } else {
          "rgba(87,200,184,0.26)"
        },
      ),
    )
    call_void(ctx, "fill", [v("evenodd")])
    set(ctx, "strokeStyle", v("#eff6f6"))
    call_void(ctx, "stroke", [])
  }
  set(ctx, "textAlign", v("center"))
  set(ctx, "textBaseline", v("middle"))
  let handles = if e.current().form is HeightGrid(_, u, t) &&
    grid_marks(raw, u, t) is Some(points) {
    points.map(p => e.position(p))
  } else {
    []
  }
  let placed : Array[V3] = []
  let w = scalar(e.canvas, "clientWidth")
  let h = scalar(e.canvas, "clientHeight")
  for mark in e.regions {
    let origin = e.position(mark.point)
    let mut p = origin
    // A single region often has its interior point on the height
    // handle. Draw a leader and hit-test the displaced label only.
    for
      (dx, dy) in [
        (0.0, 0.0),
        (-46, -26),
        (46, -26),
        (-46, 32),
        (46, 32),
        (0, -42),
        (0, 42),
      ] {
      let q = vec(origin.x + dx, origin.y + dy, 0)
      if q.x >= 23 &&
        q.x <= w - 23 &&
        q.y >= 13 &&
        q.y <= h - 13 &&
        !handles.any(g => (q.x - g.x).abs() < 41 && (q.y - g.y).abs() < 31) &&
        !placed.any(r => (q.x - r.x).abs() < 48 && (q.y - r.y).abs() < 31) {
        p = q
        break
      }
    }
    placed.push(p)
    mark.screen = p
    if p.x != origin.x || p.y != origin.y {
      call_void(ctx, "beginPath", [])
      call_void(ctx, "moveTo", [v(origin.x), v(origin.y)])
      call_void(ctx, "lineTo", [v(p.x), v(p.y)])
      call_void(ctx, "stroke", [])
    }
    set(ctx, "fillStyle", v(if mark.second { "#ffca8c" } else { "#9ce9d5" }))
    call_void(ctx, "beginPath", [])
    call_void(ctx, "roundRect", [v(p.x - 22), v(p.y - 12), v(44), v(24), v(5)])
    call_void(ctx, "fill", [])
    set(ctx, "fillStyle", v("#101b24"))
    call_void(ctx, "fillText", [v(mark.label), v(p.x), v(p.y + 1)])
  }
  call_void(ctx, "restore", [])
}
