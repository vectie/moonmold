///|
using @solid {v}

///|
fn segment(x : Double, y : Double, u : Double, w : Double) -> @brep.Curve {
  Line(v(x, y, 0), v(u, w, 0))
}

///|
fn disc(
  name : String,
  x : Double,
  y : Double,
  r : Double,
) -> Array[(String, @brep.Curve)] {
  [
    ("a" + name, Arc(v(x, y, 0), v(r, 0, 0), v(0, r, 0), @math.PI)),
    ("b" + name, Arc(v(x, y, 0), v(-r, 0, 0), v(0, -r, 0), @math.PI)),
  ]
}

///|
test "sketch cells partition a plate, preserve nested islands and discard dangling strokes" {
  let rect = [
    ("a", segment(0, 0, 40, 0)),
    ("b", segment(40, 0, 40, 30)),
    ("c", segment(40, 30, 0, 30)),
    ("d", segment(0, 30, 0, 0)),
  ]
  let input = rect +
    [("e", segment(10, -2, 10, 35)), ("f", segment(0, 5, 4, 6))] +
    disc("hole", 25, 15, 5) +
    disc("pin", 25, 15, 2)
  let cells = @brep.sketch_cells(input)
  assert_eq(cells.length(), 4)
  let keys = cells.map(c => c.key)
  assert_eq(@brep.sketch_cells(input.rev()).map(c => c.key), keys)
  let keep = cells.filter(c => c.contains(v(1, 1, 0)) || c.contains(v(14, 1, 0)))
  assert_eq(keep.length(), 2)
  let part = @brep.material(cells, keep.map(c => c.key))[0]
  assert_eq(part.loops.length(), 2)
  assert_true((part.area_mm2 - 1200 + 25 * @math.PI).abs() < 1.0e-8)
  assert_true(!part.contains(v(25, 15, 0)))
  assert_true(!cells.any(c => c.contains(v(10, 17, 0))))
  assert_true((@brep.material(cells, keys)[0].area_mm2 - 1200).abs() < 1.0e-8)
  assert_true(
    try {
      ignore(@brep.material(cells, [keys[0], keys[0]]))
      false
    } catch {
      _ => true
    },
  )
  assert_true(
    try {
      ignore(@brep.material(@brep.sketch_cells(rect), keys))
      false
    } catch {
      _ => true
    },
  )
  assert_true(
    try {
      ignore(@brep.sketch_cells(rect + [("dup", segment(2, 0, 12, 0))]))
      false
    } catch {
      _ => true
    },
  )
}

///|
test "intersecting circles and tangent band retain curved edges" {
  let lens = @brep.sketch_cells(disc("x", 0, 0, 5) + disc("y", 6, 0, 5))
  assert_eq(lens.length(), 3)
  let band = @brep.sketch_cells(
    disc("x", 0, 0, 5) +
    disc("y", 40, 0, 5) +
    [("u", segment(-2, 5, 45, 5)), ("l", segment(-2, -5, 45, -5))],
  )
  assert_eq(band.length(), 3)
  let body = @brep.material(band, band.map(c => c.key))[0]
  let solid = @brep.prism("link", body.loops[0], 6).body()
  assert_true(
    (solid.properties().volume_mm3 - 6 * (400 + 25 * @math.PI)).abs() < 1.0e-6,
  )
}

///|
test "a single open connector does not sew nested wires together" {
  let c = @brep.sketch_cells(
    disc("outer", 0, 0, 12) +
    disc("inner", 0, 0, 5) +
    [("link", segment(5, 0, 12, 0))],
  )
  assert_eq(c.length(), 2)
  let annulus = c.filter(r => r.contains(v(8, 0, 0)))[0]
  assert_eq(annulus.loops.length(), 2)
  assert_true((annulus.area_mm2 - 119 * @math.PI).abs() < 1.0e-7)
}
