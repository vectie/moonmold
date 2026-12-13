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
  spread,
  fallback,
  then_value,
  type_name,
  scalar,
  throw_value,
}

///|
let api_bindings : V = obj([])

///|
let reject : Ref[V] = Ref(undef())

///|
fn array_reference_path(input : V) -> V {
  if truthy(
      fallback(
        fallback(
          fallback(v(!truthy(input)), () => {
            v(!same(v(type_name(input)), v("object")))
          }),
          () => call(global_value("Array"), "isArray", [input]),
        ),
        () => {
          call(call(global_value("Object"), "keys", [input]), "some", [
            v(fn(k : V) -> V {
              return v(
                !truthy(
                  call(
                    sequence([
                      v("layout"),
                      v("instance_id"),
                      v("points_mm"),
                      v("count"),
                    ]),
                    "includes",
                    [k],
                  ),
                ),
              )
            }),
          ])
        },
      ),
    ) {
    invoke(reject.val, [v("Expected layout, instance_id, points_mm and count")])
    |> ignore
  }
  let group_651 : V = input
  let points : V = prop(group_651, "points_mm")
  let count : V = prop(group_651, "count")
  if truthy(
      fallback(
        fallback(
          v(!truthy(call(global_value("Number"), "isInteger", [count]))),
          () => v(number(count) < 2.0),
        ),
        () => v(number(count) > 16.0),
      ),
    ) {
    invoke(reject.val, [v("count must be an integer from 2 through 16")])
    |> ignore
  }
  if truthy(
      fallback(
        fallback(
          fallback(
            v(!truthy(call(global_value("Array"), "isArray", [points]))),
            () => v(scalar(points, "length") < 2.0),
          ),
          () => v(scalar(points, "length") > 64.0),
        ),
        () => {
          call(points, "some", [
            v(fn(p : V) -> V {
              return fallback(
                fallback(
                  v(!truthy(call(global_value("Array"), "isArray", [p]))),
                  () => v(!same(prop(p, "length"), v(3))),
                ),
                () => {
                  call(p, "some", [
                    v(fn(n : V) -> V {
                      return fallback(
                        fallback(v(!same(v(type_name(n)), v("number"))), () => {
                          v(
                            !truthy(
                              call(global_value("Number"), "isFinite", [n]),
                            ),
                          )
                        }),
                        () => {
                          v(
                            number(call(global_value("Math"), "abs", [n])) >
                            1000000000.0,
                          )
                        },
                      )
                    }),
                  ])
                },
              )
            }),
          ])
        },
      ),
    ) {
    invoke(reject.val, [
      v(
        "points_mm needs 2 through 64 world points with three finite coordinates within +/-1000000000",
      ),
    ])
    |> ignore
  }
  if truthy(
      fallback(
        v(
          !truthy(
            call(global_value("Array"), "isArray", [
              opt(prop(input, "layout"), "instances"),
            ]),
          ),
        ),
        () => {
          v(
            number(
              combine(
                prop(prop(prop(input, "layout"), "instances"), "length"),
                count,
              ),
            ) -
            1.0 >
            16.0,
          )
        },
      ),
    ) {
    invoke(reject.val, [v("Expanded layout exceeds 16 instances")]) |> ignore
  }
  let lengths : V = call(call(points, "slice", [v(1)]), "map", [
    v(fn(p : V, i : V) -> V {
      return call(
        global_value("Math"),
        "hypot",
        spread([
          v(
            call(global_value("Array"), "from", [
              call(p, "map", [
                v(fn(n : V, a : V) -> V {
                  return v(number(n) - number(lookup(lookup(points, i), a)))
                }),
              ]),
            ]),
          ),
        ]).cast(),
      )
    }),
  ])
  if truthy(
      call(lengths, "some", [v(fn(n : V) -> V { return v(same(n, v(0))) })]),
    ) {
    invoke(reject.val, [v("Consecutive path points must be distinct")])
    |> ignore
  }
  let total : V = call(lengths, "reduce", [
    v(fn(a : V, b : V) -> V { return combine(a, b) }),
    v(0),
  ])
  let before : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "composeReferenceLayout"),
    [prop(input, "layout")],
  )
  let template : V = call(prop(prop(before, "layout"), "instances"), "find", [
    v(fn(i : V) -> V {
      return v(same(prop(i, "id"), prop(input, "instance_id")))
    }),
  ])
  if truthy(v(!truthy(template))) {
    invoke(reject.val, [
      v("instance_id must identify an existing layout instance"),
    ])
    |> ignore
  }
  let layout : V = invoke(global_value("structuredClone"), [
    prop(before, "layout"),
  ])
  let ids : V = make(global_value("Set"), [
    call(prop(layout, "instances"), "map", [
      v(fn(i : V) -> V { return prop(i, "id") }),
    ]),
  ])
  let samples : V = sequence([])
  let mut next : V = v(1)
  for index = v(0)
      truthy(v(number(index) < number(count)))
      index = v(number(index) + 1.0) {
    let distance : V = v(number(total) * number(index) / (number(count) - 1.0))
    let mut segment : V = v(0)
    let mut start : V = v(0)
    while truthy(
            then_value(v(number(segment) < scalar(lengths, "length") - 1.0), () => {
              v(
                number(combine(start, lookup(lengths, segment))) <
                number(distance),
              )
            }),
          ) {
      ({
        start = combine(
          start,
          lookup(
            lengths,
            {
              let prior = segment
              ({
                segment = combine(segment, v(1))
                segment
              })
              |> ignore
              prior
            },
          ),
        )
        start
      })
      |> ignore
    }
    let t : V = call(global_value("Math"), "min", [
      v(1),
      call(global_value("Math"), "max", [
        v(0),
        v((number(distance) - number(start)) / number(lookup(lengths, segment))),
      ]),
    ])
    let point : V = if truthy(v(same(index, v(number(count) - 1.0)))) {
      sequence(
        spread([
          v(
            call(global_value("Array"), "from", [call(points, "at", [v(-1.0)])]),
          ),
        ]).cast(),
      )
    } else {
      call(lookup(points, segment), "map", [
        v(fn(n : V, a : V) -> V {
          return combine(
            n,
            v(
              (
                number(lookup(lookup(points, combine(segment, v(1))), a)) -
                number(n)
              ) *
              number(t),
            ),
          )
        }),
      ])
    }
    let mut item : V = undef()
    if truthy(v(same(index, v(0)))) {
      ({
        item = call(prop(layout, "instances"), "find", [
          v(fn(i : V) -> V {
            return v(same(prop(i, "id"), prop(template, "id")))
          }),
        ])
        item
      })
      |> ignore
    } else {
      while truthy(call(ids, "has", [v("path-" + string(next))])) {
        ({
          let prior = next
          ({
            next = combine(next, v(1))
            next
          })
          |> ignore
          prior
        })
        |> ignore
      }
      ({
        item = invoke(global_value("structuredClone"), [template])
        item
      })
      |> ignore
      put(
        item,
        "id",
        v(
          "path-" +
          string(
            {
              let prior = next
              ({
                next = combine(next, v(1))
                next
              })
              |> ignore
              prior
            },
          ),
        ),
      )
      |> ignore
      call(ids, "add", [prop(item, "id")]) |> ignore
      call(prop(layout, "instances"), "push", [item]) |> ignore
    }
    put(prop(item, "transform"), "translation_mm", point) |> ignore
    call(samples, "push", [
      obj([
        ("instance_id", prop(item, "id")),
        ("distance_mm", distance),
        ("segment_index", segment),
        (
          "origin_mm",
          sequence(
            spread([v(call(global_value("Array"), "from", [point]))]).cast(),
          ),
        ),
      ]),
    ])
    |> ignore
  }
  let result_value : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "composeReferenceLayout"),
    [layout],
  )
  put(
    result_value,
    "path_array",
    obj([
      ("contract_id", v("moonmold.reference-path-array.v1")),
      ("parent_layout_sha256", prop(before, "layout_sha256")),
      ("template_instance_id", prop(template, "id")),
      ("points_mm", invoke(global_value("structuredClone"), [points])),
      ("count", count),
      ("path_length_mm", total),
      ("spacing_mm", v(number(total) / (number(count) - 1.0))),
      ("samples", samples),
      (
        "semantics",
        v(
          "Equal arc-length placement including both endpoints. Moves the template origin to the first point; appends independent copies. Original scale and rotation retained. No tangent alignment, collision avoidance, bending, engineering or manufacturing qualification.",
        ),
      ),
    ]),
  )
  |> ignore
  return result_value
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  reject.val = v(fn(message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
        v("invalid-reference-path-array"),
        message,
      ]),
    )
  })
  obj([("arrayReferencePath", v(array_reference_path))])
}
