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
  coalesce,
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
let example : Ref[V] = Ref(undef())

///|
let copy : Ref[V] = Ref(undef())

///|
let test_root : Ref[V] = Ref(undef())

///|
let workdir : Ref[V] = Ref(undef())

///|
fn decode(bytes : V) -> V {
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    call(bytes, "readUInt32LE", [v(0)]),
    v(1179937895.0),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    call(bytes, "readUInt32LE", [v(4)]),
    v(2),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    call(bytes, "readUInt32LE", [v(8)]),
    prop(bytes, "length"),
  ])
  |> ignore
  let json_length : V = call(bytes, "readUInt32LE", [v(12)])
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    v(number(json_length).mod(4.0)),
    v(0),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    call(bytes, "readUInt32LE", [v(16)]),
    v(1313821514.0),
  ])
  |> ignore
  let gltf : V = call(global_value("JSON"), "parse", [
    call(
      call(bytes, "subarray", [v(20), combine(v(20), json_length)]),
      "toString",
      [v("utf8")],
    ),
  ])
  let offset : V = combine(v(20), json_length)
  let binary_length : V = call(bytes, "readUInt32LE", [offset])
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    call(bytes, "readUInt32LE", [combine(offset, v(4))]),
    v(5130562),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    v(number(binary_length).mod(4.0)),
    v(0),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    combine(combine(offset, v(8)), binary_length),
    prop(bytes, "length"),
  ])
  |> ignore
  let binary : V = call(bytes, "subarray", [combine(offset, v(8))])
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    prop(prop(gltf, "asset"), "version"),
    v("2.0"),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    prop(prop(gltf, "buffers"), "length"),
    v(1),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    prop(lookup(prop(gltf, "buffers"), v(0)), "byteLength"),
    binary_length,
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    prop(lookup(prop(gltf, "buffers"), v(0)), "uri"),
    undef(),
  ])
  |> ignore
  fn values(id : V) -> V {
    let a : V = lookup(prop(gltf, "accessors"), id)
    let view : V = lookup(prop(gltf, "bufferViews"), prop(a, "bufferView"))
    call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
      prop(view, "buffer"),
      v(0),
    ])
    |> ignore
    call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
      v(number(prop(view, "byteOffset")).mod(4.0)),
      v(0),
    ])
    |> ignore
    call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
      v(
        number(combine(prop(view, "byteOffset"), prop(view, "byteLength"))) <=
        scalar(binary, "length"),
      ),
    ])
    |> ignore
    let width : V = if truthy(v(same(prop(a, "type"), v("VEC3")))) {
      v(3)
    } else {
      v(1)
    }
    let size : V = if truthy(v(same(prop(a, "componentType"), v(5126)))) {
      v(4)
    } else {
      v(2)
    }
    call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
      v(scalar(a, "count") * number(width) * number(size)),
      prop(view, "byteLength"),
    ])
    |> ignore
    let vals : V = call(global_value("Array"), "from", [
      obj([("length", prop(a, "count"))]),
      v(fn(__value : V, i : V) -> V {
        return call(global_value("Array"), "from", [
          obj([("length", width)]),
          v(fn(__value : V, c : V) -> V {
            let p : V = combine(
              prop(view, "byteOffset"),
              v(number(combine(v(number(i) * number(width)), c)) * number(size)),
            )
            return if truthy(v(same(prop(a, "componentType"), v(5126)))) {
              call(binary, "readFloatLE", [p])
            } else {
              call(binary, "readUInt16LE", [p])
            }
          }),
        ])
      }),
    ])
    if truthy(v(same(prop(a, "type"), v("VEC3")))) {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        prop(a, "min"),
        call(sequence([v(0), v(1), v(2)]), "map", [
          v(fn(axis : V) -> V {
            return fallback(
              call(
                global_value("Math"),
                "min",
                spread([
                  v(
                    call(global_value("Array"), "from", [
                      call(vals, "map", [
                        v(fn(p : V) -> V { return lookup(p, axis) }),
                      ]),
                    ]),
                  ),
                ]).cast(),
              ),
              () => v(0),
            )
          }),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        prop(a, "max"),
        call(sequence([v(0), v(1), v(2)]), "map", [
          v(fn(axis : V) -> V {
            return fallback(
              call(
                global_value("Math"),
                "max",
                spread([
                  v(
                    call(global_value("Array"), "from", [
                      call(vals, "map", [
                        v(fn(p : V) -> V { return lookup(p, axis) }),
                      ]),
                    ]),
                  ),
                ]).cast(),
              ),
              () => v(0),
            )
          }),
        ]),
      ])
      |> ignore
    }
    return vals
  }
  return obj([
    ("gltf", gltf),
    (
      "parts",
      call(prop(gltf, "nodes"), "map", [
        v(fn(node : V) -> V {
          let primitive : V = lookup(
            prop(lookup(prop(gltf, "meshes"), prop(node, "mesh")), "primitives"),
            v(0),
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(primitive, "mode"),
            v(4),
          ])
          |> ignore
          let positions : V = values(
            prop(prop(primitive, "attributes"), "POSITION"),
          )
          let indices : V = call(values(prop(primitive, "indices")), "flat", [])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(indices, "every", [
              v(fn(i : V) -> V {
                return v(number(i) < scalar(positions, "length"))
              }),
            ]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            v(scalar(indices, "length").mod(3.0)),
            v(0),
          ])
          |> ignore
          return obj([
            ("node", node),
            ("positions", positions),
            ("indices", indices),
          ])
        }),
      ]),
    ),
  ])
}

///|
fn assert_geometry(input : V) -> V {
  let composition : V = invoke(
    prop(prop(api_bindings, "dependency_8"), "composeReferenceLayout"),
    [input],
  )
  let group_3264 : V = decode(
    invoke(
      prop(prop(api_bindings, "dependency_7"), "exportReferenceLayoutGlb"),
      [input],
    ),
  )
  let gltf : V = prop(group_3264, "gltf")
  let parts : V = prop(group_3264, "parts")
  call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
    prop(lookup(prop(gltf, "scenes"), v(0)), "nodes"),
    call(prop(composition, "parts"), "map", [
      v(fn(__value : V, i : V) -> V { return i }),
    ]),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    prop(gltf, "scene"),
    v(0),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    prop(parts, "length"),
    prop(prop(composition, "parts"), "length"),
  ])
  |> ignore
  let mut error_value : V = v(0)
  call(parts, "forEach", [
    v(fn(part : V, index : V) -> V {
      let source : V = lookup(prop(composition, "parts"), index)
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(prop(part, "node"), "name"),
        prop(source, "id"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(
          prop(prop(prop(part, "node"), "extras"), "moonmold"),
          "source_sha256",
        ),
        prop(source, "source_sha256"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(
          prop(prop(prop(part, "node"), "extras"), "moonmold"),
          "source_units",
        ),
        prop(source, "source_units"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        prop(
          prop(prop(prop(part, "node"), "extras"), "moonmold"),
          "applied_transform",
        ),
        prop(source, "transform"),
      ])
      |> ignore
      let vertices : V = call(prop(composition, "vertices"), "slice", [
        prop(prop(source, "vertex_range"), "start"),
        combine(
          prop(prop(source, "vertex_range"), "start"),
          prop(prop(source, "vertex_range"), "count"),
        ),
      ])
      let mapped : V = call(vertices, "map", [
        v(fn(arg_0 : V) -> V {
          let group_4037 : V = arg_0
          let x : V = opt(group_4037, "0")
          let y : V = opt(group_4037, "1")
          let z : V = opt(group_4037, "2")
          return sequence([
            v(number(x) / 1000.0),
            v(number(z) / 1000.0),
            v(-number(y) / 1000.0),
          ])
        }),
      ])
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        prop(part, "positions"),
        call(mapped, "map", [
          v(fn(p : V) -> V {
            return call(p, "map", [prop(global_value("Math"), "fround")])
          }),
        ]),
      ])
      |> ignore
      let observed : V = call(
        global_value("Math"),
        "max",
        spread([
          v(
            call(global_value("Array"), "from", [
              call(mapped, "map", [
                v(fn(p : V, i : V) -> V {
                  return v(
                    number(
                      call(
                        global_value("Math"),
                        "hypot",
                        spread([
                          v(
                            call(global_value("Array"), "from", [
                              call(p, "map", [
                                v(fn(n : V, a : V) -> V {
                                  return v(
                                    number(n) -
                                    number(
                                      lookup(
                                        lookup(prop(part, "positions"), i),
                                        a,
                                      ),
                                    ),
                                  )
                                }),
                              ]),
                            ]),
                          ),
                        ]).cast(),
                      ),
                    ) *
                    1000.0,
                  )
                }),
              ]),
            ]),
          ),
        ]).cast(),
      )
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(
          prop(prop(prop(part, "node"), "extras"), "moonmold"),
          "maximum_vertex_rounding_error_mm",
        ),
        observed,
      ])
      |> ignore
      ({
        error_value = call(global_value("Math"), "max", [error_value, observed])
        error_value
      })
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        prop(part, "indices"),
        call(
          call(prop(composition, "triangles"), "slice", [
            prop(prop(source, "triangle_range"), "start"),
            combine(
              prop(prop(source, "triangle_range"), "start"),
              prop(prop(source, "triangle_range"), "count"),
            ),
          ]),
          "flatMap",
          [
            v(fn(face : V) -> V {
              return call(face, "map", [
                v(fn(i : V) -> V {
                  return v(
                    number(i) -
                    number(prop(prop(source, "vertex_range"), "start")),
                  )
                }),
              ])
            }),
          ],
        ),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    prop(
      prop(prop(prop(gltf, "asset"), "extras"), "moonmold"),
      "maximum_vertex_rounding_error_mm",
    ),
    error_value,
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    prop(prop(prop(prop(gltf, "asset"), "extras"), "moonmold"), "layout_sha256"),
    prop(composition, "layout_sha256"),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    prop(
      prop(prop(prop(gltf, "asset"), "extras"), "moonmold"),
      "geometry_sha256",
    ),
    prop(composition, "geometry_sha256"),
  ])
  |> ignore
  return obj([("gltf", gltf), ("parts", parts)])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    fixture.val = v(fn(name : V) -> V {
      return make(global_value("URL"), [
        v("../fixtures/" + string(name)),
        prop(prop(api_bindings, "meta"), "url"),
      ])
    })
    example.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          invoke(fixture.val, [v("reference-layout.json")]),
          v("utf8"),
        ])
      }),
    ])
    copy.val = v(fn(value : V) -> V {
      return invoke(global_value("structuredClone"), [value])
    })
    test_root.val = @host.checked(() => {
      coalesce(
        prop(prop(global_value("process"), "env"), "MOONMOLD_GLB_TEST_ROOT"),
        () => {
          call(prop(prop(api_bindings, "dependency_6"), "default"), "join", [
            invoke(prop(prop(api_bindings, "dependency_5"), "tmpdir"), []),
            v("moonmold-glb-tests"),
          ])
        },
      )
    })
    wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "mkdir"), [
        test_root.val,
        obj([("recursive", v(true))]),
      ])
    })
    |> ignore
    workdir.val = v(fn() -> V {
      return invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
        call(prop(prop(api_bindings, "dependency_6"), "default"), "join", [
          test_root.val,
          v("case-"),
        ]),
      ])
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "GLB keeps separate named placed meshes with correct metre/Y-up coordinates and winding",
        ),
        v(fn() -> V {
          let original : V = invoke(copy.val, [example.val])
          let group_5136 : V = assert_geometry(example.val)
          let gltf : V = prop(group_5136, "gltf")
          let parts : V = prop(group_5136, "parts")
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [example.val, original],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(prop(prop(gltf, "asset"), "extras"), "moonmold"),
              "physical_authority",
            ),
            v(false),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            call(
              prop(
                prop(prop(prop(gltf, "asset"), "extras"), "moonmold"),
                "losses",
              ),
              "join",
              [v(" ")],
            ),
            make(global_value("RegExp"), [
              v("float32.*original source bytes"),
              v(""),
            ]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(lookup(prop(gltf, "materials"), v(0)), "doubleSided"),
            v(true),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(lookup(parts, v(0)), "indices"), sequence([v(0), v(1), v(2)])],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            lookup(lookup(prop(lookup(parts, v(0)), "positions"), v(1)), v(0)),
            call(global_value("Math"), "fround", [v(0.002)]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            lookup(lookup(prop(lookup(parts, v(0)), "positions"), v(2)), v(2)),
            call(global_value("Math"), "fround", [v(-0.003)]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            v(
              !truthy(
                call(
                  call(global_value("JSON"), "stringify", [gltf]),
                  "includes",
                  [v("data_base64")],
                ),
              ),
            ),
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
          "mixed STL/PLY and all declared source units preserve byte identities and placement order",
        ),
        v(fn() -> V {
          promise(() => {
            let formats : V = sequence([
              obj([
                ("input_format", v("stl")),
                (
                  "data_base64",
                  call(
                    wait(() => {
                      invoke(
                        prop(prop(api_bindings, "dependency_2"), "readFile"),
                        [
                          invoke(fixture.val, [
                            v("reference-tetrahedron-binary.stl"),
                          ]),
                        ],
                      )
                    }),
                    "toString",
                    [v("base64")],
                  ),
                ),
              ]),
              obj([
                ("input_format", v("stl")),
                (
                  "text",
                  wait(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_2"), "readFile"),
                      [
                        invoke(fixture.val, [
                          v("reference-tetrahedron-ascii.stl"),
                        ]),
                        v("utf8"),
                      ],
                    )
                  }),
                ),
              ]),
              obj([
                ("input_format", v("ply")),
                (
                  "text",
                  wait(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_2"), "readFile"),
                      [
                        invoke(fixture.val, [v("reference-tetrahedron.ply")]),
                        v("utf8"),
                      ],
                    )
                  }),
                ),
              ]),
              obj([
                ("input_format", v("obj")),
                (
                  "text",
                  wait(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_2"), "readFile"),
                      [
                        invoke(fixture.val, [v("reference-tetrahedron.obj")]),
                        v("utf8"),
                      ],
                    )
                  }),
                ),
              ]),
            ])
            @host.checked(() => {
              assert_geometry(
                obj([
                  ("contract_id", prop(example.val, "contract_id")),
                  ("name", v("mixed")),
                  (
                    "instances",
                    call(formats, "map", [
                      v(fn(source : V, i : V) -> V {
                        return obj([
                          ("id", v("asset-" + string(i))),
                          (
                            "source",
                            merge([
                              obj([]),
                              source,
                              obj([
                                (
                                  "units",
                                  lookup(
                                    sequence([v("mm"), v("cm"), v("m"), v("in")]),
                                    i,
                                  ),
                                ),
                              ]),
                            ]),
                          ),
                          (
                            "transform",
                            obj([
                              ("scale", v(1.25)),
                              (
                                "rotation_deg",
                                sequence([v(20), v(-15.0), v(35)]),
                              ),
                              ("center_and_ground", v(true)),
                              (
                                "translation_mm",
                                sequence([v(12), v(-34.0), v(56)]),
                              ),
                            ]),
                          ),
                        ])
                      }),
                    ]),
                  ),
                ]),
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
          "selected named OBJ parts, unused vertices and overlapping instances are not silently welded",
        ),
        v(fn() -> V {
          promise(() => {
            let source : V = obj([
              ("input_format", v("obj")),
              ("units", v("cm")),
              (
                "text",
                wait(() => {
                  invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                    invoke(fixture.val, [v("reference-shelf-assembly.obj")]),
                    v("utf8"),
                  ])
                }),
              ),
              ("part_ids", sequence([v("object-2")])),
            ])
            let layout : V = @host.checked(() => {
              obj([
                ("contract_id", prop(example.val, "contract_id")),
                ("name", v("selected")),
                (
                  "instances",
                  sequence([
                    obj([("id", v("one")), ("source", source)]),
                    obj([
                      ("id", v("two")),
                      ("source", invoke(copy.val, [source])),
                    ]),
                  ]),
                ),
              ])
            })
            let group_6968 : V = @host.checked(() => assert_geometry(layout))
            let parts : V = prop(group_6968, "parts")
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(lookup(parts, v(0)), "positions"),
                  prop(lookup(parts, v(1)), "positions"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(
                    prop(
                      prop(
                        prop(prop(lookup(parts, v(0)), "node"), "extras"),
                        "moonmold",
                      ),
                      "selection",
                    ),
                    "part_ids",
                  ),
                  sequence([v("object-2")]),
                ],
              )
            })
            |> ignore
            let unused : V = @host.checked(() => invoke(copy.val, [example.val]))
            @host.checked(() => {
              put(
                unused,
                "instances",
                sequence([lookup(prop(unused, "instances"), v(0))]),
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                prop(lookup(prop(unused, "instances"), v(0)), "source"),
                "text",
                combine(
                  prop(
                    prop(lookup(prop(unused, "instances"), v(0)), "source"),
                    "text",
                  ),
                  v("v 100 200 300\n"),
                ),
              )
            })
            |> ignore
            let exported : V = @host.checked(() => assert_geometry(unused))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(lookup(prop(exported, "parts"), v(0)), "positions"),
                    "length",
                  ),
                  v(4),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(lookup(prop(exported, "parts"), v(0)), "indices"),
                    "length",
                  ),
                  v(3),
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
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "reopened layouts export deterministically; edits and source comments update the proper lineage",
        ),
        v(fn() -> V {
          let initial : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "exportReferenceLayoutGlb"),
            [example.val],
          )
          let saved : V = prop(
            prop(
              invoke(
                prop(
                  prop(api_bindings, "dependency_8"),
                  "composeReferenceLayout",
                ),
                [example.val],
              ),
              "exports",
            ),
            "layout",
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(
                prop(
                  prop(api_bindings, "dependency_7"),
                  "exportReferenceLayoutGlb",
                ),
                [call(global_value("JSON"), "parse", [saved])],
              ),
              initial,
            ],
          )
          |> ignore
          let changed : V = call(global_value("JSON"), "parse", [saved])
          put(
            prop(
              prop(lookup(prop(changed, "instances"), v(1)), "transform"),
              "translation_mm",
            ),
            string(v(0)),
            combine(
              lookup(
                prop(
                  prop(lookup(prop(changed, "instances"), v(1)), "transform"),
                  "translation_mm",
                ),
                v(0),
              ),
              v(100),
            ),
          )
          |> ignore
          let before : V = decode(initial)
          let after : V = assert_geometry(changed)
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(lookup(prop(before, "parts"), v(0)), "positions"),
              prop(lookup(prop(after, "parts"), v(0)), "positions"),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notDeepEqual",
            [
              prop(lookup(prop(before, "parts"), v(1)), "positions"),
              prop(lookup(prop(after, "parts"), v(1)), "positions"),
            ],
          )
          |> ignore
          put(
            prop(
              prop(lookup(prop(changed, "instances"), v(1)), "transform"),
              "translation_mm",
            ),
            string(v(0)),
            v(
              number(
                lookup(
                  prop(
                    prop(lookup(prop(changed, "instances"), v(1)), "transform"),
                    "translation_mm",
                  ),
                  v(0),
                ),
              ) -
              number(v(100)),
            ),
          )
          |> ignore
          put(
            prop(lookup(prop(changed, "instances"), v(0)), "source"),
            "text",
            combine(
              prop(
                prop(lookup(prop(changed, "instances"), v(0)), "source"),
                "text",
              ),
              v("# comment\n"),
            ),
          )
          |> ignore
          let commented : V = assert_geometry(changed)
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(
                prop(prop(prop(commented, "gltf"), "asset"), "extras"),
                "moonmold",
              ),
              "geometry_sha256",
            ),
            prop(
              prop(
                prop(prop(prop(before, "gltf"), "asset"), "extras"),
                "moonmold",
              ),
              "geometry_sha256",
            ),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [
              prop(
                prop(
                  prop(prop(prop(commented, "gltf"), "asset"), "extras"),
                  "moonmold",
                ),
                "layout_sha256",
              ),
              prop(
                prop(
                  prop(prop(prop(before, "gltf"), "asset"), "extras"),
                  "moonmold",
                ),
                "layout_sha256",
              ),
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
          "float32 loss is measured; triangles that collapse at a large translation reject usefully",
        ),
        v(fn() -> V {
          let layout : V = invoke(copy.val, [example.val])
          put(
            layout,
            "instances",
            sequence([lookup(prop(layout, "instances"), v(0))]),
          )
          |> ignore
          put(
            lookup(prop(layout, "instances"), v(0)),
            "transform",
            obj([
              (
                "translation_mm",
                sequence([v(123456.789), v(0.123456789), v(0)]),
              ),
            ]),
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            v(
              number(
                prop(
                  prop(
                    prop(
                      prop(prop(assert_geometry(layout), "gltf"), "asset"),
                      "extras",
                    ),
                    "moonmold",
                  ),
                  "maximum_vertex_rounding_error_mm",
                ),
              ) >
              0.0,
            ),
          ])
          |> ignore
          put(
            lookup(prop(layout, "instances"), v(0)),
            "transform",
            obj([
              ("translation_mm", sequence([v(999999000), v(999999000), v(0)])),
            ]),
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(
                  prop(api_bindings, "dependency_7"),
                  "exportReferenceLayoutGlb",
                ),
                [layout],
              )
            }),
            obj([("code", v("invalid-reference-glb"))]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(
                  prop(api_bindings, "dependency_7"),
                  "exportReferenceLayoutGlb",
                ),
                [layout],
              )
            }),
            make(global_value("RegExp"), [
              v("closer to its origin or export OBJ"),
              v(""),
            ]),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v("existing layout validation and instance limits apply before export"),
        v(fn() -> V {
          for
            bad in entries(
              sequence([
                absent,
                obj([]),
                merge([obj([]), example.val, obj([("instances", sequence([]))])]),
                merge([
                  obj([]),
                  example.val,
                  obj([("url", v("https://example.com"))]),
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
                      prop(api_bindings, "dependency_7"),
                      "exportReferenceLayoutGlb",
                    ),
                    [bad],
                  )
                }),
                obj([("code", v("invalid-reference-layout"))]),
              ],
            )
            |> ignore
          }
          let maximum : V = merge([
            obj([]),
            invoke(copy.val, [example.val]),
            obj([
              (
                "instances",
                call(global_value("Array"), "from", [
                  obj([("length", v(16))]),
                  v(fn(__value : V, i : V) -> V {
                    return merge([
                      obj([]),
                      invoke(copy.val, [
                        lookup(prop(example.val, "instances"), v(0)),
                      ]),
                      obj([("id", v("part-" + string(i)))]),
                    ])
                  }),
                ]),
              ),
            ]),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(assert_geometry(maximum), "parts"), "length"),
            v(16),
          ])
          |> ignore
          call(prop(maximum, "instances"), "push", [
            merge([
              obj([]),
              invoke(copy.val, [lookup(prop(example.val, "instances"), v(0))]),
              obj([("id", v("part-17"))]),
            ]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(
                  prop(api_bindings, "dependency_7"),
                  "exportReferenceLayoutGlb",
                ),
                [maximum],
              )
            }),
            make(global_value("RegExp"), [v("1 through 16"), v("")]),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v("the maximum supported vertex index is encoded without truncation"),
        v(fn() -> V {
          let text : V = combine(
            call(v("v 0 0 0\n"), "repeat", [v(39997)]),
            v("v 1 0 0\nv 0 1 0\nv 0 0 1\nf 39998 39999 40000\n"),
          )
          let layout : V = obj([
            ("contract_id", prop(example.val, "contract_id")),
            ("name", v("max-index")),
            (
              "instances",
              sequence([
                obj([
                  ("id", v("dense")),
                  (
                    "source",
                    obj([
                      ("input_format", v("obj")),
                      ("units", v("mm")),
                      ("text", text),
                    ]),
                  ),
                ]),
              ]),
            ),
          ])
          let group_10073 : V = assert_geometry(layout)
          let parts : V = prop(group_10073, "parts")
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(lookup(parts, v(0)), "positions"), "length"),
            v(40000),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(lookup(parts, v(0)), "indices"),
              sequence([v(39997), v(39998), v(39999)]),
            ],
          )
          |> ignore
          put(
            prop(lookup(prop(layout, "instances"), v(0)), "source"),
            "text",
            combine(
              prop(
                prop(lookup(prop(layout, "instances"), v(0)), "source"),
                "text",
              ),
              v("v 0 0 0\n"),
            ),
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(
                  prop(api_bindings, "dependency_7"),
                  "exportReferenceLayoutGlb",
                ),
                [layout],
              )
            }),
            make(global_value("RegExp"), [v("40000 vertices"), v("")]),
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
          "CLI writes binary file and binary stdout identically and retains existing outputs on failure",
        ),
        v(fn() -> V {
          promise(() => {
            let dir : V = wait(() => invoke(workdir.val, []))
            let output : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_6"), "default"),
                "join",
                [dir, v("layout.glb")],
              )
            })
            let cli : V = @host.checked(() => {
              prop(
                make(global_value("URL"), [
                  v("../bin/moonmold-reference-layout.mjs"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                "pathname",
              )
            })
            let args : V = @host.checked(() => {
              sequence([
                v("--input"),
                prop(
                  invoke(fixture.val, [v("reference-layout.json")]),
                  "pathname",
                ),
                v("--format"),
                v("glb"),
              ])
            })
            let run : V = v(fn(extra : V) -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_3"), "spawnSync"),
                [
                  prop(global_value("process"), "execPath"),
                  sequence(
                    spread([
                      sequence([cli]),
                      v(call(global_value("Array"), "from", [args])),
                      v(call(global_value("Array"), "from", [extra])),
                    ]).cast(),
                  ),
                ],
              )
            })
            let stdout : V = @host.checked(() => invoke(run, [sequence([])]))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(stdout, "status"),
                  v(0),
                  call(prop(stdout, "stderr"), "toString", []),
                ],
              )
            })
            |> ignore
            @host.checked(() => decode(prop(stdout, "stdout"))) |> ignore
            let file : V = @host.checked(() => {
              invoke(run, [sequence([v("--output"), output])])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(file, "status"),
                  v(0),
                  call(prop(file, "stderr"), "toString", []),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(file, "stdout"), "length"), v(0)],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                wait(() => {
                  invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                    output,
                  ])
                }),
                prop(stdout, "stdout"),
              ],
            )
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    invoke(run, [sequence([v("--output"), output])]),
                    "status",
                  ),
                  v(1),
                ],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                wait(() => {
                  invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                    output,
                  ])
                }),
                prop(stdout, "stdout"),
              ],
            )
            |> ignore
            let invalid : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_3"), "spawnSync"), [
                prop(global_value("process"), "execPath"),
                sequence(
                  spread([
                    sequence([cli]),
                    v(call(global_value("Array"), "from", [args])),
                    sequence([v("--section-axis")]),
                    sequence([v("x")]),
                    sequence([v("--section-position")]),
                    sequence([v("0")]),
                  ]).cast(),
                ),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(invalid, "status"), v(1)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  call(prop(invalid, "stderr"), "toString", []),
                  make(global_value("RegExp"), [v("Section format"), v("")]),
                ],
              )
            })
            |> ignore
            let wrong : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_6"), "default"),
                "join",
                [dir, v("invalid.json")],
              )
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                wrong,
                v("{broken"),
              ])
            })
            |> ignore
            let bad : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_3"), "spawnSync"), [
                prop(global_value("process"), "execPath"),
                sequence([
                  cli,
                  v("--input"),
                  wrong,
                  v("--format"),
                  v("glb"),
                  v("--output"),
                  call(
                    prop(prop(api_bindings, "dependency_6"), "default"),
                    "join",
                    [dir, v("not-created.glb")],
                  ),
                ]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(bad, "status"), v(1)],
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
          "real HTTP returns identical self-contained GLB with binary headers and preserves errors",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let server : V = {
              let arguments : FixedArray[V] = [
                obj([("workspaceRoot", wait(() => invoke(workdir.val, [])))]),
              ]
              @host.checked(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_9"),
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
            let send : V = v(fn(body : V) -> V {
              return invoke(global_value("fetch"), [
                v(string(base) + "/api/reference-layout/glb"),
                obj([("method", v("POST")), ("body", body)]),
              ])
            })
            let response : V = wait(() => {
              invoke(send, [
                call(global_value("JSON"), "stringify", [example.val]),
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
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  call(prop(response, "headers"), "get", [v("content-type")]),
                  v("model/gltf-binary"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  call(prop(response, "headers"), "get", [
                    v("content-disposition"),
                  ]),
                  make(global_value("RegExp"), [v("attachment.*\\.glb"), v("")]),
                ],
              )
            })
            |> ignore
            let bytes : V = call(global_value("Buffer"), "from", [
              wait(() => call(response, "arrayBuffer", [])),
            ])
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  invoke(global_value("Number"), [
                    call(prop(response, "headers"), "get", [v("content-length")]),
                  ]),
                  prop(bytes, "length"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  bytes,
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_7"),
                      "exportReferenceLayoutGlb",
                    ),
                    [example.val],
                  ),
                ],
              )
            })
            |> ignore
            @host.checked(() => decode(bytes)) |> ignore
            for
              bad in entries(
                sequence([
                  v("{broken"),
                  call(global_value("JSON"), "stringify", [
                    merge([
                      obj([]),
                      example.val,
                      obj([("instances", sequence([]))]),
                    ]),
                  ]),
                  call(v(" "), "repeat", [v(3000001)]),
                ]),
              ) {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(wait(() => invoke(send, [bad])), "status"), v(400)],
              )
              |> ignore
            }
            let html : V = {
              let pending_item = call(
                wait(() => {
                  invoke(global_value("fetch"), [
                    v(string(base) + "/reference-layout"),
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
                    v("Prepare GLB for 3D viewers"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  html,
                  make(global_value("RegExp"), [v("metres\\/Y-up"), v("")]),
                ],
              )
            })
            |> ignore
            let syntax : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_3"), "spawnSync"), [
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
          "production layout UI exports applied bytes, handles repeats/failures and revokes stale downloads",
        ),
        v(fn() -> V {
          promise(() => {
            let html : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                make(global_value("URL"), [
                  v("../ui/reference-layout/index.html"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                v("utf8"),
              ])
            })
            let elements : V = @host.checked(() => make(global_value("Map"), []))
            let blobs : V = @host.checked(() => make(global_value("Map"), []))
            let revoked : V = sequence([])
            let calls : V = sequence([])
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
                el(v("layout-file")),
                "files",
                sequence([
                  obj([
                    ("size", v(1000)),
                    (
                      "text",
                      v(fn() -> V {
                        promise(() => {
                          return @host.checked(() => {
                            call(global_value("JSON"), "stringify", [
                              example.val,
                            ])
                          })
                        })
                      }),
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
                        let input : V = @host.checked(() => {
                          call(global_value("JSON"), "parse", [
                            prop(options, "body"),
                          ])
                        })
                        @host.checked(() => {
                          call(calls, "push", [
                            obj([("url", url), ("input", input)]),
                          ])
                        })
                        |> ignore
                        if truthy(hold) {
                          wait(() => {
                            make(global_value("Promise"), [
                              v(fn(resolve : V) -> V {
                                ({
                                  hold = resolve
                                  hold
                                })
                                |> ignore
                                undef()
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
                                    ("message", v("Export unavailable")),
                                  ])
                                })
                              }),
                            ),
                          ])
                        }
                        if truthy(
                            @host.checked(() => {
                              call(url, "endsWith", [v("/glb")])
                            }),
                          ) {
                          return @host.checked(() => {
                            obj([
                              ("ok", v(true)),
                              (
                                "arrayBuffer",
                                v(fn() -> V {
                                  promise(() => {
                                    return @host.checked(() => {
                                      invoke(
                                        prop(
                                          prop(api_bindings, "dependency_7"),
                                          "exportReferenceLayoutGlb",
                                        ),
                                        [input],
                                      )
                                    })
                                  })
                                }),
                              ),
                            ])
                          })
                        }
                        return @host.checked(() => {
                          obj([
                            ("ok", v(true)),
                            (
                              "json",
                              v(fn() -> V {
                                promise(() => {
                                  return @host.checked(() => {
                                    invoke(
                                      prop(
                                        prop(api_bindings, "dependency_8"),
                                        "composeReferenceLayout",
                                      ),
                                      [input],
                                    )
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
                  prop(prop(api_bindings, "dependency_4"), "runInNewContext"),
                  arguments,
                )
              })
            })
            |> ignore
            let event : V = obj([("preventDefault", v(fn() -> V { undef() }))])
            wait(() => {
              call(prop(el(v("load-form")), "handlers"), "submit", [event])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("glb-export")), "disabled"), v(false)],
              )
            })
            |> ignore
            wait(() => call(prop(el(v("glb-export")), "handlers"), "click", []))
            |> ignore
            let first : V = lookup(
              prop(el(v("glb-download")), "children"),
              v(0),
            )
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(first, "download"),
                  v(string(prop(example.val, "name")) + ".glb"),
                ],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                call(global_value("Buffer"), "from", [
                  wait(() => {
                    call(
                      call(blobs, "get", [prop(first, "href")]),
                      "arrayBuffer",
                      [],
                    )
                  }),
                ]),
                invoke(
                  prop(
                    prop(api_bindings, "dependency_7"),
                    "exportReferenceLayoutGlb",
                  ),
                  [example.val],
                ),
              ],
            )
            |> ignore
            @host.checked(() => put(el(v("tx")), "value", v("500"))) |> ignore
            @host.checked(() => call(prop(el(v("tx")), "handlers"), "input", []))
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("glb-export")), "disabled"), v(true)],
              )
            })
            |> ignore
            let count : V = prop(calls, "length")
            wait(() => call(prop(el(v("glb-export")), "handlers"), "click", []))
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(calls, "length"), count],
              )
            })
            |> ignore
            wait(() => {
              call(prop(el(v("edit-form")), "handlers"), "submit", [event])
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(revoked, "includes", [prop(first, "href")]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(el(v("glb-download")), "children"), "length"), v(0)],
              )
            })
            |> ignore
            wait(() => call(prop(el(v("glb-export")), "handlers"), "click", []))
            |> ignore
            let second : V = prop(
              lookup(prop(el(v("glb-download")), "children"), v(0)),
              "href",
            )
            let moved : V = decode(
              call(global_value("Buffer"), "from", [
                wait(() => call(call(blobs, "get", [second]), "arrayBuffer", [])),
              ]),
            )
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  lookup(
                    lookup(
                      prop(lookup(prop(moved, "parts"), v(0)), "positions"),
                      v(0),
                    ),
                    v(0),
                  ),
                  v(0.5),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              fail = v(true)
              fail
            })
            |> ignore
            wait(() => call(prop(el(v("glb-export")), "handlers"), "click", []))
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    lookup(prop(el(v("glb-download")), "children"), v(0)),
                    "href",
                  ),
                  second,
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
                  make(global_value("RegExp"), [v("Export unavailable"), v("")]),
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
              call(prop(el(v("glb-export")), "handlers"), "click", [])
            })
            let pending_count : V = prop(calls, "length")
            wait(() => call(prop(el(v("glb-export")), "handlers"), "click", []))
            |> ignore
            wait(() => {
              call(prop(el(v("load-form")), "handlers"), "submit", [event])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(calls, "length"), pending_count],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("glb-export")), "disabled"), v(true)],
              )
            })
            |> ignore
            @host.checked(() => invoke(hold, [])) |> ignore
            @host.checked(() => {
              hold = absent
              hold
            })
            |> ignore
            wait(() => pending) |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(revoked, "includes", [second]),
              ])
            })
            |> ignore
            wait(() => {
              call(prop(el(v("load-form")), "handlers"), "submit", [event])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(el(v("glb-download")), "children"), "length"), v(0)],
              )
            })
            |> ignore
            for i = v(0); truthy(v(number(i) < 3.0)); i = v(number(i) + 1.0) {
              wait(() => call(prop(el(v("remove")), "handlers"), "click", []))
              |> ignore
            }
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("glb-export")), "disabled"), v(true)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(el(v("glb-download")), "children"), "length"), v(0)],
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
