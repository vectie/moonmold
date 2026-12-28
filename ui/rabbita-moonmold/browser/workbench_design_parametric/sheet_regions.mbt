///|
// Drawing coordinates are derived from the current pair. Only the
// verified part-space picks travel with the editable geometry.
priv struct RegionMark {
  point : V3
  mut screen : V3
  loops : Array[Array[V3]]
  label : String
  second : Bool
  pending : Bool
  tap : () -> Unit
}

///|
fn SectionEditor::region_pair(e : SectionEditor) -> Bool {
  e.index == 1 &&
  e.g.layers[0].combine is New &&
  e.g.layers[0].form is HeightGrid(_, _, _) &&
  e.current().form is HeightGrid(_, _, _)
}

///|
fn SectionEditor::choose_regions(e : SectionEditor, follow~ : Bool) -> Unit {
  let current = e.current()
  let saved = try {
    guard e.region_pair() else { fail("Select two network pads") }
    let parent = e.g.layers[0]
    let a = e.grid_sheet(parent)
    let b = e.grid_sheet(current)
    // Changing how the selection follows an edit should preserve
    // today's material choices. An explicit reset starts from scratch.
    if follow {
      let tracks = @brep.sheet_tracks(a, b)
      let choices = if current.combine is Regions(_, picks) {
        @brep.sheet_regions(a, b, picks~).map(c => {
          guard tracks.search_by(t => t.1.first == c.first) is Some(i) else {
            fail("Select sheet regions")
          }
          @brep.RegionChoice::{
            key: tracks[i].0,
            use_second: c.pick.use_second,
          }
        })
      } else {
        tracks.map(t => @brep.RegionChoice::{
          key: t.0,
          use_second: t.1.pick.first_above != (current.combine is Add),
        })
      }
      Combine::Follow(parent.id, choices)
    } else if current.combine is Follow(_, choices) {
      let cells = ordered_tracks(@brep.sheet_tracks(a, b), choices)
      Combine::Regions(
        parent.id,
        cells.mapi((i, c) => { ..c.pick, use_second: choices[i].use_second, }),
      )
    } else {
      let picks = @brep.sheet_regions(a, b).map(c => {
        if current.combine is Add {
          { ..c.pick, use_second: !c.pick.first_above, }
        } else {
          c.pick
        }
      })
      Combine::Regions(parent.id, picks)
    }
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
fn Section::change_region(s : Section, i : Int32, second : Bool) -> Section {
  let combine = match s.combine {
    Regions(parent, picks) if picks.get(i) is Some(pick) => {
      let next = picks.copy()
      next[i] = { ..pick, use_second: second, }
      Combine::Regions(parent, next)
    }
    Follow(parent, choices) if choices.get(i) is Some(choice) => {
      let next = choices.copy()
      next[i] = { ..choice, use_second: second, }
      Combine::Follow(parent, next)
    }
    _ => return s
  }
  { ..s, combine, }
}

///|
fn ordered_tracks(
  tracks : Array[(@brep.RegionKey, @brep.SheetRegion)],
  choices : Array[@brep.RegionChoice],
) -> Array[@brep.SheetRegion] raise {
  let why = "Sheet regions changed. Select the regions again"
  guard tracks.length() == choices.length() else { fail(why) }
  let used = Array::make(tracks.length(), false)
  choices.map(choice => {
    guard tracks.search_by(t => t.0 == choice.key) is Some(i) && !used[i] else {
      fail(why)
    }
    used[i] = true
    tracks[i].1
  })
}

///|
fn SectionEditor::review_regions(
  e : SectionEditor,
  first : SectionValue,
  second : SectionValue,
) -> Unit raise {
  let s = second.source
  let parent = first.source.id
  let panel = call(e.fields, "querySelector", [v(".sheet-regions")])
  let a = first.grid_sheet()
  let b = second.grid_sheet()
  let inv = second.frame.inverse()
  fn offer_reset() {
    guard e.index == 1 && exists(panel) else { return }
    let label = if s.combine is Follow(_, _) {
      l("Reset with fixed points", "重置为固定点选区")
    } else {
      l("Reselect regions", "重新选择区域")
    }
    button(panel, label, fn() {
      let cells = @brep.sheet_regions(a, b) catch {
        err => {
          set(e.status, "textContent", v(message(err)))
          return
        }
      }
      e.g.layers[e.index] = {
        ..s,
        combine: Regions(parent, cells.map(c => c.pick)),
        suggestion: None,
      }
      e.render()
    })
    |> ignore
  }
  let cells = match s.combine {
    Follow(_, choices) => {
      let tracks = @brep.sheet_tracks(a, b) catch {
        err => {
          offer_reset()
          fail("Constraint · g" + s.id.to_string() + " · " + message(err))
        }
      }
      ordered_tracks(tracks, choices) catch {
        _ => {
          if e.index == 1 && exists(panel) {
            e.repair_tracks(panel, tracks, choices, parent, s, inv)
          }
          fail(
            "Constraint · g" +
            s.id.to_string() +
            " · " +
            l("Confirm changed regions", "请确认发生变化的区域。"),
          )
        }
      }
    }
    Regions(_, picks) =>
      @brep.sheet_regions(a, b, picks~) catch {
        err => {
          offer_reset()
          fail("Constraint · g" + s.id.to_string() + " · " + message(err))
        }
      }
    _ => return
  }
  guard e.index == 1 && exists(panel) else { return }
  el(
    panel,
    "small",
    if s.combine is Follow(_, _) {
      l("Follows boundaries · XY area", "跟随边界 · XY 投影面积")
    } else {
      l("Fixed XY points · XY area", "固定 XY 点 · XY 投影面积")
    },
    "",
  )
  |> ignore
  let selected = if s.combine is Follow(_, choices) {
    choices.map(c => Some(c.use_second))
  } else {
    cells.map(c => Some(c.pick.use_second))
  }
  e.region_fields(panel, parent, s, inv, cells, selected, false, (i, value) => {
    guard value is Some(second) else { return }
    e.update({ ..e.current().change_region(i, second), suggestion: None, })
  })
}

///|
// Hold partial repairs outside the document until every new region
// has an explicit choice. Restoring a height recovers the old keys.
fn SectionEditor::repair_tracks(
  e : SectionEditor,
  panel : V,
  tracks : Array[(@brep.RegionKey, @brep.SheetRegion)],
  choices : Array[@brep.RegionChoice],
  parent : Int32,
  s : Section,
  inv : Pose,
) -> Unit {
  let selected = tracks.map(t => {
    let old = choices.filter(c => c.key == t.0)
    if old is [c] {
      Some(c.use_second)
    } else {
      None
    }
  })
  let kept = selected.filter(x => x is Some(_)).length()
  let cells = tracks.map(t => t.1)
  fn redraw() -> Unit {
    call_void(panel, "replaceChildren", [])
    el(
      panel,
      "small",
      l("Retained ", "已保留 ") +
      kept.to_string() +
      l(
        " · Choose a surface for each ?", " 个区域 · 请为每个 ? 选择曲面",
      ),
      "",
    )
    |> ignore
    e.region_fields(panel, parent, s, inv, cells, selected, true, (i, value) => {
      selected[i] = value
      redraw()
      e.paint()
    })
    let apply = button(panel, l("Confirm regions", "确认区域"), fn() {
      guard selected.all(p => p is Some(_)) && e.current() == s else { return }
      let choices = tracks.mapi((i, t) => @brep.RegionChoice::{
        key: t.0,
        use_second: selected[i].unwrap(),
      })
      e.g.layers[e.index] = {
        ..s,
        combine: Follow(parent, choices),
        suggestion: None,
      }
      e.render()
    })
    set(apply, "disabled", v(selected.any(p => p is None)))
  }
  redraw()
}

///|
fn SectionEditor::region_fields(
  e : SectionEditor,
  panel : V,
  parent : Int32,
  s : Section,
  inv : Pose,
  cells : Array[@brep.SheetRegion],
  selected : Array[Bool?],
  repair : Bool,
  change : (Int32, Bool?) -> Unit,
) -> Unit {
  e.regions = cells.mapi((i, c) => {
    let n = (i + 1).to_string()
    let high = l(" · upper", " · 上方")
    let low = l(" · lower", " · 下方")
    let p = c.pick
    let first = "g" + parent.to_string()
    let second = "g" + s.id.to_string()
    let names = [
      first + (if p.first_above { high } else { low }),
      second + (if p.first_above { low } else { high }),
    ]
    let chosen = selected[i]
    let index = match chosen {
      Some(true) => 1
      Some(false) => 0
      None => 2
    }
    if repair {
      names.push(l("Choose surface…", "请选择曲面…"))
    }
    section_choices(
      panel,
      l("Region ", "区域 ") +
      n +
      " · " +
      snap(c.projected_area_mm2).to_string() +
      " mm²",
      names,
      index,
      j => change(i, if j == 2 { None } else { Some(j == 1) }),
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
      label: n +
      "·" +
      (match chosen {
        Some(true) => second
        Some(false) => first
        None => "?"
      }),
      second: chosen.unwrap_or(false),
      pending: chosen is None,
      tap: fn() { change(i, Some(!chosen.unwrap_or(true))) },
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
  let material = e.current().combine is Selective(_)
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
      if !material {
        call_void(ctx, "closePath", [])
      }
    }
    set(
      ctx,
      "fillStyle",
      v(
        if mark.pending {
          "rgba(218,222,237,0.14)"
        } else if mark.second {
          "rgba(244,181,101,0.30)"
        } else {
          "rgba(87,200,184,0.26)"
        },
      ),
    )
    if !material {
      call_void(ctx, "fill", [v("evenodd")])
    }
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
  }
  // At different depths several labels can point to the same pixel.
  // Finish every leader before covering the endpoints with labels.
  for mark in e.regions {
    let p = mark.screen
    set(
      ctx,
      "fillStyle",
      v(
        if mark.pending {
          "#e2e7f2"
        } else if mark.second {
          "#ffca8c"
        } else {
          "#9ce9d5"
        },
      ),
    )
    call_void(ctx, "beginPath", [])
    call_void(ctx, "roundRect", [v(p.x - 22), v(p.y - 12), v(44), v(24), v(5)])
    call_void(ctx, "fill", [])
    set(ctx, "fillStyle", v("#101b24"))
    call_void(ctx, "fillText", [v(mark.label), v(p.x), v(p.y + 1), v(40)])
  }
  call_void(ctx, "restore", [])
}
