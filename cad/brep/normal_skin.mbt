///|
// A local curvature check cannot detect a second branch of the
// surface approaching an offset point. Probe the original patches
// for a nearer foot, including non-adjacent walls.
fn check_gap(
  sources : Array[@nurbs.Surface],
  offset : @nurbs.Surface,
  d : Double,
  tolerance : Double,
) -> Unit raise {
  let gap = d.abs() - tolerance
  for source in sources {
    let box = spline_limits(source)
    for i in 0..<=6 {
      for j in 0..<=6 {
        let p = offset.at(i.to_double() / 6, j.to_double() / 6).point
        if p.x + gap < box.low.x ||
          p.x - gap > box.high.x ||
          p.y + gap < box.low.y ||
          p.y - gap > box.high.y ||
          p.z + gap < box.low.z ||
          p.z - gap > box.high.z {
          continue
        }
        let (u, t) = source.project(p)
        guard source.at(u, t).point.sub(p).length() >= gap else {
          fail("Normal thickness meets another part of the sheet")
        }
      }
    }
  }
}

///|
// Reuse the same basis in the sheet and lateral faces. Independently
// approximated trim edges could have incompatible span boundaries.
fn normal_skin(
  id : String,
  s : @nurbs.Surface,
  d : Double,
  tol : Double,
) -> Part raise {
  guard d.abs() > EPS && tol < d.abs() else {
    fail("Thickness must exceed fitting tolerance")
  }
  let other = s.normal_offset(d, tol)
  check_gap([s], other, d, tol)
  let (a, b) = if d > 0 { s.aligned(other) } else { other.aligned(s) }
  let patches = [
    skin(a, spline_wire(a), false, [
      id + (if d > 0 { "/source" } else { "/offset" }),
    ]),
    skin(b, spline_wire(b), true, [
      id + (if d > 0 { "/offset" } else { "/source" }),
    ]),
  ]
  let x = a.transpose()
  let y = b.transpose()
  for
    i, pair in [
      (x.iso(0), y.iso(0)),
      (a.iso(1), b.iso(1)),
      (x.iso(1), y.iso(1)),
      (a.iso(0), b.iso(0)),
    ] {
    let side = @nurbs.ruled(pair.0, pair.1).transpose()
    patches.push(
      skin(side, spline_wire(side), i < 2, [id + "/rim/" + i.to_string()]),
    )
  }
  let body = stitch(patches)
  ignore(body.properties())
  { form: Boundary(body), }
}

///|
// A smooth loft with two open ends. The inner and outer walls meet
// along ruled normal ribbons at the selected sections.
fn Body::sleeve(
  b : Body,
  id : String,
  first : Int32,
  last : Int32,
  d : Double,
  tol : Double,
) -> Part raise {
  guard d.abs() > EPS &&
    tol > 0 &&
    tol < d.abs() &&
    first != last &&
    b.shells.length() == 1 &&
    b.faces[first].surface is Plane(_, _) &&
    b.faces[last].surface is Plane(_, _) else {
    fail("Select distinct planar ends and a nonzero wall thickness")
  }
  let walls = []
  let nets = []
  for i, p in b.patches() {
    if i == first || i == last {
      continue
    }
    guard p.surface is Spline(s) && !p.positive else {
      fail("Expected oriented loft walls")
    }
    check_spline_wire(s, p)
    walls.push(p)
    nets.push(s)
  }
  let offsets = @nurbs.parallel_strips(nets, d, tol)
  let out = []
  for i, p in walls {
    check_gap(nets, offsets[i], d, tol)
    let (a, c) = nets[i].aligned(offsets[i])
    let source = spline_wire(a)
    let moved = spline_wire(c)
    out.push(skin(a, source, d < 0, p.sources))
    let names = p.sources.map(k => {
      id + (if d > 0 { "/inner/" } else { "/outer/" }) + k
    })
    out.push(skin(c, moved, d > 0, names))
    for u in [0.0, 1] {
      let end = @nurbs.ruled(a.iso(u), c.iso(u)).transpose()
      let side = if u == 0 { "/start/" } else { "/end/" }
      out.push(
        skin(
          end,
          spline_wire(end),
          (u == 1) == (d > 0),
          p.sources.map(k => id + side + k),
        ),
      )
    }
  }
  { form: Boundary(stitch(out)), }
}
