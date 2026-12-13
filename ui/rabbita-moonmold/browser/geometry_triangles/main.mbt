///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  opt,
  call,
  invoke,
  lookup,
  truthy,
  number,
  same,
  combine,
  obj,
  sequence,
  entries,
  spread,
  fallback,
  then_value,
  absent,
}

///|
let sub : Ref[V] = Ref(undef())

///|
let dot : Ref[V] = Ref(undef())

///|
let cross : Ref[V] = Ref(undef())

///|
let at : Ref[V] = Ref(undef())

///|
let clamp : Ref[V] = Ref(undef())

///|
let edges : Ref[V] = Ref(undef())

///|
let distance : Ref[V] = Ref(undef())

///|
fn plane(triangle : V) -> V {
  let group_657 : V = triangle
  let a : V = opt(group_657, "0")
  let b : V = opt(group_657, "1")
  let c : V = opt(group_657, "2")
  let ab : V = invoke(sub.val, [b, a])
  let ac : V = invoke(sub.val, [c, a])
  let scale : V = call(global_value("Math"), "max", [
    call(
      global_value("Math"),
      "hypot",
      spread([v(call(global_value("Array"), "from", [ab]))]).cast(),
    ),
    call(
      global_value("Math"),
      "hypot",
      spread([v(call(global_value("Array"), "from", [ac]))]).cast(),
    ),
  ])
  if truthy(v(!truthy(scale))) {
    return absent
  }
  let u : V = call(ab, "map", [
    v(fn(n : V) -> V { return v(number(n) / number(scale)) }),
  ])
  let v_value : V = call(ac, "map", [
    v(fn(n : V) -> V { return v(number(n) / number(scale)) }),
  ])
  let normal : V = invoke(cross.val, [u, v_value])
  let length : V = call(
    global_value("Math"),
    "hypot",
    spread([v(call(global_value("Array"), "from", [normal]))]).cast(),
  )
  if truthy(v(!truthy(length))) {
    return absent
  }
  return obj([
    ("origin", a),
    ("u", u),
    ("v", v_value),
    ("scale", scale),
    (
      "normal",
      call(normal, "map", [
        v(fn(n : V) -> V { return v(number(n) / number(length)) }),
      ]),
    ),
  ])
}

///|
fn inside(point : V, p : V) -> V {
  let w : V = call(invoke(sub.val, [point, prop(p, "origin")]), "map", [
    v(fn(n : V) -> V { return v(number(n) / number(prop(p, "scale"))) }),
  ])
  return then_value(
    then_value(
      v(
        number(
          invoke(dot.val, [
            invoke(cross.val, [prop(p, "u"), w]),
            prop(p, "normal"),
          ]),
        ) >=
        0.0,
      ),
      () => {
        v(
          number(
            invoke(dot.val, [
              invoke(cross.val, [w, prop(p, "v")]),
              prop(p, "normal"),
            ]),
          ) >=
          0.0,
        )
      },
    ),
    () => {
      v(
        number(
          invoke(dot.val, [
            invoke(cross.val, [
              invoke(sub.val, [prop(p, "v"), prop(p, "u")]),
              invoke(sub.val, [w, prop(p, "u")]),
            ]),
            prop(p, "normal"),
          ]),
        ) >=
        0.0,
      )
    },
  )
}

///|
fn closest_segment(point : V, a : V, b : V) -> V {
  let d : V = invoke(sub.val, [b, a])
  let length : V = invoke(dot.val, [d, d])
  return if truthy(length) {
    invoke(at.val, [
      a,
      d,
      invoke(clamp.val, [
        v(
          number(invoke(dot.val, [invoke(sub.val, [point, a]), d])) /
          number(length),
        ),
      ]),
    ])
  } else {
    sequence(spread([v(call(global_value("Array"), "from", [a]))]).cast())
  }
}

///|
fn closest_triangle(point : V, triangle : V, p : V) -> V {
  if truthy(p) {
    let projected : V = invoke(at.val, [
      point,
      prop(p, "normal"),
      v(
        -number(
          invoke(dot.val, [
            invoke(sub.val, [point, prop(p, "origin")]),
            prop(p, "normal"),
          ]),
        ),
      ),
    ])
    if truthy(inside(projected, p)) {
      return projected
    }
  }
  let mut best : V = absent
  let mut minimum : V = global_value("Infinity")
  for element_1709 in entries(invoke(edges.val, [triangle])) {
    let group_1709 : V = element_1709
    let a : V = opt(group_1709, "0")
    let b : V = opt(group_1709, "1")
    let candidate : V = closest_segment(point, a, b)
    let d : V = invoke(distance.val, [point, candidate])
    if truthy(v(number(d) < number(minimum))) {
      ({
        best = candidate
        best
      })
      |> ignore
      ({
        minimum = d
        minimum
      })
      |> ignore
    }
  }
  return best
}

///|
fn edge_intersection(a : V, b : V, p : V) -> V {
  if truthy(v(!truthy(p))) {
    return absent
  }
  let d : V = invoke(sub.val, [b, a])
  let denominator : V = invoke(dot.val, [d, prop(p, "normal")])
  if truthy(v(same(denominator, v(0)))) {
    return absent
  }
  let t : V = v(
    number(
      invoke(dot.val, [
        invoke(sub.val, [prop(p, "origin"), a]),
        prop(p, "normal"),
      ]),
    ) /
    number(denominator),
  )
  if truthy(fallback(v(number(t) < 0.0), () => v(number(t) > 1.0))) {
    return absent
  }
  let point : V = invoke(at.val, [a, d, t])
  return if truthy(inside(point, p)) { point } else { absent }
}

///|
fn segment_pair(a : V, b : V, c : V, d : V) -> V {
  let u : V = invoke(sub.val, [b, a])
  let v_value : V = invoke(sub.val, [d, c])
  let w : V = invoke(sub.val, [a, c])
  let aa : V = invoke(dot.val, [u, u])
  let bb : V = invoke(dot.val, [u, v_value])
  let cc : V = invoke(dot.val, [v_value, v_value])
  let dd : V = invoke(dot.val, [u, w])
  let ee : V = invoke(dot.val, [v_value, w])
  if truthy(v(!truthy(aa))) {
    return sequence([
      sequence(spread([v(call(global_value("Array"), "from", [a]))]).cast()),
      closest_segment(a, c, d),
    ])
  }
  if truthy(v(!truthy(cc))) {
    return sequence([
      closest_segment(c, a, b),
      sequence(spread([v(call(global_value("Array"), "from", [c]))]).cast()),
    ])
  }
  let determinant : V = v(number(aa) * number(cc) - number(bb) * number(bb))
  let mut s : V = if truthy(v(number(determinant) > 0.0)) {
    invoke(clamp.val, [
      v(
        (number(bb) * number(ee) - number(cc) * number(dd)) /
        number(determinant),
      ),
    ])
  } else {
    v(0)
  }
  let mut t : V = v(number(combine(v(number(bb) * number(s)), ee)) / number(cc))
  if truthy(v(number(t) < 0.0)) {
    ({
      t = v(0)
      t
    })
    |> ignore
    ({
      s = invoke(clamp.val, [v(-number(dd) / number(aa))])
      s
    })
    |> ignore
  } else if truthy(v(number(t) > 1.0)) {
    ({
      t = v(1)
      t
    })
    |> ignore
    ({
      s = invoke(clamp.val, [v((number(bb) - number(dd)) / number(aa))])
      s
    })
    |> ignore
  }
  return sequence([invoke(at.val, [a, u, s]), invoke(at.val, [c, v_value, t])])
}

///|
fn triangle_pair(a : V, b : V) -> V {
  let pa : V = plane(a)
  let pb : V = plane(b)
  for element_3066 in entries(invoke(edges.val, [a])) {
    let group_3066 : V = element_3066
    let x : V = opt(group_3066, "0")
    let y : V = opt(group_3066, "1")
    let point : V = edge_intersection(x, y, pb)
    if truthy(point) {
      return obj([
        ("a", point),
        (
          "b",
          sequence(
            spread([v(call(global_value("Array"), "from", [point]))]).cast(),
          ),
        ),
        ("distance", v(0)),
      ])
    }
  }
  for element_3215 in entries(invoke(edges.val, [b])) {
    let group_3215 : V = element_3215
    let x : V = opt(group_3215, "0")
    let y : V = opt(group_3215, "1")
    let point : V = edge_intersection(x, y, pa)
    if truthy(point) {
      return obj([
        ("a", point),
        (
          "b",
          sequence(
            spread([v(call(global_value("Array"), "from", [point]))]).cast(),
          ),
        ),
        ("distance", v(0)),
      ])
    }
  }
  let mut best : V = obj([("distance", global_value("Infinity"))])
  let consider : V = v(fn(x : V, y : V) -> V {
    let d : V = invoke(distance.val, [x, y])
    if truthy(v(number(d) < number(prop(best, "distance")))) {
      ({
        best = obj([("a", x), ("b", y), ("distance", d)])
        best
      })
      |> ignore
    }
    undef()
  })
  for point in entries(a) {
    invoke(consider, [
      sequence(spread([v(call(global_value("Array"), "from", [point]))]).cast()),
      closest_triangle(point, b, pb),
    ])
    |> ignore
  }
  for point in entries(b) {
    invoke(consider, [
      closest_triangle(point, a, pa),
      sequence(spread([v(call(global_value("Array"), "from", [point]))]).cast()),
    ])
    |> ignore
  }
  for element_3686 in entries(invoke(edges.val, [a])) {
    let group_3686 : V = element_3686
    let a0 : V = opt(group_3686, "0")
    let a1 : V = opt(group_3686, "1")
    for element_3723 in entries(invoke(edges.val, [b])) {
      let group_3723 : V = element_3723
      let b0 : V = opt(group_3723, "0")
      let b1 : V = opt(group_3723, "1")
      invoke(
        consider,
        spread([
          v(call(global_value("Array"), "from", [segment_pair(a0, a1, b0, b1)])),
        ]).cast(),
      )
      |> ignore
    }
  }
  return best
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  sub.val = v(fn(a : V, b : V) -> V {
    return call(a, "map", [
      v(fn(n : V, i : V) -> V { return v(number(n) - number(lookup(b, i))) }),
    ])
  })
  dot.val = v(fn(a : V, b : V) -> V {
    return call(a, "reduce", [
      v(fn(sum : V, n : V, i : V) -> V {
        return combine(sum, v(number(n) * number(lookup(b, i))))
      }),
      v(0),
    ])
  })
  cross.val = v(fn(a : V, b : V) -> V {
    return sequence([
      v(
        number(lookup(a, v(1))) * number(lookup(b, v(2))) -
        number(lookup(a, v(2))) * number(lookup(b, v(1))),
      ),
      v(
        number(lookup(a, v(2))) * number(lookup(b, v(0))) -
        number(lookup(a, v(0))) * number(lookup(b, v(2))),
      ),
      v(
        number(lookup(a, v(0))) * number(lookup(b, v(1))) -
        number(lookup(a, v(1))) * number(lookup(b, v(0))),
      ),
    ])
  })
  at.val = v(fn(a : V, d : V, t : V) -> V {
    return call(a, "map", [
      v(fn(n : V, i : V) -> V {
        return combine(n, v(number(lookup(d, i)) * number(t)))
      }),
    ])
  })
  clamp.val = v(fn(n : V) -> V {
    return call(global_value("Math"), "max", [
      v(0),
      call(global_value("Math"), "min", [v(1), n]),
    ])
  })
  edges.val = v(fn(t : V) -> V {
    return sequence([
      sequence([lookup(t, v(0)), lookup(t, v(1))]),
      sequence([lookup(t, v(1)), lookup(t, v(2))]),
      sequence([lookup(t, v(2)), lookup(t, v(0))]),
    ])
  })
  distance.val = v(fn(a : V, b : V) -> V {
    return call(
      global_value("Math"),
      "hypot",
      spread([v(call(global_value("Array"), "from", [invoke(sub.val, [a, b])]))]).cast(),
    )
  })
  obj([("trianglePair", v(triangle_pair))])
}
