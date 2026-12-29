///|
/// A contour is a closed sequence of directed rational edges. The
/// first edge supplies the seam. Guides follow corresponding vertices.
/// Centreline sections are in local XY. Twist is in degrees and the
/// requested fitting tolerance is measured in millimetres. GuidedSpine
/// interpolates the local XY guides before carrying the walls along
/// the spatial path. All sections and guides use its parameter.
#derive(Eq, Hash, ToJson, FromJson)
pub(all) enum Construction {
  SheetSkin(Sheet, Double, Double)
  Sewn(Array[(String, Sheet, Bool)])
  NormalSkin(@nurbs.Surface, Double, Double)
  Through(Array[Double], Array[Array[@nurbs.Curve]], Array[@nurbs.Curve])
  GuidedSpine(
    Array[Double],
    Array[Array[@nurbs.Curve]],
    Array[@nurbs.Curve],
    @nurbs.Curve,
    Vec,
    Double,
    Double,
  )
  Spine(
    Array[Double],
    Array[Array[@nurbs.Curve]],
    @nurbs.Curve,
    Vec,
    Double,
    Double,
  )
  NetworkPad(
    Array[Double],
    Array[@nurbs.Curve],
    Array[Double],
    Array[@nurbs.Curve],
  )
}

///|
/// Preserve every authored corner when preparing guide crossings for
/// Through. Split at the union of normalized edge indices so profiles
/// with different edge counts use the same seams without resampling.
pub fn correspond(
  profiles : Array[Array[@nurbs.Curve]],
) -> Array[Array[@nurbs.Curve]] raise {
  guard profiles.length() >= 2 else { fail("Provide at least two profiles") }
  let stops = []
  for row in profiles {
    guard row.length() >= 2 else { fail("Split a closed profile at its seam") }
    for c in row {
      c.validate()
    }
    for i, c in row {
      guard near(
        c.poles[c.poles.length() - 1].point,
        row[(i + 1) % row.length()].poles[0].point,
      ) else {
        fail("Open loft profile")
      }
      let t = i.to_double() / row.length().to_double()
      if !stops.contains(t) {
        stops.push(t)
      }
    }
  }
  stops.sort()
  profiles.map(row => {
    let parts = []
    for i, c in row {
      let mut rest = c
      let mut start = 0.0
      for t in stops {
        let u = t * row.length().to_double() - i.to_double()
        if u > 1.0e-12 && u < 1 - 1.0e-12 {
          let (a, b) = rest.split((u - start) / (1 - start))
          parts.push(a)
          rest = b
          start = u
        }
      }
      parts.push(rest)
    }
    parts
  })
}

///|
fn profile_walls(
  ts : Array[Double],
  rows : Array[Array[@nurbs.Curve]],
  rails : Array[@nurbs.Curve],
) -> Array[@nurbs.Surface] raise {
  let n = rows[0].length()
  guard rails.is_empty() || rails.length() == n else {
    fail("Supply one guide per corresponding seam")
  }
  Array::makei(n, j => {
    let curves = rows.map(row => row[j])
    if rails.is_empty() {
      @nurbs.loft(ts, curves)
    } else {
      @nurbs.network(ts, curves, [0, 1], [rails[j], rails[(j + 1) % n]])
    }
  })
}

///|
/// Return the fitted side surfaces in section seam order. U follows
/// the path and V runs around one edge of the profile. The result
/// precedes closure and any downstream operations.
///
/// ```mbt check
/// test {
///   let walls : (@brep.Construction) -> Array[@nurbs.Surface] raise = @brep.Construction::section_walls
///   ignore(walls)
/// }
/// ```
pub fn Construction::section_walls(
  input : Construction,
) -> Array[@nurbs.Surface] raise {
  match input {
    Through(ts, profiles, rails) =>
      profile_walls(ts, correspond(profiles), rails)
    Spine(ts, profiles, path, x, twist, tolerance)
    | GuidedSpine(ts, profiles, _, path, x, twist, tolerance) => {
      let rails = match input {
        GuidedSpine(_, _, guides, _, _, _, _) => guides
        _ => []
      }
      let locals = profile_walls(ts, correspond(profiles), rails)
      transport(locals, path, x, twist, tolerance)
    }
    _ => fail("Expected a loft or sweep")
  }
}

///|
/// Add a section at a normalized parameter of a loft or sweep. Use the
/// actual wall isocurves, including the effect of any guide between
/// stations. On a sweep insert into the local XY net before transport.
/// Preserve existing contours and their seam correspondence.
///
/// ```mbt check
/// test {
///   let add : (@brep.Construction, Double) -> @brep.Construction raise = @brep.Construction::insert_section
///   ignore(add)
/// }
/// ```
pub fn Construction::insert_section(
  loft : Construction,
  station : Double,
) -> Construction raise {
  let (ts, profiles, rails) = match loft {
    Through(ts, profiles, rails)
    | GuidedSpine(ts, profiles, rails, _, _, _, _) => (ts, profiles, rails)
    Spine(ts, profiles, _, _, _, _) => (ts, profiles, [])
    _ => fail("Expected a loft or sweep")
  }
  guard station > 0 && station < 1 && !ts.contains(station) else {
    fail("Choose a new station strictly between 0 and 1")
  }
  let rows = correspond(profiles)
  let walls = profile_walls(ts, rows, rails)
  let next = ts.copy()
  let k = ts.filter(t => t < station).length()
  next.insert(k, station)
  rows.insert(k, walls.map(s => s.iso(station)))
  match loft {
    Spine(_, _, p, x, a, tol) => Spine(next, rows, p, x, a, tol)
    GuidedSpine(_, _, _, p, x, a, tol) =>
      GuidedSpine(next, rows, rails, p, x, a, tol)
    _ => Through(next, rows, rails)
  }
}

///|
fn loft_cap(key : String, wire : Array[Curve], reverse : Bool) -> Patch raise {
  let o = wire[0].at(0)
  let mut n = v(0, 0, 0)
  for c in wire {
    let mut a = c.at(0).sub(o)
    for k in 1..<=8 {
      let b = c.at(k.to_double() / 8).sub(o)
      n = n.add(a.cross(b))
      a = b
    }
  }
  guard n.length() > EPS * EPS else { fail("Collapsed loft cap") }
  let z = n.unit()
  for c in wire {
    guard c.extrema(z).all(t => c.at(t).sub(o).dot(z).abs() <= EPS) else {
      fail("Nonplanar end section")
    }
  }
  let loop_ = if reverse { wire.rev().map(c => c.reverse()) } else { wire }
  { surface: Plane(o, z), positive: !reverse, sources: [key], loops: [loop_], }
}

///|
fn close_loft(
  id : String,
  walls : Array[@nurbs.Surface],
  swept~ : Bool = false,
) -> Part raise {
  let first = []
  let last = []
  let patches = []
  for j, s in walls {
    let w = spline_wire(s)
    first.push(w[3].reverse())
    last.push(w[1])
    patches.push(skin(s, w, false, [id + "/wall/" + j.to_string()]))
  }
  let start = loft_cap(id + "/start", first, true)
  let end = loft_cap(id + "/end", last, false)
  for s in walls {
    for t in [0.0, 0.25, 0.5, 0.75, 1] {
      guard s.at(0, t).du.dot(start.outward(first[0].at(0))) < -EPS &&
        s.at(1, t).du.dot(end.outward(last[0].at(0))) > EPS else {
        fail("Orient each profile counterclockwise along the path")
      }
    }
  }
  check_walls(walls, swept, start, end)
  patches.append([start, end])
  let body = stitch(patches)
  ignore(body.properties())
  { form: Boundary(body), }
}

///|
/// Construct named tensor walls and caps without a polygonal intermediate.
///
/// ```mbt check
/// test {
///   let build : (String, @brep.Construction) -> @brep.Part raise = @brep.construct
///   ignore(build)
/// }
/// ```
pub fn construct(id : String, input : Construction) -> Part raise {
  match input {
    SheetSkin(recipe, d, tolerance) => {
      let (s, loops) = recipe.sheet_input()
      normal_skin(id, s, d, tolerance, loops~)
    }
    Sewn(faces) => sew_sheets(id, faces)
    NormalSkin(s, distance, tol) => normal_skin(id, s, distance, tol)
    NetworkPad(us, sections, vs, guides) =>
      spline_pad(id, @nurbs.network(us, sections, vs, guides))
    Through(_, _, _) => close_loft(id, input.section_walls())
    Spine(_, _, _, _, _, _) | GuidedSpine(_, _, _, _, _, _, _) =>
      close_loft(id, input.section_walls(), swept=true)
  }
}
