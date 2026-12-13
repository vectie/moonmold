///|
using @host {
  type V,
  v,
  prop,
  global_value,
  opt,
  call,
  lookup,
  truthy,
  number,
  same,
  combine,
  obj,
  sequence,
}

///|
fn rotate_reference_point(point : V, rotation_deg : V) -> V {
  let angles : V = call(rotation_deg, "map", [
    v(fn(n : V) -> V {
      return v(
        number(n).mod(360.0) * number(prop(global_value("Math"), "PI")) / 180.0,
      )
    }),
  ])
  let group_280 : V = point
  let mut x : V = opt(group_280, "0")
  let mut y : V = opt(group_280, "1")
  let mut z : V = opt(group_280, "2")
  let mut c : V = call(global_value("Math"), "cos", [lookup(angles, v(0))])
  let mut s : V = call(global_value("Math"), "sin", [lookup(angles, v(0))])
  ({
    let assigned = sequence([
      v(number(y) * number(c) - number(z) * number(s)),
      combine(v(number(y) * number(s)), v(number(z) * number(c))),
    ])
    ({
      y = prop(assigned, "0")
      y
    })
    |> ignore
    ({
      z = prop(assigned, "1")
      z
    })
    |> ignore
    assigned
  })
  |> ignore
  ({
    c = call(global_value("Math"), "cos", [lookup(angles, v(1))])
    c
  })
  |> ignore
  ({
    s = call(global_value("Math"), "sin", [lookup(angles, v(1))])
    s
  })
  |> ignore
  ({
    let assigned = sequence([
      combine(v(number(x) * number(c)), v(number(z) * number(s))),
      combine(v(-number(x) * number(s)), v(number(z) * number(c))),
    ])
    ({
      x = prop(assigned, "0")
      x
    })
    |> ignore
    ({
      z = prop(assigned, "1")
      z
    })
    |> ignore
    assigned
  })
  |> ignore
  ({
    c = call(global_value("Math"), "cos", [lookup(angles, v(2))])
    c
  })
  |> ignore
  ({
    s = call(global_value("Math"), "sin", [lookup(angles, v(2))])
    s
  })
  |> ignore
  return sequence([
    v(number(x) * number(c) - number(y) * number(s)),
    combine(v(number(x) * number(s)), v(number(y) * number(c))),
    z,
  ])
}

///|
fn compose_reference_rotations(existing : V, delta : V) -> V {
  let columns : V = call(
    sequence([
      sequence([v(1), v(0), v(0)]),
      sequence([v(0), v(1), v(0)]),
      sequence([v(0), v(0), v(1)]),
    ]),
    "map",
    [
      v(fn(p : V) -> V {
        return rotate_reference_point(
          rotate_reference_point(p, existing),
          delta,
        )
      }),
    ],
  )
  let m : V = call(sequence([v(0), v(1), v(2)]), "map", [
    v(fn(i : V) -> V {
      return call(columns, "map", [v(fn(p : V) -> V { return lookup(p, i) })])
    }),
  ])
  return reference_rotation_from_matrix(m)
}

///|
fn reference_rotation_from_matrix(m : V) -> V {
  let horizontal : V = call(global_value("Math"), "hypot", [
    lookup(lookup(m, v(0)), v(0)),
    lookup(lookup(m, v(1)), v(0)),
  ])
  let y : V = call(global_value("Math"), "atan2", [
    v(-number(lookup(lookup(m, v(2)), v(0)))),
    horizontal,
  ])
  let z : V = if truthy(
      v(
        number(horizontal) >
        4.0 * number(prop(global_value("Number"), "EPSILON")),
      ),
    ) {
    call(global_value("Math"), "atan2", [
      lookup(lookup(m, v(1)), v(0)),
      lookup(lookup(m, v(0)), v(0)),
    ])
  } else {
    v(0)
  }
  let c : V = call(global_value("Math"), "cos", [z])
  let s : V = call(global_value("Math"), "sin", [z])
  let x : V = call(global_value("Math"), "atan2", [
    v(
      number(s) * number(lookup(lookup(m, v(0)), v(2))) -
      number(c) * number(lookup(lookup(m, v(1)), v(2))),
    ),
    v(
      number(c) * number(lookup(lookup(m, v(1)), v(1))) -
      number(s) * number(lookup(lookup(m, v(0)), v(1))),
    ),
  ])
  return call(sequence([x, y, z]), "map", [
    v(fn(n : V) -> V {
      return if truthy(v(same(n, v(0)))) {
        v(0)
      } else {
        v(number(n) * 180.0 / number(prop(global_value("Math"), "PI")))
      }
    }),
  ])
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  obj([
    ("rotateReferencePoint", v(rotate_reference_point)),
    ("composeReferenceRotations", v(compose_reference_rotations)),
    ("referenceRotationFromMatrix", v(reference_rotation_from_matrix)),
  ])
}
