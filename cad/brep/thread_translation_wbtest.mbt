///|
test "through threads keep the same knot count across a ribbed plate" {
  let part = block("base", 88, 56, 12).transform(
    @solid.translation(v(-44, -28, 0)),
  )
  let bare = part.body()
  let pair = []
  for i, e in bare.edges {
    let a = bare.vertices[e.start]
    let b = bare.vertices[e.end]
    if (a.z - b.z).abs() > 11.99 && a.y < 0 {
      pair.push(bare.bind("stock", Edge, i))
    }
  }
  let rounded = part.edit("rounded", pair[0], Fillet(2, [pair[1]]))
  let rib = block("rib", 80, 6, 24).transform(@solid.translation(v(-40, 14, 0)))
  let bracket = rounded.combine(rib, Join)
  let base = bracket.body()
  let top = base.faces.search_by(f => f.sources.contains("base/top")).unwrap()
  let f = base.datum("stock", base.bind("stock", Face, top)).frame
  for x in [24.0, 22.0, -22.0, -24.0] {
    let (_, depth) = base.next_boundary(f.point(v(x, 0, 0)), f.z.scale(-1))
    assert_eq(thread_spans(depth, 3), 64)
  }
  assert_eq(thread_spans(12.000001, 3), 65)
  assert_eq(thread_spans(5.999999999999999, 3), 32)
  assert_eq(thread_spans(72.00000000000001, 3), 384)
  let invalid = try {
    ignore(thread_spans(6, 0))
    false
  } catch {
    _ => true
  }
  assert_true(invalid)
}
