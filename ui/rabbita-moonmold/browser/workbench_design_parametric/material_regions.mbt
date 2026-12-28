///|
// Cache only the geometry and the mapping to saved witnesses. A
// keep/cut toggle should not retrace the identical pair of bodies.
priv struct MaterialReview {
  key : Json
  rows : Array[MaterialRow]
}

///|
priv struct MaterialRow {
  choice : Int32?
  faces : Array[@brep.ChartSeed]
  centre : V3
  volume : Double
  edges : Array[Array[V3]]
}

///|
fn SectionCompiler::inspect_material(
  session : SectionCompiler,
  id : Int32,
  draft : Json,
  choices : Array[@brep.MaterialChoice],
) -> Array[MaterialRow] raise {
  guard draft is ["TrimMaterial", a, b, _] else {
    fail("Choose material regions")
  }
  let key : Json = [a, b, Json(choices.map(c => c.faces))]
  if session.materials.get(id) is Some(hit) && hit.key == key {
    return hit.rows
  }
  let rows = @scene.material_regions(draft).map(cell => {
    let choice = match cell.previous {
      Some(c) => choices.search_by(p => p.faces == c.faces)
      None => None
    }
    let m = cell.body.properties()
    let edges = cell.body.edges.map(edge => {
      let c = edge.curve
      let count = if c is Line(_, _) { 1 } else { 48 }
      Array::makei(count + 1, j => {
        local_vec(c.at(j.to_double() / count.to_double()))
      })
    })
    MaterialRow::{
      choice,
      faces: cell.faces,
      centre: local_vec(m.centroid_mm),
      volume: m.volume_mm3,
      edges,
    }
  })
  // Stable numbering while matches survive. New rows follow them.
  rows.sort_by((x, y) => {
    x.choice
    .unwrap_or(choices.length())
    .compare(y.choice.unwrap_or(choices.length()))
  })
  session.materials[id] = { key, rows, }
  rows
}

///|
fn Section::material_choice(s : Section, i : Int32, remove : Bool) -> Section {
  guard s.combine is Selective(choices) && choices.get(i) is Some(choice) else {
    return s
  }
  let next = choices.copy()
  next[i] = { ..choice, remove, }
  { ..s, combine: Selective(next), }
}

///|
fn SectionEditor::review_material(
  e : SectionEditor,
  value : SectionValue,
  draft : Json,
) -> Unit raise {
  let s = value.source
  guard s.combine is Selective(choices) else { return }
  let site = "Constraint · g" + s.id.to_string() + " · "
  let rows = e.compiler.inspect_material(s.id, draft, choices) catch {
    err => fail(site + message(err))
  }
  let selected = rows.map(r => r.choice.map(i => choices[i].remove))
  let retained = selected.filter(x => x is Some(_)).length()
  let pending = retained != choices.length() || retained != rows.length()
  let panel = call(e.fields, "querySelector", [v(".sheet-regions")])
  if e.current().id == s.id && exists(panel) {
    let inv = value.frame.inverse()
    fn draw() -> Unit {
      fn change(i : Int32, remove : Bool?) -> Unit {
        guard e.current() == s else { return }
        if pending {
          selected[i] = remove
          draw()
          e.paint()
        } else if remove is Some(flag) && rows[i].choice is Some(j) {
          e.update({ ..s.material_choice(j, flag), suggestion: None, })
        }
      }
      call_void(panel, "replaceChildren", [])
      if pending && !choices.is_empty() {
        el(
          panel,
          "small",
          l("Retained ", "已保留 ") +
          retained.to_string() +
          " / " +
          choices.length().to_string() +
          l(
            " previous choices. Review the current regions.", " 个原选择，请核对现有区域。",
          ),
          "",
        )
        |> ignore
      }
      el(
        panel,
        "small",
        l(
          "Z at the centre of volume in the cutting plane frame", "Z 为体积中心相对切除工作平面的高度",
        ),
        "",
      )
      |> ignore
      e.regions = rows.mapi((i, row) => {
        let n = (i + 1).to_string()
        let point = inv.point(row.centre)
        let labels = [l("Keep", "保留"), l("Cut", "切除")]
        if pending {
          labels.push(l("Choose…", "请选择…"))
        }
        let choice = selected[i]
        let chosen = match choice {
          Some(false) => 0
          Some(true) => 1
          None => 2
        }
        let volume = if snap(row.volume) == 0 {
          "<0.001"
        } else {
          snap(row.volume).to_string()
        }
        section_choices(
          panel,
          l("Region ", "区域 ") +
          n +
          " · " +
          volume +
          " mm³ · Z " +
          snap(point.z).to_string() +
          " mm",
          labels,
          chosen,
          j => change(i, if j == 2 { None } else { Some(j == 1) }),
        )
        RegionMark::{
          point,
          screen: vec(0, 0, 0),
          loops: row.edges.map(w => w.map(p => inv.point(p))),
          second: choice.unwrap_or(false),
          pending: choice is None,
          label: n +
          (match choice {
            Some(false) => l(" Keep", " 保留")
            Some(true) => l(" Cut", " 切除")
            None => " ?"
          }),
          tap: fn() { change(i, Some(!choice.unwrap_or(true))) },
        }
      })
      if pending {
        let apply = button(panel, l("Confirm regions", "确认区域"), fn() {
          guard e.current() == s && selected.all(x => x is Some(_)) else {
            return
          }
          let picks = rows.mapi((i, row) => @brep.MaterialChoice::{
            faces: row.faces,
            remove: selected[i].unwrap(),
          })
          e.g.layers[e.index] = {
            ..s,
            combine: Selective(picks),
            suggestion: None,
          }
          e.render()
        })
        set(apply, "disabled", v(selected.any(x => x is None)))
      }
    }
    draw()
  }
  if pending {
    fail(site + l("Confirm material regions", "请确认材料区域。"))
  }
}
