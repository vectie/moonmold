///|
using @host {
  type V,
  v,
  prop,
  global_value,
  call,
  invoke,
  make,
  truthy,
  string,
  same,
  obj,
  merge,
  sequence,
  fallback,
  coalesce,
  default_value,
  type_name,
  scalar,
  throw_value,
}

///|
let api_bindings : V = obj([])

///|
fn import_reference_glb_layout(arg_0 : V) -> V {
  let input : V = default_value(arg_0, () => obj([]))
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
                    sequence([v("data_base64"), v("name"), v("node_ids")]),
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
    return throw_value(
      make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
        v("invalid-reference-glb-import"),
        v(
          "GLB scene import accepts data_base64, optional name and optional node_ids only",
        ),
      ]),
    )
  }
  let name : V = coalesce(prop(input, "name"), () => v("glb-scene"))
  let mesh : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "importReferenceMesh"),
    [
      obj([
        ("input_format", v("glb")),
        ("units", v("m")),
        ("name", name),
        ("data_base64", prop(input, "data_base64")),
        ("node_ids", prop(input, "node_ids")),
      ]),
    ],
  )
  if truthy(v(scalar(prop(mesh, "glb_nodes"), "length") > 16.0)) {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
        v("invalid-reference-glb-import"),
        v(
          "Scene has more than 16 mesh nodes; select up to 16 with node_ids or split it in the source editor",
        ),
      ]),
    )
  }
  let layout : V = obj([
    ("contract_id", prop(prop(api_bindings, "dependency_2"), "LAYOUT_CONTRACT")),
    ("name", name),
    (
      "instances",
      call(prop(mesh, "glb_nodes"), "map", [
        v(fn(node : V) -> V {
          let slug : V = fallback(
            call(
              call(
                call(
                  coalesce(prop(node, "node_name"), () => v("mesh")),
                  "replace",
                  [
                    make(global_value("RegExp"), [v("[^a-zA-Z0-9._-]"), v("g")]),
                    v("_"),
                  ],
                ),
                "replace",
                [
                  make(global_value("RegExp"), [v("^[^a-zA-Z0-9]+"), v("")]),
                  v(""),
                ],
              ),
              "slice",
              [v(0), v(64)],
            ),
            () => v("mesh"),
          )
          let id : V = v(
            string(slug) + "-node-" + string(prop(node, "node_index")),
          )
          return obj([
            ("id", id),
            (
              "source",
              obj([
                ("input_format", v("glb")),
                ("units", v("m")),
                ("name", id),
                ("data_base64", prop(input, "data_base64")),
                ("node_ids", sequence([prop(node, "node_index")])),
              ]),
            ),
            ("transform", obj([])),
          ])
        }),
      ]),
    ),
  ])
  return invoke(
    prop(prop(api_bindings, "dependency_2"), "composeReferenceLayout"),
    [layout],
  )
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  obj([("importReferenceGlbLayout", v(import_reference_glb_layout))])
}
