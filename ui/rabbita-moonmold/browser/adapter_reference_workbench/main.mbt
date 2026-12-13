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
  coalesce,
  default_value,
  type_name,
  throw_value,
}

///|
let api_bindings : V = obj([])

///|
let reject : Ref[V] = Ref(undef())

///|
let vector : Ref[V] = Ref(undef())

///|
fn transform_reference_mesh(arg_0 : V) -> V {
  let input : V = default_value(arg_0, () => obj([]))
  let source : V = invoke(
    prop(prop(api_bindings, "dependency_0"), "importReferenceMesh"),
    [input],
  )
  let edit : V = coalesce(prop(input, "transform"), () => obj([]))
  if truthy(
      fallback(
        fallback(v(!truthy(edit)), () => {
          v(!same(v(type_name(edit)), v("object")))
        }),
        () => call(global_value("Array"), "isArray", [edit]),
      ),
    ) {
    invoke(reject.val, [v("transform must be an object")]) |> ignore
  }
  if truthy(
      call(call(global_value("Object"), "keys", [edit]), "some", [
        v(fn(key : V) -> V {
          return v(
            !truthy(
              call(
                sequence([
                  v("scale"),
                  v("rotation_deg"),
                  v("translation_mm"),
                  v("center_and_ground"),
                ]),
                "includes",
                [key],
              ),
            ),
          )
        }),
      ]),
    ) {
    invoke(reject.val, [v("Unknown transform field")]) |> ignore
  }
  let scale : V = coalesce(prop(edit, "scale"), () => v(1))
  if truthy(
      fallback(
        fallback(
          fallback(v(!same(v(type_name(scale)), v("number"))), () => {
            v(!truthy(call(global_value("Number"), "isFinite", [scale])))
          }),
          () => v(number(scale) < 0.000001),
        ),
        () => v(number(scale) > 1000000.0),
      ),
    ) {
    invoke(reject.val, [v("scale must be between 0.000001 and 1000000")])
    |> ignore
  }
  let rotation : V = invoke(vector.val, [
    coalesce(prop(edit, "rotation_deg"), () => sequence([v(0), v(0), v(0)])),
    v("rotation_deg"),
  ])
  let translation : V = invoke(vector.val, [
    coalesce(prop(edit, "translation_mm"), () => sequence([v(0), v(0), v(0)])),
    v("translation_mm"),
  ])
  let ground : V = coalesce(prop(edit, "center_and_ground"), () => v(false))
  if truthy(v(!same(v(type_name(ground)), v("boolean")))) {
    invoke(reject.val, [v("center_and_ground must be a boolean")]) |> ignore
  }
  let mut vertices : V = call(prop(source, "vertices"), "map", [
    v(fn(point : V) -> V {
      return invoke(
        prop(prop(api_bindings, "dependency_2"), "rotateReferencePoint"),
        [
          call(point, "map", [
            v(fn(n : V) -> V { return v(number(n) * number(scale)) }),
          ]),
          rotation,
        ],
      )
    }),
  ])
  let min : V = call(sequence([v(0), v(1), v(2)]), "map", [
    v(fn(axis : V) -> V {
      return call(
        global_value("Math"),
        "min",
        spread([
          v(
            call(global_value("Array"), "from", [
              call(vertices, "map", [
                v(fn(p : V) -> V { return lookup(p, axis) }),
              ]),
            ]),
          ),
        ]).cast(),
      )
    }),
  ])
  let max : V = call(sequence([v(0), v(1), v(2)]), "map", [
    v(fn(axis : V) -> V {
      return call(
        global_value("Math"),
        "max",
        spread([
          v(
            call(global_value("Array"), "from", [
              call(vertices, "map", [
                v(fn(p : V) -> V { return lookup(p, axis) }),
              ]),
            ]),
          ),
        ]).cast(),
      )
    }),
  ])
  let placement : V = if truthy(ground) {
    sequence([
      v(-number(combine(lookup(min, v(0)), lookup(max, v(0)))) / 2.0),
      v(-number(combine(lookup(min, v(1)), lookup(max, v(1)))) / 2.0),
      v(-number(lookup(min, v(2)))),
    ])
  } else {
    sequence([v(0), v(0), v(0)])
  }
  ({
    vertices = call(vertices, "map", [
      v(fn(p : V) -> V {
        return call(p, "map", [
          v(fn(n : V, i : V) -> V {
            return combine(
              combine(n, lookup(placement, i)),
              lookup(translation, i),
            )
          }),
        ])
      }),
    ])
    vertices
  })
  |> ignore
  if truthy(
      call(vertices, "some", [
        v(fn(p : V) -> V {
          return call(p, "some", [
            v(fn(n : V) -> V {
              return fallback(
                v(!truthy(call(global_value("Number"), "isFinite", [n]))),
                () => {
                  v(
                    number(call(global_value("Math"), "abs", [n])) >
                    1000000000.0,
                  )
                },
              )
            }),
          ])
        }),
      ]),
    ) {
    invoke(reject.val, [v("Edited coordinate exceeds reference range")])
    |> ignore
  }
  for indices in entries(prop(source, "triangles")) {
    let group_2245 : V = call(indices, "map", [
      v(fn(i : V) -> V { return lookup(vertices, i) }),
    ])
    let a : V = opt(group_2245, "0")
    let b : V = opt(group_2245, "1")
    let c : V = opt(group_2245, "2")
    let u : V = call(b, "map", [
      v(fn(n : V, i : V) -> V { return v(number(n) - number(lookup(a, i))) }),
    ])
    let v_value : V = call(c, "map", [
      v(fn(n : V, i : V) -> V { return v(number(n) - number(lookup(a, i))) }),
    ])
    if truthy(
        v(
          same(
            call(global_value("Math"), "hypot", [
              v(
                number(lookup(u, v(1))) * number(lookup(v_value, v(2))) -
                number(lookup(u, v(2))) * number(lookup(v_value, v(1))),
              ),
              v(
                number(lookup(u, v(2))) * number(lookup(v_value, v(0))) -
                number(lookup(u, v(0))) * number(lookup(v_value, v(2))),
              ),
              v(
                number(lookup(u, v(0))) * number(lookup(v_value, v(1))) -
                number(lookup(u, v(1))) * number(lookup(v_value, v(0))),
              ),
            ]),
            v(0),
          ),
        ),
      ) {
      invoke(reject.val, [
        v("Transform collapses a triangle at this coordinate precision"),
      ])
      |> ignore
    }
  }
  return invoke(
    prop(prop(api_bindings, "dependency_0"), "describeReferenceMesh"),
    [
      vertices,
      prop(source, "triangles"),
      merge([
        obj([
          ("contract_id", prop(source, "contract_id")),
          ("name", prop(source, "name")),
          ("representation", prop(source, "representation")),
          ("source_format", prop(source, "source_format")),
          ("source_units", prop(source, "source_units")),
        ]),
        if truthy(prop(source, "source_encoding")) {
          obj([("source_encoding", prop(source, "source_encoding"))])
        } else {
          obj([])
        },
        obj([
          ("source_sha256", prop(source, "source_sha256")),
          ("losses", prop(source, "losses")),
        ]),
        if truthy(prop(source, "obj_parts")) {
          merge([
            obj([
              ("source", prop(source, "source")),
              ("obj_parts", prop(source, "obj_parts")),
              ("source_faces", prop(source, "source_faces")),
              ("source_vertex_indices", prop(source, "source_vertex_indices")),
              ("triangle_source_faces", prop(source, "triangle_source_faces")),
            ]),
            if truthy(prop(source, "selection")) {
              obj([("selection", prop(source, "selection"))])
            } else {
              obj([])
            },
            obj([]),
          ])
        } else {
          obj([])
        },
        obj([]),
        if truthy(prop(source, "glb_nodes")) {
          obj([
            ("source", prop(source, "source")),
            ("glb_nodes", prop(source, "glb_nodes")),
            ("glb_scene_index", prop(source, "glb_scene_index")),
            ("glb_node_ids", prop(source, "glb_node_ids")),
            ("coordinate_mapping", prop(source, "coordinate_mapping")),
          ])
        } else {
          obj([])
        },
        obj([
          (
            "transform",
            obj([
              ("scale", scale),
              ("rotation_deg", rotation),
              ("center_and_ground", ground),
              ("translation_mm", translation),
            ]),
          ),
          (
            "transform_order",
            v(
              "uniform scale; rotate X, Y, Z about source origin; optional XY center and Z ground; translate",
            ),
          ),
          ("source_bounds", prop(source, "bounds")),
        ]),
      ]),
    ],
  )
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  reject.val = v(fn(message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_1"), "AdapterRejection"), [
        v("invalid-reference-transform"),
        message,
      ]),
    )
  })
  vector.val = v(fn(value : V, label : V) -> V {
    if truthy(
        fallback(
          fallback(
            v(!truthy(call(global_value("Array"), "isArray", [value]))),
            () => v(!same(prop(value, "length"), v(3))),
          ),
          () => {
            call(value, "some", [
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
        v(string(label) + " must contain three finite numbers"),
      ])
      |> ignore
    }
    return sequence(
      spread([v(call(global_value("Array"), "from", [value]))]).cast(),
    )
  })
  obj([("transformReferenceMesh", v(transform_reference_mesh))])
}
