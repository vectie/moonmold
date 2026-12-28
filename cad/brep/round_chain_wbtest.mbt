///|
test "three variable edge rounds share a tangent corner after a support moves" {
  let p = block("box", 24, 15, 8)
  let z = edge_named(p, "box/front", "box/right")
  let y = edge_named(p, "box/top", "box/right")
  let x = edge_named(p, "box/front", "box/top")
  let a = p.edit("vertical", z, VaryRadius(1, 1.5, 1))
  let pair = a.edit("across", y, VaryRadius(1, 1.75, 1))
  let all = pair.edit("along", x, VaryRadius(1, 2, 1))
  for solid in [all, all.edit("grow", pick_named(all, "box/right"), Offset(6))] {
    let b = solid.body()
    b.validate()
    assert_eq(b.faces.filter(f => f.surface is Spline(_)).length(), 3)
    assert_eq(b.faces.filter(f => f.surface is Sphere(_, _)).length(), 1)
    assert_eq(b.mesh(density=24).topology().orientation_errors, 0)
  }
}

///|
fn verify_round_tangency(b : Body, spheres : Int32) -> Unit raise {
  let mut count = 0
  for edge in b.edges {
    let a = b.patch(b.faces[edge.faces[0]])
    let c = b.patch(b.faces[edge.faces[1]])
    if !(a.surface is Sphere(_, _) || c.surface is Sphere(_, _)) {
      continue
    }
    count += 1
    for i in 0..<=32 {
      let p = edge.curve.at(i.to_double() / 32)
      for surface in [a.surface, c.surface] {
        if surface is Sphere(frame, _) {
          assert_true(p.sub(frame.origin).dot(frame.x) < 0)
        }
      }
      assert_true(a.outward(p).sub(c.outward(p)).length() < 1.0e-8)
    }
  }
  assert_eq(count, 3 * spheres)
}

///|
test "a mixed corner keeps cylinder identity, circular sections and shared normals in either order" {
  let p = block("box", 24, 15, 8)
  let z = edge_named(p, "box/front", "box/right")
  let y = edge_named(p, "box/top", "box/right")
  let x = edge_named(p, "box/front", "box/top")
  let varying = Edit::VaryRadius(1, 2, 1)
  let a = p.edit("along", x, varying).edit("flat", z, Fillet(1, [y]))
  let b = p.edit("flat", z, Fillet(1, [y])).edit("along", x, varying)
  let c = p
    .edit("z", z, Fillet(1, []))
    .edit("along", x, varying)
    .edit("y", y, Fillet(1, []))
  let d = p
    .edit("along", x, varying)
    .edit("z", z, Fillet(1, []))
    .edit("y", y, Fillet(1, []))
  let squared = 1.0 + 8.0 / 7 + 764.0 / 1715
  for part in [a, b, c, d] {
    let body = part.body()
    verify_round_tangency(body, 1)
    assert_eq(body.faces.filter(f => f.surface is Cylinder(_, _)).length(), 2)
    guard body.faces.filter(f => f.surface is Spline(_)) is [face] &&
      face.surface is Spline(s) else {
      fail("expected one variable strip")
    }
    let section = s.transpose().iso(0.5)
    for t in [0.0, 0.15, 0.5, 0.89, 1] {
      assert_true((section.at(t).curvature() - 0.5).abs() < 1.0e-9)
    }
    edit_volume(
      part,
      2880.0 - (1 - @math.PI / 4) * (23 * squared + 21) - (1 - @math.PI / 6),
    )
    edit_volume(
      part.edit("wide", pick_named(part, "box/right"), Offset(6)),
      3600.0 - (1 - @math.PI / 4) * (29 * squared + 21) - (1 - @math.PI / 6),
    )
  }
}

///|
test "two corners share opposite ends of a variable strip with different radii" {
  let p = block("box", 24, 15, 8)
  let x = edge_named(p, "box/front", "box/top")
  let edge = p.body().edges[p.body().locate("instance", x)]
  let first = if edge.curve.at(0).x < 12 { "left" } else { "right" }
  let mut part = p.edit("long", x, VaryRadius(1, 2.5, 2))
  for side in ["left", "right"] {
    let r = if side == first { 1.0 } else { 2.0 }
    let key = "box/" + side
    for wall in ["front", "top"] {
      let k = edge_named(part, key, "box/" + wall)
      part = part.edit(side + wall, k, VaryRadius(r, r + 0.35, r))
    }
  }
  let b = part.body()
  verify_round_tangency(b, 2)
  for face in b.faces {
    if face.sources == ["long/edge/0"] && face.surface is Spline(s) {
      for (t, r) in [(0.0, 1.0), (0.5, 2.5), (1, 2)] {
        assert_true(
          (s.transpose().iso(t).at(0.8).curvature() * r - 1).abs() < 1.0e-9,
        )
      }
    }
  }
  edit_volume(part, b.properties().volume_mm3)
}

///|
test "incompatible or colliding round profiles leave the previous edit intact" {
  let p = block("box", 24, 15, 8)
  let x = edge_named(p, "box/front", "box/top")
  let z = edge_named(p, "box/front", "box/right")
  let a = p.edit("along", x, VaryRadius(1, 2, 1))
  let prior = Json(a.body())
  for
    change in [
      Edit::VaryRadius(2, 3, 2),
      VaryRadius(1, 7, 1),
      VaryRadius(1, 0, 1),
      Fillet(2, []),
    ] {
    assert_true((Some(a.edit("other", z, change)) catch { _ => None }) is None)
    assert_eq(Json(a.body()), prior)
  }
  let opposite = edge_named(p, "box/front", "box/bottom")
  assert_true(
    (Some(a.edit("too close", opposite, VaryRadius(1, 6, 1))) catch {
      _ => None
    })
    is None,
  )
}

///|
// With unit end radii and a symmetric midpoint increment d, a
// doubly-clamped half-span has radius 1 + d(3x²-2x³). Its mean
// square is 1 + d + 13d²/35. The eight corner cubes are disjoint.
test "all twelve rounds survive a rigid placement, with independently checked volume" {
  let stock = block("case", 24, 15, 8)
  let keys = stock.body().catalog("part").edges
  let mut expected = 2880.0 - 8 * (1 - @math.PI / 6)
  let mut current = stock
  for i, key in keys {
    let d = 0.2 + i.to_double() * 0.05
    let length = stock.body().edges[i].curve.derivative(0).length()
    expected -= (length - 2) * (1 - @math.PI / 4) * (1 + d + 13 * d * d / 35)
    current = current.edit(
      "round" + i.to_string(),
      key,
      VaryRadius(1, 1 + d, 1),
    )
  }
  let frame = @solid.ry(29).then(@solid.translation(v(-7, 19, -12)))
  let mut other = stock.transform(frame)
  for i, key in keys.rev() {
    let k = 11 - i
    other = other.edit(
      "round" + k.to_string(),
      key,
      VaryRadius(1, 1.2 + k.to_double() * 0.05, 1),
    )
  }
  for part in [current, other] {
    let body = part.body()
    assert_eq(body.faces.length(), 26)
    verify_round_tangency(body, 8)
    edit_volume(part, expected)
  }
}

///|
test "changing the bore diameter on a finished plate permits another edge at the same corner" {
  let drill = frustum("hole", 2, 2, 10).transform(
    @solid.translation(v(9, 7.5, -1)),
  )
  let p = block("box", 24, 15, 8).combine(drill, Cut)
  let z = edge_named(p, "box/front", "box/right")
  let y = edge_named(p, "box/top", "box/right")
  let x = edge_named(p, "box/front", "box/top")
  let a = p.edit("vertical", z, VaryRadius(1, 1.5, 1))
  let pair = a.edit("across", y, VaryRadius(1, 1.75, 1))
  let key = pick_named(pair, "hole/barrel/0")
  let revised = pair.edit("enlarge", key, Diameter(6))
  let complete = revised.edit("along", x, VaryRadius(1, 2, 1))
  let original = pair.edit("along", x, VaryRadius(1, 2, 1))
  verify_round_tangency(complete.body(), 1)
  edit_volume(complete, original.body().properties().volume_mm3 - 40 * @math.PI)
  assert_true(
    (Some(complete.edit("collide", key, Diameter(12))) catch { _ => None })
    is None,
  )
}
