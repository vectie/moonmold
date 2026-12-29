///|
priv enum Draft {
  Profile(SketchBoard)
  Regions(Review)
  Rims(RimReview)
}

///|
priv struct Desk {
  mut book : DrawingDesk?
  mut sizes : Sizes?
  mut study : Study?
  mut pending : Draft?
  mut model : Model
  mut branch : Int32
  mut focus : (Int32, Int32)?
  mut show : Bool
  mut selected : Int32
  mut angle : String
  mut version : Int32
  mut zh : Bool
  undo : Array[(Json, Int32)]
  redo : Array[(Json, Int32)]
}

///|
fn Desk::open(source : Json) -> Desk raise {
  let book = if is_drawing(source) {
    Some(DrawingDesk::open(source, standalone=true))
  } else {
    None
  }
  let study = read_study(source)
  let sizes = read_sizes(source)
  let desk : Desk = {
    sizes,
    study,
    book,
    pending: None,
    model: compile_model(
      if study is Some(_) || sizes is Some(_) || book is Some(_) {
        sample()
      } else {
        source
      },
    ),
    branch: 0,
    focus: None,
    show: true,
    selected: 0,
    angle: "iso",
    version: 0,
    zh: false,
    undo: [],
    redo: [],
  }
  desk.frame_poles()
  desk
}

///|
fn sample() -> Json {
  scene_of(
    [
      part("plate", "alloy", 0x518290, [
        "Cut",
        ["Box", 90, 54, 12],
        [
          moved(15, 27, -1, [
            "Feature",
            "left-bore",
            ["Cylinder", 14, 14, 14, 64],
          ]),
          moved(75, 27, -1, [
            "Feature",
            "right-bore",
            ["Cylinder", 14, 14, 14, 64],
          ]),
        ],
      ]),
    ],
    analytic=true,
  )
}

///|
fn placement(shape : Json) -> (Double, Double, Double, Json) {
  if shape
    is [
      "Move",
      { "x": Number(x, ..), "y": Number(y, ..), "z": Number(z, ..), .. },
      child,
    ] {
    (x, y, z, child)
  } else {
    (0, 0, 0, shape)
  }
}

///|
// Keep the cutter's position, axial extent and segment count when
// editing a diameter. Other cutters stay in their original order.
fn bore(tool : Json) -> Double? {
  match tool {
    ["Move", _, ["Cylinder", Number(a, ..), Number(b, ..), _, _]]
    | [
      "Move",
      _,
      ["Feature", _, ["Cylinder", Number(a, ..), Number(b, ..), _, _]],
    ] if a == b => Some(a)
    _ => None
  }
}

///|
fn Desk::commit(d : Desk, source : Json, index : Int32) -> Unit raise {
  d.accept(compile_model(source, previous=d.model), index)
}

///|
fn Desk::accept(d : Desk, next : Model, index : Int32) -> Unit raise {
  guard index >= 0 && index < next.parts.length() else { fail("Select a part") }
  d.undo.push((d.model.source, d.selected))
  if d.undo.length() > 40 {
    ignore(d.undo.remove(0))
  }
  d.redo.clear()
  d.model = next
  d.branch = 0
  d.focus = None
  d.selected = index
}

///|
fn Desk::edit(d : Desk, fields : Map[String, String]) -> Unit raise {
  fn field(key : String) -> String raise {
    guard fields.get(key) is Some(value) else { fail("Missing " + key) }
    value
  }
  fn value(key : String) -> Double raise {
    let n = @string.parse_double(field(key))
    guard n.is_finite() && n.abs() <= 1000000 else { fail("Invalid " + key) }
    n
  }
  fn positive(key : String) -> Double raise {
    let n = value(key)
    guard n >= 0.001 else { fail("Invalid dimension") }
    n
  }
  guard field("version") == d.version.to_string() else {
    fail("Stale revision")
  }
  let action = if fields.contains("band") &&
    fields.contains("station") &&
    !fields.contains("action") {
    "radius"
  } else {
    field("action")
  }
  if d.book is Some(book) && book.active {
    d.drawing_edit(book, action, fields)
    d.version += 1
    return
  }
  if action == "drawings" && d.study is None && d.pending is None {
    d.drawings()
    d.version += 1
    return
  }
  if d.sizes is Some(s) {
    d.size_edit(s, action, fields)
    d.version += 1
    return
  }
  if d.study is Some(s) {
    d.study_edit(s, action, fields)
    d.version += 1
    return
  }
  if d.pending is Some(Rims(r)) {
    d.rim_edit(r, action, fields)
    d.version += 1
    return
  }
  if d.pending is Some(Regions(r)) {
    match action {
      "cancel" => ()
      "resolve" => d.commit(r.resolve(fields), d.selected)
      _ => fail("Apply or discard the draft first")
    }
    d.pending = None
    d.version += 1
    return
  }
  let action = if d.pending is Some(Profile(board)) {
    if action != "useprofile" {
      match action {
        "cancel" => d.pending = None
        "language" => d.zh = !d.zh
        _ => board.edit(action, field, value)
      }
      d.version += 1
      return
    }
    match board.target {
      Passage => "passage"
      Revise(_) => "profile"
      Create(_, cmd) => cmd
    }
  } else {
    action
  }
  match action {
    "drawpassage" => {
      guard d.surface() is Some({ grid: Sections(s), .. }) && !s.inner() else {
        fail("Select the outer profile")
      }
      d.pending = Some(
        Profile(
          SketchBoard::open(Passage, s.rows[0], 0, context=s.references(0)),
        ),
      )
    }
    "editprofile" => {
      guard d.surface() is Some(e) && e.grid is Sections(s) else {
        fail("Select a section")
      }
      let (i, j) = d.selected_point(e)
      d.pending = Some(
        Profile(
          SketchBoard::open(
            Revise(i),
            s.rows[i],
            j,
            context=s.references(i),
            plan=s.binding(i),
          ),
        ),
      )
    }
    "table" =>
      d.sizes = read_sizes({
        "schema": "vectie.moonmold.configurations.v1",
        "source": d.model.source,
        "variants": [{ "id": "base", "changes": [] }],
      })
    "regions" => d.pending = Some(Regions(review(d.model.source, d.selected)))
    "handles" => d.show = !d.show
    "branch" => {
      let k = @string.parse_int(field("branch"))
      guard k >= 0 && k < d.model.parts[d.selected].surfaces.length() else {
        fail("Unknown surface")
      }
      d.branch = k
      d.focus = None
    }
    "select" | "locate" => {
      guard d.surface() is Some(e) else { fail("Select a surface") }
      let (m, n) = e.grid.size()
      if action == "locate" {
        let i = @string.parse_int(field("u"))
        let j = @string.parse_int(field("v"))
        guard i >= 1 && i <= m && j >= 1 && j <= n else {
          fail("Unknown point")
        }
        d.focus = Some((i - 1, j - 1))
        d.version += 1
        return
      }
      let k = @string.parse_int(field("index"))
      guard k >= 0 && k < m * n else { fail("Unknown point") }
      d.focus = Some((k / n, k % n))
    }
    "language" => d.zh = !d.zh
    "top" | "front" | "right" | "iso" => d.angle = action
    "pick" => {
      let i = @string.parse_int(field("index"))
      guard i >= 0 && i < d.model.parts.length() else { fail("Unknown part") }
      d.selected = i
      d.branch = 0
      d.focus = None
    }
    "undo" | "redo" => {
      let (prev, next) = if action == "undo" {
        (d.undo, d.redo)
      } else {
        (d.redo, d.undo)
      }
      guard prev.last() is Some((s, i)) else { fail("No previous revision") }
      let restored = compile_model(s, previous=d.model)
      next.push((d.model.source, d.selected))
      ignore(prev.pop())
      d.model = restored
      d.selected = i
      d.branch = 0
      d.focus = None
    }
    "twist-pair" => d.study = Some(Study::open(twisted_pair(10, 8, 4, 2)))
    "demo-pair" => d.study = Some(Study::open(crossing_example()))
    "divide" =>
      d.study = Some(
        Study::open(
          d.model.open_pair(
            @string.parse_int(field("first")),
            @string.parse_int(field("second")),
          ),
        ),
      )
    "source" => {
      let value = read_source(field("text"))
      if is_drawing(value) {
        d.book = Some(DrawingDesk::open(value))
      } else if read_sizes(value) is Some(grid) {
        d.sizes = Some(grid)
      } else if read_study(value) is Some(study) {
        d.study = Some(study)
      } else if d.review_rim(value) is Some(r) {
        d.pending = Some(Rims(r))
      } else {
        d.commit(value, 0)
        d.frame_poles()
      }
    }
    "sample" => d.commit(sample(), 0)
    _ => {
      guard d.model.source is Object(root) &&
        root.get("objects") is Some(Array(old)) else {
        fail("Missing objects")
      }
      let rows = old.copy()
      let i = d.selected
      let (_, _, _, base) = placement(d.model.parts[i].shape)
      let mut pick = i
      let adding_sweep = action == "sweep" || action == "newsweep"
      let adding_loft = adding_sweep || action == "loft" || action == "newloft"
      let analytic = adding_loft ||
        action == "ring" ||
        action == "newring" ||
        action == "surface" ||
        action == "newsurface"
      let mut focus = d.focus
      let mut branch = d.branch
      let sketch_edit = action == "dimension" ||
        action == "relation" ||
        action == "unrule"
      let link_edit = action == "couple" ||
        action == "uncouple" ||
        action == "relink"
      let loft_edit = link_edit ||
        action == "passage" ||
        action == "fillpassage" ||
        action == "limit" ||
        action == "profile" ||
        action == "seam" ||
        action == "route" ||
        action == "contour" ||
        action == "guide" ||
        action == "station" ||
        action == "unmark"
      match action {
        "newbox"
        | "ring"
        | "newring"
        | "newcylinder"
        | "box"
        | "cylinder"
        | "sweep"
        | "newsweep"
        | "loft"
        | "newloft"
        | "surface"
        | "newsurface" => {
          let kind = if adding_sweep {
            "sweep"
          } else if adding_loft {
            "loft"
          } else if action == "ring" || action == "newring" {
            "ring"
          } else if analytic {
            field("kind")
          } else if action.has_suffix("box") {
            "box"
          } else {
            "cylinder"
          }
          let shape : Json = match kind {
            "ring" => revolved_ring(positive("major"), positive("minor"))
            "loft" | "sweep" if adding_loft =>
              if d.pending is Some(Profile(board)) &&
                board.target is Create(seed, _) {
                seed.build(
                  Some(board.now.accepted(true)),
                  binding=board.now.plan,
                )
              } else {
                let seed = LoftSeed::{
                  profile: field("profile"),
                  count: @string.parse_int(field("count")),
                  width: positive("width"),
                  depth: positive("depth"),
                  height: positive("height"),
                  top: positive("top"),
                  shift: value("shift"),
                  sweep: if adding_sweep {
                    Some(
                      (
                        value("twist"),
                        fields.get("driver").unwrap_or("guided"),
                        @string.parse_int(
                          fields.get("pathcount").unwrap_or("3"),
                        ),
                      ),
                    )
                  } else {
                    None
                  },
                }
                if seed.profile == "draw" {
                  d.pending = Some(
                    Profile(SketchBoard::open(Create(seed, action), [], 0)),
                  )
                  d.version += 1
                  return
                }
                seed.build(None)
              }
            "net" | "network" =>
              new_surface(
                kind == "network",
                @string.parse_int(field("u")),
                @string.parse_int(field("v")),
                positive("width"),
                positive("depth"),
                positive("height"),
                value("rise"),
              )
            "box" if !analytic => ["Box", 60, 40, 20]
            "cylinder" if !analytic => ["Cylinder", 30, 30, 45, 64]
            _ => fail("Unknown surface")
          }
          if action.has_prefix("new") {
            d.commit(
              scene_of([part(kind + "-1", "alloy", 0x528092, shape)], analytic~),
              0,
            )
            d.pending = None
            d.show = true
            d.version += 1
            return
          }
          let mut n = 1
          while d.model.parts.any(p => p.id == kind + "-" + n.to_string()) {
            n += 1
          }
          let dx = d.model.parts.fold(init=0.0, (m, p) => m.max(p.max_x))
          pick = rows.length()
          rows.push(
            part(
              kind + "-" + n.to_string(),
              "alloy",
              0x528092,
              moved(dx + 24, 0, 0, shape),
            ),
          )
        }
        "round" | "radius" | "sharp" => {
          guard rows[i] is Object(item) else { fail("Select a part") }
          let p = d.model.parts[i]
          fn radii() -> (Double, (Double, Double)?) raise {
            let start = positive("radius")
            fn filled(key : String) {
              fields.get(key) is Some(text) && !text.is_empty()
            }
            if !filled("middle") && !filled("end") {
              return (start, None)
            }
            let last = if filled("end") { positive("end") } else { start }
            let middle = if filled("middle") {
              positive("middle")
            } else {
              (start + last) / 2
            }
            (start, Some((middle, last)))
          }
          let shape : Json = if action == "round" {
            let (radius, profile) = radii()
            p.rounded(@string.parse_int(field("rim")), radius, profile)
          } else {
            let band = match fields.get("band") {
              Some(k) => @string.parse_int(k)
              None => p.rounds.length() - 1
            }
            guard p.rounds.get(band) is Some(f) else {
              fail("Select a rounded part")
            }
            if action == "sharp" {
              f.step.replace(None)
            } else if f.step.law is Some(_) {
              f.step.revised(fields)
            } else {
              let (radius, profile) = radii()
              let step = { ..f.step, radius, profile, }
              if fields.contains("station") {
                step.revised(fields)
              } else {
                step.replace(Some(step.key))
              }
            }
          }
          let obj = item.copy()
          obj["shape"] = shape
          rows[i] = Json::object(obj)
        }
        "sleeve" | "solid" => {
          guard d.model.parts[i].sleeve is Some(target) &&
            rows[i] is Object(item) else {
            fail("Select a loft or sweep")
          }
          let next = if action == "solid" {
            None
          } else {
            Some((value("wall"), positive("tolerance")))
          }
          let obj = item.copy()
          obj["shape"] = target.change(next)
          rows[i] = Json::object(obj)
        }
        "skin" => {
          guard d.surface() is Some(e) &&
            e.body is Some(b) &&
            rows[i] is Object(item) else {
            fail("Select an untrimmed surface")
          }
          let mode = field("mode")
          let thickness = if mode == "pad" { b.d } else { value("thickness") }
          let tol = if mode == "normal" { value("tolerance") } else { b.tol }
          let obj = item.copy()
          obj["shape"] = b.build(e.grid, mode, thickness, tol)
          rows[i] = Json::object(obj)
        }
        "limit" => {
          guard d.surface() is Some(e) && rows[i] is Object(item) else {
            fail("Select a passage")
          }
          let side = field("side")
          let stop : @brep.PassageStop? = match side {
            "through" => None
            "start" | "end" =>
              Some({ from_start: side == "start", station: value("station"), })
            _ => fail("Choose a passage opening")
          }
          let obj = item.copy()
          obj["shape"] = e.limit_passage(stop)
          rows[i] = Json::object(obj)
        }
        "station" | "unmark" => {
          guard d.surface() is Some(e) &&
            e.grid is Sections(s) &&
            rows[i] is Object(item) else {
            fail("Select a loft or sweep")
          }
          let (a, b) = d.selected_point(e)
          let remove = action == "unmark"
          let t = if remove { s.ts[a] } else { value("station") }
          let obj = item.copy()
          obj["shape"] = e.revise_station(t, remove)
          rows[i] = Json::object(obj)
          focus = Some((s.ts.filter(x => x < t).length(), b))
        }
        "point"
        | "insert"
        | "elevate"
        | "dimension"
        | "relation"
        | "unrule"
        | "couple"
        | "uncouple"
        | "relink"
        | "seam"
        | "profile"
        | "passage"
        | "fillpassage"
        | "route"
        | "contour"
        | "guide" => {
          guard d.surface() is Some(e) && rows[i] is Object(item) else {
            fail("Select a surface")
          }
          let (a, b) = d.selected_point(e)
          let next = if sketch_edit ||
            (action == "point" && e.grid is Sketch(_, _)) {
            guard e.grid is Sketch(plan, solved) else {
              fail("Select a path sketch")
            }
            let updated = edit_path(
              plan, solved, a, action, fields, field, value,
            )
            Sketch(updated, updated.solve())
          } else if loft_edit {
            guard e.grid is Sections(s) else { fail("Select a loft") }
            let s = if (
                action == "route" ||
                action == "passage" ||
                action == "fillpassage"
              ) &&
              e.stations is Some(set) {
              set.driver
            } else {
              s
            }
            fn height(key : String) -> Double raise {
              if s.sweep is Some(_) {
                0.0
              } else {
                value(key)
              }
            }
            if action == "passage" {
              guard d.pending is Some(Profile(board)) && board.target is Passage else {
                fail("Draw the inner profile")
              }
              let added = s.add_passage(
                board.now.accepted(true),
                board.now.plan,
              )
              guard added.group is Some(g) else { fail("Missing passage") }
              branch += g.active
              focus = Some((0, 0))
              Sections(added)
            } else if action == "fillpassage" {
              guard s.group is Some(g) else { fail("Select a passage") }
              branch -= g.active
              focus = Some((a, 0))
              Sections(s.without_passage())
            } else if link_edit {
              Sections(
                s.edit_links(
                  a,
                  b,
                  action,
                  fields.get("replace") == Some("yes"),
                  field,
                  value,
                ),
              )
            } else if action == "seam" {
              guard independent_sections(base) else {
                fail("Keep the existing seams")
              }
              focus = Some((a, b + 1))
              Sections(s.split_wall(b, value("knot")))
            } else if action == "profile" {
              guard d.pending is Some(Profile(board)) &&
                board.target is Revise(i) &&
                i == a else {
                fail("Select a section")
              }
              focus = Some((i, board.now.edge))
              Sections(
                s
                .with_row(i, board.restore(s.rows[i]))
                .with_plan(board.now.plan),
              )
            } else if action == "route" {
              guard !s.inner() && s.sweep is Some(p) else {
                fail("Select the outer sweep")
              }
              let x = @solid.v(value("xx"), value("xy"), value("xz"))
              let sweep = Some({
                ..p,
                x,
                twist: value("twist"),
                tolerance: positive("tolerance"),
              })
              Sections({ ..s, sweep, })
            } else if action == "guide" {
              Sections(
                s.bend(a, b, @solid.v(value("gx"), value("gy"), height("gz"))),
              )
            } else {
              Sections(
                s.transform(
                  a,
                  @solid.v(value("cx"), value("cy"), height("cz")),
                  positive("sx"),
                  positive("sy"),
                  value("angle"),
                  fields.get("together") == Some("yes"),
                ),
              )
            }
          } else if action == "point" {
            let q = e.grid.point(a, b)
            let locked = e.pad && e.grid is Crossing(_, _, _, _)
            let x = if locked { q.x } else { value("px") }
            let y = if locked { q.y } else { value("py") }
            let w = if e.grid is Net(_) || e.grid is Path(_) {
              value("weight")
            } else {
              1.0
            }
            let z = if e.grid is Sections({ sweep: Some(_), .. }) {
              0.0
            } else {
              value("pz")
            }
            e.grid.replace(
              a,
              b,
              @solid.v(x, y, z),
              w,
              e.pad,
              fields.get("track") == Some("u"),
            )
          } else if e.grid is Path(path) {
            Path(
              if action == "insert" {
                path.insert(value("knot"))
              } else {
                path.elevate()
              },
            )
          } else {
            guard e.grid is Net(s) else { fail("Select a control net") }
            let axis = field("axis")
            guard axis == "u" || axis == "v" else { fail("Select U or V") }
            let knot = if action == "insert" {
              Some(value("knot"))
            } else {
              None
            }
            Net(s.refine(along_u=axis == "u", knot?))
          }
          let obj = item.copy()
          obj["shape"] = e.build(next)
          rows[i] = Json::object(obj)
        }
        "delete" => {
          guard rows.length() > 1 else { fail("Keep one part") }
          ignore(rows.remove(i))
          pick = i.min(rows.length() - 1)
        }
        "apply" => {
          let shape : Json = match base {
            ["Cut", stock, Array(tools)] => {
              let changed = tools.mapi((k, tool) => {
                guard bore(tool) is Some(_) && tool is ["Move", pos, child] else {
                  return tool
                }
                let diameter = positive("bore-" + k.to_string())
                let revised : Json = match child {
                  ["Feature", id, ["Cylinder", _, _, h, n]] =>
                    ["Feature", id, ["Cylinder", diameter, diameter, h, n]]
                  ["Cylinder", _, _, h, n] =>
                    ["Cylinder", diameter, diameter, h, n]
                  _ => return tool
                }
                (["Move", pos, revised] : Json)
              })
              ["Cut", stock, Json::array(changed)]
            }
            ["Box", _, _, _] =>
              ["Box", positive("width"), positive("depth"), positive("height")]
            ["Cylinder", Number(a, ..), Number(b, ..), _, sides] if a == b => {
              let diameter = positive("diameter")
              ["Cylinder", diameter, diameter, positive("height"), sides]
            }
            _ => base
          }
          guard rows[i] is Object(item) else { fail("Invalid object") }
          let obj = item.copy()
          let (x, y, z) = (value("x"), value("y"), value("z"))
          obj["shape"] = if x == 0 &&
            y == 0 &&
            z == 0 &&
            !(d.model.parts[i].shape is ["Move", _, _]) {
            shape
          } else {
            moved(x, y, z, shape)
          }
          rows[i] = Json::object(obj)
        }
        _ => fail("Unknown edit")
      }
      let doc = root.copy()
      doc["objects"] = Json::array(rows)
      if analytic {
        doc["schema"] = "vectie.moonmold.native-scene.v3"
      }
      let grid_edit = sketch_edit ||
        loft_edit ||
        action == "point" ||
        action == "insert" ||
        action == "elevate"
      let draft = Json::object(doc)
      if (
          grid_edit ||
          action == "radius" ||
          action == "sharp" ||
          action == "skin"
        ) &&
        d.review_rim(draft) is Some(r) {
        d.pending = Some(Rims(r))
        d.version += 1
        return
      }
      d.commit(draft, pick) catch {
        err => {
          guard grid_edit else { raise err }
          let candidate = review(draft, pick) catch { _ => raise err }
          guard candidate.changed() else { raise err }
          d.pending = Some(Regions(candidate))
          d.version += 1
          return
        }
      }
      d.pending = None
      if grid_edit ||
        action == "skin" ||
        action == "apply" ||
        action == "sleeve" ||
        action == "solid" {
        d.branch = branch
      }
      if sketch_edit ||
        loft_edit ||
        action == "point" ||
        action == "skin" ||
        action == "apply" {
        d.focus = focus
      }
      if analytic {
        d.show = true
      }
    }
  }
  d.version += 1
}

///|
fn Desk::selected_point(d : Desk, e : Editor) -> (Int32, Int32) {
  let (m, n) = e.grid.size()
  d.focus.unwrap_or((m / 2, n / 2))
}

///|
fn Desk::surface(d : Desk) -> Editor? {
  d.model.parts[d.selected].surfaces.get(d.branch)
}
