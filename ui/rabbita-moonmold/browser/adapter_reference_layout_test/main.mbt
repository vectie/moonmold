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
  then_value,
  wait,
  promise,
  wrap_async,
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
let sha : Ref[V] = Ref(undef())

///|
let close : Ref[V] = Ref(undef())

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
        invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
          invoke(fixture.val, [v("reference-layout.json")]),
          v("utf8"),
        ])
      }),
    ])
    copy.val = v(fn(value : V) -> V {
      return call(global_value("JSON"), "parse", [
        call(global_value("JSON"), "stringify", [value]),
      ])
    })
    sha.val = v(fn(bytes : V) -> V {
      return call(
        call(
          invoke(prop(prop(api_bindings, "dependency_3"), "createHash"), [
            v("sha256"),
          ]),
          "update",
          [bytes],
        ),
        "digest",
        [v("hex")],
      )
    })
    close.val = v(fn(a : V, b : V) -> V {
      return call(a, "forEach", [
        v(fn(value : V, i : V) -> V {
          return call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "ok",
            [
              v(
                number(
                  call(global_value("Math"), "abs", [
                    v(number(value) - number(lookup(b, i))),
                  ]),
                ) <
                1.0e-9,
              ),
              v(string(a) + " != " + string(b)),
            ],
          )
        }),
      ])
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_7"), "default"), [
        v(
          "compose original sources with mixed units, independent transforms, bounds and indexed parts",
        ),
        v(fn() -> V {
          let before : V = invoke(copy.val, [example.val])
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "composeReferenceLayout"),
            [example.val],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [example.val, before],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "physical_authority"),
            v(false),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "instance_count"),
            v(3),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "vertex_count"),
            v(9),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "triangle_count"),
            v(3),
          ])
          |> ignore
          invoke(close.val, [
            prop(prop(result_value, "bounds"), "min"),
            sequence([v(-22.0), v(-2.0e-16), v(0)]),
          ])
          |> ignore
          invoke(close.val, [
            prop(prop(result_value, "bounds"), "max"),
            sequence([v(35.4), v(45.4), v(6)]),
          ])
          |> ignore
          invoke(close.val, [
            prop(prop(result_value, "bounds"), "size"),
            sequence([v(57.4), v(45.4), v(6)]),
          ])
          |> ignore
          for
            element_1560 in entries(
              call(prop(example.val, "instances"), "entries", []),
            ) {
            let group_1560 : V = element_1560
            let index : V = opt(group_1560, "0")
            let item : V = opt(group_1560, "1")
            let mesh : V = invoke(
              prop(prop(api_bindings, "dependency_9"), "transformReferenceMesh"),
              [
                merge([
                  obj([]),
                  prop(item, "source"),
                  obj([("transform", prop(item, "transform"))]),
                ]),
              ],
            )
            let part : V = lookup(prop(result_value, "parts"), index)
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [prop(part, "bounds"), prop(mesh, "bounds")],
            )
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [prop(part, "source_bounds"), prop(mesh, "source_bounds")],
            )
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(part, "source_sha256"),
              prop(mesh, "source_sha256"),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(part, "source_units"),
              prop(prop(item, "source"), "units"),
            ])
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [prop(part, "transform"), prop(mesh, "transform")],
            )
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                call(prop(result_value, "vertices"), "slice", [
                  prop(prop(part, "vertex_range"), "start"),
                  combine(
                    prop(prop(part, "vertex_range"), "start"),
                    prop(prop(part, "vertex_range"), "count"),
                  ),
                ]),
                prop(mesh, "vertices"),
              ],
            )
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
              call(
                call(
                  call(prop(result_value, "triangles"), "slice", [
                    prop(prop(part, "triangle_range"), "start"),
                    combine(
                      prop(prop(part, "triangle_range"), "start"),
                      prop(prop(part, "triangle_range"), "count"),
                    ),
                  ]),
                  "flat",
                  [],
                ),
                "every",
                [
                  v(fn(i : V) -> V {
                    return then_value(
                      v(
                        number(i) >=
                        number(prop(prop(part, "vertex_range"), "start")),
                      ),
                      () => {
                        v(
                          number(i) <
                          number(
                            combine(
                              prop(prop(part, "vertex_range"), "start"),
                              prop(prop(part, "vertex_range"), "count"),
                            ),
                          ),
                        )
                      },
                    )
                  }),
                ],
              ),
            ])
            |> ignore
          }
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "layout_sha256"),
            invoke(sha.val, [
              invoke(
                prop(prop(api_bindings, "dependency_12"), "canonicalJson"),
                [prop(result_value, "layout")],
              ),
            ]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "geometry_sha256"),
            invoke(sha.val, [
              invoke(
                prop(prop(api_bindings, "dependency_12"), "canonicalJson"),
                [
                  obj([
                    ("units", v("mm")),
                    ("vertices", prop(result_value, "vertices")),
                    ("triangles", prop(result_value, "triangles")),
                  ]),
                ],
              ),
            ]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(result_value, "qualification"),
            make(global_value("RegExp"), [
              v("No welding, boolean union, collision"),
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
      invoke(prop(prop(api_bindings, "dependency_7"), "default"), [
        v(
          "save and reopen original bytes and normalized placements; moving one part preserves all others",
        ),
        v(fn() -> V {
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "composeReferenceLayout"),
            [example.val],
          )
          let saved : V = call(global_value("JSON"), "parse", [
            prop(prop(result_value, "exports"), "layout"),
          ])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(
                prop(
                  prop(api_bindings, "dependency_8"),
                  "composeReferenceLayout",
                ),
                [saved],
              ),
              result_value,
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(lookup(prop(saved, "instances"), v(0)), "source"), "text"),
            prop(
              prop(lookup(prop(example.val, "instances"), v(0)), "source"),
              "text",
            ),
          ])
          |> ignore
          let changed : V = invoke(copy.val, [saved])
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
          let edited : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "composeReferenceLayout"),
            [changed],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [prop(edited, "layout_sha256"), prop(result_value, "layout_sha256")],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [
              prop(edited, "geometry_sha256"),
              prop(result_value, "geometry_sha256"),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(edited, "vertices"), "slice", [v(0), v(3)]),
              call(prop(result_value, "vertices"), "slice", [v(0), v(3)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(edited, "vertices"), "slice", [v(6)]),
              call(prop(result_value, "vertices"), "slice", [v(6)]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(lookup(prop(edited, "parts"), v(1)), "source_sha256"),
            prop(lookup(prop(result_value, "parts"), v(1)), "source_sha256"),
          ])
          |> ignore
          put(
            lookup(prop(changed, "instances"), v(1)),
            "transform",
            prop(lookup(prop(saved, "instances"), v(1)), "transform"),
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(
                prop(
                  prop(api_bindings, "dependency_8"),
                  "composeReferenceLayout",
                ),
                [changed],
              ),
              result_value,
            ],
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
              v("# revised original\n"),
            ),
          )
          |> ignore
          let new_source : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "composeReferenceLayout"),
            [changed],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [
              prop(new_source, "layout_sha256"),
              prop(result_value, "layout_sha256"),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(new_source, "geometry_sha256"),
            prop(result_value, "geometry_sha256"),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [
              prop(lookup(prop(new_source, "parts"), v(0)), "source_sha256"),
              prop(lookup(prop(result_value, "parts"), v(0)), "source_sha256"),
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
          "coincident duplicates are concatenated without welding or boolean union; OBJ and STL round-trip",
        ),
        v(fn() -> V {
          let item : V = invoke(copy.val, [
            lookup(prop(example.val, "instances"), v(0)),
          ])
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "composeReferenceLayout"),
            [
              obj([
                (
                  "contract_id",
                  prop(prop(api_bindings, "dependency_8"), "LAYOUT_CONTRACT"),
                ),
                ("name", v("overlapping")),
                (
                  "instances",
                  sequence([
                    item,
                    merge([
                      obj([]),
                      invoke(copy.val, [item]),
                      obj([("id", v("duplicate"))]),
                    ]),
                  ]),
                ),
              ]),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "vertex_count"),
            v(6),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "triangle_count"),
            v(2),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(result_value, "triangles"),
              sequence([
                sequence([v(0), v(1), v(2)]),
                sequence([v(3), v(4), v(5)]),
              ]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(prop(result_value, "exports"), "obj"),
            make(global_value("RegExp"), [
              v("o base-triangle\\nf 1 2 3\\no duplicate\\nf 4 5 6"),
              v(""),
            ]),
          ])
          |> ignore
          let obj_value : V = invoke(
            prop(prop(api_bindings, "dependency_10"), "importReferenceMesh"),
            [
              obj([
                ("text", prop(prop(result_value, "exports"), "obj")),
                ("units", v("mm")),
              ]),
            ],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(obj_value, "vertices"), prop(result_value, "vertices")],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(obj_value, "triangles"), prop(result_value, "triangles")],
          )
          |> ignore
          let stl : V = invoke(
            prop(prop(api_bindings, "dependency_10"), "importReferenceMesh"),
            [
              obj([
                ("text", prop(prop(result_value, "exports"), "stl")),
                ("input_format", v("stl")),
                ("units", v("mm")),
              ]),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(stl, "triangle_count"),
            v(2),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(stl, "bounds"), prop(result_value, "bounds")],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "doesNotMatch",
            [
              prop(prop(result_value, "exports"), "stl"),
              make(global_value("RegExp"), [v("NaN|Infinity"), v("")]),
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
          "ASCII and binary STL preserve exact byte lineage and share composition with OBJ",
        ),
        v(fn() -> V {
          promise(() => {
            for
              file in entries(
                sequence([
                  v("reference-tetrahedron-ascii.stl"),
                  v("reference-tetrahedron-binary.stl"),
                ]),
              ) {
              let bytes : V = wait(() => {
                invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
                  invoke(fixture.val, [file]),
                ])
              })
              let input : V = @host.checked(() => {
                invoke(copy.val, [example.val])
              })
              @host.checked(() => {
                call(prop(input, "instances"), "push", [
                  obj([
                    ("id", v("stl-placement")),
                    (
                      "source",
                      obj([
                        ("input_format", v("stl")),
                        ("units", v("cm")),
                        ("data_base64", call(bytes, "toString", [v("base64")])),
                      ]),
                    ),
                    (
                      "transform",
                      obj([
                        ("translation_mm", sequence([v(-100.0), v(0), v(0)])),
                      ]),
                    ),
                  ]),
                ])
              })
              |> ignore
              let result_value : V = @host.checked(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_8"),
                    "composeReferenceLayout",
                  ),
                  [input],
                )
              })
              let part : V = @host.checked(() => {
                call(prop(result_value, "parts"), "at", [v(-1.0)])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(part, "source_sha256"), invoke(sha.val, [bytes])],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(part, "source_encoding"),
                    if truthy(call(file, "includes", [v("binary")])) {
                      v("binary")
                    } else {
                      v("ascii")
                    },
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "deepEqual",
                  [
                    prop(prop(part, "bounds"), "size"),
                    sequence([v(20), v(30), v(40)]),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "deepEqual",
                  [
                    prop(prop(part, "bounds"), "min"),
                    sequence([v(-100.0), v(0), v(0)]),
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
                      prop(
                        call(
                          prop(prop(result_value, "layout"), "instances"),
                          "at",
                          [v(-1.0)],
                        ),
                        "source",
                      ),
                      "data_base64",
                    ),
                    call(bytes, "toString", [v("base64")]),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "deepEqual",
                  [
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_8"),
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
              })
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
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_7"), "default"), [
        v(
          "source orphan vertices remain in displayed bounds and OBJ; STL loss is disclosed",
        ),
        v(fn() -> V {
          let input : V = invoke(copy.val, [example.val])
          put(
            input,
            "instances",
            sequence([lookup(prop(input, "instances"), v(0))]),
          )
          |> ignore
          put(
            prop(lookup(prop(input, "instances"), v(0)), "source"),
            "text",
            combine(
              prop(
                prop(lookup(prop(input, "instances"), v(0)), "source"),
                "text",
              ),
              v("v 100 100 100\n"),
            ),
          )
          |> ignore
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "composeReferenceLayout"),
            [input],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(result_value, "bounds"), "max"),
              sequence([v(100), v(100), v(100)]),
            ],
          )
          |> ignore
          let obj_value : V = invoke(
            prop(prop(api_bindings, "dependency_10"), "importReferenceMesh"),
            [
              obj([
                ("text", prop(prop(result_value, "exports"), "obj")),
                ("units", v("mm")),
              ]),
            ],
          )
          let stl : V = invoke(
            prop(prop(api_bindings, "dependency_10"), "importReferenceMesh"),
            [
              obj([
                ("text", prop(prop(result_value, "exports"), "stl")),
                ("input_format", v("stl")),
                ("units", v("mm")),
              ]),
            ],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(obj_value, "bounds"), prop(result_value, "bounds")],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(prop(stl, "bounds"), "max"), sequence([v(2), v(3), v(0)])],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(prop(result_value, "losses"), "some", [
              v(fn(loss : V) -> V {
                return call(loss, "includes", [v("unreferenced vertices")])
              }),
            ]),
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
          "bounded manifest rejects malformed identities, hidden source alternatives and invalid transforms",
        ),
        v(fn() -> V {
          for
            mutate in entries(
              sequence([
                v(fn(input : V) -> V {
                  return put(input, "contract_id", v("future"))
                }),
                v(fn(input : V) -> V {
                  return put(input, "name", v("../outside"))
                }),
                v(fn(input : V) -> V {
                  return put(input, "instances", sequence([]))
                }),
                v(fn(input : V) -> V {
                  return put(
                    lookup(prop(input, "instances"), v(1)),
                    "id",
                    prop(lookup(prop(input, "instances"), v(0)), "id"),
                  )
                }),
                v(fn(input : V) -> V {
                  return put(
                    lookup(prop(input, "instances"), v(0)),
                    "id",
                    v("<script>"),
                  )
                }),
                v(fn(input : V) -> V {
                  return put(
                    prop(lookup(prop(input, "instances"), v(0)), "source"),
                    "units",
                    undef(),
                  )
                }),
                v(fn(input : V) -> V {
                  return put(
                    prop(lookup(prop(input, "instances"), v(0)), "source"),
                    "input_format",
                    undef(),
                  )
                }),
                v(fn(input : V) -> V {
                  return put(
                    prop(lookup(prop(input, "instances"), v(0)), "source"),
                    "url",
                    v("https://example.com/model.obj"),
                  )
                }),
                v(fn(input : V) -> V {
                  return put(
                    prop(lookup(prop(input, "instances"), v(0)), "source"),
                    "path",
                    v("mesh.obj"),
                  )
                }),
                v(fn(input : V) -> V {
                  return put(
                    lookup(prop(input, "instances"), v(0)),
                    "transform",
                    obj([("scale", v(0))]),
                  )
                }),
                v(fn(input : V) -> V {
                  return put(
                    lookup(prop(input, "instances"), v(0)),
                    "transform",
                    absent,
                  )
                }),
                v(fn(input : V) -> V {
                  return put(
                    lookup(prop(input, "instances"), v(0)),
                    "transform",
                    obj([
                      (
                        "translation_mm",
                        sequence([v(0), v(0), global_value("Infinity")]),
                      ),
                    ]),
                  )
                }),
                v(fn(input : V) -> V {
                  return put(
                    lookup(prop(input, "instances"), v(0)),
                    "transform",
                    obj([("weld", v(true))]),
                  )
                }),
                v(fn(input : V) -> V {
                  return put(
                    lookup(prop(input, "instances"), v(0)),
                    "unexpected",
                    v(true),
                  )
                }),
                v(fn(input : V) -> V { return put(input, "extra", v(true)) }),
                v(fn(input : V) -> V {
                  return put(
                    prop(lookup(prop(input, "instances"), v(0)), "source"),
                    "data_base64",
                    v("AAAA"),
                  )
                }),
                v(fn(input : V) -> V {
                  return put(
                    prop(lookup(prop(input, "instances"), v(0)), "source"),
                    "text",
                    v("v 0 0 0"),
                  )
                }),
              ]),
            ) {
            let input : V = invoke(copy.val, [example.val])
            invoke(mutate, [input]) |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "composeReferenceLayout",
                    ),
                    [input],
                  )
                }),
                obj([("code", v("invalid-reference-layout"))]),
              ],
            )
            |> ignore
          }
          for
            input in entries(
              sequence([absent, sequence([]), obj([]), v("layout")]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "composeReferenceLayout",
                    ),
                    [input],
                  )
                }),
                obj([("code", v("invalid-reference-layout"))]),
              ],
            )
            |> ignore
          }
          let max : V = merge([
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
            prop(
              invoke(
                prop(
                  prop(api_bindings, "dependency_8"),
                  "composeReferenceLayout",
                ),
                [max],
              ),
              "instance_count",
            ),
            v(16),
          ])
          |> ignore
          call(prop(max, "instances"), "push", [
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
                  prop(api_bindings, "dependency_8"),
                  "composeReferenceLayout",
                ),
                [max],
              )
            }),
            make(global_value("RegExp"), [v("1 through 16"), v("")]),
          ])
          |> ignore
          let oversized : V = invoke(copy.val, [example.val])
          put(
            prop(lookup(prop(oversized, "instances"), v(0)), "source"),
            "text",
            call(v("x"), "repeat", [v(2000000)]),
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(
                  prop(api_bindings, "dependency_8"),
                  "composeReferenceLayout",
                ),
                [oversized],
              )
            }),
            make(global_value("RegExp"), [v("compact JSON bytes"), v("")]),
          ])
          |> ignore
          let many : V = combine(
            combine(
              v("v 0 0 0\nv 1 0 0\nv 0 1 0\n"),
              call(v("v 0 0 0\n"), "repeat", [v(20000)]),
            ),
            v("f 1 2 3\n"),
          )
          let dense : V = merge([
            obj([]),
            invoke(copy.val, [example.val]),
            obj([
              (
                "instances",
                call(sequence([v("a"), v("b")]), "map", [
                  v(fn(id : V) -> V {
                    return obj([
                      ("id", id),
                      (
                        "source",
                        obj([
                          ("input_format", v("obj")),
                          ("units", v("mm")),
                          ("text", many),
                        ]),
                      ),
                    ])
                  }),
                ]),
              ),
            ]),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(
                  prop(api_bindings, "dependency_8"),
                  "composeReferenceLayout",
                ),
                [dense],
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
          "CLI creates real layout, report, OBJ and STL files; reloads; rejects overwrite and bad flags",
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
                    v("moonmold-layout-cli-"),
                  ],
                ),
              ])
            })
            @host.checked(() => {
              call(t, "after", [
                v(fn() -> V {
                  return invoke(
                    prop(prop(api_bindings, "dependency_1"), "rm"),
                    [dir, obj([("recursive", v(true)), ("force", v(true))])],
                  )
                }),
              ])
            })
            |> ignore
            let cli : V = @host.checked(() => {
              prop(
                make(global_value("URL"), [
                  v("../bin/moonmold-reference-layout.mjs"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                "pathname",
              )
            })
            let result_value : V = @host.checked(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_8"),
                  "composeReferenceLayout",
                ),
                [example.val],
              )
            })
            let run : V = v(fn(args : V) -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_2"), "spawnSync"),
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
            for
              format in entries(
                sequence([v("json"), v("layout"), v("obj"), v("stl")]),
              ) {
              let file : V = @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_6"), "default"),
                  "join",
                  [dir, v("export." + string(format))],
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
                  format,
                  v("--output"),
                  file,
                ])
              })
              let command : V = @host.checked(() => invoke(run, [args]))
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(command, "status"), v(0), prop(command, "stderr")],
                )
              })
              |> ignore
              let bytes : V = wait(() => {
                invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
                  file,
                  v("utf8"),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    bytes,
                    if truthy(v(same(format, v("json")))) {
                      combine(
                        call(global_value("JSON"), "stringify", [
                          result_value,
                          absent,
                          v(2),
                        ]),
                        v("\n"),
                      )
                    } else {
                      lookup(prop(result_value, "exports"), format)
                    },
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
                      [file, v("utf8")],
                    )
                  }),
                  bytes,
                ],
              )
              |> ignore
              if truthy(v(same(format, v("layout")))) {
                let reopened : V = @host.checked(() => {
                  invoke(run, [sequence([v("--input"), file])])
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
                    "deepEqual",
                    [
                      call(global_value("JSON"), "parse", [
                        prop(reopened, "stdout"),
                      ]),
                      result_value,
                    ],
                  )
                })
                |> ignore
              }
            }
            for
              flags in entries(
                sequence([
                  sequence([]),
                  sequence([v("--unknown"), v("x")]),
                  sequence([v("--input")]),
                  sequence([
                    v("--input"),
                    prop(
                      invoke(fixture.val, [v("reference-layout.json")]),
                      "pathname",
                    ),
                    v("--format"),
                    v("svg"),
                  ]),
                  sequence([v("--input"), v("a"), v("--input"), v("b")]),
                ]),
              ) {
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(invoke(run, [flags]), "status"), v(1)],
                )
              })
              |> ignore
            }
            let bad : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_6"), "default"),
                "join",
                [dir, v("invalid.json")],
              )
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "writeFile"), [
                bad,
                v("{broken"),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(invoke(run, [sequence([v("--input"), bad])]), "status"),
                  v(1),
                ],
              )
            })
            |> ignore
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "writeFile"), [
                bad,
                call(v(" "), "repeat", [v(3000001)]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(invoke(run, [sequence([v("--input"), bad])]), "stderr"),
                  make(global_value("RegExp"), [v("exceeds 3000000"), v("")]),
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
          "real HTTP compose, edit, reopen and errors with served workbench syntax",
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
                    v("moonmold-layout-http-"),
                  ],
                ),
              ])
            })
            let server : V = @host.checked(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_11"),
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
                  wait(() => {
                    invoke(prop(prop(api_bindings, "dependency_1"), "rm"), [
                      dir,
                      obj([("recursive", v(true)), ("force", v(true))]),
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
            let send : V = v(fn(body : V) -> V {
              return invoke(global_value("fetch"), [
                combine(base, v("/api/reference-layout/compose")),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  ("body", call(global_value("JSON"), "stringify", [body])),
                ]),
              ])
            })
            let response : V = wait(() => invoke(send, [example.val]))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(response, "status"), v(200)],
              )
            })
            |> ignore
            let result_value : V = wait(() => call(response, "json", []))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  result_value,
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "composeReferenceLayout",
                    ),
                    [example.val],
                  ),
                ],
              )
            })
            |> ignore
            let changed : V = @host.checked(() => {
              invoke(copy.val, [prop(result_value, "layout")])
            })
            @host.checked(() => {
              put(
                prop(lookup(prop(changed, "instances"), v(0)), "transform"),
                "translation_mm",
                sequence([v(100), v(0), v(0)]),
              )
            })
            |> ignore
            let edit : V = wait(() => invoke(send, [changed]))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(edit, "status"), v(200)],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  prop(
                    lookup(
                      prop(wait(() => call(edit, "json", [])), "parts"),
                      v(0),
                    ),
                    "bounds",
                  ),
                  "min",
                ),
                sequence([v(100), v(0), v(0)]),
              ],
            )
            |> ignore
            let reopened : V = wait(() => {
              invoke(send, [
                call(global_value("JSON"), "parse", [
                  prop(prop(result_value, "exports"), "layout"),
                ]),
              ])
            })
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(reopened, "json", [])), result_value],
            )
            |> ignore
            @host.checked(() => {
              put(
                prop(lookup(prop(changed, "instances"), v(0)), "source"),
                "units",
                v("unknown"),
              )
            })
            |> ignore
            let bad : V = wait(() => invoke(send, [changed]))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(bad, "status"), v(400)],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(wait(() => call(bad, "json", [])), "code"),
              v("invalid-reference-layout"),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                wait(() => {
                  invoke(send, [
                    merge([
                      obj([]),
                      example.val,
                      obj([("instances", sequence([]))]),
                    ]),
                  ])
                }),
                "status",
              ),
              v(400),
            ])
            |> ignore
            let large : V = wait(() => {
              invoke(global_value("fetch"), [
                combine(base, v("/api/reference-layout/compose")),
                obj([
                  ("method", v("POST")),
                  ("body", call(v(" "), "repeat", [v(3000001)])),
                ]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(large, "status"), v(400)],
              )
            })
            |> ignore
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
            for
              marker in entries(
                sequence([
                  v("Save editable layout"),
                  v("Duplicate selected"),
                  v("Remove selected"),
                  v("/api/reference-layout/compose"),
                ]),
              ) {
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "ok",
                  [call(html, "includes", [marker])],
                )
              })
              |> ignore
            }
            call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
              {
                let pending_item = call(
                  wait(() => {
                    invoke(global_value("fetch"), [
                      combine(base, v("/reference-mesh")),
                    ])
                  }),
                  "text",
                  [],
                )
                wait(() => pending_item)
              },
              make(global_value("RegExp"), [
                v("href=\"\\/reference-layout\""),
                v(""),
              ]),
            ])
            |> ignore
            let syntax : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "spawnSync"), [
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
        invoke(prop(prop(api_bindings, "dependency_7"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "served UI adds, edits, duplicates, reloads and removes while retaining good outputs on failure",
        ),
        v(fn() -> V {
          promise(() => {
            let html : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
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
            })
            |> ignore
            @host.checked(() => put(element(v("preview")), "width", v(1000)))
            |> ignore
            @host.checked(() => put(element(v("preview")), "height", v(400)))
            |> ignore
            @host.checked(() => put(element(v("yaw")), "value", v("35")))
            |> ignore
            @host.checked(() => put(element(v("pitch")), "value", v("25")))
            |> ignore
            @host.checked(() => {
              put(element(v("source-units")), "value", v("mm"))
            })
            |> ignore
            @host.checked(() => {
              put(
                element(v("mesh-file")),
                "files",
                sequence([
                  obj([
                    ("name", v("sample.obj")),
                    ("size", v(100)),
                    (
                      "text",
                      v(fn() -> V {
                        promise(() => {
                          return prop(
                            prop(
                              lookup(prop(example.val, "instances"), v(0)),
                              "source",
                            ),
                            "text",
                          )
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
                      ("getElementById", v(element)),
                      ("createElement", v(fn() -> V { return obj([]) })),
                    ]),
                  ),
                  ("Blob", global_value("Blob")),
                  ("Uint8Array", global_value("Uint8Array")),
                  (
                    "btoa",
                    v(fn(bytes : V) -> V {
                      return call(
                        call(global_value("Buffer"), "from", [
                          bytes,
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
                        @host.checked(() => {
                          call(calls, "push", [
                            obj([
                              ("url", url),
                              (
                                "body",
                                call(global_value("JSON"), "parse", [
                                  prop(options, "body"),
                                ]),
                              ),
                            ]),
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
                                    ("message", v("synthetic failure")),
                                  ])
                                })
                              }),
                            ),
                          ])
                        }
                        let attempted = wrap_async(() => {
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
                                        [
                                          call(global_value("JSON"), "parse", [
                                            prop(options, "body"),
                                          ]),
                                        ],
                                      )
                                    })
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
                                    return obj([
                                      ("message", prop(error_value, "message")),
                                    ])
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
            let saved : V = v(fn() -> V {
              promise(() => {
                return call(global_value("JSON"), "parse", [
                  wait(() => {
                    call(
                      call(blobs, "get", [
                        prop(
                          lookup(
                            prop(element(v("downloads")), "children"),
                            v(0),
                          ),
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
              call(prop(element(v("add-form")), "handlers"), "submit", [event])
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(prop(wait(() => invoke(saved, [])), "instances"), "length"),
              v(1),
            ])
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(element(v("edit-controls")), "disabled"), v(false)],
              )
            })
            |> ignore
            @host.checked(() => put(element(v("tx")), "value", v("30")))
            |> ignore
            @host.checked(() => put(element(v("scale")), "value", v("2")))
            |> ignore
            wait(() => {
              call(prop(element(v("edit-form")), "handlers"), "submit", [event])
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  prop(
                    lookup(
                      prop(wait(() => invoke(saved, [])), "instances"),
                      v(0),
                    ),
                    "transform",
                  ),
                  "translation_mm",
                ),
                sequence([v(30), v(0), v(0)]),
              ],
            )
            |> ignore
            wait(() => {
              call(prop(element(v("duplicate")), "handlers"), "click", [])
            })
            |> ignore
            let duplicated : V = wait(() => invoke(saved, []))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(duplicated, "instances"), "length"), v(2)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(lookup(prop(duplicated, "instances"), v(1)), "id"),
                  v("reference-2"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(lookup(prop(duplicated, "instances"), v(0)), "transform"),
                  prop(lookup(prop(duplicated, "instances"), v(1)), "transform"),
                ],
              )
            })
            |> ignore
            @host.checked(() => put(element(v("tx")), "value", v("70")))
            |> ignore
            wait(() => {
              call(prop(element(v("edit-form")), "handlers"), "submit", [event])
            })
            |> ignore
            let moved : V = wait(() => invoke(saved, []))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  lookup(
                    prop(
                      prop(lookup(prop(moved, "instances"), v(0)), "transform"),
                      "translation_mm",
                    ),
                    v(0),
                  ),
                  v(30),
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
                      prop(lookup(prop(moved, "instances"), v(1)), "transform"),
                      "translation_mm",
                    ),
                    v(0),
                  ),
                  v(70),
                ],
              )
            })
            |> ignore
            let old_url : V = prop(
              lookup(prop(element(v("downloads")), "children"), v(0)),
              "href",
            )
            @host.checked(() => {
              fail = v(true)
              fail
            })
            |> ignore
            @host.checked(() => put(element(v("tx")), "value", v("90")))
            |> ignore
            wait(() => {
              call(prop(element(v("edit-form")), "handlers"), "submit", [event])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    lookup(prop(element(v("downloads")), "children"), v(0)),
                    "href",
                  ),
                  old_url,
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(element(v("status")), "textContent"),
                  make(global_value("RegExp"), [v("unchanged"), v("")]),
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
              call(prop(element(v("edit-form")), "handlers"), "submit", [event])
            })
            let count : V = prop(calls, "length")
            wait(() => {
              call(prop(element(v("duplicate")), "handlers"), "click", [])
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
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(element(v("load-controls")), "disabled"), v(true)],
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
                call(revoked, "includes", [old_url]),
              ])
            })
            |> ignore
            @host.checked(() => {
              put(element(v("selected")), "value", v("reference-1"))
            })
            |> ignore
            @host.checked(() => {
              call(prop(element(v("selected")), "handlers"), "change", [])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(element(v("tx")), "value"), v("30")],
              )
            })
            |> ignore
            wait(() => call(prop(element(v("reset")), "handlers"), "click", []))
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                prop(
                  lookup(prop(wait(() => invoke(saved, [])), "instances"), v(0)),
                  "transform",
                ),
                "scale",
              ),
              v(1),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              lookup(
                prop(
                  prop(
                    lookup(
                      prop(wait(() => invoke(saved, [])), "instances"),
                      v(1),
                    ),
                    "transform",
                  ),
                  "translation_mm",
                ),
                v(0),
              ),
              v(90),
            ])
            |> ignore
            @host.checked(() => {
              put(
                element(v("layout-file")),
                "files",
                sequence([
                  obj([
                    ("size", v(1000)),
                    (
                      "text",
                      v(fn() -> V {
                        promise(() => {
                          return @host.checked(() => {
                            call(global_value("JSON"), "stringify", [moved])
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
              call(prop(element(v("load-form")), "handlers"), "submit", [event])
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => invoke(saved, [])), moved],
            )
            |> ignore
            @host.checked(() => {
              put(
                element(v("layout-file")),
                "files",
                sequence([
                  obj([
                    ("size", v(6)),
                    (
                      "text",
                      v(fn() -> V { promise(() => { return v("broken") }) }),
                    ),
                  ]),
                ]),
              )
            })
            |> ignore
            wait(() => {
              call(prop(element(v("load-form")), "handlers"), "submit", [event])
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => invoke(saved, [])), moved],
            )
            |> ignore
            wait(() => call(prop(element(v("remove")), "handlers"), "click", []))
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(prop(wait(() => invoke(saved, [])), "instances"), "length"),
              v(1),
            ])
            |> ignore
            wait(() => call(prop(element(v("remove")), "handlers"), "click", []))
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(prop(element(v("downloads")), "children"), "length"),
                  v(0),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(element(v("edit-controls")), "disabled"), v(true)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(element(v("status")), "textContent"),
                  make(global_value("RegExp"), [v("empty"), v("")]),
                ],
              )
            })
            |> ignore
            let binary : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
                invoke(fixture.val, [v("reference-tetrahedron-binary.stl")]),
              ])
            })
            @host.checked(() => {
              put(
                element(v("mesh-file")),
                "files",
                sequence([
                  obj([
                    ("name", v("binary.stl")),
                    ("size", prop(binary, "length")),
                    (
                      "arrayBuffer",
                      v(fn() -> V { promise(() => { return binary }) }),
                    ),
                  ]),
                ]),
              )
            })
            |> ignore
            @host.checked(() => {
              put(element(v("source-units")), "value", v("cm"))
            })
            |> ignore
            wait(() => {
              call(prop(element(v("add-form")), "handlers"), "submit", [event])
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                prop(
                  lookup(prop(wait(() => invoke(saved, [])), "instances"), v(0)),
                  "source",
                ),
                "data_base64",
              ),
              call(binary, "toString", [v("base64")]),
            ])
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(element(v("part-status")), "textContent"),
                  make(global_value("RegExp"), [
                    v("STL \\(binary\\).*cm"),
                    v(""),
                  ]),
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
