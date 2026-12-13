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
  coalesce,
  default_value,
  type_name,
  wait,
  promise,
  scalar,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let fixture : Ref[V] = Ref(undef())

///|
let bytes : Ref[V] = Ref(undef())

///|
let expected : Ref[V] = Ref(undef())

///|
let sha : Ref[V] = Ref(undef())

///|
let input : Ref[V] = Ref(undef())

///|
let source : Ref[V] = Ref(undef())

///|
let root : Ref[V] = Ref(undef())

///|
let directory : Ref[V] = Ref(undef())

///|
let near : Ref[V] = Ref(undef())

///|
fn unpack(arg_0 : V) -> V {
  let data : V = default_value(arg_0, () => bytes.val)
  let length : V = call(data, "readUInt32LE", [v(12)])
  return obj([
    (
      "g",
      call(global_value("JSON"), "parse", [
        call(data, "subarray", [v(20), combine(v(20), length)]),
      ]),
    ),
    (
      "bin",
      call(global_value("Buffer"), "from", [
        call(data, "subarray", [combine(v(28), length)]),
      ]),
    ),
  ])
}

///|
fn pack(g : V, bin : V) -> V {
  let raw_value : V = call(global_value("Buffer"), "from", [
    call(global_value("JSON"), "stringify", [g]),
  ])
  let json : V = call(global_value("Buffer"), "alloc", [
    v(
      number(
        call(global_value("Math"), "ceil", [
          v(scalar(raw_value, "length") / 4.0),
        ]),
      ) *
      4.0,
    ),
    v(32),
  ])
  call(raw_value, "copy", [json]) |> ignore
  let binary : V = call(global_value("Buffer"), "alloc", [
    v(
      number(
        call(global_value("Math"), "ceil", [v(scalar(bin, "length") / 4.0)]),
      ) *
      4.0,
    ),
  ])
  call(bin, "copy", [binary]) |> ignore
  let result_value : V = call(global_value("Buffer"), "alloc", [
    combine(combine(v(28), prop(json, "length")), prop(binary, "length")),
  ])
  call(result_value, "writeUInt32LE", [v(1179937895.0)]) |> ignore
  call(result_value, "writeUInt32LE", [v(2), v(4)]) |> ignore
  call(result_value, "writeUInt32LE", [prop(result_value, "length"), v(8)])
  |> ignore
  call(result_value, "writeUInt32LE", [prop(json, "length"), v(12)]) |> ignore
  call(result_value, "writeUInt32LE", [v(1313821514.0), v(16)]) |> ignore
  call(json, "copy", [result_value, v(20)]) |> ignore
  let offset : V = combine(v(20), prop(json, "length"))
  call(result_value, "writeUInt32LE", [prop(binary, "length"), offset])
  |> ignore
  call(result_value, "writeUInt32LE", [v(5130562), combine(offset, v(4))])
  |> ignore
  call(binary, "copy", [result_value, combine(offset, v(8))]) |> ignore
  return result_value
}

///|
fn mutate(fn_value : V) -> V {
  let group_2580 : V = unpack(undef())
  let g : V = prop(group_2580, "g")
  let bin : V = prop(group_2580, "bin")
  invoke(fn_value, [g, bin]) |> ignore
  return pack(g, bin)
}

///|
fn simple(arg_0 : V) -> V {
  let group_2645 : V = default_value(arg_0, () => obj([]))
  let type_value : V = default_value(prop(group_2645, "type"), () => v(5123))
  let indexed : V = default_value(prop(group_2645, "indexed"), () => v(true))
  let stride : V = default_value(prop(group_2645, "stride"), () => v(12))
  let offset : V = default_value(prop(group_2645, "offset"), () => v(0))
  let multiple : V = default_value(prop(group_2645, "multiple"), () => v(false))
  let size : V = lookup(
    obj([("5121", v(1)), ("5123", v(2)), ("5125", v(4))]),
    type_value,
  )
  let vertices : V = sequence([
    sequence([v(0), v(0), v(0)]),
    sequence([v(1), v(0), v(0)]),
    sequence([v(0), v(1), v(0)]),
  ])
  let positions : V = call(global_value("Buffer"), "alloc", [
    combine(offset, v(number(stride) * 3.0)),
  ])
  let indices : V = call(global_value("Buffer"), "alloc", [
    v(number(size) * 3.0),
  ])
  call(vertices, "forEach", [
    v(fn(v_value : V, i : V) -> V {
      return call(v_value, "forEach", [
        v(fn(n : V, c : V) -> V {
          return call(positions, "writeFloatLE", [
            n,
            combine(
              combine(offset, v(number(i) * number(stride))),
              v(number(c) * 4.0),
            ),
          ])
        }),
      ])
    }),
  ])
  |> ignore
  call(sequence([v(0), v(1), v(2)]), "forEach", [
    v(fn(n : V, i : V) -> V {
      return call(
        indices,
        string(
          lookup(
            obj([
              ("1", v("writeUInt8")),
              ("2", v("writeUInt16LE")),
              ("4", v("writeUInt32LE")),
            ]),
            size,
          ),
        ),
        [n, v(number(i) * number(size))],
      )
    }),
  ])
  |> ignore
  let primitive : V = merge([
    obj([("attributes", obj([("POSITION", v(0))]))]),
    if truthy(indexed) {
      obj([("indices", v(1))])
    } else {
      obj([])
    },
    obj([("mode", v(4))]),
  ])
  let g : V = obj([
    ("asset", obj([("version", v("2.0"))])),
    ("scene", v(0)),
    ("scenes", sequence([obj([("nodes", sequence([v(0)]))])])),
    ("nodes", sequence([obj([("mesh", v(0))])])),
    (
      "meshes",
      sequence([
        obj([
          (
            "primitives",
            if truthy(multiple) {
              sequence([
                primitive,
                invoke(global_value("structuredClone"), [primitive]),
              ])
            } else {
              sequence([primitive])
            },
          ),
        ]),
      ]),
    ),
    (
      "buffers",
      sequence([
        obj([
          (
            "byteLength",
            combine(prop(positions, "length"), prop(indices, "length")),
          ),
        ]),
      ]),
    ),
    (
      "bufferViews",
      sequence([
        merge([
          obj([
            ("buffer", v(0)),
            ("byteOffset", v(0)),
            ("byteLength", prop(positions, "length")),
          ]),
          if truthy(v(same(stride, v(12)))) {
            obj([])
          } else {
            obj([("byteStride", stride)])
          },
          obj([]),
        ]),
        obj([
          ("buffer", v(0)),
          ("byteOffset", prop(positions, "length")),
          ("byteLength", prop(indices, "length")),
        ]),
      ]),
    ),
    (
      "accessors",
      sequence([
        obj([
          ("bufferView", v(0)),
          ("byteOffset", offset),
          ("componentType", v(5126)),
          ("count", v(3)),
          ("type", v("VEC3")),
        ]),
        obj([
          ("bufferView", v(1)),
          ("componentType", type_value),
          ("count", v(3)),
          ("type", v("SCALAR")),
        ]),
      ]),
    ),
  ])
  return pack(
    g,
    call(global_value("Buffer"), "concat", [sequence([positions, indices])]),
  )
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    fixture.val = @host.checked(() => {
      make(global_value("URL"), [
        v("../fixtures/reference-scene.glb"),
        prop(prop(api_bindings, "meta"), "url"),
      ])
    })
    bytes.val = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_3"), "readFile"), [fixture.val])
    })
    expected.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_3"), "readFile"), [
          make(global_value("URL"), [
            v("../fixtures/reference-scene.expected.json"),
            prop(prop(api_bindings, "meta"), "url"),
          ]),
          v("utf8"),
        ])
      }),
    ])
    sha.val = v(fn(bytes : V) -> V {
      return call(
        call(
          invoke(prop(prop(api_bindings, "dependency_2"), "createHash"), [
            v("sha256"),
          ]),
          "update",
          [bytes],
        ),
        "digest",
        [v("hex")],
      )
    })
    input.val = v(fn(arg_0 : V) -> V {
      let data : V = default_value(arg_0, () => bytes.val)
      return obj([
        ("data_base64", call(data, "toString", [v("base64")])),
        ("name", v("scene")),
      ])
    })
    source.val = v(fn(arg_0 : V) -> V {
      let data : V = default_value(arg_0, () => bytes.val)
      return merge([
        obj([("input_format", v("glb")), ("units", v("m"))]),
        invoke(input.val, [data]),
        obj([]),
      ])
    })
    root.val = @host.checked(() => {
      coalesce(
        prop(
          prop(global_value("process"), "env"),
          "MOONMOLD_GLB_IMPORT_TEST_ROOT",
        ),
        () => {
          call(prop(prop(api_bindings, "dependency_7"), "default"), "join", [
            invoke(prop(prop(api_bindings, "dependency_6"), "tmpdir"), []),
            v("moonmold-glb-import-tests"),
          ])
        },
      )
    })
    wait(() => {
      invoke(prop(prop(api_bindings, "dependency_3"), "mkdir"), [
        root.val,
        obj([("recursive", v(true))]),
      ])
    })
    |> ignore
    directory.val = v(fn() -> V {
      return invoke(prop(prop(api_bindings, "dependency_3"), "mkdtemp"), [
        call(prop(prop(api_bindings, "dependency_7"), "default"), "join", [
          root.val,
          v("case-"),
        ]),
      ])
    })
    near.val = v(fn(a : V, b : V, arg_2 : V) -> V {
      let epsilon : V = default_value(arg_2, () => v(1.0e-9))
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(a, "length"),
        prop(b, "length"),
      ])
      |> ignore
      call(a, "forEach", [
        v(fn(n : V, i : V) -> V {
          return if truthy(call(global_value("Array"), "isArray", [n])) {
            invoke(near.val, [n, lookup(b, i), epsilon])
          } else {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
              v(
                number(
                  call(global_value("Math"), "abs", [
                    v(number(n) - number(lookup(b, i))),
                  ]),
                ) <=
                number(epsilon),
              ),
              v(string(n) + " != " + string(lookup(b, i))),
            ])
          }
        }),
      ])
      |> ignore
      undef()
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "independent GLB scene fixture preserves hierarchy, nonuniform scaling, reflection, units and winding",
        ),
        v(fn() -> V {
          let result_value : V = invoke(
            prop(
              prop(api_bindings, "dependency_10"),
              "importReferenceGlbLayout",
            ),
            [invoke(input.val, [])],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "instance_count"),
            v(2),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(result_value, "parts"), "map", [
                v(fn(p : V) -> V { return prop(p, "id") }),
              ]),
              sequence([v("Upper_panel-node-1"), v("Mirrored_panel-node-2")]),
            ],
          )
          |> ignore
          call(prop(expected.val, "parts"), "forEach", [
            v(fn(part : V, i : V) -> V {
              let actual : V = lookup(prop(result_value, "parts"), i)
              let vs : V = call(prop(result_value, "vertices"), "slice", [
                prop(prop(actual, "vertex_range"), "start"),
                combine(
                  prop(prop(actual, "vertex_range"), "start"),
                  prop(prop(actual, "vertex_range"), "count"),
                ),
              ])
              invoke(near.val, [vs, prop(part, "vertices")]) |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(
                    call(prop(result_value, "triangles"), "slice", [
                      prop(prop(actual, "triangle_range"), "start"),
                      combine(
                        prop(prop(actual, "triangle_range"), "start"),
                        prop(prop(actual, "triangle_range"), "count"),
                      ),
                    ]),
                    "map",
                    [
                      v(fn(face : V) -> V {
                        return call(face, "map", [
                          v(fn(v_value : V) -> V {
                            return v(
                              number(v_value) -
                              number(
                                prop(prop(actual, "vertex_range"), "start"),
                              ),
                            )
                          }),
                        ])
                      }),
                    ],
                  ),
                  prop(part, "triangles"),
                ],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(actual, "source_sha256"), invoke(sha.val, [bytes.val])],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(actual, "source_units"), v("m")],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(lookup(prop(actual, "glb_nodes"), v(0)), "node_index"),
                  prop(part, "node_index"),
                ],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    lookup(prop(actual, "glb_nodes"), v(0)),
                    "winding_reversed",
                  ),
                  v(same(i, v(1))),
                ],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(actual, "coordinate_mapping"),
                  make(global_value("RegExp"), [
                    v("metres\\/Y-up.*millimetres\\/Z-up"),
                    v(""),
                  ]),
                ],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  call(prop(actual, "losses"), "join", [v(" ")]),
                  make(global_value("RegExp"), [v("NORMAL.*omitted"), v("")]),
                ],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  call(prop(actual, "losses"), "join", [v(" ")]),
                  make(global_value("RegExp"), [v("Materials"), v("")]),
                ],
              )
              |> ignore
              undef()
            }),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "physical_authority"),
            v(false),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "node instances edit independently, retain exact sources and reopen deterministically for section and exports",
        ),
        v(fn() -> V {
          let initial : V = invoke(
            prop(
              prop(api_bindings, "dependency_10"),
              "importReferenceGlbLayout",
            ),
            [invoke(input.val, [])],
          )
          let layout : V = call(global_value("JSON"), "parse", [
            prop(prop(initial, "exports"), "layout"),
          ])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(
                prop(
                  prop(api_bindings, "dependency_11"),
                  "composeReferenceLayout",
                ),
                [layout],
              ),
              initial,
            ],
          )
          |> ignore
          for
            element_5145 in entries(
              call(prop(layout, "instances"), "entries", []),
            ) {
            let group_5145 : V = element_5145
            let i : V = opt(group_5145, "0")
            let item : V = opt(group_5145, "1")
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(prop(item, "source"), "data_base64"),
              call(bytes.val, "toString", [v("base64")]),
            ])
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(prop(item, "source"), "node_ids"),
                sequence([combine(i, v(1))]),
              ],
            )
            |> ignore
          }
          put(
            prop(lookup(prop(layout, "instances"), v(1)), "transform"),
            "translation_mm",
            sequence([v(500), v(0), v(0)]),
          )
          |> ignore
          let edited : V = invoke(
            prop(prop(api_bindings, "dependency_11"), "composeReferenceLayout"),
            [layout],
          )
          invoke(near.val, [
            call(prop(edited, "vertices"), "slice", [v(0), v(4)]),
            call(prop(initial, "vertices"), "slice", [v(0), v(4)]),
          ])
          |> ignore
          invoke(near.val, [
            call(prop(edited, "vertices"), "slice", [v(4)]),
            call(call(prop(initial, "vertices"), "slice", [v(4)]), "map", [
              v(fn(p : V) -> V {
                return sequence([
                  combine(lookup(p, v(0)), v(500)),
                  lookup(p, v(1)),
                  lookup(p, v(2)),
                ])
              }),
            ]),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [prop(edited, "layout_sha256"), prop(initial, "layout_sha256")],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [prop(edited, "geometry_sha256"), prop(initial, "geometry_sha256")],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(
                prop(
                  prop(api_bindings, "dependency_11"),
                  "composeReferenceLayout",
                ),
                [
                  call(global_value("JSON"), "parse", [
                    prop(prop(edited, "exports"), "layout"),
                  ]),
                ],
              ),
              edited,
            ],
          )
          |> ignore
          for format in entries(sequence([v("obj"), v("stl")])) {
            let re : V = invoke(
              prop(prop(api_bindings, "dependency_8"), "importReferenceMesh"),
              [
                obj([
                  ("input_format", format),
                  ("units", v("mm")),
                  ("text", lookup(prop(edited, "exports"), format)),
                ]),
              ],
            )
            invoke(near.val, [
              call(prop(re, "triangles"), "flatMap", [
                v(fn(face : V) -> V {
                  return call(face, "map", [
                    v(fn(i : V) -> V { return lookup(prop(re, "vertices"), i) }),
                  ])
                }),
              ]),
              call(prop(edited, "triangles"), "flatMap", [
                v(fn(face : V) -> V {
                  return call(face, "map", [
                    v(fn(i : V) -> V {
                      return lookup(prop(edited, "vertices"), i)
                    }),
                  ])
                }),
              ]),
            ])
            |> ignore
          }
          let exported : V = invoke(
            prop(
              prop(api_bindings, "dependency_12"),
              "exportReferenceLayoutGlb",
            ),
            [prop(edited, "layout")],
          )
          let reimported : V = invoke(
            prop(
              prop(api_bindings, "dependency_10"),
              "importReferenceGlbLayout",
            ),
            [invoke(input.val, [exported])],
          )
          invoke(near.val, [
            prop(reimported, "vertices"),
            prop(edited, "vertices"),
            v(0.0001),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(reimported, "triangle_count"),
            v(8),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              lookup(
                prop(
                  prop(
                    prop(
                      prop(
                        lookup(prop(prop(unpack(exported), "g"), "nodes"), v(1)),
                        "extras",
                      ),
                      "moonmold",
                    ),
                    "source_glb",
                  ),
                  "nodes",
                ),
                v(0),
              ),
              "node_index",
            ),
            v(2),
          ])
          |> ignore
          let section : V = invoke(
            prop(prop(api_bindings, "dependency_13"), "sectionReferenceLayout"),
            [
              prop(edited, "layout"),
              obj([("axis", v("z")), ("position_mm", v(210))]),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            v(number(prop(section, "segment_count")) > 0.0),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "scene selection uses default scene and exact mesh-node IDs, never group subtrees or untrusted extras",
        ),
        v(fn() -> V {
          let selected : V = invoke(
            prop(
              prop(api_bindings, "dependency_10"),
              "importReferenceGlbLayout",
            ),
            [
              merge([
                obj([]),
                invoke(input.val, []),
                obj([("node_ids", sequence([v(2)]))]),
              ]),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(selected, "instance_count"),
            v(1),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                prop(
                  lookup(prop(prop(selected, "layout"), "instances"), v(0)),
                  "source",
                ),
                "node_ids",
              ),
              sequence([v(2)]),
            ],
          )
          |> ignore
          let reversed : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "importReferenceMesh"),
            [
              merge([
                obj([]),
                invoke(source.val, []),
                obj([("node_ids", sequence([v(2), v(1)]))]),
              ]),
            ],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(reversed, "glb_node_ids"), sequence([v(1), v(2)])],
          )
          |> ignore
          for
            node_ids in entries(
              sequence([
                sequence([]),
                sequence([v(0)]),
                sequence([v(999)]),
                sequence([v(1), v(1)]),
                sequence([v("1")]),
                sequence([v(1.5)]),
                absent,
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_10"),
                      "importReferenceGlbLayout",
                    ),
                    [
                      merge([
                        obj([]),
                        invoke(input.val, []),
                        obj([("node_ids", node_ids)]),
                      ]),
                    ],
                  )
                }),
                make(global_value("RegExp"), [v("node_ids"), v("")]),
              ],
            )
            |> ignore
          }
          let alternative : V = mutate(
            v(fn(g : V) -> V {
              call(prop(g, "nodes"), "push", [
                obj([("name", v("other")), ("mesh", v(0))]),
              ])
              |> ignore
              call(prop(g, "scenes"), "push", [
                obj([("nodes", sequence([v(3)]))]),
              ])
              |> ignore
              put(g, "scene", v(1)) |> ignore
              put(
                prop(g, "asset"),
                "extras",
                obj([
                  (
                    "moonmold",
                    obj([("source_sha256", v("forged")), ("units", v("in"))]),
                  ),
                ]),
              )
              |> ignore
              undef()
            }),
          )
          let other : V = invoke(
            prop(
              prop(api_bindings, "dependency_10"),
              "importReferenceGlbLayout",
            ),
            [invoke(input.val, [alternative])],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(other, "instance_count"),
            v(1),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(lookup(prop(other, "parts"), v(0)), "source_sha256"),
            invoke(sha.val, [alternative]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(lookup(prop(other, "parts"), v(0)), "source_units"),
            v("m"),
          ])
          |> ignore
          invoke(near.val, [
            prop(other, "vertices"),
            sequence([
              sequence([v(0), v(0), v(0)]),
              sequence([
                v(
                  number(call(global_value("Math"), "fround", [v(0.02)])) *
                  1000.0,
                ),
                v(0),
                v(0),
              ]),
              sequence([
                v(0),
                v(0),
                v(
                  number(call(global_value("Math"), "fround", [v(0.03)])) *
                  1000.0,
                ),
              ]),
              sequence([
                v(0),
                v(
                  -number(call(global_value("Math"), "fround", [v(0.04)])) *
                  1000.0,
                ),
                v(0),
              ]),
            ]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_9"), "parseReferenceGlb"),
                [
                  mutate(
                    v(fn(g : V) -> V {
                      call(prop(g, "scenes"), "push", [
                        obj([("nodes", sequence([v(0)]))]),
                      ])
                      |> ignore
                      call(global_value("Reflect"), "deleteProperty", [
                        g,
                        v("scene"),
                      ])
                      |> ignore
                      undef()
                    }),
                  ),
                ],
              )
            }),
            make(global_value("RegExp"), [v("explicit default scene"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(
                prop(prop(api_bindings, "dependency_9"), "parseReferenceGlb"),
                [
                  mutate(
                    v(fn(g : V) -> V {
                      return call(global_value("Reflect"), "deleteProperty", [
                        g,
                        v("scene"),
                      ])
                    }),
                  ),
                ],
              ),
              "glb_scene_index",
            ),
            v(0),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "unsigned 8/16/32-bit indices, nonindexed triangles, interleaved positions and multiple primitives import",
        ),
        v(fn() -> V {
          for type_value in entries(sequence([v(5121), v(5123), v(5125)])) {
            for stride in entries(sequence([v(12), v(24)])) {
              for offset in entries(sequence([v(0), v(4)])) {
                let mesh : V = invoke(
                  prop(prop(api_bindings, "dependency_9"), "parseReferenceGlb"),
                  [
                    simple(
                      obj([
                        ("type", type_value),
                        ("stride", stride),
                        ("offset", offset),
                      ]),
                    ),
                  ],
                )
                invoke(near.val, [
                  prop(mesh, "vertices"),
                  sequence([
                    sequence([v(0), v(0), v(0)]),
                    sequence([v(1000), v(0), v(0)]),
                    sequence([v(0), v(0), v(1000)]),
                  ]),
                ])
                |> ignore
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "deepEqual",
                  [
                    prop(mesh, "triangles"),
                    sequence([sequence([v(0), v(1), v(2)])]),
                  ],
                )
                |> ignore
              }
            }
          }
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                invoke(
                  prop(prop(api_bindings, "dependency_9"), "parseReferenceGlb"),
                  [simple(obj([("indexed", v(false))]))],
                ),
                "triangles",
              ),
              sequence([sequence([v(0), v(1), v(2)])]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                invoke(
                  prop(prop(api_bindings, "dependency_9"), "parseReferenceGlb"),
                  [simple(obj([("multiple", v(true))]))],
                ),
                "triangles",
              ),
              sequence([
                sequence([v(0), v(1), v(2)]),
                sequence([v(3), v(4), v(5)]),
              ]),
            ],
          )
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "every truncated fixture and invalid framing, UTF-8 JSON, padding or external buffer rejects",
        ),
        v(fn() -> V {
          for i = v(0)
              truthy(v(number(i) < scalar(bytes.val, "length")))
              i = v(number(i) + 1.0) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_9"),
                      "parseReferenceGlb",
                    ),
                    [call(bytes.val, "subarray", [v(0), i])],
                  )
                }),
                obj([("code", v("invalid-reference-glb-import"))]),
                v("length " + string(i)),
              ],
            )
            |> ignore
          }
          for
            element_8506 in entries(
              sequence([
                sequence([v(0), v(0)]),
                sequence([v(4), v(1)]),
                sequence([v(8), combine(prop(bytes.val, "length"), v(4))]),
                sequence([v(12), v(3)]),
                sequence([v(16), v(0)]),
              ]),
            ) {
            let group_8506 : V = element_8506
            let offset : V = opt(group_8506, "0")
            let value : V = opt(group_8506, "1")
            let bad : V = call(global_value("Buffer"), "from", [bytes.val])
            call(bad, "writeUInt32LE", [value, offset]) |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_9"),
                      "parseReferenceGlb",
                    ),
                    [bad],
                  )
                }),
                obj([("code", v("invalid-reference-glb-import"))]),
              ],
            )
            |> ignore
          }
          let utf : V = call(global_value("Buffer"), "from", [bytes.val])
          put(utf, string(v(20)), v(255)) |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_9"), "parseReferenceGlb"),
                [utf],
              )
            }),
            make(global_value("RegExp"), [v("UTF-8 JSON"), v("")]),
          ])
          |> ignore
          let bad_json : V = call(global_value("Buffer"), "from", [bytes.val])
          put(bad_json, string(v(20)), v(91)) |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_9"), "parseReferenceGlb"),
                [bad_json],
              )
            }),
            make(global_value("RegExp"), [v("UTF-8 JSON"), v("")]),
          ])
          |> ignore
          let group_8933 : V = unpack(undef())
          let g : V = prop(group_8933, "g")
          let bin : V = prop(group_8933, "bin")
          ({
            let prior = prop(lookup(prop(g, "buffers"), v(0)), "byteLength")
            put(
              lookup(prop(g, "buffers"), v(0)),
              "byteLength",
              v(
                number(prop(lookup(prop(g, "buffers"), v(0)), "byteLength")) -
                number(v(1)),
              ),
            )
            |> ignore
            prior
          })
          |> ignore
          put(bin, string(v(scalar(bin, "length") - 1.0)), v(1)) |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_9"), "parseReferenceGlb"),
                [pack(g, bin)],
              )
            }),
            make(global_value("RegExp"), [v("padding"), v("")]),
          ])
          |> ignore
          for
            uri in entries(
              sequence([
                v("https://example.invalid/private"),
                v("data:application/octet-stream;base64,AA=="),
                v("file:///tmp/source"),
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_9"),
                      "parseReferenceGlb",
                    ),
                    [
                      mutate(
                        v(fn(g : V) -> V {
                          return put(
                            lookup(prop(g, "buffers"), v(0)),
                            "uri",
                            uri,
                          )
                        }),
                      ),
                    ],
                  )
                }),
                make(global_value("RegExp"), [
                  v("buffers are unsupported"),
                  v(""),
                ]),
              ],
            )
            |> ignore
          }
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "accessor bounds, geometry, alignment, indices and buffer declarations fail with bounded errors",
        ),
        v(fn() -> V {
          let changes : V = sequence([
            v(fn(g : V) -> V {
              return put(
                lookup(prop(g, "bufferViews"), v(0)),
                "byteOffset",
                v(1000),
              )
            }),
            v(fn(g : V) -> V {
              return put(
                lookup(prop(g, "bufferViews"), v(0)),
                "byteLength",
                v(1000000),
              )
            }),
            v(fn(g : V) -> V {
              return put(lookup(prop(g, "bufferViews"), v(0)), "buffer", v(1))
            }),
            v(fn(g : V) -> V {
              return put(
                lookup(prop(g, "bufferViews"), v(0)),
                "byteStride",
                v(11),
              )
            }),
            v(fn(g : V) -> V {
              return put(
                lookup(prop(g, "bufferViews"), v(0)),
                "byteStride",
                v(8),
              )
            }),
            v(fn(g : V) -> V {
              return put(
                lookup(prop(g, "bufferViews"), v(1)),
                "byteStride",
                v(4),
              )
            }),
            v(fn(g : V) -> V {
              return put(lookup(prop(g, "accessors"), v(0)), "byteOffset", v(2))
            }),
            v(fn(g : V) -> V {
              return put(lookup(prop(g, "accessors"), v(0)), "count", v(40001))
            }),
            v(fn(g : V) -> V {
              return put(
                lookup(prop(g, "accessors"), v(0)),
                "componentType",
                v(5123),
              )
            }),
            v(fn(g : V) -> V {
              return put(lookup(prop(g, "accessors"), v(0)), "type", v("VEC2"))
            }),
            v(fn(g : V) -> V {
              return put(
                lookup(prop(g, "accessors"), v(0)),
                "normalized",
                v(true),
              )
            }),
            v(fn(g : V) -> V {
              return put(lookup(prop(g, "accessors"), v(0)), "sparse", obj([]))
            }),
            v(fn(g : V) -> V {
              return put(lookup(prop(g, "accessors"), v(0)), "bufferView", v(4))
            }),
            v(fn(g : V) -> V {
              return put(
                lookup(prop(g, "accessors"), v(2)),
                "componentType",
                v(5122),
              )
            }),
            v(fn(g : V) -> V {
              return put(lookup(prop(g, "accessors"), v(2)), "count", v(11))
            }),
            v(fn(g : V) -> V {
              return put(lookup(prop(g, "accessors"), v(2)), "count", v(120001))
            }),
            v(fn(g : V) -> V { return put(g, "buffers", sequence([])) }),
            v(fn(g : V) -> V {
              return put(lookup(prop(g, "buffers"), v(0)), "byteLength", v(119))
            }),
          ])
          for change in entries(changes) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_9"),
                      "parseReferenceGlb",
                    ),
                    [mutate(change)],
                  )
                }),
                obj([("code", v("invalid-reference-glb-import"))]),
              ],
            )
            |> ignore
          }
          for
            value in entries(
              sequence([
                global_value("NaN"),
                global_value("Infinity"),
                v(100000000000000000000.0),
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_9"),
                      "parseReferenceGlb",
                    ),
                    [
                      mutate(
                        v(fn(_g : V, bin : V) -> V {
                          return call(bin, "writeFloatLE", [value, v(24)])
                        }),
                      ),
                    ],
                  )
                }),
                obj([("code", v("invalid-reference-glb-import"))]),
              ],
            )
            |> ignore
          }
          for value in entries(sequence([v(4), v(65535)])) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_9"),
                      "parseReferenceGlb",
                    ),
                    [
                      mutate(
                        v(fn(_g : V, bin : V) -> V {
                          return call(bin, "writeUInt16LE", [value, v(96)])
                        }),
                      ),
                    ],
                  )
                }),
                make(global_value("RegExp"), [v("indices"), v("")]),
              ],
            )
            |> ignore
          }
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_9"), "parseReferenceGlb"),
                [
                  mutate(
                    v(fn(_g : V, bin : V) -> V {
                      return call(bin, "writeUInt16LE", [v(0), v(98)])
                    }),
                  ),
                ],
              )
            }),
            make(global_value("RegExp"), [v("degenerate"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_9"), "parseReferenceGlb"),
                [
                  mutate(
                    v(fn(g : V) -> V {
                      return put(
                        lookup(prop(g, "nodes"), v(0)),
                        "translation",
                        sequence([v(100000000), v(0), v(0)]),
                      )
                    }),
                  ),
                ],
              )
            }),
            make(global_value("RegExp"), [v("coordinate"), v("")]),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "hierarchy cycles, multiple parents, duplicate roots, invalid children and excessive depth reject",
        ),
        v(fn() -> V {
          let changes : V = sequence([
            v(fn(g : V) -> V {
              return put(
                lookup(prop(g, "nodes"), v(1)),
                "children",
                sequence([v(0)]),
              )
            }),
            v(fn(g : V) -> V {
              return put(
                lookup(prop(g, "nodes"), v(0)),
                "children",
                sequence([v(1), v(1)]),
              )
            }),
            v(fn(g : V) -> V {
              return put(
                lookup(prop(g, "nodes"), v(2)),
                "children",
                sequence([v(1)]),
              )
            }),
            v(fn(g : V) -> V {
              return put(
                lookup(prop(g, "scenes"), v(0)),
                "nodes",
                sequence([v(1)]),
              )
            }),
            v(fn(g : V) -> V {
              return put(
                lookup(prop(g, "scenes"), v(0)),
                "nodes",
                sequence([v(0), v(0)]),
              )
            }),
            v(fn(g : V) -> V {
              return put(
                lookup(prop(g, "nodes"), v(0)),
                "children",
                sequence([v(999)]),
              )
            }),
            v(fn(g : V) -> V {
              return put(lookup(prop(g, "nodes"), v(0)), "children", v("bad"))
            }),
            v(fn(g : V) -> V {
              return put(lookup(prop(g, "nodes"), v(1)), "mesh", v(99))
            }),
            v(fn(g : V) -> V {
              return put(lookup(prop(g, "scenes"), v(0)), "nodes", sequence([]))
            }),
            v(fn(g : V) -> V { return put(g, "scene", v(4)) }),
            v(fn(g : V) -> V {
              return put(
                lookup(prop(g, "nodes"), v(0)),
                "name",
                call(v("x"), "repeat", [v(201)]),
              )
            }),
          ])
          for change in entries(changes) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_9"),
                      "parseReferenceGlb",
                    ),
                    [mutate(change)],
                  )
                }),
                obj([("code", v("invalid-reference-glb-import"))]),
              ],
            )
            |> ignore
          }
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_9"), "parseReferenceGlb"),
                [
                  mutate(
                    v(fn(g : V) -> V {
                      put(
                        g,
                        "nodes",
                        call(global_value("Array"), "from", [
                          obj([("length", v(65))]),
                          v(fn(__value : V, i : V) -> V {
                            return if truthy(v(same(i, v(64)))) {
                              obj([("mesh", v(0))])
                            } else {
                              obj([("children", sequence([combine(i, v(1))]))])
                            }
                          }),
                        ]),
                      )
                      |> ignore
                      undef()
                    }),
                  ),
                ],
              )
            }),
            make(global_value("RegExp"), [v("64 levels"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_9"), "parseReferenceGlb"),
                [
                  mutate(
                    v(fn(g : V) -> V {
                      put(
                        g,
                        "nodes",
                        call(global_value("Array"), "from", [
                          obj([("length", v(257))]),
                          v(fn() -> V { return obj([("mesh", v(0))]) }),
                        ]),
                      )
                      |> ignore
                      undef()
                    }),
                  ),
                ],
              )
            }),
            make(global_value("RegExp"), [v("nodes"), v("")]),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "static-subset errors reject unsupported animation skin morph compression and transforms explicitly",
        ),
        v(fn() -> V {
          let changes : V = sequence([
            v(fn(g : V) -> V {
              return put(g, "animations", sequence([obj([])]))
            }),
            v(fn(g : V) -> V { return put(g, "skins", sequence([obj([])])) }),
            v(fn(g : V) -> V {
              return put(lookup(prop(g, "nodes"), v(1)), "skin", v(0))
            }),
            v(fn(g : V) -> V {
              return put(
                lookup(prop(g, "nodes"), v(1)),
                "weights",
                sequence([]),
              )
            }),
            v(fn(g : V) -> V {
              return put(
                lookup(prop(g, "meshes"), v(0)),
                "weights",
                sequence([]),
              )
            }),
            v(fn(g : V) -> V {
              return put(
                lookup(
                  prop(lookup(prop(g, "meshes"), v(0)), "primitives"),
                  v(0),
                ),
                "targets",
                sequence([]),
              )
            }),
            v(fn(g : V) -> V {
              return put(
                lookup(
                  prop(lookup(prop(g, "meshes"), v(0)), "primitives"),
                  v(0),
                ),
                "mode",
                v(5),
              )
            }),
            v(fn(g : V) -> V {
              return put(
                prop(
                  lookup(
                    prop(lookup(prop(g, "meshes"), v(0)), "primitives"),
                    v(0),
                  ),
                  "attributes",
                ),
                "JOINTS_0",
                v(1),
              )
            }),
            v(fn(g : V) -> V {
              return put(
                g,
                "extensionsUsed",
                sequence([v("KHR_draco_mesh_compression")]),
              )
            }),
            v(fn(g : V) -> V {
              return put(
                g,
                "extensionsRequired",
                sequence([v("KHR_mesh_quantization")]),
              )
            }),
            v(fn(g : V) -> V {
              return put(
                lookup(
                  prop(lookup(prop(g, "meshes"), v(0)), "primitives"),
                  v(0),
                ),
                "extensions",
                obj([("KHR_draco_mesh_compression", obj([]))]),
              )
            }),
            v(fn(g : V) -> V {
              return put(
                lookup(prop(g, "nodes"), v(0)),
                "scale",
                sequence([v(0), v(1), v(1)]),
              )
            }),
            v(fn(g : V) -> V {
              return put(
                lookup(prop(g, "nodes"), v(0)),
                "rotation",
                sequence([v(0), v(0), v(0), v(2)]),
              )
            }),
            v(fn(g : V) -> V {
              return put(
                lookup(prop(g, "nodes"), v(0)),
                "translation",
                sequence([v(1), v(2)]),
              )
            }),
            v(fn(g : V) -> V {
              return put(
                lookup(prop(g, "nodes"), v(2)),
                "translation",
                sequence([v(0), v(0), v(0)]),
              )
            }),
            v(fn(g : V) -> V {
              return put(
                prop(lookup(prop(g, "nodes"), v(2)), "matrix"),
                string(v(3)),
                v(1),
              )
            }),
            v(fn(g : V) -> V {
              return put(
                prop(lookup(prop(g, "nodes"), v(2)), "matrix"),
                string(v(4)),
                v(1),
              )
            }),
            v(fn(g : V) -> V {
              return put(prop(g, "asset"), "version", v("1.0"))
            }),
          ])
          for change in entries(changes) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_9"),
                      "parseReferenceGlb",
                    ),
                    [mutate(change)],
                  )
                }),
                obj([("code", v("invalid-reference-glb-import"))]),
              ],
            )
            |> ignore
          }
          let images : V = mutate(
            v(fn(g : V) -> V {
              put(
                g,
                "images",
                sequence([
                  obj([("uri", v("https://example.invalid/not-fetched.png"))]),
                ]),
              )
              |> ignore
              put(g, "cameras", sequence([obj([])])) |> ignore
              undef()
            }),
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            call(
              prop(
                invoke(
                  prop(prop(api_bindings, "dependency_9"), "parseReferenceGlb"),
                  [images],
                ),
                "losses",
              ),
              "join",
              [v(" ")],
            ),
            make(global_value("RegExp"), [v("never fetched"), v("")]),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "source identity, explicit frame/units and exact retained byte source are required",
        ),
        v(fn() -> V {
          for
            bad in entries(
              sequence([
                merge([
                  obj([]),
                  invoke(source.val, []),
                  obj([("units", v("mm"))]),
                ]),
                merge([
                  obj([]),
                  invoke(source.val, []),
                  obj([("units", undef())]),
                ]),
                merge([
                  obj([]),
                  invoke(source.val, []),
                  obj([("text", v("glTF"))]),
                ]),
                merge([
                  obj([]),
                  invoke(source.val, []),
                  obj([
                    (
                      "data_base64",
                      combine(
                        call(bytes.val, "toString", [v("base64")]),
                        v("\n"),
                      ),
                    ),
                  ]),
                ]),
                merge([
                  obj([]),
                  invoke(source.val, []),
                  obj([("data_base64", v("AB=="))]),
                ]),
                merge([
                  obj([]),
                  invoke(source.val, []),
                  obj([("part_ids", sequence([v("object-1")]))]),
                ]),
                obj([
                  ("input_format", v("obj")),
                  ("units", v("mm")),
                  ("text", v("")),
                  ("node_ids", sequence([v(1)])),
                ]),
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "importReferenceMesh",
                    ),
                    [bad],
                  )
                }),
              ],
            )
            |> ignore
          }
          for
            bad in entries(
              sequence([
                absent,
                sequence([]),
                obj([]),
                merge([
                  obj([]),
                  invoke(input.val, []),
                  obj([("url", v("https://example.invalid/model"))]),
                ]),
                merge([
                  obj([]),
                  invoke(input.val, []),
                  obj([("name", v("bad name"))]),
                ]),
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_10"),
                      "importReferenceGlbLayout",
                    ),
                    [bad],
                  )
                }),
              ],
            )
            |> ignore
          }
          let changed : V = mutate(
            v(fn(g : V) -> V {
              return put(
                prop(g, "asset"),
                "generator",
                v("changed only metadata"),
              )
            }),
          )
          let before : V = invoke(
            prop(
              prop(api_bindings, "dependency_10"),
              "importReferenceGlbLayout",
            ),
            [invoke(input.val, [])],
          )
          let after : V = invoke(
            prop(
              prop(api_bindings, "dependency_10"),
              "importReferenceGlbLayout",
            ),
            [invoke(input.val, [changed])],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(before, "geometry_sha256"),
            prop(after, "geometry_sha256"),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [prop(before, "layout_sha256"), prop(after, "layout_sha256")],
          )
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "input byte, total geometry, node count and self-contained layout size bounds remain effective",
        ),
        v(fn() -> V {
          let group_13414 : V = unpack(undef())
          let g : V = prop(group_13414, "g")
          let bin : V = prop(group_13414, "bin")
          put(g, "extras", obj([("padding", v(""))])) |> ignore
          let mut data : V = pack(g, bin)
          put(
            prop(g, "extras"),
            "padding",
            call(v("a"), "repeat", [v(400000.0 - scalar(data, "length"))]),
          )
          |> ignore
          ({
            data = pack(g, bin)
            data
          })
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(data, "length"),
            v(400000),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(
                invoke(
                  prop(prop(api_bindings, "dependency_9"), "parseReferenceGlb"),
                  [data],
                ),
                "triangles",
              ),
              "length",
            ),
            v(8),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_9"), "parseReferenceGlb"),
                [
                  call(global_value("Buffer"), "concat", [
                    sequence([
                      data,
                      call(global_value("Buffer"), "alloc", [v(4)]),
                    ]),
                  ]),
                ],
              )
            }),
            make(global_value("RegExp"), [v("400000"), v("")]),
          ])
          |> ignore
          let many : V = v(fn(n : V) -> V {
            return mutate(
              v(fn(g : V) -> V {
                put(
                  g,
                  "nodes",
                  call(global_value("Array"), "from", [
                    obj([("length", n)]),
                    v(fn(__value : V, i : V) -> V {
                      return obj([
                        ("name", v("same")),
                        ("mesh", v(0)),
                        ("translation", sequence([i, v(0), v(0)])),
                      ])
                    }),
                  ]),
                )
                |> ignore
                put(
                  lookup(prop(g, "scenes"), v(0)),
                  "nodes",
                  call(prop(g, "nodes"), "map", [
                    v(fn(__value : V, i : V) -> V { return i }),
                  ]),
                )
                |> ignore
                undef()
              }),
            )
          })
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(
                prop(
                  prop(api_bindings, "dependency_10"),
                  "importReferenceGlbLayout",
                ),
                [invoke(input.val, [invoke(many, [v(16)])])],
              ),
              "instance_count",
            ),
            v(16),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(
                  prop(api_bindings, "dependency_10"),
                  "importReferenceGlbLayout",
                ),
                [invoke(input.val, [invoke(many, [v(17)])])],
              )
            }),
            make(global_value("RegExp"), [v("more than 16"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(
                prop(
                  prop(api_bindings, "dependency_10"),
                  "importReferenceGlbLayout",
                ),
                [
                  merge([
                    obj([]),
                    invoke(input.val, [invoke(many, [v(17)])]),
                    obj([("node_ids", sequence([v(16)]))]),
                  ]),
                ],
              ),
              "instance_count",
            ),
            v(1),
          ])
          |> ignore
          let layout : V = prop(
            invoke(
              prop(
                prop(api_bindings, "dependency_10"),
                "importReferenceGlbLayout",
              ),
              [
                merge([
                  obj([]),
                  invoke(input.val, [data]),
                  obj([("node_ids", sequence([v(1)]))]),
                ]),
              ],
            ),
            "layout",
          )
          put(
            layout,
            "instances",
            call(global_value("Array"), "from", [
              obj([("length", v(4))]),
              v(fn(__value : V, i : V) -> V {
                return merge([
                  obj([]),
                  invoke(global_value("structuredClone"), [
                    lookup(prop(layout, "instances"), v(0)),
                  ]),
                  obj([("id", v("copy-" + string(i)))]),
                ])
              }),
            ]),
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(
                  prop(api_bindings, "dependency_11"),
                  "composeReferenceLayout",
                ),
                [layout],
              )
            }),
            make(global_value("RegExp"), [v("2000000"), v("")]),
          ])
          |> ignore
          let dense : V = mutate(
            v(fn(g : V) -> V {
              put(
                lookup(prop(g, "meshes"), v(0)),
                "primitives",
                call(global_value("Array"), "from", [
                  obj([("length", v(256))]),
                  v(fn() -> V {
                    return invoke(global_value("structuredClone"), [
                      lookup(
                        prop(lookup(prop(g, "meshes"), v(0)), "primitives"),
                        v(0),
                      ),
                    ])
                  }),
                ]),
              )
              |> ignore
              put(
                g,
                "nodes",
                call(global_value("Array"), "from", [
                  obj([("length", v(40))]),
                  v(fn() -> V { return obj([("mesh", v(0))]) }),
                ]),
              )
              |> ignore
              put(
                lookup(prop(g, "scenes"), v(0)),
                "nodes",
                call(prop(g, "nodes"), "map", [
                  v(fn(__value : V, i : V) -> V { return i }),
                ]),
              )
              |> ignore
              undef()
            }),
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_9"), "parseReferenceGlb"),
                [dense],
              )
            }),
            make(global_value("RegExp"), [v("40000"), v("")]),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "real CLI imports, selectively converts, edits/reopens and preserves exclusive outputs and invalid-file absence",
        ),
        v(fn() -> V {
          promise(() => {
            let dir : V = wait(() => invoke(directory.val, []))
            let cli : V = @host.checked(() => {
              prop(
                make(global_value("URL"), [
                  v("../bin/moonmold-reference-glb-import.mjs"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                "pathname",
              )
            })
            let run : V = v(fn(args : V) -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_4"), "spawnSync"),
                [
                  prop(global_value("process"), "execPath"),
                  sequence(
                    spread([
                      sequence([cli]),
                      v(call(global_value("Array"), "from", [args])),
                    ]).cast(),
                  ),
                  obj([("encoding", v("utf8"))]),
                ],
              )
            })
            let output : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_7"), "default"),
                "join",
                [dir, v("scene.layout.json")],
              )
            })
            let args : V = sequence([
              v("--input"),
              prop(fixture.val, "pathname"),
              v("--output"),
              output,
            ])
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(invoke(run, [args]), "status"), v(0)],
              )
            })
            |> ignore
            let saved : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_3"), "readFile"), [
                output,
                v("utf8"),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(
                      call(global_value("JSON"), "parse", [saved]),
                      "instances",
                    ),
                    "length",
                  ),
                  v(2),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(invoke(run, [args]), "status"), v(1)],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_3"), "readFile"), [
                  output,
                  v("utf8"),
                ])
              }),
              saved,
            ])
            |> ignore
            let single : V = @host.checked(() => {
              invoke(run, [
                sequence([
                  v("--input"),
                  prop(fixture.val, "pathname"),
                  v("--nodes"),
                  v("2"),
                  v("--format"),
                  v("json"),
                ]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(single, "status"), v(0), prop(single, "stderr")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    call(global_value("JSON"), "parse", [prop(single, "stdout")]),
                    "instance_count",
                  ),
                  v(1),
                ],
              )
            })
            |> ignore
            for
              nodes in entries(
                sequence([v("-1"), v("1,"), v("1.5"), v("0"), v("1,1")]),
              ) {
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      invoke(run, [
                        sequence([
                          v("--input"),
                          prop(fixture.val, "pathname"),
                          v("--nodes"),
                          nodes,
                        ]),
                      ]),
                      "status",
                    ),
                    v(1),
                  ],
                )
              })
              |> ignore
            }
            let bad : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_7"), "default"),
                "join",
                [dir, v("bad.glb")],
              )
            })
            let missing : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_7"), "default"),
                "join",
                [dir, v("not-created.json")],
              )
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_3"), "writeFile"), [
                bad,
                v("not GLB"),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    invoke(run, [
                      sequence([v("--input"), bad, v("--output"), missing]),
                    ]),
                    "status",
                  ),
                  v(1),
                ],
              )
            })
            |> ignore
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "rejects",
                [
                  invoke(prop(prop(api_bindings, "dependency_3"), "access"), [
                    missing,
                  ]),
                ],
              )
            })
            |> ignore
            let mesh_cli : V = @host.checked(() => {
              prop(
                make(global_value("URL"), [
                  v("../bin/moonmold-reference-mesh.mjs"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                "pathname",
              )
            })
            let mesh : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_4"), "spawnSync"), [
                prop(global_value("process"), "execPath"),
                sequence([
                  mesh_cli,
                  v("--input"),
                  prop(fixture.val, "pathname"),
                  v("--units"),
                  v("m"),
                  v("--nodes"),
                  v("1"),
                  v("--format"),
                  v("source"),
                ]),
                obj([("encoding", v("utf8"))]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(mesh, "status"), v(0), prop(mesh, "stderr")],
              )
            })
            |> ignore
            let src : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_7"), "default"),
                "join",
                [dir, v("mesh.source.json")],
              )
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_3"), "writeFile"), [
                src,
                prop(mesh, "stdout"),
              ])
            })
            |> ignore
            let reopened : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_4"), "spawnSync"), [
                prop(global_value("process"), "execPath"),
                sequence([mesh_cli, v("--source"), src]),
                obj([("encoding", v("utf8"))]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(reopened, "status"), v(0), prop(reopened, "stderr")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    call(global_value("JSON"), "parse", [
                      prop(reopened, "stdout"),
                    ]),
                    "triangle_count",
                  ),
                  v(4),
                ],
              )
            })
            |> ignore
            let layout : V = @host.checked(() => {
              call(global_value("JSON"), "parse", [saved])
            })
            @host.checked(() => {
              put(
                prop(lookup(prop(layout, "instances"), v(1)), "transform"),
                "translation_mm",
                sequence([v(500), v(0), v(0)]),
              )
            })
            |> ignore
            let edited : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_7"), "default"),
                "join",
                [dir, v("edited.layout.json")],
              )
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_3"), "writeFile"), [
                edited,
                call(global_value("JSON"), "stringify", [layout]),
              ])
            })
            |> ignore
            let exporter : V = @host.checked(() => {
              prop(
                make(global_value("URL"), [
                  v("../bin/moonmold-reference-layout.mjs"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                "pathname",
              )
            })
            for format in entries(sequence([v("obj"), v("stl"), v("glb")])) {
              let output : V = @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_7"), "default"),
                  "join",
                  [dir, v("edited." + string(format))],
                )
              })
              let r : V = @host.checked(() => {
                invoke(prop(prop(api_bindings, "dependency_4"), "spawnSync"), [
                  prop(global_value("process"), "execPath"),
                  sequence([
                    exporter,
                    v("--input"),
                    edited,
                    v("--format"),
                    format,
                    v("--output"),
                    output,
                  ]),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(r, "status"),
                    v(0),
                    call(prop(r, "stderr"), "toString", []),
                  ],
                )
              })
              |> ignore
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                v(
                  scalar(
                    wait(() => {
                      invoke(
                        prop(prop(api_bindings, "dependency_3"), "readFile"),
                        [output],
                      )
                    }),
                    "length",
                  ) >
                  0.0,
                ),
              ])
              |> ignore
            }
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "real HTTP imports scene and transformed sources; failed requests remain errors and page is served",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let server : V = {
              let arguments : FixedArray[V] = [
                obj([("workspaceRoot", wait(() => invoke(directory.val, [])))]),
              ]
              @host.checked(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_14"),
                    "createOperatorServer",
                  ),
                  arguments,
                )
              })
            }
            wait(() => {
              make(global_value("Promise"), [
                v(fn(resolve : V, reject : V) -> V {
                  call(server, "once", [v("error"), reject]) |> ignore
                  call(server, "listen", [v(0), v("127.0.0.1"), resolve])
                  |> ignore
                  undef()
                }),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(t, "after", [
                v(fn() -> V {
                  return make(global_value("Promise"), [
                    v(fn(resolve : V) -> V {
                      return call(server, "close", [resolve])
                    }),
                  ])
                }),
              ])
            })
            |> ignore
            let base : V = @host.checked(() => {
              v(
                "http://127.0.0.1:" +
                string(prop(call(server, "address", []), "port")),
              )
            })
            let post : V = v(fn(route : V, body : V) -> V {
              return invoke(global_value("fetch"), [
                combine(base, route),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  (
                    "body",
                    if truthy(v(same(v(type_name(body)), v("string")))) {
                      body
                    } else {
                      call(global_value("JSON"), "stringify", [body])
                    },
                  ),
                ]),
              ])
            })
            let response : V = wait(() => {
              invoke(post, [
                v("/api/reference-layout/import-glb"),
                invoke(input.val, []),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(response, "status"), v(200)],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                wait(() => call(response, "json", [])),
                invoke(
                  prop(
                    prop(api_bindings, "dependency_10"),
                    "importReferenceGlbLayout",
                  ),
                  [invoke(input.val, [])],
                ),
              ],
            )
            |> ignore
            let transformed : V = wait(() => {
              invoke(post, [
                v("/api/reference-mesh/transform"),
                merge([
                  obj([]),
                  invoke(source.val, []),
                  obj([
                    ("node_ids", sequence([v(2)])),
                    (
                      "transform",
                      obj([("translation_mm", sequence([v(5), v(0), v(0)]))]),
                    ),
                  ]),
                ]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(transformed, "status"), v(200)],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                lookup(
                  prop(wait(() => call(transformed, "json", [])), "glb_nodes"),
                  v(0),
                ),
                "node_index",
              ),
              v(2),
            ])
            |> ignore
            for
              body in entries(
                sequence([
                  v("{broken"),
                  merge([
                    obj([]),
                    invoke(input.val, []),
                    obj([("node_ids", sequence([v(0)]))]),
                  ]),
                  call(v(" "), "repeat", [v(600001)]),
                ]),
              ) {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    wait(() => {
                      invoke(post, [v("/api/reference-layout/import-glb"), body])
                    }),
                    "status",
                  ),
                  v(400),
                ],
              )
              |> ignore
            }
            let html : V = {
              let pending_item = call(
                wait(() => {
                  invoke(global_value("fetch"), [
                    combine(base, v("/reference-layout")),
                  ])
                }),
                "text",
                [],
              )
              wait(() => pending_item)
            }
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  html,
                  make(global_value("RegExp"), [
                    v("Import GLB mesh nodes"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            let syntax : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_4"), "spawnSync"), [
                prop(global_value("process"), "execPath"),
                sequence([v("--input-type=module"), v("--check")]),
                obj([
                  (
                    "input",
                    lookup(
                      call(html, "match", [
                        make(global_value("RegExp"), [
                          v("<script type=\"module\">([\\s\\S]*?)<\\/script>"),
                          v(""),
                        ]),
                      ]),
                      v(1),
                    ),
                  ),
                  ("encoding", v("utf8")),
                ]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(syntax, "status"), v(0), prop(syntax, "stderr")],
              )
            })
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "production UI appends named nodes, handles repeats/failure atomically, edits and reopens saved original bytes",
        ),
        v(fn() -> V {
          promise(() => {
            let html : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_3"), "readFile"), [
                make(global_value("URL"), [
                  v("../ui/reference-layout/index.html"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                v("utf8"),
              ])
            })
            let elements : V = @host.checked(() => make(global_value("Map"), []))
            let blobs : V = @host.checked(() => make(global_value("Map"), []))
            let calls : V = sequence([])
            let revoked : V = sequence([])
            let mut serial : V = v(0)
            let mut fail : V = v(false)
            let mut hold : V = absent
            fn el(id : V) -> V {
              if truthy(v(!truthy(call(elements, "has", [id])))) {
                call(elements, "set", [
                  id,
                  obj([
                    ("value", v("0")),
                    ("checked", v(false)),
                    ("disabled", v(false)),
                    ("textContent", v("")),
                    ("children", sequence([])),
                    ("handlers", obj([])),
                    (
                      "addEventListener",
                      @host.wrap_method(fn(receiver : V, args_list : V) -> V {
                        let type_value : V = @host.prop(args_list, "0")
                        let fn_value : V = @host.prop(args_list, "1")
                        put(
                          prop(receiver, "handlers"),
                          string(type_value),
                          fn_value,
                        )
                        |> ignore
                        undef()
                      }),
                    ),
                    (
                      "replaceChildren",
                      @host.wrap_method(fn(receiver : V, _args_list : V) -> V {
                        put(receiver, "children", sequence([])) |> ignore
                        undef()
                      }),
                    ),
                    (
                      "append",
                      @host.wrap_method(fn(receiver : V, args_list : V) -> V {
                        let child : V = @host.prop(args_list, "0")
                        call(prop(receiver, "children"), "push", [child])
                        |> ignore
                        undef()
                      }),
                    ),
                  ]),
                ])
                |> ignore
              }
              return call(elements, "get", [id])
            }
            @host.checked(() => {
              put(
                el(v("preview")),
                "getContext",
                v(fn() -> V {
                  return obj([
                    ("clearRect", v(fn() -> V { undef() })),
                    ("beginPath", v(fn() -> V { undef() })),
                    ("moveTo", v(fn() -> V { undef() })),
                    ("lineTo", v(fn() -> V { undef() })),
                    ("stroke", v(fn() -> V { undef() })),
                    ("fillText", v(fn() -> V { undef() })),
                  ])
                }),
              )
            })
            |> ignore
            @host.checked(() => put(el(v("preview")), "width", v(1000)))
            |> ignore
            @host.checked(() => put(el(v("preview")), "height", v(400)))
            |> ignore
            @host.checked(() => {
              put(
                el(v("glb-file")),
                "files",
                sequence([
                  obj([
                    ("name", v("scene.glb")),
                    ("size", prop(bytes.val, "length")),
                    (
                      "arrayBuffer",
                      v(fn() -> V { promise(() => { return bytes.val }) }),
                    ),
                  ]),
                ]),
              )
            })
            |> ignore
            ({
              let arguments : FixedArray[V] = [
                lookup(
                  call(html, "match", [
                    make(global_value("RegExp"), [
                      v("<script type=\"module\">([\\s\\S]*?)<\\/script>"),
                      v(""),
                    ]),
                  ]),
                  v(1),
                ),
                obj([
                  (
                    "document",
                    obj([
                      ("getElementById", v(el)),
                      ("createElement", v(fn() -> V { return obj([]) })),
                    ]),
                  ),
                  ("Blob", global_value("Blob")),
                  ("Uint8Array", global_value("Uint8Array")),
                  (
                    "btoa",
                    v(fn(binary : V) -> V {
                      return call(
                        call(global_value("Buffer"), "from", [
                          binary,
                          v("binary"),
                        ]),
                        "toString",
                        [v("base64")],
                      )
                    }),
                  ),
                  (
                    "URL",
                    obj([
                      (
                        "createObjectURL",
                        v(fn(blob : V) -> V {
                          let url : V = v(
                            "blob:" +
                            string(
                              {
                                serial = combine(serial, v(1))
                                serial
                              },
                            ),
                          )
                          call(blobs, "set", [url, blob]) |> ignore
                          return url
                        }),
                      ),
                      (
                        "revokeObjectURL",
                        v(fn(url : V) -> V {
                          call(revoked, "push", [url]) |> ignore
                          undef()
                        }),
                      ),
                    ]),
                  ),
                  (
                    "fetch",
                    v(fn(url : V, options : V) -> V {
                      promise(() => {
                        let body : V = @host.checked(() => {
                          call(global_value("JSON"), "parse", [
                            prop(options, "body"),
                          ])
                        })
                        @host.checked(() => {
                          call(calls, "push", [
                            obj([("url", url), ("body", body)]),
                          ])
                        })
                        |> ignore
                        if truthy(hold) {
                          wait(() => {
                            make(global_value("Promise"), [
                              v(fn(resolve : V) -> V {
                                return {
                                  hold = resolve
                                  hold
                                }
                              }),
                            ])
                          })
                          |> ignore
                        }
                        if truthy(fail) {
                          return obj([
                            ("ok", v(false)),
                            (
                              "json",
                              v(fn() -> V {
                                promise(() => {
                                  return obj([
                                    ("message", v("Scene unavailable")),
                                  ])
                                })
                              }),
                            ),
                          ])
                        }
                        return @host.checked(() => {
                          obj([
                            ("ok", v(true)),
                            (
                              "json",
                              v(fn() -> V {
                                promise(() => {
                                  return @host.checked(() => {
                                    if truthy(
                                        call(url, "endsWith", [v("/import-glb")]),
                                      ) {
                                      invoke(
                                        prop(
                                          prop(api_bindings, "dependency_10"),
                                          "importReferenceGlbLayout",
                                        ),
                                        [body],
                                      )
                                    } else {
                                      invoke(
                                        prop(
                                          prop(api_bindings, "dependency_11"),
                                          "composeReferenceLayout",
                                        ),
                                        [body],
                                      )
                                    }
                                  })
                                })
                              }),
                            ),
                          ])
                        })
                      })
                    }),
                  ),
                ]),
              ]
              @host.checked(() => {
                invoke(
                  prop(prop(api_bindings, "dependency_5"), "runInNewContext"),
                  arguments,
                )
              })
            })
            |> ignore
            let event : V = obj([("preventDefault", v(fn() -> V { undef() }))])
            let saved : V = v(fn() -> V {
              promise(() => {
                return call(global_value("JSON"), "parse", [
                  wait(() => {
                    call(
                      call(blobs, "get", [
                        prop(
                          call(prop(el(v("downloads")), "children"), "find", [
                            v(fn(a : V) -> V {
                              return call(prop(a, "download"), "endsWith", [
                                v(".layout.json"),
                              ])
                            }),
                          ]),
                          "href",
                        ),
                      ]),
                      "text",
                      [],
                    )
                  }),
                ])
              })
            })
            wait(() => {
              call(prop(el(v("glb-import-form")), "handlers"), "submit", [event])
            })
            |> ignore
            let mut layout : V = wait(() => invoke(saved, []))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(layout, "instances"), "length"), v(2)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(lookup(prop(layout, "instances"), v(1)), "source"),
                    "data_base64",
                  ),
                  call(bytes.val, "toString", [v("base64")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => put(el(v("tx")), "value", v("500"))) |> ignore
            wait(() => {
              call(prop(el(v("edit-form")), "handlers"), "submit", [event])
            })
            |> ignore
            ({
              layout = wait(() => invoke(saved, []))
              layout
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  lookup(
                    prop(
                      prop(lookup(prop(layout, "instances"), v(1)), "transform"),
                      "translation_mm",
                    ),
                    v(0),
                  ),
                  v(500),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  lookup(
                    prop(
                      prop(lookup(prop(layout, "instances"), v(0)), "transform"),
                      "translation_mm",
                    ),
                    v(0),
                  ),
                  v(0),
                ],
              )
            })
            |> ignore
            wait(() => {
              call(prop(el(v("glb-import-form")), "handlers"), "submit", [event])
            })
            |> ignore
            ({
              layout = wait(() => invoke(saved, []))
              layout
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(layout, "instances"), "length"), v(4)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    make(global_value("Set"), [
                      call(prop(layout, "instances"), "map", [
                        v(fn(i : V) -> V { return prop(i, "id") }),
                      ]),
                    ]),
                    "size",
                  ),
                  v(4),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                v(scalar(revoked, "length") > 0.0),
              ])
            })
            |> ignore
            let before : V = @host.checked(() => {
              call(prop(el(v("downloads")), "children"), "map", [
                v(fn(a : V) -> V { return prop(a, "href") }),
              ])
            })
            @host.checked(() => {
              fail = v(true)
              fail
            })
            |> ignore
            wait(() => {
              call(prop(el(v("glb-import-form")), "handlers"), "submit", [event])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(prop(el(v("downloads")), "children"), "map", [
                    v(fn(a : V) -> V { return prop(a, "href") }),
                  ]),
                  before,
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(el(v("status")), "textContent"),
                  make(global_value("RegExp"), [
                    v("Scene unavailable.*unchanged"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              fail = v(false)
              fail
            })
            |> ignore
            @host.checked(() => {
              hold = v(true)
              hold
            })
            |> ignore
            let pending : V = @host.checked(() => {
              call(prop(el(v("glb-import-form")), "handlers"), "submit", [event])
            })
            while truthy(v(!same(v(type_name(hold)), v("function")))) {
              wait(() => {
                make(global_value("Promise"), [
                  v(fn(r : V) -> V {
                    return invoke(global_value("setImmediate"), [r])
                  }),
                ])
              })
              |> ignore
            }
            let count : V = prop(calls, "length")
            wait(() => {
              call(prop(el(v("glb-import-form")), "handlers"), "submit", [event])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(calls, "length"), count],
              )
            })
            |> ignore
            let release : V = hold
            @host.checked(() => {
              hold = absent
              hold
            })
            |> ignore
            @host.checked(() => invoke(release, [])) |> ignore
            wait(() => pending) |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(prop(wait(() => invoke(saved, [])), "instances"), "length"),
              v(6),
            ])
            |> ignore
            @host.checked(() => {
              put(
                el(v("layout-file")),
                "files",
                sequence([
                  obj([
                    (
                      "size",
                      prop(
                        call(global_value("JSON"), "stringify", [layout]),
                        "length",
                      ),
                    ),
                    (
                      "text",
                      v(fn() -> V {
                        promise(() => {
                          return @host.checked(() => {
                            call(global_value("JSON"), "stringify", [layout])
                          })
                        })
                      }),
                    ),
                  ]),
                ]),
              )
            })
            |> ignore
            wait(() => {
              call(prop(el(v("load-form")), "handlers"), "submit", [event])
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => invoke(saved, [])), layout],
            )
            |> ignore
            let download_before : V = @host.checked(() => {
              call(prop(el(v("downloads")), "children"), "map", [
                v(fn(a : V) -> V { return prop(a, "href") }),
              ])
            })
            @host.checked(() => {
              put(
                el(v("glb-file")),
                "files",
                sequence([
                  obj([("name", v("too-large.glb")), ("size", v(400001))]),
                ]),
              )
            })
            |> ignore
            wait(() => {
              call(prop(el(v("glb-import-form")), "handlers"), "submit", [event])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(prop(el(v("downloads")), "children"), "map", [
                    v(fn(a : V) -> V { return prop(a, "href") }),
                  ]),
                  download_before,
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(el(v("status")), "textContent"),
                  make(global_value("RegExp"), [v("400000"), v("")]),
                ],
              )
            })
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "default"), arguments)
      })
    })
    |> ignore
    obj([])
  })
}
