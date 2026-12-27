///|
// A station is an authored polygon or the image of one under rail
// transport. Caps keep the entire wire, including reflex corners.
fn station_face(source : String, points : Array[Vec], normal : Vec) -> Patch {
  let wire = points.mapi((i, p) => {
    Curve::Line(p, points[(i + 1) % points.length()])
  })
  {
    sources: [source],
    surface: Plane(points[0], normal),
    loops: [wire],
    positive: true,
  }
}

///|
fn station_body(
  id : String,
  rings : Array[Array[Vec]],
  start : Vec,
  end : Vec,
) -> Part raise {
  let patches = [
    station_face(id + "/bottom", rings[0].rev(), start.scale(-1)),
    station_face(id + "/top", rings[rings.length() - 1], end),
  ]
  for k in 1..<rings.length() {
    let prefix = if rings.length() == 2 {
      id
    } else {
      id + "/span/" + (k - 1).to_string()
    }
    @solid.section_sides(rings[k - 1], rings[k], (i, points) => {
      let n = points[1].sub(points[0]).cross(points[2].sub(points[0]))
      guard n.length() > EPS * EPS else { fail("Collapsed section side") }
      patches.push(
        station_face(prefix + "/side/" + i.to_string(), points, n.unit()),
      )
    })
  }
  { form: Boundary(checked_patches(patches)), }
}

///|
/// Compile planar sections or the declared piecewise linear blend.
/// Polygon correspondence defines the diagonal on a twisted side.
pub fn loft(
  id : String,
  a : Array[Vec],
  b : Array[Vec],
  blend~ : Bool,
) -> Part raise {
  @solid.check_sections(a, b, blend~)
  let z = v(0, 0, 1)
  let base = a[0].z
  let height = b[0].z - base
  if b == a.map(p => v(p.x, p.y, b[0].z)) {
    let points = a.map(p => v(p.x, p.y, 0))
    let sides = points.mapi((i, p) => {
      (i.to_string(), Curve::Line(p, points[(i + 1) % points.length()]))
    })
    return prism(id, sides, height).transform(@solid.translation(z.scale(base)))
  }
  station_body(id, [a, b], z, z)
}

///|
/// Sweep a polygon along a piecewise linear path with mitered joins.
pub fn sweep(
  id : String,
  profile : Array[Vec],
  rail : Array[Vec],
) -> Part raise {
  let (start, rings, end) = @solid.sweep_stations(profile, rail)
  station_body(id, rings, start.z, end.z)
}
