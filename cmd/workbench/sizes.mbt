///|
priv struct Sizes {
  mut grid : @scene.SizeGrid
  mut active : Int32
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
  Some({ grid, active, undo: [], redo: [], })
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
      if !edits.is_empty() {
        let next = s.grid.edit(edits)
        s.undo.push(prior)
        if s.undo.length() > 40 {
          ignore(s.undo.remove(0))
        }
        s.redo.clear()
        s.grid = next
      }
      s.active = index
    }
    _ => fail("Unknown size action")
  }
}
