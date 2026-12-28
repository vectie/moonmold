///|
// Screen indices live only inside a pick session. +z points toward the eye.
priv struct PickView {
  canvas : V
  display : @brep.Display?
  body : @brep.Body
  centre : V3
  span : Double
  mut yaw : Double
  mut pitch : Double
  mut points : Array[V3]
  mut kind : @brep.Kind
  mut selected : Int32
  highlight : String?
  mut frame : @solid.Frame?
  mut pick : @solid.Vec?
}

///|
fn PickView::draw(view : PickView) -> Unit {
  let c = view.canvas
  let w = scalar(c, "clientWidth")
  let h = scalar(c, "clientHeight")
  if w < 2 || h < 2 {
    return
  }
  let ctx = call(c, "getContext", [v("2d")])
  let ratio = @host.number(global_value("devicePixelRatio")).min(2)
  set(c, "width", v(w * ratio))
  set(c, "height", v(h * ratio))
  call_void(ctx, "setTransform", [v(ratio), v(0), v(0), v(ratio), v(0), v(0)])
  let x = vec(@math.cos(view.yaw), @math.sin(view.yaw), 0)
  let z = vec(
    x.y * @math.cos(view.pitch),
    -x.x * @math.cos(view.pitch),
    @math.sin(view.pitch),
  )
  let y = z.cross(x)
  let k = 0.86 * w.min(h) / view.span
  fn screen(p : @solid.Vec) -> V3 {
    let q = local_vec(p).plus(view.centre.times(-1))
    vec(w / 2 + k * x.dot(q), h / 2 - k * y.dot(q), k * z.dot(q))
  }
  guard view.display is Some(d) else { return }
  let pts = d.mesh.vertices.map(screen)
  view.points = pts
  fn line(p : V3, first : Bool) {
    call_void(ctx, if first { "moveTo" } else { "lineTo" }, [v(p.x), v(p.y)])
  }
  fn dot(p : V3, size : Double, color : String) {
    call_void(ctx, "beginPath", [])
    call_void(ctx, "arc", [v(p.x), v(p.y), v(size), v(0), v(2.0 * @math.PI)])
    set(ctx, "fillStyle", v(color))
    call_void(ctx, "fill", [])
  }
  // Show the complete boundary as a transparent wireframe. Highlight
  // the selected patch even when the list selects a rear face.
  for pass in 0..<2 {
    for i in 0..<view.body.faces.length() {
      let active = view.kind is Face &&
        (
          view.selected == i ||
          (
            view.highlight is Some(prefix) &&
            view.body.faces[i].sources.any(s => s.has_prefix(prefix))
          )
        )
      if active != (pass == 1) {
        continue
      }
      call_void(ctx, "beginPath", [])
      for j in d.starts[i]..<d.starts[i + 1] {
        let (a, b, c) = d.mesh.triangles[j]
        line(pts[a], true)
        line(pts[b], false)
        line(pts[c], false)
        call_void(ctx, "closePath", [])
      }
      set(ctx, "fillStyle", v(if active { "#48bfa5d9" } else { "#699ab52e" }))
      call_void(ctx, "fill", [])
    }
    for i, path in d.paths {
      let active = view.kind is Edge && view.selected == i
      if active != (pass == 1) {
        continue
      }
      call_void(ctx, "beginPath", [])
      for j, p in path {
        line(pts[p], j == 0)
      }
      set(ctx, "lineWidth", v(if active { 4.0 } else { 1.25 }))
      set(ctx, "strokeStyle", v(if active { "#6affd4" } else { "#9ab7c6" }))
      call_void(ctx, "stroke", [])
    }
    if view.kind is Vertex {
      for i in 0..<view.body.vertices.length() {
        let active = view.selected == i
        if active == (pass == 1) {
          dot(
            pts[i],
            if active {
              7
            } else {
              4
            },
            if active {
              "#6affd4"
            } else {
              "#daeaf3"
            },
          )
        }
      }
    }
  }
  if view.frame is Some(f) {
    let p = screen(f.origin)
    let end = screen(f.origin.add(f.z.scale(38 / k)))
    call_void(ctx, "beginPath", [])
    line(p, true)
    line(end, false)
    set(ctx, "lineWidth", v(2))
    set(ctx, "strokeStyle", v("#ffbd68"))
    call_void(ctx, "stroke", [])
    dot(p, 5, "#ffbd68")
    dot(end, 2, "#ffbd68")
  }
  // The datum origin can lie outside a trimmed face. Keep the actual
  // pick visible, even if the axis projects to the very same pixel.
  if view.pick is Some(point) {
    let p = screen(point)
    call_void(ctx, "beginPath", [])
    call_void(ctx, "arc", [v(p.x), v(p.y), v(8), v(0), v(2.0 * @math.PI)])
    for (width, color) in [(4, "#0d151d"), (2, "#6affd4")] {
      set(ctx, "lineWidth", v(width))
      set(ctx, "strokeStyle", v(color))
      call_void(ctx, "stroke", [])
    }
  }
}

///|
fn PickView::hit(
  view : PickView,
  x : Double,
  y : Double,
  cursor? : (@solid.Vec) -> Unit,
) -> Int32 {
  let pts = view.points
  let q = vec(x, y, 0)
  let mut best = -1
  let mut dist = 14.0 * 14.0
  let mut depth = -1.0e30
  let mut pointer = q
  fn consider(i : Int32, p : V3) {
    let d = (p.x - x) * (p.x - x) + (p.y - y) * (p.y - y)
    if d < dist || (d == dist && p.z > depth) {
      best = i
      dist = d
      depth = p.z
      pointer = p
    }
  }
  guard view.display is Some(d) else { return -1 }
  match view.kind {
    Vertex =>
      for i in 0..<view.body.vertices.length() {
        consider(i, pts[i])
      }
    Edge =>
      for i, path in d.paths {
        for j in 1..<path.length() {
          let a = pts[path[j - 1]]
          let u = pts[path[j]].minus(a)
          let t = ((u.x * (x - a.x) + u.y * (y - a.y)) /
          (u.x * u.x + u.y * u.y).max(1.0e-12)).clamp(min=0, max=1)
          consider(i, a.plus(u.times(t)))
        }
      }
    Face =>
      for i in 0..<view.body.faces.length() {
        for j in d.starts[i]..<d.starts[i + 1] {
          let (ia, ib, ic) = d.mesh.triangles[j]
          let a = pts[ia]
          let u = pts[ib].minus(a)
          let v = pts[ic].minus(a)
          let det = u.cross(v).z
          if det.abs() < 1.0e-10 {
            continue
          }
          let r = q.minus(a)
          let s = r.cross(v).z / det
          let t = u.cross(r).z / det
          let z = a.z + s * u.z + t * v.z
          if s >= -1.0e-8 && t >= -1.0e-8 && s + t <= 1.00000001 && z > depth {
            best = i
            depth = z
          }
        }
      }
  }
  if best >= 0 && cursor is Some(report) {
    let w = scalar(view.canvas, "clientWidth")
    let h = scalar(view.canvas, "clientHeight")
    let right = vec(@math.cos(view.yaw), @math.sin(view.yaw), 0)
    let eye = vec(
      right.y * @math.cos(view.pitch),
      -right.x * @math.cos(view.pitch),
      @math.sin(view.pitch),
    )
    let scale = view.span / (0.86 * w.min(h))
    let offset = right
      .times(pointer.x - w / 2)
      .plus(eye.cross(right).times(h / 2 - pointer.y))
      .plus(eye.times(depth))
    report(view.centre.plus(offset.times(scale)).native_vec())
  }
  best
}

///|
fn PickView::bind(
  view : PickView,
  select : (Int32, @solid.Vec?) -> Unit,
) -> Unit {
  let c = view.canvas
  set(
    c,
    "onpointerdown",
    v(fn(e : V) {
      let id = prop(e, "pointerId")
      call_void(c, "setPointerCapture", [id])
      let x = scalar(e, "clientX")
      let y = scalar(e, "clientY")
      let yaw = view.yaw
      let pitch = view.pitch
      let mut moved = false
      set(
        c,
        "onpointermove",
        v(fn(m : V) {
          if !truthy(call(c, "hasPointerCapture", [id])) {
            return
          }
          let dx = scalar(m, "clientX") - x
          let dy = scalar(m, "clientY") - y
          if dx.abs() + dy.abs() > 5 {
            moved = true
          }
          if moved {
            view.yaw = yaw + dx * 0.01
            view.pitch = pitch + dy * 0.01
            view.draw()
          }
        }),
      )
      set(
        c,
        "onpointerup",
        v(fn(u : V) {
          if moved || !truthy(call(c, "hasPointerCapture", [id])) {
            return
          }
          let r = call(c, "getBoundingClientRect", [])
          let mut point = None
          let i = view.hit(
            scalar(u, "clientX") - scalar(r, "left"),
            scalar(u, "clientY") - scalar(r, "top"),
            cursor=fn(p) { point = Some(p) },
          )
          select(i, point)
        }),
      )
    }),
  )
}
