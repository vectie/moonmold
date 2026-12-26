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
  put,
  lookup,
  truthy,
  string,
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  spread,
  fallback,
  coalesce,
  then_value,
  default_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let axes : Ref[V] = Ref(undef())

///|
let dot : Ref[V] = Ref(undef())

///|
let sub : Ref[V] = Ref(undef())

///|
let cross : Ref[V] = Ref(undef())

///|
let snap : Ref[V] = Ref(undef())

///|
fn coordinates(camera : V, prepared : V, w : V, h : V) -> V {
  let group_675 : V = coalesce(prepared, () => {
    obj([("center", sequence([v(0), v(0), v(0)])), ("span", v(150))])
  })
  let center : V = prop(group_675, "center")
  let span : V = prop(group_675, "span")
  let group_748 : V = call(camera, "matrices", [v(number(w) / number(h))])
  let v_value : V = prop(group_748, "view")
  let p : V = prop(group_748, "projection")
  let group_809 : V = call(sequence([v(0), v(1), v(2)]), "map", [
    v(fn(k : V) -> V {
      return sequence([
        lookup(v_value, k),
        v(-number(lookup(v_value, combine(k, v(8))))),
        lookup(v_value, combine(k, v(4))),
      ])
    }),
  ])
  let x : V = opt(group_809, "0")
  let y : V = opt(group_809, "1")
  let z : V = opt(group_809, "2")
  let det : V = invoke(dot.val, [x, invoke(cross.val, [y, z])])
  let group_1046 : V = call(
    sequence([
      invoke(cross.val, [y, z]),
      invoke(cross.val, [z, x]),
      invoke(cross.val, [x, y]),
    ]),
    "map",
    [
      v(fn(a : V) -> V {
        return call(a, "map", [
          v(fn(n : V) -> V { return v(number(n) / number(det)) }),
        ])
      }),
    ],
  )
  let u_axis : V = opt(group_1046, "0")
  let v_axis : V = opt(group_1046, "1")
  let w_axis : V = opt(group_1046, "2")
  let eye : V = call(center, "map", [
    v(fn(n : V, k : V) -> V {
      return v(
        number(n) -
        number(
          combine(
            combine(
              v(number(lookup(v_value, v(12))) * number(lookup(u_axis, k))),
              v(number(lookup(v_value, v(13))) * number(lookup(v_axis, k))),
            ),
            v(number(lookup(v_value, v(14))) * number(lookup(w_axis, k))),
          ),
        ) *
        number(span) /
        2.0,
      )
    }),
  ])
  let f : V = v(number(lookup(p, v(5))) * number(h) / 2.0)
  fn screen(point : V) -> V {
    let a : V = invoke(sub.val, [point, eye])
    let d : V = v(-number(invoke(dot.val, [a, z])))
    return if truthy(v(number(d) > number(span) * 0.0025)) {
      sequence([
        combine(
          v(number(w) / 2.0),
          v(number(invoke(dot.val, [a, x])) * number(f) / number(d)),
        ),
        v(
          number(h) / 2.0 -
          number(invoke(dot.val, [a, y])) * number(f) / number(d),
        ),
      ])
    } else {
      absent
    }
  }
  let ray : V = v(fn(arg_0 : V) -> V {
    let group_1517 : V = arg_0
    let u : V = opt(group_1517, "0")
    let t : V = opt(group_1517, "1")
    return call(w_axis, "map", [
      v(fn(n : V, k : V) -> V {
        return combine(
          v(-number(n)),
          v(
            number(
              combine(
                v((number(u) - number(w) / 2.0) * number(lookup(u_axis, k))),
                v((number(h) / 2.0 - number(t)) * number(lookup(v_axis, k))),
              ),
            ) /
            number(f),
          ),
        )
      }),
    ])
  })
  fn plane(pixel : V, arg_1 : V) -> V {
    let level : V = default_value(arg_1, () => v(0))
    let dir : V = invoke(ray, [pixel])
    if truthy(
        v(
          number(call(global_value("Math"), "abs", [lookup(dir, v(2))])) <
          0.00001,
        ),
      ) {
      return undef()
    }
    let t : V = v(
      (number(level) - number(lookup(eye, v(2)))) / number(lookup(dir, v(2))),
    )
    if truthy(
        then_value(v(number(t) > 0.0), () => v(number(t) < 50.0 * number(span))),
      ) {
      return call(eye, "map", [
        v(fn(n : V, k : V) -> V {
          return combine(n, v(number(t) * number(lookup(dir, k))))
        }),
      ])
    }
    undef()
  }
  fn along(pixel : V, base : V, k : V) -> V {
    let a : V = screen(base)
    let b : V = screen(
      call(base, "map", [
        v(fn(v_value : V, i : V) -> V {
          return combine(
            v_value,
            if truthy(v(same(i, k))) {
              v(number(span) * 0.05)
            } else {
              v(0)
            },
          )
        }),
      ]),
    )
    if truthy(
        fallback(fallback(v(!truthy(a)), () => v(!truthy(b))), () => {
          v(
            number(
              call(
                global_value("Math"),
                "hypot",
                spread([
                  v(
                    call(global_value("Array"), "from", [
                      invoke(sub.val, [a, b]),
                    ]),
                  ),
                ]).cast(),
              ),
            ) <
            2.0,
          )
        }),
      ) {
      return undef()
    }
    let r : V = invoke(ray, [pixel])
    let q : V = invoke(sub.val, [base, eye])
    let denom : V = v(
      number(invoke(dot.val, [r, r])) -
      number(lookup(r, k)) * number(lookup(r, k)),
    )
    if truthy(v(number(denom) > 1.0e-8)) {
      return v(
        (
          number(lookup(r, k)) * number(invoke(dot.val, [q, r])) -
          number(lookup(q, k)) * number(invoke(dot.val, [r, r]))
        ) /
        number(denom),
      )
    }
    undef()
  }
  return obj([
    ("screen", v(screen)),
    ("plane", v(plane)),
    ("ray", ray),
    ("eye", eye),
    ("along", v(along)),
    ("span", span),
  ])
}

///|
fn intersects(part : V, eye : V, dir : V) -> V {
  let group_2380 : V = invoke(
    prop(prop(api_bindings, "dependency_0"), "bounds"),
    [part],
  )
  let lo : V = prop(group_2380, "lo")
  let hi : V = prop(group_2380, "hi")
  let mut near : V = v(0)
  let mut far : V = global_value("Infinity")
  for k = v(0); truthy(v(number(k) < 3.0)); k = v(number(k) + 1.0) {
    if truthy(v(same(lookup(dir, k), v(0)))) {
      if truthy(
          fallback(v(number(lookup(eye, k)) < number(lookup(lo, k))), () => {
            v(number(lookup(eye, k)) > number(lookup(hi, k)))
          }),
        ) {
        return v(false)
      }
      continue
    }
    let a : V = v(
      (number(lookup(lo, k)) - number(lookup(eye, k))) / number(lookup(dir, k)),
    )
    let b : V = v(
      (number(lookup(hi, k)) - number(lookup(eye, k))) / number(lookup(dir, k)),
    )
    ({
      near = call(global_value("Math"), "max", [
        near,
        call(global_value("Math"), "min", [a, b]),
      ])
      near
    })
    |> ignore
    ({
      far = call(global_value("Math"), "min", [
        far,
        call(global_value("Math"), "max", [a, b]),
      ])
      far
    })
    |> ignore
    if truthy(v(number(near) > number(far))) {
      return v(false)
    }
  }
  return v(true)
}

///|
fn hits(world : V, visible : V, frame : V, pixel : V) -> V {
  let dir : V = call(frame, "ray", [pixel])
  let result_value : V = sequence([])
  for id in entries(visible) {
    let part : V = call(world, "get", [id])
    if truthy(
        fallback(v(!truthy(part)), () => {
          v(!truthy(intersects(part, prop(frame, "eye"), dir)))
        }),
      ) {
      continue
    }
    let mut best : V = global_value("Infinity")
    let mut face : V = undef()
    for element_3147 in entries(prop(part, "triangles")) {
      let group_3147 : V = element_3147
      let i : V = opt(group_3147, "0")
      let j : V = opt(group_3147, "1")
      let k : V = opt(group_3147, "2")
      let a : V = lookup(prop(part, "vertices"), i)
      let b : V = invoke(sub.val, [lookup(prop(part, "vertices"), j), a])
      let c : V = invoke(sub.val, [lookup(prop(part, "vertices"), k), a])
      let p : V = invoke(cross.val, [dir, c])
      let det : V = invoke(dot.val, [b, p])
      if truthy(v(!truthy(det))) {
        continue
      }
      let t : V = invoke(sub.val, [prop(frame, "eye"), a])
      let u : V = v(number(invoke(dot.val, [t, p])) / number(det))
      if truthy(fallback(v(number(u) < 0.0), () => v(number(u) > 1.0))) {
        continue
      }
      let q : V = invoke(cross.val, [t, b])
      let v_value : V = v(number(invoke(dot.val, [dir, q])) / number(det))
      if truthy(
          fallback(v(number(v_value) < 0.0), () => {
            v(number(combine(u, v_value)) > 1.0)
          }),
        ) {
        continue
      }
      let depth : V = v(number(invoke(dot.val, [c, q])) / number(det))
      if truthy(
          then_value(v(number(depth) > number(prop(frame, "span")) * 0.0025), () => {
            v(number(depth) < number(best))
          }),
        ) {
        ({
          best = depth
          best
        })
        |> ignore
        ({
          face = sequence([i, j, k])
          face
        })
        |> ignore
      }
    }
    if truthy(face) {
      call(result_value, "push", [
        obj([("id", id), ("depth", best), ("face", face)]),
      ])
      |> ignore
    }
  }
  return call(result_value, "sort", [
    v(fn(a : V, b : V) -> V {
      return v(number(prop(a, "depth")) - number(prop(b, "depth")))
    }),
  ])
}

///|
fn face_gap(state : V, world : V, first : V, second : V) -> V {
  fn side(arg_0 : V) -> V {
    let group_3908 : V = arg_0
    let id : V = prop(group_3908, "id")
    let face : V = prop(group_3908, "face")
    let p : V = call(world, "get", [id])
    if truthy(
        fallback(
          fallback(v(!truthy(p)), () => prop(prop(p, "local"), "overview")),
          () => {
            v(
              !same(
                invoke(prop(prop(api_bindings, "dependency_3"), "role"), [
                  state, id,
                ]),
                v("model"),
              ),
            )
          },
        ),
      ) {
      return undef()
    }
    let box : V = invoke(
      prop(prop(api_bindings, "dependency_3"), "verifiedBox"),
      [p],
    )
    if truthy(v(!truthy(box))) {
      return undef()
    }
    for k in entries(sequence([v(0), v(1), v(2)])) {
      for end in entries(sequence([v("lo"), v("hi")])) {
        if truthy(
            call(face, "every", [
              v(fn(i : V) -> V {
                return v(
                  same(
                    lookup(lookup(prop(p, "vertices"), i), k),
                    lookup(lookup(box, end), k),
                  ),
                )
              }),
            ]),
          ) {
          return obj([("id", id), ("k", k), ("end", end), ("box", box)])
        }
      }
    }
    undef()
  }
  let mut a : V = side(first)
  let mut b : V = side(second)
  if truthy(
      fallback(
        fallback(
          fallback(fallback(v(!truthy(a)), () => v(!truthy(b))), () => {
            v(same(prop(a, "id"), prop(b, "id")))
          }),
          () => v(!same(prop(a, "k"), prop(b, "k"))),
        ),
        () => v(same(prop(a, "end"), prop(b, "end"))),
      ),
    ) {
    return undef()
  }
  if truthy(v(same(prop(a, "end"), v("lo")))) {
    ({
      let assigned = sequence([b, a])
      ({
        a = prop(assigned, "0")
        a
      })
      |> ignore
      ({
        b = prop(assigned, "1")
        b
      })
      |> ignore
      assigned
    })
    |> ignore
  }
  let k : V = prop(a, "k")
  let uv : V = call(sequence([v(0), v(1), v(2)]), "filter", [
    v(fn(i : V) -> V { return v(!same(i, k)) }),
  ])
  if truthy(
      v(
        number(lookup(prop(prop(a, "box"), "hi"), k)) >
        number(lookup(prop(prop(b, "box"), "lo"), k)),
      ),
    ) {
    return undef()
  }
  let lo : V = call(uv, "map", [
    v(fn(i : V) -> V {
      return call(global_value("Math"), "max", [
        lookup(prop(prop(a, "box"), "lo"), i),
        lookup(prop(prop(b, "box"), "lo"), i),
      ])
    }),
  ])
  let hi : V = call(uv, "map", [
    v(fn(i : V) -> V {
      return call(global_value("Math"), "min", [
        lookup(prop(prop(a, "box"), "hi"), i),
        lookup(prop(prop(b, "box"), "hi"), i),
      ])
    }),
  ])
  if truthy(
      call(lo, "some", [
        v(fn(n : V, i : V) -> V { return v(number(n) >= number(lookup(hi, i))) }),
      ]),
    ) {
    return undef()
  }
  return obj([
    ("kind", v("axisGap")),
    ("id", prop(a, "id")),
    ("other", prop(b, "id")),
    (
      "name",
      combine(
        combine(
          combine(combine(prop(a, "id"), v("–")), prop(b, "id")),
          v(" "),
        ),
        call(lookup(axes.val, k), "toUpperCase", []),
      ),
    ),
    ("basis", v("boxes")),
    ("axis", lookup(axes.val, k)),
    ("purpose", v("clearance")),
    ("minimum", v(0)),
    (
      "footprint",
      sequence(
        spread([
          v(call(global_value("Array"), "from", [lo])),
          v(call(global_value("Array"), "from", [hi])),
        ]).cast(),
      ),
    ),
  ])
}

///|
fn body(state : V, id : V) -> V {
  let instance : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "occurrence"),
    [state, id],
  )
  let group_5004 : V = call(
    invoke(prop(prop(api_bindings, "dependency_1"), "definitions"), [state]),
    "get",
    [prop(instance, "part")],
  )
  let shape : V = coalesce(opt(prop(group_5004, "featureTree"), "base"), () => {
    prop(group_5004, "shape")
  })
  let origin : V = merge([
    obj([]),
    prop(prop(instance, "frame"), "origin"),
    obj([]),
  ])
  // World-aligned resize grips are misleading on a rotated component.
  let aligned = ["x", "y", "z"].all(k => {
    @host.scalar(prop(prop(instance, "frame"), k), k) == 1
  })
  if aligned && same(prop(state, "type"), v("scene")) {
    if truthy(v(same(lookup(shape, v(0)), v("Box")))) {
      return obj([
        ("kind", v("box")),
        ("origin", origin),
        ("width", lookup(shape, v(1))),
        ("depth", lookup(shape, v(2))),
        ("height", lookup(shape, v(3))),
      ])
    }
    if truthy(
        then_value(v(same(lookup(shape, v(0)), v("Cylinder"))), () => {
          v(same(lookup(shape, v(1)), lookup(shape, v(2))))
        }),
      ) {
      return obj([
        ("kind", v("cylinder")),
        ("origin", origin),
        ("diameter", lookup(shape, v(1))),
        ("height", lookup(shape, v(3))),
      ])
    }
  }
  return obj([("kind", v("move")), ("origin", origin)])
}

///|
let dimensions : Ref[V] = Ref(undef())

///|
fn edits(state : V, id : V, tool : V, value : V) -> V {
  let group_5692 : V = value
  let origin : V = prop(group_5692, "origin")
  let kind : V = prop(group_5692, "kind")
  if truthy(v(same(tool, v("duplicate")))) {
    return sequence([
      obj([
        ("kind", v("duplicate")),
        (
          "id",
          invoke(prop(prop(api_bindings, "dependency_2"), "nextId"), [state]),
        ),
        ("source", id),
        ("origin", origin),
      ]),
    ])
  }
  if truthy(
      fallback(v(same(tool, v("box"))), () => v(same(tool, v("cylinder")))),
    ) {
    return sequence([
      merge([
        obj([]),
        value,
        obj([
          (
            "kind",
            if truthy(v(same(tool, v("box")))) {
              v("addBox")
            } else {
              v("addCylinder")
            },
          ),
          (
            "id",
            invoke(prop(prop(api_bindings, "dependency_2"), "nextId"), [state]),
          ),
        ]),
      ]),
    ])
  }
  let before : V = body(state, id)
  let actions : V = call(
    call(axes.val, "filter", [
      v(fn(k : V) -> V {
        return v(!same(lookup(prop(before, "origin"), k), lookup(origin, k)))
      }),
    ]),
    "map",
    [
      v(fn(field : V) -> V {
        return obj([
          ("kind", v("move")),
          ("id", id),
          ("field", field),
          ("value", lookup(origin, field)),
        ])
      }),
    ],
  )
  if truthy(v(same(tool, v("resize")))) {
    let fields : V = if truthy(v(same(kind, v("box")))) {
      invoke(dimensions.val, [kind])
    } else {
      sequence([v("diameter"), v("diameter"), v("height")])
    }
    call(fields, "forEach", [
      v(fn(name : V, field : V) -> V {
        if truthy(v(!same(lookup(value, name), lookup(before, name)))) {
          call(actions, "push", [
            obj([
              ("kind", v("parameter")),
              ("id", id),
              ("field", field),
              ("value", lookup(value, name)),
            ]),
          ])
          |> ignore
        }
        undef()
      }),
    ])
    |> ignore
  }
  return actions
}

///|
fn resize(base : V, k : V, sign : V, delta : V, step : V) -> V {
  let b : V = invoke(global_value("structuredClone"), [base])
  let c : V = then_value(v(same(prop(b, "kind"), v("cylinder"))), () => {
    v(!same(k, v(2)))
  })
  let name : V = if truthy(c) {
    v("diameter")
  } else {
    lookup(sequence([v("width"), v("depth"), v("height")]), k)
  }
  let size : V = call(global_value("Math"), "max", [
    step,
    invoke(snap.val, [
      combine(
        lookup(base, name),
        v(
          number(sign) *
          number(delta) *
          number(if truthy(c) { v(2) } else { v(1) }),
        ),
      ),
      step,
    ]),
  ])
  if truthy(then_value(v(!truthy(c)), () => v(number(sign) < 0.0))) {
    put(
      prop(b, "origin"),
      string(lookup(axes.val, k)),
      invoke(global_value("Number"), [
        call(
          v(
            number(
              combine(
                lookup(prop(base, "origin"), lookup(axes.val, k)),
                lookup(base, name),
              ),
            ) -
            number(size),
          ),
          "toFixed",
          [v(9)],
        ),
      ]),
    )
    |> ignore
  }
  put(b, string(name), size) |> ignore
  return b
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  axes.val = sequence([v("x"), v("y"), v("z")])
  dot.val = v(fn(a : V, b : V) -> V {
    return call(a, "reduce", [
      v(fn(s : V, x : V, i : V) -> V {
        return combine(s, v(number(x) * number(lookup(b, i))))
      }),
      v(0),
    ])
  })
  sub.val = v(fn(a : V, b : V) -> V {
    return call(a, "map", [
      v(fn(x : V, i : V) -> V { return v(number(x) - number(lookup(b, i))) }),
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
  snap.val = v(fn(n : V, arg_1 : V) -> V {
    let step : V = default_value(arg_1, () => v(1))
    return invoke(global_value("Number"), [
      call(
        v(
          number(
            call(global_value("Math"), "round", [v(number(n) / number(step))]),
          ) *
          number(step),
        ),
        "toFixed",
        [v(9)],
      ),
    ])
  })
  dimensions.val = v(fn(kind : V) -> V {
    return if truthy(v(same(kind, v("box")))) {
      sequence([v("width"), v("depth"), v("height")])
    } else if truthy(v(same(kind, v("cylinder")))) {
      sequence([v("diameter"), v("height")])
    } else {
      sequence([])
    }
  })
  obj([
    ("axes", axes.val),
    ("snap", snap.val),
    ("coordinates", v(coordinates)),
    ("hits", v(hits)),
    ("faceGap", v(face_gap)),
    ("body", v(body)),
    ("dimensions", dimensions.val),
    ("edits", v(edits)),
    ("resize", v(resize)),
  ])
}
