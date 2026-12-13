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
  make,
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
  then_value,
  scalar,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let k_pair_limit : Ref[V] = Ref(undef())

///|
let k_axes : Ref[V] = Ref(undef())

///|
let trees : Ref[V] = Ref(undef())

///|
fn bounds(points : V) -> V {
  let lo : V = sequence([
    global_value("Infinity"),
    global_value("Infinity"),
    global_value("Infinity"),
  ])
  let hi : V = sequence([
    v(-number(global_value("Infinity"))),
    v(-number(global_value("Infinity"))),
    v(-number(global_value("Infinity"))),
  ])
  for p in entries(points) {
    for k = v(0); truthy(v(number(k) < 3.0)); k = v(number(k) + 1.0) {
      if truthy(v(number(lookup(p, k)) < number(lookup(lo, k)))) {
        put(lo, string(k), lookup(p, k)) |> ignore
      }
      if truthy(v(number(lookup(p, k)) > number(lookup(hi, k)))) {
        put(hi, string(k), lookup(p, k)) |> ignore
      }
    }
  }
  return obj([("lo", lo), ("hi", hi)])
}

///|
fn branch(entries_value : V) -> V {
  let node : V = bounds(
    call(entries_value, "flatMap", [
      v(fn(e : V) -> V { return sequence([prop(e, "lo"), prop(e, "hi")]) }),
    ]),
  )
  put(node, "size", prop(entries_value, "length")) |> ignore
  if truthy(v(scalar(entries_value, "length") <= 6.0)) {
    return merge([obj([]), node, obj([("entries", entries_value)])])
  }
  let span : V = call(k_axes.val, "map", [
    v(fn(k : V) -> V {
      return v(
        number(lookup(prop(node, "hi"), k)) -
        number(lookup(prop(node, "lo"), k)),
      )
    }),
  ])
  let axis : V = call(span, "indexOf", [
    call(
      global_value("Math"),
      "max",
      spread([v(call(global_value("Array"), "from", [span]))]).cast(),
    ),
  ])
  let mid : V = v(
    number(prop(entries_value, "length")).to_int() >> number(v(1)).to_int(),
  )
  call(entries_value, "sort", [
    v(fn(a : V, b : V) -> V {
      return fallback(
        v(
          number(
            combine(lookup(prop(a, "lo"), axis), lookup(prop(a, "hi"), axis)),
          ) -
          number(
            combine(lookup(prop(b, "lo"), axis), lookup(prop(b, "hi"), axis)),
          ),
        ),
        () => v(number(prop(a, "index")) - number(prop(b, "index"))),
      )
    }),
  ])
  |> ignore
  put(node, "left", branch(call(entries_value, "slice", [v(0), mid]))) |> ignore
  put(node, "right", branch(call(entries_value, "slice", [mid]))) |> ignore
  return node
}

///|
fn tree(triangles : V) -> V {
  if truthy(v(!truthy(call(trees.val, "has", [triangles])))) {
    call(trees.val, "set", [
      triangles,
      branch(
        call(triangles, "map", [
          v(fn(points : V, index : V) -> V {
            return merge([obj([]), bounds(points), obj([("index", index)])])
          }),
        ]),
      ),
    ])
    |> ignore
  }
  return call(trees.val, "get", [triangles])
}

///|
fn lower(a : V, b : V) -> V {
  let mut d : V = v(0)
  for k = v(0); truthy(v(number(k) < 3.0)); k = v(number(k) + 1.0) {
    let gap : V = call(global_value("Math"), "max", [
      v(0),
      v(number(lookup(prop(a, "lo"), k)) - number(lookup(prop(b, "hi"), k))),
      v(number(lookup(prop(b, "lo"), k)) - number(lookup(prop(a, "hi"), k))),
    ])
    ({
      d = combine(d, v(number(gap) * number(gap)))
      d
    })
    |> ignore
  }
  return d
}

///|
fn nearest(a : V, b : V) -> V {
  if truthy(
      fallback(
        fallback(v(!truthy(prop(a, "length"))), () => {
          v(!truthy(prop(b, "length")))
        }),
        () => {
          v(number(combine(prop(a, "length"), prop(b, "length"))) > 200000.0)
        },
      ),
    ) {
    return throw_value(
      invoke(global_value("Error"), [
        v("Select two nonempty surfaces within the indexing budget."),
      ]),
    )
  }
  let mut best : V = obj([("distance", global_value("Infinity"))])
  let mut index_a : V = v(-1.0)
  let mut index_b : V = v(-1.0)
  let mut examined : V = v(0)
  let mut visits : V = v(0)
  let incomplete : V = v(fn() -> V {
    return throw_value(
      invoke(global_value("Error"), [
        combine(
          combine(
            v("Incomplete surface search. Budget exceeded, requested "),
            v(scalar(a, "length") * scalar(b, "length")),
          ),
          v(" possible pairs. Select smaller components."),
        ),
      ]),
    )
  })
  fn test_value(i : V, j : V) -> V {
    if truthy(v(same(examined, k_pair_limit.val))) {
      invoke(incomplete, []) |> ignore
    }
    ({
      let prior = examined
      ({
        examined = combine(examined, v(1))
        examined
      })
      |> ignore
      prior
    })
    |> ignore
    let pair : V = invoke(
      prop(prop(api_bindings, "dependency_0"), "trianglePair"),
      [lookup(a, i), lookup(b, j)],
    )
    if truthy(
        fallback(
          v(number(prop(pair, "distance")) < number(prop(best, "distance"))),
          () => {
            then_value(
              v(same(prop(pair, "distance"), prop(best, "distance"))),
              () => {
                fallback(v(number(i) < number(index_a)), () => {
                  then_value(v(same(i, index_a)), () => {
                    v(number(j) < number(index_b))
                  })
                })
              },
            )
          },
        ),
      ) {
      ({
        best = pair
        best
      })
      |> ignore
      ({
        index_a = i
        index_a
      })
      |> ignore
      ({
        index_b = j
        index_b
      })
      |> ignore
    }
    undef()
  }
  if truthy(v(scalar(a, "length") * scalar(b, "length") <= 4096.0)) {
    let mut finished = false
    let mut i = v(0)
    while truthy(v(number(i) < scalar(a, "length"))) {
      defer {
        i = v(number(i) + 1.0)
      }
      for j = v(0)
          truthy(v(number(j) < scalar(b, "length")))
          j = v(number(j) + 1.0) {
        test_value(i, j) |> ignore
        if truthy(v(same(prop(best, "distance"), v(0)))) {
          finished = true
          break
        }
      }
      if finished {
        break
      }
    }
  } else {
    let first : V = tree(a)
    let second : V = tree(b)
    let allowance : V = v(
      64.0 *
      number(prop(global_value("Number"), "EPSILON")) *
      number(
        call(
          global_value("Math"),
          "max",
          spread([
            sequence([v(1)]),
            v(
              call(global_value("Array"), "from", [
                call(
                  sequence(
                    spread([
                      v(
                        call(global_value("Array"), "from", [prop(first, "lo")]),
                      ),
                      v(
                        call(global_value("Array"), "from", [prop(first, "hi")]),
                      ),
                      v(
                        call(global_value("Array"), "from", [prop(second, "lo")]),
                      ),
                      v(
                        call(global_value("Array"), "from", [prop(second, "hi")]),
                      ),
                    ]).cast(),
                  ),
                  "map",
                  [prop(global_value("Math"), "abs")],
                ),
              ]),
            ),
          ]).cast(),
        ),
      ),
    )
    let skip : V = v(fn(x : V, y : V) -> V {
      if truthy(
          v(
            number(
              {
                visits = combine(visits, v(1))
                visits
              },
            ) >
            2000000.0,
          ),
        ) {
        invoke(incomplete, []) |> ignore
      }
      return v(
        number(lower(x, y)) >
        number(
          call(global_value("Math"), "pow", [
            combine(prop(best, "distance"), allowance),
            v(2),
          ]),
        ),
      )
    })
    fn visit(x : V, y : V) -> V {
      if truthy(invoke(skip, [x, y])) {
        return undef()
      }
      if truthy(then_value(prop(x, "entries"), () => prop(y, "entries"))) {
        for i in entries(prop(x, "entries")) {
          for j in entries(prop(y, "entries")) {
            if truthy(v(!truthy(invoke(skip, [i, j])))) {
              test_value(prop(i, "index"), prop(j, "index")) |> ignore
            }
          }
        }
        return undef()
      }
      if truthy(v(number(prop(x, "size")) >= number(prop(y, "size")))) {
        let near : V = v(
          number(lower(prop(x, "left"), y)) <=
          number(lower(prop(x, "right"), y)),
        )
        visit(if truthy(near) { prop(x, "left") } else { prop(x, "right") }, y)
        |> ignore
        visit(if truthy(near) { prop(x, "right") } else { prop(x, "left") }, y)
        |> ignore
      } else {
        let near : V = v(
          number(lower(x, prop(y, "left"))) <=
          number(lower(x, prop(y, "right"))),
        )
        visit(x, if truthy(near) { prop(y, "left") } else { prop(y, "right") })
        |> ignore
        visit(x, if truthy(near) { prop(y, "right") } else { prop(y, "left") })
        |> ignore
      }
      undef()
    }
    visit(first, second) |> ignore
  }
  if truthy(
      v(
        !truthy(
          call(global_value("Number"), "isFinite", [prop(best, "distance")]),
        ),
      ),
    ) {
    return throw_value(
      invoke(global_value("Error"), [v("No finite surface distance.")]),
    )
  }
  return obj([
    ("best", best),
    ("indexA", index_a),
    ("indexB", index_b),
    ("examined", examined),
  ])
}

///|
fn closed_box(tris : V) -> V {
  let box : V = bounds(call(tris, "flat", []))
  let size : V = call(k_axes.val, "map", [
    v(fn(k : V) -> V {
      return v(
        number(lookup(prop(box, "hi"), k)) - number(lookup(prop(box, "lo"), k)),
      )
    }),
  ])
  if truthy(
      v(
        !truthy(
          call(size, "every", [
            v(fn(d : V) -> V {
              return then_value(call(global_value("Number"), "isFinite", [d]), () => {
                v(number(d) > 0.0)
              })
            }),
          ]),
        ),
      ),
    ) {
    return absent
  }
  let edges : V = make(global_value("Set"), [])
  let area : V = call(invoke(global_value("Array"), [v(6)]), "fill", [v(0)])
  let mut winding : V = v(0)
  for pts in entries(tris) {
    let k : V = call(k_axes.val, "find", [
      v(fn(k : V) -> V {
        return fallback(
          call(pts, "every", [
            v(fn(p : V) -> V {
              return v(same(lookup(p, k), lookup(prop(box, "lo"), k)))
            }),
          ]),
          () => {
            call(pts, "every", [
              v(fn(p : V) -> V {
                return v(same(lookup(p, k), lookup(prop(box, "hi"), k)))
              }),
            ])
          },
        )
      }),
    ])
    if truthy(v(same(k, undef()))) {
      return absent
    }
    let i : V = v(number(combine(k, v(1))).mod(3.0))
    let j : V = v(number(combine(k, v(2))).mod(3.0))
    let group_4355 : V = pts
    let p : V = opt(group_4355, "0")
    let q : V = opt(group_4355, "1")
    let r : V = opt(group_4355, "2")
    let signed : V = v(
      (
        (number(lookup(q, i)) - number(lookup(p, i))) *
        (number(lookup(r, j)) - number(lookup(p, j))) -
        (number(lookup(r, i)) - number(lookup(p, i))) *
        (number(lookup(q, j)) - number(lookup(p, j)))
      ) /
      2.0,
    )
    let side : V = invoke(global_value("Number"), [
      v(same(lookup(p, k), lookup(prop(box, "hi"), k))),
    ])
    let direction : V = v(
      number(call(global_value("Math"), "sign", [signed])) *
      number(if truthy(side) { v(1) } else { v(-1.0) }),
    )
    if truthy(
        fallback(v(!truthy(direction)), () => {
          then_value(winding, () => v(!same(direction, winding)))
        }),
      ) {
      return absent
    }
    ({
      winding = direction
      winding
    })
    |> ignore
    put(
      area,
      string(combine(v(2.0 * number(k)), side)),
      combine(
        lookup(area, combine(v(2.0 * number(k)), side)),
        call(global_value("Math"), "abs", [signed]),
      ),
    )
    |> ignore
    for e = v(0); truthy(v(number(e) < 3.0)); e = v(number(e) + 1.0) {
      let key : V = combine(
        combine(lookup(pts, e), v("|")),
        lookup(pts, v(number(combine(e, v(1))).mod(3.0))),
      )
      if truthy(call(edges, "has", [key])) {
        return absent
      }
      call(edges, "add", [key]) |> ignore
    }
  }
  for key in entries(edges) {
    if truthy(
        v(
          !truthy(
            call(edges, "has", [
              call(call(call(key, "split", [v("|")]), "reverse", []), "join", [
                v("|"),
              ]),
            ]),
          ),
        ),
      ) {
      return absent
    }
  }
  return if truthy(
      call(area, "every", [
        v(fn(v_value : V, n : V) -> V {
          let k : V = v(number(n).to_int() >> number(v(1)).to_int())
          let expected : V = v(
            number(lookup(size, v(number(combine(k, v(1))).mod(3.0)))) *
            number(lookup(size, v(number(combine(k, v(2))).mod(3.0)))),
          )
          return v(
            number(
              call(global_value("Math"), "abs", [
                v(number(v_value) - number(expected)),
              ]),
            ) <=
            number(expected) * 1.0e-10,
          )
        }),
      ]),
    ) {
    box
  } else {
    absent
  }
}

///|
fn solid_relation(a : V, b : V) -> V {
  let x : V = closed_box(a)
  let y : V = closed_box(b)
  if truthy(fallback(v(!truthy(x)), () => v(!truthy(y)))) {
    return v("unknown")
  }
  let overlap : V = call(k_axes.val, "map", [
    v(fn(k : V) -> V {
      return v(
        number(
          call(global_value("Math"), "min", [
            lookup(prop(x, "hi"), k),
            lookup(prop(y, "hi"), k),
          ]),
        ) -
        number(
          call(global_value("Math"), "max", [
            lookup(prop(x, "lo"), k),
            lookup(prop(y, "lo"), k),
          ]),
        ),
      )
    }),
  ])
  if truthy(
      call(overlap, "some", [v(fn(d : V) -> V { return v(number(d) < 0.0) })]),
    ) {
    return v("separated")
  }
  if truthy(
      call(overlap, "some", [v(fn(d : V) -> V { return v(same(d, v(0))) })]),
    ) {
    return v("contact")
  }
  let contains : V = v(fn(s : V, t : V) -> V {
    return call(k_axes.val, "every", [
      v(fn(k : V) -> V {
        return then_value(
          v(
            number(lookup(prop(s, "lo"), k)) <= number(lookup(prop(t, "lo"), k)),
          ),
          () => {
            v(
              number(lookup(prop(s, "hi"), k)) >=
              number(lookup(prop(t, "hi"), k)),
            )
          },
        )
      }),
    ])
  })
  if truthy(
      then_value(invoke(contains, [x, y]), () => invoke(contains, [y, x])),
    ) {
    return v("coincident")
  }
  if truthy(invoke(contains, [x, y])) {
    return v("a-contains-b")
  }
  if truthy(invoke(contains, [y, x])) {
    return v("b-contains-a")
  }
  return v("overlap")
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  k_pair_limit.val = v(250000)
  k_axes.val = sequence([v(0), v(1), v(2)])
  trees.val = make(global_value("WeakMap"), [])
  obj([
    ("PAIR_LIMIT", k_pair_limit.val),
    ("nearest", v(nearest)),
    ("closedBox", v(closed_box)),
    ("solidRelation", v(solid_relation)),
  ])
}
