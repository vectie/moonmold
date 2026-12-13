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
  type_name,
  throw_value,
}

///|
let api_bindings : V = obj([])

///|
let k_profile_transform_contract : Ref[V] = Ref(undef())

///|
let k_profile_transform_max_bytes : Ref[V] = Ref(undef())

///|
let reject : Ref[V] = Ref(undef())

///|
fn transform_reference_profile(input : V) -> V {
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
                      v("contract_id"),
                      v("recipe"),
                      v("selection"),
                      v("translation"),
                      v("rotation_degrees"),
                      v("scale"),
                      v("pivot"),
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
    invoke(reject.val, [v("Expected a typed profile transform request")])
    |> ignore
  }
  if truthy(
      v(!same(prop(input, "contract_id"), k_profile_transform_contract.val)),
    ) {
    invoke(reject.val, [
      v("contract_id must be " + string(k_profile_transform_contract.val)),
    ])
    |> ignore
  }
  if truthy(
      v(
        !truthy(
          call(sequence([v("outer"), v("cutout"), v("all")]), "includes", [
            prop(input, "selection"),
          ]),
        ),
      ),
    ) {
    invoke(reject.val, [v("Select outer, cutout or all profile rings")])
    |> ignore
  }
  for key in entries(sequence([v("translation"), v("pivot")])) {
    if truthy(
        fallback(
          fallback(
            v(
              !truthy(
                call(global_value("Array"), "isArray", [lookup(input, key)]),
              ),
            ),
            () => v(!same(prop(lookup(input, key), "length"), v(2))),
          ),
          () => {
            call(lookup(input, key), "some", [
              v(fn(n : V) -> V {
                return fallback(v(!same(v(type_name(n)), v("number"))), () => {
                  v(!truthy(call(global_value("Number"), "isFinite", [n])))
                })
              }),
            ])
          },
        ),
      ) {
      invoke(reject.val, [
        v(string(key) + " must be two finite XY numbers in recipe units"),
      ])
      |> ignore
    }
  }
  if truthy(
      fallback(
        v(!same(v(type_name(prop(input, "rotation_degrees"))), v("number"))),
        () => {
          v(
            !truthy(
              call(global_value("Number"), "isFinite", [
                prop(input, "rotation_degrees"),
              ]),
            ),
          )
        },
      ),
    ) {
    invoke(reject.val, [v("rotation_degrees must be finite")]) |> ignore
  }
  if truthy(
      fallback(
        fallback(v(!same(v(type_name(prop(input, "scale"))), v("number"))), () => {
          v(
            !truthy(
              call(global_value("Number"), "isFinite", [prop(input, "scale")]),
            ),
          )
        }),
        () => v(number(prop(input, "scale")) <= 0.0),
      ),
    ) {
    invoke(reject.val, [v("scale must be a finite positive uniform XY factor")])
    |> ignore
  }
  let before : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "extrudeReferenceProfile"),
    [prop(input, "recipe")],
  )
  let recipe : V = prop(prop(before, "extrusion"), "recipe")
  if truthy(
      then_value(v(same(prop(input, "selection"), v("cutout"))), () => {
        v(!@host.exists(prop(recipe, "cutout")))
      }),
    ) {
    invoke(reject.val, [v("This profile has no cutout to transform")]) |> ignore
  }
  let degrees : V = v(
    number(
      combine(v(number(prop(input, "rotation_degrees")).mod(360.0)), v(360)),
    ).mod(360.0),
  )
  let quadrant : V = v(number(degrees) / 90.0)
  let group_1903 : V = if truthy(
      call(global_value("Number"), "isInteger", [quadrant]),
    ) {
    lookup(
      sequence([
        sequence([v(1), v(0)]),
        sequence([v(0), v(1)]),
        sequence([v(-1.0), v(0)]),
        sequence([v(0), v(-1.0)]),
      ]),
      quadrant,
    )
  } else {
    sequence([
      call(global_value("Math"), "cos", [
        v(number(degrees) * number(prop(global_value("Math"), "PI")) / 180.0),
      ]),
      call(global_value("Math"), "sin", [
        v(number(degrees) * number(prop(global_value("Math"), "PI")) / 180.0),
      ]),
    ])
  }
  let cos : V = opt(group_1903, "0")
  let sin : V = opt(group_1903, "1")
  let move_value : V = v(fn(ring : V) -> V {
    return call(ring, "map", [
      v(fn(arg_0 : V) -> V {
        let group_2097 : V = arg_0
        let x : V = opt(group_2097, "0")
        let y : V = opt(group_2097, "1")
        let dx : V = v(
          (number(x) - number(lookup(prop(input, "pivot"), v(0)))) *
          number(prop(input, "scale")),
        )
        let dy : V = v(
          (number(y) - number(lookup(prop(input, "pivot"), v(1)))) *
          number(prop(input, "scale")),
        )
        return call(
          sequence([
            combine(
              v(
                number(
                  combine(
                    lookup(prop(input, "pivot"), v(0)),
                    v(number(dx) * number(cos)),
                  ),
                ) -
                number(dy) * number(sin),
              ),
              lookup(prop(input, "translation"), v(0)),
            ),
            combine(
              combine(
                combine(
                  lookup(prop(input, "pivot"), v(1)),
                  v(number(dx) * number(sin)),
                ),
                v(number(dy) * number(cos)),
              ),
              lookup(prop(input, "translation"), v(1)),
            ),
          ]),
          "map",
          [
            v(fn(n : V) -> V {
              return if truthy(call(global_value("Object"), "is", [n, v(-0.0)])) {
                v(0)
              } else {
                n
              }
            }),
          ],
        )
      }),
    ])
  })
  if truthy(v(!same(prop(input, "selection"), v("cutout")))) {
    put(recipe, "vertices", invoke(move_value, [prop(recipe, "vertices")]))
    |> ignore
  }
  if truthy(
      then_value(v(!same(prop(input, "selection"), v("outer"))), () => {
        v(!(!@host.exists(prop(recipe, "cutout"))))
      }),
    ) {
    put(recipe, "cutout", invoke(move_value, [prop(recipe, "cutout")]))
    |> ignore
  }
  let result_value : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "extrudeReferenceProfile"),
    [recipe],
  )
  put(
    result_value,
    "profile_transform",
    obj([
      ("contract_id", v("moonmold.reference-profile-transform-report.v1")),
      ("source_recipe_sha256", prop(prop(before, "extrusion"), "recipe_sha256")),
      ("recipe_sha256", prop(prop(result_value, "extrusion"), "recipe_sha256")),
      ("geometry_sha256", prop(result_value, "geometry_sha256")),
      ("selection", prop(input, "selection")),
      ("units", prop(recipe, "units")),
      (
        "translation",
        sequence(
          spread([
            v(call(global_value("Array"), "from", [prop(input, "translation")])),
          ]).cast(),
        ),
      ),
      ("rotation_degrees", prop(input, "rotation_degrees")),
      ("scale", prop(input, "scale")),
      (
        "pivot",
        sequence(
          spread([
            v(call(global_value("Array"), "from", [prop(input, "pivot")])),
          ]).cast(),
        ),
      ),
      (
        "order",
        v(
          "Uniform XY scale about pivot, counterclockwise XY rotation about pivot, then translation; height unchanged",
        ),
      ),
      ("qualification", prop(prop(result_value, "extrusion"), "qualification")),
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
  k_profile_transform_contract.val = v(
    "moonmold.reference-profile-transform.v1",
  )
  k_profile_transform_max_bytes.val = v(34000)
  reject.val = v(fn(message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
        v("invalid-profile-transform"),
        message,
      ]),
    )
  })
  obj([
    ("PROFILE_TRANSFORM_CONTRACT", k_profile_transform_contract.val),
    ("PROFILE_TRANSFORM_MAX_BYTES", k_profile_transform_max_bytes.val),
    ("transformReferenceProfile", v(transform_reference_profile)),
  ])
}
