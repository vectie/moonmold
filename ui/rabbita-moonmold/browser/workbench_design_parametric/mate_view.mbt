///|
// Separating axes for two oriented stock boxes. Touch is not penetration.
// A stock box ignores added material and fills voids. Never certify clearance.
fn stock_overlap(a : Component, b : Component) -> Bool {
  if a.tree is None || b.tree is None {
    return false
  }
  let delta = a.pose.point(a.centre()).plus(b.pose.point(b.centre()).times(-1))
  fn radius(c : Component, n : V3) -> Double {
    let e = c.extent()
    (
      n.dot(c.pose.x).abs() * e.x +
      n.dot(c.pose.y).abs() * e.y +
      n.dot(c.pose.z).abs() * e.z
    ) /
    2
  }
  fn apart(n : V3) -> Bool {
    let length = n.dot(n).sqrt()
    length > 0.0000000001 &&
    delta.dot(n).abs() >= radius(a, n) + radius(b, n) - 0.000001 * length
  }
  for u in [a.pose.x, a.pose.y, a.pose.z] {
    if apart(u) {
      return false
    }
    for w in [b.pose.x, b.pose.y, b.pose.z] {
      if apart(w) || apart(u.cross(w)) {
        return false
      }
    }
  }
  true
}

///|
// Classify only a nominal shaft inside a straight through bore. This is a
// relation between design features, not evidence of solid mesh clearance.
fn nominal_bore(shaft : Component, body : Component) -> Bool raise {
  guard shaft.tree is Some({ base: Cylinder(d, _, _, _), .. }) &&
    body.tree is Some(t) &&
    !t.steps.any(f => f.enabled && f.operation is Extrude(_, _)) else {
    return false
  }
  for f in t.steps {
    guard f.enabled &&
      f.operation is Through(s) &&
      s.profile is Circle(bore) &&
      d <= bore else {
      continue
    }
    let plane = plane(t.base, s.face)
    for i, _ in placements(plane, s) {
      let frame = body.pose.compose(
        body.mount_point(f.id.to_string() + ":" + i.to_string()),
      )
      let delta = frame.origin.plus(shaft.pose.origin.times(-1))
      let radial = delta.cross(frame.z)
      if shaft.pose.z.dot(frame.z).abs() > 0.999999999999 &&
        radial.dot(radial).sqrt() + d / 2 <= bore / 2 + 0.000001 {
        return true
      }
    }
  }
  false
}

///|
fn range_check(
  parts : Array[Component],
  mates : Array[MateEdit],
  edit : MateEdit,
) -> String raise {
  guard edit.placement is Attach(m) && m.joint.travel() is Some((lo, hi, _)) else {
    return ""
  }
  let moving : Map[String, Bool] = Map([])
  moving[edit.id] = true
  let graph = change_mate(mates, edit)
  for _ in 0..<graph.length() {
    let count = moving.length()
    for a in graph {
      if a.placement is Attach(c) && moving.contains(c.parent) {
        moving[a.id] = true
      }
    }
    if count == moving.length() {
      break
    }
  }
  let query = SolidQuery::new()
  let mut hits = 0
  let mut touches = 0
  let mut unknown = 0
  let mut checks = 0
  let mut best = 1.0e80
  let mut closest = ""
  let examples = []
  let mut first_pose = []
  for i in 0..<13 {
    let x = lo + (hi - lo) * i.to_double() / 12
    let joint : Joint = if m.joint is Revolute(_, _, _) {
      Revolute(lo, hi, x)
    } else {
      Slider(lo, hi, x)
    }
    let sample = { ..edit, placement: Attach({ ..m, joint, }), }
    let solved = resolve_mates(parts, change_mate(mates, sample))
    if i == 0 {
      first_pose = solved
    }
    for pair in query.pairs(solved, Some(moving)) {
      checks += 1
      let label = snap(x).to_string() +
        (if joint is Revolute(_, _, _) { "°" } else { " mm" }) +
        " · " +
        pair.label() +
        " · " +
        pair.summary()
      match pair.result {
        None => unknown += 1
        Some(r) =>
          match r.contact {
            Interference => hits += 1
            Touching => touches += 1
            Separated => {
              if r.gap_mm < best {
                closest = label
                best = r.gap_mm
              }
              continue
            }
          }
      }
      if examples.length() < 3 {
        examples.push(label)
      }
    }
  }
  let interval = travel_report(first_pose, moving, m, query, lo, hi) catch {
    _ => l("Continuous range unresolved", "连续行程未能判定")
  }
  let lines = [
    interval,
    l("13 poses · interference ", "13 个姿态 · 干涉 ") +
    hits.to_string() +
    l(" · touch ", " · 接触 ") +
    touches.to_string() +
    l(" · unresolved ", " · 未能判定 ") +
    unknown.to_string(),
    checks.to_string() +
    l(" pair checks · sample details", " 次配对检查 · 采样详情"),
  ]
  lines.append(examples)
  if closest != "" {
    lines.push(
      l("Smallest sampled gap · ", "采样最小正间隙 · ") + closest,
    )
  }
  lines.join("\n")
}

///|
priv struct StockFace {
  points : Array[V3]
  depth : Double
  shade : Double
  selected : Bool
}

///|
// Interactive assembly diagram. Native candidate review remains authoritative.
fn draw_mate(
  canvas : V,
  parts : Array[Component],
  id : String,
  pivot : Pose?,
  query : SolidQuery,
) -> Unit {
  let w = scalar(canvas, "clientWidth")
  let h = scalar(canvas, "clientHeight")
  if w < 10 || h < 10 {
    return
  }
  let ratio = @host.number(global_value("devicePixelRatio")).min(2.0)
  set(canvas, "width", v(w * ratio))
  set(canvas, "height", v(h * ratio))
  let ctx = call(canvas, "getContext", [v("2d")])
  call_void(ctx, "scale", [v(ratio), v(ratio)])
  let right = vec(0.8, 0.6, 0)
  let front = vec(0.48, -0.64, 0.6)
  let up = front.cross(right)
  let mut left = 1000000000000.0
  let mut bottom = 1000000000000.0
  let mut top = -1000000000000.0
  let mut far = -1000000000000.0
  fn project(q : V3) -> V3 {
    let x = q.dot(right)
    let y = q.dot(up)
    left = left.min(x)
    far = far.max(x)
    bottom = bottom.min(y)
    top = top.max(y)
    vec(x, y, q.dot(front))
  }
  let faces : Array[StockFace] = []
  let paths : Array[(Bool, Array[V3])] = []
  for c in parts {
    if c.tree is None {
      let body = query.world(c) catch { _ => continue }
      for e in body.edges {
        let n = match e.curve {
          Line(_, _) => 1
          Arc(_, _, _, angle) => (angle * 10).ceil().to_int().max(2)
          Bezier(_, _, _, _) => 24
          Trace(poles) => poles.length().min(128)
          Rational(net, _, _) => (net.poles.length() * 4).clamp(min=24, max=128)
        }
        paths.push(
          (
            c.id == id,
            Array::makei(n + 1, i => {
              project(local_vec(e.curve.at(i.to_double() / n.to_double())))
            }),
          ),
        )
      }
      continue
    }
    let e = c.extent().times(0.5)
    let centre = c.pose.point(c.centre())
    let edges = [c.pose.x.times(e.x), c.pose.y.times(e.y), c.pose.z.times(e.z)]
    for i, axis in [c.pose.x, c.pose.y, c.pose.z] {
      let sign = if axis.dot(front) >= 0 { 1.0 } else { -1.0 }
      let o = centre.plus(edges[i].times(sign))
      let u = edges[(i + 1) % 3]
      let b = edges[(i + 2) % 3]
      let points = []
      for (s, t) in [(-1.0, -1.0), (1.0, -1.0), (1.0, 1.0), (-1.0, 1.0)] {
        points.push(project(o.plus(u.times(s)).plus(b.times(t))))
      }
      faces.push({
        points,
        depth: o.dot(front),
        shade: axis.z * sign,
        selected: c.id == id,
      })
    }
  }
  let mark = pivot.map(p => project(p.origin))
  let scale = ((w - 46) / (far - left).max(1)).min(
    (h - 42) / (top - bottom).max(1),
  )
  fn x(q : V3) -> Double {
    w / 2 + (q.x - (far + left) / 2) * scale
  }
  fn y(q : V3) -> Double {
    h / 2 - (q.y - (top + bottom) / 2) * scale
  }
  faces.sort_by((a, b) => a.depth.compare(b.depth))
  for f in faces {
    call_void(ctx, "beginPath", [])
    for i, q in f.points {
      call_void(ctx, if i == 0 { "moveTo" } else { "lineTo" }, [
        v(x(q)),
        v(y(q)),
      ])
    }
    call_void(ctx, "closePath", [])
    set(
      ctx,
      "fillStyle",
      v(
        if f.selected {
          if f.shade > 0.5 {
            "#84d8bf"
          } else {
            "#408c80"
          }
        } else if f.shade > 0.5 {
          "#627f94"
        } else {
          "#364f64"
        },
      ),
    )
    set(ctx, "strokeStyle", v(if f.selected { "#b5f4d9" } else { "#8aabba" }))
    call_void(ctx, "fill", [])
    call_void(ctx, "stroke", [])
  }
  for (selected, points) in paths {
    call_void(ctx, "beginPath", [])
    for i, q in points {
      call_void(ctx, if i == 0 { "moveTo" } else { "lineTo" }, [
        v(x(q)),
        v(y(q)),
      ])
    }
    set(ctx, "strokeStyle", v(if selected { "#9ce9d1" } else { "#84a7c4" }))
    set(ctx, "lineWidth", v(if selected { 1.6 } else { 1.0 }))
    call_void(ctx, "stroke", [])
  }
  if mark is Some(o) {
    call_void(ctx, "beginPath", [])
    call_void(ctx, "arc", [v(x(o)), v(y(o)), v(5), v(0), v(2.0 * @math.PI)])
    set(ctx, "fillStyle", v("#ffc570"))
    set(ctx, "strokeStyle", v("#312313"))
    call_void(ctx, "fill", [])
    call_void(ctx, "stroke", [])
  }
}
