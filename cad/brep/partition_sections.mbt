///|
// Start on one rail and cross the child nets along their transverse
// isocurves. At a shared vertex the tangent distinguishes the seam
// from a cross cut. This walk proposes geometry, never ownership.
fn partition_section(
  tiles : Array[Array[@nurbs.Surface]],
  left : @nurbs.Curve,
  right : @nurbs.Curve,
  t : Double,
) -> @nurbs.Curve raise {
  let used = Array::make(tiles.length(), false)
  let paths = []
  let mut current = left.at(t)
  let end = right.at(t).point
  while !near(current.point, end) {
    let mut found = false
    for i, rotations in tiles {
      if used[i] {
        continue
      }
      for s in rotations {
        let edge = s.iso(0)
        let point = current.point
        if [v(1, 0, 0), v(0, 1, 0), v(0, 0, 1)].any(axis => {
            let x = point.dot(axis)
            edge.poles.all(p => p.point.dot(axis) < x - EPS) ||
            edge.poles.all(p => p.point.dot(axis) > x + EPS)
          }) {
          continue
        }
        let y = recovery_station(edge, current.point)
        let jet = edge.at(y)
        if !near(jet.point, current.point) ||
          !near(jet.tangent.unit(), current.tangent.unit()) {
          continue
        }
        let cross = s.transpose().iso(y)
        let basis = @nurbs.bezier(cross.basis.degree)
        for (_, _, ps) in cross.spans(0, 1) {
          paths.push(@nurbs.curve(basis, ps))
        }
        current = s.iso(1).at(y)
        used[i] = true
        found = true
        break
      }
      if found {
        break
      }
    }
    guard found else { fail("Incomplete transverse section") }
  }
  guard !paths.is_empty() else { fail("Collapsed transverse section") }
  let section = continued_section(paths)
  guard near(section.at(0).point, left.at(t).point) &&
    near(section.at(1).point, end) else {
    fail("Inconsistent transverse section")
  }
  // A STEP writer may scale each net's homogeneous coordinates
  // independently. Tie the complete row to one common denominator.
  let ratio = path_weight(left, t) / section.poles[0].weight
  @nurbs.curve(
    section.basis,
    section.poles.map(p => { ..p, weight: p.weight * ratio, }),
  )
}

///|
// Recover a tensor net from sections at equally spaced stations.
// Interpolate in local homogeneous coordinates so a translation
// does not magnify roundoff in the weights.
fn section_surface(rows : Array[@nurbs.Curve]) -> @nurbs.Surface raise {
  let sections = @nurbs.bezier_rows(rows).transpose()
  let origin = rows[0].poles[0].point
  let net = sections.net.map(row => {
    let xyz = bernstein_controls(
      row.map(p => p.point.sub(origin).scale(p.weight)),
    )
    let weights = bernstein_controls(row.map(p => v(0, 0, p.weight)))
    xyz.mapi((j, delta) => {
      let w = weights[j].z
      guard w > 0 && w.is_finite() else { fail("Invalid section weight") }
      @nurbs.Pole::{ point: origin.add(delta.scale(1 / w)), weight: w, }
    })
  })
  @nurbs.surface(sections.u, sections.v, net)
}

///|
// A straight or degree-reduced boundary need not reveal the transverse
// degree. Try the rim degree first and verify every original child by
// lifting its chart into each proposed surface.
fn partition_sections(
  pieces : Array[SheetTile],
  left : @nurbs.Curve,
  right : @nurbs.Curve,
  fits : (@nurbs.Surface) -> Bool raise,
) -> Bool raise {
  let rotations = pieces.map(tile => {
    [@nurbs.U0, U1, V0, V1].map(side => {
      tile.support.oriented(side, true, side is (U1 | V0))
    })
  })
  let cache : Map[Double, @nurbs.Curve] = Map([])
  fn at(t : Double) -> @nurbs.Curve raise {
    if cache.get(t) is Some(c) {
      return c
    }
    let c = partition_section(rotations, left, right, t)
    cache[t] = c
    c
  }
  let first = left.basis.degree.max(right.basis.degree).max(2)
  let degrees = [first]
  let max_degree = pieces.fold(init=first, (m, x) => {
    m.max(x.support.u.degree).max(x.support.v.degree)
  })
  for k in 2..<=max_degree {
    if k != first {
      degrees.push(k)
    }
  }
  let mid = at(0.5)
  for n in degrees {
    let rows = Array::makei(n + 1, j => at(j.to_double() / n.to_double()))
    let s = section_surface(rows) catch { _ => continue }
    if near(s.at(0.5, 0.5).point, mid.at(0.5).point) &&
      (fits(s) catch { _ => false }) {
      return true
    }
  }
  false
}
