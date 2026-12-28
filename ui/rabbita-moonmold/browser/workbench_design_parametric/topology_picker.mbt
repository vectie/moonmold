///|
fn hint_samples(hit : V) -> Array[@solid.Vec] raise {
  if !exists(hit) {
    return []
  }
  let pose : Pose = if exists(prop(hit, "frame")) {
    @json.from_json(parsed(prop(hit, "frame")))
  } else {
    { ..identity(), origin: @json.from_json(parsed(prop(hit, "origin"))), }
  }
  let inv = pose.inverse()
  let points = []
  for t in @host.entries(prop(hit, "vertices")) {
    let p = inv.point(vec(scalar(t, "0"), scalar(t, "1"), scalar(t, "2")))
    points.push(@solid.v(p.x, p.y, p.z))
  }
  points
}

///|
fn pick_support(
  id : String,
  shape : () -> Json raise,
  current : String,
  accept : (String) -> Unit,
  hit~ : V = undef(),
  edits~ : Array[(String, String, () -> Unit)] = [],
  direct~ : ((String, @brep.Edit) -> Unit)? = None,
  consumers~ : (String) -> Array[String] = _ => [],
  full~ : Bool = false,
  faces_only~ : Bool = false,
  trim_face~ : Bool = false,
  edges_only~ : Bool = false,
  directed? : (@brep.Reference, @brep.Reference) -> Unit,
  guide_name~ : String = "",
  detail_name? : String,
  bound? : (@brep.Reference, @brep.Reference),
) -> Unit {
  let dlg = el(
    prop(global_value("document"), "body"),
    "dialog",
    "",
    "design ft topo",
  )
  let title = if directed is Some(_) {
    l("Pick guide edge", "选择导轨边")
  } else if detail_name is Some(_) {
    l("Pick detail face", "选择详图面")
  } else {
    l("Pick geometry", "选择几何")
  }
  set(dlg, "ariaLabel", v(title))
  let head = el(dlg, "div", "", "geo-head")
  el(head, "strong", title, "") |> ignore
  el(
    head,
    "small",
    detail_name.unwrap_or(id) +
    (if directed is Some(_) {
      l(" · Assembly coordinates", " · 装配坐标")
    } else {
      l(" · Part coordinates", " · 零件坐标")
    }),
    "",
  )
  |> ignore
  let bar = el(dlg, "div", "", "ft-bar")
  let main = el(dlg, "div", "", "ft-main")
  let stage = el(main, "div", "", "ft-stage")
  let canvas = el(stage, "canvas", "", "")
  set(canvas, "ariaLabel", v(title))
  el(
    stage,
    "p",
    if directed is Some(_) {
      l(
        "Drag to rotate · Pick an edge and check its start", "拖动旋转 · 选择边并确认起点",
      )
    } else if detail_name is Some(_) {
      l(
        "Drag to rotate · Pick the face to enlarge", "拖动旋转 · 选择要放大的面",
      )
    } else {
      l(
        "Drag to rotate · Tap a face or pick through edges and vertices", "拖动旋转 · 点选可见面，边和顶点可穿透选择",
      )
    },
    "ft-hint",
  )
  |> ignore
  let fields = el(main, "div", "", "ft-form")
  let foot = el(dlg, "div", "", "ft-foot")
  button(foot, l("Cancel", "取消"), fn() { call_void(dlg, "close", []) })
  |> ignore
  let status = el(foot, "span", "", "")
  set(status, "role", v("status"))
  let mut key = ""
  let mut direction : (@brep.Reference, @brep.Reference)? = None
  let confirm = button(
    foot,
    if directed is Some(_) {
      l("Preview guide", "预览导轨")
    } else if detail_name is Some(_) {
      l("Use detail face", "采用详图面")
    } else {
      l("Use datum", "使用基准")
    },
    fn() {
      if directed is Some(send) && direction is Some((edge, start)) {
        call_void(dlg, "close", [])
        send(edge, start)
        return
      }
      if key != "" {
        call_void(dlg, "close", [])
        accept(key)
      }
    },
  )
  set(confirm, "className", v("primary"))
  set(confirm, "disabled", v(true))
  set(dlg, "onclose", v(fn() { call_void(dlg, "remove", []) }))
  call_void(dlg, "showModal", [])
  let body = @scene.boundary(shape()) catch {
    err => {
      set(
        status,
        "textContent",
        v(
          l(
            "No exact boundary. Choose a sketch datum.", "无可用的精确边界，请选择草图基准。",
          ),
        ),
      )
      el(fields, "p", message(err), "") |> ignore
      return
    }
  }
  let catalog = body.catalog(id)
  let display = Some(body.display(density=36)) catch {
    _ => {
      // A failed derived display cannot invalidate an exact support.
      set(
        stage,
        "textContent",
        v(
          l(
            "Preview unavailable. Choose from the entity list.", "视图不可用，请通过几何元素列表选择。",
          ),
        ),
      )
      None
    }
  }
  let (lo, hi) = body.bounds()
  let view : PickView = {
    canvas,
    display,
    body,
    centre: local_vec(hi.add(lo).scale(0.5)),
    span: hi.sub(lo).length(),
    yaw: 0.58,
    pitch: 0.65,
    points: [],
    kind: Face,
    selected: -1,
    highlight: None,
    frame: None,
    pick: None,
  }
  let list = choice(fields, l("Entity", "几何元素"), [], "")
  let info = el(fields, "div", "", "geo-stack")
  let mut suggested : (Int32, Bool)? = None
  set(info, "ariaLive", v("polite"))
  let buttons = []
  fn refs() -> Array[@brep.Reference] {
    match view.kind {
      Face => catalog.faces
      Edge => catalog.edges
      Vertex => catalog.vertices
    }
  }
  fn select(i : Int32, hint : @solid.Vec?) {
    key = ""
    direction = None
    set(confirm, "disabled", v(true))
    set(status, "textContent", v(""))
    set(list, "value", v(i.to_string()))
    call_void(info, "replaceChildren", [])
    view.selected = i
    view.frame = None
    view.pick = None
    if i < 0 {
      el(
        info,
        "p",
        l(
          "Choose an entity in the view or list.", "在视图或列表中选择几何元素。",
        ),
        "",
      )
      |> ignore
    } else if directed is Some(_) {
      let edge = catalog.edges[i]
      let line = body.edges[i]
      el(info, "strong", owner_label(edge), "") |> ignore
      fn endpoint(index : Int32) -> String {
        let p = body.vertices[index]
        [p.x, p.y, p.z].map(n => snap(n).to_string()).join(", ") + " mm"
      }
      let initial = if suggested is Some((index, reverse)) && index == i {
        if reverse {
          "b"
        } else {
          "a"
        }
      } else if bound is Some((prior, start)) &&
        prior == edge &&
        start == catalog.vertices[line.end] {
        "b"
      } else {
        "a"
      }
      let from = choice(
        info,
        l("Start vertex", "起点"),
        [("a", endpoint(line.start)), ("b", endpoint(line.end))],
        initial,
      )
      fn orient() {
        let k = if value(from) == "b" { line.end } else { line.start }
        let start = catalog.vertices[k]
        view.pick = Some(body.vertices[k])
        direction = None
        set(confirm, "disabled", v(true))
        try {
          ignore(body.guide_edge(edge, start))
          direction = Some((edge, start))
          set(confirm, "disabled", v(false))
          set(
            status,
            "textContent",
            v(l("Start at ", "从此处开始 ") + endpoint(k)),
          )
        } catch {
          _ =>
            set(
              status,
              "textContent",
              v(
                l(
                  "Choose an edge with unique ends and owners.", "请选择归属和端点都明确的边。",
                ),
              ),
            )
        }
        view.draw()
      }
      set(from, "onchange", v(orient))
      orient()
    } else {
      let reference = body.bind(id, view.kind, i, hint?) catch {
        err => {
          set(status, "textContent", v(message(err)))
          view.draw()
          return
        }
      }
      // A corner or merged patch may name more than one feature.
      // Offer each exact author, never an inferred nearest operation.
      fn producers() {
        for (tag, label, edit) in edits {
          if reference.owners.any(row => {
              row.any(owner => {
                owner.has_prefix(tag + "/") || owner.has_prefix(tag + ".")
              })
            }) {
            button(info, l("Edit ", "编辑 ") + label, fn() {
              call_void(dlg, "close", [])
              edit()
            })
            |> ignore
            let used = consumers(tag)
            if !used.is_empty() {
              el(
                info,
                "small",
                l("Used by ", "使用此特征的对象 ") + used.join(", "),
                "geo-uses",
              )
              |> ignore
            }
          }
        }
      }
      let d = body.datum(id, reference) catch {
        err => {
          producers()
          set(status, "textContent", v(message(err)))
          view.draw()
          return
        }
      }
      key = Support::{ reference, role: d.role, }.key()
      view.frame = Some(d.frame)
      el(info, "strong", role_label(d.role), "") |> ignore
      el(info, "small", owner_label(reference), "") |> ignore
      fn show(label : String, n : Double?, unit : String) {
        if n is Some(x) {
          el(info, "div", label + "  " + snap(x).to_string() + " " + unit, "")
          |> ignore
        }
      }
      show(l("Area", "面积"), d.area_mm2, "mm²")
      show(l("Length", "长度"), d.length_mm, "mm")
      show(l("Radius", "半径"), d.radius_mm, "mm")
      fn triple(p : @solid.Vec) -> String {
        [p.x, p.y, p.z].map(x => snap(x).to_string()).join(", ")
      }
      if reference.witness is Some(w) {
        view.pick = Some(w.point)
        el(
          info,
          "small",
          (if detail_name is Some(_) {
            l("Detail point  ", "详图选点  ")
          } else {
            l("Repair point  ", "修复点  ")
          }) +
          triple(w.point) +
          " mm",
          "geo-uses repair-point",
        )
        |> ignore
      }
      el(
        info,
        "div",
        l("Origin  ", "原点  ") + triple(d.frame.origin) + " mm",
        "",
      )
      |> ignore
      el(
        info,
        "div",
        l("Z direction  ", "Z 方向  ") + triple(d.frame.z),
        "topo-z",
      )
      |> ignore
      if !full && direct is Some(start) && reference.kind is Edge {
        let edit = button(info, l("Finish edge", "边处理"), fn() {
          call_void(dlg, "close", [])
          start(key, Fillet(1, []))
        })
        set(edit, "className", v("direct-start"))
      }
      let adjacent = if reference.kind is Face &&
        d.role is Swept &&
        (direct is Some(_) || faces_only) {
        seam_targets(body, reference)
      } else {
        []
      }
      if !full &&
        direct is Some(start) &&
        reference.kind is Face &&
        (d.role is (Planar | Cylindrical) || !adjacent.is_empty()) {
        let edit = button(info, l("Edit face", "编辑面"), fn() {
          call_void(dlg, "close", [])
          start(
            key,
            if adjacent is [first, ..] {
              MatchFace(first, 1, 1)
            } else if d.radius_mm is Some(r) {
              Diameter(2 * r + 1)
            } else {
              Offset(1)
            },
          )
        })
        set(edit, "className", v("direct-start"))
      }
      producers()
      if trim_face && !(body.faces[i].surface is (Plane(_, _) | Spline(_))) {
        set(
          status,
          "textContent",
          v(l("Choose a plane or spline face", "请选择平面或样条面")),
        )
      } else if faces_only &&
        !(d.role is (Planar | Cylindrical)) &&
        adjacent.is_empty() {
        set(
          status,
          "textContent",
          v(
            l(
              "Choose a plane, cylinder or adjoining spline face", "请选择平面、圆柱面或相邻样条面",
            ),
          ),
        )
      } else if full {
        set(
          status,
          "textContent",
          v(
            l(
              "24 operations. Remove one to add another.", "已达 24 个操作，请移除一个再添加。",
            ),
          ),
        )
      } else {
        set(confirm, "disabled", v(false))
      }
    }
    view.draw()
  }
  fn mode(kind : @brep.Kind, index : Int32) {
    view.kind = kind
    for (k, b) in buttons {
      set(b, "ariaPressed", v((kind == k).to_string()))
    }
    call_void(list, "replaceChildren", [])
    set(
      el(list, "option", l("Select…", "请选择…"), ""),
      "value",
      v("-1"),
    )
    for i, r in refs() {
      set(
        el(list, "option", (i + 1).to_string() + " · " + owner_label(r), ""),
        "value",
        v(i.to_string()),
      )
    }
    select(index, None)
  }
  let kinds : Array[(@brep.Kind, String)] = [
    (Face, l("Face", "面")),
    (Edge, l("Edge", "边")),
    (Vertex, l("Vertex", "顶点")),
  ]
  for (k, label) in kinds {
    if directed is Some(_) || detail_name is Some(_) {
      break
    }
    if ((faces_only || trim_face) && !(k is Face)) ||
      (edges_only && !(k is Edge)) {
      continue
    }
    let b = button(bar, label, fn() { mode(k, -1) })
    buttons.push((k, b))
  }
  set(
    list,
    "onchange",
    v(fn() { select(scalar(list, "selectedIndex").to_int() - 1, None) }),
  )
  view.bind(select)
  let resize = create("ResizeObserver", [v(fn() { view.draw() })])
  call_void(resize, "observe", [canvas])
  set(
    dlg,
    "onclose",
    v(fn() {
      call_void(resize, "disconnect", [])
      call_void(dlg, "remove", [])
    }),
  )
  if detail_name is Some(_) {
    el(
      bar,
      "small",
      l(
        "Select a face for the enlarged view.", "选择要放大显示的面。",
      ),
      "",
    )
    |> ignore
  }
  if directed is Some(_) {
    el(bar, "small", guide_name, "") |> ignore
    let k = if bound is Some((prior, _)) {
      catalog.resolve(prior) catch {
        _ => -1
      }
    } else {
      -1
    }
    mode(Edge, k)
    edit_assistant_form(
      fields,
      "guide_edge",
      l("Ask AI to find an edge", "让 AI 查找边"),
      l(
        "From (20, -8, 0) to (20, -8, 100) mm", "从 (20, -8, 0) 到 (20, -8, 100) mm",
      ),
      "/api/design/freeform",
      "moonmold.freeform-plan.v1",
      None,
      fn() { true },
      fn() { (view.selected, direction) },
      fn(_, _, raw) raise {
        let edge = guide_endpoints(body, freeform_instruction(raw))
        suggested = Some(edge)
        select(edge.0, None)
        suggested = None
        call_void(list, "focus", [])
        set(fields, "scrollTop", v(0))
      },
    )
  } else if edges_only && !current.has_prefix("topo:") {
    mode(Edge, -1)
  } else if current.has_prefix("topo:") {
    let saved = support(current) catch {
      _ => {
        mode(Face, -1)
        return
      }
    }
    let i = body.locate(id, saved.reference) catch { _ => -1 }
    mode(saved.reference.kind, i)
    if i < 0 ||
      (try support(key).role != saved.role catch {
        _ => true
      }) {
      select(-1, None)
      set(
        status,
        "textContent",
        v(
          l(
            "Support changed. Select a replacement.", "基准已改变，请重新选择。",
          ),
        ),
      )
      if i < 0 &&
        saved.role is Swept &&
        body.face_at_xy(id, saved.reference) is Some((index, point)) {
        button(info, l("Inspect at saved X, Y", "查看原 X、Y 处的面"), fn() {
          select(index, Some(point))
        })
        |> ignore
      }
    } else {
      key = current
      view.pick = saved.reference.witness.map(w => w.point)
      view.draw()
      let note = call(info, "querySelector", [v(".repair-point")])
      if exists(note) {
        if saved.reference.witness is Some(w) {
          let p = w.point
          set(
            note,
            "textContent",
            v(
              l("Saved point  ", "原选点  ") +
              [p.x, p.y, p.z].map(x => snap(x).to_string()).join(", ") +
              " mm",
            ),
          )
        } else {
          call_void(note, "remove", [])
        }
      }
    }
  } else {
    let samples = hint_samples(hit) catch { _ => [] }
    mode(Face, body.face_hint(samples).unwrap_or(-1))
  }
}
