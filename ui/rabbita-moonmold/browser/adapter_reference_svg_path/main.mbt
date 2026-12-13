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
  combine,
  obj,
  merge,
  sequence,
  entries,
  spread,
  fallback,
  then_value,
  type_name,
  scalar,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let reject : Ref[V] = Ref(undef())

///|
let equal : Ref[V] = Ref(undef())

///|
let midpoint : Ref[V] = Ref(undef())

///|
let k_path_algorithm : Ref[V] = Ref(undef())

///|
fn parse_absolute_path(raw_value : V) -> V {
  if truthy(
      fallback(
        fallback(v(!same(v(type_name(raw_value)), v("string"))), () => {
          v(!truthy(call(raw_value, "trim", [])))
        }),
        () => v(scalar(raw_value, "length") > 100000.0),
      ),
    ) {
    invoke(reject.val, [v("Path d must contain 1–100000 characters")])
    |> ignore
  }
  let tokens : V = sequence([])
  let token : V = make(global_value("RegExp"), [
    v("[MLQCZ]|[+-]?(?:\\d+(?:\\.\\d*)?|\\.\\d+)(?:[eE][+-]?\\d+)?"),
    v("y"),
  ])
  let mut offset : V = v(0)
  let mut previous : V = absent
  while truthy(v(number(offset) < scalar(raw_value, "length"))) {
    let gap : V = lookup(
      call(
        make(global_value("RegExp"), [
          v("^[\\t\\n\\r ]*(?:,[\\t\\n\\r ]*)?"),
          v(""),
        ]),
        "exec",
        [call(raw_value, "slice", [offset])],
      ),
      v(0),
    )
    if truthy(
        then_value(call(gap, "includes", [v(",")]), () => {
          fallback(v(same(previous, absent)), () => {
            v(same(v(type_name(previous)), v("string")))
          })
        }),
      ) {
      invoke(reject.val, [v("Unexpected comma in path")]) |> ignore
    }
    ({
      offset = combine(offset, prop(gap, "length"))
      offset
    })
    |> ignore
    if truthy(v(same(offset, prop(raw_value, "length")))) {
      if truthy(call(gap, "includes", [v(",")])) {
        invoke(reject.val, [v("Trailing path comma")]) |> ignore
      }
      break
    }
    put(token, "lastIndex", offset) |> ignore
    let match_value : V = call(token, "exec", [raw_value])
    if truthy(v(!truthy(match_value))) {
      invoke(reject.val, [
        v("Only absolute M/L/Q/C/Z and finite numeric parameters are supported"),
      ])
      |> ignore
    }
    let value : V = lookup(match_value, v(0))
    ({
      offset = prop(token, "lastIndex")
      offset
    })
    |> ignore
    if truthy(
        call(make(global_value("RegExp"), [v("^[MLQCZ]$"), v("")]), "test", [
          value,
        ]),
      ) {
      if truthy(call(gap, "includes", [v(",")])) {
        invoke(reject.val, [v("Comma cannot precede a path command")]) |> ignore
      }
      call(tokens, "push", [value]) |> ignore
    } else {
      let n : V = invoke(global_value("Number"), [value])
      if truthy(
          fallback(v(!truthy(call(global_value("Number"), "isFinite", [n]))), () => {
            then_value(v(same(n, v(0))), () => {
              call(make(global_value("RegExp"), [v("[1-9]"), v("")]), "test", [
                lookup(
                  call(value, "split", [
                    make(global_value("RegExp"), [v("[eE]"), v("")]),
                  ]),
                  v(0),
                ),
              ])
            })
          }),
        ) {
        invoke(reject.val, [
          v("Path coordinate overflows or underflows binary64"),
        ])
        |> ignore
      }
      call(tokens, "push", [n]) |> ignore
    }
    ({
      previous = call(tokens, "at", [v(-1.0)])
      previous
    })
    |> ignore
    if truthy(v(scalar(tokens, "length") > 4096.0)) {
      invoke(reject.val, [v("Path exceeds 4096 tokens")]) |> ignore
    }
  }
  if truthy(
      fallback(v(!same(lookup(tokens, v(0)), v("M"))), () => {
        v(!same(call(tokens, "at", [v(-1.0)]), v("Z")))
      }),
    ) {
    invoke(reject.val, [
      v("Path must start with absolute M and end with explicit Z"),
    ])
    |> ignore
  }
  let mut i : V = v(1)
  let pair : V = v(fn() -> V {
    if truthy(
        fallback(v(!same(v(type_name(lookup(tokens, i))), v("number"))), () => {
          v(!same(v(type_name(lookup(tokens, combine(i, v(1))))), v("number")))
        }),
      ) {
      invoke(reject.val, [v("Incomplete path coordinate pair")]) |> ignore
    }
    return sequence([
      lookup(
        tokens,
        {
          let prior = i
          ({
            i = combine(i, v(1))
            i
          })
          |> ignore
          prior
        },
      ),
      lookup(
        tokens,
        {
          let prior = i
          ({
            i = combine(i, v(1))
            i
          })
          |> ignore
          prior
        },
      ),
    ])
  })
  let start : V = invoke(pair, [])
  let segments : V = sequence([])
  let mut current_value : V = start
  let mut command : V = v("L")
  while truthy(v(number(i) < scalar(tokens, "length"))) {
    if truthy(v(same(v(type_name(lookup(tokens, i))), v("string")))) {
      ({
        command = lookup(
          tokens,
          {
            let prior = i
            ({
              i = combine(i, v(1))
              i
            })
            |> ignore
            prior
          },
        )
        command
      })
      |> ignore
      if truthy(v(same(command, v("M")))) {
        invoke(reject.val, [v("Multiple contours/subpaths are unsupported")])
        |> ignore
      }
      if truthy(v(same(command, v("Z")))) {
        if truthy(v(!same(i, prop(tokens, "length")))) {
          invoke(reject.val, [v("Z must close the only contour at the end")])
          |> ignore
        }
        break
      }
      if truthy(v(!same(v(type_name(lookup(tokens, i))), v("number")))) {
        invoke(reject.val, [v("Path command requires complete parameters")])
        |> ignore
      }
    }
    let controls : V = sequence([current_value])
    for n = v(0)
        truthy(
         v(
           number(n) <
           number(lookup(obj([("L", v(1)), ("Q", v(2)), ("C", v(3))]), command)),
         ),
       )
        n = v(number(n) + 1.0) {
      call(controls, "push", [invoke(pair, [])]) |> ignore
    }
    if truthy(
        call(controls, "every", [
          v(fn(point : V) -> V {
            return invoke(equal.val, [point, current_value])
          }),
        ]),
      ) {
      invoke(reject.val, [v("Zero-length path segment is unsupported")])
      |> ignore
    }
    call(segments, "push", [obj([("command", command), ("controls", controls)])])
    |> ignore
    ({
      current_value = call(controls, "at", [v(-1.0)])
      current_value
    })
    |> ignore
    if truthy(v(scalar(segments, "length") > 512.0)) {
      invoke(reject.val, [v("Path exceeds 512 source segments")]) |> ignore
    }
  }
  if truthy(v(!truthy(prop(segments, "length")))) {
    invoke(reject.val, [v("Path must contain drawing segments")]) |> ignore
  }
  return obj([("start", start), ("segments", segments), ("closed", v(true))])
}

///|
fn distance_to_chord(point : V, a : V, b : V) -> V {
  let dx : V = v(number(lookup(b, v(0))) - number(lookup(a, v(0))))
  let dy : V = v(number(lookup(b, v(1))) - number(lookup(a, v(1))))
  let length : V = combine(
    v(number(dx) * number(dx)),
    v(number(dy) * number(dy)),
  )
  let t : V = if truthy(v(same(length, v(0)))) {
    v(0)
  } else {
    call(global_value("Math"), "max", [
      v(0),
      call(global_value("Math"), "min", [
        v(1),
        v(
          number(
            combine(
              v(
                (number(lookup(point, v(0))) - number(lookup(a, v(0)))) *
                number(dx),
              ),
              v(
                (number(lookup(point, v(1))) - number(lookup(a, v(1)))) *
                number(dy),
              ),
            ),
          ) /
          number(length),
        ),
      ]),
    ])
  }
  return call(global_value("Math"), "hypot", [
    v(
      number(lookup(point, v(0))) -
      number(combine(lookup(a, v(0)), v(number(t) * number(dx)))),
    ),
    v(
      number(lookup(point, v(1))) -
      number(combine(lookup(a, v(1)), v(number(t) * number(dy)))),
    ),
  ])
}

///|
fn split(controls : V) -> V {
  let left : V = sequence([lookup(controls, v(0))])
  let right : V = sequence([call(controls, "at", [v(-1.0)])])
  let mut row : V = controls
  while truthy(v(scalar(row, "length") > 1.0)) {
    ({
      row = call(call(row, "slice", [v(1)]), "map", [
        v(fn(point : V, i : V) -> V {
          return invoke(midpoint.val, [lookup(row, i), point])
        }),
      ])
      row
    })
    |> ignore
    call(left, "push", [lookup(row, v(0))]) |> ignore
    call(right, "unshift", [call(row, "at", [v(-1.0)])]) |> ignore
  }
  return sequence([left, right])
}

///|
fn hull(points : V) -> V {
  let unique : V = call(
    call(points, "filter", [
      v(fn(p : V, i : V) -> V {
        return v(
          !truthy(
            call(call(points, "slice", [v(0), i]), "some", [
              v(fn(q : V) -> V { return invoke(equal.val, [p, q]) }),
            ]),
          ),
        )
      }),
    ]),
    "sort",
    [
      v(fn(a : V, b : V) -> V {
        return fallback(v(number(lookup(a, v(0))) - number(lookup(b, v(0)))), () => {
          v(number(lookup(a, v(1))) - number(lookup(b, v(1))))
        })
      }),
    ],
  )
  let cross : V = v(fn(a : V, b : V, c : V) -> V {
    return v(
      (number(lookup(b, v(0))) - number(lookup(a, v(0)))) *
      (number(lookup(c, v(1))) - number(lookup(a, v(1)))) -
      (number(lookup(b, v(1))) - number(lookup(a, v(1)))) *
      (number(lookup(c, v(0))) - number(lookup(a, v(0)))),
    )
  })
  let half : V = v(fn(rows : V) -> V {
    let out_value : V = sequence([])
    for p in entries(rows) {
      while truthy(
              then_value(v(scalar(out_value, "length") >= 2.0), () => {
                v(
                  number(
                    invoke(cross, [
                      call(out_value, "at", [v(-2.0)]),
                      call(out_value, "at", [v(-1.0)]),
                      p,
                    ]),
                  ) <=
                  0.0,
                )
              }),
            ) {
        call(out_value, "pop", []) |> ignore
      }
      call(out_value, "push", [p]) |> ignore
    }
    return out_value
  })
  return if truthy(v(scalar(unique, "length") <= 2.0)) {
    unique
  } else {
    sequence(
      spread([
        v(
          call(global_value("Array"), "from", [
            call(invoke(half, [unique]), "slice", [v(0), v(-1.0)]),
          ]),
        ),
        v(
          call(global_value("Array"), "from", [
            call(
              invoke(half, [
                call(
                  sequence(
                    spread([v(call(global_value("Array"), "from", [unique]))]).cast(),
                  ),
                  "reverse",
                  [],
                ),
              ]),
              "slice",
              [v(0), v(-1.0)],
            ),
          ]),
        ),
      ]).cast(),
    )
  }
}

///|
fn separate_hulls(a : V, b : V, shared : V, guard_value : V) -> V {
  let axes : V = sequence([])
  for polygon in entries(sequence([a, b])) {
    for i = v(0)
        truthy(v(number(i) < scalar(polygon, "length")))
        i = v(number(i) + 1.0) {
      let p : V = lookup(polygon, i)
      let q : V = lookup(
        polygon,
        v(number(combine(i, v(1))).mod(scalar(polygon, "length"))),
      )
      let dx : V = v(number(lookup(q, v(0))) - number(lookup(p, v(0))))
      let dy : V = v(number(lookup(q, v(1))) - number(lookup(p, v(1))))
      let length : V = call(global_value("Math"), "hypot", [dx, dy])
      if truthy(length) {
        call(axes, "push", [
          sequence([
            v(-number(dy) / number(length)),
            v(number(dx) / number(length)),
          ]),
        ])
        |> ignore
        if truthy(v(same(prop(polygon, "length"), v(2)))) {
          call(axes, "push", [
            sequence([
              v(number(dx) / number(length)),
              v(number(dy) / number(length)),
            ]),
          ])
          |> ignore
        }
      }
    }
  }
  for axis in entries(axes) {
    let project : V = v(fn(p : V) -> V {
      return combine(
        v(number(lookup(p, v(0))) * number(lookup(axis, v(0)))),
        v(number(lookup(p, v(1))) * number(lookup(axis, v(1)))),
      )
    })
    let aa : V = call(a, "map", [project])
    let bb : V = call(b, "map", [project])
    let amin : V = call(
      global_value("Math"),
      "min",
      spread([v(call(global_value("Array"), "from", [aa]))]).cast(),
    )
    let amax : V = call(
      global_value("Math"),
      "max",
      spread([v(call(global_value("Array"), "from", [aa]))]).cast(),
    )
    let bmin : V = call(
      global_value("Math"),
      "min",
      spread([v(call(global_value("Array"), "from", [bb]))]).cast(),
    )
    let bmax : V = call(
      global_value("Math"),
      "max",
      spread([v(call(global_value("Array"), "from", [bb]))]).cast(),
    )
    if truthy(
        fallback(v(number(bmin) - number(amax) > number(guard_value)), () => {
          v(number(amin) - number(bmax) > number(guard_value))
        }),
      ) {
      return v(true)
    }
    if truthy(v(!truthy(shared))) {
      continue
    }
    let only_shared : V = v(fn(polygon : V, values : V, edge : V) -> V {
      return call(polygon, "every", [
        v(fn(p : V, i : V) -> V {
          return fallback(
            v(
              number(
                call(global_value("Math"), "abs", [
                  v(number(lookup(values, i)) - number(edge)),
                ]),
              ) >
              number(guard_value),
            ),
            () => {
              v(
                number(
                  call(global_value("Math"), "hypot", [
                    v(number(lookup(p, v(0))) - number(lookup(shared, v(0)))),
                    v(number(lookup(p, v(1))) - number(lookup(shared, v(1)))),
                  ]),
                ) <=
                number(guard_value),
              )
            },
          )
        }),
      ])
    })
    if truthy(
        then_value(v(number(amax) <= number(bmin)), () => {
          fallback(invoke(only_shared, [a, aa, amax]), () => {
            invoke(only_shared, [b, bb, bmin])
          })
        }),
      ) {
      return v(true)
    }
    if truthy(
        then_value(v(number(bmax) <= number(amin)), () => {
          fallback(invoke(only_shared, [b, bb, bmax]), () => {
            invoke(only_shared, [a, aa, amin])
          })
        }),
      ) {
      return v(true)
    }
  }
  return v(false)
}

///|
fn flatten_absolute_path(parsed : V, arg_1 : V) -> V {
  let group_5666 : V = arg_1
  let scale : V = prop(group_5666, "scale")
  let units : V = prop(group_5666, "units")
  let max_error : V = prop(group_5666, "max_error")
  let factor : V = lookup(
    obj([("mm", v(1)), ("cm", v(10)), ("m", v(1000)), ("in", v(25.4))]),
    units,
  )
  if truthy(v(!same(v(type_name(factor)), v("number")))) {
    invoke(reject.val, [v("Explicit units required: mm, cm, m or in")])
    |> ignore
  }
  if truthy(
      fallback(
        fallback(
          fallback(v(!same(v(type_name(max_error)), v("number"))), () => {
            v(!truthy(call(global_value("Number"), "isFinite", [max_error])))
          }),
          () => v(number(max_error) * number(factor) < 0.000001),
        ),
        () => v(number(max_error) * number(factor) > 1000000.0),
      ),
    ) {
    invoke(reject.val, [
      v(
        "Path max_error must be explicit, positive and between 0.000001 and 1000000 mm in selected units",
      ),
    ])
    |> ignore
  }
  if truthy(
      fallback(
        fallback(v(!same(v(type_name(scale)), v("number"))), () => {
          v(!truthy(call(global_value("Number"), "isFinite", [scale])))
        }),
        () => v(number(scale) <= 0.0),
      ),
    ) {
    invoke(reject.val, [v("Path scale must be positive and finite")]) |> ignore
  }
  let convert : V = v(fn(point : V) -> V {
    return call(point, "map", [
      v(fn(n : V) -> V {
        let result_value : V = v(number(n) * number(scale))
        if truthy(
            fallback(
              fallback(
                v(
                  !truthy(
                    call(global_value("Number"), "isFinite", [result_value]),
                  ),
                ),
                () => {
                  v(
                    number(
                      call(global_value("Math"), "abs", [
                        v(number(result_value) * number(factor)),
                      ]),
                    ) >
                    1000000.0,
                  )
                },
              ),
              () => {
                then_value(v(!same(n, v(0))), () => v(same(result_value, v(0))))
              },
            ),
          ) {
          invoke(reject.val, [
            v(
              "Scaled path controls must stay within ±1000000 mm without underflow",
            ),
          ])
          |> ignore
        }
        return if truthy(v(same(result_value, v(0)))) {
          v(0)
        } else {
          result_value
        }
      }),
    ])
  })
  let segments : V = call(prop(parsed, "segments"), "map", [
    v(fn(segment : V) -> V {
      return merge([
        obj([]),
        segment,
        obj([("controls", call(prop(segment, "controls"), "map", [convert]))]),
      ])
    }),
  ])
  let magnitude : V = call(
    global_value("Math"),
    "max",
    spread([
      sequence([v(1.0 / number(factor))]),
      v(
        call(global_value("Array"), "from", [
          call(segments, "flatMap", [
            v(fn(segment : V) -> V {
              return call(call(prop(segment, "controls"), "flat", []), "map", [
                prop(global_value("Math"), "abs"),
              ])
            }),
          ]),
        ]),
      ),
    ]).cast(),
  )
  let numerical_guard : V = v(
    number(magnitude) * number(prop(global_value("Number"), "EPSILON")) * 128.0,
  )
  if truthy(v(number(numerical_guard) >= number(max_error) / 4.0)) {
    invoke(reject.val, [
      v(
        "Requested path tolerance is too small for these coordinates in binary64",
      ),
    ])
    |> ignore
  }
  let points : V = sequence([invoke(convert, [prop(parsed, "start")])])
  let lineage : V = sequence([])
  let leaves : V = sequence([])
  let mut max_bound : V = v(0)
  let append : V = v(fn(
    controls : V,
    source_segment : V,
    t0 : V,
    t1 : V,
    bound : V,
  ) -> V {
    let point : V = call(controls, "at", [v(-1.0)])
    if truthy(invoke(equal.val, [point, call(points, "at", [v(-1.0)])])) {
      invoke(reject.val, [
        v(
          "Flattening produced duplicate points; choose a different source/tolerance explicitly",
        ),
      ])
      |> ignore
    }
    call(points, "push", [point]) |> ignore
    call(lineage, "push", [
      obj([
        ("source_segment", source_segment),
        ("t0", t0),
        ("t1", t1),
        ("control_hull_bound", bound),
      ]),
    ])
    |> ignore
    call(leaves, "push", [controls]) |> ignore
    ({
      max_bound = call(global_value("Math"), "max", [max_bound, bound])
      max_bound
    })
    |> ignore
    if truthy(v(scalar(points, "length") > 129.0)) {
      invoke(reject.val, [
        v(
          "Path tolerance requires more than 128 profile vertices; tolerance is never relaxed automatically",
        ),
      ])
      |> ignore
    }
    undef()
  })
  let mut visit : V = undef()
  visit = v(fn(
    controls : V,
    depth : V,
    source_segment : V,
    t0 : V,
    t1 : V,
  ) -> V {
    let bound : V = combine(
      call(
        global_value("Math"),
        "max",
        spread([
          sequence([v(0)]),
          v(
            call(global_value("Array"), "from", [
              call(call(controls, "slice", [v(1), v(-1.0)]), "map", [
                v(fn(p : V) -> V {
                  return distance_to_chord(
                    p,
                    lookup(controls, v(0)),
                    call(controls, "at", [v(-1.0)]),
                  )
                }),
              ]),
            ]),
          ),
        ]).cast(),
      ),
      numerical_guard,
    )
    let delta : V = sequence([
      v(
        number(lookup(call(controls, "at", [v(-1.0)]), v(0))) -
        number(lookup(lookup(controls, v(0)), v(0))),
      ),
      v(
        number(lookup(call(controls, "at", [v(-1.0)]), v(1))) -
        number(lookup(lookup(controls, v(0)), v(1))),
      ),
    ])
    let monotone : V = then_value(
      v(
        !truthy(
          invoke(equal.val, [
            lookup(controls, v(0)),
            call(controls, "at", [v(-1.0)]),
          ]),
        ),
      ),
      () => {
        call(call(controls, "slice", [v(1)]), "every", [
          v(fn(p : V, i : V) -> V {
            return v(
              number(
                combine(
                  v(
                    (
                      number(lookup(p, v(0))) -
                      number(lookup(lookup(controls, i), v(0)))
                    ) *
                    number(lookup(delta, v(0))),
                  ),
                  v(
                    (
                      number(lookup(p, v(1))) -
                      number(lookup(lookup(controls, i), v(1)))
                    ) *
                    number(lookup(delta, v(1))),
                  ),
                ),
              ) >=
              0.0,
            )
          }),
        ])
      },
    )
    if truthy(then_value(v(number(bound) <= number(max_error)), () => monotone)) {
      invoke(append, [controls, source_segment, t0, t1, bound]) |> ignore
      return undef()
    }
    if truthy(v(number(depth) >= 16.0)) {
      invoke(reject.val, [
        v("Path tolerance exceeds the 16-level subdivision bound"),
      ])
      |> ignore
    }
    let group_8194 : V = split(controls)
    let left : V = opt(group_8194, "0")
    let right : V = opt(group_8194, "1")
    let middle : V = v(number(combine(t0, t1)) / 2.0)
    invoke(visit, [left, combine(depth, v(1)), source_segment, t0, middle])
    |> ignore
    invoke(visit, [right, combine(depth, v(1)), source_segment, middle, t1])
    |> ignore
    undef()
  })
  for element_8376 in entries(call(segments, "entries", [])) {
    let group_8376 : V = element_8376
    let index : V = opt(group_8376, "0")
    let segment : V = opt(group_8376, "1")
    invoke(visit, [
      prop(segment, "controls"),
      v(0),
      combine(index, v(1)),
      v(0),
      v(1),
    ])
    |> ignore
  }
  let repeated : V = invoke(equal.val, [
    lookup(points, v(0)),
    call(points, "at", [v(-1.0)]),
  ])
  if truthy(repeated) {
    call(points, "pop", []) |> ignore
  }
  if truthy(
      fallback(v(scalar(points, "length") < 3.0), () => {
        v(scalar(points, "length") > 128.0)
      }),
    ) {
    invoke(reject.val, [v("Flattened path needs 3–128 profile vertices")])
    |> ignore
  }
  if truthy(v(!truthy(repeated))) {
    call(leaves, "push", [
      sequence([call(points, "at", [v(-1.0)]), lookup(points, v(0))]),
    ])
    |> ignore
  }
  let hulls : V = call(leaves, "map", [v(hull)])
  for i = v(0)
      truthy(v(number(i) < scalar(leaves, "length")))
      i = v(number(i) + 1.0) {
    for j = combine(i, v(1))
        truthy(v(number(j) < scalar(leaves, "length")))
        j = v(number(j) + 1.0) {
      let shared : V = if truthy(v(same(j, combine(i, v(1))))) {
        call(lookup(leaves, i), "at", [v(-1.0)])
      } else if truthy(
          then_value(v(same(i, v(0))), () => {
            v(same(j, v(scalar(leaves, "length") - 1.0)))
          }),
        ) {
        lookup(points, v(0))
      } else {
        absent
      }
      if truthy(
          v(
            !truthy(
              separate_hulls(
                lookup(hulls, i),
                lookup(hulls, j),
                shared,
                numerical_guard,
              ),
            ),
          ),
        ) {
        invoke(reject.val, [
          v(
            "Path control hulls cross, touch or are too close to establish a simple contour; use a finer explicit tolerance or revise the source",
          ),
        ])
        |> ignore
      }
    }
  }
  return obj([
    ("points", points),
    ("removed_closing_endpoint", repeated),
    (
      "approximation",
      obj([
        ("algorithm", k_path_algorithm.val),
        ("units", units),
        ("max_error", max_error),
        ("numerical_guard", numerical_guard),
        ("maximum_accepted_bound", max_bound),
        ("source_segment_count", prop(segments, "length")),
        (
          "flattened_segment_count",
          combine(
            prop(lineage, "length"),
            if truthy(repeated) {
              v(0)
            } else {
              v(1)
            },
          ),
        ),
        ("vertex_count", prop(points, "length")),
        ("maximum_depth", v(16)),
        ("maximum_vertices", v(128)),
        ("segment_mapping", lineage),
        (
          "closing_segment",
          if truthy(repeated) {
            v("Final source segment returns to start")
          } else {
            v("Explicit Z contributes one exact closing line")
          },
        ),
        (
          "topology_check",
          v(
            "Each accepted leaf is monotone along its chord; pairwise control hulls separate except shared adjacent endpoints. Ambiguous contacts reject conservatively.",
          ),
        ),
        (
          "error_definition",
          v(
            "Maximum Euclidean distance to each accepted endpoint chord is bounded by the Bezier control hull, plus binary64 guard, in selected units. Original decimal coordinates and arithmetic are binary64, not certified engineering tolerances.",
          ),
        ),
      ]),
    ),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  reject.val = v(fn(message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
        v("invalid-reference-svg-path"),
        message,
      ]),
    )
  })
  equal.val = v(fn(a : V, b : V) -> V {
    return then_value(v(same(lookup(a, v(0)), lookup(b, v(0)))), () => {
      v(same(lookup(a, v(1)), lookup(b, v(1))))
    })
  })
  midpoint.val = v(fn(a : V, b : V) -> V {
    return sequence([
      combine(
        v(number(lookup(a, v(0))) / 2.0),
        v(number(lookup(b, v(0))) / 2.0),
      ),
      combine(
        v(number(lookup(a, v(1))) / 2.0),
        v(number(lookup(b, v(1))) / 2.0),
      ),
    ])
  })
  k_path_algorithm.val = v("absolute-bezier-de-casteljau-control-hull.v1")
  obj([
    ("PATH_ALGORITHM", k_path_algorithm.val),
    ("parseAbsolutePath", v(parse_absolute_path)),
    ("flattenAbsolutePath", v(flatten_absolute_path)),
  ])
}
