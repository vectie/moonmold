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
  lookup,
  truthy,
  string,
  number,
  same,
  combine,
  obj,
  without,
  merge,
  sequence,
  entries,
  spread,
  fallback,
  coalesce,
  optional_lookup,
  type_name,
  scalar,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let k_defect_max_request_bytes : Ref[V] = Ref(undef())

///|
let k_defect_max_edges : Ref[V] = Ref(undef())

///|
let reject : Ref[V] = Ref(undef())

///|
fn locate_reference_defects(input : V) -> V {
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
                  call(sequence([v("layout"), v("instance_id")]), "includes", [
                    k,
                  ]),
                ),
              )
            }),
          ])
        },
      ),
    ) {
    invoke(reject.val, [v("Accepts only layout and instance_id")]) |> ignore
  }
  let composed : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "composeReferenceLayout"),
    [prop(input, "layout")],
  )
  let part : V = call(prop(composed, "parts"), "find", [
    v(fn(p : V) -> V {
      return v(same(prop(p, "id"), prop(input, "instance_id")))
    }),
  ])
  if truthy(v(!truthy(part))) {
    invoke(reject.val, [v("Select one existing retained instance")]) |> ignore
  }
  let original : V = call(prop(prop(composed, "layout"), "instances"), "find", [
    v(fn(p : V) -> V { return v(same(prop(p, "id"), prop(part, "id"))) }),
  ])
  let mesh : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "transformReferenceMesh"),
    [
      merge([
        obj([]),
        prop(original, "source"),
        obj([("transform", prop(original, "transform"))]),
      ]),
    ],
  )
  let face_map : V = make(global_value("Map"), [
    call(coalesce(prop(mesh, "source_faces"), () => sequence([])), "map", [
      v(fn(f : V) -> V { return sequence([prop(f, "source_face_index"), f]) }),
    ]),
  ])
  let edges : V = make(global_value("Map"), [])
  call(prop(mesh, "triangles"), "forEach", [
    v(fn(face : V, triangle_index : V) -> V {
      for i = v(0); truthy(v(number(i) < 3.0)); i = v(number(i) + 1.0) {
        let local_value : V = sequence([
          lookup(face, i),
          lookup(face, v(number(combine(i, v(1))).mod(3.0))),
        ])
        let points : V = call(local_value, "map", [
          v(fn(v_value : V) -> V {
            return lookup(prop(mesh, "vertices"), v_value)
          }),
        ])
        let keys : V = call(points, "map", [
          v(fn(p : V) -> V { return call(p, "join", [v(",")]) }),
        ])
        let forward : V = v(
          @host.string(lookup(keys, v(0))) < @host.string(lookup(keys, v(1))),
        )
        let key : V = call(
          if truthy(forward) {
            keys
          } else {
            call(
              sequence(
                spread([v(call(global_value("Array"), "from", [keys]))]).cast(),
              ),
              "reverse",
              [],
            )
          },
          "join",
          [v("|")],
        )
        if truthy(v(!truthy(call(edges, "has", [key])))) {
          call(edges, "set", [
            key,
            obj([
              (
                "coordinates_mm",
                if truthy(forward) {
                  points
                } else {
                  call(
                    sequence(
                      spread([v(call(global_value("Array"), "from", [points]))]).cast(),
                    ),
                    "reverse",
                    [],
                  )
                },
              ),
              ("uses", sequence([])),
            ]),
          ])
          |> ignore
        }
        let source_face : V = call(face_map, "get", [
          optional_lookup(prop(mesh, "triangle_source_faces"), triangle_index),
        ])
        call(prop(call(edges, "get", [key]), "uses"), "push", [
          obj([
            ("triangle_index", triangle_index),
            ("local_vertex_indices", local_value),
            (
              "source_locator",
              if truthy(source_face) {
                obj([
                  ("kind", v("original-obj")),
                  ("face_index", prop(source_face, "source_face_index")),
                  ("line", prop(source_face, "source_line")),
                  (
                    "vertex_indices",
                    call(local_value, "map", [
                      v(fn(v_value : V) -> V {
                        return lookup(
                          prop(mesh, "source_vertex_indices"),
                          v_value,
                        )
                      }),
                    ]),
                  ),
                  (
                    "obj_vertex_numbers",
                    call(local_value, "map", [
                      v(fn(v_value : V) -> V {
                        return combine(
                          lookup(prop(mesh, "source_vertex_indices"), v_value),
                          v(1),
                        )
                      }),
                    ]),
                  ),
                  ("object_id", prop(source_face, "object_id")),
                  ("group_ids", prop(source_face, "group_ids")),
                ])
              } else {
                obj([
                  ("kind", v("retained-triangulation-only")),
                  ("triangle_index", triangle_index),
                  ("vertex_indices", local_value),
                  ("original_face_mapping", v("unavailable")),
                ])
              },
            ),
            ("direction", if truthy(forward) { v(1) } else { v(-1.0) }),
          ]),
        ])
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  let defects : V = sequence([])
  let mut use_count : V = v(0)
  for edge in entries(call(edges, "values", [])) {
    let kind : V = if truthy(v(same(prop(prop(edge, "uses"), "length"), v(1)))) {
      v("boundary")
    } else if truthy(v(scalar(prop(edge, "uses"), "length") > 2.0)) {
      v("nonmanifold")
    } else if truthy(
        v(
          same(
            prop(lookup(prop(edge, "uses"), v(0)), "direction"),
            prop(lookup(prop(edge, "uses"), v(1)), "direction"),
          ),
        ),
      ) {
      v("inconsistent")
    } else {
      absent
    }
    if truthy(v(!truthy(kind))) {
      continue
    }
    ({
      use_count = combine(use_count, prop(prop(edge, "uses"), "length"))
      use_count
    })
    |> ignore
    if truthy(
        fallback(
          v(scalar(defects, "length") >= number(k_defect_max_edges.val)),
          () => v(number(use_count) > 4096.0),
        ),
      ) {
      invoke(reject.val, [
        v(
          "Navigation limited to 256 defect edges and 4096 incident triangle uses; isolate a smaller source selection in the original modeling tool",
        ),
      ])
      |> ignore
    }
    call(defects, "push", [
      merge([
        obj([
          ("id", v("E" + string(combine(prop(defects, "length"), v(1))))),
          ("kind", kind),
        ]),
        edge,
        obj([]),
      ]),
    ])
    |> ignore
  }
  let report : V = merge([
    obj([
      ("contract_id", v("moonmold.reference-defect-navigation.v1")),
      ("instance_id", prop(part, "id")),
      ("source_sha256", prop(part, "source_sha256")),
      ("source_format", prop(part, "source_format")),
      ("source_units", prop(part, "source_units")),
      ("source_name", prop(part, "source_name")),
      ("transform", prop(part, "transform")),
      ("source_losses", prop(part, "losses")),
    ]),
    if truthy(prop(part, "selection")) {
      obj([("selection", prop(part, "selection"))])
    } else {
      obj([])
    },
    obj([
      ("defect_count", prop(defects, "length")),
      ("defects", defects),
      (
        "counts",
        call(global_value("Object"), "fromEntries", [
          call(
            sequence([v("boundary"), v("nonmanifold"), v("inconsistent")]),
            "map",
            [
              v(fn(k : V) -> V {
                return sequence([
                  k,
                  prop(
                    call(defects, "filter", [
                      v(fn(e : V) -> V { return v(same(prop(e, "kind"), k)) }),
                    ]),
                    "length",
                  ),
                ])
              }),
            ],
          ),
        ]),
      ),
      (
        "locator_policy",
        v(
          "All triangle/local vertex/OBJ face indices are zero-based; OBJ vertex numbers and source lines are one-based. Original OBJ locators include selected object/group remapping. Other formats expose retained triangulation only, never invented original face locators.",
        ),
      ),
      (
        "matching",
        v("exact-placed-coordinate-edges; no tolerance or source repair"),
      ),
      (
        "qualification",
        v(
          "Defect navigation only. No repair, watertightness, self-intersection, solid or physical qualification.",
        ),
      ),
      ("physical_authority", v(false)),
    ]),
  ])
  let drawing : V = invoke(
    prop(prop(api_bindings, "dependency_3"), "drawComposedReferenceLayout"),
    [composed, report],
  )
  let group_4160 : V = drawing
  let exports : V = prop(group_4160, "exports")
  let observation : V = without(group_4160, ["exports"])
  let json : V = combine(
    call(global_value("JSON"), "stringify", [observation, absent, v(2)]),
    v("\n"),
  )
  if truthy(
      fallback(
        v(
          number(call(global_value("Buffer"), "byteLength", [json])) > 1000000.0,
        ),
        () => {
          v(
            number(
              call(global_value("Buffer"), "byteLength", [prop(exports, "svg")]),
            ) >
            4000000.0,
          )
        },
      ),
    ) {
    invoke(reject.val, [
      v(
        "Defect observation exceeds 1000000 JSON or 4000000 SVG bytes; isolate a smaller source selection",
      ),
    ])
    |> ignore
  }
  return merge([
    obj([]),
    observation,
    obj([("exports", merge([obj([]), exports, obj([("json", json)])]))]),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  k_defect_max_request_bytes.val = v(3100000)
  k_defect_max_edges.val = v(256)
  reject.val = v(fn(message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
        v("invalid-reference-defects"),
        message,
      ]),
    )
  })
  obj([
    ("DEFECT_MAX_REQUEST_BYTES", k_defect_max_request_bytes.val),
    ("DEFECT_MAX_EDGES", k_defect_max_edges.val),
    ("locateReferenceDefects", v(locate_reference_defects)),
  ])
}
