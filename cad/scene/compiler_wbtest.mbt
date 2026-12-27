///|
fn compiled(forms : Array[Form], old : Generation?) -> Generation raise {
  let p = Program::new()
  let ids = forms.mapi((i, s) => p.lower(s, "part-" + i.to_string(), 0))
  p.run(ids, old)
}

///|
fn drill(diameter : Double, x : Double) -> Form {
  Move(
    @solid.v(x, 0, 0),
    Cut(Box(40, 30, 6), [
      Move(@solid.v(10, 10, -1), Cylinder(diameter, diameter, 8, 32)),
    ]),
  )
}

///|
fn same_outputs(warm : Generation, forms : Array[Form]) -> Unit raise {
  let cold = compiled(forms, None)
  for i, _ in forms {
    let a = warm.surface(i, "warm")
    let b = cold.surface(i, "cold")
    assert_eq(a.mesh.stl(), b.mesh.stl())
    assert_eq(a.volume, b.volume)
    assert_eq(Json(a.topology), Json(b.topology))
  }
}

///|
test "shared stock and tools, changed diameter, placement, order and removal" {
  let first = [drill(4, 50), drill(4, 100), drill(4, 150)]
  let a = compiled(first, None)
  assert_eq(a.built, 7)
  assert_eq(a.program.visits, 15)
  assert_eq(a.program.shared, 8)
  same_outputs(a, first)
  let next = [drill(6, 50), drill(4, 150), drill(4, 100)]
  let b = compiled(next, Some(a))
  assert_eq(b.built, 4)
  assert_eq(b.reused, 6)
  assert_eq(b.surfaces.length(), 2)
  same_outputs(b, next)
  let c = compiled([drill(4, 100)], Some(b))
  assert_eq(c.built, 0)
  assert_eq(c.reused, 5)
  assert_eq(c.program.ops.length(), 5)
  let d = compiled([drill(4, 200)], Some(c))
  assert_eq(d.built, 1)
  same_outputs(d, [drill(4, 200)])
  println(Json([a.stats(), b.stats(), c.stats(), d.stats()]).stringify())
}

///|
test "hundred occurrences share one local result, not assembly placement" {
  let items = Array::makei(100, i => drill(4, (i + 1).to_double() * 50))
  let warm = compiled(items, None)
  assert_eq(warm.built, 104)
  assert_eq(warm.program.visits, 500)
  let reversed = compiled(items.rev(), Some(warm))
  assert_eq(reversed.built, 0)
  assert_eq(reversed.reused, 104)
  same_outputs(reversed, items.rev())
}

///|
test "validated dead cutter, unchanged outputs and rejection of invalid dead branches" {
  let base : Form = Box(4, 3, 2)
  let none : Form = Cut(Move(@solid.v(0, 0, 0), base), [
    Move(@solid.v(30, 0, 0), Box(2, 1, 1)),
  ])
  let g = compiled([none], None)
  assert_eq(g.built, 1)
  assert_eq(g.dead, 2)
  assert_eq(g.program.folded, 2)
  assert_true((g.surface(0, "result").volume - 24).abs() < 1.0e-10)
  assert_eq(compiled([base], Some(g)).built, 0)
  let real = compiled([Cut(base, [Box(1, 1, 1)])], Some(g))
  assert_true((real.surface(0, "real").volume - 23).abs() < 1.0e-9)
  let invalid = Cut(base, [Move(@solid.v(30, 0, 0), Box(0, 1, 1))])
  let why = try {
    ignore(compiled([invalid], Some(g)))
    ""
  } catch {
    e => e.to_string()
  }
  assert_true(why.contains("part-0/cut[0]/move: invalid box"))
  let repeated : Form = Join(Array::make(100, Join(Array::make(60, base))))
  assert_true(
    try {
      ignore(compiled([repeated], None))
      false
    } catch {
      _ => true
    },
  )
}

///|
test "every instruction invalidates on its value and preserves ordered operands" {
  let p = [
    @solid.v(0, 0, 0),
    @solid.v(2, 0, 0),
    @solid.v(2, 3, 0),
    @solid.v(0, 3, 0),
  ]
  let q = p.map(v => v.add(@solid.v(0, 0, 4)))
  let forms : Array[Form] = [
    Transform(@solid.rz(45), Rounded(5, 4, 2, 1, 16)),
    Loft(p, q),
    Blend(p, q),
    Revolve(p, 270, 24),
    Sweep(p, [@solid.v(0, 0, 0), @solid.v(0, 0, 5)]),
    Common(Box(2, 2, 2), Box(3, 1, 1)),
    Join([Box(2, 2, 2), Move(@solid.v(5, 0, 0), Box(1, 1, 2))]),
  ]
  let a = compiled(forms, None)
  let b = compiled(forms.rev(), Some(a))
  assert_eq(b.built, 0)
  same_outputs(b, forms.rev())
  let changed = compiled(
    [Common(Box(3, 1, 1), Box(2, 2, 2)), Revolve(p, 270, 32)],
    Some(b),
  )
  assert_eq(changed.built, 2)
}

///|
test "analytic generation ignores quality, resolves scoped repeats, and matches cold evaluation" {
  fn part(id : String, n : Int32, h : Double) -> Form {
    Feature(id, Cylinder(6, 6, h, n))
  }
  let a = compiled([part("A", 12, 5), part("B", 12, 5)], None)
  let b = compiled([part("B", 128, 5), part("A", 128, 5)], Some(a))
  assert_eq(b.exact.executed, 0)
  assert_eq(b.exact.reused, 3)
  let x = a.surface(0, "first")
  let y = b.surface(1, "second")
  assert_true(x.mesh.triangles.length() != y.mesh.triangles.length())
  assert_eq(x.volume, y.volume)
  assert_true((x.volume - 45 * @math.PI).abs() < 1.0e-9)
  let ca = a.exact.boundary(0).catalog("object")
  let cb = b.exact.boundary(1).catalog("object")
  let other = b.exact.boundary(0).catalog("object")
  for key in ca.faces {
    ignore(cb.resolve(key))
    assert_true(
      try {
        ignore(other.resolve(key))
        false
      } catch {
        _ => true
      },
    )
  }
  same_outputs(b, [part("B", 128, 5), part("A", 128, 5)])
}

///|
test "named cutter references survive insertion, CSE, regeneration and cold reorder" {
  fn cutter(name : String, x : Double, d : Double, n : Int32) -> Form {
    Move(@solid.v(x, 10, -1), Feature(name, Cylinder(d, d, 8, n)))
  }
  let blank : Form = Feature("stock", Box(50, 20, 6))
  let a = cutter("one", 8, 4, 16)
  let b = cutter("two", 24, 4, 16)
  let first = compiled([Cut(blank, [a, b])], None)
  let old = first.exact.boundary(0)
  let refs = old.catalog("bracket")
  let key = refs.faces.filter(k => k.owners == [["one/barrel/0"]])[0]
  let edge = refs.edges.filter(k => {
      k.owners.contains(["one/barrel/0"]) && k.owners.contains(["stock/top"])
    })[0]
  let scene = [
    Cut(blank, [b, cutter("three", 40, 4, 32), cutter("one", 8, 6, 48)]),
  ]
  let warm = compiled(scene, Some(first))
  same_outputs(warm, scene)
  let next = compiled(scene, None).exact.boundary(0)
  let catalog = next.catalog("bracket")
  assert_eq(next.faces[catalog.resolve(key)].sources, ["one/barrel/0"])
  let i = catalog.resolve(edge)
  assert_true(
    (next.edges[i].curve.at(0).sub(@solid.v(8, 10, 6)).length() - 3).abs() <
    1.0e-7,
  )
  assert_true(
    old
    .history(next, "bracket")
    .any(e => e.reference == key && e.change == Modified),
  )
  let no_hole = compiled([Cut(blank, [b])], Some(warm)).exact.boundary(0)
  assert_true(
    old
    .history(no_hole, "bracket")
    .any(e => e.reference == key && e.change == Deleted),
  )
  let low = compiled([Cut(blank, [a, b])], Some(first))
  let high = compiled([Cut(blank, [cutter("one", 8, 4, 128), b])], Some(low))
  assert_eq(high.exact.executed, 0)
  assert_eq(Json(high.exact.boundary(0)), Json(old))
}
