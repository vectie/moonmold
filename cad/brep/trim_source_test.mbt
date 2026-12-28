///|
test "moving a rational trim, refining the offset and reversing thickness retain the source edge" {
  let id = "housing"
  let feature = "shell"
  let mut edge = None
  let mut face = None
  for (bow, d) in [(0.63, 0.7), (0.81, -0.5), (0.43, 1.0)] {
    let parent = trimmed_parent(false, bow~, weight=0.86, crown=0.3)
    let b = @brep.construct(feature, SheetSkin(parent, d, 0.001)).body()
    let catalog = b.catalog(id)
    let key = face.unwrap_or(
      catalog.faces.filter(k => k.owners == [["shell/source"]])[0],
    )
    face = Some(key)
    let src = b.trim_source(id, key, hint=parent)
    let binding = edge.unwrap_or(catalog.edges[src.slots[0][1]])
    edge = Some(binding)
    let (name, k) = src.select(b.binding(id, binding).0)
    assert_eq(name, "edge")
    assert_eq(k, 1)
    let recipe = @brep.Sheet::BlendTrims(
      src.sheet,
      trim_join(k, 2),
      trimmed_parent(true),
      trim_join(3, 2, reverse=true),
    )
    let expected = parent.face().wires[0][1]
    let s = recipe.build()
    for i in 0..<=12 {
      let t = i.to_double() / 12
      sheet_close(s.at(0, t).point.sub(expected.at(t)).length(), 0)
    }
    for check in recipe.trim_joins() {
      sheet_close(check.angle_deg, 0)
      sheet_close(check.curvature_per_mm, 0)
    }
    let other = trimmed_parent(false, bow=0.9)
    assert_true(
      (Some(b.trim_source(id, key, hint=other)) catch { _ => None }) is None,
    )
  }
}

///|
test "active opening, sibling reordering and restoration preserve only the surviving trim identities" {
  let a = round_uv(0.25, 0.5, 0.12)
  let c = polygon_uv("slot", false, [
    (0.6, 0.2),
    (0.6, 0.7),
    (0.8, 0.7),
    (0.8, 0.2),
  ])
  let mut binding = None
  for loops in [[a, c], [c, a]] {
    let recipe = @brep.Sheet::Bound(sheet_ramp(), loops)
    let b = @brep.construct("plate", SheetSkin(recipe, 0.7, 0.001)).body()
    let cat = b.catalog("h")
    let face = cat.faces.filter(k => k.owners == [["plate/source"]])[0]
    let src = b.trim_source("h", face, hint=recipe)
    let i = src.loops.search_by(w => w.name == "round").unwrap()
    let key = binding.unwrap_or(cat.edges[src.slots[i][1]])
    binding = Some(key)
    let (name, j) = src.select(b.binding("h", key).0)
    assert_eq(name, "round")
    assert_eq(j, 1)
    let missing = @brep.Sheet::Restore(recipe, "round")
    let after = @brep.construct("plate", SheetSkin(missing, 0.7, 0.001)).body()
    ignore(after.trim_source("h", face, hint=missing))
    assert_true((Some(after.binding("h", key)) catch { _ => None }) is None)
  }
}

///|
test "a drilled planar support keeps conic trims exact in another part frame" {
  let plate = @brep.block("plate", 40, 30, 10)
  let tool = @brep.frustum("tool", 4, 4, 12).transform(
    @solid.translation(@solid.v(20, 15, -1)),
  )
  let b = plate.combine(tool, Cut).body()
  let catalog = b.catalog("p")
  let key = catalog.faces.filter(k => k.owners == [["plate/top"]])[0]
  let frame = @solid.rx(0.4).then(@solid.translation(@solid.v(-12, 3, 5)))
  let src = b.trim_source("p", key, place=frame)
  let face = src.sheet.face()
  sheet_close(face.area_mm2, 1200 - 16 * @math.PI)
  for j, wire in face.wires {
    for i, c in wire {
      let edge = b.edges[src.slots[j][i]]
      let p = frame.inverse().point(c.at(0))
      assert_true(
        p.sub(edge.curve.at(0)).length() < 0.000001 ||
        p.sub(edge.curve.at(1)).length() < 0.000001,
      )
      if j > 0 {
        for k in 0..<=20 {
          let mid = frame.inverse().point(c.at(k.to_double() / 20))
          sheet_close(mid.sub(@solid.v(20, 15, 10)).length(), 4)
        }
      }
    }
  }
  let bottom = catalog.faces.filter(k => k.owners == [["plate/bottom"]])[0]
  let wrong = b.trim_source("p", bottom)
  assert_true((Some(wrong.select(src.slots[1][0])) catch { _ => None }) is None)
}
