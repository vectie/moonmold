///|
fn knot_fields(b : @nurbs.Basis) -> (String, String) {
  let runs = b.breaks()
  let multiplicities = runs.map(k => {
    b.knots.filter(t => k == t).length().to_string()
  })
  (
    "(" + multiplicities.join(",") + ")",
    "(" + runs.map(step_real).join(",") + ")",
  )
}

///|
fn Step::tensor(s : Step, net : @nurbs.Surface) -> String {
  let (a, x) = knot_fields(net.u)
  let (b, y) = knot_fields(net.v)
  let poles = net.net
    .map(row => "(" + row.map(p => s.point(p.point)).join(",") + ")")
    .join(",")
  let header = "\{net.u.degree},\{net.v.degree},(\{poles}),.UNSPECIFIED.,.F.,.F.,.F."
  let knots = "\{a},\{b},\{x},\{y},.UNSPECIFIED."
  if net.net.all(row => row.all(p => p.weight == 1)) {
    return s.add("B_SPLINE_SURFACE_WITH_KNOTS('',\{header},\{knots})")
  }
  let weights = net.net
    .map(row => "(" + row.map(p => step_real(p.weight)).join(",") + ")")
    .join(",")
  s.add(
    "(BOUNDED_SURFACE() B_SPLINE_SURFACE(\{header}) B_SPLINE_SURFACE_WITH_KNOTS(\{knots}) GEOMETRIC_REPRESENTATION_ITEM() RATIONAL_B_SPLINE_SURFACE((\{weights})) REPRESENTATION_ITEM('') SURFACE())",
  )
}

///|
fn read_basis(
  p : Field,
  m : Field,
  k : Field,
  n : Int32,
  closed~ : Bool = false,
) -> @nurbs.Basis raise {
  let d = p.real()
  guard d >= 1 &&
    d < n.to_double() &&
    d.floor() == d &&
    m is Group(counts) &&
    k is Group(values) &&
    counts.length() == values.length() &&
    counts.length() >= 2 else {
    fail("Invalid STEP knot fields")
  }
  let low = values[0].real()
  let high = values[values.length() - 1].real()
  guard high > low else { fail("Empty knot interval") }
  let knots = []
  for i, f in counts {
    let count = f.real()
    guard count >= 1 &&
      count <= d + 1 &&
      count.floor() == count &&
      knots.length() + count.to_int() <= n + d.to_int() + 1 else {
      fail("Invalid STEP knot multiplicity")
    }
    let t = (values[i].real() - low) / (high - low)
    guard i == 0 || t > knots[knots.length() - 1] else {
      fail("Unordered STEP knots")
    }
    knots.append(Array::make(count.to_int(), t))
  }
  let degree = d.to_int()
  // Some periodic axes keep one exterior knot at either end
  // of an otherwise clamped interval. With full interior multiplicity
  // at both active ends these two knots never enter a basis value.
  if closed &&
    knots.length() == n + degree + 1 &&
    knots[1] == knots[degree] &&
    knots[n] == knots[n + degree - 1] {
    let a = knots[degree]
    let b = knots[n]
    guard b > a else { fail("Empty STEP curve interval") }
    return @nurbs.basis(
      degree,
      knots.map(t => (t.clamp(min=a, max=b) - a) / (b - a)),
    )
  }
  @nurbs.basis(degree, knots)
}

///|
fn Exchange::tensor(
  db : Exchange,
  records : Array[(String, Array[Field])],
) -> @nurbs.Surface raise {
  let (base, knots, weights) = match records {
    [("B_SPLINE_SURFACE_WITH_KNOTS", [_, a, b, c, d, e, f, g, h, i, j, k, l])] =>
      ([a, b, c, d, e, f, g], [h, i, j, k, l], None)
    [
      ("BOUNDED_SURFACE", []),
      ("B_SPLINE_SURFACE", base),
      ("B_SPLINE_SURFACE_WITH_KNOTS", knots),
      ("GEOMETRIC_REPRESENTATION_ITEM", []),
      ("RATIONAL_B_SPLINE_SURFACE", [Group(w)]),
      ("REPRESENTATION_ITEM", [_]),
      ("SURFACE", []),
    ] => (base, knots, Some(w))
    _ => fail("Unsupported STEP spline components")
  }
  guard base is [p, q, Group(rows), _, cu, cv, _] &&
    knots is [a, b, x, y, _] &&
    rows is [Group(first), ..] else {
    fail("Expected an open tensor product")
  }
  let closed_u = cu.yes()
  let closed_v = cv.yes()
  guard !(closed_u && closed_v) else { fail("Doubly closed STEP surface") }
  let u = read_basis(p, a, x, rows.length(), closed=closed_u)
  let t = read_basis(q, b, y, first.length(), closed=closed_v)
  let net = rows.mapi((i, row) => {
    guard row is Group(points) && points.length() == first.length() else {
      fail("Ragged control net")
    }
    let ws = match weights {
      None => Array::make(points.length(), 1.0)
      Some(w) => {
        guard w.length() == rows.length() &&
          w[i] is Group(items) &&
          items.length() == points.length() else {
          fail("Mismatched surface weights")
        }
        items.map(f => f.real())
      }
    }
    points.mapi((j, link) => @nurbs.Pole::{
      point: db.point(link),
      weight: ws[j],
    })
  })
  let s = @nurbs.surface(u, t, net)
  if (closed_u && @brep.periodic_axis(s) != 1) ||
    (closed_v && @brep.periodic_axis(s) != 2) {
    fail("Open seam on closed STEP surface")
  }
  s
}
