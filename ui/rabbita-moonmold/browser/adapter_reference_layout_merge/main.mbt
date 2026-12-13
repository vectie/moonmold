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
  entries,
  spread,
  fallback,
  type_name,
  scalar,
  throw_value,
}

///|
let api_bindings : V = obj([])

///|
let reject : Ref[V] = Ref(undef())

///|
fn merge_reference_layouts(input : V) -> V {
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
                      v("incoming_layout"),
                      v("id_prefix"),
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
      v("Expected layout, incoming_layout, id_prefix and translation_mm"),
    ])
    |> ignore
  }
  let prefix : V = prop(input, "id_prefix")
  let offset : V = prop(input, "translation_mm")
  if truthy(
      fallback(v(!same(v(type_name(prefix)), v("string"))), () => {
        v(
          !truthy(
            call(
              make(global_value("RegExp"), [
                v("^[a-zA-Z0-9][a-zA-Z0-9._-]{0,78}$"),
                v(""),
              ]),
              "test",
              [prefix],
            ),
          ),
        )
      }),
    ) {
    invoke(reject.val, [
      v(
        "id_prefix needs 1–79 alphanumeric, dot, dash or underscore characters, starting alphanumeric",
      ),
    ])
    |> ignore
  }
  if truthy(
      fallback(
        fallback(v(!truthy(call(global_value("Array"), "isArray", [offset]))), () => {
          v(!same(prop(offset, "length"), v(3)))
        }),
        () => {
          call(offset, "some", [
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
      v(
        "translation_mm needs three finite world-axis millimetre values within ±1e9",
      ),
    ])
    |> ignore
  }
  let before : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "composeReferenceLayout"),
    [prop(input, "layout")],
  )
  let incoming : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "composeReferenceLayout"),
    [prop(input, "incoming_layout")],
  )
  if truthy(
      v(
        number(
          combine(
            prop(before, "instance_count"),
            prop(incoming, "instance_count"),
          ),
        ) >
        16.0,
      ),
    ) {
    invoke(reject.val, [v("Merged layout would exceed 16 instances")]) |> ignore
  }
  let candidate : V = invoke(global_value("structuredClone"), [
    prop(before, "layout"),
  ])
  let ids : V = make(global_value("Set"), [
    call(prop(candidate, "instances"), "map", [
      v(fn(item : V) -> V { return prop(item, "id") }),
    ]),
  ])
  let mappings : V = sequence([])
  for item in entries(prop(prop(incoming, "layout"), "instances")) {
    let id : V = v(string(prefix) + "." + string(prop(item, "id")))
    if truthy(v(scalar(id, "length") > 80.0)) {
      invoke(reject.val, [
        v("Prefixed instance ID exceeds 80 characters: " + string(id)),
      ])
      |> ignore
    }
    if truthy(call(ids, "has", [id])) {
      invoke(reject.val, [
        v(
          "Instance ID already exists: " +
          string(id) +
          "; choose another id_prefix",
        ),
      ])
      |> ignore
    }
    call(ids, "add", [id]) |> ignore
    let added : V = invoke(global_value("structuredClone"), [item])
    put(added, "id", id) |> ignore
    put(
      prop(added, "transform"),
      "translation_mm",
      call(prop(prop(added, "transform"), "translation_mm"), "map", [
        v(fn(n : V, axis : V) -> V { return combine(n, lookup(offset, axis)) }),
      ]),
    )
    |> ignore
    call(prop(candidate, "instances"), "push", [added]) |> ignore
    call(mappings, "push", [
      obj([
        ("incoming_instance_id", prop(item, "id")),
        ("instance_id", id),
        (
          "before_translation_mm",
          sequence(
            spread([
              v(
                call(global_value("Array"), "from", [
                  prop(prop(item, "transform"), "translation_mm"),
                ]),
              ),
            ]).cast(),
          ),
        ),
        (
          "after_translation_mm",
          sequence(
            spread([
              v(
                call(global_value("Array"), "from", [
                  prop(prop(added, "transform"), "translation_mm"),
                ]),
              ),
            ]).cast(),
          ),
        ),
      ]),
    ])
    |> ignore
  }
  let after : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "composeReferenceLayout"),
    [candidate],
  )
  put(
    after,
    "merge",
    obj([
      ("contract_id", v("moonmold.reference-layout-merge.v1")),
      ("parent_layout_sha256", prop(before, "layout_sha256")),
      ("parent_geometry_sha256", prop(before, "geometry_sha256")),
      ("incoming_layout_sha256", prop(incoming, "layout_sha256")),
      ("incoming_geometry_sha256", prop(incoming, "geometry_sha256")),
      ("incoming_name", prop(prop(incoming, "layout"), "name")),
      ("id_prefix", prefix),
      (
        "translation_mm",
        sequence(
          spread([v(call(global_value("Array"), "from", [offset]))]).cast(),
        ),
      ),
      ("added_instance_count", prop(mappings, "length")),
      ("instances", mappings),
      ("layout_sha256", prop(after, "layout_sha256")),
      ("geometry_sha256", prop(after, "geometry_sha256")),
      (
        "semantics",
        v(
          "All incoming instances append in saved order with prefixed IDs and a shared world-mm translation. Existing instances and layout name stay unchanged. Embedded originals, source units, selections, scale, rotation and center/ground are preserved. No persistent grouping, external links, alignment, welding, collision or physical-suitability assessment.",
        ),
      ),
    ]),
  )
  |> ignore
  return after
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  reject.val = v(fn(message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
        v("invalid-reference-layout-merge"),
        message,
      ]),
    )
  })
  obj([("mergeReferenceLayouts", v(merge_reference_layouts))])
}
