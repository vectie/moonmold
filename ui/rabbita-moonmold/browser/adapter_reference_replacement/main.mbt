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
  same,
  obj,
  merge,
  sequence,
  entries,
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
let identity : Ref[V] = Ref(undef())

///|
fn replace_reference_sources(input : V) -> V {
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
                    sequence([v("layout"), v("instance_ids"), v("source")]),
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
    invoke(reject.val, [v("Expected layout, instance_ids and source")])
    |> ignore
  }
  let ids : V = prop(input, "instance_ids")
  if truthy(
      fallback(
        fallback(
          fallback(
            fallback(
              v(!truthy(call(global_value("Array"), "isArray", [ids]))),
              () => v(scalar(ids, "length") < 1.0),
            ),
            () => v(scalar(ids, "length") > 16.0),
          ),
          () => {
            call(ids, "some", [
              v(fn(id : V) -> V {
                return v(!same(v(type_name(id)), v("string")))
              }),
            ])
          },
        ),
        () => {
          v(
            !same(
              prop(make(global_value("Set"), [ids]), "size"),
              prop(ids, "length"),
            ),
          )
        },
      ),
    ) {
    invoke(reject.val, [
      v("instance_ids needs 1 through 16 unique existing instance IDs"),
    ])
    |> ignore
  }
  let before : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "composeReferenceLayout"),
    [prop(input, "layout")],
  )
  if truthy(
      call(ids, "some", [
        v(fn(id : V) -> V {
          return v(
            !truthy(
              call(prop(prop(before, "layout"), "instances"), "some", [
                v(fn(item : V) -> V { return v(same(prop(item, "id"), id)) }),
              ]),
            ),
          )
        }),
      ]),
    ) {
    invoke(reject.val, [v("Every replacement target must exist in this layout")])
    |> ignore
  }
  let targets : V = make(global_value("Set"), [ids])
  let layout : V = invoke(global_value("structuredClone"), [
    prop(before, "layout"),
  ])
  for item in entries(prop(layout, "instances")) {
    if truthy(call(targets, "has", [prop(item, "id")])) {
      put(
        item,
        "source",
        invoke(global_value("structuredClone"), [prop(input, "source")]),
      )
      |> ignore
    }
  }
  let after : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "composeReferenceLayout"),
    [layout],
  )
  put(
    after,
    "replacement",
    obj([
      ("contract_id", v("moonmold.reference-source-replacement.v1")),
      ("parent_layout_sha256", prop(before, "layout_sha256")),
      ("parent_geometry_sha256", prop(before, "geometry_sha256")),
      ("layout_sha256", prop(after, "layout_sha256")),
      ("geometry_sha256", prop(after, "geometry_sha256")),
      (
        "instance_ids",
        call(
          call(prop(before, "parts"), "filter", [
            v(fn(part : V) -> V {
              return call(targets, "has", [prop(part, "id")])
            }),
          ]),
          "map",
          [v(fn(part : V) -> V { return prop(part, "id") })],
        ),
      ),
      (
        "changes",
        call(prop(before, "parts"), "flatMap", [
          v(fn(part : V, index : V) -> V {
            return if truthy(call(targets, "has", [prop(part, "id")])) {
              sequence([
                obj([
                  ("instance_id", prop(part, "id")),
                  (
                    "transform",
                    prop(lookup(prop(after, "parts"), index), "transform"),
                  ),
                  ("before", invoke(identity.val, [part])),
                  (
                    "after",
                    invoke(identity.val, [lookup(prop(after, "parts"), index)]),
                  ),
                ]),
              ])
            } else {
              sequence([])
            }
          }),
        ]),
      ),
      (
        "semantics",
        v(
          "Explicit instances receive the complete new source and its explicit selections. IDs, order and placement recipes are retained. Source-origin changes alter placement; center/ground is recomputed from the revised geometry. No fit, alignment, persistent constraint, collision or physical-suitability claim.",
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
        v("invalid-reference-replacement"),
        message,
      ]),
    )
  })
  identity.val = v(fn(part : V) -> V {
    return merge([
      obj([
        ("source_sha256", prop(part, "source_sha256")),
        ("source_format", prop(part, "source_format")),
        ("source_units", prop(part, "source_units")),
        ("source_name", prop(part, "source_name")),
      ]),
      if truthy(prop(part, "selection")) {
        obj([("part_ids", prop(prop(part, "selection"), "part_ids"))])
      } else {
        obj([])
      },
      obj([]),
      if truthy(prop(part, "glb_nodes")) {
        obj([
          (
            "node_ids",
            call(prop(part, "glb_nodes"), "map", [
              v(fn(node : V) -> V { return prop(node, "node_index") }),
            ]),
          ),
        ])
      } else {
        obj([])
      },
      obj([
        ("bounds", prop(part, "bounds")),
        ("vertex_count", prop(prop(part, "vertex_range"), "count")),
        ("triangle_count", prop(prop(part, "triangle_range"), "count")),
        ("losses", prop(part, "losses")),
      ]),
    ])
  })
  obj([("replaceReferenceSources", v(replace_reference_sources))])
}
