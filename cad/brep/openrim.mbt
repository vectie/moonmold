///|
// On the first support the chain runs from start to end. Each
// terminator has a rim on both supports at the same vertex.
priv struct RollEnd {
  vertex : Int32
  cap : Int32
  left : Int32
  right : Int32
  seam : (Int32, Int32)?
}

///|
priv struct RollPath {
  chain : Array[Int32]
  start : RollEnd
  end : RollEnd
}

///|
fn Body::roll_path(body : Body, index : Int32) -> RollPath? {
  let sides = body.edges[index].faces
  let a = sides[0]
  let b = sides[1]
  guard body.faces[a].surface is Spline(_) && body.faces[b].surface is Spline(_) else {
    return None
  }
  for loop_ in body.faces[a].loops {
    guard loop_.search_by(u => u.edge == index) is Some(seed) else { continue }
    let n = loop_.length()
    fn edge(i : Int32) -> Int32 {
      loop_[(i + n) % n].edge
    }
    fn common(i : Int32) -> Bool {
      body.edges[edge(i)].faces.contains(b)
    }
    let mut begin = seed
    while common(begin - 1) {
      begin -= 1
      if begin + n == seed {
        return None
      }
    }
    let mut last = seed
    while common(last + 1) {
      last += 1
    }
    fn terminal(vertex : Int32, left : Int32) -> RollEnd? {
      let walls = body.edges[left].faces
      let cap = if walls[0] == a { walls[1] } else { walls[0] }
      let tip = body.vertices[vertex]
      let direction = body
        .patch(body.faces[a])
        .outward(tip)
        .cross(body.patch(body.faces[b]).outward(tip))
      guard direction.length() > 1.0e-6 &&
        body.patch(body.faces[cap]).outward(tip).dot(direction.unit()).abs() >
        1.0e-5 else {
        return None
      }
      fn next(face : Int32, from : Int32) -> Int32? {
        for w in body.faces[face].loops {
          guard w.search_by(u => u.edge == from) is Some(k) else { continue }
          let after = w[k].forward == (body.edges[from].end == vertex)
          return Some(
            w[(k + (if after { 1 } else { w.length() - 1 })) % w.length()].edge,
          )
        }
        None
      }
      guard next(cap, left) is Some(side) else { return None }
      let e = body.edges[side]
      if e.faces.contains(b) {
        return Some({ vertex, cap, left, right: side, seam: None, })
      }
      // Two coplanar patches of the same end may meet at a straight
      // partition. Keep both and shorten their common edge to the arc.
      let other = if e.faces[0] == cap { e.faces[1] } else { e.faces[0] }
      guard body.faces[cap].surface is Plane(_, _) &&
        e.curve is Line(_, _) &&
        body.faces[other].surface is Plane(_, _) &&
        next(other, side) is Some(right) &&
        body.edges[right].faces.contains(b) else {
        return None
      }
      let q = body.vertices[vertex]
      let u = body.patch(body.faces[cap]).outward(q)
      let v0 = body.patch(body.faces[other]).outward(q)
      guard u.sub(v0).length() < EPS else { return None }
      Some({ vertex, cap, left, right, seam: Some((side, other)), })
    }
    let chain = Array::makei(last - begin + 1, i => edge(begin + i))
    guard terminal(body.edges[edge(begin)].start, edge(begin - 1))
      is Some(start) &&
      terminal(body.edges[edge(last)].end, edge(last + 1)) is Some(end) else {
      return None
    }
    return Some({ chain, start, end, })
  }
  None
}

///|
/// One witnessed pick per open spline intersection chain with transverse ends.
pub fn Body::rolling_chains(
  body : Body,
  occurrence : String,
) -> Array[(Reference, Array[Curve])] {
  let result = []
  for k, e in body.edges {
    guard body.roll_path(k) is Some(path) && path.chain[0] == k else {
      continue
    }
    let p = e.curve.at(0.5)
    let normals = e.faces.map(i => body.patch(body.faces[i]).outward(p))
    guard normals[0].cross(normals[1]).length() > 1.0e-5 else { continue }
    let key = body.bind(occurrence, Edge, k) catch { _ => continue }
    result.push((key, path.chain.map(i => body.edges[i].curve)))
  }
  result
}

///|
// A chord is a local driving coordinate. The boundary plane is the
// normal plane of the sharp intersection, common to both neighbours.
priv struct RollPlane {
  seed : Vec
  origin : Vec
  normal : Vec
}

///|
fn open_strip(
  left : Patch,
  right : Patch,
  a : RollSide,
  b : RollSide,
  guides : Array[Curve],
  caps : Array[Patch],
  r : Double,
  law : RollLaw?,
) -> (@nurbs.Surface, Double) raise {
  let planes = []
  fn plane(seed : Vec) -> RollPlane raise {
    let tangent = left.outward(seed).cross(right.outward(seed))
    guard tangent.length() > 1.0e-6 else { fail("Singular open intersection") }
    {
      seed,
      origin: seed,
      normal: tangent.unit().scale(if r > 0 { 1 } else { -1 }),
    }
  }
  // Shorten a chord until projected tangent travel is regular. The
  // Newton solve still uses the two actual offset supports at each sample.
  fn piece(
    c : Curve,
    lo : Double,
    hi : Double,
    x : RollPlane,
    y : RollPlane,
    depth : Int32,
  ) -> Unit raise {
    let middle = (lo + hi) / 2
    let m = plane(c.at(middle))
    let dir = y.seed.sub(x.seed)
    if dir.length() > EPS && [x, m, y].all(q => q.normal.dot(dir.unit()) > 0.94) {
      planes.push(y)
      return
    }
    guard depth > 0 else { fail("Folded open intersection") }
    piece(c, lo, middle, x, m, depth - 1)
    piece(c, middle, hi, m, y, depth - 1)
  }
  planes.push(plane(guides[0].at(0)))
  for c in guides {
    piece(c, 0, 1, planes[planes.length() - 1], plane(c.at(1)), 12)
  }
  let n = planes.length() - 1
  // At an oblique end the two contacts reach the cap at different
  // stations. Continue just far enough to bracket the whole end section.
  for (i, k) in [(0, 0), (n, 1)] {
    let h = planes[i]
    let toward = if i == 0 { -1.0 } else { 1.0 }
    let slope = caps[k].outward(h.seed).dot(h.normal) * toward
    guard slope > 1.0e-5 else { fail("Round grazes a terminating face") }
    let size = match law {
      Some(profile) => profile.at(k.to_double(), r).0
      None => r
    }
    let mut distance = 0.0
    for attempt in 0..<6 {
      let q = h.seed.add(h.normal.scale(distance * toward))
      let poles = ball_section(a, b, h.seed, h.normal, q, size)
      let mut gap = 0.0
      if caps[k].surface is Plane(_, _) {
        let normal = caps[k].outward(h.seed)
        for p in poles.poles {
          gap = gap.max(normal.dot(h.seed.sub(p.point)))
        }
      } else {
        // Poles generally miss the sphere. Bracket the arc itself
        // against the curved wall, then verify each fitted station.
        let arc = @nurbs.curve(@nurbs.bezier(2), poles.poles)
        for j in 0..<=16 {
          gap = gap.max(-caps[k].end_gap(arc.at(j.to_double() / 16).point).0)
        }
      }
      if gap < 1.0e-11 {
        planes[i] = { ..h, origin: q, }
        break
      }
      guard attempt < 5 else { fail("Cannot bracket rolling cap") }
      distance += 1.5 * gap / slope
    }
  }
  let cuts = Array::makei(n + 1, i => i.to_double())
  let distances = [0.0]
  for i in 1..<=n {
    distances.push(
      distances[i - 1] + planes[i].origin.sub(planes[i - 1].origin).length(),
    )
  }
  if law is Some(profile) {
    for i in 0..<n {
      let span = distances[i + 1] - distances[i]
      guard span > EPS else { fail("Coincident rolling stations") }
      for row in profile.rows {
        let u = (row.0 * distances[n] - distances[i]) / span
        if u > 1.0e-12 && u < 1 - 1.0e-12 {
          cuts.push(i.to_double() + u)
        }
      }
    }
  }
  fn station(t : Double) -> BallSection raise {
    let k = t.floor().to_int().min(n - 1)
    let u = t - k.to_double()
    let x = planes[k]
    let y = planes[k + 1]
    let seed = if u < 0.5 { x.seed } else { y.seed }
    if law is Some(profile) {
      // Share first derivatives at chord joints. A discontinuous
      // plane speed would move the envelope circle at a join.
      let span = distances[k + 1] - distances[k]
      let q = (distances[k] + u * span) / distances[n]
      let (size, slope) = profile.at(q, r)
      fn frame(get : (RollPlane) -> Vec) -> (Vec, Vec) {
        fn speed(i : Int32) -> Vec {
          let lo = (i - 1).max(0)
          let hi = (i + 1).min(n)
          get(planes[hi])
          .sub(get(planes[lo]))
          .scale(span / (distances[hi] - distances[lo]))
        }
        let delta = get(y).sub(get(x))
        let a = speed(k)
        let b = speed(k + 1)
        let point = get(x)
          .add(delta.scale(u * u * (3 - 2 * u)))
          .add(a.scale(u * (1 - u) * (1 - u)))
          .sub(b.scale(u * u * (1 - u)))
        let rate = delta
          .scale(6 * u * (1 - u))
          .add(a.scale((1 - u) * (1 - 3 * u)))
          .add(b.scale(u * (3 * u - 2)))
        (point, rate)
      }
      let (point, dp) = frame(h => h.origin)
      let (axis, da) = frame(h => h.normal)
      let normal = axis.unit()
      let rate = da.sub(normal.scale(normal.dot(da))).scale(1 / axis.length())
      return ball_section(
        a,
        b,
        seed,
        normal,
        point,
        size,
        motion=(slope * span / distances[n], rate, dp),
      )
    }
    let point = x.origin.scale(1 - u).add(y.origin.scale(u))
    let normal = x.normal.scale(1 - u).add(y.normal.scale(u)).unit()
    ball_section(a, b, seed, normal, point, r)
  }
  (fit_rolling_band(station, cuts), 0.5 / n.to_double())
}

///|
// Measure the signed residual along the actual wall normal. For
// bounded charts, the foot may land on a natural edge. A zero residual
// must also pass the on-surface check before it can become a trim.
fn Patch::end_gap(cap : Patch, p : Vec) -> (Double, Vec) raise {
  let (q, normal) = match cap.surface {
    Plane(origin, _) => (origin, cap.outward(origin))
    Spline(net) => {
      let (u, w) = net.project(p)
      let f = net.at(u, w)
      (f.point, f.normal().scale(if cap.positive { 1 } else { -1 }))
    }
    _ => {
      guard cap.surface.projection(p) is Some(q) else {
        fail("Ambiguous end projection")
      }
      (q, cap.outward(q))
    }
  }
  (p.sub(q).dot(normal), normal)
}

///|
// Intersect the rolling surface with the cap in the transverse
// parameter. Both rails and the cap use the same two endpoint solves.
fn rolling_cap(
  strip : @nurbs.Surface,
  cap : Patch,
  end : Double,
  half : Double,
) -> (Double, Double, Curve) raise {
  let step = if end == 0 { half } else { -half }
  fn root(w : Double) -> Double raise {
    let mut lo = end
    let mut hi = end + step
    fn height(u : Double) -> Double raise {
      cap.end_gap(strip.at(u, w).point).0
    }
    guard height(lo) >= -1.0e-10 && height(hi) < -1.0e-10 else {
      fail("Round runs into adjacent end")
    }
    let mut t = lo
    for _ in 0..<52 {
      let f = strip.at(t, w)
      let (gap, normal) = cap.end_gap(f.point)
      let slope = normal.dot(f.du)
      if gap.abs() < 1.0e-11 {
        guard slope * step < 0 &&
          slope.abs() > 1.0e-5 * f.du.length() &&
          cap.surface.on(f.point) else {
          fail("Round grazes or misses the end face")
        }
        return t
      }
      if gap > 0 {
        lo = t
      } else {
        hi = t
      }
      let next = if slope * step < 0 { t - gap / slope } else { t }
      t = if next > lo.min(hi) && next < lo.max(hi) {
        next
      } else {
        (lo + hi) / 2
      }
    }
    fail("Unresolved rolling end")
  }
  let a = root(0)
  let b = root(1)
  if cap.surface is Plane(origin, normal) &&
    strip.iso(end).poles.all(p => {
      normal.dot(p.point.sub(origin)).abs() < 1.0e-11
    }) {
    return (end, end, spline_edge(strip.iso(end)))
  }
  fn section(w : Double) -> Vec raise {
    strip.at(root(w), w).point
  }
  (a, b, fit_shared_curve(Spline(strip), cap.surface, section))
}

///|
fn Body::open_round(
  body : Body,
  indices : Array[Int32],
  tag : String,
  radius : Double,
  a : RollSide,
  b : RollSide,
  law : RollLaw?,
) -> Body raise {
  guard body.roll_path(indices[0]) is Some(path) &&
    indices.all(k => path.chain.contains(k)) else {
    fail("Choose one continuous intersection with transverse ends")
  }
  let sides = body.edges[indices[0]].faces
  let i = sides[0]
  let j = sides[1]
  let patches = body.patches()
  let left = patches[i]
  let right = patches[j]
  let guides = path.chain.map(k => body.edges[k].curve)
  let p = guides[0].at(0.5)
  let r = if left
    .outward(p)
    .cross(right.outward(p))
    .dot(guides[0].derivative(0.5)) >
    0 {
    radius
  } else {
    -radius
  }
  let caps = [patches[path.start.cap], patches[path.end.cap]]
  // An end on a natural UV boundary may need virtual contact beyond
  // that boundary. Continue only the solver's supports. The retained
  // rails are checked against the original trims below.
  fn support(side : RollSide) -> RollSide raise {
    let mut margin = 0.0
    for stop in [path.start, path.end] {
      let uv = trim_coordinates(side.net, body.vertices[stop.vertex])
      let jet = side.net.at(uv.x, uv.y)
      let distance = uv.x.min(uv.y).min(1 - uv.x).min(1 - uv.y)
      let travel = radius *
        jet.du.length().max(jet.dv.length()) /
        jet.du.cross(jet.dv).length()
      margin = margin.max(travel - distance)
    }
    if margin > 0 {
      { ..side, net: side.net.extended(margin.min(0.1)), }
    } else {
      side
    }
  }
  let (strip, half) = open_strip(
    left,
    right,
    support(a),
    support(b),
    guides,
    caps,
    r,
    law,
  )
  let (u0, v0, start) = rolling_cap(strip, patches[path.start.cap], 0, half)
  let (u1, v1, finish) = rolling_cap(strip, patches[path.end.cap], 1, half)
  let t = strip.transpose()
  let first = Curve::Rational(t.iso(0), u0, u1)
  let second = Curve::Rational(t.iso(1), v1, v0)
  for (side, w, lo, hi) in [(left, 0.0, u0, u1), (right, 1.0, v0, v1)] {
    let domain = side.domain()
    for k in 1..<32 {
      let f = strip.at(lo + (hi - lo) * k.to_double() / 32, w)
      guard f.normal().dot(side.outward(f.point)) < -0.9999999999 &&
        domain.contains(f.point) else {
        fail("Round leaves support")
      }
    }
  }
  let bounds : Map[Int32, (Double, Double)] = Map([])
  let arcs : Map[(Int32, Int32), Curve] = Map([])
  fn terminate(
    stop : RollEnd,
    c : Curve,
    at_start : Bool,
  ) -> Array[Curve] raise {
    fn meet(index : Int32, q : Vec) -> Unit raise {
      let edge = body.edges[index]
      let u = if r < 0 &&
        stop.seam is Some((seam, _)) &&
        index == seam &&
        edge.curve is Line(p, z) {
        // A concave round adds material. Extend only a straight cap
        // partition, never extrapolate a contact on the support rim.
        let dir = z.sub(p)
        q.sub(p).dot(dir) / dir.dot(dir)
      } else if edge.curve.parameter(q) is Some(t) {
        t
      } else {
        fail("Round misses end rim")
      }
      let (lo, hi) = bounds.get(index).unwrap_or((0.0, 1.0))
      bounds[index] = if edge.start == stop.vertex { (u, hi) } else { (lo, u) }
    }
    meet(stop.left, c.at(0))
    meet(stop.right, c.at(1))
    fn join(face : Int32, k : Int32, arc : Curve) -> Unit raise {
      let wall = patches[face].domain()
      guard [0.25, 0.5, 0.75].all(w => wall.contains(arc.at(w)) == (r > 0)) else {
        fail("Round outside cap")
      }
      arcs[(face, k)] = if at_start { arc.reverse() } else { arc }
    }
    guard stop.seam is Some((seam, other)) else {
      join(stop.cap, if at_start { stop.right } else { stop.left }, c)
      return [c]
    }
    let edge = body.edges[seam].curve
    let n = body.plane_normal(stop.cap).cross(edge.derivative(0)).unit()
    let hits = c.pierce(Plane(edge.at(0), n))
    guard hits.get(0) is Some(u) &&
      u > 0 &&
      u < 1 &&
      hits.all(t => near(c.at(t), c.at(u))) else {
      fail("Round misses the end partition")
    }
    meet(seam, c.at(u))
    let a = c.trim(0, u)
    let b = c.trim(u, 1)
    join(stop.cap, if at_start { seam } else { stop.left }, a)
    join(other, if at_start { stop.right } else { seam }, b)
    [a, b]
  }
  let head = terminate(path.start, start, true)
  let tail = terminate(path.end, finish, false)
  for h, face in body.faces {
    for l, wire in face.loops {
      let curves = []
      for u in wire {
        let k = u.edge
        if path.chain.contains(k) {
          if k == path.chain[0] {
            curves.push(if h == i { first } else { second })
          }
          continue
        }
        let c = body.edges[k].curve
        let cut = if bounds.get(k) is Some((lo, hi)) {
          guard hi > lo else { fail("Round consumes end rim") }
          c.trim(lo, hi)
        } else {
          c
        }
        curves.push(if u.forward { cut } else { cut.reverse() })
        if arcs.get((h, k)) is Some(arc) {
          curves.push(arc)
        }
      }
      patches[h].loops[l] = curves
    }
  }
  patches.push({
    surface: Spline(strip),
    positive: false,
    loops: [
      head +
      [second.reverse()] +
      tail.rev().map(c => c.reverse()) +
      [first.reverse()],
    ],
    sources: [tag + "/round/0"],
  })
  stitch(patches)
}

///|
/// Mid-isocurve of a freshly built rolling strip, clipped to its
/// incident end faces. The untrimmed net can extend beyond both caps.
pub fn Body::rolling_midline(body : Body, index : Int32) -> Curve raise {
  guard body.faces.get(index) is Some(face) && face.surface is Spline(net) else {
    fail("Expected a rolling strip")
  }
  let line = Curve::Rational(net.transpose().iso(0.5), 0, 1)
  let mut lo = 0.0
  let mut hi = 1.0
  for wire in face.loops {
    for u in wire {
      let e = body.edges[u.edge]
      // Work on the retained trim. An adjacent strip can be tangent
      // along an entire seam, so intersecting its unbounded surface
      // with the midline need not isolate a single crossing.
      let (x, a) = pullback(net, e.curve.at(0))
      let (y, b) = pullback(net, e.curve.at(1))
      if a.min(b) > 0.5 || a.max(b) < 0.5 || (a - b).abs() < 1.0e-12 {
        continue
      }
      let mut t = (0.5 - a) / (b - a)
      let mut left = 0.0
      let mut right = 1.0
      let mut hit = x + (y - x) * t
      for _ in 0..<48 {
        let p = e.curve.at(t)
        if line.at(hit).sub(p).length() < 1.0e-10 {
          break
        }
        let (s, w) = pullback(net, p)
        hit = s
        if (w - 0.5).abs() < 1.0e-12 {
          break
        }
        if (w < 0.5) == (a < b) {
          left = t
        } else {
          right = t
        }
        let rate = chart_delta(net.at(s, w), e.curve.derivative(t)).y
        let next = if rate != 0 { t + (0.5 - w) / rate } else { t }
        t = if next > left && next < right { next } else { (left + right) / 2 }
      }
      guard near(line.at(hit), e.curve.at(t)) else {
        fail("Unresolved rolling midline")
      }
      if hit < 0.5 {
        lo = lo.max(hit)
      } else {
        hi = hi.min(hit)
      }
    }
  }
  line.trim(lo, hi)
}
