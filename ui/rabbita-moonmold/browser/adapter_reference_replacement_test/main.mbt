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
  accessor,
  merge,
  sequence,
  entries,
  spread,
  coalesce,
  default_value,
  wait,
  promise,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let fixture : Ref[V] = Ref(undef())

///|
let example : Ref[V] = Ref(undef())

///|
let revision_bytes : Ref[V] = Ref(undef())

///|
let source : Ref[V] = Ref(undef())

///|
let copy : Ref[V] = Ref(undef())

///|
let sha : Ref[V] = Ref(undef())

///|
let revise : Ref[V] = Ref(undef())

///|
let near : Ref[V] = Ref(undef())

///|
let part_vertices : Ref[V] = Ref(undef())

///|
let root : Ref[V] = Ref(undef())

///|
let workdir : Ref[V] = Ref(undef())

///|
let cli : Ref[V] = Ref(undef())

///|
let run : Ref[V] = Ref(undef())

///|
let args : Ref[V] = Ref(undef())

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
          invoke(fixture.val, [v("reference-replacement.layout.json")]),
          v("utf8"),
        ])
      }),
    ])
    revision_bytes.val = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
        invoke(fixture.val, [v("reference-revised-panel.obj")]),
      ])
    })
    source.val = @host.checked(() => {
      obj([
        ("input_format", v("obj")),
        ("units", v("cm")),
        ("name", v("reference-revised-panel.obj")),
        ("text", call(revision_bytes.val, "toString", [v("utf8")])),
      ])
    })
    copy.val = v(fn(value : V) -> V {
      return invoke(global_value("structuredClone"), [value])
    })
    sha.val = v(fn(value : V) -> V {
      return call(
        call(
          invoke(prop(prop(api_bindings, "dependency_3"), "createHash"), [
            v("sha256"),
          ]),
          "update",
          [value],
        ),
        "digest",
        [v("hex")],
      )
    })
    revise.val = v(fn(arg_0 : V) -> V {
      let overrides : V = default_value(arg_0, () => obj([]))
      return invoke(
        prop(prop(api_bindings, "dependency_8"), "replaceReferenceSources"),
        [
          merge([
            obj([
              ("layout", example.val),
              ("instance_ids", sequence([v("left"), v("right")])),
              ("source", source.val),
            ]),
            overrides,
            obj([]),
          ]),
        ],
      )
    })
    near.val = v(fn(actual : V, expected : V) -> V {
      return call(actual, "forEach", [
        v(fn(n : V, i : V) -> V {
          return call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "ok",
            [
              v(
                number(
                  call(global_value("Math"), "abs", [
                    v(number(n) - number(lookup(expected, i))),
                  ]),
                ) <
                1.0e-9,
              ),
              v(string(actual) + " != " + string(expected)),
            ],
          )
        }),
      ])
    })
    part_vertices.val = v(fn(result_value : V, id : V) -> V {
      let range : V = prop(
        call(prop(result_value, "parts"), "find", [
          v(fn(p : V) -> V { return v(same(prop(p, "id"), id)) }),
        ]),
        "vertex_range",
      )
      return call(prop(result_value, "vertices"), "slice", [
        prop(range, "start"),
        combine(prop(range, "start"), prop(range, "count")),
      ])
    })
    root.val = @host.checked(() => {
      coalesce(
        prop(
          prop(global_value("process"), "env"),
          "MOONMOLD_REPLACEMENT_TEST_ROOT",
        ),
        () => {
          call(prop(prop(api_bindings, "dependency_7"), "default"), "join", [
            invoke(prop(prop(api_bindings, "dependency_6"), "tmpdir"), []),
            v("moonmold-replacement-tests"),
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
        call(prop(prop(api_bindings, "dependency_7"), "default"), "join", [
          root.val,
          v("case-"),
        ]),
      ])
    })
    cli.val = @host.checked(() => {
      prop(
        make(global_value("URL"), [
          v("../bin/moonmold-reference-replace.mjs"),
          prop(prop(api_bindings, "meta"), "url"),
        ]),
        "pathname",
      )
    })
    run.val = v(fn(args : V) -> V {
      return invoke(prop(prop(api_bindings, "dependency_4"), "spawnSync"), [
        prop(global_value("process"), "execPath"),
        sequence(
          spread([
            sequence([cli.val]),
            v(call(global_value("Array"), "from", [args])),
          ]).cast(),
        ),
        obj([("encoding", v("utf8"))]),
      ])
    })
    args.val = @host.checked(() => {
      sequence([
        v("--input"),
        prop(
          invoke(fixture.val, [v("reference-replacement.layout.json")]),
          "pathname",
        ),
        v("--instances"),
        v("left,right"),
        v("--mesh"),
        prop(
          invoke(fixture.val, [v("reference-revised-panel.obj")]),
          "pathname",
        ),
        v("--units"),
        v("cm"),
      ])
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "explicit source revisions preserve placement recipes, ids, order and untouched shared source instances",
        ),
        v(fn() -> V {
          let original : V = invoke(copy.val, [example.val])
          let new_source : V = invoke(copy.val, [source.val])
          let before : V = invoke(
            prop(prop(api_bindings, "dependency_9"), "composeReferenceLayout"),
            [example.val],
          )
          let after : V = invoke(revise.val, [
            obj([("instance_ids", sequence([v("right"), v("left")]))]),
          ])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [example.val, original],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [source.val, new_source],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(prop(after, "layout"), "instances"), "map", [
                v(fn(p : V) -> V { return prop(p, "id") }),
              ]),
              sequence([v("left"), v("right"), v("untouched")]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(prop(after, "layout"), "instances"), "map", [
                v(fn(p : V) -> V { return prop(p, "transform") }),
              ]),
              call(prop(prop(before, "layout"), "instances"), "map", [
                v(fn(p : V) -> V { return prop(p, "transform") }),
              ]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              lookup(prop(prop(after, "layout"), "instances"), v(2)),
              lookup(prop(prop(before, "layout"), "instances"), v(2)),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(part_vertices.val, [after, v("untouched")]),
              invoke(part_vertices.val, [before, v("untouched")]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(
                lookup(prop(prop(after, "layout"), "instances"), v(0)),
                "source",
              ),
              "text",
            ),
            call(revision_bytes.val, "toString", [v("utf8")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(
                lookup(prop(prop(after, "layout"), "instances"), v(0)),
                "source",
              ),
              "part_ids",
            ),
            undef(),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(lookup(prop(after, "parts"), v(0)), "source_sha256"),
            invoke(sha.val, [revision_bytes.val]),
          ])
          |> ignore
          invoke(near.val, [
            prop(prop(lookup(prop(after, "parts"), v(0)), "bounds"), "min"),
            sequence([v(70), v(-60.0), v(5)]),
          ])
          |> ignore
          invoke(near.val, [
            prop(prop(lookup(prop(after, "parts"), v(0)), "bounds"), "max"),
            sequence([v(130), v(100), v(5)]),
          ])
          |> ignore
          invoke(near.val, [
            prop(prop(lookup(prop(after, "parts"), v(1)), "bounds"), "min"),
            sequence([v(-90.0), v(-5.0), v(2)]),
          ])
          |> ignore
          invoke(near.val, [
            prop(prop(lookup(prop(after, "parts"), v(1)), "bounds"), "max"),
            sequence([v(-50.0), v(10), v(2)]),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(after, "replacement"), "instance_ids"),
              sequence([v("left"), v("right")]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                prop(
                  lookup(prop(prop(after, "replacement"), "changes"), v(0)),
                  "before",
                ),
                "part_ids",
              ),
              sequence([v("object-1")]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(
                lookup(prop(prop(after, "replacement"), "changes"), v(0)),
                "after",
              ),
              "part_ids",
            ),
            undef(),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(after, "replacement"), "parent_layout_sha256"),
            prop(before, "layout_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(after, "replacement"), "parent_geometry_sha256"),
            prop(before, "geometry_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(after, "replacement"), "layout_sha256"),
            invoke(sha.val, [
              invoke(
                prop(prop(api_bindings, "dependency_13"), "canonicalJson"),
                [prop(after, "layout")],
              ),
            ]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(after, "replacement"), "geometry_sha256"),
            invoke(sha.val, [
              invoke(
                prop(prop(api_bindings, "dependency_13"), "canonicalJson"),
                [
                  obj([
                    ("units", v("mm")),
                    ("vertices", prop(after, "vertices")),
                    ("triangles", prop(after, "triangles")),
                  ]),
                ],
              ),
            ]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(after, "physical_authority"),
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
          "same bytes with explicit new units change geometry; comment-only source revisions change lineage alone",
        ),
        v(fn() -> V {
          let before : V = invoke(
            prop(prop(api_bindings, "dependency_9"), "composeReferenceLayout"),
            [example.val],
          )
          let comment_source : V = merge([
            obj([]),
            prop(lookup(prop(example.val, "instances"), v(0)), "source"),
            obj([
              (
                "text",
                combine(
                  prop(
                    prop(lookup(prop(example.val, "instances"), v(0)), "source"),
                    "text",
                  ),
                  v("# source revision only\n"),
                ),
              ),
            ]),
          ])
          let comments : V = invoke(revise.val, [
            obj([
              ("instance_ids", sequence([v("left")])),
              ("source", comment_source),
            ]),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(comments, "geometry_sha256"),
            prop(before, "geometry_sha256"),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [prop(comments, "layout_sha256"), prop(before, "layout_sha256")],
          )
          |> ignore
          let units : V = invoke(revise.val, [
            obj([
              ("instance_ids", sequence([v("left")])),
              (
                "source",
                merge([
                  obj([]),
                  prop(lookup(prop(example.val, "instances"), v(0)), "source"),
                  obj([("units", v("mm"))]),
                ]),
              ),
            ]),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(lookup(prop(units, "parts"), v(0)), "source_sha256"),
            prop(lookup(prop(before, "parts"), v(0)), "source_sha256"),
          ])
          |> ignore
          invoke(near.val, [
            prop(prop(lookup(prop(units, "parts"), v(0)), "bounds"), "size"),
            sequence([v(8), v(12), v(0)]),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [prop(units, "geometry_sha256"), prop(before, "geometry_sha256")],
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
          "new selections are explicit; origin changes are respected and grounding is recomputed",
        ),
        v(fn() -> V {
          promise(() => {
            let selected : V = {
              let arguments : FixedArray[V] = [
                obj([
                  ("instance_ids", sequence([v("right")])),
                  (
                    "source",
                    obj([
                      ("input_format", v("obj")),
                      ("units", v("cm")),
                      (
                        "text",
                        wait(() => {
                          invoke(
                            prop(prop(api_bindings, "dependency_2"), "readFile"),
                            [
                              invoke(fixture.val, [
                                v("reference-shelf-assembly.obj"),
                              ]),
                              v("utf8"),
                            ],
                          )
                        }),
                      ),
                      ("part_ids", sequence([v("object-2")])),
                    ]),
                  ),
                ]),
              ]
              @host.checked(() => invoke(revise.val, arguments))
            }
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(
                    prop(
                      lookup(prop(prop(selected, "layout"), "instances"), v(1)),
                      "source",
                    ),
                    "part_ids",
                  ),
                  sequence([v("object-2")]),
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
                      lookup(
                        prop(prop(selected, "replacement"), "changes"),
                        v(0),
                      ),
                      "after",
                    ),
                    "part_ids",
                  ),
                  sequence([v("object-2")]),
                ],
              )
            })
            |> ignore
            let moved_source : V = @host.checked(() => {
              merge([
                obj([]),
                source.val,
                obj([
                  (
                    "text",
                    call(
                      call(
                        call(
                          call(prop(source.val, "text"), "replace", [
                            v("v 0 0 0"),
                            v("v 10 0 0"),
                          ]),
                          "replace",
                          [v("v 8 0 0"), v("v 18 0 0")],
                        ),
                        "replace",
                        [v("v 8 3 0"), v("v 18 3 0")],
                      ),
                      "replace",
                      [v("v 0 3 0"), v("v 10 3 0")],
                    ),
                  ),
                ]),
              ])
            })
            let shifted : V = @host.checked(() => {
              invoke(revise.val, [obj([("source", moved_source)])])
            })
            @host.checked(() => {
              invoke(near.val, [
                prop(
                  prop(lookup(prop(shifted, "parts"), v(0)), "bounds"),
                  "min",
                ),
                sequence([v(70), v(-60.0), v(5)]),
              ])
            })
            |> ignore
            @host.checked(() => {
              invoke(near.val, [
                prop(
                  prop(lookup(prop(shifted, "parts"), v(1)), "bounds"),
                  "min",
                ),
                sequence([v(-140.0), v(-5.0), v(2)]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(prop(shifted, "replacement"), "semantics"),
                  make(global_value("RegExp"), [
                    v("center\\/ground is recomputed"),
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
        invoke(prop(prop(api_bindings, "dependency_1"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "binary STL and PLY and selected GLB nodes retain exact new source bytes",
        ),
        v(fn() -> V {
          promise(() => {
            for
              element_5895 in entries(
                sequence([
                  sequence([
                    v("reference-tetrahedron-binary.stl"),
                    v("stl"),
                    v("cm"),
                  ]),
                  sequence([
                    v("reference-tetrahedron-le.ply"),
                    v("ply"),
                    v("cm"),
                  ]),
                  sequence([v("reference-scene.glb"), v("glb"), v("m")]),
                ]),
              ) {
              let group_5895 : V = element_5895
              let file : V = opt(group_5895, "0")
              let format : V = opt(group_5895, "1")
              let units : V = opt(group_5895, "2")
              let bytes : V = wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  invoke(fixture.val, [file]),
                ])
              })
              let imported : V = @host.checked(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_12"),
                    "importReferenceMesh",
                  ),
                  [
                    obj([
                      ("input_format", format),
                      ("units", units),
                      ("data_base64", call(bytes, "toString", [v("base64")])),
                    ]),
                  ],
                )
              })
              let node_ids : V = if truthy(v(same(format, v("glb")))) {
                sequence([
                  prop(lookup(prop(imported, "glb_nodes"), v(0)), "node_index"),
                ])
              } else {
                undef()
              }
              let replacement : V = @host.checked(() => {
                merge([
                  obj([
                    ("input_format", format),
                    ("units", units),
                    ("data_base64", call(bytes, "toString", [v("base64")])),
                  ]),
                  if truthy(node_ids) {
                    obj([("node_ids", node_ids)])
                  } else {
                    obj([])
                  },
                  obj([]),
                ])
              })
              let after : V = @host.checked(() => {
                invoke(revise.val, [
                  obj([
                    ("instance_ids", sequence([v("left")])),
                    ("source", replacement),
                  ]),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(lookup(prop(after, "parts"), v(0)), "source_sha256"),
                    invoke(sha.val, [bytes]),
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
                        lookup(prop(prop(after, "layout"), "instances"), v(0)),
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
                    prop(
                      prop(
                        lookup(
                          prop(prop(after, "replacement"), "changes"),
                          v(0),
                        ),
                        "after",
                      ),
                      "node_ids",
                    ),
                    node_ids,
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
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_9"),
                          "composeReferenceLayout",
                        ),
                        [
                          call(global_value("JSON"), "parse", [
                            prop(prop(after, "exports"), "layout"),
                          ]),
                        ],
                      ),
                      "layout",
                    ),
                    prop(after, "layout"),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "deepEqual",
                  [
                    invoke(part_vertices.val, [after, v("right")]),
                    invoke(part_vertices.val, [
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_9"),
                          "composeReferenceLayout",
                        ),
                        [example.val],
                      ),
                      v("right"),
                    ]),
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
        invoke(prop(prop(api_bindings, "dependency_1"), "default"), arguments)
      })
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "save/reopen and regenerated OBJ/STL/drawing/GLB use revised geometry and stable identities",
        ),
        v(fn() -> V {
          let after : V = invoke(revise.val, [])
          let saved : V = call(global_value("JSON"), "parse", [
            prop(prop(after, "exports"), "layout"),
          ])
          let reopened : V = invoke(
            prop(prop(api_bindings, "dependency_9"), "composeReferenceLayout"),
            [saved],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(reopened, "layout"), prop(after, "layout")],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(reopened, "geometry_sha256"),
            prop(after, "geometry_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(reopened, "exports"), "obj"),
            prop(prop(after, "exports"), "obj"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(reopened, "exports"), "stl"),
            prop(prop(after, "exports"), "stl"),
          ])
          |> ignore
          let obj_value : V = invoke(
            prop(prop(api_bindings, "dependency_12"), "importReferenceMesh"),
            [
              obj([
                ("input_format", v("obj")),
                ("units", v("mm")),
                ("text", prop(prop(after, "exports"), "obj")),
              ]),
            ],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(obj_value, "vertices"), prop(after, "vertices")],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(obj_value, "triangles"), prop(after, "triangles")],
          )
          |> ignore
          let stl : V = invoke(
            prop(prop(api_bindings, "dependency_12"), "importReferenceMesh"),
            [
              obj([
                ("input_format", v("stl")),
                ("units", v("mm")),
                ("text", prop(prop(after, "exports"), "stl")),
              ]),
            ],
          )
          invoke(near.val, [
            prop(prop(stl, "bounds"), "min"),
            prop(prop(after, "bounds"), "min"),
          ])
          |> ignore
          invoke(near.val, [
            prop(prop(stl, "bounds"), "max"),
            prop(prop(after, "bounds"), "max"),
          ])
          |> ignore
          let drawing : V = invoke(
            prop(prop(api_bindings, "dependency_10"), "drawReferenceLayout"),
            [saved],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(drawing, "layout_sha256"),
            prop(after, "layout_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(drawing, "geometry_sha256"),
            prop(after, "geometry_sha256"),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [
              prop(prop(drawing, "exports"), "svg"),
              prop(
                prop(
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_10"),
                      "drawReferenceLayout",
                    ),
                    [example.val],
                  ),
                  "exports",
                ),
                "svg",
              ),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_10"),
                    "drawReferenceLayout",
                  ),
                  [prop(reopened, "layout")],
                ),
                "exports",
              ),
              "svg",
            ),
            prop(prop(drawing, "exports"), "svg"),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(
                prop(
                  prop(api_bindings, "dependency_11"),
                  "exportReferenceLayoutGlb",
                ),
                [saved],
              ),
              invoke(
                prop(
                  prop(api_bindings, "dependency_11"),
                  "exportReferenceLayoutGlb",
                ),
                [prop(reopened, "layout")],
              ),
            ],
          )
          |> ignore
          let glb : V = invoke(
            prop(prop(api_bindings, "dependency_12"), "importReferenceMesh"),
            [
              obj([
                ("input_format", v("glb")),
                ("units", v("m")),
                (
                  "data_base64",
                  call(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_11"),
                        "exportReferenceLayoutGlb",
                      ),
                      [saved],
                    ),
                    "toString",
                    [v("base64")],
                  ),
                ),
              ]),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(glb, "triangle_count"),
            prop(after, "triangle_count"),
          ])
          |> ignore
          call(prop(prop(glb, "bounds"), "min"), "forEach", [
            v(fn(n : V, i : V) -> V {
              return call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "ok",
                [
                  v(
                    number(
                      call(global_value("Math"), "abs", [
                        v(
                          number(n) -
                          number(lookup(prop(prop(after, "bounds"), "min"), i)),
                        ),
                      ]),
                    ) <
                    0.0001,
                  ),
                ],
              )
            }),
          ])
          |> ignore
          call(prop(prop(glb, "bounds"), "max"), "forEach", [
            v(fn(n : V, i : V) -> V {
              return call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "ok",
                [
                  v(
                    number(
                      call(global_value("Math"), "abs", [
                        v(
                          number(n) -
                          number(lookup(prop(prop(after, "bounds"), "max"), i)),
                        ),
                      ]),
                    ) <
                    0.0001,
                  ),
                ],
              )
            }),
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
          "invalid targets, units, selections, payloads and oversized resulting layout reject atomically",
        ),
        v(fn() -> V {
          let original : V = invoke(copy.val, [example.val])
          for
            instance_ids in entries(
              sequence([
                sequence([]),
                sequence([v("left"), v("left")]),
                sequence([v("missing")]),
                sequence([v("left"), v("missing")]),
                sequence([v(1)]),
                absent,
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(revise.val, [
                    obj([("instance_ids", instance_ids)]),
                  ])
                }),
                obj([("code", v("invalid-reference-replacement"))]),
              ],
            )
            |> ignore
          }
          for
            input in entries(
              sequence([
                absent,
                obj([]),
                obj([
                  ("layout", example.val),
                  ("instance_ids", sequence([v("left")])),
                  ("source", source.val),
                  ("url", v("file:///tmp/model")),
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
                      "replaceReferenceSources",
                    ),
                    [input],
                  )
                }),
              ],
            )
            |> ignore
          }
          for
            replacement in entries(
              sequence([
                absent,
                obj([]),
                merge([obj([]), source.val, obj([("units", v("guess"))])]),
                merge([obj([]), source.val, obj([("path", v("mesh.obj"))])]),
                merge([obj([]), source.val, obj([("text", v("broken"))])]),
                merge([
                  obj([]),
                  source.val,
                  obj([("part_ids", sequence([v("object-999")]))]),
                ]),
                merge([
                  obj([]),
                  source.val,
                  obj([("text", call(v("#"), "repeat", [v(400001)]))]),
                ]),
                merge([
                  obj([]),
                  source.val,
                  obj([
                    (
                      "text",
                      @host.combine(
                        @host.v(""),
                        @host.call(
                          @host.global_value("String"),
                          "fromCharCode",
                          [@host.v(55296)],
                        ),
                      ),
                    ),
                  ]),
                ]),
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(revise.val, [obj([("source", replacement)])])
                }),
              ],
            )
            |> ignore
          }
          let large : V = merge([
            obj([]),
            source.val,
            obj([
              (
                "text",
                combine(
                  combine(prop(source.val, "text"), v("#")),
                  call(v("x"), "repeat", [v(399000)]),
                ),
              ),
            ]),
          ])
          let many : V = merge([
            obj([]),
            example.val,
            obj([
              (
                "instances",
                call(global_value("Array"), "from", [
                  obj([("length", v(6))]),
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
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(revise.val, [
                obj([
                  ("layout", many),
                  (
                    "instance_ids",
                    call(prop(many, "instances"), "map", [
                      v(fn(i : V) -> V { return prop(i, "id") }),
                    ]),
                  ),
                  ("source", large),
                ]),
              ])
            }),
            make(global_value("RegExp"), [v("2000000"), v("")]),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [example.val, original],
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
          "CLI supports file and portable source revisions, exact outputs and exclusive creation",
        ),
        v(fn() -> V {
          promise(() => {
            let dir : V = wait(() => invoke(workdir.val, []))
            let result_value : V = @host.checked(() => {
              invoke(run.val, [args.val])
            })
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
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(result_value, "stdout"),
                  prop(prop(invoke(revise.val, []), "exports"), "layout"),
                ],
              )
            })
            |> ignore
            let output : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_7"), "default"),
                "join",
                [dir, v("revised.layout.json")],
              )
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    invoke(run.val, [
                      sequence(
                        spread([
                          v(call(global_value("Array"), "from", [args.val])),
                          sequence([v("--output")]),
                          sequence([output]),
                        ]).cast(),
                      ),
                    ]),
                    "status",
                  ),
                  v(0),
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
                    invoke(run.val, [
                      sequence(
                        spread([
                          v(call(global_value("Array"), "from", [args.val])),
                          sequence([v("--output")]),
                          sequence([output]),
                        ]).cast(),
                      ),
                    ]),
                    "status",
                  ),
                  v(1),
                ],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  output,
                  v("utf8"),
                ])
              }),
              prop(result_value, "stdout"),
            ])
            |> ignore
            for format in entries(sequence([v("json"), v("obj"), v("stl")])) {
              let result_value : V = @host.checked(() => {
                invoke(run.val, [
                  sequence(
                    spread([
                      v(call(global_value("Array"), "from", [args.val])),
                      sequence([v("--format")]),
                      sequence([format]),
                    ]).cast(),
                  ),
                ])
              })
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
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(result_value, "stdout"),
                    if truthy(v(same(format, v("json")))) {
                      combine(
                        call(global_value("JSON"), "stringify", [
                          invoke(revise.val, []),
                          absent,
                          v(2),
                        ]),
                        v("\n"),
                      )
                    } else {
                      lookup(prop(invoke(revise.val, []), "exports"), format)
                    },
                  ],
                )
              })
              |> ignore
            }
            let portable : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_7"), "default"),
                "join",
                [dir, v("source.json")],
              )
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                portable,
                call(global_value("JSON"), "stringify", [source.val]),
              ])
            })
            |> ignore
            let from_source : V = @host.checked(() => {
              invoke(run.val, [
                call(call(args.val, "slice", [v(0), v(4)]), "concat", [
                  sequence([v("--source"), portable]),
                ]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(from_source, "status"), v(0), prop(from_source, "stderr")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(from_source, "stdout"), prop(result_value, "stdout")],
              )
            })
            |> ignore
            let selected : V = @host.checked(() => {
              invoke(run.val, [
                sequence(
                  spread([
                    v(call(global_value("Array"), "from", [args.val])),
                    sequence([v("--parts")]),
                    sequence([v("object-1")]),
                  ]).cast(),
                ),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(selected, "status"), v(1)],
              )
            })
            |> ignore
            for
              extra in entries(
                sequence([
                  sequence([v("--format"), v("svg")]),
                  sequence([v("--input"), v("duplicate")]),
                  sequence([v("--url"), v("bad")]),
                  sequence([v("--units")]),
                  sequence([v("--source"), portable]),
                  sequence([v("--nodes"), v("-1")]),
                ]),
              ) {
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      invoke(run.val, [
                        sequence(
                          spread([
                            v(call(global_value("Array"), "from", [args.val])),
                            v(call(global_value("Array"), "from", [extra])),
                          ]).cast(),
                        ),
                      ]),
                      "status",
                    ),
                    v(1),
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
        invoke(prop(prop(api_bindings, "dependency_1"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "CLI rejects malformed UTF-8 and oversized files without creating output",
        ),
        v(fn() -> V {
          promise(() => {
            let dir : V = wait(() => invoke(workdir.val, []))
            for
              element_11264 in entries(
                sequence([
                  sequence([
                    v("bad.obj"),
                    call(global_value("Buffer"), "from", [sequence([v(255)])]),
                  ]),
                  sequence([
                    v("huge.obj"),
                    call(global_value("Buffer"), "alloc", [v(400001), v(35)]),
                  ]),
                ]),
              ) {
              let group_11264 : V = element_11264
              let name : V = opt(group_11264, "0")
              let bytes : V = opt(group_11264, "1")
              let file : V = @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_7"), "default"),
                  "join",
                  [dir, name],
                )
              })
              let output : V = @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_7"), "default"),
                  "join",
                  [dir, v(string(name) + ".out")],
                )
              })
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                  file, bytes,
                ])
              })
              |> ignore
              let result_value : V = @host.checked(() => {
                invoke(run.val, [
                  sequence(
                    spread([
                      v(
                        call(global_value("Array"), "from", [
                          call(args.val, "slice", [v(0), v(4)]),
                        ]),
                      ),
                      sequence([v("--mesh")]),
                      sequence([file]),
                      sequence([v("--units")]),
                      sequence([v("cm")]),
                      sequence([v("--output")]),
                      sequence([output]),
                    ]).cast(),
                  ),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(result_value, "status"), v(1)],
                )
              })
              |> ignore
              wait(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "rejects",
                  [
                    invoke(prop(prop(api_bindings, "dependency_2"), "access"), [
                      output,
                    ]),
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
        invoke(prop(prop(api_bindings, "dependency_1"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "real HTTP replacement and served production UI agree with CLI; invalid requests return 400",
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
            let send : V = v(fn(body : V) -> V {
              return invoke(global_value("fetch"), [
                v(string(base) + "/api/reference-layout/replace-source"),
                obj([("method", v("POST")), ("body", body)]),
              ])
            })
            let response : V = wait(() => {
              invoke(send, [
                call(global_value("JSON"), "stringify", [
                  obj([
                    ("layout", example.val),
                    ("instance_ids", sequence([v("left"), v("right")])),
                    ("source", source.val),
                  ]),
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
              [wait(() => call(response, "json", [])), invoke(revise.val, [])],
            )
            |> ignore
            for
              bad in entries(
                sequence([
                  v("{broken"),
                  v("{}"),
                  call(v(" "), "repeat", [v(3000001)]),
                  call(global_value("JSON"), "stringify", [
                    obj([
                      ("layout", example.val),
                      ("instance_ids", sequence([v("missing")])),
                      ("source", source.val),
                    ]),
                  ]),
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
                    v("Replace chosen sources"),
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
          "served UI replacement keeps applied transforms, clears old outputs, retains failures and ignores repeated submits",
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
            let mut mismatch : V = v(false)
            fn el(id : V) -> V {
              if truthy(v(!truthy(call(elements, "has", [id])))) {
                call(elements, "set", [
                  id,
                  accessor(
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
                        @host.wrap_method(fn(
                          receiver : V,
                          _args_list : V,
                        ) -> V {
                          put(receiver, "children", sequence([])) |> ignore
                          undef()
                        }),
                      ),
                      (
                        "append",
                        @host.wrap_method(fn(receiver : V, args_list : V) -> V {
                          let items : V = @host.call(args_list, "slice", [
                            @host.v(0),
                          ])
                          call(
                            prop(receiver, "children"),
                            "push",
                            spread([
                              v(call(global_value("Array"), "from", [items])),
                            ]).cast(),
                          )
                          |> ignore
                          undef()
                        }),
                      ),
                    ]),
                    "selectedOptions",
                    @host.wrap_method(fn(receiver : V, _args_list : V) -> V {
                      return call(prop(receiver, "children"), "filter", [
                        v(fn(c : V) -> V { return prop(c, "selected") }),
                      ])
                    }),
                  ),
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
            let file : V = @host.checked(() => {
              obj([
                ("name", v("reference-revised-panel.obj")),
                ("size", prop(revision_bytes.val, "length")),
                (
                  "arrayBuffer",
                  v(fn() -> V {
                    promise(() => {
                      return @host.checked(() => {
                        prop(
                          call(global_value("Uint8Array"), "from", [
                            revision_bytes.val,
                          ]),
                          "buffer",
                        )
                      })
                    })
                  }),
                ),
              ])
            })
            @host.checked(() => {
              put(el(v("replace-file")), "files", sequence([file]))
            })
            |> ignore
            @host.checked(() => put(el(v("replace-units")), "value", v("cm")))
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
                      (
                        "createTextNode",
                        v(fn(text : V) -> V {
                          return obj([("textContent", text)])
                        }),
                      ),
                    ]),
                  ),
                  ("Blob", global_value("Blob")),
                  ("TextDecoder", global_value("TextDecoder")),
                  (
                    "btoa",
                    v(fn(value : V) -> V {
                      return call(
                        call(global_value("Buffer"), "from", [
                          value,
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
                        if truthy(
                            @host.checked(() => {
                              call(url, "endsWith", [v("/replace-source")])
                            }),
                          ) {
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
                                      ("message", v("Replacement unavailable")),
                                    ])
                                  })
                                }),
                              ),
                            ])
                          }
                          let next : V = @host.checked(() => {
                            invoke(
                              prop(
                                prop(api_bindings, "dependency_8"),
                                "replaceReferenceSources",
                              ),
                              [input],
                            )
                          })
                          if truthy(mismatch) {
                            @host.checked(() => {
                              put(
                                prop(next, "replacement"),
                                "parent_layout_sha256",
                                call(v("0"), "repeat", [v(64)]),
                              )
                            })
                            |> ignore
                          }
                          return obj([
                            ("ok", v(true)),
                            (
                              "json",
                              v(fn() -> V { promise(() => { return next }) }),
                            ),
                          ])
                        }
                        if truthy(
                            @host.checked(() => {
                              call(url, "endsWith", [v("/drawing")])
                            }),
                          ) {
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
                                          prop(api_bindings, "dependency_10"),
                                          "drawReferenceLayout",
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
                                          prop(api_bindings, "dependency_11"),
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
                                        prop(api_bindings, "dependency_9"),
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
                  prop(prop(api_bindings, "dependency_5"), "runInNewContext"),
                  arguments,
                )
              })
            })
            |> ignore
            let event : V = obj([("preventDefault", v(fn() -> V { undef() }))])
            let mut submit : V = undef()
            submit = v(fn() -> V {
              return call(prop(el(v("replace-form")), "handlers"), "submit", [
                event,
              ])
            })
            wait(() => invoke(submit, [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(calls, "length"), v(0)],
              )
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
                [prop(el(v("replace-controls")), "disabled"), v(false)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(
                    prop(el(v("replace-targets")), "selectedOptions"),
                    "map",
                    [v(fn(c : V) -> V { return prop(c, "value") })],
                  ),
                  sequence([v("left")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                lookup(prop(el(v("replace-targets")), "children"), v(1)),
                "selected",
                v(true),
              )
            })
            |> ignore
            wait(() => {
              call(prop(el(v("drawing-export")), "handlers"), "click", [])
            })
            |> ignore
            wait(() => call(prop(el(v("glb-export")), "handlers"), "click", []))
            |> ignore
            let original_links : V = prop(el(v("downloads")), "children")
            let drawing_url : V = prop(
              lookup(prop(el(v("drawing-download")), "children"), v(0)),
              "href",
            )
            let glb_url : V = prop(
              lookup(prop(el(v("glb-download")), "children"), v(0)),
              "href",
            )
            for mode in entries(sequence([v("failure"), v("mismatch")])) {
              @host.checked(() => {
                fail = v(same(mode, v("failure")))
                fail
              })
              |> ignore
              @host.checked(() => {
                mismatch = v(same(mode, v("mismatch")))
                mismatch
              })
              |> ignore
              wait(() => invoke(submit, [])) |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(el(v("downloads")), "children"), original_links],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      lookup(prop(el(v("drawing-download")), "children"), v(0)),
                      "href",
                    ),
                    drawing_url,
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
                      v("Replacement unavailable|does not match"),
                      v(""),
                    ]),
                  ],
                )
              })
              |> ignore
            }
            @host.checked(() => {
              fail = v(false)
              fail
            })
            |> ignore
            @host.checked(() => {
              mismatch = v(false)
              mismatch
            })
            |> ignore
            @host.checked(() => put(el(v("tx")), "value", v("123"))) |> ignore
            @host.checked(() => call(prop(el(v("tx")), "handlers"), "input", []))
            |> ignore
            let count : V = prop(calls, "length")
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("replace-controls")), "disabled"), v(true)],
              )
            })
            |> ignore
            wait(() => invoke(submit, [])) |> ignore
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
              put(
                lookup(prop(el(v("replace-targets")), "children"), v(1)),
                "selected",
                v(true),
              )
            })
            |> ignore
            @host.checked(() => {
              hold = v(true)
              hold
            })
            |> ignore
            let pending : V = @host.checked(() => invoke(submit, []))
            wait(() => {
              make(global_value("Promise"), [
                v(fn(resolve : V) -> V {
                  return invoke(global_value("setImmediate"), [resolve])
                }),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("replace-controls")), "disabled"), v(true)],
              )
            })
            |> ignore
            let pending_count : V = prop(calls, "length")
            wait(() => invoke(submit, [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(calls, "length"), pending_count],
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
            let request : V = @host.checked(() => {
              prop(
                call(calls, "findLast", [
                  v(fn(c : V) -> V {
                    return call(prop(c, "url"), "endsWith", [
                      v("/replace-source"),
                    ])
                  }),
                ]),
                "input",
              )
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(request, "instance_ids"),
                  sequence([v("left"), v("right")]),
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
                      prop(
                        lookup(prop(prop(request, "layout"), "instances"), v(0)),
                        "transform",
                      ),
                      "translation_mm",
                    ),
                    v(0),
                  ),
                  v(123),
                ],
              )
            })
            |> ignore
            let saved_link : V = @host.checked(() => {
              call(prop(el(v("downloads")), "children"), "find", [
                v(fn(c : V) -> V {
                  return call(prop(c, "download"), "endsWith", [
                    v(".layout.json"),
                  ])
                }),
              ])
            })
            let saved : V = call(global_value("JSON"), "parse", [
              wait(() => {
                call(call(blobs, "get", [prop(saved_link, "href")]), "text", [])
              }),
            ])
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
                  v(123),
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
                    prop(lookup(prop(saved, "instances"), v(0)), "source"),
                    "text",
                  ),
                  prop(source.val, "text"),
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
                    prop(lookup(prop(saved, "instances"), v(1)), "source"),
                    "text",
                  ),
                  prop(source.val, "text"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(lookup(prop(saved, "instances"), v(2)), "source"),
                  prop(
                    lookup(
                      prop(
                        prop(
                          invoke(
                            prop(
                              prop(api_bindings, "dependency_9"),
                              "composeReferenceLayout",
                            ),
                            [example.val],
                          ),
                          "layout",
                        ),
                        "instances",
                      ),
                      v(2),
                    ),
                    "source",
                  ),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(prop(el(v("drawing-download")), "children"), "length"),
                  v(0),
                ],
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
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(revoked, "includes", [drawing_url]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(revoked, "includes", [glb_url]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("measure-a-instance")), "value"), v("")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("measure-a-vertex")), "value"), v("")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("replace-units")), "value"), v("")],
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
                    v("Replaced sources: left, right"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            let report : V = @host.checked(() => {
              call(prop(el(v("downloads")), "children"), "find", [
                v(fn(c : V) -> V {
                  return call(prop(c, "download"), "endsWith", [
                    v(".report.json"),
                  ])
                }),
              ])
            })
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                prop(
                  prop(
                    call(global_value("JSON"), "parse", [
                      wait(() => {
                        call(
                          call(blobs, "get", [prop(report, "href")]),
                          "text",
                          [],
                        )
                      }),
                    ]),
                    "replacement",
                  ),
                  "instance_ids",
                ),
                "length",
              ),
              v(2),
            ])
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
              call(prop(el(v("load-form")), "handlers"), "submit", [event])
            })
            |> ignore
            wait(() => {
              call(prop(el(v("drawing-export")), "handlers"), "click", [])
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => {
                call(
                  call(blobs, "get", [
                    prop(
                      lookup(prop(el(v("drawing-download")), "children"), v(0)),
                      "href",
                    ),
                  ]),
                  "text",
                  [],
                )
              }),
              prop(
                prop(
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_10"),
                      "drawReferenceLayout",
                    ),
                    [saved],
                  ),
                  "exports",
                ),
                "svg",
              ),
            ])
            |> ignore
            let last_good : V = prop(el(v("downloads")), "children")
            @host.checked(() => put(el(v("replace-units")), "value", v("cm")))
            |> ignore
            @host.checked(() => {
              put(
                el(v("replace-file")),
                "files",
                sequence([
                  merge([
                    obj([]),
                    file,
                    obj([
                      (
                        "arrayBuffer",
                        v(fn() -> V {
                          promise(() => {
                            return @host.checked(() => {
                              prop(
                                call(global_value("Uint8Array"), "from", [
                                  sequence([v(255)]),
                                ]),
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
            wait(() => invoke(submit, [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("downloads")), "children"), last_good],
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
                    v("encoded data|encoding"),
                    v("i"),
                  ]),
                ],
              )
            })
            |> ignore
            while truthy(
                    v(
                      same(
                        prop(el(v("replace-controls")), "disabled"),
                        v(false),
                      ),
                    ),
                  ) {
              wait(() => call(prop(el(v("remove")), "handlers"), "click", []))
              |> ignore
            }
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(prop(el(v("replace-targets")), "children"), "length"),
                  v(0),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("replace-controls")), "disabled"), v(true)],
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
