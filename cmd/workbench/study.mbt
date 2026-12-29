///|
// An open pair has its own document and choices. A solid scene is
// created only by the explicit, validated thickening operation.
priv struct Study {
  mut source : @scene.SheetPlan
  mut band_draft : RimDraft?
  mut division : @brep.SheetDivision
  mut first : @scene.SheetSelection
  mut second : @scene.SheetSelection
  undo : Array[@scene.SheetPlan]
  redo : Array[@scene.SheetPlan]
}

///|
fn read_study(value : Json) -> Study? raise {
  match value {
    { "schema": "moonmold.sheet-pair.v1" | "moonmold.sheet-pair.v2", .. } =>
      Some(Study::open(@scene.sheet_plan(value)))
    { "schema": "moonmold.sheet-set.v1", .. } => {
      let (pair, _) = @scene.sheet_set(value)
      Some(Study::open(pair))
    }
    _ => None
  }
}

///|
fn Study::open(source : @scene.SheetPlan) -> Study raise {
  let division = source.first.divide(source.second)
  {
    source,
    band_draft: None,
    division,
    first: source.selection(division, false),
    second: source.selection(division, true),
    undo: [],
    redo: [],
  }
}

///|
fn Study::selection(s : Study, second : Bool) -> @scene.SheetSelection {
  if second {
    s.second
  } else {
    s.first
  }
}

///|
fn Study::restore(s : Study, next : @scene.SheetPlan) -> Unit raise {
  let division = if next.first != s.source.first ||
    next.second != s.source.second {
    next.first.divide(next.second)
  } else {
    s.division
  }
  let a = next.selection(division, false)
  let b = next.selection(division, true)
  s.division = division
  s.first = a
  s.second = b
  s.band_draft = None
  s.source = next
}

///|
fn Study::apply(s : Study, next : @scene.SheetPlan) -> Unit raise {
  let before = s.source
  s.restore(next)
  s.undo.push(before)
  if s.undo.length() > 40 {
    ignore(s.undo.remove(0))
  }
  s.redo.clear()
}

///|
fn crossing_example() -> @scene.SheetPlan raise {
  let line = @nurbs.bezier(1)
  let quad = @nurbs.bezier(2)
  let top = @nurbs.surface(
    line,
    quad,
    [-10.0, 10].map(x => {
      [-10.0, 0, 10].map(y => {
        point: @solid.v(x, y, if y == 0 { 4 } else { 0 }),
        weight: 1,
      })
    }),
  )
  let wall = @nurbs.surface(
    quad,
    line,
    [10.0, 0, -10].map(y => {
      [-10.0, 10].map(z => {
        point: @solid.v(if y == 0 { 7.4 } else { 1 }, y, z),
        weight: 1,
      })
    }),
  )
  {
    schema: "moonmold.sheet-pair.v1",
    first: Net(top),
    second: Net(wall),
    keep_first: [],
    keep_second: [],
  }
}

///|
// Only offer a complete source sheet, including the object's placement.
// Never promote an arbitrary post-boolean surface or an imported display.
fn open_support(shape : Json) -> Json? {
  match shape {
    ["Feature", _, child] | ["Dimensioned", _, child] => open_support(child)
    ["Move", pos, child] => open_support(child).map(s => ["Shift", s, pos])
    ["SplinePad", s]
    | ["Thicken", s, _]
    | ["Freeform", ["NormalSkin", s, _, _]] => Some(["Net", s])
    ["Freeform", ["NetworkPad", u, r, v, g]] => Some(["Network", u, r, v, g])
    ["Freeform", ["SheetSkin", s, _, _]] => Some(s)
    _ => None
  }
}

///|
fn Model::open_pair(m : Model, a : Int32, b : Int32) -> @scene.SheetPlan raise {
  guard a != b &&
    m.parts.get(a) is Some(x) &&
    m.parts.get(b) is Some(y) &&
    open_support(x.shape) is Some(p) &&
    open_support(y.shape) is Some(q) else {
    fail("Select two different sheet sources")
  }
  {
    schema: "moonmold.sheet-pair.v1",
    first: @json.from_json(p),
    second: @json.from_json(q),
    keep_first: [],
    keep_second: [],
  }
}

///|
// The range is relative to the parent support. Moving a trimmed
// surface must not reset its limits or stack a second trim on it.
fn sheet_extent(sheet : @brep.Sheet) -> (@brep.Sheet, Array[Double])? {
  match sheet {
    Bound(_, _)
    | Band(_, _, _)
    | Restore(_, _)
    | Divide(_, _, _, _)
    | Keep(_, _, _, _)
    | Shared(_, _, _) => None
    Shift(s, d) => sheet_extent(s).map(pair => (Shift(pair.0, d), pair.1))
    Trim(s, u0, u1, v0, v1) => Some((s, [u0, u1, v0, v1]))
    _ => Some((sheet, [0, 1, 0, 1]))
  }
}

///|
fn Desk::study_edit(
  d : Desk,
  s : Study,
  action : String,
  fields : Map[String, String],
) -> Unit raise {
  fn field(name : String) -> String raise {
    guard fields.get(name) is Some(v) else { fail("Missing " + name) }
    v
  }
  fn number(name : String) -> Double raise {
    let n = @string.parse_double(field(name))
    guard n.is_finite() else { fail("Invalid " + name) }
    n
  }
  fn translated(sheet : @brep.Sheet, delta : @solid.Vec) -> @brep.Sheet {
    match sheet {
      Shift(base, prev) => Shift(base, prev.add(delta))
      _ => Shift(sheet, delta)
    }
  }
  let pair = s.source
  match action {
    "twist" => {
      guard twist_dimensions(pair) is Some(current) else {
        fail("Check twist dimensions")
      }
      let radius = number("radius")
      let top = if fields.contains("top") { number("top") } else { radius }
      let next = twisted_pair(
        radius,
        top~,
        bulge=if fields.contains("bulge") {
          number("bulge")
        } else {
          current.bulge
        },
        bow=if fields.contains("bow") { number("bow") } else { current.bow },
        number("height"),
        number("extra"),
        @string.parse_int(field("turns")),
      )
      s.apply({ ..pair, first: next.first, second: next.second, })
    }
    "close" => d.study = None
    "iso" | "front" | "top" | "right" => d.angle = action
    "language" => d.zh = !d.zh
    "undo" | "redo" => {
      let (past, future) = if action == "undo" {
        (s.undo, s.redo)
      } else {
        (s.redo, s.undo)
      }
      guard past.last() is Some(next) else { fail("No previous revision") }
      s.restore(next)
      ignore(past.pop())
      future.push(pair)
    }
    "source" =>
      s.apply(
        @scene.sheet_plan(
          @json.parse(field("text"), reject_duplicate_keys=true),
        ),
      )
    "keep"
    | "toggle"
    | "clear"
    | "all"
    | "sector"
    | "band"
    | "unband"
    | "opening"
    | "restore-hole"
    | "extent"
    | "full-extent"
    | "recut"
    | "offset"
    | "solid"
    | "adjust" => {
      let sheet = field("sheet")
      guard sheet == "a" ||
        sheet == "b" ||
        (action == "solid" && sheet == "shared") else {
        fail("Select a sheet")
      }
      let second = sheet == "b"
      let recipe = if second { pair.second } else { pair.first }
      match action {
        "keep" | "toggle" | "all" | "clear" => {
          let pieces = if second { s.division.second } else { s.division.first }
          let old = if second { pair.keep_second } else { pair.keep_first }
          let keys = match action {
            "clear" => []
            "all" => pieces.map(p => p.key)
            _ => {
              guard pieces.get(@string.parse_int(field("index"))) is Some(piece) else {
                fail("Unknown sheet region")
              }
              if action == "keep" || !s.selection(second).missing.is_empty() {
                [piece.key]
              } else if old.contains(piece.key) {
                old.filter(k => k != piece.key)
              } else {
                old + [piece.key]
              }
            }
          }
          s.apply(
            if second {
              { ..pair, keep_second: keys, }
            } else {
              { ..pair, keep_first: keys, }
            },
          )
        }
        "band" | "unband" | "sector" => {
          let axis = s.division.axis(second)
          guard band_editor(recipe, axis) is Some(editor) else {
            fail("Select a periodic sheet")
          }
          let input : @brep.Sheet = if action == "unband" {
            guard editor.active else { fail("Select a boundary") }
            editor.base
          } else if action == "sector" {
            guard !editor.active || editor.sector is Some(_) else {
              fail("Remove the band first")
            }
            let outline = field("outline")
            s.band_draft = Some(SectorDraft(sheet, outline))
            let label = match editor.sector {
              Some((name, _)) => name
              None => {
                let mut name = "sector"
                let holes = rim_names(recipe, s.division.openings(second))
                while holes.contains(name) {
                  name = "rim-" + name
                }
                name
              }
            }
            Bound(editor.base, [
              {
                name: label,
                outer: true,
                edges: band_lines(outline, axis, sector=true),
              },
            ])
          } else {
            guard editor.sector is None else { fail("Remove the sector first") }
            let low = field("lower")
            let high = field("upper")
            s.band_draft = Some(BandDraft(sheet, low, high))
            let a = band_lines(low, axis)
            let b = band_lines(high, axis)
            if axis == 1 {
              Band(editor.base, a, b)
            } else {
              Band(editor.base, b, a)
            }
          }
          let edited = (editor.rebuild)(input)
          s.apply(
            if second {
              { ..pair, second: edited, }
            } else {
              { ..pair, first: edited, }
            },
          )
        }
        "opening" | "restore-hole" => {
          let names = s.division.openings(second)
          let edited : @brep.Sheet = if action == "restore-hole" {
            let index = @string.parse_int(field("hole"))
            guard names.get(index) is Some(key) else {
              fail("Select an existing opening")
            }
            Restore(recipe, key)
          } else {
            let name = field("label").trim().to_owned()
            let x = number("u")
            let y = number("v")
            let w = number("width")
            let h = number("height")
            guard x >= 0 &&
              x <= 1 &&
              y >= 0 &&
              y <= 1 &&
              w > 0 &&
              w < 1 &&
              h > 0 &&
              h < 1 else {
              fail("Use a normalized UV centre and positive spans below one")
            }
            let axis = s.division.axis(second)
            let points = [(-1.0, -1.0), (-1.0, 1.0), (1.0, 1.0), (1.0, -1.0)].map(t => {
                let u = x + t.0 * w / 2
                let v = y + t.1 * h / 2
                if axis == 2 {
                  @solid.v(1 - v, u, 0)
                } else {
                  @solid.v(u, v, 0)
                }
              },
            )
            let edges = points.mapi((i, p) => {
              @nurbs.curve(@nurbs.bezier(1), [
                { point: p, weight: 1, },
                { point: points[(i + 1) % 4], weight: 1, },
              ])
            })
            Bound(recipe, [{ name, outer: false, edges, }])
          }
          s.apply(
            if second {
              { ..pair, second: edited, }
            } else {
              { ..pair, first: edited, }
            },
          )
        }
        "recut" => {
          guard s.selection(second).recipes is [chosen] else {
            fail("Keep one connected sheet to cut again")
          }
          let delta = @solid.v(number("dx"), number("dy"), number("dz"))
          let tool = if second { pair.first } else { pair.second }
          let supplied = fields.get("cutter").unwrap_or("").trim().to_owned()
          let cutter = if supplied.is_empty() {
            guard delta.length() > 0 else {
              fail("Move the cutter or specify another sheet")
            }
            translated(tool, delta)
          } else {
            let raw = @json.parse(supplied, reject_duplicate_keys=true)
            let recipe : @brep.Sheet = @json.from_json(raw)
            guard raw == Json(recipe) else { fail("Expected a sheet recipe") }
            if delta.length() > 0 {
              translated(recipe, delta)
            } else {
              recipe
            }
          }
          s.apply({
            schema: "moonmold.sheet-pair.v2",
            first: if second {
              cutter
            } else {
              chosen
            },
            second: if second {
              chosen
            } else {
              cutter
            },
            keep_first: [],
            keep_second: [],
          })
        }
        "solid" => {
          let choices = if sheet == "shared" {
            guard pair.shared(s.division) is Some(patch) else {
              fail("Select one shared region")
            }
            [patch]
          } else {
            s.selection(second).recipes
          }
          guard !choices.is_empty() else { fail("Select sheet regions again") }
          let distance = number("distance")
          let tol = number("tol")
          let parts = choices.mapi((i, chosen) => {
            let suffix = if choices.length() == 1 {
              ""
            } else {
              "-" + (i + 1).to_string()
            }
            let shape : Json = [
              "Freeform",
              ["SheetSkin", Json(chosen), distance, tol],
            ]
            part("sheet-" + sheet + suffix, "alloy", 0x528092, shape)
          })
          d.commit(scene_of(parts, analytic=true), 0)
          d.frame_poles()
          d.study = None
        }
        _ => {
          let edited : @brep.Sheet = if action == "extent" ||
            action == "full-extent" {
            guard sheet_extent(recipe) is Some((base, values)) else {
              fail("Edit the underlying support first")
            }
            let limits = if action == "full-extent" {
              [0.0, 1, 0, 1]
            } else {
              ["u0", "u1", "v0", "v1"].map(k => number(k))
            }
            if limits == values {
              return
            } else if limits == [0.0, 1, 0, 1] {
              base
            } else {
              Trim(base, limits[0], limits[1], limits[2], limits[3])
            }
          } else if action == "offset" {
            let delta = @solid.v(number("dx"), number("dy"), number("dz"))
            translated(recipe, delta)
          } else {
            let list = editors(Json(recipe))
            guard list.get(@string.parse_int(field("net"))) is Some(e) else {
              fail("Select a surface")
            }
            let (m, n) = e.grid.size()
            let i = @string.parse_int(field("u")) - 1
            let j = @string.parse_int(field("v")) - 1
            guard i >= 0 && i < m && j >= 0 && j < n else {
              fail("Unknown point")
            }
            let q = e.grid.point(i, j)
            let p = q.add(@solid.v(number("dx"), number("dy"), number("dz")))
            let weight = match e.grid {
              Net(net) => net.net[i][j].weight
              Path(c) => c.poles[i].weight
              _ => 1.0
            }
            @json.from_json(
              e.build(e.grid.replace(i, j, p, weight, false, false)),
            )
          }
          s.apply(
            if second {
              { ..pair, second: edited, }
            } else {
              { ..pair, first: edited, }
            },
          )
        }
      }
    }
    _ => fail("Unknown sheet action")
  }
}
