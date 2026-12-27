///|
/// Intersect a monotone graph with a transverse X datum. The curve is
/// evaluated by contracting the net at the isolated parameter, so all
/// weights and v knots survive. Transposition handles the other axis.
pub fn sheet_section(
  s : @nurbs.Surface,
  x : Double,
) -> (Double, @nurbs.Curve) raise {
  graph_grid(s)
  let path = s.transpose().iso(0)
  guard x >= path.at(0).point.x && x <= path.at(1).point.x else {
    fail("Station misses sheet")
  }
  let mut lo = 0.0
  let mut hi = 1.0
  for _ in 0..<60 {
    let t = (lo + hi) / 2
    if path.at(t).point.x < x {
      lo = t
    } else {
      hi = t
    }
  }
  let u = (lo + hi) / 2
  let trace = s.iso(u)
  guard trace.poles.all(p => (p.point.x - x).abs() <= EPS) else {
    fail("Unresolved sheet section")
  }
  (u, trace)
}

///|
fn shared_grid(a : @nurbs.Surface, b : @nurbs.Surface) -> Unit raise {
  graph_grid(a)
  graph_grid(b)
  guard a.u == b.u && a.v == b.v else { fail("Different sheet bases") }
  for i, row in a.net {
    for j, p in row {
      let q = b.net[i][j]
      guard (p.point.x - q.point.x).abs() <= EPS &&
        (p.point.y - q.point.y).abs() <= EPS &&
        (p.weight - q.weight).abs() <= p.weight * 1.0e-12 else {
        fail("Different sheet parameterizations")
      }
    }
  }
}

///|
fn skin(
  net : @nurbs.Surface,
  wire : Array[Curve],
  positive : Bool,
  owners : Array[String],
) -> Patch {
  let loop_ = if positive { wire } else { wire.rev().map(c => c.reverse()) }
  { surface: Spline(net), positive, loops: [loop_], sources: owners, }
}

///|
fn curtain(lower : Curve, upper : Curve, owners : Array[String]) -> Patch raise {
  let p = lower.at(0)
  let q = lower.at(1)
  let normal = q.sub(p).cross(v(0, 0, 1))
  guard normal.length() > EPS else { fail("Collapsed sheet wall") }
  let wire = [lower]
  if !near(q, upper.at(1)) {
    wire.push(Line(q, upper.at(1)))
  }
  wire.push(upper.reverse())
  if !near(p, upper.at(0)) {
    wire.push(Line(upper.at(0), p))
  }
  {
    sources: owners,
    surface: Plane(p, normal.unit()),
    positive: true,
    loops: [wire],
  }
}

///|
/// Sew adjacent, ordered strips of paired sheets along their u seams.
/// The matching positive basis bounds the gap across every knot cell.
pub fn sheet_solid(
  id : String,
  strips : Array[(@nurbs.Surface, @nurbs.Surface)],
) -> Part raise {
  guard !strips.is_empty() else { fail("Missing sheet pair") }
  let faces = []
  let mut seam = None
  for i, pair in strips {
    let (a, b) = pair
    shared_grid(a, b)
    for j, row in a.net {
      for k, p in row {
        guard b.net[j][k].point.z > p.point.z + EPS else {
          fail("Collapsed or crossing sheet pair")
        }
      }
    }
    let low = spline_wire(a)
    let high = spline_wire(b)
    if seam is Some((l, h)) {
      guard low[3].reverse().same(l) && high[3].reverse().same(h) else {
        fail("Open sheet seam")
      }
    }
    seam = Some((low[1], high[1]))
    let key = id + "/strip/" + i.to_string()
    faces.push(skin(a, low, false, [key + "/bottom"]))
    faces.push(skin(b, high, true, [key + "/top"]))
    for k in 0..<4 {
      if (k == 3 && i > 0) || (k == 1 && i + 1 < strips.length()) {
        continue
      }
      faces.push(curtain(low[k], high[k], [key + "/side/" + k.to_string()]))
    }
  }
  { form: Boundary(stitch(faces)), }
}

///|
/// Directional thickness measured parallel to Z in sheet coordinates.
pub fn thicken(
  id : String,
  s : @nurbs.Surface,
  thickness : Double,
) -> Part raise {
  guard thickness > EPS && thickness.is_finite() else {
    fail("Positive thickness required")
  }
  sheet_solid(id, [(s, s.placed(@solid.translation(v(0, 0, thickness))))])
}
