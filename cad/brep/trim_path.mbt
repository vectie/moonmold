///|
/// A named, directed UV segment with the corner sequence at pick time.
/// No support surface, sampled 3D polyline or world placement is saved.
#derive(Eq, FromJson, ToJson)
pub struct TrimPath {
  name : String
  outer : Bool
  corners : Array[Vec]
  edge : Int32
  curve : @nurbs.Curve
}

///|
/// Physical edge indices are in the current loop. The join uses the
/// equivalent interval on the returned sheet, including after a merge.
pub struct TrimRoute {
  sheet : Sheet
  edge : Int32
  physical : Array[Int32]
  repartitioned : Bool
}

///|
/// Record a selected named boundary in its oriented support chart.
///
/// ```mbt check
/// test {
///   let pick : (@brep.TrimSource, String, Int32) -> @brep.TrimPath raise = @brep.TrimSource::track
///   ignore(pick)
/// }
/// ```
pub fn TrimSource::track(
  src : TrimSource,
  name : String,
  edge : Int32,
) -> TrimPath raise {
  guard !name.is_empty() &&
    src.loops.filter(w => w.name == name) is [w] &&
    w.edges.get(edge) is Some(curve) else {
    fail("Choose a named trim segment")
  }
  {
    name,
    outer: w.outer,
    corners: w.edges.map(c => c.poles[0].point),
    edge,
    curve,
  }
}

///|
// Use a tight UV tolerance, independent of the size of the part.
fn trim_coincident(a : Vec, b : Vec) -> Bool {
  a.sub(b).length() <= 1.0e-11
}

///|
// A vertex belongs to the outgoing edge. Check for a unique interior
// station when two old edges have become one.
fn trim_position(
  edges : Array[@nurbs.Curve],
  p : Vec,
) -> (Int32, Double)? raise {
  let starts = []
  for i, c in edges {
    if trim_coincident(c.poles[0].point, p) {
      starts.push(i)
    }
  }
  if starts is [i] {
    return Some((i, 0.0))
  }
  guard starts.is_empty() else { fail("Ambiguous trim vertex") }
  let mut hit = None
  for i, c in edges {
    let t = recovery_station(c, p)
    if t > 0 && t < 1 && trim_coincident(c.at(t).point, p) {
      guard hit is None else { fail("Ambiguous trim station") }
      hit = Some((i, t))
    }
  }
  hit
}

///|
// Verify each rational piece at the corresponding parameter interval
// of the picked curve. An end point match alone cannot certify a bow.
// Scaling UV before the existing pole comparison gives 1e-11 in UV.
fn trim_cover(path : @nurbs.Curve, pieces : Array[@nurbs.Curve]) -> Bool raise {
  fn scaled(c : @nurbs.Curve) -> @nurbs.Curve raise {
    @nurbs.curve(
      c.basis,
      c.poles.map(p => { ..p, point: p.point.scale(10000), }),
    )
  }
  let mut t = 0.0
  for i, c in pieces {
    let p = c.poles[c.poles.length() - 1].point
    let next = if i + 1 == pieces.length() {
      1.0
    } else {
      recovery_station(path, p)
    }
    guard next > t &&
      trim_coincident(path.at(next).point, p) &&
      trim_coincident(path.at(t).point, c.poles[0].point) else {
      return false
    }
    let a = scaled(subcurve_uv(path, t, next))
    let b = scaled(c)
    guard (straight_portion(a) && straight_portion(b)) || equivalent_path(a, b) else {
      return false
    }
    t = next
  }
  t == 1
}

///|
// Prefer an exact translation or change of X and Y scales. Otherwise
// require at least two surviving corners and a consistent cyclic shift.
fn TrimPath::alignment(path : TrimPath, now : Array[Vec]) -> Int32 raise {
  let old = path.corners
  let n = old.length()
  guard n == now.length() else { fail("Changed trim partition") }
  fn normalize(ps : Array[Vec]) -> Array[Vec] {
    let mut x = ps[0].x
    let mut y = ps[0].y
    let mut r = x
    let mut t = y
    for p in ps {
      x = x.min(p.x)
      y = y.min(p.y)
      r = r.max(p.x)
      t = t.max(p.y)
    }
    ps.map(p => {
      v((p.x - x) / (r - x).max(1.0e-12), (p.y - y) / (t - y).max(1.0e-12), 0)
    })
  }
  let a = normalize(old)
  let b = normalize(now)
  let shifts = []
  for d in 0..<n {
    let mut matches = true
    for i, p in a {
      if !trim_coincident(p, b[(i + d) % n]) {
        matches = false
        break
      }
    }
    if matches {
      shifts.push(d)
    }
  }
  if shifts is [d] {
    return (path.edge + d) % n
  }
  let mut offset = None
  let mut anchors = 0
  for i, p in old {
    for j, q in now {
      if trim_coincident(p, q) {
        let shift = (j + n - i) % n
        guard offset is None || offset == Some(shift) else {
          fail("Conflicting trim corners")
        }
        offset = Some(shift)
        anchors += 1
      }
    }
  }
  guard anchors >= 2 && offset is Some(d) else {
    fail("No unique cyclic trim correspondence")
  }
  (path.edge + d) % n
}

///|
// Keep the support and all other live boundaries. Only the verified
// interval changes parameterization. Rotate it to position zero.
fn TrimSource::interval(
  src : TrimSource,
  w : SheetLoop,
  path : @nurbs.Curve,
  start : (Int32, Double),
  finish : (Int32, Double),
) -> TrimRoute? raise {
  let (i, a) = start
  let (j, b) = finish
  let n = w.edges.length()
  let span = if j > i || (j == i && b > a) { j - i } else { j + n - i }
  let count = span + (if b > 0 { 1 } else { 0 })
  let ids = Array::makei(count, k => (i + k) % n)
  let pieces = []
  for k, index in ids {
    let u = if k == 0 { a } else { 0.0 }
    let t = if k == span { b } else { 1.0 }
    pieces.push(subcurve_uv(w.edges[index], u, t))
  }
  guard trim_cover(path, pieces) else { return None }
  if count == 1 && a == 0 && b == 0 && w.edges[i] == path {
    return Some({
      sheet: src.sheet,
      edge: i,
      physical: ids,
      repartitioned: false,
    })
  }
  let rest = [path]
  if b > 0 {
    rest.push(subcurve_uv(w.edges[j], b, 1))
  }
  for k in count..<n {
    rest.push(w.edges[(i + k) % n])
  }
  if a > 0 {
    rest.push(subcurve_uv(w.edges[i], 0, a))
  }
  guard src.sheet is Bound(base, loops) else { fail("Named boundary missing") }
  let updated = loops.map(loop_ => {
    if loop_.name == w.name {
      { ..w, edges: rest, }
    } else {
      loop_
    }
  })
  let sheet = Sheet::Bound(base, updated)
  sheet.check_trims()
  Some({ sheet, edge: 0, physical: ids, repartitioned: true, })
}

///|
/// Recover a directed interval on the current sheet. A partial interval
/// or a chain retains the original parameter speed after a full match.
///
/// ```mbt check
/// test {
///   let follow : (@brep.TrimSource, @brep.TrimPath) -> @brep.TrimRoute raise = @brep.TrimSource::follow
///   ignore(follow)
/// }
/// ```
pub fn TrimSource::follow(src : TrimSource, path : TrimPath) -> TrimRoute raise {
  path.curve.validate()
  let n = path.corners.length()
  guard !path.name.is_empty() &&
    n >= 2 &&
    path.edge >= 0 &&
    path.edge < n &&
    src.loops.filter(w => w.name == path.name && w.outer == path.outer) is [w] else {
    fail("Missing trim path")
  }
  let p = path.corners[path.edge]
  let q = path.corners[(path.edge + 1) % n]
  guard trim_coincident(path.curve.at(0).point, p) &&
    trim_coincident(path.curve.at(1).point, q) &&
    !trim_coincident(p, q) else {
    fail("Inconsistent trim path")
  }
  let edges = w.edges
  if trim_position(edges, p) is Some(start) &&
    trim_position(edges, q) is Some(finish) {
    if start.1 == 0 && edges[start.0] == path.curve {
      return {
        sheet: src.sheet,
        edge: start.0,
        physical: [start.0],
        repartitioned: false,
      }
    }
    // If a side simply grew, follow its new endpoints. Interior
    // stations only define a subinterval after a change of partition.
    if (edges.length() != n || (start.1 == 0 && finish.1 == 0)) &&
      src.interval(w, path.curve, start, finish) is Some(found) {
      return found
    }
  }
  if path.interpolated(edges) is Some(ids) {
    let i = ids[path.edge]
    let j = ids[(path.edge + 1) % n]
    let count = (j + edges.length() - i) % edges.length()
    if count == 1 {
      return { sheet: src.sheet, edge: i, physical: [i], repartitioned: false, }
    }
    guard count > 1 else { fail("Ambiguous smooth interval") }
    let rows = Array::makei(count, k => {
      (
        (k + 1).to_double() / count.to_double(),
        edges[(i + k) % edges.length()].poles,
      )
    })
    let curve = trim_rows_curve(3, rows)
    guard src.interval(w, curve, (i, 0), (j, 0)) is Some(found) else {
      fail("Re-select the smooth interval")
    }
    return found
  }
  let indices = []
  for i, c in edges {
    if edges.length() > n {
      let prev = edges[(i + edges.length() - 1) % edges.length()]
      if straight_portion(prev) && straight_portion(c) {
        let a = c.poles[0].point.sub(prev.poles[0].point).unit()
        let b = c.poles[c.poles.length() - 1].point.sub(c.poles[0].point).unit()
        if trim_coincident(a, b) {
          continue
        }
      } else if !path.corners.any(p => trim_coincident(p, c.poles[0].point)) &&
        merge_trim_split(prev, c) is Some(_) {
        continue
      }
    }
    indices.push(i)
  }
  let k = path.alignment(indices.map(i => edges[i].poles[0].point))
  let i = indices[k]
  let j = indices[(k + 1) % n]
  if (i + 1) % edges.length() == j {
    return { sheet: src.sheet, edge: i, physical: [i], repartitioned: false, }
  }
  let curve = if straight_portion(edges[i]) {
    guard straight_portion(path.curve) else {
      fail("Re-select the changed curved trim")
    }
    @nurbs.curve(
      @nurbs.bezier(1),
      [i, j].map(idx => { point: edges[idx].poles[0].point, weight: 1, }),
    )
  } else {
    let mut whole = edges[i]
    for t in 1..<((j + edges.length() - i) % edges.length()) {
      guard merge_trim_split(whole, edges[(i + t) % edges.length()])
        is Some(next) else {
        fail("Re-select the changed curved trim")
      }
      whole = next
    }
    whole
  }
  guard src.interval(w, curve, (i, 0), (j, 0)) is Some(route) else {
    fail("Re-select the changed trim chain")
  }
  route
}
