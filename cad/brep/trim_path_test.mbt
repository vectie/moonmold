///|
fn path_source(
  sheet : @brep.Sheet,
  d~ : Double = 0.6,
) -> @brep.TrimSource raise {
  let b = @brep.construct("h", SheetSkin(sheet, d, 0.001)).body()
  let face = b.catalog("case").faces.filter(f => f.owners == [["h/source"]])[0]
  b.trim_source("case", face, hint=sheet)
}

///|
test "a weighted side crosses the loop seam after two splits and keeps its fractional G2 interval" {
  let parent = trimmed_parent(false, crown=0.3, weight=0.86)
  let src = path_source(parent)
  let pick = src.track("edge", 1)
  let (a, r) = pick.curve.split(0.31)
  let (b, c) = r.split(0.67)
  guard parent is Bound(net, [w]) else { fail("fixture") }
  let e = w.edges
  let split = @brep.Sheet::Bound(net, [
    { ..w, edges: [b, c, e[2], e[3], e[0], a], },
  ])
  let more = path_source(split, d=-0.5)
  let route = more.follow(pick)
  assert_eq(route.physical, [5, 0, 1])
  assert_true(route.repartitioned)
  fn bridge(sheet : @brep.Sheet, k : Int32) -> @brep.Sheet raise {
    BlendTrims(
      sheet,
      { ..trim_join(k, 2), from_t: 0.86, to_t: 0.08, },
      trimmed_parent(true),
      trim_join(3, 2),
    )
  }
  let before = bridge(src.sheet, 1)
  let current = bridge(route.sheet, route.edge)
  let s = before.build()
  let t = current.build()
  for i in 0..<=20 {
    for j in 0..<=10 {
      let u = i.to_double() / 20
      let v = j.to_double() / 10
      sheet_close(t.at(u, v).point.sub(s.at(u, v).point).length(), 0)
    }
  }
  for end in current.trim_joins() {
    sheet_close(end.angle_deg, 0)
    sheet_close(end.curvature_per_mm, 0)
  }
  let mid = more.track("edge", 0)
  let merged = src.follow(mid)
  assert_eq(merged.physical, [1])
  assert_true(merged.repartitioned)
  let fraction = merged.sheet.face().wires[0][merged.edge]
  let original = split.face().wires[0][0]
  for k in 0..<=20 {
    let u = k.to_double() / 20
    sheet_close(fraction.at(u).sub(original.at(u)).length(), 0)
  }
  let poles = b.poles.copy()
  poles[1] = { ..poles[1], point: poles[1].point.add(@solid.v(0.002, 0, 0)), }
  let bow = @nurbs.curve(b.basis, poles)
  let bad = path_source(
    Bound(net, [{ ..w, edges: [bow, c, e[2], e[3], e[0], a], }]),
  )
  assert_true((Some(bad.follow(pick)) catch { _ => None }) is None)
}

///|
test "moving and repartitioning a straight trim preserves the intended side across cyclic indexing" {
  fn make(ps : Array[(Double, Double)]) -> @brep.TrimSource raise {
    path_source(Bound(sheet_ramp(), [polygon_uv("slot", false, ps)]))
  }
  let base = make([(0.2, 0.25), (0.2, 0.75), (0.6, 0.75), (0.6, 0.25)])
  let pick = base.track("slot", 0)
  let moved = make([(0.6, 0.25), (0.12, 0.25), (0.12, 0.75), (0.6, 0.75)])
  let current = moved.follow(pick)
  assert_eq(current.edge, 1)
  assert_eq(current.physical, [1])
  let longer = make([(0.2, 0.2), (0.2, 0.8), (0.6, 0.75), (0.6, 0.25)])
  let full = longer.follow(pick)
  assert_true(!full.repartitioned)
  sheet_close(full.sheet.face().loops[1].edges[full.edge].at(1).point.y, 0.8)
  let split = make([
    (0.12, 0.55),
    (0.12, 0.75),
    (0.6, 0.75),
    (0.6, 0.25),
    (0.12, 0.25),
  ])
  let chain = split.follow(pick)
  assert_eq(chain.physical, [4, 0])
  let w = chain.sheet.face().loops[1]
  assert_eq(w.edges.length(), 4)
  sheet_close(w.edges[chain.edge].at(0.5).point.x, 0.12)
  let changed = make([(0.22, 0.31), (0.17, 0.74), (0.68, 0.75), (0.6, 0.25)])
  assert_true((Some(changed.follow(pick)) catch { _ => None }) is None)
  let offset = make([(0.7, 0.8), (0.7, 0.3), (0.3, 0.3), (0.3, 0.8)])
  assert_eq(offset.follow(pick).edge, 2)
}

///|
test "an unchanged count cannot hide a new edge or a reversal in the input winding" {
  let base = @brep.Sheet::Bound(sheet_ramp(), [
    polygon_uv("L", false, [(0.2, 0.25), (0.2, 0.75), (0.6, 0.75), (0.6, 0.25)]),
  ])
  let pick = path_source(base).track("L", 2)
  let next = path_source(
    Bound(sheet_ramp(), [
      polygon_uv("L", false, [
        (0.2, 0.75),
        (0.2, 0.25),
        (0.6, 0.25),
        (0.6, 0.75),
      ]),
    ]),
  )
  let route = next.follow(pick)
  assert_eq(route.edge, 1)
  assert_true(next.track("L", route.edge).curve == pick.curve)
  assert_true(!route.repartitioned)
  let swapped = path_source(
    Bound(sheet_ramp(), [
      polygon_uv("L", false, [
        (0.2, 0.25),
        (0.2, 0.75),
        (0.4, 0.78),
        (0.6, 0.75),
      ]),
    ]),
  )
  assert_true((Some(swapped.follow(pick)) catch { _ => None }) is None)
}
