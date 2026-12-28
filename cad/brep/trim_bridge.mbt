///|
/// An interval of an oriented face loop. Use an empty loop name for
/// the natural rim. Decreasing parameters reverse correspondence
/// without swapping the retained and discarded sides of the trim.
#derive(Eq, Hash, FromJson, ToJson)
pub(all) struct TrimJoin {
  loop_name : String
  edge : Int32
  from_t : Double
  to_t : Double
  order : Int32
  scale : Double
}

///|
// If the seam lies on a knot, use the one-sided derivatives in the
// retained face. The direction points out of the retained region.
fn trim_parent_cell(
  knots : Array[Double],
  x : Double,
  outward : Double,
) -> (Double, Double) {
  if outward != 0 {
    for i in 1..<(knots.length() - 1) {
      if (x - knots[i]).abs() < 1.0e-12 {
        return if outward > 0 {
          (knots[i - 1], knots[i])
        } else {
          (knots[i], knots[i + 1])
        }
      }
    }
  }
  trim_cell(knots, x)
}

///|
// Express a derivative of a Bernstein basis again in its original
// degree. The substituted basis already contains all powers of the
// trim denominator. Differentiate in the chart, never along the trim.
fn trim_derivative(
  basis : Array[Array[Array[Double]]],
  dx : Double,
  dy : Double,
) -> Array[Array[Array[Double]]] {
  let m = basis.length() - 1
  let n = basis[0].length() - 1
  basis.mapi((i, row) => {
    row.mapi((j, span) => {
      span.mapi((k, x) => {
        let mut a = (2 * i - m).to_double() * x
        let mut b = (2 * j - n).to_double() * x
        if i > 0 {
          a += (m - i + 1).to_double() * basis[i - 1][j][k]
        }
        if i < m {
          a -= (i + 1).to_double() * basis[i + 1][j][k]
        }
        if j > 0 {
          b += (n - j + 1).to_double() * basis[i][j - 1][k]
        }
        if j < n {
          b -= (j + 1).to_double() * basis[i][j + 1][k]
        }
        dx * a + dy * b
      })
    })
  })
}

///|
priv struct TrimEnd {
  surface : @nurbs.Surface
  uv : @nurbs.Curve
  outward : Vec
}

///|
fn trim_end(sheet : Sheet, join : TrimJoin) -> TrimEnd raise {
  let a = join.from_t
  let b = join.to_t
  guard a >= 0 &&
    a <= 1 &&
    b >= 0 &&
    b <= 1 &&
    a != b &&
    join.scale.is_finite() &&
    join.scale > 0 &&
    join.order >= 0 &&
    join.order <= 2 else {
    fail("Choose a nonempty trim interval, G0 to G2 and a positive scale")
  }
  let (surface, input) = sheet.sheet_input()
  guard periodic_axis(surface) == 0 || input.any(w => w.outer) else {
    fail("Select an open face with a physical boundary")
  }
  let loops = if input.is_empty() {
    [natural_perimeter()]
  } else {
    verify_sheet_loops(input)
  }
  guard loops.search_by(w => w.name == join.loop_name) is Some(i) &&
    join.edge >= 0 &&
    join.edge < loops[i].edges.length() else {
    fail(
      "Repair missing trim edge " + join.loop_name + "/" + join.edge.to_string(),
    )
  }
  // A common homogeneous factor cancels on one edge or support, but
  // changes the interior when rows from two parents meet. Fix the
  // scale before restriction so reversing the interval does not pick
  // a different denominator. Keep relative weights across all rows.
  let edge = loops[i].edges[join.edge]
  let w = edge.poles[0].weight
  let c = if w == 1 {
    edge
  } else {
    @nurbs.curve(
      edge.basis,
      edge.poles.map(p => { ..p, weight: p.weight / w, }),
    )
  }
  let uv = if a == 0 && b == 1 {
    c
  } else {
    let spans = c.spans(a, b)
    let degree = c.basis.degree
    trim_rows_curve(degree, spans.map(span => (span.1, span.2)))
  }
  let d = uv.at(1).point.sub(uv.at(0).point)
  guard d.length() > EPS else { fail("Select a noncollapsed trim segment") }
  let chord = d.unit()
  // Both outer and inner loops keep material on their left. A
  // reversed parameter changes the seam tangent but not the material.
  let outward = v(chord.y, -chord.x, 0).scale(
    if b > a {
      join.scale
    } else {
      -join.scale
    },
  )
  for (_, _, ps) in uv.spans(0, 1) {
    let part = @nurbs.curve(@nurbs.bezier(uv.basis.degree), ps)
    guard part.at(0).tangent.dot(chord) > 0 &&
      part.at(1).tangent.dot(chord) > 0 &&
      Curve::Rational(part, 0, 1).extrema(chord).length() == 2 else {
      fail("Split the trim where its tangent turns across the chord")
    }
  }
  let h = surface.net[0][0].weight
  let surface = if h == 1 {
    surface
  } else {
    @nurbs.surface(
      surface.u,
      surface.v,
      surface.net.map(row => row.map(p => { ..p, weight: p.weight / h, })),
    )
  }
  { surface, uv, outward, }
}

///|
fn trim_bridge(
  a : Sheet,
  start : TrimJoin,
  b : Sheet,
  finish : TrimJoin,
) -> (@nurbs.Surface, TrimEnd, TrimEnd) raise {
  let left = trim_end(a, start)
  let right = trim_end(b, finish)
  let n = 1 + start.order + finish.order
  let first = trim_rows(left.surface, left.uv, left.outward, start.order, n)
  let last = trim_rows(right.surface, right.uv, right.outward, finish.order, n)
  let bridge = @nurbs.bezier_rows(first + last.rev())
  check_surface_cells([bridge], false, false, []) catch {
    _ =>
      fail(
        "Cannot certify a regular transition. Check edge directions and tangent scales",
      )
  }
  (bridge, left, right)
}

///|
/// Inspect both joins against the actual trimmed parent surfaces.
///
/// ```mbt check
/// test {
///   let inspect : (@brep.Sheet) -> Array[@nurbs.Continuity] raise = @brep.Sheet::trim_joins
///   ignore(inspect)
/// }
/// ```
pub fn Sheet::trim_joins(recipe : Sheet) -> Array[@nurbs.Continuity] raise {
  guard recipe is BlendTrims(a, start, b, finish) else {
    fail("Select a transition between trim edges")
  }
  let (s, left, right) = trim_bridge(a, start, b, finish)
  [
    s.trim_continuity(false, left.surface, left.uv, left.outward),
    s.trim_continuity(true, right.surface, right.uv, right.outward),
  ]
}
