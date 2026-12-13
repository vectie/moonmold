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
  throw_value,
}

///|
let api_bindings : V = obj([])

///|
let reject : Ref[V] = Ref(undef())

///|
fn array_reference_layout(input : V) -> V {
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
            v(fn(key : V) -> V {
              return v(
                !truthy(
                  call(
                    sequence([
                      v("layout"),
                      v("instance_id"),
                      v("counts"),
                      v("pitch_mm"),
                    ]),
                    "includes",
                    [key],
                  ),
                ),
              )
            }),
          ])
        },
      ),
    ) {
    invoke(reject.val, [v("Expected layout, instance_id, counts and pitch_mm")])
    |> ignore
  }
  let group_654 : V = input
  let counts : V = prop(group_654, "counts")
  let pitch : V = prop(group_654, "pitch_mm")
  if truthy(
      fallback(
        fallback(v(!truthy(call(global_value("Array"), "isArray", [counts]))), () => {
          v(!same(prop(counts, "length"), v(3)))
        }),
        () => {
          call(counts, "some", [
            v(fn(n : V) -> V {
              return fallback(
                fallback(
                  v(!truthy(call(global_value("Number"), "isInteger", [n]))),
                  () => v(number(n) < 1.0),
                ),
                () => v(number(n) > 16.0),
              )
            }),
          ])
        },
      ),
    ) {
    invoke(reject.val, [
      v("counts must contain three integers from 1 through 16"),
    ])
    |> ignore
  }
  if truthy(
      fallback(
        fallback(v(!truthy(call(global_value("Array"), "isArray", [pitch]))), () => {
          v(!same(prop(pitch, "length"), v(3)))
        }),
        () => {
          call(pitch, "some", [
            v(fn(n : V) -> V {
              return fallback(
                fallback(v(!same(v(type_name(n)), v("number"))), () => {
                  v(!truthy(call(global_value("Number"), "isFinite", [n])))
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
      ),
    ) {
    invoke(reject.val, [
      v("pitch_mm must contain three finite numbers within +/-1000000000"),
    ])
    |> ignore
  }
  for axis = v(0); truthy(v(number(axis) < 3.0)); axis = v(number(axis) + 1.0) {
    if truthy(
        then_value(v(number(lookup(counts, axis)) > 1.0), () => {
          v(same(lookup(pitch, axis), v(0)))
        }),
      ) {
      invoke(reject.val, [v("Repeated axes require nonzero pitch_mm")])
      |> ignore
    }
  }
  let count : V = call(counts, "reduce", [
    v(fn(a : V, b : V) -> V { return v(number(a) * number(b)) }),
    v(1),
  ])
  if truthy(v(number(count) < 2.0)) {
    invoke(reject.val, [
      v("Array must contain at least two cells, including the original"),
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
  let before : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "composeReferenceLayout"),
    [prop(input, "layout")],
  )
  let template : V = call(prop(prop(before, "layout"), "instances"), "find", [
    v(fn(item : V) -> V {
      return v(same(prop(item, "id"), prop(input, "instance_id")))
    }),
  ])
  if truthy(v(!truthy(template))) {
    invoke(reject.val, [
      v("instance_id must identify an existing layout instance"),
    ])
    |> ignore
  }
  let ids : V = make(global_value("Set"), [
    call(prop(prop(before, "layout"), "instances"), "map", [
      v(fn(item : V) -> V { return prop(item, "id") }),
    ]),
  ])
  let instances : V = sequence([])
  let cells : V = sequence([])
  let mut next : V = v(1)
  for z = v(0)
      truthy(v(number(z) < number(lookup(counts, v(2)))))
      z = v(number(z) + 1.0) {
    for y = v(0)
        truthy(v(number(y) < number(lookup(counts, v(1)))))
        y = v(number(y) + 1.0) {
      for x = v(0)
          truthy(v(number(x) < number(lookup(counts, v(0)))))
          x = v(number(x) + 1.0) {
        let cell : V = sequence([x, y, z])
        let offset : V = call(cell, "map", [
          v(fn(n : V, i : V) -> V {
            return v(number(n) * number(lookup(pitch, i)))
          }),
        ])
        let mut id : V = prop(template, "id")
        if truthy(fallback(fallback(x, () => y), () => z)) {
          while truthy(call(ids, "has", [v("array-" + string(next))])) {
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
            id = v(
              "array-" +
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
            )
            id
          })
          |> ignore
          call(ids, "add", [id]) |> ignore
          let item : V = invoke(global_value("structuredClone"), [template])
          put(item, "id", id) |> ignore
          put(
            prop(item, "transform"),
            "translation_mm",
            call(prop(prop(template, "transform"), "translation_mm"), "map", [
              v(fn(n : V, i : V) -> V { return combine(n, lookup(offset, i)) }),
            ]),
          )
          |> ignore
          call(instances, "push", [item]) |> ignore
        }
        call(cells, "push", [
          obj([("instance_id", id), ("cell", cell), ("offset_mm", offset)]),
        ])
        |> ignore
      }
    }
  }
  let layout : V = invoke(global_value("structuredClone"), [
    prop(before, "layout"),
  ])
  call(
    prop(layout, "instances"),
    "push",
    spread([v(call(global_value("Array"), "from", [instances]))]).cast(),
  )
  |> ignore
  let result_value : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "composeReferenceLayout"),
    [layout],
  )
  put(
    result_value,
    "array",
    obj([
      ("contract_id", v("moonmold.reference-array-operation.v1")),
      ("parent_layout_sha256", prop(before, "layout_sha256")),
      ("template_instance_id", prop(template, "id")),
      (
        "counts",
        sequence(
          spread([v(call(global_value("Array"), "from", [counts]))]).cast(),
        ),
      ),
      (
        "pitch_mm",
        sequence(
          spread([v(call(global_value("Array"), "from", [pitch]))]).cast(),
        ),
      ),
      ("added_instance_count", prop(instances, "length")),
      ("cells", cells),
      (
        "semantics",
        v(
          "One-time expansion; world-axis pitch between matching origins, not bounding-box clearance. Original retained at cell [0,0,0]. Instances edit independently.",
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
        v("invalid-reference-array"),
        message,
      ]),
    )
  })
  obj([("arrayReferenceLayout", v(array_reference_layout))])
}
