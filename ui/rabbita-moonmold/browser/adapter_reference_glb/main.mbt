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
  scalar,
  throw_value,
}

///|
let api_bindings : V = obj([])

///|
let to_gltf : Ref[V] = Ref(undef())

///|
let reject : Ref[V] = Ref(undef())

///|
let align4 : Ref[V] = Ref(undef())

///|
fn export_reference_layout_glb(layout : V) -> V {
  let composed : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "composeReferenceLayout"),
    [layout],
  )
  let binary : V = sequence([])
  let buffer_views : V = sequence([])
  let accessors : V = sequence([])
  let meshes : V = sequence([])
  let nodes : V = sequence([])
  let mut byte_length : V = v(0)
  let mut max_error_mm : V = v(0)
  fn view(bytes : V, target : V) -> V {
    let index : V = prop(buffer_views, "length")
    call(buffer_views, "push", [
      obj([
        ("buffer", v(0)),
        ("byteOffset", byte_length),
        ("byteLength", prop(bytes, "length")),
        ("target", target),
      ]),
    ])
    |> ignore
    call(binary, "push", [bytes]) |> ignore
    let padding : V = v(
      number(invoke(align4.val, [prop(bytes, "length")])) -
      scalar(bytes, "length"),
    )
    if truthy(padding) {
      call(binary, "push", [call(global_value("Buffer"), "alloc", [padding])])
      |> ignore
    }
    ({
      byte_length = combine(
        byte_length,
        combine(prop(bytes, "length"), padding),
      )
      byte_length
    })
    |> ignore
    return index
  }
  for part in entries(prop(composed, "parts")) {
    let vertices : V = call(prop(composed, "vertices"), "slice", [
      prop(prop(part, "vertex_range"), "start"),
      combine(
        prop(prop(part, "vertex_range"), "start"),
        prop(prop(part, "vertex_range"), "count"),
      ),
    ])
    let triangles : V = call(
      call(prop(composed, "triangles"), "slice", [
        prop(prop(part, "triangle_range"), "start"),
        combine(
          prop(prop(part, "triangle_range"), "start"),
          prop(prop(part, "triangle_range"), "count"),
        ),
      ]),
      "map",
      [
        v(fn(face : V) -> V {
          return call(face, "map", [
            v(fn(index : V) -> V {
              return v(
                number(index) -
                number(prop(prop(part, "vertex_range"), "start")),
              )
            }),
          ])
        }),
      ],
    )
    let points : V = call(vertices, "map", [
      v(fn(point : V) -> V {
        return call(invoke(to_gltf.val, [point]), "map", [
          prop(global_value("Math"), "fround"),
        ])
      }),
    ])
    let mut part_error_mm : V = v(0)
    for i = v(0)
        truthy(v(number(i) < scalar(vertices, "length")))
        i = v(number(i) + 1.0) {
      let exact : V = invoke(to_gltf.val, [lookup(vertices, i)])
      ({
        part_error_mm = call(global_value("Math"), "max", [
          part_error_mm,
          v(
            number(
              call(
                global_value("Math"),
                "hypot",
                spread([
                  v(
                    call(global_value("Array"), "from", [
                      call(lookup(points, i), "map", [
                        v(fn(n : V, axis : V) -> V {
                          return v(number(n) - number(lookup(exact, axis)))
                        }),
                      ]),
                    ]),
                  ),
                ]).cast(),
              ),
            ) *
            1000.0,
          ),
        ])
        part_error_mm
      })
      |> ignore
    }
    ({
      max_error_mm = call(global_value("Math"), "max", [
        max_error_mm, part_error_mm,
      ])
      max_error_mm
    })
    |> ignore
    for element_2095 in entries(call(triangles, "entries", [])) {
      let group_2095 : V = element_2095
      let index : V = opt(group_2095, "0")
      let face : V = opt(group_2095, "1")
      let group_2147 : V = call(face, "map", [
        v(fn(i : V) -> V { return lookup(points, i) }),
      ])
      let a : V = opt(group_2147, "0")
      let b : V = opt(group_2147, "1")
      let c : V = opt(group_2147, "2")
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
          v(
            string(prop(part, "id")) +
            ": triangle " +
            string(index) +
            " collapses at glTF float32 precision; move the layout closer to its origin or export OBJ instead",
          ),
        ])
        |> ignore
      }
    }
    let positions : V = call(global_value("Buffer"), "alloc", [
      v(scalar(points, "length") * 12.0),
    ])
    let indices : V = call(global_value("Buffer"), "alloc", [
      v(scalar(triangles, "length") * 6.0),
    ])
    let min : V = sequence([
      global_value("Infinity"),
      global_value("Infinity"),
      global_value("Infinity"),
    ])
    let max : V = sequence([
      v(-number(global_value("Infinity"))),
      v(-number(global_value("Infinity"))),
      v(-number(global_value("Infinity"))),
    ])
    call(points, "forEach", [
      v(fn(point : V, i : V) -> V {
        return call(point, "forEach", [
          v(fn(n : V, axis : V) -> V {
            call(positions, "writeFloatLE", [
              n,
              combine(v(number(i) * 12.0), v(number(axis) * 4.0)),
            ])
            |> ignore
            put(
              min,
              string(axis),
              call(global_value("Math"), "min", [lookup(min, axis), n]),
            )
            |> ignore
            put(
              max,
              string(axis),
              call(global_value("Math"), "max", [lookup(max, axis), n]),
            )
            |> ignore
            undef()
          }),
        ])
      }),
    ])
    |> ignore
    call(triangles, "forEach", [
      v(fn(face : V, i : V) -> V {
        return call(face, "forEach", [
          v(fn(n : V, corner : V) -> V {
            return call(indices, "writeUInt16LE", [
              n,
              combine(v(number(i) * 6.0), v(number(corner) * 2.0)),
            ])
          }),
        ])
      }),
    ])
    |> ignore
    let position_accessor : V = prop(accessors, "length")
    call(accessors, "push", [
      obj([
        ("bufferView", view(positions, v(34962))),
        ("componentType", v(5126)),
        ("count", prop(points, "length")),
        ("type", v("VEC3")),
        ("min", min),
        ("max", max),
      ]),
    ])
    |> ignore
    let index_accessor : V = prop(accessors, "length")
    call(accessors, "push", [
      obj([
        ("bufferView", view(indices, v(34963))),
        ("componentType", v(5123)),
        ("count", v(scalar(triangles, "length") * 3.0)),
        ("type", v("SCALAR")),
      ]),
    ])
    |> ignore
    let mesh : V = prop(meshes, "length")
    call(meshes, "push", [
      obj([
        ("name", prop(part, "id")),
        (
          "primitives",
          sequence([
            obj([
              ("attributes", obj([("POSITION", position_accessor)])),
              ("indices", index_accessor),
              ("mode", v(4)),
              ("material", v(0)),
            ]),
          ]),
        ),
      ]),
    ])
    |> ignore
    call(nodes, "push", [
      obj([
        ("name", prop(part, "id")),
        ("mesh", mesh),
        (
          "extras",
          obj([
            (
              "moonmold",
              merge([
                obj([
                  ("instance_id", prop(part, "id")),
                  ("source_name", prop(part, "source_name")),
                  ("source_format", prop(part, "source_format")),
                ]),
                if truthy(prop(part, "source_encoding")) {
                  obj([("source_encoding", prop(part, "source_encoding"))])
                } else {
                  obj([])
                },
                obj([
                  ("source_sha256", prop(part, "source_sha256")),
                  ("source_units", prop(part, "source_units")),
                  ("source_bounds_mm", prop(part, "source_bounds")),
                  ("placed_bounds_mm", prop(part, "bounds")),
                  ("applied_transform", prop(part, "transform")),
                  ("source_losses", prop(part, "losses")),
                ]),
                if truthy(prop(part, "selection")) {
                  obj([("selection", prop(part, "selection"))])
                } else {
                  obj([])
                },
                obj([]),
                if truthy(prop(part, "glb_nodes")) {
                  obj([
                    (
                      "source_glb",
                      obj([
                        ("scene_index", prop(part, "glb_scene_index")),
                        ("nodes", prop(part, "glb_nodes")),
                        ("coordinate_mapping", prop(part, "coordinate_mapping")),
                      ]),
                    ),
                  ])
                } else {
                  obj([])
                },
                obj([("maximum_vertex_rounding_error_mm", part_error_mm)]),
              ]),
            ),
          ]),
        ),
      ]),
    ])
    |> ignore
  }
  let gltf : V = obj([
    (
      "asset",
      obj([
        ("version", v("2.0")),
        ("generator", v("MoonMold reference layout GLB exporter")),
        (
          "extras",
          obj([
            (
              "moonmold",
              obj([
                ("contract_id", v("moonmold.reference-glb.v1")),
                ("representation", v("reference-presentation-derived")),
                ("layout_name", prop(composed, "name")),
                ("layout_sha256", prop(composed, "layout_sha256")),
                ("geometry_sha256", prop(composed, "geometry_sha256")),
                ("input_units", v("mm")),
                ("input_frame", v("placed layout XYZ; Z is the grounding axis")),
                ("output_units", v("m")),
                ("output_frame", v("right-handed Y-up")),
                ("coordinate_mapping", v("[x,y,z] mm -> [x,z,-y]/1000 m")),
                ("maximum_vertex_rounding_error_mm", max_error_mm),
                ("physical_authority", v(false)),
                (
                  "losses",
                  sequence([
                    v(
                      "Placed vertices are rounded to IEEE float32 metres; reported error is conversion error, not engineering accuracy",
                    ),
                    v(
                      "Transforms are baked; original source bytes and editable placements are not embedded. Keep the saved layout JSON",
                    ),
                    v(
                      "Original materials, textures, normals and OBJ object/group names are omitted; source losses remain on each node",
                    ),
                    v(
                      "One neutral double-sided material replaces styling; absent normals use glTF flat shading",
                    ),
                    v(
                      "Unreferenced vertices remain in accessors but are not rendered; no welding, booleans, topology repair or physical assessment",
                    ),
                  ]),
                ),
              ]),
            ),
          ]),
        ),
      ]),
    ),
    ("scene", v(0)),
    (
      "scenes",
      sequence([
        obj([
          ("name", prop(composed, "name")),
          (
            "nodes",
            call(nodes, "map", [v(fn(__value : V, i : V) -> V { return i })]),
          ),
        ]),
      ]),
    ),
    ("nodes", nodes),
    ("meshes", meshes),
    (
      "materials",
      sequence([
        obj([
          ("name", v("Reference neutral (not source material)")),
          ("doubleSided", v(true)),
          (
            "pbrMetallicRoughness",
            obj([
              ("baseColorFactor", sequence([v(0.65), v(0.72), v(0.76), v(1)])),
              ("metallicFactor", v(0)),
              ("roughnessFactor", v(1)),
            ]),
          ),
        ]),
      ]),
    ),
    ("accessors", accessors),
    ("bufferViews", buffer_views),
    ("buffers", sequence([obj([("byteLength", byte_length)])])),
  ])
  let json : V = call(global_value("Buffer"), "from", [
    call(global_value("JSON"), "stringify", [gltf]),
    v("utf8"),
  ])
  let json_length : V = invoke(align4.val, [prop(json, "length")])
  let output : V = call(global_value("Buffer"), "alloc", [
    combine(
      combine(combine(combine(v(12), v(8)), json_length), v(8)),
      byte_length,
    ),
  ])
  call(output, "writeUInt32LE", [v(1179937895.0), v(0)]) |> ignore
  call(output, "writeUInt32LE", [v(2), v(4)]) |> ignore
  call(output, "writeUInt32LE", [prop(output, "length"), v(8)]) |> ignore
  call(output, "writeUInt32LE", [json_length, v(12)]) |> ignore
  call(output, "writeUInt32LE", [v(1313821514.0), v(16)]) |> ignore
  call(output, "fill", [v(32), v(20), combine(v(20), json_length)]) |> ignore
  call(json, "copy", [output, v(20)]) |> ignore
  let bin_header : V = combine(v(20), json_length)
  call(output, "writeUInt32LE", [byte_length, bin_header]) |> ignore
  call(output, "writeUInt32LE", [v(5130562), combine(bin_header, v(4))])
  |> ignore
  call(call(global_value("Buffer"), "concat", [binary, byte_length]), "copy", [
    output,
    combine(bin_header, v(8)),
  ])
  |> ignore
  return output
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  to_gltf.val = v(fn(arg_0 : V) -> V {
    let group_288 : V = arg_0
    let x : V = opt(group_288, "0")
    let y : V = opt(group_288, "1")
    let z : V = opt(group_288, "2")
    return sequence([
      v(number(x) / 1000.0),
      v(number(z) / 1000.0),
      v(-number(y) / 1000.0),
    ])
  })
  reject.val = v(fn(message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
        v("invalid-reference-glb"),
        message,
      ]),
    )
  })
  align4.val = v(fn(n : V) -> V {
    return v(
      number(call(global_value("Math"), "ceil", [v(number(n) / 4.0)])) * 4.0,
    )
  })
  obj([("exportReferenceLayoutGlb", v(export_reference_layout_glb))])
}
