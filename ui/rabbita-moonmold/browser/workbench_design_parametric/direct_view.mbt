///|
priv struct FaceDrag {
  layer : Section
  down : V3
  yaw : Double
  pitch : Double
  orbit : Bool
}

///|
priv struct FaceView {
  key : Support
  source : @brep.Body
  mut live : PickView
  mut dragging : FaceDrag?
  output : V
  mut measure : V?
  inputs : Array[V]
}

///|
fn face_view(
  e : SectionEditor,
  key : Support,
  b : @brep.Body,
) -> FaceView raise {
  let (lo, hi) = b.bounds()
  let live : PickView = {
    canvas: e.canvas,
    display: Some(b.display()),
    body: b,
    centre: local_vec(hi.add(lo).scale(0.5)),
    span: hi.sub(lo).length(),
    yaw: 0.58,
    pitch: 0.65,
    points: [],
    kind: Face,
    selected: -1,
    highlight: None,
    frame: None,
  }
  {
    key,
    source: b,
    live,
    dragging: None,
    inputs: [],
    measure: None,
    output: el(e.fields, "output", "", "direct-volume"),
  }
}

///|
fn SectionEditor::face_preview(e : SectionEditor, error : String) -> Unit {
  guard e.surgery is Some(view) else { return }
  let old = view.live
  let original = view.source
  let candidate = if error == "" &&
    e.compiler.values.get(e.current().id) is Some(hit) &&
    hit.edited is Some(result) {
    result
  } else {
    original
  }
  let target = view.key.reference
  if view.measure is Some(box) &&
    e.current().form is Direct(MatchFace(other, _, _)) {
    set(box, "textContent", v(""))
    if error == "" {
      seam_reading(candidate, target, other, box, l("After", "修改后"))
    }
  }
  try {
    let delta = candidate.properties().volume_mm3 -
      original.properties().volume_mm3
    let blend = target.kind is Edge && error == ""
    let selected = if blend {
      let tag = "g" + e.current().id.to_string() + "/"
      candidate.faces
      .search_by(f => f.sources.any(name => name.has_prefix(tag)))
      .unwrap_or(-1)
    } else {
      candidate.locate(e.g.id, target) catch {
        _ => -1
      }
    }
    let frame = if selected >= 0 && !blend {
      Some(candidate.datum(e.g.id, target).frame)
    } else {
      None
    }
    view.live = {
      ..old,
      body: candidate,
      kind: if blend {
        Face
      } else {
        target.kind
      },
      highlight: if blend {
        Some("g" + e.current().id.to_string() + "/")
      } else {
        None
      },
      display: Some(candidate.display(density=36)),
      selected,
      frame,
    }
    set(
      view.output,
      "textContent",
      v(
        if error != "" {
          l("Showing original", "正在显示原始几何")
        } else {
          l("Volume change ", "体积变化 ") +
          (if delta > 0.0005 { "+" } else { "" }) +
          snap(delta).to_string() +
          " mm³"
        },
      ),
    )
  } catch {
    _ => {
      view.live = {
        ..old,
        body: original,
        display: Some(original.display()) catch {
          _ => None
        },
        selected: -1,
        frame: None,
      }
      set(
        view.output,
        "textContent",
        v(l("Local preview unavailable", "无法显示局部预览")),
      )
    }
  }
}

///|
fn face_axes(view : PickView) -> (V3, V3, Double) {
  let x = vec(@math.cos(view.yaw), @math.sin(view.yaw), 0)
  let z = vec(
    x.y * @math.cos(view.pitch),
    -x.x * @math.cos(view.pitch),
    @math.sin(view.pitch),
  )
  let k = 0.86 *
    scalar(view.canvas, "clientWidth").min(scalar(view.canvas, "clientHeight")) /
    view.span
  (x, z.cross(x), k)
}

///|
fn FaceView::begin(vw : FaceView, e : SectionEditor, event : V) -> Unit {
  let view = vw.live
  let p = vec(scalar(event, "offsetX"), scalar(event, "offsetY"), 0)
  let drag = if view.frame is Some(f) &&
    e.current().form is Direct(Offset(_) | Move(_) | Diameter(_)) {
    let (x, y, k) = face_axes(view)
    let q = local_vec(f.origin).minus(view.centre)
    let dx = p.x - scalar(view.canvas, "clientWidth") / 2 - k * x.dot(q)
    let dy = p.y - scalar(view.canvas, "clientHeight") / 2 + k * y.dot(q)
    dx * dx + dy * dy <= 18 * 18 || view.hit(p.x, p.y) == view.selected
  } else {
    false
  }
  vw.dragging = Some({
    layer: e.current(),
    down: p,
    yaw: view.yaw,
    pitch: view.pitch,
    orbit: !drag,
  })
  call_void(view.canvas, "setPointerCapture", [prop(event, "pointerId")])
}

///|
fn FaceView::drag(vw : FaceView, e : SectionEditor, event : V) -> Unit {
  guard vw.dragging is Some(start) && start.layer.form is Direct(op) else {
    return
  }
  let view = vw.live
  let dx = scalar(event, "offsetX") - start.down.x
  let dy = scalar(event, "offsetY") - start.down.y
  if start.orbit {
    view.yaw = start.yaw + dx / 120
    view.pitch = (start.pitch + dy / 120).clamp(min=-1.55, max=1.55)
    view.draw()
    return
  }
  guard view.frame is Some(f) else { return }
  let (x, y, k) = face_axes(view)
  let n = local_vec(f.z)
  let u = x.dot(n)
  let w = y.dot(n)
  let next : @brep.Edit = match op {
    Offset(h) => {
      let step = if vw.key.role is Cylindrical || u * u + w * w < 0.03 {
        -dy / k
      } else {
        (dx * u - dy * w) / (k * (u * u + w * w))
      }
      Offset(snap(h + step))
    }
    Diameter(d) => Diameter(snap(d + dx / k * 2))
    Move(p) => {
      let world = x.times(dx / k).minus(y.times(dy / k))
      let eye = x.cross(y)
      let denom = eye.dot(n)
      let delta = if denom.abs() > 0.08 {
        world.minus(eye.times(world.dot(n) / denom))
      } else {
        world
      }
      let target = if n.x.abs() > 0.99 { vec(0, 1, 0) } else { vec(1, 0, 0) }
      let b = n.cross(target).unit() catch { _ => return }
      Move(
        @solid.v(snap(p.x + delta.dot(b.cross(n))), snap(p.y + delta.dot(b)), 0),
      )
    }
    _ => return
  }
  let numbers = match next {
    Offset(h) | Diameter(h) => [h]
    Move(p) => [p.x, p.y]
    _ => []
  }
  for i, n in numbers {
    if vw.inputs.get(i) is Some(input) {
      set(input, "value", v(n))
    }
  }
  e.update(direct_layer(start.layer.id, start.layer.anchor, next))
}
