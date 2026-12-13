///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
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
  default_value,
  type_name,
  scalar,
  throw_value,
}

///|
let api_bindings : V = obj([])

///|
let reject : Ref[V] = Ref(undef())

///|
fn vector(value : V, label : V, arg_2 : V) -> V {
  let bounded : V = default_value(arg_2, () => v(false))
  if truthy(
      fallback(
        fallback(v(!truthy(call(global_value("Array"), "isArray", [value]))), () => {
          v(!same(prop(value, "length"), v(3)))
        }),
        () => {
          call(value, "some", [
            v(fn(n : V) -> V {
              return fallback(
                fallback(v(!same(v(type_name(n)), v("number"))), () => {
                  v(!truthy(call(global_value("Number"), "isFinite", [n])))
                }),
                () => {
                  then_value(bounded, () => {
                    v(
                      number(call(global_value("Math"), "abs", [n])) >
                      1000000000.0,
                    )
                  })
                },
              )
            }),
          ])
        },
      ),
    ) {
    invoke(reject.val, [
      v(
        string(label) +
        " needs three finite numbers" +
        string(
          if truthy(bounded) {
            v(" within ±1000000000 mm")
          } else {
            v("")
          },
        ),
      ),
    ])
    |> ignore
  }
  return sequence(
    spread([v(call(global_value("Array"), "from", [value]))]).cast(),
  )
}

///|
fn move_reference_arrangement(input : V) -> V {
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
                      v("instance_ids"),
                      v("pivot_mm"),
                      v("rotation_deg"),
                      v("translation_mm"),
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
      v("Arrangement request has an invalid or unknown field"),
    ])
    |> ignore
  }
  let group_1155 : V = input
  let instance_ids : V = prop(group_1155, "instance_ids")
  if truthy(
      fallback(
        fallback(
          fallback(
            fallback(
              v(!truthy(call(global_value("Array"), "isArray", [instance_ids]))),
              () => v(!truthy(prop(instance_ids, "length"))),
            ),
            () => v(scalar(instance_ids, "length") > 16.0),
          ),
          () => {
            call(instance_ids, "some", [
              v(fn(id : V) -> V {
                return v(!same(v(type_name(id)), v("string")))
              }),
            ])
          },
        ),
        () => {
          v(
            !same(
              prop(make(global_value("Set"), [instance_ids]), "size"),
              prop(instance_ids, "length"),
            ),
          )
        },
      ),
    ) {
    invoke(reject.val, [v("instance_ids needs 1–16 unique instance IDs")])
    |> ignore
  }
  let pivot : V = vector(prop(input, "pivot_mm"), v("pivot_mm"), v(true))
  let rotation : V = vector(
    prop(input, "rotation_deg"),
    v("rotation_deg"),
    undef(),
  )
  let translation : V = vector(
    prop(input, "translation_mm"),
    v("translation_mm"),
    v(true),
  )
  let before : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "composeReferenceLayout"),
    [prop(input, "layout")],
  )
  if truthy(
      call(instance_ids, "some", [
        v(fn(id : V) -> V {
          return v(
            !truthy(
              call(prop(before, "parts"), "some", [
                v(fn(part : V) -> V { return v(same(prop(part, "id"), id)) }),
              ]),
            ),
          )
        }),
      ]),
    ) {
    invoke(reject.val, [v("Every chosen instance must exist in the layout")])
    |> ignore
  }
  let chosen : V = make(global_value("Set"), [instance_ids])
  let changes : V = sequence([])
  let no_rotation : V = call(rotation, "every", [
    v(fn(n : V) -> V { return v(same(v(number(n).mod(360.0)), v(0))) }),
  ])
  let candidate : V = invoke(global_value("structuredClone"), [
    prop(before, "layout"),
  ])
  for index = v(0)
      truthy(v(number(index) < scalar(prop(candidate, "instances"), "length")))
      index = v(number(index) + 1.0) {
    let item : V = lookup(prop(candidate, "instances"), index)
    if truthy(v(!truthy(call(chosen, "has", [prop(item, "id")])))) {
      continue
    }
    let old : V = invoke(global_value("structuredClone"), [
      prop(item, "transform"),
    ])
    if truthy(no_rotation) {
      put(
        prop(item, "transform"),
        "translation_mm",
        call(prop(old, "translation_mm"), "map", [
          v(fn(n : V, i : V) -> V { return combine(n, lookup(translation, i)) }),
        ]),
      )
      |> ignore
    } else {
      let angles : V = invoke(
        prop(prop(api_bindings, "dependency_3"), "composeReferenceRotations"),
        [prop(old, "rotation_deg"), rotation],
      )
      let mesh : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "importReferenceMesh"),
        [prop(item, "source")],
      )
      let local_value : V = call(prop(mesh, "vertices"), "map", [
        v(fn(p : V) -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_3"), "rotateReferencePoint"),
            [
              call(p, "map", [
                v(fn(n : V) -> V {
                  return v(number(n) * number(prop(old, "scale")))
                }),
              ]),
              angles,
            ],
          )
        }),
      ])
      let min : V = call(sequence([v(0), v(1), v(2)]), "map", [
        v(fn(i : V) -> V {
          return call(
            global_value("Math"),
            "min",
            spread([
              v(
                call(global_value("Array"), "from", [
                  call(local_value, "map", [
                    v(fn(p : V) -> V { return lookup(p, i) }),
                  ]),
                ]),
              ),
            ]).cast(),
          )
        }),
      ])
      let max : V = call(sequence([v(0), v(1), v(2)]), "map", [
        v(fn(i : V) -> V {
          return call(
            global_value("Math"),
            "max",
            spread([
              v(
                call(global_value("Array"), "from", [
                  call(local_value, "map", [
                    v(fn(p : V) -> V { return lookup(p, i) }),
                  ]),
                ]),
              ),
            ]).cast(),
          )
        }),
      ])
      let ground : V = if truthy(prop(old, "center_and_ground")) {
        sequence([
          v(-number(combine(lookup(min, v(0)), lookup(max, v(0)))) / 2.0),
          v(-number(combine(lookup(min, v(1)), lookup(max, v(1)))) / 2.0),
          v(-number(lookup(min, v(2)))),
        ])
      } else {
        sequence([v(0), v(0), v(0)])
      }
      let anchor : V = lookup(
        prop(before, "vertices"),
        prop(
          prop(lookup(prop(before, "parts"), index), "vertex_range"),
          "start",
        ),
      )
      let turned : V = invoke(
        prop(prop(api_bindings, "dependency_3"), "rotateReferencePoint"),
        [
          call(anchor, "map", [
            v(fn(n : V, i : V) -> V {
              return v(number(n) - number(lookup(pivot, i)))
            }),
          ]),
          rotation,
        ],
      )
      let target : V = call(turned, "map", [
        v(fn(n : V, i : V) -> V {
          return combine(combine(n, lookup(pivot, i)), lookup(translation, i))
        }),
      ])
      put(prop(item, "transform"), "rotation_deg", angles) |> ignore
      put(
        prop(item, "transform"),
        "translation_mm",
        call(target, "map", [
          v(fn(n : V, i : V) -> V {
            return v(
              number(n) -
              number(lookup(lookup(local_value, v(0)), i)) -
              number(lookup(ground, i)),
            )
          }),
        ]),
      )
      |> ignore
    }
    call(changes, "push", [
      obj([
        ("instance_id", prop(item, "id")),
        ("before_transform", old),
        (
          "after_transform",
          invoke(global_value("structuredClone"), [prop(item, "transform")]),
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
    "arrangement",
    obj([
      ("contract_id", v("moonmold.reference-arrangement-edit.v1")),
      ("parent_layout_sha256", prop(before, "layout_sha256")),
      ("parent_geometry_sha256", prop(before, "geometry_sha256")),
      ("layout_sha256", prop(result_value, "layout_sha256")),
      ("geometry_sha256", prop(result_value, "geometry_sha256")),
      (
        "instance_ids",
        call(changes, "map", [
          v(fn(change : V) -> V { return prop(change, "instance_id") }),
        ]),
      ),
      ("pivot_mm", pivot),
      ("rotation_deg", rotation),
      ("translation_mm", translation),
      ("instances", changes),
      ("frame", v("right-handed world XYZ in millimetres, Z-up")),
      (
        "operation_order",
        v(
          "Subtract shared pivot; rotate world X then Y then Z; add pivot; translate world XYZ",
        ),
      ),
      (
        "semantics",
        v(
          "A one-time rigid edit of chosen placements. Embedded sources, selections, scale, center/ground preference and unchosen instances are retained. Euler rotation and translation recipes are recalculated; placements remain independently editable.",
        ),
      ),
      (
        "limits",
        sequence([
          v(
            "IEEE double-precision coordinates and Euler decomposition may leave rounding residuals",
          ),
          v(
            "No persistent grouping, constraints, collision, engineering or physical-suitability assessment",
          ),
          v(
            "Save the inspection report for the edit recipe; editable layout stores the resulting placements only",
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
        v("invalid-reference-arrangement"),
        message,
      ]),
    )
  })
  obj([("moveReferenceArrangement", v(move_reference_arrangement))])
}
