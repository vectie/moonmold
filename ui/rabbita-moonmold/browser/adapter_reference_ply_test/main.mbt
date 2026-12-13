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
  combine,
  obj,
  merge,
  sequence,
  entries,
  spread,
  default_value,
  wait,
  promise,
  wrap_async,
}

///|
let api_bindings : V = obj([])

///|
let file : Ref[V] = Ref(undef())

///|
let text : Ref[V] = Ref(undef())

///|
let source : Ref[V] = Ref(undef())

///|
let sha : Ref[V] = Ref(undef())

///|
let coordinates : Ref[V] = Ref(undef())

///|
let layout : Ref[V] = Ref(undef())

///|
fn controller(html : V, compute : V) -> V {
  let elements : V = make(global_value("Map"), [])
  let blobs : V = make(global_value("Map"), [])
  let calls : V = sequence([])
  let mut serial : V = v(0)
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
          ("revokeObjectURL", v(fn() -> V { undef() })),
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
            let attempted = wrap_async(() => {
              return @host.checked(() => {
                obj([
                  ("ok", v(true)),
                  (
                    "json",
                    v(fn() -> V {
                      promise(() => {
                        return @host.checked(() => invoke(compute, [url, input]))
                      })
                    }),
                  ),
                ])
              })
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
let ply_file : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    file.val = @host.checked(() => {
      make(global_value("URL"), [
        v("../fixtures/reference-tetrahedron.ply"),
        prop(prop(api_bindings, "meta"), "url"),
      ])
    })
    text.val = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
        file.val,
        v("utf8"),
      ])
    })
    source.val = obj([
      ("input_format", v("ply")),
      ("text", text.val),
      ("units", v("cm")),
      ("name", v("colored-tetrahedron")),
    ])
    sha.val = v(fn(value : V) -> V {
      return call(
        call(
          invoke(prop(prop(api_bindings, "dependency_2"), "createHash"), [
            v("sha256"),
          ]),
          "update",
          [value],
        ),
        "digest",
        [v("hex")],
      )
    })
    coordinates.val = v(fn(mesh : V) -> V {
      return call(prop(mesh, "triangles"), "map", [
        v(fn(face : V) -> V {
          return call(face, "map", [
            v(fn(i : V) -> V { return lookup(prop(mesh, "vertices"), i) }),
          ])
        }),
      ])
    })
    layout.val = obj([
      ("contract_id", v("moonmold.reference-layout.v1")),
      ("name", v("ply-layout")),
      (
        "instances",
        sequence([
          obj([
            ("id", v("ply-1")),
            ("source", source.val),
            (
              "transform",
              obj([("translation_mm", sequence([v(10), v(0), v(0)]))]),
            ),
          ]),
        ]),
      ),
    ])
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_7"), "default"), [
        v(
          "PLY XYZ triangles preserve winding, explicit units, ASCII identity and declared losses",
        ),
        v(fn() -> V {
          let mesh : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "importReferenceMesh"),
            [source.val],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(mesh, "source_format"),
            v("ply"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(mesh, "source_encoding"),
            v("ascii"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(mesh, "source_sha256"),
            invoke(sha.val, [text.val]),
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
              prop(prop(mesh, "bounds"), "size"),
              sequence([v(20), v(30), v(40)]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(mesh, "triangle_count"),
            v(4),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              lookup(prop(mesh, "triangles"), v(0)),
              sequence([v(0), v(2), v(1)]),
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
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(
                prop(prop(api_bindings, "dependency_8"), "importReferenceMesh"),
                [
                  merge([
                    obj([]),
                    source.val,
                    obj([
                      (
                        "text",
                        call(text.val, "replaceAll", [v("\n"), v("\r\n")]),
                      ),
                    ]),
                  ]),
                ],
              ),
              "source_sha256",
            ),
            invoke(sha.val, [call(text.val, "replaceAll", [v("\n"), v("\r\n")])]),
          ])
          |> ignore
          for
            element_2007 in entries(
              sequence([
                sequence([v("mm"), v(2)]),
                sequence([v("cm"), v(20)]),
                sequence([v("m"), v(2000)]),
                sequence([v("in"), v(50.8)]),
              ]),
            ) {
            let group_2007 : V = element_2007
            let units : V = opt(group_2007, "0")
            let size : V = opt(group_2007, "1")
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              lookup(
                prop(
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_8"),
                        "importReferenceMesh",
                      ),
                      [merge([obj([]), source.val, obj([("units", units)])])],
                    ),
                    "bounds",
                  ),
                  "size",
                ),
                v(0),
              ),
              size,
            ])
            |> ignore
          }
          for format in entries(sequence([v("obj"), v("stl")])) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                invoke(coordinates.val, [
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "importReferenceMesh",
                    ),
                    [
                      obj([
                        ("input_format", format),
                        ("text", lookup(prop(mesh, "exports"), format)),
                        ("units", v("mm")),
                      ]),
                    ],
                  ),
                ]),
                invoke(coordinates.val, [mesh]),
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
          "PLY property order, scalar aliases, face colors and vertex_index alias are honored",
        ),
        v(fn() -> V {
          let reordered : V = v(
            "ply\nformat ascii 1.0\nelement vertex 3\nproperty double z\nproperty float32 x\nproperty int16 y\nelement face 1\nproperty uint8 red\nproperty list uint8 int32 vertex_index\nend_header\n0 0 0\n0 1e0 0\n0 0 1\n255 3 0 1 2\n",
          )
          let mesh : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "importReferenceMesh"),
            [
              merge([
                obj([]),
                source.val,
                obj([("text", reordered), ("units", v("mm"))]),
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
                sequence([v(1), v(0), v(0)]),
                sequence([v(0), v(1), v(0)]),
              ]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(mesh, "losses"), sequence([v("face colors")])],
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
          "PLY rejects unsupported encodings/elements/properties, malformed counts, records and geometry",
        ),
        v(fn() -> V {
          let invalid : V = sequence([
            v(""),
            call(text.val, "replace", [v("ascii"), v("binary_little_endian")]),
            call(text.val, "replace", [v("1.0"), v("2.0")]),
            call(text.val, "replace", [
              v("end_header"),
              v("element edge 1\nend_header"),
            ]),
            call(text.val, "replace", [
              v("property float nx"),
              v("property float intensity"),
            ]),
            call(text.val, "replace", [v("vertex 4"), v("vertex 40001")]),
            call(text.val, "replace", [v("vertex 4"), v("vertex 3")]),
            call(text.val, "replace", [v("face 4"), v("face 0")]),
            call(text.val, "replace", [
              v("property float x"),
              v("property float y"),
            ]),
            call(text.val, "replace", [
              v("property float x"),
              v("property float128 x"),
            ]),
            call(text.val, "replace", [v("list uchar int"), v("list float int")]),
            call(text.val, "replace", [v("end_header\n"), v("")]),
            call(text.val, "replace", [v("3 0 2 1"), v("4 0 2 1 3")]),
            call(text.val, "replace", [v("3 0 2 1"), v("3 0 2 4")]),
            call(text.val, "replace", [v("3 0 2 1"), v("3 -1 2 1")]),
            call(text.val, "replace", [v("3 0 2 1"), v("3 0 0 1")]),
            call(text.val, "replace", [v("3 0 2 1"), v("3 0 2 1.0")]),
            call(text.val, "replace", [v("2 0 0 0"), v("NaN 0 0 0")]),
            call(text.val, "replace", [v("2 0 0 0"), v("1e999 0 0 0")]),
            call(text.val, "replace", [v("2 0 0 0"), v("1e9 0 0 0")]),
            call(text.val, "replace", [v("2 0 0 0"), v("0 0 0 0")]),
            call(text.val, "replace", [v("255 0 0"), v("256 0 0")]),
            combine(text.val, v("3 0 1 2\n")),
            combine(text.val, v("é")),
            call(text.val, "slice", [v(0), v(-10.0)]),
          ])
          for bad in entries(invalid) {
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
                    [merge([obj([]), source.val, obj([("text", bad)])])],
                  )
                }),
                obj([("code", v("invalid-reference-mesh"))]),
              ],
            )
            |> ignore
          }
          for
            input in entries(
              sequence([
                merge([obj([]), source.val, obj([("units", undef())])]),
                merge([obj([]), source.val, obj([("units", v("constructor"))])]),
                merge([obj([]), source.val, obj([("data_base64", v("AAAA"))])]),
                merge([
                  obj([]),
                  source.val,
                  obj([("text", call(v(" "), "repeat", [v(400001)]))]),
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
                    [input],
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
          "PLY placement, section and portable layout retain exact original payload and reopen",
        ),
        v(fn() -> V {
          let edited : V = invoke(
            prop(prop(api_bindings, "dependency_9"), "transformReferenceMesh"),
            [
              merge([
                obj([]),
                source.val,
                obj([
                  (
                    "transform",
                    obj([
                      ("scale", v(2)),
                      ("translation_mm", sequence([v(10), v(0), v(0)])),
                    ]),
                  ),
                ]),
              ]),
            ],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(prop(edited, "bounds"), "min"), sequence([v(10), v(0), v(0)])],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(edited, "bounds"), "size"),
              sequence([v(40), v(60), v(80)]),
            ],
          )
          |> ignore
          let section : V = invoke(
            prop(prop(api_bindings, "dependency_10"), "sectionReferenceMesh"),
            [
              merge([
                obj([]),
                source.val,
                obj([
                  ("section", obj([("axis", v("z")), ("position_mm", v(20))])),
                ]),
              ]),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(section, "segment_count"),
            v(3),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(section, "source_sha256"),
            invoke(sha.val, [text.val]),
          ])
          |> ignore
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_11"), "composeReferenceLayout"),
            [layout.val],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(
                lookup(prop(prop(result_value, "layout"), "instances"), v(0)),
                "source",
              ),
              "text",
            ),
            text.val,
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(lookup(prop(result_value, "parts"), v(0)), "source_format"),
            v("ply"),
          ])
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
                    prop(prop(result_value, "exports"), "layout"),
                  ]),
                ],
              ),
              result_value,
            ],
          )
          |> ignore
          for format in entries(sequence([v("obj"), v("stl")])) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                invoke(coordinates.val, [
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
                invoke(coordinates.val, [result_value]),
              ],
            )
            |> ignore
          }
          undef()
        }),
      ])
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "documented PLY layout fixture embeds the exact standalone source and sections its placement",
        ),
        v(fn() -> V {
          promise(() => {
            let fixture : V = call(global_value("JSON"), "parse", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
                  make(global_value("URL"), [
                    v("../fixtures/reference-ply-layout.json"),
                    prop(prop(api_bindings, "meta"), "url"),
                  ]),
                  v("utf8"),
                ])
              }),
            ])
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(lookup(prop(fixture, "instances"), v(0)), "source"),
                    "text",
                  ),
                  text.val,
                ],
              )
            })
            |> ignore
            let result_value : V = @host.checked(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_12"),
                  "sectionReferenceLayout",
                ),
                [fixture, obj([("axis", v("z")), ("position_mm", v(40))])],
              )
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(result_value, "segment_count"), v(3)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    lookup(prop(result_value, "parts"), v(0)),
                    "source_sha256",
                  ),
                  invoke(sha.val, [text.val]),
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
          "real PLY CLI detects extension, applies placement, exports section and rejects overwrite",
        ),
        v(fn(_t : V) -> V {
          promise(() => {
            let dir : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_6"), "default"),
                  "join",
                  [
                    call(
                      prop(prop(api_bindings, "dependency_5"), "default"),
                      "tmpdir",
                      [],
                    ),
                    v("moonmold-ply-"),
                  ],
                ),
              ])
            })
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
                      sequence([v("--input")]),
                      sequence([prop(file.val, "pathname")]),
                      sequence([v("--units")]),
                      sequence([v("cm")]),
                      v(call(global_value("Array"), "from", [args])),
                    ]).cast(),
                  ),
                  obj([("encoding", v("utf8"))]),
                ],
              )
            })
            let mesh : V = @host.checked(() => invoke(run, [sequence([])]))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(mesh, "status"), v(0), prop(mesh, "stderr")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    call(global_value("JSON"), "parse", [prop(mesh, "stdout")]),
                    "source_format",
                  ),
                  v("ply"),
                ],
              )
            })
            |> ignore
            for format in entries(sequence([v("obj"), v("stl")])) {
              let target : V = @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_6"), "default"),
                  "join",
                  [dir, v("edited." + string(format))],
                )
              })
              let args : V = @host.checked(() => {
                sequence([
                  v("--input-format"),
                  v("ply"),
                  v("--format"),
                  format,
                  v("--output"),
                  target,
                  v("--transform"),
                  prop(
                    make(global_value("URL"), [
                      v("../fixtures/reference-placement.json"),
                      prop(prop(api_bindings, "meta"), "url"),
                    ]),
                    "pathname",
                  ),
                ])
              })
              let result_value : V = @host.checked(() => invoke(run, [args]))
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(result_value, "status"),
                    v(0),
                    prop(result_value, "stderr"),
                  ],
                )
              })
              |> ignore
              let output : V = wait(() => {
                invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
                  target,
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
                            ("text", output),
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
                  [prop(invoke(run, [args]), "status"), v(1)],
                )
              })
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  wait(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_1"), "readFile"),
                      [target, v("utf8")],
                    )
                  }),
                  output,
                ],
              )
              |> ignore
            }
            let section : V = @host.checked(() => {
              invoke(run, [
                sequence([
                  v("--section-axis"),
                  v("z"),
                  v("--section-position-mm"),
                  v("20"),
                  v("--format"),
                  v("svg"),
                ]),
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
          "real HTTP PLY import, transform, layout and section routes agree; rejects binary header with text body",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let dir : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_6"), "default"),
                  "join",
                  [
                    call(
                      prop(prop(api_bindings, "dependency_5"), "default"),
                      "tmpdir",
                      [],
                    ),
                    v("moonmold-ply-http-"),
                  ],
                ),
              ])
            })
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
            call(t, "after", [
              v(fn() -> V {
                promise(() => {
                  wait(() => {
                    make(global_value("Promise"), [
                      v(fn(resolve : V) -> V {
                        return call(server, "close", [resolve])
                      }),
                    ])
                  })
                  |> ignore
                  undef()
                })
              }),
            ])
            |> ignore
            let base : V = @host.checked(() => {
              v(
                "http://127.0.0.1:" +
                string(prop(call(server, "address", []), "port")),
              )
            })
            for
              element_7586 in entries(
                sequence([
                  sequence([
                    v("reference-mesh/import"),
                    source.val,
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "importReferenceMesh",
                    ),
                  ]),
                  sequence([
                    v("reference-mesh/transform"),
                    merge([
                      obj([]),
                      source.val,
                      obj([("transform", obj([("scale", v(2))]))]),
                    ]),
                    prop(
                      prop(api_bindings, "dependency_9"),
                      "transformReferenceMesh",
                    ),
                  ]),
                  sequence([
                    v("reference-mesh/section"),
                    merge([
                      obj([]),
                      source.val,
                      obj([
                        (
                          "section",
                          obj([("axis", v("z")), ("position_mm", v(20))]),
                        ),
                      ]),
                    ]),
                    prop(
                      prop(api_bindings, "dependency_10"),
                      "sectionReferenceMesh",
                    ),
                  ]),
                  sequence([
                    v("reference-layout/compose"),
                    layout.val,
                    prop(
                      prop(api_bindings, "dependency_11"),
                      "composeReferenceLayout",
                    ),
                  ]),
                ]),
              ) {
              let group_7586 : V = element_7586
              let route : V = opt(group_7586, "0")
              let input : V = opt(group_7586, "1")
              let compute : V = opt(group_7586, "2")
              let response : V = wait(() => {
                invoke(global_value("fetch"), [
                  v(string(base) + "/api/" + string(route)),
                  obj([
                    ("method", v("POST")),
                    ("headers", obj([("Content-Type", v("application/json"))])),
                    ("body", call(global_value("JSON"), "stringify", [input])),
                  ]),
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
                  invoke(compute, [input]),
                ],
              )
              |> ignore
            }
            let bad : V = wait(() => {
              invoke(global_value("fetch"), [
                v(string(base) + "/api/reference-mesh/import"),
                obj([
                  ("method", v("POST")),
                  (
                    "body",
                    call(global_value("JSON"), "stringify", [
                      merge([
                        obj([]),
                        source.val,
                        obj([
                          (
                            "text",
                            call(text.val, "replace", [
                              v("ascii"),
                              v("binary_big_endian"),
                            ]),
                          ),
                        ]),
                      ]),
                    ]),
                  ),
                ]),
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
                    v("accept=\".obj,.stl,.ply\""),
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
    ply_file.val = @host.checked(() => {
      obj([
        ("name", v("tetrahedron.PLY")),
        ("size", prop(text.val, "length")),
        (
          "arrayBuffer",
          v(fn() -> V {
            promise(() => {
              return @host.checked(() => {
                prop(
                  call(make(global_value("TextEncoder"), []), "encode", [
                    text.val,
                  ]),
                  "buffer",
                )
              })
            })
          }),
        ),
      ])
    })
    ({
      let arguments : FixedArray[V] = [
        v(
          "actual mesh controller imports PLY, edits from retained source, slices, resets and preserves good downloads after rejection",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = controller(
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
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
                      prop(api_bindings, "dependency_10"),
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
              put(invoke(el, [v("file")]), "files", sequence([ply_file.val]))
            })
            |> ignore
            @host.checked(() => put(invoke(el, [v("units")]), "value", v("cm")))
            |> ignore
            wait(() => {
              call(prop(invoke(el, [v("import-form")]), "handlers"), "submit", [
                event.val,
              ])
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                wait(() => call(ui, "download", [v("downloads")])),
                "source_format",
              ),
              v("ply"),
            ])
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(lookup(prop(ui, "calls"), v(0)), "data_base64"),
                  call(
                    call(global_value("Buffer"), "from", [text.val]),
                    "toString",
                    [v("base64")],
                  ),
                ],
              )
            })
            |> ignore
            @host.checked(() => put(invoke(el, [v("scale")]), "value", v("2")))
            |> ignore
            @host.checked(() => {
              call(prop(invoke(el, [v("edit-form")]), "handlers"), "submit", [
                event.val,
              ])
            })
            |> ignore
            wait(() => {
              make(global_value("Promise"), [
                v(fn(resolve : V) -> V {
                  return invoke(global_value("setImmediate"), [resolve])
                }),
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
            @host.checked(() => {
              put(invoke(el, [v("section-axis")]), "value", v("z"))
            })
            |> ignore
            @host.checked(() => {
              put(invoke(el, [v("section-position")]), "value", v("40"))
            })
            |> ignore
            wait(() => {
              call(
                prop(invoke(el, [v("section-form")]), "handlers"),
                "submit",
                [event.val],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                wait(() => call(ui, "download", [v("section-downloads")])),
                "segment_count",
              ),
              v(3),
            ])
            |> ignore
            let old : V = @host.checked(() => {
              prop(invoke(el, [v("downloads")]), "children")
            })
            @host.checked(() => {
              put(
                invoke(el, [v("file")]),
                "files",
                sequence([
                  merge([
                    obj([]),
                    ply_file.val,
                    obj([
                      (
                        "arrayBuffer",
                        v(fn() -> V {
                          promise(() => {
                            return @host.checked(() => {
                              prop(
                                call(
                                  make(global_value("TextEncoder"), []),
                                  "encode",
                                  [v("broken")],
                                ),
                                "buffer",
                              )
                            })
                          })
                        }),
                      ),
                    ]),
                  ]),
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
            @host.checked(() => {
              call(prop(invoke(el, [v("reset")]), "handlers"), "click", [])
            })
            |> ignore
            wait(() => {
              make(global_value("Promise"), [
                v(fn(resolve : V) -> V {
                  return invoke(global_value("setImmediate"), [resolve])
                }),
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
                  call(
                    call(global_value("Buffer"), "from", [text.val]),
                    "toString",
                    [v("base64")],
                  ),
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
          "actual layout controller adds PLY, places, saves embedded payload, reopens and retains downloads after bad input",
        ),
        v(fn() -> V {
          promise(() => {
            let ui : V = controller(
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
                  make(global_value("URL"), [
                    v("../ui/reference-layout/index.html"),
                    prop(prop(api_bindings, "meta"), "url"),
                  ]),
                  v("utf8"),
                ])
              }),
              v(fn(_url : V, input : V) -> V {
                return invoke(
                  prop(
                    prop(api_bindings, "dependency_11"),
                    "composeReferenceLayout",
                  ),
                  [input],
                )
              }),
            )
            let el : V = prop(ui, "element")
            @host.checked(() => {
              put(
                invoke(el, [v("mesh-file")]),
                "files",
                sequence([ply_file.val]),
              )
            })
            |> ignore
            @host.checked(() => {
              put(invoke(el, [v("source-units")]), "value", v("cm"))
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
                  lookup(
                    prop(
                      wait(() => call(ui, "download", [v("downloads")])),
                      "instances",
                    ),
                    v(0),
                  ),
                  "source",
                ),
                "data_base64",
              ),
              call(
                call(global_value("Buffer"), "from", [text.val]),
                "toString",
                [v("base64")],
              ),
            ])
            |> ignore
            @host.checked(() => put(invoke(el, [v("tx")]), "value", v("50")))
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
                  lookup(
                    prop(
                      prop(lookup(prop(saved, "instances"), v(0)), "transform"),
                      "translation_mm",
                    ),
                    v(0),
                  ),
                  v(50),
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
                invoke(el, [v("mesh-file")]),
                "files",
                sequence([
                  merge([
                    obj([]),
                    ply_file.val,
                    obj([
                      (
                        "arrayBuffer",
                        v(fn() -> V {
                          promise(() => {
                            return @host.checked(() => {
                              prop(
                                call(
                                  make(global_value("TextEncoder"), []),
                                  "encode",
                                  [
                                    call(text.val, "replace", [
                                      v("ascii"),
                                      v("binary_little_endian"),
                                    ]),
                                  ],
                                ),
                                "buffer",
                              )
                            })
                          })
                        }),
                      ),
                    ]),
                  ]),
                ]),
              )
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
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_7"), "default"), arguments)
      })
    })
    |> ignore
    obj([])
  })
}
