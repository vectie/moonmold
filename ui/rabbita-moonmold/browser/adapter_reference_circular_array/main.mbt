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
  type_name,
  throw_value,
}

///|
let api_bindings : V = obj([])

///|
let reject : Ref[V] = Ref(undef())

///|
fn circular_array_reference_layout(input : V) -> V {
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
                      v("axis"),
                      v("pivot_mm"),
                      v("step_deg"),
                      v("count"),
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
    invoke(reject.val, [
      v("Expected layout, instance_id, axis, pivot_mm, step_deg and count"),
    ])
    |> ignore
  }
  let group_773 : V = input
  let axis : V = prop(group_773, "axis")
  let pivot : V = prop(group_773, "pivot_mm")
  let step : V = prop(group_773, "step_deg")
  let count : V = prop(group_773, "count")
  if truthy(
      v(!truthy(call(sequence([v("x"), v("y"), v("z")]), "includes", [axis]))),
    ) {
    invoke(reject.val, [v("axis must be x, y or z in the world frame")])
    |> ignore
  }
  if truthy(
      fallback(
        fallback(v(!truthy(call(global_value("Array"), "isArray", [pivot]))), () => {
          v(!same(prop(pivot, "length"), v(3)))
        }),
        () => {
          call(pivot, "some", [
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
      v("pivot_mm needs three finite numbers within +/-1000000000"),
    ])
    |> ignore
  }
  if truthy(
      fallback(
        fallback(
          fallback(v(!same(v(type_name(step)), v("number"))), () => {
            v(!truthy(call(global_value("Number"), "isFinite", [step])))
          }),
          () => v(same(step, v(0))),
        ),
        () => v(number(call(global_value("Math"), "abs", [step])) >= 360.0),
      ),
    ) {
    invoke(reject.val, [
      v("step_deg must be nonzero and strictly between -360 and 360 degrees"),
    ])
    |> ignore
  }
  if truthy(
      fallback(
        fallback(
          v(!truthy(call(global_value("Number"), "isInteger", [count]))),
          () => v(number(count) < 2.0),
        ),
        () => v(number(count) > 16.0),
      ),
    ) {
    invoke(reject.val, [
      v("count must be an integer from 2 through 16, including the original"),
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
  let template_index : V = call(
    prop(prop(before, "layout"), "instances"),
    "findIndex",
    [
      v(fn(item : V) -> V {
        return v(same(prop(item, "id"), prop(input, "instance_id")))
      }),
    ],
  )
  if truthy(v(number(template_index) < 0.0)) {
    invoke(reject.val, [
      v("instance_id must identify an existing layout instance"),
    ])
    |> ignore
  }
  let template : V = lookup(
    prop(prop(before, "layout"), "instances"),
    template_index,
  )
  let candidate : V = invoke(global_value("structuredClone"), [
    prop(before, "layout"),
  ])
  let ids : V = make(global_value("Set"), [
    call(prop(candidate, "instances"), "map", [
      v(fn(item : V) -> V { return prop(item, "id") }),
    ]),
  ])
  let placements : V = sequence([
    obj([
      ("instance_id", prop(template, "id")),
      ("index", v(0)),
      ("angle_deg", v(0)),
      (
        "transform",
        invoke(global_value("structuredClone"), [prop(template, "transform")]),
      ),
    ]),
  ])
  let single : V = merge([
    obj([]),
    prop(before, "layout"),
    obj([("instances", sequence([template]))]),
  ])
  let mut next : V = v(1)
  for index = v(1)
      truthy(v(number(index) < number(count)))
      index = v(number(index) + 1.0) {
    let angle : V = v(number(index) * number(step))
    let rotation : V = sequence([v(0), v(0), v(0)])
    put(rotation, string(call(v("xyz"), "indexOf", [axis])), angle) |> ignore
    let moved : V = invoke(
      prop(prop(api_bindings, "dependency_2"), "moveReferenceArrangement"),
      [
        obj([
          ("layout", single),
          ("instance_ids", sequence([prop(template, "id")])),
          ("pivot_mm", pivot),
          ("rotation_deg", rotation),
          ("translation_mm", sequence([v(0), v(0), v(0)])),
        ]),
      ],
    )
    let copy : V = invoke(global_value("structuredClone"), [
      lookup(prop(prop(moved, "layout"), "instances"), v(0)),
    ])
    while truthy(call(ids, "has", [v("circular-" + string(next))])) {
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
    put(
      copy,
      "id",
      v(
        "circular-" +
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
    call(ids, "add", [prop(copy, "id")]) |> ignore
    call(prop(candidate, "instances"), "push", [copy]) |> ignore
    call(placements, "push", [
      obj([
        ("instance_id", prop(copy, "id")),
        ("index", index),
        ("angle_deg", angle),
        (
          "transform",
          invoke(global_value("structuredClone"), [prop(copy, "transform")]),
        ),
      ]),
    ])
    |> ignore
  }
  let result_value : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "composeReferenceLayout"),
    [candidate],
  )
  put(
    result_value,
    "circular_array",
    obj([
      ("contract_id", v("moonmold.reference-circular-array-operation.v1")),
      ("parent_layout_sha256", prop(before, "layout_sha256")),
      ("parent_geometry_sha256", prop(before, "geometry_sha256")),
      ("layout_sha256", prop(result_value, "layout_sha256")),
      ("geometry_sha256", prop(result_value, "geometry_sha256")),
      ("template_instance_id", prop(template, "id")),
      (
        "source_sha256",
        prop(lookup(prop(before, "parts"), template_index), "source_sha256"),
      ),
      ("axis", axis),
      (
        "pivot_mm",
        sequence(
          spread([v(call(global_value("Array"), "from", [pivot]))]).cast(),
        ),
      ),
      ("step_deg", step),
      ("count", count),
      ("added_instance_count", v(number(count) - 1.0)),
      ("placements", placements),
      ("frame", v("right-handed world XYZ in millimetres, Z-up")),
      (
        "semantics",
        v(
          "One-time circular expansion. Count includes the unchanged original at angle zero. Each copy rotates both position and orientation about the same world-axis line through the pivot, from the original placement; all placements edit independently.",
        ),
      ),
      (
        "limits",
        sequence([
          v(
            "Overlaps, repeated turns and axis-coincident geometry are retained; no deduplication or collision assessment",
          ),
          v(
            "IEEE double-precision rotations and Euler decomposition may leave rounding residuals",
          ),
          v(
            "Editable layout stores resulting placements; retain this report for operation lineage",
          ),
        ]),
      ),
      ("physical_authority", v(false)),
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
        v("invalid-reference-circular-array"),
        message,
      ]),
    )
  })
  obj([("circularArrayReferenceLayout", v(circular_array_reference_layout))])
}
