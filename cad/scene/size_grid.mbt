///|
/// One numeric value in an existing, typed override. Locations refer
/// only to a particular revision of the table.
pub struct SizeCell {
  index : Int32
  object : String
  feature : String
  field : String
  station : Double?
  value : Double?
}

///|
pub struct SizeGrid {
  source : Json
  report : Json
  cells : Array[Array[SizeCell]]
  tools : SizeTools
  priv rows : Array[Configuration]
}

///|
// Use the same traversal for display and editing. Never retarget a
// constraint, add an override or change a station through a numeric cell.
fn size_values(
  rows : Array[Configuration],
  edits : Map[Int32, Double],
) -> (Array[Configuration], Array[Array[SizeCell]]) raise {
  let grid = []
  let mut index = 0
  let mut used = 0
  let next = rows.map(row => {
    let cells : Array[SizeCell] = []
    let changes = row.changes.map(c => {
      fn cell(value : Double?, station : Double?) {
        let item : SizeCell = {
          index,
          object: c.object,
          feature: c.feature,
          field: setting_key(c.setting),
          station,
          value,
        }
        cells.push(item)
        index += 1
      }
      fn number(x : Double, station : Double?) -> Double raise {
        let n = match edits.get(index) {
          None => x
          Some(n) => {
            guard n.is_finite() else { fail("Invalid size") }
            used += 1
            n
          }
        }
        cell(Some(n), station)
        n
      }
      let setting : Setting = match c.setting {
        Width(x) => Width(number(x, None))
        Depth(x) => Depth(number(x, None))
        Height(x) => Height(number(x, None))
        Diameter(x) => Diameter(number(x, None))
        Thickness(x) => Thickness(number(x, None))
        Floor(x) => Floor(number(x, None))
        Twist(x) => Twist(number(x, None))
        LinkScale(k, x) => LinkScale(k, number(x, None))
        LinkOffset(k, x) => LinkOffset(k, number(x, None))
        LinkAngle(k, x) => LinkAngle(k, number(x, None))
        SectionConstraint(t, k, x) => SectionConstraint(t, k, number(x, None))
        PathConstraint(k, x) => PathConstraint(k, number(x, None))
        RadiusProfile(points) =>
          RadiusProfile(points.map(p => (p.0, number(p.1, Some(p.0)))))
        Suppress => {
          cell(None, None)
          Suppress
        }
      }
      { ..c, setting, }
    })
    grid.push(cells)
    { ..row, changes, }
  })
  guard used == edits.length() else { fail("Unknown size cell") }
  (next, grid)
}

///|
pub fn size_grid(source : Json) -> SizeGrid raise {
  let tools = SizeTools::new()
  let report = build_table(source, Some(tools))
  guard source is { "variants": data, .. } else {
    fail("Expected a configuration table")
  }
  let rows : Array[Configuration] = @json.from_json(data)
  let (_, cells) = size_values(rows, Map([]))
  { source, report, cells, rows, tools, }
}

///|
pub fn SizeGrid::edit(
  g : SizeGrid,
  edits : Map[Int32, Double],
) -> SizeGrid raise {
  if edits.is_empty() {
    return g
  }
  let (rows, cells) = size_values(g.rows, edits)
  guard g.source is Object(fields) else {
    fail("Expected a configuration table")
  }
  let fields = fields.copy()
  fields["variants"] = Json(rows)
  let source = Json::object(fields)
  let report = configure(source.stringify())
  { source, report, cells, rows, tools: g.tools, }
}

///|
/// Resolve links for display only. Downloads retain the authored assembly.
pub fn variant_meshes(source : Json) -> Array[(@solid.Mesh, Int32)] raise {
  let scene = decode_scene(source.stringify())
  let g = scene.compile(None)
  let out = []
  for i, item in scene.objects {
    if !item.presentation_only {
      out.push((g.exact.boundary(i).mesh(density=48), item.rgb))
    }
  }
  out
}
