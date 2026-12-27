///|
fn extruded(id : String, sides : Array[Side], height : Double) -> Part raise {
  guard height > EPS && height <= 2000000 && !id.is_empty() else {
    fail("Invalid extrusion")
  }
  {
    form: Layers({
      frame: @solid.identity(),
      levels: [
        {
          height: 0,
          above: sides,
          caps: [{ top: false, sides, sources: [id + "/bottom"], }],
        },
        {
          height,
          above: [],
          caps: [{ top: true, sides, sources: [id + "/top"], }],
        },
      ],
    }),
  }
}

///|
fn profile_sides(
  id : String,
  profile : Array[(String, Curve)],
) -> Array[Side] raise {
  guard profile.length() >= 2 && profile.length() <= 512 else {
    fail("Invalid profile size")
  }
  if profile.any(entry => entry.1 is (Trace(_) | Rational(_, _, _))) {
    fail("Intersection traces cannot be authored")
  }
  let sides : Array[Side] = []
  let used : Map[String, Bool] = Map([])
  for i, entry in profile {
    let (key, c) = entry
    guard !key.is_empty() &&
      !used.contains(key) &&
      !near(c.at(0), c.at(1)) &&
      near(c.at(1), profile[(i + 1) % profile.length()].1.at(0)) &&
      [0.0, 0.25, 0.5, 0.75, 1.0].all(t => c.at(t).z.abs() < EPS) else {
      fail("Invalid profile edge " + key)
    }
    if c is Arc(_, x, y, s) {
      guard s > 0 &&
        s < 2 * @math.PI &&
        (x.length() - y.length()).abs() <= EPS &&
        x.unit().dot(y.unit()).abs() < EPS else {
        fail("Invalid circular trim")
      }
    }
    used[key] = true
    for j, other in sides {
      let mut crossed = false
      crossings(c, other.curve, p => {
        if !(j + 1 == i && near(p, c.at(0))) &&
          !(j == 0 && i + 1 == profile.length() && near(p, c.at(1))) {
          crossed = true
        }
      })
      guard !crossed else { fail("Profile self-intersection at " + key) }
    }
    sides.push({ curve: c, sources: [id + "/side/" + key], })
  }
  let area = winding(sides)
  guard area.abs() > EPS * EPS else { fail("Profile has no area") }
  if area > 0 {
    sides
  } else {
    sides.rev().map(e => e.reverse())
  }
}

///|
/// Extrude a closed analytic profile. Curve ids belong to the sketch,
/// so a vertex insertion does not renumber unrelated walls.
pub fn prism(
  id : String,
  profile : Array[(String, Curve)],
  height : Double,
) -> Part raise {
  extruded(id, profile_sides(id, profile), height)
}

///|
pub fn block(id : String, w : Double, d : Double, h : Double) -> Part raise {
  guard w > EPS && d > EPS else { fail("Invalid block") }
  let pts = [v(0, 0, 0), v(w, 0, 0), v(w, d, 0), v(0, d, 0)]
  extruded(
    id,
    ["front", "right", "back", "left"].mapi((i, key) => {
      curve: Line(pts[i], pts[(i + 1) % 4]),
      sources: [id + "/" + key],
    }),
    h,
  )
}

///|
pub fn rounded(
  id : String,
  w : Double,
  d : Double,
  h : Double,
  r : Double,
) -> Part raise {
  guard 2.0 * r < w && 2.0 * r < d && r > EPS else {
    fail("Invalid corner radius")
  }
  let points = [v(r, r, 0), v(w - r, r, 0), v(w - r, d - r, 0), v(r, d - r, 0)]
  let offsets = [v(0, -r, 0), v(r, 0, 0), v(0, r, 0), v(-r, 0, 0)]
  let sides = []
  for i, name in ["front", "right", "back", "left"] {
    let j = (i + 1) % 4
    let off = offsets[i]
    sides.push(Side::{
      curve: Line(points[i].add(off), points[j].add(off)),
      sources: [id + "/" + name],
    })
    sides.push({
      curve: Arc(points[j], off, offsets[j], @math.PI / 2),
      sources: [id + "/" + name + "-round"],
    })
  }
  extruded(id, sides, h)
}

///|
fn circle(id : String, r : Double, z : Double) -> Array[Side] {
  [r, -r].mapi((i, a) => {
    curve: Arc(v(0, 0, z), v(a, 0, 0), v(0, a, 0), @math.PI),
    sources: [id + "/barrel/" + i.to_string()],
  })
}

///|
pub fn frustum(id : String, a : Double, b : Double, h : Double) -> Part raise {
  guard a > EPS && b > EPS && h > EPS else { fail("Invalid radii or height") }
  let bottom = circle(id, a, 0)
  if a == b {
    return extruded(id, bottom, h)
  }
  let top = circle(id, b, h)
  let patches = plane_patches(bottom, @solid.identity(), false, [id + "/bottom"])
  patches.append(
    plane_patches(circle(id, b, 0), @solid.translation(v(0, 0, h)), true, [
      id + "/top",
    ]),
  )
  for i, s in bottom {
    let x = s.curve
    let y = top[i].curve
    let frame = if b > a {
      @solid.identity()
    } else {
      axis(v(0, 0, h), v(1, 0, 0), v(0, 0, -1))
    }
    patches.push({
      sources: s.sources,
      surface: Cone(frame, a.min(b), (b - a).abs() / h),
      positive: true,
      loops: [[x, Line(x.at(1), y.at(1)), y.reverse(), Line(y.at(0), x.at(0))]],
    })
  }
  { form: Boundary(stitch(patches)), }
}
