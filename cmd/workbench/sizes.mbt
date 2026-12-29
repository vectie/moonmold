///|
priv struct Sizes {
  mut grid : @scene.SizeGrid
  mut active : Int32
  mut panel : String
  undo : Array[(Json, Int32)]
  redo : Array[(Json, Int32)]
}

///|
fn read_sizes(source : Json) -> Sizes? raise {
  guard source
    is {
      "schema": "vectie.moonmold.configurations.v1"
      | "vectie.moonmold.configurations.v2",
      ..
    } else {
    return None
  }
  let grid = @scene.size_grid(source)
  let active = size_rows(grid)
    .search_by(row => row is { "ok": true, .. })
    .unwrap_or(0)
  Some({ grid, active, panel: "", undo: [], redo: [], })
}

///|
fn size_rows(grid : @scene.SizeGrid) -> Array[Json] {
  guard grid.report is { "rows": Array(rows), .. } else { return [] }
  rows
}

///|
fn Sizes::selected(s : Sizes) -> Json? {
  guard size_rows(s.grid).get(s.active)
    is Some({ "ok": true, "scene": scene, .. }) else {
    return None
  }
  Some(scene)
}

///|
fn Desk::size_edit(
  d : Desk,
  s : Sizes,
  action : String,
  fields : Map[String, String],
) -> Unit raise {
  let prior = (s.grid.source, s.active)
  match action {
    "close" => d.sizes = None
    "iso" | "top" | "front" | "right" => d.angle = action
    "language" => d.zh = !d.zh
    "undo" | "redo" => {
      let (past, future) = if action == "undo" {
        (s.undo, s.redo)
      } else {
        (s.redo, s.undo)
      }
      guard past.last() is Some((source, index)) else {
        fail("No previous revision")
      }
      let grid = @scene.size_grid(source)
      future.push(prior)
      ignore(past.pop())
      s.grid = grid
      s.active = index
    }
    "sizes" => {
      let index = match fields.get("show") {
        Some(raw) => @string.parse_int(raw)
        None => s.active
      }
      guard s.grid.cells.get(index) is Some(_) else { fail("Unknown size") }
      let edits = Map([])
      let mut checked = false
      let fill = fields.get("fill").unwrap_or("")
      for row in s.grid.cells {
        for cell in row {
          guard cell.value is Some(old) else { continue }
          let suffix = cell.index.to_string()
          let raw = if fields.contains("link" + suffix) {
            checked = true
            guard !fill.is_empty() else { fail("Enter a shared value") }
            fill
          } else {
            guard fields.get("n" + suffix) is Some(raw) else { continue }
            raw
          }
          let n = @string.parse_double(raw)
          guard n.is_finite() else { fail("Invalid size") }
          if n != old {
            edits[cell.index] = n
          }
        }
      }
      guard checked || fill.is_empty() else { fail("Select values to replace") }
      fn pick(key : String) -> Int32 raise {
        guard fields.get(key) is Some(text) && !text.is_empty() else {
          fail("Choose an option")
        }
        @string.parse_int(text)
      }
      let change : @scene.SizeChange? = match fields.get("structure") {
        None if fields.get("station") is Some(command) => {
          let (k, change) = station_action(command, fields)
          Some(EditRadiusStations(k, change))
        }
        None if fields.contains("release") =>
          Some(ReleaseGuide(pick("release")))
        None => None
        Some("copy") => Some(CopySize(fields.get("variant").unwrap_or("")))
        Some("add") => Some(AddParameter(pick("parameter")))
        Some("reset") => Some(ResetParameter(pick("override")))
        Some("suppress") => Some(SuppressFeature(pick("feature")))
        Some("restore") => Some(RestoreFeature(pick("suppressed")))
        Some("bind") => Some(BindGuide(pick("guide"), pick("driver")))
        _ => fail("Unknown size action")
      }
      let next = match change {
        Some(c) => s.grid.revise(s.active, edits, c)
        None => s.grid.edit(edits)
      }
      if next.source != s.grid.source {
        s.undo.push(prior)
        if s.undo.length() > 40 {
          ignore(s.undo.remove(0))
        }
        s.redo.clear()
        s.grid = next
      }
      s.panel = match change {
        Some(BindGuide(_, _) | ReleaseGuide(_)) => "guides"
        Some(EditRadiusStations(k, _)) => "stations" + k.to_string()
        Some(_) => "size"
        None => ""
      }
      s.active = if change is Some(CopySize(_)) {
        next.cells.length() - 1
      } else {
        index
      }
    }
    _ => fail("Unknown size action")
  }
}
