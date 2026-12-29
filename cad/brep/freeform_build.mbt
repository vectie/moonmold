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
  reuse~ : Bool = true,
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
      @nurbs.section_network(
        ts,
        curves,
        [0, 1],
        [rails[j], rails[(j + 1) % n]],
        reuse~,
      )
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
  input.section_rings([])[0]
}

///|
/// Position on the full construction from 0 to 1, regardless of opening.
#derive(Eq, Hash, ToJson, FromJson)
pub(all) struct PassageStop {
  from_start : Bool
  station : Double
}

///|
/// Fit the seams of each contour together. Every contour follows the
/// same path and orientation, with its own guides and longitudinal knots.
pub fn Construction::section_rings(
  input : Construction,
  holes : Array[Construction],
  shared~ : Bool = false,
  stops~ : Array[PassageStop?] = [],
) -> Array[Array[@nurbs.Surface]] raise {
  guard stops.is_empty() || stops.length() == holes.length() else {
    fail("Match each passage to its termination")
  }
  for stop in stops {
    if stop is Some(x) {
      guard !shared && x.station > 0 && x.station < 1 else {
        fail("Choose a floor station between 0 and 1 on an independent passage")
      }
    }
  }
  let (outer_ts, _, _) = input.profile_input()
  let profiles = [input]
  for hole in holes {
    guard hole is Through(ts, _, _) && (!shared || ts == outer_ts) else {
      fail("Use one shared path for every passage")
    }
    profiles.push(hole)
  }
  let rings = profiles.map(profile => {
    let (ts, rows, guides) = profile.profile_input()
    profile_walls(
      ts,
      correspond(rows),
      guides,
      reuse=!shared && !holes.is_empty(),
    )
  })
  match input {
    Spine(_, _, path, x, twist, tolerance)
    | GuidedSpine(_, _, _, path, x, twist, tolerance) =>
      if shared && !holes.is_empty() {
        // Existing shared-grid scenes must reproduce their original fit.
        let walls = []
        for ring in rings {
          walls.append(ring)
        }
        let all = transport([walls], path, x, twist, tolerance)[0]
        let mut offset = 0
        rings.map(ring => {
          let start = offset
          offset += ring.length()
          all[start:offset].to_owned()
        })
      } else {
        transport(rings, path, x, twist, tolerance, stops~)
      }
    _ => rings
  }
}

///|
fn Construction::profile_input(
  input : Construction,
) -> (Array[Double], Array[Array[@nurbs.Curve]], Array[@nurbs.Curve]) raise {
  match input {
    Through(t, rows, guides) | GuidedSpine(t, rows, guides, _, _, _, _) =>
      (t, rows, guides)
    Spine(t, rows, _, _, _, _) => (t, rows, [])
    _ => fail("Expected a loft or sweep")
  }
}

///|
/// Reference parameters must form one increasing set disjoint from
/// the original drivers. Check them without constructing any surfaces.
pub fn Construction::check_samples(
  input : Construction,
  samples : Array[Double],
) -> Unit raise {
  let (ts, _, _) = input.profile_input()
  guard !samples.is_empty() else { fail("Select a reference section") }
  let mut i = 0
  let mut last = 0.0
  for t in samples {
    while i < ts.length() && ts[i] < t {
      i += 1
    }
    guard t > last && t < 1 && ts.get(i) != Some(t) else {
      fail("Choose a new station strictly between 0 and 1")
    }
    last = t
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
  loft.sample_sections([station])
}

///|
/// Evaluate all new editable rows on the same original local walls.
/// Keep the input as geometry authority until a row is edited. The
/// returned construction materializes the rows as interpolation inputs.
pub fn Construction::sample_sections(
  loft : Construction,
  samples : Array[Double],
) -> Construction raise {
  loft.check_samples(samples)
  let (ts, profiles, rails) = loft.profile_input()
  let original = correspond(profiles)
  let walls = profile_walls(ts, original, rails)
  let next = []
  let rows = []
  let mut i = 0
  for station in samples {
    while i < ts.length() && ts[i] < station {
      next.push(ts[i])
      rows.push(original[i])
      i += 1
    }
    next.push(station)
    rows.push(walls.map(s => s.iso(station)))
  }
  for k in i..<ts.length() {
    next.push(ts[k])
    rows.push(original[k])
  }
  match loft {
    Spine(_, _, p, x, a, tol) => Spine(next, rows, p, x, a, tol)
    GuidedSpine(_, _, _, p, x, a, tol) =>
      GuidedSpine(next, rows, rails, p, x, a, tol)
    _ => Through(next, rows, rails)
  }
}

///|
fn loft_cap(
  key : String,
  wire : Array[Curve],
  reverse : Bool,
  floor~ : Bool = false,
) -> Patch raise {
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
      fail(
        if floor {
          "Nonplanar passage floor"
        } else {
          "Nonplanar end section"
        },
      )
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
  holes~ : Array[(String, Array[@nurbs.Surface])] = [],
  stops~ : Array[PassageStop?] = [],
) -> Part raise {
  let first = []
  let last = []
  let patches = []
  let all = []
  let rings = []
  fn add(
    key : String,
    sides : Array[@nurbs.Surface],
    inner : Bool,
  ) -> Unit raise {
    let a = []
    let b = []
    for j, s in sides {
      let w = spline_wire(s)
      a.push(w[3].reverse())
      b.push(w[1])
      patches.push(skin(s, w, inner, [key + "/wall/" + j.to_string()]))
    }
    first.push(a)
    last.push(b)
    rings.push((all.length(), all.length() + sides.length()))
    all.append(sides)
  }
  add(id, walls, false)
  for (key, sides) in holes {
    add(id + "/passage/" + key, sides, true)
  }
  let caps = []
  fn opens(i : Int32, at_start : Bool) -> Bool {
    if i == 0 || stops.is_empty() {
      return true
    }
    match stops[i - 1] {
      None => true
      Some(stop) => stop.from_start == at_start
    }
  }
  fn cap(
    key : String,
    wires : Array[Array[Curve]],
    reverse : Bool,
  ) -> Patch raise {
    let face = loft_cap(key, wires[0], reverse)
    let d = face.domain()
    let attached = [rings[0]]
    for i in 1..<wires.length() {
      if !opens(i, reverse) {
        continue
      }
      attached.push(rings[i])
      let wire = wires[i]
      let inner = loft_cap(key, wire, reverse)
      let p = wire[0].at(0)
      guard face.outward(p).dot(inner.outward(p)) > 0 &&
        wire.all(c => {
          c
          .extrema(d.basis.z)
          .all(t => d.basis.inverse().point(c.at(t)).z.abs() <= EPS)
        }) &&
        d.encloses(wires[0], p) else {
        fail(
          "Keep passage " +
          holes[i - 1].0 +
          " inside the section, coplanar and counterclockwise",
        )
      }
      for j in 1..<i {
        if !opens(j, reverse) {
          continue
        }
        guard !d.encloses(wires[j], p) && !d.encloses(wire, wires[j][0].at(0)) else {
          fail("Keep passage contours separate")
        }
      }
      face.loops.push(
        if reverse {
          wire
        } else {
          wire.rev().map(c => c.reverse())
        },
      )
    }
    caps.push(end_plane(all, face, reverse, attached))
    face
  }
  patches.push(cap(id + "/start", first, true))
  patches.push(cap(id + "/end", last, false))
  for i, entry in stops {
    if entry is Some(stop) {
      let wire = if stop.from_start { last[i + 1] } else { first[i + 1] }
      let floor = loft_cap(
        id + "/passage/" + holes[i].0 + "/floor",
        wire,
        stop.from_start,
        floor=true,
      )
      caps.push(
        end_plane(all, floor, !stop.from_start, [rings[i + 1]], floor=true),
      )
      patches.push(floor)
    }
  }
  check_walls(all, swept && holes.is_empty(), caps, rings)
  let body = stitch(patches)
  ignore(body.properties())
  { form: Boundary(body), }
}

///|
/// Close one material region with named through or blind passages.
pub fn passages(
  id : String,
  outer : Construction,
  holes : Array[(String, Construction)],
  shared~ : Bool = false,
  stops~ : Array[PassageStop?] = [],
) -> Part raise {
  guard !holes.is_empty() else { fail("Supply an inner profile") }
  let names = Map([])
  for (key, _) in holes {
    guard !key.is_empty() && !key.contains("/") && !names.contains(key) else {
      fail("Give each passage a distinct name")
    }
    names[key] = true
  }
  let rings = outer.section_rings(holes.map(h => h.1), shared~, stops~)
  close_loft(
    id,
    rings[0],
    swept=!(outer is Through(_, _, _)),
    stops~,
    holes=holes.mapi((i, h) => {
      let walls = rings[i + 1]
      if !stops.is_empty() && stops[i] is Some(stop) {
        (
          h.0,
          walls.map(s => {
            let (a, b) = s.split(stop.station)
            if stop.from_start {
              a
            } else {
              b
            }
          }),
        )
      } else {
        (h.0, walls)
      }
    }),
  )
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
