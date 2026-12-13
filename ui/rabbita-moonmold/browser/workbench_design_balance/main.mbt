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
  number,
  same,
  obj,
  merge,
  sequence,
  entries,
  spread,
  fallback,
  coalesce,
  then_value,
  wait,
  promise,
  throw_value,
  wrap_exception,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let participants : Ref[V] = Ref(undef())

///|
fn pair_check(state : V, id : V, other : V) -> V {
  return call(prop(state, "checks"), "find", [
    v(fn(c : V) -> V {
      return then_value(
        invoke(prop(prop(api_bindings, "dependency_0"), "surface"), [c]),
        () => {
          fallback(
            then_value(v(same(prop(c, "id"), id)), () => {
              v(same(prop(c, "other"), other))
            }),
            () => {
              then_value(v(same(prop(c, "id"), other)), () => {
                v(same(prop(c, "other"), id))
              })
            },
          )
        },
      )
    }),
  ])
}

///|
fn dependencies(state : V, b : V) -> V {
  return call(
    sequence([
      sequence([prop(b, "id"), prop(b, "other")]),
      sequence([prop(b, "id"), prop(b, "middle")]),
      sequence([prop(b, "middle"), prop(b, "other")]),
    ]),
    "map",
    [
      v(fn(arg_0 : V) -> V {
        let group_599 : V = arg_0
        let a : V = opt(group_599, "0")
        let z : V = opt(group_599, "1")
        return pair_check(state, a, z)
      }),
    ],
  )
}

///|
fn track_actions(state : V, b : V) -> V {
  let actions : V = sequence([])
  if truthy(v(same(prop(b, "kind"), v("balance")))) {
    let group_740 : V = dependencies(state, b)
    let span : V = opt(group_740, "0")
    let left : V = opt(group_740, "1")
    let right : V = opt(group_740, "2")
    if truthy(v(!same(opt(span, "purpose"), v("clearance")))) {
      return throw_value(
        invoke(global_value("Error"), [v("Set a span requirement first")]),
      )
    }
    for
      element_891 in entries(
        sequence([
          sequence([prop(b, "id"), left]),
          sequence([prop(b, "other"), right]),
        ]),
      ) {
      let group_891 : V = element_891
      let id : V = opt(group_891, "0")
      let c : V = opt(group_891, "1")
      if truthy(v(!truthy(c))) {
        call(actions, "push", [
          obj([
            ("kind", v("measure")),
            ("id", id),
            ("other", prop(b, "middle")),
            ("purpose", v("observe")),
            ("minimum", v(0)),
          ]),
        ])
        |> ignore
      }
    }
    let old : V = call(prop(state, "balances"), "find", [
      v(fn(x : V) -> V {
        return v(
          same(
            invoke(prop(prop(api_bindings, "dependency_0"), "balanceKey"), [x]),
            invoke(prop(prop(api_bindings, "dependency_0"), "balanceKey"), [b]),
          ),
        )
      }),
    ])
    if truthy(
        then_value(old, () => {
          v(same(prop(old, "tolerance"), prop(b, "tolerance")))
        }),
      ) {
      return actions
    }
  }
  return sequence(
    spread([v(call(global_value("Array"), "from", [actions])), sequence([b])]).cast(),
  )
}

///|
let axes : Ref[V] = Ref(undef())

///|
fn grid(x : V) -> V {
  let n : V = invoke(prop(prop(api_bindings, "dependency_2"), "ticks"), [
    x,
    v(true),
  ])
  if truthy(
      v(
        number(
          call(global_value("Math"), "abs", [
            v(
              number(
                invoke(prop(prop(api_bindings, "dependency_2"), "mm"), [n]),
              ) -
              number(x),
            ),
          ]),
        ) >
        16.0 *
        number(prop(global_value("Number"), "EPSILON")) *
        number(
          call(global_value("Math"), "max", [
            v(1),
            call(global_value("Math"), "abs", [x]),
          ]),
        ),
      ),
    ) {
    return throw_value(invoke(global_value("Error"), [v("Off grid")]))
  }
  return n
}

///|
fn derive_value(state : V, view : V, reports : V, b : V) -> V {
  let ids : V = invoke(participants.val, [b])
  let roles : V = call(ids, "map", [
    v(fn(id : V) -> V {
      return invoke(prop(prop(api_bindings, "dependency_1"), "role"), [
        state, id,
      ])
    }),
  ])
  if truthy(
      fallback(
        fallback(v(!same(lookup(roles, v(0)), v("model"))), () => {
          v(!same(lookup(roles, v(2)), v("model")))
        }),
        () => {
          v(
            !truthy(
              call(sequence([v("model"), v("envelope")]), "includes", [
                lookup(roles, v(1)),
              ]),
            ),
          )
        },
      ),
    ) {
    return obj([("problem", v("roles"))])
  }
  let checks : V = dependencies(state, b)
  if truthy(
      fallback(v(!same(opt(lookup(checks, v(0)), "purpose"), v("clearance"))), () => {
        call(checks, "some", [v(fn(c : V) -> V { return v(!truthy(c)) })])
      }),
    ) {
    return obj([("problem", v("missing"))])
  }
  if truthy(
      call(checks, "some", [
        v(fn(c : V) -> V {
          return call(prop(state, "checks"), "some", [
            v(fn(x : V) -> V {
              return then_value(
                then_value(
                  invoke(prop(prop(api_bindings, "dependency_0"), "surface"), [
                    x,
                  ]),
                  () => v(same(prop(x, "id"), prop(c, "other"))),
                ),
                () => v(same(prop(x, "other"), prop(c, "id"))),
              )
            }),
          ])
        }),
      ]),
    ) {
    return obj([("problem", v("ambiguous"))])
  }
  let parts : V = call(ids, "map", [
    v(fn(id : V) -> V { return call(prop(view, "world"), "get", [id]) }),
  ])
  if truthy(
      call(parts, "some", [
        v(fn(p : V) -> V { return prop(prop(p, "local"), "overview") }),
      ]),
    ) {
    return obj([("problem", v("detail"))])
  }
  let boxes : V = call(parts, "map", [
    prop(prop(api_bindings, "dependency_1"), "verifiedBox"),
  ])
  if truthy(call(boxes, "some", [v(fn(x : V) -> V { return v(!truthy(x)) })])) {
    return obj([("problem", v("boxes"))])
  }
  let k : V = call(axes.val, "indexOf", [prop(b, "axis")])
  let transverse : V = call(sequence([v(0), v(1), v(2)]), "filter", [
    v(fn(i : V) -> V { return v(!same(i, k)) }),
  ])
  let low : V = call(transverse, "map", [
    v(fn(i : V) -> V {
      return call(
        global_value("Math"),
        "max",
        spread([
          v(
            call(global_value("Array"), "from", [
              call(boxes, "map", [
                v(fn(x : V) -> V { return lookup(prop(x, "lo"), i) }),
              ]),
            ]),
          ),
        ]).cast(),
      )
    }),
  ])
  let high : V = call(transverse, "map", [
    v(fn(i : V) -> V {
      return call(
        global_value("Math"),
        "min",
        spread([
          v(
            call(global_value("Array"), "from", [
              call(boxes, "map", [
                v(fn(x : V) -> V { return lookup(prop(x, "hi"), i) }),
              ]),
            ]),
          ),
        ]).cast(),
      )
    }),
  ])
  if truthy(
      call(low, "some", [
        v(fn(v_value : V, i : V) -> V {
          return v(number(v_value) >= number(lookup(high, i)))
        }),
      ]),
    ) {
    return obj([("problem", v("coverage"))])
  }
  let rows : V = call(checks, "map", [
    v(fn(c : V) -> V { return call(reports, "get", [c]) }),
  ])
  if truthy(call(rows, "some", [v(fn(r : V) -> V { return v(!truthy(r)) })])) {
    return obj([("problem", v("evidence"))])
  }
  let group_2896 : V = boxes
  let a : V = opt(group_2896, "0")
  let m : V = opt(group_2896, "1")
  let z : V = opt(group_2896, "2")
  if truthy(
      fallback(
        v(number(lookup(prop(a, "hi"), k)) > number(lookup(prop(m, "lo"), k))),
        () => {
          v(number(lookup(prop(m, "hi"), k)) > number(lookup(prop(z, "lo"), k)))
        },
      ),
    ) {
    return obj([("problem", v("order"))])
  }
  let group_2998 : V = call(
    sequence([
      lookup(prop(a, "hi"), k),
      lookup(prop(m, "lo"), k),
      lookup(prop(m, "hi"), k),
      lookup(prop(z, "lo"), k),
    ]),
    "map",
    [v(grid)],
  )
  let start : V = opt(group_2998, "0")
  let x : V = opt(group_2998, "1")
  let y : V = opt(group_2998, "2")
  let end : V = opt(group_2998, "3")
  let left : V = invoke(prop(prop(api_bindings, "dependency_2"), "mm"), [
    v(number(x) - number(start)),
  ])
  let right : V = invoke(prop(prop(api_bindings, "dependency_2"), "mm"), [
    v(number(end) - number(y)),
  ])
  let gap : V = invoke(prop(prop(api_bindings, "dependency_2"), "mm"), [
    v(number(end) - number(start)),
  ])
  let values : V = sequence([gap, left, right])
  if truthy(
      call(rows, "some", [
        v(fn(r : V, i : V) -> V {
          return fallback(
            v(
              !truthy(
                call(sequence([v("separated"), v("contact")]), "includes", [
                  prop(prop(r, "result"), "relation"),
                ]),
              ),
            ),
            () => {
              v(
                number(
                  call(global_value("Math"), "abs", [
                    v(
                      number(prop(prop(r, "result"), "distance_mm")) -
                      number(lookup(values, i)),
                    ),
                  ]),
                ) >
                32.0 *
                number(prop(global_value("Number"), "EPSILON")) *
                number(
                  call(
                    global_value("Math"),
                    "max",
                    spread([
                      sequence([v(1)]),
                      sequence([call(global_value("Math"), "abs", [gap])]),
                      v(
                        call(global_value("Array"), "from", [
                          call(
                            prop(prop(prop(r, "result"), "a"), "point"),
                            "map",
                            [prop(global_value("Math"), "abs")],
                          ),
                        ]),
                      ),
                      v(
                        call(global_value("Array"), "from", [
                          call(
                            prop(prop(prop(r, "result"), "b"), "point"),
                            "map",
                            [prop(global_value("Math"), "abs")],
                          ),
                        ]),
                      ),
                    ]).cast(),
                  ),
                ),
              )
            },
          )
        }),
      ]),
    ) {
    return obj([("problem", v("evidence"))])
  }
  let signed : V = invoke(prop(prop(api_bindings, "dependency_2"), "mm"), [
    v(number(x) - number(start) - (number(end) - number(y))),
  ])
  let difference : V = call(global_value("Math"), "abs", [signed])
  let inputs : V = make(global_value("Map"), [
    call(rows, "flatMap", [
      v(fn(r : V) -> V {
        return call(prop(r, "inputs"), "map", [
          v(fn(x : V) -> V { return sequence([prop(x, "id"), x]) }),
        ])
      }),
    ]),
  ])
  let bindings_value : V = call(ids, "map", [
    v(fn(id : V, i : V) -> V {
      let input : V = call(inputs, "get", [id])
      return obj([
        ("id", id),
        (
          "part",
          prop(
            invoke(prop(prop(api_bindings, "dependency_0"), "occurrence"), [
              state, id,
            ]),
            "part",
          ),
        ),
        ("role", lookup(roles, i)),
        (
          "definition",
          coalesce(prop(input, "definition_sha256"), () => {
            prop(input, "reference_sha256")
          }),
        ),
        ("mesh", prop(input, "mesh_sha256")),
      ])
    }),
  ])
  return obj([
    ("gap", gap),
    ("left", left),
    ("right", right),
    ("difference", difference),
    ("offset", v(number(signed) / 2.0)),
    (
      "width",
      invoke(prop(prop(api_bindings, "dependency_2"), "mm"), [
        v(number(y) - number(x)),
      ]),
    ),
    (
      "footprint",
      sequence(
        spread([
          v(call(global_value("Array"), "from", [low])),
          v(call(global_value("Array"), "from", [high])),
        ]).cast(),
      ),
    ),
    ("bindings", bindings_value),
    ("goal", lookup(checks, v(0))),
    (
      "status",
      if truthy(v(same(prop(b, "tolerance"), absent))) {
        v("preference")
      } else if truthy(v(number(difference) <= number(prop(b, "tolerance")))) {
        v("within")
      } else {
        v("outside")
      },
    ),
  ])
}

///|
fn balances(state : V, view : V, reviews : V) -> V {
  promise(() => {
    let reports : V = @host.checked(() => {
      make(global_value("Map"), [
        call(reviews, "map", [
          v(fn(r : V) -> V {
            return sequence([prop(r, "check"), prop(r, "report")])
          }),
        ]),
      ])
    })
    let rows : V = @host.checked(() => {
      call(prop(state, "balances"), "map", [
        v(fn(rule : V) -> V {
          let attempted = wrap_exception(() => {
            return merge([
              obj([("rule", rule)]),
              derive_value(state, view, reports, rule),
              obj([]),
            ])
          })
          match attempted {
            Ok(value) => return value
            Err(thrown) => {
              ignore(thrown)
              return obj([("rule", rule), ("problem", v("precision"))])
            }
          }
        }),
      ])
    })
    if truthy(
        then_value(prop(state, "nativeSource"), () => prop(rows, "length")),
      ) {
      let defs : V = @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_0"), "definitions"), [state])
      })
      let hashes : V = @host.checked(() => make(global_value("Map"), []))
      ({
        let pending_item = call(global_value("Promise"), "all", [
          call(
            call(rows, "flatMap", [
              v(fn(b : V) -> V {
                return coalesce(prop(b, "bindings"), () => sequence([]))
              }),
            ]),
            "map",
            [
              v(fn(binding : V) -> V {
                promise(() => {
                  let group_5056 : V = binding
                  let part : V = prop(group_5056, "part")
                  if truthy(
                      @host.checked(() => {
                        v(!truthy(call(hashes, "has", [part])))
                      }),
                    ) {
                    @host.checked(() => {
                      call(hashes, "set", [
                        part,
                        invoke(
                          prop(prop(api_bindings, "dependency_0"), "digest"),
                          [
                            call(global_value("JSON"), "stringify", [
                              prop(call(defs, "get", [part]), "shape"),
                            ]),
                          ],
                        ),
                      ])
                    })
                    |> ignore
                  }
                  put(
                    binding,
                    "definition",
                    wait(() => call(hashes, "get", [part])),
                  )
                  |> ignore
                  undef()
                })
              }),
            ],
          ),
        ])
        wait(() => pending_item)
      })
      |> ignore
    }
    return rows
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  participants.val = v(fn(b : V) -> V {
    return sequence([prop(b, "id"), prop(b, "middle"), prop(b, "other")])
  })
  axes.val = sequence([v("x"), v("y"), v("z")])
  obj([
    ("participants", participants.val),
    ("pairCheck", v(pair_check)),
    ("dependencies", v(dependencies)),
    ("trackActions", v(track_actions)),
    ("grid", v(grid)),
    ("balances", v(balances)),
  ])
}
