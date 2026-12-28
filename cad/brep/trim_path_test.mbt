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

///|
test "changing bend, weights, endpoints and support while splitting matches a fresh G2 pick" {
  let old = path_source(trimmed_parent(false, crown=0.3, weight=0.86))
  let pick = old.track("edge", 1)
  guard trimmed_parent(false, crown=0.41, weight=1.15, bow=0.84)
    is Bound(net, [w]) else {
    fail("fixture")
  }
  let e = w.edges
  fn moved(c : @nurbs.Curve, k : Int32, x : Double) -> @nurbs.Curve raise {
    let ps = c.poles.copy()
    ps[k] = { ..ps[k], point: { ..ps[k].point, x, }, }
    @nurbs.curve(c.basis, ps)
  }
  let a = moved(e[0], 1, 0.45)
  let b = moved(e[2], 0, 0.54)
  let curve = moved(moved(e[1], 0, 0.45), 2, 0.54)
  let fresh = path_source(Bound(net, [{ ..w, edges: [a, curve, b, e[3]], }]))
  fn connect(s : @brep.Sheet, k : Int32) -> @brep.Sheet raise {
    BlendTrims(
      s,
      { ..trim_join(k, 2), from_t: 0.91, to_t: 0.17, },
      trimmed_parent(true),
      trim_join(3, 2),
    )
  }
  let reference = connect(fresh.sheet, 1).build()
  for cut in [0.08, 0.43, 0.8] {
    let (first, rest) = curve.split(cut)
    let (middle, last) = rest.split(0.61)
    let scaled = @nurbs.curve(
      middle.basis,
      middle.poles.map(p => { ..p, weight: p.weight * 3.7, }),
    )
    let current = path_source(
      Bound(net, [{ ..w, edges: [scaled, last, b, e[3], a, first], }]),
    )
    let selected = current.follow(pick)
    assert_eq(selected.physical, [5, 0, 1])
    assert_eq(current.follow(old.track("edge", 2)).physical, [2])
    let joined = connect(selected.sheet, selected.edge)
    let actual = joined.build()
    for j in 0..<=20 {
      let v = j.to_double() / 20
      for i in 0..<=10 {
        let u = i.to_double() / 10
        sheet_close(
          actual.at(u, v).point.sub(reference.at(u, v).point).length(),
          0,
        )
      }
    }
    for metric in joined.trim_joins() {
      sheet_close(metric.gap_mm, 0)
      sheet_close(metric.angle_deg, 0)
      sheet_close(metric.curvature_per_mm, 0)
    }
  }
}

///|
test "smooth at a split is insufficient when the rational control nets disagree" {
  let parent = trimmed_parent(false)
  let pick = path_source(parent).track("edge", 1)
  guard parent is Bound(net, [w]) else { fail("fixture") }
  let e = w.edges
  let (a, b) = e[1].elevate().split(0.53)
  let ps = b.poles.copy()
  ps[2] = { ..ps[2], point: ps[2].point.add(@solid.v(0.01, 0, 0)), }
  let c = @nurbs.curve(b.basis, ps)
  sheet_close(c.at(0).tangent.sub(b.at(0).tangent).length(), 0)
  let src = path_source(Bound(net, [{ ..w, edges: [e[0], a, c, e[2], e[3]], }]))
  assert_true((Some(src.follow(pick)) catch { _ => None }) is None)
}

///|
test "rejoining a split inside a span keeps a real spline knot and a second split on the other side" {
  let old = path_source(trimmed_parent(false))
  guard trimmed_parent(false, bow=0.89, weight=0.9) is Bound(net, [w]) else {
    fail("fixture")
  }
  let edge = w.edges[1].insert(0.4)
  let controls = edge.poles.copy()
  controls[1] = {
    ..controls[1],
    point: controls[1].point.add(@solid.v(0.024, 0, 0)),
  }
  let changed = @nurbs.curve(edge.basis, controls)
  let (a, r) = changed.split(0.095)
  let (b, c) = r.split(0.6)
  let e = w.edges
  let src = path_source(
    Bound(net, [{ ..w, edges: [e[0], a, b, c, e[2], e[3]], }]),
  )
  let recovered = src.follow(old.track("edge", 1))
  assert_eq(recovered.physical, [1, 2, 3])
  let result = recovered.sheet.face().loops[0].edges[recovered.edge]
  let breaks = result.basis.breaks()
  assert_eq(breaks.length(), 3)
  sheet_close(breaks[1], 0.4)
  for i in 0..<=80 {
    let u = i.to_double() / 80
    let a = changed.at(u)
    let b = result.at(u)
    sheet_close(a.point.sub(b.point).length(), 0)
    sheet_close(a.tangent.sub(b.tangent).length(), 0)
  }
}

///|
test "independent constant homogeneous factors on support and boundary preserve the blend interior" {
  let left = trimmed_parent(false, crown=0.25, rational=1.2, weight=0.71)
  guard left is Bound(Net(s), [w]) else { fail("fixture") }
  let scaled = @nurbs.surface(
    s.u,
    s.v,
    s.net.map(row => row.map(p => { ..p, weight: p.weight * 7.3, })),
  )
  let edges = w.edges.copy()
  let c = edges[1]
  edges[1] = @nurbs.curve(
    c.basis,
    c.poles.map(p => { ..p, weight: p.weight * 0.01, }),
  )
  let revised = @brep.Sheet::Bound(Net(scaled), [{ ..w, edges, }])
  let right = trimmed_parent(true, crown=-0.14)
  for k in 0..<=2 {
    let j = { ..trim_join(1, k), from_t: 0.9, to_t: 0.21, }
    let h = trim_join(3, 2)
    let a = @brep.Sheet::BlendTrims(left, j, right, h).build()
    let b = @brep.Sheet::BlendTrims(revised, j, right, h).build()
    for i in 0..<=10 {
      for m in 0..<=10 {
        let u = i.to_double() / 10
        let v = m.to_double() / 10
        sheet_close(a.at(u, v).point.sub(b.at(u, v).point).length(), 0)
      }
    }
  }
}
