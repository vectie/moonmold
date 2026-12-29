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
  loops~ : Array[SheetLoop] = [],
) -> Part raise {
  guard d.abs() > EPS && tol < d.abs() else {
    fail("Thickness must exceed fitting tolerance")
  }
  let closed = closed_layout(s, loops)
  if closed is None && periodic_layout(s, loops) is Some(layout) {
    return layout.thicken(id, d, tol)
  }
  let active = if closed is None { verify_sheet_loops(loops) } else { [] }
  let other = s.normal_offset(d, tol)
  check_gap([s], other, d, tol)
  if closed is Some(tiles) {
    guard double_period(other) else { fail("Offset opens a closed sheet seam") }
    // Both lifts of a clipped edge must use the same grid. A common
    // crossing computed on separate grids can otherwise give two wall
    // knots one ulp apart that collapse in a second STEP writer.
    let (base, fit) = if tiles.any(t => t.region is Clipped(_)) {
      s.aligned(other)
    } else {
      (s, other)
    }
    let patches = []
    for tile in tiles {
      let src = tile.support(base)
      let dst = tile.support(fit)
      let (a, b) = if d > 0 { (src, dst) } else { (dst, src) }
      match tile.region {
        Intact(wires) =>
          patches.append(normal_patches(id, a, b, d, wires, false))
        Clipped(wires) => add_chart_skin(patches, id, a, b, d, wires)
      }
    }
    let body = stitch(patches)
    guard body.validated_solids().length() == 1 else {
      fail("Expected a single thickened closed solid")
    }
    return { form: Boundary(body), }
  }
  let (a, b) = if d > 0 { s.aligned(other) } else { other.aligned(s) }
  let body = stitch(normal_patches(id, a, b, d, active, true))
  ignore(body.properties())
  { form: Boundary(body), }
}

///|
// Only physical rims acquire a wall. A chart cut is already paired
// with the next chart on the same side of the material.
fn normal_patches(
  id : String,
  a : @nurbs.Surface,
  b : @nurbs.Surface,
  d : Double,
  loops : Array[SheetLoop],
  rim : Bool,
) -> Array[Patch] raise {
  let low : Array[Array[Curve]] = []
  let high : Array[Array[Curve]] = []
  let walls = []
  for w in loops {
    if w.name.is_empty() {
      continue
    }
    let bottom = []
    let top = []
    for i, edge in w.edges {
      let l = lift_trim(a, edge)
      let h = lift_trim(b, edge)
      bottom.push(spline_edge(l))
      top.push(spline_edge(h))
      let side = @nurbs.ruled(l, h).transpose()
      walls.push(
        skin(side, spline_wire(side), true, [
          id + "/loop/" + w.name + "/" + i.to_string(),
        ]),
      )
    }
    low.push(bottom.rev().map(c => c.reverse()))
    high.push(top)
  }
  if loops.is_empty() || loops[0].name.is_empty() {
    low.insert(0, spline_wire(a).rev().map(c => c.reverse()))
    high.insert(0, spline_wire(b))
    if rim {
      walls.append(normal_rim(id, a, b))
    }
  }
  let patches = [
      Patch::{
        surface: Spline(a),
        positive: false,
        loops: low,
        sources: [id + (if d > 0 { "/source" } else { "/offset" })],
      },
      {
        surface: Spline(b),
        positive: true,
        loops: high,
        sources: [id + (if d > 0 { "/offset" } else { "/source" })],
      },
    ] +
    walls
  patches
}

///|
fn normal_rim(
  id : String,
  a : @nurbs.Surface,
  b : @nurbs.Surface,
) -> Array[Patch] raise {
  let patches = []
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
  patches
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
  let offsets = match cylinder_walls(nets, d) {
    Some(walls) => walls
    None => @nurbs.parallel_strips(nets, d, tol)
  }
  let prefix = id + (if d > 0 { "/inner/" } else { "/outer/" })
  let shifted = []
  let original = []
  let start = []
  let finish = []
  let out = []
  for i, p in walls {
    let (a, c) = nets[i].aligned(offsets[i])
    let source = spline_wire(a)
    let moved = spline_wire(c)
    out.push(skin(a, source, d < 0, p.sources))
    let names = p.sources.map(k => prefix + k)
    out.push(skin(c, moved, d > 0, names))
    shifted.push((c, names))
    original.push((a.from_start(U1), p.sources))
    for u in [0.0, 1] {
      let ribbon = @nurbs.ruled(a.iso(u), c.iso(u))
      let end = ribbon.transpose()
      let side = if u == 0 { "/start/" } else { "/end/" }
      let owners = p.sources.map(k => id + side + k)
      if u == 0 {
        start.push((ribbon, owners))
      } else {
        finish.push((ribbon.from_start(U1), owners))
      }
      out.push(skin(end, spline_wire(end), (u == 1) == (d > 0), owners))
    }
  }
  // Follow each generator all the way around the shell, changing
  // direction only in the checking charts. Preserve the authored
  // face orientation, order and ownership in the sewn result.
  let ring = shifted + finish + original + start
  check_surface_cells(
    ring.map(r => r.0),
    false,
    true,
    [],
    owners=ring.map(r => r.1),
    bands=4,
  )
  for s in offsets {
    check_gap(nets, s, d, tol)
  }
  { form: Boundary(stitch(out)), }
}

///|
// A translated circular section has a rational offset on the same
// basis. Check every longitudinal row and transverse span before
// scaling about the common axis. Leave other sleeves to the fitter.
fn cylinder_walls(
  nets : Array[@nurbs.Surface],
  d : Double,
) -> Array[@nurbs.Surface]? raise {
  guard nets.get(0) is Some(wall) else { return None }
  let f = wall.at(0, 0)
  let inward = f.normal()
  let a = f.dvv.dot(inward)
  guard a > EPS else { return None }
  let radius = f.dv.dot(f.dv) / a
  let normal = f.du.unit()
  let centre = f.point.add(inward.scale(radius))
  let circle = CircleFrame::{
    centre,
    normal,
    radius,
    radial: inward.scale(-1),
  }
  for s in nets {
    for (_, _, row) in s.iso(0).spans(0, 1) {
      guard circle.accepts(row) else { return None }
    }
    let base = s.net[0]
    let mut prev = -1.0
    for row in s.net {
      let h = row[0].point.sub(base[0].point).dot(normal)
      guard h > prev else { return None }
      prev = h
      let scale = row[0].weight / base[0].weight
      for j, p in row {
        let want = base[j].point.add(normal.scale(h))
        guard p.point.sub(want).length() <= 1.0e-10 &&
          (p.weight - scale * base[j].weight).abs() <= 1.0e-12 * p.weight else {
          return None
        }
      }
    }
  }
  guard radius - d > EPS else {
    fail("Normal offset reaches a curvature centre")
  }
  Some(
    nets.map(s => {
      let rows = s.net.map(row => {
        row.map(q => {
          let r = q.point.sub(centre)
          let radial = r.sub(normal.scale(normal.dot(r)))
          { ..q, point: q.point.sub(radial.scale(d / radius)), }
        })
      })
      @nurbs.surface(s.u, s.v, rows)
    }),
  )
}
