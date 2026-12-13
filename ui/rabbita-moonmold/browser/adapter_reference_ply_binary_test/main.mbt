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
  combine,
  obj,
  merge,
  sequence,
  entries,
  spread,
  coalesce,
  default_value,
  wait,
  promise,
  scalar,
  wrap_async,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let fixtures : Ref[V] = Ref(undef())

///|
let le : Ref[V] = Ref(undef())

///|
let be : Ref[V] = Ref(undef())

///|
let ascii : Ref[V] = Ref(undef())

///|
let layout : Ref[V] = Ref(undef())

///|
let source : Ref[V] = Ref(undef())

///|
let sha : Ref[V] = Ref(undef())

///|
let geometry : Ref[V] = Ref(undef())

///|
let coords : Ref[V] = Ref(undef())

///|
let root : Ref[V] = Ref(undef())

///|
let workdir : Ref[V] = Ref(undef())

///|
let types : Ref[V] = Ref(undef())

///|
fn encode(arg_0 : V) -> V {
  let group_3566 : V = default_value(arg_0, () => obj([]))
  let type_value : V = default_value(prop(group_3566, "type"), () => v("float"))
  let index_type : V = default_value(prop(group_3566, "indexType"), () => {
    v("int")
  })
  let count_type : V = default_value(prop(group_3566, "countType"), () => {
    v("uchar")
  })
  let little : V = default_value(prop(group_3566, "little"), () => v(true))
  let newline : V = default_value(prop(group_3566, "newline"), () => v("\n"))
  let vertices : V = default_value(prop(group_3566, "vertices"), () => {
    sequence([
      sequence([v(0), v(0), v(0)]),
      sequence([v(2), v(0), v(0)]),
      sequence([v(0), v(3), v(0)]),
    ])
  })
  let faces : V = default_value(prop(group_3566, "faces"), () => {
    sequence([sequence([v(0), v(2), v(1)])])
  })
  let count : V = default_value(prop(group_3566, "count"), () => v(3))
  let normal : V = default_value(prop(group_3566, "normal"), () => v(1))
  let header : V = call(
    sequence([
      v("ply"),
      v(
        "format binary_" +
        string(if truthy(little) { v("little") } else { v("big") }) +
        "_endian 1.0",
      ),
      v("element vertex " + string(prop(vertices, "length"))),
      v("property " + string(type_value) + " z"),
      v("property uchar red"),
      v("property " + string(type_value) + " x"),
      v("property " + string(type_value) + " y"),
      v("property double nz"),
      v("element face " + string(prop(faces, "length"))),
      v("property short blue"),
      v(
        "property list " +
        string(count_type) +
        " " +
        string(index_type) +
        " vertex_index",
      ),
      v("property float ny"),
      v("end_header"),
      v(""),
    ]),
    "join",
    [newline],
  )
  let chunks : V = sequence([call(global_value("Buffer"), "from", [header])])
  let scalar_value : V = v(fn(t : V, v_value : V) -> V {
    let group_4178 : V = lookup(types.val, t)
    let n : V = opt(group_4178, "0")
    let method_value : V = opt(group_4178, "1")
    let bytes : V = make(global_value("Uint8Array"), [n])
    call(
      make(global_value("DataView"), [prop(bytes, "buffer")]),
      string(method_value),
      [v(0), v_value, little],
    )
    |> ignore
    call(chunks, "push", [call(global_value("Buffer"), "from", [bytes])])
    |> ignore
    undef()
  })
  for element_4325 in entries(vertices) {
    let group_4325 : V = element_4325
    let x : V = opt(group_4325, "0")
    let y : V = opt(group_4325, "1")
    let z : V = opt(group_4325, "2")
    invoke(scalar_value, [type_value, z]) |> ignore
    invoke(scalar_value, [v("uchar"), v(240)]) |> ignore
    invoke(scalar_value, [type_value, x]) |> ignore
    invoke(scalar_value, [type_value, y]) |> ignore
    invoke(scalar_value, [v("double"), normal]) |> ignore
  }
  for face in entries(faces) {
    invoke(scalar_value, [v("short"), v(1234)]) |> ignore
    invoke(scalar_value, [count_type, count]) |> ignore
    for v_value in entries(face) {
      invoke(scalar_value, [index_type, v_value]) |> ignore
    }
    invoke(scalar_value, [v("float"), v(1)]) |> ignore
  }
  return call(global_value("Buffer"), "concat", [chunks])
}

///|
fn controller(html : V, compute : V) -> V {
  let elements : V = make(global_value("Map"), [])
  let blobs : V = make(global_value("Map"), [])
  let calls : V = sequence([])
  let mut serial : V = v(0)
  let mut gate : V = absent
  fn element(id : V) -> V {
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
              put(prop(receiver, "handlers"), string(type_value), fn_value)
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
              call(prop(receiver, "children"), "push", [child]) |> ignore
              undef()
            }),
          ),
          (
            "removeAttribute",
            @host.wrap_method(fn(receiver : V, args_list : V) -> V {
              let name : V = @host.prop(args_list, "0")
              call(global_value("Reflect"), "deleteProperty", [
                receiver,
                v(string(name)),
              ])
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
  put(
    element(v("preview")),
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
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_4"), "runInNewContext"), [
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
          ("getElementById", v(element)),
          ("querySelector", v(fn() -> V { return element(v("import-button")) })),
          ("createElement", v(fn() -> V { return obj([]) })),
        ]),
      ),
      ("Blob", global_value("Blob")),
      ("btoa", global_value("btoa")),
      ("TextDecoder", global_value("TextDecoder")),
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
              call(blobs, "delete", [url]) |> ignore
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
              call(global_value("JSON"), "parse", [prop(options, "body")])
            })
            @host.checked(() => call(calls, "push", [input])) |> ignore
            if truthy(gate) {
              wait(() => gate) |> ignore
            }
            let attempted = wrap_async(() => {
              let result_value : V = @host.checked(() => {
                invoke(compute, [url, input])
              })
              return obj([
                ("ok", v(true)),
                (
                  "json",
                  v(fn() -> V { promise(() => { return result_value }) }),
                ),
                (
                  "arrayBuffer",
                  v(fn() -> V { promise(() => { return result_value }) }),
                ),
              ])
            })
            match attempted {
              Ok(value) => return value
              Err(thrown) => {
                let error_value = thrown
                return obj([
                  ("ok", v(false)),
                  (
                    "json",
                    v(fn() -> V {
                      promise(() => {
                        return obj([("message", prop(error_value, "message"))])
                      })
                    }),
                  ),
                ])
              }
            }
          })
        }),
      ),
    ]),
  ])
  |> ignore
  return obj([
    ("element", v(element)),
    ("calls", calls),
    (
      "hold",
      v(fn() -> V {
        let mut release : V = undef()
        ({
          gate = make(global_value("Promise"), [
            v(fn(resolve : V) -> V {
              return {
                release = resolve
                release
              }
            }),
          ])
          gate
        })
        |> ignore
        return v(fn() -> V {
          ({
            gate = absent
            gate
          })
          |> ignore
          invoke(release, []) |> ignore
          undef()
        })
      }),
    ),
    (
      "download",
      v(fn(id : V, arg_1 : V) -> V {
        promise(() => {
          let index : V = default_value(arg_1, () => v(0))
          return call(global_value("JSON"), "parse", [
            wait(() => {
              call(
                call(blobs, "get", [
                  prop(lookup(prop(element(id), "children"), index), "href"),
                ]),
                "text",
                [],
              )
            }),
          ])
        })
      }),
    ),
  ])
}

///|
let event : Ref[V] = Ref(undef())

///|
let file : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    fixtures.val = @host.checked(() => {
      make(global_value("URL"), [
        v("../fixtures/"),
        prop(prop(api_bindings, "meta"), "url"),
      ])
    })
    le.val = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
        make(global_value("URL"), [
          v("reference-tetrahedron-le.ply"),
          fixtures.val,
        ]),
      ])
    })
    be.val = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
        make(global_value("URL"), [
          v("reference-tetrahedron-be.ply"),
          fixtures.val,
        ]),
      ])
    })
    ascii.val = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
        make(global_value("URL"), [v("reference-tetrahedron.ply"), fixtures.val]),
        v("utf8"),
      ])
    })
    layout.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          make(global_value("URL"), [
            v("reference-binary-ply.layout.json"),
            fixtures.val,
          ]),
          v("utf8"),
        ])
      }),
    ])
    source.val = v(fn(bytes : V, arg_1 : V) -> V {
      let units : V = default_value(arg_1, () => v("cm"))
      return obj([
        ("input_format", v("ply")),
        ("name", v("binary-reference")),
        ("units", units),
        ("data_base64", call(bytes, "toString", [v("base64")])),
      ])
    })
    sha.val = v(fn(bytes : V) -> V {
      return call(
        call(
          invoke(prop(prop(api_bindings, "dependency_1"), "createHash"), [
            v("sha256"),
          ]),
          "update",
          [bytes],
        ),
        "digest",
        [v("hex")],
      )
    })
    geometry.val = v(fn(mesh : V) -> V {
      return obj([
        ("vertices", prop(mesh, "vertices")),
        ("triangles", prop(mesh, "triangles")),
        ("bounds", prop(mesh, "bounds")),
      ])
    })
    coords.val = v(fn(mesh : V) -> V {
      return call(prop(mesh, "triangles"), "map", [
        v(fn(face : V) -> V {
          return call(face, "map", [
            v(fn(i : V) -> V { return lookup(prop(mesh, "vertices"), i) }),
          ])
        }),
      ])
    })
    root.val = @host.checked(() => {
      coalesce(
        prop(prop(global_value("process"), "env"), "MOONMOLD_PLY_TEST_ROOT"),
        () => {
          call(prop(prop(api_bindings, "dependency_6"), "default"), "join", [
            invoke(prop(prop(api_bindings, "dependency_5"), "tmpdir"), []),
            v("moonmold-binary-ply-tests"),
          ])
        },
      )
    })
    wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "mkdir"), [
        root.val,
        obj([("recursive", v(true))]),
      ])
    })
    |> ignore
    workdir.val = v(fn() -> V {
      return invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
        call(prop(prop(api_bindings, "dependency_6"), "default"), "join", [
          root.val,
          v("case-"),
        ]),
      ])
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_7"), "default"), [
        v(
          "both binary byte orders import independent fixtures with exact bytes, units and losses",
        ),
        v(fn() -> V {
          for
            element_2047 in entries(
              sequence([
                sequence([le.val, v("binary_little_endian")]),
                sequence([be.val, v("binary_big_endian")]),
              ]),
            ) {
            let group_2047 : V = element_2047
            let bytes : V = opt(group_2047, "0")
            let encoding : V = opt(group_2047, "1")
            let mesh : V = invoke(
              prop(prop(api_bindings, "dependency_8"), "importReferenceMesh"),
              [invoke(source.val, [bytes])],
            )
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(mesh, "source_encoding"),
              encoding,
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(mesh, "source_sha256"),
              invoke(sha.val, [bytes]),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(mesh, "physical_authority"),
              v(false),
            ])
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(mesh, "vertices"),
                sequence([
                  sequence([v(0), v(0), v(0)]),
                  sequence([v(20), v(0), v(0)]),
                  sequence([v(0), v(30), v(0)]),
                  sequence([v(0), v(0), v(40)]),
                ]),
              ],
            )
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(mesh, "triangles"),
                sequence([
                  sequence([v(0), v(2), v(1)]),
                  sequence([v(0), v(1), v(3)]),
                  sequence([v(0), v(3), v(2)]),
                  sequence([v(1), v(2), v(3)]),
                ]),
              ],
            )
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(mesh, "losses"),
                sequence([
                  v("PLY comments and object information"),
                  v("vertex colors"),
                  v("vertex normals (recomputed from winding for STL)"),
                ]),
              ],
            )
            |> ignore
            for
              element_2640 in entries(
                sequence([
                  sequence([v("mm"), v(2)]),
                  sequence([v("cm"), v(20)]),
                  sequence([v("m"), v(2000)]),
                  sequence([v("in"), v(50.8)]),
                ]),
              ) {
              let group_2640 : V = element_2640
              let units : V = opt(group_2640, "0")
              let size : V = opt(group_2640, "1")
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  lookup(
                    prop(
                      prop(
                        invoke(
                          prop(
                            prop(api_bindings, "dependency_8"),
                            "importReferenceMesh",
                          ),
                          [invoke(source.val, [bytes, units])],
                        ),
                        "bounds",
                      ),
                      "size",
                    ),
                    v(0),
                  ),
                  size,
                ],
              )
              |> ignore
            }
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                invoke(geometry.val, [mesh]),
                invoke(geometry.val, [
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "importReferenceMesh",
                    ),
                    [
                      obj([
                        ("input_format", v("ply")),
                        ("text", ascii.val),
                        ("units", v("cm")),
                      ]),
                    ],
                  ),
                ]),
              ],
            )
            |> ignore
          }
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [invoke(sha.val, [le.val]), invoke(sha.val, [be.val])],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(geometry.val, [
                invoke(
                  prop(
                    prop(api_bindings, "dependency_8"),
                    "importReferenceMesh",
                  ),
                  [
                    invoke(source.val, [
                      call(global_value("Buffer"), "from", [ascii.val]),
                    ]),
                  ],
                ),
              ]),
              invoke(geometry.val, [
                invoke(
                  prop(
                    prop(api_bindings, "dependency_8"),
                    "importReferenceMesh",
                  ),
                  [
                    obj([
                      ("input_format", v("ply")),
                      ("text", ascii.val),
                      ("units", v("cm")),
                    ]),
                  ],
                ),
              ]),
            ],
          )
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    types.val = obj([
      ("char", sequence([v(1), v("setInt8")])),
      ("int8", sequence([v(1), v("setInt8")])),
      ("uchar", sequence([v(1), v("setUint8")])),
      ("uint8", sequence([v(1), v("setUint8")])),
      ("short", sequence([v(2), v("setInt16")])),
      ("int16", sequence([v(2), v("setInt16")])),
      ("ushort", sequence([v(2), v("setUint16")])),
      ("uint16", sequence([v(2), v("setUint16")])),
      ("int", sequence([v(4), v("setInt32")])),
      ("int32", sequence([v(4), v("setInt32")])),
      ("uint", sequence([v(4), v("setUint32")])),
      ("uint32", sequence([v(4), v("setUint32")])),
      ("float", sequence([v(4), v("setFloat32")])),
      ("float32", sequence([v(4), v("setFloat32")])),
      ("double", sequence([v(8), v("setFloat64")])),
      ("float64", sequence([v(8), v("setFloat64")])),
    ])
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_7"), "default"), [
        v(
          "all scalar aliases, signed coordinates, list widths and property order decode without alignment assumptions",
        ),
        v(fn() -> V {
          for little in entries(sequence([v(true), v(false)])) {
            for
              type_value in entries(
                call(global_value("Object"), "keys", [types.val]),
              ) {
              let mesh : V = invoke(
                prop(prop(api_bindings, "dependency_8"), "importReferenceMesh"),
                [
                  invoke(source.val, [
                    encode(
                      obj([
                        ("type", type_value),
                        ("little", little),
                        (
                          "newline",
                          if truthy(little) {
                            v("\n")
                          } else {
                            v("\r\n")
                          },
                        ),
                      ]),
                    ),
                    v("mm"),
                  ]),
                ],
              )
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(mesh, "vertices"),
                  sequence([
                    sequence([v(0), v(0), v(0)]),
                    sequence([v(2), v(0), v(0)]),
                    sequence([v(0), v(3), v(0)]),
                  ]),
                  v(string(type_value) + " " + string(little)),
                ],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(mesh, "triangles"),
                  sequence([sequence([v(0), v(2), v(1)])]),
                ],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(mesh, "losses"),
                  sequence([
                    v("face colors"),
                    v("face normals (recomputed from winding for STL)"),
                    v("vertex colors"),
                    v("vertex normals (recomputed from winding for STL)"),
                  ]),
                ],
              )
              |> ignore
            }
          }
          for little in entries(sequence([v(true), v(false)])) {
            for
              type_value in entries(
                call(
                  call(global_value("Object"), "keys", [types.val]),
                  "slice",
                  [v(0), v(12)],
                ),
              ) {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_8"),
                        "importReferenceMesh",
                      ),
                      [
                        invoke(source.val, [
                          encode(
                            obj([
                              ("countType", type_value),
                              ("indexType", type_value),
                              ("little", little),
                            ]),
                          ),
                          v("mm"),
                        ]),
                      ],
                    ),
                    "triangles",
                  ),
                  sequence([sequence([v(0), v(2), v(1)])]),
                ],
              )
              |> ignore
            }
          }
          for
            type_value in entries(
              sequence([
                v("char"),
                v("short"),
                v("int"),
                v("float"),
                v("double"),
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                lookup(
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_8"),
                        "importReferenceMesh",
                      ),
                      [
                        invoke(source.val, [
                          encode(
                            obj([
                              ("type", type_value),
                              (
                                "vertices",
                                sequence([
                                  sequence([v(-2.0), v(0), v(0)]),
                                  sequence([v(2), v(0), v(0)]),
                                  sequence([v(0), v(3), v(0)]),
                                ]),
                              ),
                            ]),
                          ),
                          v("mm"),
                        ]),
                      ],
                    ),
                    "vertices",
                  ),
                  v(0),
                ),
                sequence([v(-2.0), v(0), v(0)]),
              ],
            )
            |> ignore
          }
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                prop(
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "importReferenceMesh",
                    ),
                    [
                      invoke(source.val, [
                        encode(
                          obj([
                            ("type", v("double")),
                            (
                              "vertices",
                              sequence([
                                sequence([v(0), v(0), v(0)]),
                                sequence([v(1.125), v(0), v(0)]),
                                sequence([v(0), v(2.5), v(0)]),
                              ]),
                            ),
                          ]),
                        ),
                        v("mm"),
                      ]),
                    ],
                  ),
                  "bounds",
                ),
                "size",
              ),
              sequence([v(1.125), v(2.5), v(0)]),
            ],
          )
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_7"), "default"), [
        v(
          "truncated headers and every truncated fixture byte reject; trailing bytes and invalid geometry reject",
        ),
        v(fn() -> V {
          for bytes in entries(sequence([le.val, be.val])) {
            for n = v(0)
                truthy(v(number(n) < scalar(bytes, "length")))
                n = v(number(n) + 1.0) {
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
                      [invoke(source.val, [call(bytes, "subarray", [v(0), n])])],
                    )
                  }),
                  obj([("code", v("invalid-reference-mesh"))]),
                  v("length " + string(n)),
                ],
              )
              |> ignore
            }
          }
          for
            bytes in entries(
              sequence([
                call(global_value("Buffer"), "concat", [
                  sequence([
                    le.val,
                    call(global_value("Buffer"), "from", [sequence([v(0)])]),
                  ]),
                ]),
                call(global_value("Buffer"), "concat", [
                  sequence([
                    be.val,
                    call(global_value("Buffer"), "from", [v("\n")]),
                  ]),
                ]),
                encode(obj([("count", v(0))])),
                encode(obj([("count", v(4))])),
                encode(obj([("count", v(-1.0)), ("countType", v("char"))])),
                encode(
                  obj([("count", v(4294967295.0)), ("countType", v("uint"))]),
                ),
                encode(
                  obj([("faces", sequence([sequence([v(0), v(0), v(1)])]))]),
                ),
                encode(
                  obj([("faces", sequence([sequence([v(0), v(-1.0), v(1)])]))]),
                ),
                encode(
                  obj([("faces", sequence([sequence([v(0), v(3), v(1)])]))]),
                ),
                encode(
                  obj([
                    (
                      "vertices",
                      sequence([
                        sequence([v(0), v(0), v(0)]),
                        sequence([v(1), v(0), v(0)]),
                        sequence([v(2), v(0), v(0)]),
                      ]),
                    ),
                  ]),
                ),
                encode(
                  obj([
                    (
                      "vertices",
                      sequence([
                        sequence([v(0), v(0), v(0)]),
                        sequence([global_value("Infinity"), v(0), v(0)]),
                        sequence([v(0), v(1), v(0)]),
                      ]),
                    ),
                  ]),
                ),
                encode(obj([("normal", global_value("NaN"))])),
                encode(obj([("normal", global_value("Infinity"))])),
                encode(
                  obj([
                    ("type", v("double")),
                    (
                      "vertices",
                      sequence([
                        sequence([v(0), v(0), v(0)]),
                        sequence([v(10000000000.0), v(0), v(0)]),
                        sequence([v(0), v(1), v(0)]),
                      ]),
                    ),
                  ]),
                ),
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
                    [invoke(source.val, [bytes])],
                  )
                }),
                obj([("code", v("invalid-reference-mesh"))]),
              ],
            )
            |> ignore
          }
          for
            pair in entries(
              sequence([
                sequence([v("property float x"), v("property float intensity")]),
                sequence([v("element face 4"), v("element edge 4")]),
                sequence([v("property float x"), v("property float y")]),
                sequence([
                  v("property list uchar int"),
                  v("property list float int"),
                ]),
                sequence([
                  v("format binary_little_endian 1.0"),
                  v("format binary_little_endian 2.0"),
                ]),
                sequence([v("element vertex 4"), v("element vertex 40001")]),
              ]),
            ) {
            let altered : V = call(global_value("Buffer"), "from", [
              call(
                call(le.val, "toString", [v("latin1")]),
                "replace",
                spread([v(call(global_value("Array"), "from", [pair]))]).cast(),
              ),
              v("latin1"),
            ])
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
                    [invoke(source.val, [altered])],
                  )
                }),
                obj([("code", v("invalid-reference-mesh"))]),
              ],
            )
            |> ignore
          }
          for
            value in entries(
              sequence([
                merge([
                  obj([]),
                  invoke(source.val, [le.val]),
                  obj([("text", v("ply"))]),
                ]),
                merge([
                  obj([]),
                  invoke(source.val, [le.val]),
                  obj([
                    (
                      "data_base64",
                      combine(call(le.val, "toString", [v("base64")]), v("\n")),
                    ),
                  ]),
                ]),
                merge([
                  obj([]),
                  invoke(source.val, [le.val]),
                  obj([("data_base64", v("AB=="))]),
                ]),
                merge([
                  obj([]),
                  invoke(source.val, [le.val]),
                  obj([("units", undef())]),
                ]),
                merge([
                  obj([]),
                  invoke(source.val, [le.val]),
                  obj([("part_ids", sequence([v("object-1")]))]),
                ]),
                obj([
                  ("input_format", v("ply")),
                  ("units", v("mm")),
                  ("text", call(le.val, "toString", [v("latin1")])),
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
                    [value],
                  )
                }),
                obj([("code", v("invalid-reference-mesh"))]),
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
      invoke(prop(prop(api_bindings, "dependency_7"), "default"), [
        v(
          "exact 400000-byte bound preserves valid bytes while excess, point clouds and unknown properties reject",
        ),
        v(fn() -> V {
          let prefix : V = call(global_value("Buffer"), "from", [v("ply\n")])
          let rest : V = call(le.val, "subarray", [v(4)])
          let padding : V = v(400000.0 - scalar(le.val, "length") - 9.0)
          let full : V = call(global_value("Buffer"), "concat", [
            sequence([
              prefix,
              call(rest, "subarray", [
                v(0),
                combine(call(rest, "indexOf", [v(10)]), v(1)),
              ]),
              call(global_value("Buffer"), "from", [
                combine(
                  combine(v("comment "), call(v("a"), "repeat", [padding])),
                  v("\n"),
                ),
              ]),
              call(rest, "subarray", [
                combine(call(rest, "indexOf", [v(10)]), v(1)),
              ]),
            ]),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(full, "length"),
            v(400000),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(
                prop(prop(api_bindings, "dependency_8"), "importReferenceMesh"),
                [invoke(source.val, [full])],
              ),
              "source_sha256",
            ),
            invoke(sha.val, [full]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_8"), "importReferenceMesh"),
                [
                  invoke(source.val, [
                    call(global_value("Buffer"), "concat", [
                      sequence([
                        full,
                        call(global_value("Buffer"), "from", [sequence([v(0)])]),
                      ]),
                    ]),
                  ]),
                ],
              )
            }),
            make(global_value("RegExp"), [v("400000"), v("")]),
          ])
          |> ignore
          let point_cloud : V = call(global_value("Buffer"), "from", [
            v(
              "ply\nformat binary_little_endian 1.0\nelement vertex 1\nproperty float x\nproperty float y\nproperty float z\nend_header\n",
            ),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_8"), "importReferenceMesh"),
                [invoke(source.val, [point_cloud])],
              )
            }),
            make(global_value("RegExp"), [v("complete header"), v("")]),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_7"), "default"), [
        v(
          "place, section, compose and reopen binary sources without loss of bytes or encoding; derived OBJ STL GLB are reusable",
        ),
        v(fn() -> V {
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_10"), "composeReferenceLayout"),
            [layout.val],
          )
          let reopened : V = invoke(
            prop(prop(api_bindings, "dependency_10"), "composeReferenceLayout"),
            [
              call(global_value("JSON"), "parse", [
                prop(prop(result_value, "exports"), "layout"),
              ]),
            ],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [reopened, result_value],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(result_value, "bounds"), "size"),
              sequence([v(80), v(30), v(40)]),
            ],
          )
          |> ignore
          for
            element_8804 in entries(
              call(sequence([le.val, be.val]), "entries", []),
            ) {
            let group_8804 : V = element_8804
            let i : V = opt(group_8804, "0")
            let bytes : V = opt(group_8804, "1")
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                prop(
                  lookup(prop(prop(result_value, "layout"), "instances"), i),
                  "source",
                ),
                "data_base64",
              ),
              call(bytes, "toString", [v("base64")]),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(lookup(prop(result_value, "parts"), i), "source_sha256"),
              invoke(sha.val, [bytes]),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(lookup(prop(result_value, "parts"), i), "source_encoding"),
              if truthy(i) {
                v("binary_big_endian")
              } else {
                v("binary_little_endian")
              },
            ])
            |> ignore
          }
          let edited : V = invoke(
            prop(prop(api_bindings, "dependency_9"), "transformReferenceMesh"),
            [
              merge([
                obj([]),
                invoke(source.val, [be.val]),
                obj([
                  (
                    "transform",
                    obj([
                      ("scale", v(2)),
                      ("rotation_deg", sequence([v(0), v(0), v(90)])),
                      ("center_and_ground", v(true)),
                      ("translation_mm", sequence([v(10), v(20), v(5)])),
                    ]),
                  ),
                ]),
              ]),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            v(
              number(
                call(global_value("Math"), "abs", [
                  v(
                    number(lookup(prop(prop(edited, "bounds"), "size"), v(0))) -
                    60.0,
                  ),
                ]),
              ) <
              1.0e-10,
            ),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            v(
              number(
                call(global_value("Math"), "abs", [
                  v(
                    number(lookup(prop(prop(edited, "bounds"), "size"), v(1))) -
                    40.0,
                  ),
                ]),
              ) <
              1.0e-10,
            ),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            lookup(prop(prop(edited, "bounds"), "size"), v(2)),
            v(80),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            lookup(prop(prop(edited, "bounds"), "min"), v(2)),
            v(5),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(
                prop(
                  prop(api_bindings, "dependency_11"),
                  "sectionReferenceMesh",
                ),
                [
                  merge([
                    obj([]),
                    invoke(source.val, [le.val]),
                    obj([
                      (
                        "section",
                        obj([("axis", v("z")), ("position_mm", v(20))]),
                      ),
                    ]),
                  ]),
                ],
              ),
              "segment_count",
            ),
            v(3),
          ])
          |> ignore
          for format in entries(sequence([v("obj"), v("stl")])) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                invoke(coords.val, [
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "importReferenceMesh",
                    ),
                    [
                      obj([
                        ("input_format", format),
                        ("text", lookup(prop(result_value, "exports"), format)),
                        ("units", v("mm")),
                      ]),
                    ],
                  ),
                ]),
                invoke(coords.val, [result_value]),
              ],
            )
            |> ignore
          }
          let glb : V = invoke(
            prop(
              prop(api_bindings, "dependency_12"),
              "exportReferenceLayoutGlb",
            ),
            [layout.val],
          )
          let json : V = call(global_value("JSON"), "parse", [
            call(
              call(glb, "subarray", [
                v(20),
                combine(v(20), call(glb, "readUInt32LE", [v(12)])),
              ]),
              "toString",
              [],
            ),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            call(glb, "readUInt32LE", [v(0)]),
            v(1179937895.0),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            call(glb, "readUInt32LE", [v(8)]),
            prop(glb, "length"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(json, "meshes"), "length"),
            v(2),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(lookup(prop(json, "nodes"), v(1)), "name"),
            v("be-tetrahedron"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            call(global_value("JSON"), "stringify", [json]),
            make(global_value("RegExp"), [invoke(sha.val, [be.val])]),
          ])
          |> ignore
          let changed : V = invoke(global_value("structuredClone"), [layout.val])
          put(
            prop(lookup(prop(changed, "instances"), v(0)), "source"),
            "data_base64",
            call(
              call(global_value("Buffer"), "from", [
                call(call(le.val, "toString", [v("latin1")]), "replace", [
                  v("Synthetic"),
                  v("synthetic"),
                ]),
                v("latin1"),
              ]),
              "toString",
              [v("base64")],
            ),
          )
          |> ignore
          let revision : V = invoke(
            prop(prop(api_bindings, "dependency_10"), "composeReferenceLayout"),
            [changed],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(revision, "geometry_sha256"),
            prop(result_value, "geometry_sha256"),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [
              prop(revision, "layout_sha256"),
              prop(result_value, "layout_sha256"),
            ],
          )
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "real CLI reads both raw encodings, applies placement, emits section and exclusive outputs; malformed input leaves no output",
        ),
        v(fn() -> V {
          promise(() => {
            let dir : V = wait(() => invoke(workdir.val, []))
            let cli : V = @host.checked(() => {
              prop(
                make(global_value("URL"), [
                  v("../bin/moonmold-reference-mesh.mjs"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                "pathname",
              )
            })
            let run : V = v(fn(args : V) -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_3"), "spawnSync"),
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
            for suffix in entries(sequence([v("le"), v("be")])) {
              let input : V = @host.checked(() => {
                prop(
                  make(global_value("URL"), [
                    v("reference-tetrahedron-" + string(suffix) + ".ply"),
                    fixtures.val,
                  ]),
                  "pathname",
                )
              })
              let args : V = sequence([
                v("--input"),
                input,
                v("--units"),
                v("cm"),
              ])
              let report : V = @host.checked(() => invoke(run, [args]))
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(report, "status"), v(0), prop(report, "stderr")],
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
                        call(global_value("JSON"), "parse", [
                          prop(report, "stdout"),
                        ]),
                        "bounds",
                      ),
                      "size",
                    ),
                    sequence([v(20), v(30), v(40)]),
                  ],
                )
              })
              |> ignore
              for format in entries(sequence([v("obj"), v("stl")])) {
                let output : V = @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_6"), "default"),
                    "join",
                    [dir, v(string(suffix) + "." + string(format))],
                  )
                })
                let command : V = @host.checked(() => {
                  sequence(
                    spread([
                      v(call(global_value("Array"), "from", [args])),
                      sequence([v("--format")]),
                      sequence([format]),
                      sequence([v("--transform")]),
                      sequence([
                        prop(
                          make(global_value("URL"), [
                            v("reference-placement.json"),
                            fixtures.val,
                          ]),
                          "pathname",
                        ),
                      ]),
                      sequence([v("--output")]),
                      sequence([output]),
                    ]).cast(),
                  )
                })
                let response : V = @host.checked(() => invoke(run, [command]))
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "equal",
                    [prop(response, "status"), v(0), prop(response, "stderr")],
                  )
                })
                |> ignore
                let contents : V = wait(() => {
                  invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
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
                        invoke(
                          prop(
                            prop(api_bindings, "dependency_8"),
                            "importReferenceMesh",
                          ),
                          [
                            obj([
                              ("input_format", format),
                              ("text", contents),
                              ("units", v("mm")),
                            ]),
                          ],
                        ),
                        "triangle_count",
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
                    [prop(invoke(run, [command]), "status"), v(1)],
                  )
                })
                |> ignore
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    wait(() => {
                      invoke(
                        prop(prop(api_bindings, "dependency_2"), "readFile"),
                        [output, v("utf8")],
                      )
                    }),
                    contents,
                  ],
                )
                |> ignore
              }
              let section : V = @host.checked(() => {
                invoke(run, [
                  sequence(
                    spread([
                      v(call(global_value("Array"), "from", [args])),
                      sequence([v("--section-axis")]),
                      sequence([v("z")]),
                      sequence([v("--section-position-mm")]),
                      sequence([v("20")]),
                      sequence([v("--format")]),
                      sequence([v("svg")]),
                    ]).cast(),
                  ),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(section, "status"), v(0), prop(section, "stderr")],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "match",
                  [
                    prop(section, "stdout"),
                    make(global_value("RegExp"), [v("<svg"), v("")]),
                  ],
                )
              })
              |> ignore
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                  call(
                    prop(prop(api_bindings, "dependency_6"), "default"),
                    "join",
                    [dir, v(string(suffix) + "-section.svg")],
                  ),
                  prop(section, "stdout"),
                ])
              })
              |> ignore
            }
            let bad : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_6"), "default"),
                "join",
                [dir, v("bad.ply")],
              )
            })
            let output : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_6"), "default"),
                "join",
                [dir, v("not-created.obj")],
              )
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                bad,
                call(be.val, "subarray", [v(0), v(-1.0)]),
              ])
            })
            |> ignore
            let failure : V = @host.checked(() => {
              invoke(run, [
                sequence([
                  v("--input"),
                  bad,
                  v("--units"),
                  v("mm"),
                  v("--format"),
                  v("obj"),
                  v("--output"),
                  output,
                ]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(failure, "status"), v(1)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(failure, "stderr"),
                  make(global_value("RegExp"), [v("truncated"), v("")]),
                ],
              )
            })
            |> ignore
            wait(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "rejects",
                [
                  invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                    output,
                  ]),
                  obj([("code", v("ENOENT"))]),
                ],
              )
            })
            |> ignore
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                call(
                  prop(prop(api_bindings, "dependency_6"), "default"),
                  "join",
                  [dir, v("refusal.json")],
                ),
                prop(failure, "stderr"),
              ])
            })
            |> ignore
            let copied : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_6"), "default"),
                "join",
                [dir, v("renamed.data")],
              )
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                copied,
                le.val,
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
                      sequence([
                        v("--input"),
                        copied,
                        v("--input-format"),
                        v("ply"),
                        v("--units"),
                        v("mm"),
                      ]),
                    ]),
                    "status",
                  ),
                  v(0),
                ],
              )
            })
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_7"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "loopback HTTP imports, transforms, sections, saves/reopens and exports binary PLY; bad input is atomic HTTP 400",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let dir : V = wait(() => invoke(workdir.val, []))
            let server : V = @host.checked(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_13"),
                  "createOperatorServer",
                ),
                [obj([("workspaceRoot", dir)])],
              )
            })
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
                  ("body", call(global_value("JSON"), "stringify", [body])),
                ]),
              ])
            })
            for
              element_12975 in entries(
                sequence([
                  sequence([
                    v("/api/reference-mesh/import"),
                    invoke(source.val, [le.val]),
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "importReferenceMesh",
                    ),
                  ]),
                  sequence([
                    v("/api/reference-mesh/transform"),
                    merge([
                      obj([]),
                      invoke(source.val, [be.val]),
                      obj([("transform", obj([("scale", v(2))]))]),
                    ]),
                    prop(
                      prop(api_bindings, "dependency_9"),
                      "transformReferenceMesh",
                    ),
                  ]),
                  sequence([
                    v("/api/reference-mesh/section"),
                    merge([
                      obj([]),
                      invoke(source.val, [be.val]),
                      obj([
                        (
                          "section",
                          obj([("axis", v("z")), ("position_mm", v(20))]),
                        ),
                      ]),
                    ]),
                    prop(
                      prop(api_bindings, "dependency_11"),
                      "sectionReferenceMesh",
                    ),
                  ]),
                  sequence([
                    v("/api/reference-layout/compose"),
                    layout.val,
                    prop(
                      prop(api_bindings, "dependency_10"),
                      "composeReferenceLayout",
                    ),
                  ]),
                ]),
              ) {
              let group_12975 : V = element_12975
              let route : V = opt(group_12975, "0")
              let input : V = opt(group_12975, "1")
              let compute : V = opt(group_12975, "2")
              let response : V = wait(() => invoke(post, [route, input]))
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
                  invoke(compute, [input]),
                ],
              )
              |> ignore
            }
            let download : V = wait(() => {
              invoke(post, [v("/api/reference-layout/glb"), layout.val])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(download, "status"), v(200)],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                call(global_value("Buffer"), "from", [
                  wait(() => call(download, "arrayBuffer", [])),
                ]),
                invoke(
                  prop(
                    prop(api_bindings, "dependency_12"),
                    "exportReferenceLayoutGlb",
                  ),
                  [layout.val],
                ),
              ],
            )
            |> ignore
            let bad : V = wait(() => {
              invoke(post, [
                v("/api/reference-mesh/import"),
                invoke(source.val, [call(le.val, "subarray", [v(0), v(-1.0)])]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(bad, "status"), v(400)],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
              prop(wait(() => call(bad, "json", [])), "message"),
              make(global_value("RegExp"), [v("truncated"), v("")]),
            ])
            |> ignore
            let retry_value : V = wait(() => {
              invoke(post, [
                v("/api/reference-mesh/import"),
                invoke(source.val, [le.val]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(retry_value, "status"), v(200)],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(wait(() => call(retry_value, "json", [])), "source_sha256"),
              invoke(sha.val, [le.val]),
            ])
            |> ignore
            for
              page in entries(
                sequence([v("reference-mesh"), v("reference-layout")]),
              ) {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  {
                    let pending_item = call(
                      wait(() => {
                        invoke(global_value("fetch"), [
                          v(string(base) + "/" + string(page)),
                        ])
                      }),
                      "text",
                      [],
                    )
                    wait(() => pending_item)
                  },
                  make(global_value("RegExp"), [
                    v("little-\\/big-endian binary XYZ triangles"),
                    v(""),
                  ]),
                ],
              )
              |> ignore
            }
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_7"), "default"), arguments)
      })
    })
    |> ignore
    event.val = obj([("preventDefault", v(fn() -> V { undef() }))])
    file.val = v(fn(bytes : V) -> V {
      return obj([
        ("name", v("reference.PLY")),
        ("size", prop(bytes, "length")),
        (
          "arrayBuffer",
          v(fn() -> V {
            promise(() => {
              return @host.checked(() => {
                prop(
                  call(global_value("Uint8Array"), "from", [bytes]),
                  "buffer",
                )
              })
            })
          }),
        ),
        (
          "text",
          v(fn() -> V {
            promise(() => {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("Binary PLY must not use text decoding"),
                ]),
              )
            })
          }),
        ),
      ])
    })
    ({
      let arguments : FixedArray[V] = [
        v(
          "actual mesh page reads raw bytes, handles repeated import/edit/reset and retains last source/download after rejection",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = controller(
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  make(global_value("URL"), [
                    v("../ui/reference-mesh/index.html"),
                    prop(prop(api_bindings, "meta"), "url"),
                  ]),
                  v("utf8"),
                ])
              }),
              v(fn(url : V, input : V) -> V {
                return if truthy(call(url, "endsWith", [v("section")])) {
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_11"),
                      "sectionReferenceMesh",
                    ),
                    [input],
                  )
                } else {
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_9"),
                      "transformReferenceMesh",
                    ),
                    [input],
                  )
                }
              }),
            )
            let el : V = prop(ui, "element")
            @host.checked(() => {
              put(
                invoke(el, [v("file")]),
                "files",
                sequence([invoke(file.val, [be.val])]),
              )
            })
            |> ignore
            @host.checked(() => put(invoke(el, [v("units")]), "value", v("cm")))
            |> ignore
            let release : V = @host.checked(() => call(ui, "hold", []))
            let pending : V = @host.checked(() => {
              call(prop(invoke(el, [v("import-form")]), "handlers"), "submit", [
                event.val,
              ])
            })
            wait(() => {
              make(global_value("Promise"), [
                v(fn(resolve : V) -> V {
                  return invoke(global_value("setImmediate"), [resolve])
                }),
              ])
            })
            |> ignore
            wait(() => {
              call(prop(invoke(el, [v("import-form")]), "handlers"), "submit", [
                event.val,
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(ui, "calls"), "length"), v(1)],
              )
            })
            |> ignore
            @host.checked(() => invoke(release, [])) |> ignore
            wait(() => pending) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(lookup(prop(ui, "calls"), v(0)), "data_base64"),
                  call(be.val, "toString", [v("base64")]),
                ],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                wait(() => call(ui, "download", [v("downloads")])),
                "source_sha256",
              ),
              invoke(sha.val, [be.val]),
            ])
            |> ignore
            @host.checked(() => put(invoke(el, [v("scale")]), "value", v("2")))
            |> ignore
            wait(() => {
              call(prop(invoke(el, [v("edit-form")]), "handlers"), "submit", [
                event.val,
              ])
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  prop(
                    wait(() => call(ui, "download", [v("downloads")])),
                    "bounds",
                  ),
                  "size",
                ),
                sequence([v(40), v(60), v(80)]),
              ],
            )
            |> ignore
            let old : V = @host.checked(() => {
              prop(invoke(el, [v("downloads")]), "children")
            })
            @host.checked(() => {
              put(
                invoke(el, [v("file")]),
                "files",
                sequence([
                  invoke(file.val, [call(le.val, "subarray", [v(0), v(-1.0)])]),
                ]),
              )
            })
            |> ignore
            wait(() => {
              call(prop(invoke(el, [v("import-form")]), "handlers"), "submit", [
                event.val,
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(invoke(el, [v("downloads")]), "children"), old],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(invoke(el, [v("status")]), "textContent"),
                  make(global_value("RegExp"), [v("unchanged"), v("")]),
                ],
              )
            })
            |> ignore
            wait(() => {
              call(prop(invoke(el, [v("reset")]), "handlers"), "click", [])
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  prop(
                    wait(() => call(ui, "download", [v("downloads")])),
                    "bounds",
                  ),
                  "size",
                ),
                sequence([v(20), v(30), v(40)]),
              ],
            )
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(prop(ui, "calls"), "at", [v(-1.0)]), "data_base64"),
                  call(be.val, "toString", [v("base64")]),
                ],
              )
            })
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_7"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "actual layout page reads bytes, places and saves/reopens exact sources; repeated add and failed reopen keep valid layout",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = controller(
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  make(global_value("URL"), [
                    v("../ui/reference-layout/index.html"),
                    prop(prop(api_bindings, "meta"), "url"),
                  ]),
                  v("utf8"),
                ])
              }),
              v(fn(url : V, input : V) -> V {
                return if truthy(call(url, "endsWith", [v("glb")])) {
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_12"),
                      "exportReferenceLayoutGlb",
                    ),
                    [input],
                  )
                } else {
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_10"),
                      "composeReferenceLayout",
                    ),
                    [input],
                  )
                }
              }),
            )
            let el : V = prop(ui, "element")
            @host.checked(() => {
              put(
                invoke(el, [v("mesh-file")]),
                "files",
                sequence([invoke(file.val, [le.val])]),
              )
            })
            |> ignore
            @host.checked(() => {
              put(invoke(el, [v("source-units")]), "value", v("cm"))
            })
            |> ignore
            let release : V = @host.checked(() => call(ui, "hold", []))
            let pending : V = @host.checked(() => {
              call(prop(invoke(el, [v("add-form")]), "handlers"), "submit", [
                event.val,
              ])
            })
            wait(() => {
              make(global_value("Promise"), [
                v(fn(resolve : V) -> V {
                  return invoke(global_value("setImmediate"), [resolve])
                }),
              ])
            })
            |> ignore
            wait(() => {
              call(prop(invoke(el, [v("add-form")]), "handlers"), "submit", [
                event.val,
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(ui, "calls"), "length"), v(1)],
              )
            })
            |> ignore
            @host.checked(() => invoke(release, [])) |> ignore
            wait(() => pending) |> ignore
            @host.checked(() => put(invoke(el, [v("tx")]), "value", v("60")))
            |> ignore
            wait(() => {
              call(prop(invoke(el, [v("edit-form")]), "handlers"), "submit", [
                event.val,
              ])
            })
            |> ignore
            let saved : V = wait(() => call(ui, "download", [v("downloads")]))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(lookup(prop(saved, "instances"), v(0)), "source"),
                    "data_base64",
                  ),
                  call(le.val, "toString", [v("base64")]),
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
                      prop(lookup(prop(saved, "instances"), v(0)), "transform"),
                      "translation_mm",
                    ),
                    v(0),
                  ),
                  v(60),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                invoke(el, [v("layout-file")]),
                "files",
                sequence([
                  obj([
                    (
                      "size",
                      prop(
                        call(global_value("JSON"), "stringify", [saved]),
                        "length",
                      ),
                    ),
                    (
                      "text",
                      v(fn() -> V {
                        promise(() => {
                          return @host.checked(() => {
                            call(global_value("JSON"), "stringify", [saved])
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
              call(prop(invoke(el, [v("load-form")]), "handlers"), "submit", [
                event.val,
              ])
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "download", [v("downloads")])), saved],
            )
            |> ignore
            let old : V = @host.checked(() => {
              prop(invoke(el, [v("downloads")]), "children")
            })
            @host.checked(() => {
              put(
                invoke(el, [v("layout-file")]),
                "files",
                sequence([
                  obj([
                    ("size", v(4)),
                    (
                      "text",
                      v(fn() -> V { promise(() => { return v("nope") }) }),
                    ),
                  ]),
                ]),
              )
            })
            |> ignore
            wait(() => {
              call(prop(invoke(el, [v("load-form")]), "handlers"), "submit", [
                event.val,
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(invoke(el, [v("downloads")]), "children"), old],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(invoke(el, [v("status")]), "textContent"),
                  make(global_value("RegExp"), [v("unchanged"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                invoke(el, [v("mesh-file")]),
                "files",
                sequence([invoke(file.val, [be.val])]),
              )
            })
            |> ignore
            wait(() => {
              call(prop(invoke(el, [v("add-form")]), "handlers"), "submit", [
                event.val,
              ])
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                prop(
                  wait(() => call(ui, "download", [v("downloads")])),
                  "instances",
                ),
                "length",
              ),
              v(2),
            ])
            |> ignore
            wait(() => {
              call(prop(invoke(el, [v("glb-export")]), "handlers"), "click", [])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(invoke(el, [v("glb-download")]), "children"),
                    "length",
                  ),
                  v(1),
                ],
              )
            })
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_7"), "default"), arguments)
      })
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_7"), "default"), [
        v(
          "40000 retained vertices and unsigned high indices remain exact without welding",
        ),
        v(fn() -> V {
          let count : V = v(40000)
          let header : V = call(global_value("Buffer"), "from", [
            v(
              "ply\nformat binary_big_endian 1.0\nelement vertex " +
              string(count) +
              "\nproperty uchar x\nproperty uchar y\nproperty uchar z\nelement face 1\nproperty list uchar ushort vertex_indices\nend_header\n",
            ),
          ])
          let points : V = call(global_value("Buffer"), "alloc", [
            v(number(count) * 3.0),
          ])
          let face : V = call(global_value("Buffer"), "alloc", [v(7)])
          put(points, string(v(3)), v(2)) |> ignore
          put(
            points,
            string(combine(v((number(count) - 1.0) * 3.0), v(1))),
            v(3),
          )
          |> ignore
          put(face, string(v(0)), v(3)) |> ignore
          call(face, "writeUInt16BE", [v(0), v(1)]) |> ignore
          call(face, "writeUInt16BE", [v(number(count) - 1.0), v(3)]) |> ignore
          call(face, "writeUInt16BE", [v(1), v(5)]) |> ignore
          let mesh : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "importReferenceMesh"),
            [
              invoke(source.val, [
                call(global_value("Buffer"), "concat", [
                  sequence([header, points, face]),
                ]),
                v("mm"),
              ]),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(mesh, "vertex_count"),
            count,
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(mesh, "triangles"),
              sequence([sequence([v(0), v(39999), v(1)])]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              lookup(prop(mesh, "vertices"), v(39999)),
              sequence([v(0), v(3), v(0)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(prop(mesh, "bounds"), "size"), sequence([v(2), v(3), v(0)])],
          )
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    obj([])
  })
}
