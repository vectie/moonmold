///|
/// A bounded face of a planar sketch. Outer wire runs counterclockwise.
/// Keys depend on sorted source intervals, never viewport coordinates.
pub struct Cell {
  key : String
  area_mm2 : Double
  loops : Array[Array[(String, Curve)]]
}

///|
fn Cell::sides(c : Cell) -> Array[Side] {
  let result = []
  for w in c.loops {
    for (key, curve) in w {
      result.push({ sources: [key], curve, })
    }
  }
  result
}

///|
/// Strict material hit, excluding holes and shared boundaries.
pub fn Cell::contains(c : Cell, p : Vec) -> Bool {
  let sides = c.sides()
  !sides.any(s => s.curve.parameter(p) is Some(_)) && inside(sides, p)
}

///|
fn cell_of(loops : Array[Array[Side]]) -> Cell {
  let mut area = 0.0
  let ids = []
  let paths = loops.map(w => {
    area += winding(w)
    w.map(s => {
      ids.push(s.sources[0])
      (s.sources[0], s.curve)
    })
  })
  ids.sort()
  { key: ids.join(","), area_mm2: area, loops: paths, }
}

///|
// A line tangent within modelling tolerance must contribute one event.
// Two numerical roots around the extremum would create a sliver.
fn sketch_hits(a : Curve, b : Curve, emit : (Vec) -> Unit) -> Unit raise {
  match (a, b) {
    (Line(p, q), Arc(o, x, _, _)) | (Arc(o, x, _, _), Line(p, q)) => {
      let u = q.sub(p).unit()
      let h = p.add(u.scale(o.sub(p).dot(u)))
      if (h.sub(o).length() - x.length()).abs() <= EPS {
        emit(h)
        return
      }
    }
    (Arc(p, x, _, _), Arc(q, y, _, _)) => {
      let d = q.sub(p)
      let r = x.length()
      let s = y.length()
      if d.length() > EPS &&
        (
          (d.length() - r - s).abs() <= EPS ||
          (d.length() - (r - s).abs()).abs() <= EPS
        ) {
        emit(
          p.add(d.unit().scale(if s > r && d.length() < s { -r } else { r })),
        )
        return
      }
    }
    _ => ()
  }
  crossings(a, b, emit)
}

///|
fn Curve::departure(c : Curve) -> (Double, Double) raise {
  let v0 = c.derivative(0)
  guard v0.length() > EPS else { fail("Degenerate sketch tangent") }
  let t = v0.unit()
  let k = match c {
    Line(_, _) => 0.0
    Arc(_, x, y, _) =>
      if x.cross(y).z > 0 {
        1 / x.length()
      } else {
        -1 / x.length()
      }
    Bezier(a, b, p, _) =>
      v0.cross(p.sub(b.scale(2)).add(a)).z * 6 / (v0.dot(v0) * v0.length())
    Rational(net, a, b) => {
      let acceleration = net.at(a).acceleration.scale((b - a) * (b - a))
      v0.cross(acceleration).z / (v0.dot(v0) * v0.length())
    }
    Trace(_) => fail("Unsupported sketch curve")
  }
  let a = @math.atan2(t.y, t.x)
  (a, k)
}

///|
/// Find minimal bounded cells of a sketch, including nested wires.
/// Curves must have distinct names and lie in XY. Split circles into
/// semicircles. Open strokes create no material on their own.
///
/// ```mbt check
/// test {
///   let a = @solid.v(0, 0, 0)
///   let b = @solid.v(4, 0, 0)
///   let c = @solid.v(0, 3, 0)
///   let cells = @brep.sketch_cells([
///     ("a", Line(a, b)),
///     ("b", Line(b, c)),
///     ("c", Line(c, a)),
///   ])
///   assert_true(cells[0].contains(@solid.v(1, 1, 0)))
///   assert_eq(@brep.material(cells, [cells[0].key]).length(), 1)
/// }
/// ```
pub fn sketch_cells(input : Array[(String, Curve)]) -> Array[Cell] raise {
  guard input.length() <= 384 else { fail("Sketch is too large") }
  let marks : Array[Array[Double]] = Array::makei(input.length(), _ => [])
  let keys = Map([])
  for i, (key, c) in input {
    if c is Rational(net, a, b) {
      net.validate()
      guard net.basis.degree == 2 &&
        net.poles.length() == 3 &&
        a >= 0 &&
        a <= 1 &&
        b >= 0 &&
        b <= 1 &&
        net.poles.all(k => k.point.z.abs() < EPS) else {
        fail("Expected a planar rational quadratic span")
      }
    }
    guard !key.is_empty() &&
      !key.contains(",") &&
      !keys.contains(key) &&
      !(c is Trace(_)) &&
      !near(c.at(0), c.at(1)) &&
      [0.0, 0.25, 0.75, 1.0].all(t => c.at(t).z.abs() < EPS) else {
      fail("Invalid sketch curve")
    }
    keys[key] = true
    if c is Arc(_, x, y, t) {
      guard t > 0 &&
        t < 2 * @math.PI &&
        x.length() > EPS &&
        (x.length() - y.length()).abs() < EPS &&
        x.unit().dot(y.unit()).abs() < EPS else {
        fail("Invalid circular trim")
      }
    }
    for j in 0..<i {
      let d = input[j].1
      sketch_hits(c, d, p => {
        if c.parameter(p) is Some(a) && d.parameter(p) is Some(b) {
          marks[i].push(a)
          marks[j].push(b)
        }
      })
    }
  }
  let vertices : Array[Vec] = []
  let fans : Array[Array[Int32]] = []
  fn vertex(p : Vec) -> Int32 {
    if vertices.search_by(q => near(q, p)) is Some(i) {
      return i
    }
    vertices.push(p)
    fans.push([])
    vertices.length() - 1
  }
  let edges : Array[Side] = []
  let origin = []
  let angles = []
  for i, (key, c) in input {
    let parts = c.pieces(marks[i])
    for j, p in parts {
      guard edges.length() < 4096 else { fail("Too many sketch intersections") }
      let label = key + "s" + j.to_string() + "n" + parts.length().to_string()
      for curve in [p, p.reverse()] {
        let n = vertex(curve.at(0))
        guard !fans[n].any(k => edges[k].curve.same(curve)) else {
          fail("Overlapping sketch curves")
        }
        origin.push(n)
        fans[n].push(edges.length())
        edges.push({ curve, sources: [label], })
        angles.push(curve.departure())
      }
    }
  }
  // Sort the rays at a junction. Equal directions split by signed
  // curvature. Group almost-equal directions across the angular seam.
  for fan in fans {
    if fan.length() < 2 {
      continue
    }
    let base = angles[fan[0]].0
    fn angle(i : Int32) -> Double {
      let a = angles[i].0 - base
      if a < -1.0e-8 {
        a + 2 * @math.PI
      } else if a > 2 * @math.PI - 1.0e-8 {
        a - 2 * @math.PI
      } else {
        a
      }
    }
    fan.sort_by((i, j) => {
      if (angle(i) - angle(j)).abs() < 1.0e-8 {
        angles[i].1.compare(angles[j].1)
      } else {
        angle(i).compare(angle(j))
      }
    })
  }
  // The clockwise predecessor of the returning edge keeps the face
  // on the left. A bridge visits the same face on both sides.
  fn trace_faces(skip : Array[Bool]) -> (Array[Int32], Array[Array[Int32]]) {
    let orbit = Array::make(edges.length(), -1)
    let walks = []
    for start in 0..<edges.length() {
      if skip[start] {
        continue
      }
      if orbit[start] >= 0 {
        continue
      }
      let walk = []
      let mut i = start
      while orbit[i] < 0 {
        orbit[i] = start
        walk.push(i)
        let twin = i ^ 1
        let fan = fans[origin[twin]]
        let at = fan.search_by(x => x == twin).unwrap()
        i = fan[(at + fan.length() - 1) % fan.length()]
      }
      walks.push(walk)
    }
    (orbit, walks)
  }
  // An open connection between nested contours can put two disjoint
  // cycles in one walk. Remove all bridges and walk the reduced fans.
  let (orbit, initial) = trace_faces(Array::make(edges.length(), false))
  let skip = orbit.mapi((i, k) => k == orbit[i ^ 1])
  let walks = if skip.contains(true) {
    for i, fan in fans {
      fans[i] = fan.filter(j => !skip[j])
    }
    trace_faces(skip).1
  } else {
    initial
  }
  let outer : Array[Array[Side]] = []
  let negative = []
  for walk in walks {
    let wire = walk.map(i => edges[i])
    if wire.is_empty() {
      continue
    }
    let area = winding(wire)
    guard area.abs() > EPS * EPS else { fail("Collapsed sketch region") }
    if area > 0 {
      outer.push(wire)
    } else {
      negative.push(wire)
    }
  }
  let loops = outer.map(w => [w])
  for hole in negative {
    let probe = hole[0].curve.at(0.5)
    let mut best = -1
    for i, w in outer {
      if w.any(s => s.curve.parameter(probe) is Some(_)) {
        continue
      }
      if inside(w, probe) && (best < 0 || winding(w) < winding(outer[best])) {
        best = i
      }
    }
    if best >= 0 {
      loops[best].push(hole)
    }
  }
  let result = loops.map(cell_of)
  result.sort_by((a, b) => a.key.compare(b.key))
  result
}

///|
/// Dissolve shared partitions of selected cells. Stale or repeated
/// selections are errors. Examples are in `sketch_cells`.
pub fn material(
  cells : Array[Cell],
  selected : Array[String],
) -> Array[Cell] raise {
  guard !selected.is_empty() else { fail("Select material in the sketch") }
  let seen = Map([])
  let sides = Map([])
  for key in selected {
    guard !seen.contains(key) && cells.search_by(c => c.key == key) is Some(i) else {
      fail("Region changed. Select material again")
    }
    seen[key] = true
    for edge in cells[i].sides() {
      let id = edge.sources[0]
      if sides.contains(id) {
        sides.remove(id)
      } else {
        sides[id] = edge
      }
    }
  }
  let ids = sides.keys().to_array()
  ids.sort()
  let result = regions(ids.map(id => sides[id])).map(cell_of)
  guard !result.is_empty() else { fail("Select material in the sketch") }
  result
}
