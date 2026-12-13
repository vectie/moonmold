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
  without,
  merge,
  sequence,
  entries,
  spread,
  coalesce,
  default_value,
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
let unxml : Ref[V] = Ref(undef())

///|
let metadata : Ref[V] = Ref(undef())

///|
let near : Ref[V] = Ref(undef())

///|
let paths : Ref[V] = Ref(undef())

///|
fn verify_drawing(layout : V) -> V {
  let composition : V = invoke(
    prop(prop(api_bindings, "dependency_8"), "composeReferenceLayout"),
    [layout],
  )
  let drawing : V = invoke(
    prop(prop(api_bindings, "dependency_7"), "drawReferenceLayout"),
    [layout],
  )
  let group_1814 : V = drawing
  let exports : V = prop(group_1814, "exports")
  let report : V = without(group_1814, ["exports"])
  call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
    invoke(metadata.val, [prop(exports, "svg")]),
    report,
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    prop(drawing, "layout_sha256"),
    prop(composition, "layout_sha256"),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    prop(drawing, "geometry_sha256"),
    prop(composition, "geometry_sha256"),
  ])
  |> ignore
  let parsed : V = invoke(paths.val, [prop(exports, "svg")])
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    prop(parsed, "length"),
    v(3.0 * scalar(prop(composition, "parts"), "length")),
  ])
  |> ignore
  call(prop(drawing, "views"), "forEach", [
    v(fn(view : V, v_value : V) -> V {
      let axes : V = call(prop(view, "projected_axes"), "map", [
        v(fn(a : V) -> V {
          return call(sequence([v("x"), v("y"), v("z")]), "indexOf", [a])
        }),
      ])
      call(prop(composition, "parts"), "forEach", [
        v(fn(part : V, p : V) -> V {
          let seen : V = make(global_value("Set"), [])
          let expected : V = sequence([])
          for
            face in entries(
              call(prop(composition, "triangles"), "slice", [
                prop(prop(part, "triangle_range"), "start"),
                combine(
                  prop(prop(part, "triangle_range"), "start"),
                  prop(prop(part, "triangle_range"), "count"),
                ),
              ]),
            ) {
            for i = v(0); truthy(v(number(i) < 3.0)); i = v(number(i) + 1.0) {
              let indices : V = sequence([
                lookup(face, i),
                lookup(face, v(number(combine(i, v(1))).mod(3.0))),
              ])
              let key : V = call(
                call(
                  sequence(
                    spread([v(call(global_value("Array"), "from", [indices]))]).cast(),
                  ),
                  "sort",
                  [v(fn(a : V, b : V) -> V { return v(number(a) - number(b)) })],
                ),
                "join",
                [v(":")],
              )
              if truthy(v(!truthy(call(seen, "has", [key])))) {
                call(seen, "add", [key]) |> ignore
                call(expected, "push", [indices]) |> ignore
              }
            }
          }
          let observed : V = lookup(
            parsed,
            combine(
              v(number(v_value) * scalar(prop(composition, "parts"), "length")),
              p,
            ),
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(observed, "count"),
            prop(expected, "length"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(observed, "edges"), "length"),
            prop(expected, "length"),
          ])
          |> ignore
          call(expected, "forEach", [
            v(fn(edge : V, e : V) -> V {
              return call(edge, "forEach", [
                v(fn(index : V, end : V) -> V {
                  let point : V = lookup(prop(composition, "vertices"), index)
                  invoke(near.val, [
                    lookup(
                      lookup(lookup(prop(observed, "edges"), e), end),
                      v(0),
                    ),
                    combine(
                      lookup(prop(view, "sheet_center"), v(0)),
                      v(
                        (
                          number(lookup(point, lookup(axes, v(0)))) -
                          number(lookup(prop(view, "center_uv_mm"), v(0)))
                        ) *
                        number(prop(view, "sheet_units_per_mm")),
                      ),
                    ),
                  ])
                  |> ignore
                  invoke(near.val, [
                    lookup(
                      lookup(lookup(prop(observed, "edges"), e), end),
                      v(1),
                    ),
                    v(
                      number(lookup(prop(view, "sheet_center"), v(1))) -
                      (
                        number(lookup(point, lookup(axes, v(1)))) -
                        number(lookup(prop(view, "center_uv_mm"), v(1)))
                      ) *
                      number(prop(view, "sheet_units_per_mm")),
                    ),
                  ])
                  |> ignore
                  undef()
                }),
              ])
            }),
          ])
          |> ignore
          undef()
        }),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  return drawing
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
          invoke(fixture.val, [v("reference-drawing.layout.json")]),
          v("utf8"),
        ])
      }),
    ])
    copy.val = v(fn(value : V) -> V {
      return invoke(global_value("structuredClone"), [value])
    })
    test_root.val = @host.checked(() => {
      coalesce(
        prop(prop(global_value("process"), "env"), "MOONMOLD_DRAWING_TEST_ROOT"),
        () => {
          call(prop(prop(api_bindings, "dependency_6"), "default"), "join", [
            invoke(prop(prop(api_bindings, "dependency_5"), "tmpdir"), []),
            v("moonmold-drawing-tests"),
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
    unxml.val = v(fn(text : V) -> V {
      return call(
        call(
          call(
            call(
              call(text, "replaceAll", [v("&quot;"), v("\"")]),
              "replaceAll",
              [v("&apos;"), v("'")],
            ),
            "replaceAll",
            [v("&gt;"), v(">")],
          ),
          "replaceAll",
          [v("&lt;"), v("<")],
        ),
        "replaceAll",
        [v("&amp;"), v("&")],
      )
    })
    metadata.val = v(fn(svg : V) -> V {
      return call(global_value("JSON"), "parse", [
        invoke(unxml.val, [
          lookup(
            call(svg, "match", [
              make(global_value("RegExp"), [
                v("<metadata>([\\s\\S]*?)<\\/metadata>"),
                v(""),
              ]),
            ]),
            v(1),
          ),
        ]),
      ])
    })
    near.val = v(fn(a : V, b : V, arg_2 : V) -> V {
      let tolerance : V = default_value(arg_2, () => v(0.000001))
      return call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        v(
          number(call(global_value("Math"), "abs", [v(number(a) - number(b))])) <=
          number(tolerance),
        ),
        v(string(a) + " should be near " + string(b)),
      ])
    })
    paths.val = v(fn(svg : V) -> V {
      return call(
        sequence(
          spread([
            v(
              call(global_value("Array"), "from", [
                call(svg, "matchAll", [
                  make(global_value("RegExp"), [
                    v("<path data-edge-count=\"(\\d+)\" d=\"([^\"]*)\""),
                    v("g"),
                  ]),
                ]),
              ]),
            ),
          ]).cast(),
        ),
        "map",
        [
          v(fn(match_value : V) -> V {
            return obj([
              (
                "count",
                invoke(global_value("Number"), [lookup(match_value, v(1))]),
              ),
              (
                "edges",
                call(
                  sequence(
                    spread([
                      v(
                        call(global_value("Array"), "from", [
                          call(lookup(match_value, v(2)), "matchAll", [
                            make(global_value("RegExp"), [
                              v("M([^L]+)L([^M]+)"),
                              v("g"),
                            ]),
                          ]),
                        ]),
                      ),
                    ]).cast(),
                  ),
                  "map",
                  [
                    v(fn(m : V) -> V {
                      return sequence([
                        call(call(lookup(m, v(1)), "split", [v(" ")]), "map", [
                          global_value("Number"),
                        ]),
                        call(call(lookup(m, v(2)), "split", [v(" ")]), "map", [
                          global_value("Number"),
                        ]),
                      ])
                    }),
                  ],
                ),
              ),
            ])
          }),
        ],
      )
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "three-view sheet uses literal mixed-unit placed dimensions and one common scale",
        ),
        v(fn() -> V {
          let original : V = invoke(copy.val, [example.val])
          let drawing : V = verify_drawing(example.val)
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [example.val, original],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(drawing, "bounds"),
              obj([
                ("min", sequence([v(0), v(0), v(0)])),
                ("max", sequence([v(120), v(80), v(27)])),
                ("size", sequence([v(120), v(80), v(27)])),
              ]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(drawing, "views"), "map", [
                v(fn(v_value : V) -> V {
                  return prop(v_value, "projected_axes")
                }),
              ]),
              sequence([
                sequence([v("x"), v("y")]),
                sequence([v("x"), v("z")]),
                sequence([v("y"), v("z")]),
              ]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              make(global_value("Set"), [
                call(prop(drawing, "views"), "map", [
                  v(fn(v_value : V) -> V {
                    return prop(v_value, "sheet_units_per_mm")
                  }),
                ]),
              ]),
              "size",
            ),
            v(1),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(
                prop(
                  prop(lookup(prop(drawing, "parts"), v(1)), "bounds"),
                  "size",
                ),
                "map",
                [
                  v(fn(n : V) -> V {
                    return call(global_value("Math"), "round", [n])
                  }),
                ],
              ),
              sequence([v(40), v(60), v(15)]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(prop(drawing, "exports"), "svg"),
            make(global_value("RegExp"), [v("X span 120 mm"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(prop(drawing, "exports"), "svg"),
            make(global_value("RegExp"), [v("Y span 80 mm"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(prop(drawing, "exports"), "svg"),
            make(global_value("RegExp"), [v("Z span 27 mm"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(drawing, "physical_authority"),
            v(false),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(drawing, "backend"),
            make(global_value("RegExp"), [v("no Blender"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(prop(drawing, "exports"), "svg"),
            make(global_value("RegExp"), [
              v("NOT a print-scale template"),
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
        v(
          "adjacent triangles share index edges, distinct coincident instances remain distinct",
        ),
        v(fn() -> V {
          let source : V = obj([
            ("input_format", v("obj")),
            ("units", v("mm")),
            (
              "text",
              v("v 0 0 0\nv 4 0 0\nv 4 3 0\nv 0 3 0\nf 1 2 3\nf 1 3 4\n"),
            ),
          ])
          let drawing : V = verify_drawing(
            merge([
              obj([]),
              example.val,
              obj([
                (
                  "instances",
                  sequence([
                    obj([("id", v("one")), ("source", source)]),
                    obj([("id", v("two")), ("source", source)]),
                  ]),
                ),
              ]),
            ]),
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(drawing, "parts"), "map", [
                v(fn(p : V) -> V { return prop(p, "unique_index_edge_count") }),
              ]),
              sequence([v(5), v(5)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(drawing, "parts"), "map", [
                v(fn(p : V) -> V { return prop(prop(p, "bounds"), "size") }),
              ]),
              sequence([
                sequence([v(4), v(3), v(0)]),
                sequence([v(4), v(3), v(0)]),
              ]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(prop(drawing, "exports"), "svg"),
            make(global_value("RegExp"), [v("Z span 0 mm"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            v(
              !truthy(
                call(prop(prop(drawing, "exports"), "svg"), "includes", [
                  v("NaN"),
                ]),
              ),
            ),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v("unreferenced vertices are shown as dots and included in bounds"),
        v(fn() -> V {
          let layout : V = invoke(copy.val, [example.val])
          put(
            layout,
            "instances",
            sequence([lookup(prop(layout, "instances"), v(0))]),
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
              v("v 200 -20 30\n"),
            ),
          )
          |> ignore
          let drawing : V = verify_drawing(layout)
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              lookup(prop(drawing, "parts"), v(0)),
              "unreferenced_vertex_count",
            ),
            v(1),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(drawing, "bounds"),
              obj([
                ("min", sequence([v(0), v(-20.0), v(0)])),
                ("max", sequence([v(200), v(80), v(30)])),
                ("size", sequence([v(200), v(100), v(30)])),
              ]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              coalesce(
                call(prop(prop(drawing, "exports"), "svg"), "match", [
                  make(global_value("RegExp"), [v("<circle "), v("g")]),
                ]),
                () => sequence([]),
              ),
              "length",
            ),
            v(3),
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
          "binary STL, PLY, named OBJ selections and transformed GLB nodes use the composer",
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
            let layout : V = merge([
              obj([]),
              example.val,
              obj([
                (
                  "instances",
                  sequence([
                    obj([
                      ("id", v("obj-selected")),
                      ("source", source),
                      (
                        "transform",
                        obj([
                          ("scale", v(1.5)),
                          ("rotation_deg", sequence([v(30), v(-20.0), v(80)])),
                          ("center_and_ground", v(true)),
                          ("translation_mm", sequence([v(10), v(-15.0), v(25)])),
                        ]),
                      ),
                    ]),
                    obj([
                      ("id", v("stl")),
                      (
                        "source",
                        obj([
                          ("input_format", v("stl")),
                          ("units", v("in")),
                          (
                            "data_base64",
                            call(
                              wait(() => {
                                invoke(
                                  prop(
                                    prop(api_bindings, "dependency_2"),
                                    "readFile",
                                  ),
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
                      ),
                    ]),
                    obj([
                      ("id", v("ply")),
                      (
                        "source",
                        obj([
                          ("input_format", v("ply")),
                          ("units", v("m")),
                          (
                            "text",
                            wait(() => {
                              invoke(
                                prop(
                                  prop(api_bindings, "dependency_2"),
                                  "readFile",
                                ),
                                [
                                  invoke(fixture.val, [
                                    v("reference-tetrahedron.ply"),
                                  ]),
                                  v("utf8"),
                                ],
                              )
                            }),
                          ),
                        ]),
                      ),
                    ]),
                  ]),
                ),
              ]),
            ])
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(
                    prop(
                      lookup(prop(verify_drawing(layout), "parts"), v(0)),
                      "selection",
                    ),
                    "part_ids",
                  ),
                  sequence([v("object-2")]),
                ],
              )
            })
            |> ignore
            let imported : V = {
              let arguments : FixedArray[V] = [
                obj([
                  ("name", v("scene")),
                  (
                    "data_base64",
                    call(
                      wait(() => {
                        invoke(
                          prop(prop(api_bindings, "dependency_2"), "readFile"),
                          [invoke(fixture.val, [v("reference-scene.glb")])],
                        )
                      }),
                      "toString",
                      [v("base64")],
                    ),
                  ),
                ]),
              ]
              @host.checked(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_9"),
                    "importReferenceGlbLayout",
                  ),
                  arguments,
                )
              })
            }
            let drawing : V = @host.checked(() => {
              verify_drawing(prop(imported, "layout"))
            })
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(prop(drawing, "parts"), "every", [
                  v(fn(p : V) -> V {
                    return prop(prop(p, "glb_nodes"), "length")
                  }),
                ]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(drawing, "parts"), "length"), v(2)],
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
          "save/reopen is deterministic; editing preserves unrelated parts and updates drawing identity",
        ),
        v(fn() -> V {
          let first : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "drawReferenceLayout"),
            [example.val],
          )
          let composed : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "composeReferenceLayout"),
            [example.val],
          )
          let reopened : V = call(global_value("JSON"), "parse", [
            prop(prop(composed, "exports"), "layout"),
          ])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(
                prop(prop(api_bindings, "dependency_7"), "drawReferenceLayout"),
                [reopened],
              ),
              first,
            ],
          )
          |> ignore
          put(
            prop(
              prop(lookup(prop(reopened, "instances"), v(1)), "transform"),
              "translation_mm",
            ),
            string(v(1)),
            combine(
              lookup(
                prop(
                  prop(lookup(prop(reopened, "instances"), v(1)), "transform"),
                  "translation_mm",
                ),
                v(1),
              ),
              v(45),
            ),
          )
          |> ignore
          let moved : V = verify_drawing(reopened)
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              lookup(prop(moved, "parts"), v(0)),
              lookup(prop(first, "parts"), v(0)),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(lookup(prop(moved, "parts"), v(1)), "source_sha256"),
            prop(lookup(prop(first, "parts"), v(1)), "source_sha256"),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [prop(moved, "geometry_sha256"), prop(first, "geometry_sha256")],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            call(global_value("Math"), "round", [
              lookup(prop(prop(moved, "bounds"), "size"), v(1)),
            ]),
            v(125),
          ])
          |> ignore
          put(
            prop(
              prop(lookup(prop(reopened, "instances"), v(1)), "transform"),
              "translation_mm",
            ),
            string(v(1)),
            v(
              number(
                lookup(
                  prop(
                    prop(lookup(prop(reopened, "instances"), v(1)), "transform"),
                    "translation_mm",
                  ),
                  v(1),
                ),
              ) -
              number(v(45)),
            ),
          )
          |> ignore
          put(
            prop(lookup(prop(reopened, "instances"), v(0)), "source"),
            "text",
            combine(
              prop(
                prop(lookup(prop(reopened, "instances"), v(0)), "source"),
                "text",
              ),
              v("# an original comment\n"),
            ),
          )
          |> ignore
          let changed : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "drawReferenceLayout"),
            [reopened],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(changed, "geometry_sha256"),
            prop(first, "geometry_sha256"),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [prop(changed, "layout_sha256"), prop(first, "layout_sha256")],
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
          "source metadata is escaped, source bytes omitted and SVG has no executable/external content",
        ),
        v(fn() -> V {
          let layout : V = invoke(copy.val, [example.val])
          put(
            prop(lookup(prop(layout, "instances"), v(0)), "source"),
            "text",
            combine(
              prop(
                prop(lookup(prop(layout, "instances"), v(0)), "source"),
                "text",
              ),
              v("# <script>alert(1)</script> & \\\"\n"),
            ),
          )
          |> ignore
          let drawing : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "drawReferenceLayout"),
            [layout],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                lookup(
                  prop(
                    invoke(metadata.val, [prop(prop(drawing, "exports"), "svg")]),
                    "parts",
                  ),
                  v(0),
                ),
                "source_sha256",
              ),
              prop(lookup(prop(drawing, "parts"), v(0)), "source_sha256"),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            v(
              !truthy(
                call(prop(prop(drawing, "exports"), "svg"), "includes", [
                  v("alert(1)"),
                ]),
              ),
            ),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "doesNotMatch",
            [
              prop(prop(drawing, "exports"), "svg"),
              make(global_value("RegExp"), [
                v(
                  "<script|<image|<foreignObject|\\bhref=|\\bonload=|data_base64|\"text\":",
                ),
                v(""),
              ]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(metadata.val, [prop(prop(drawing, "exports"), "svg")]),
              "physical_authority",
            ),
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
          "all 16 instances, tiny dimensions and large translations remain finite and readable",
        ),
        v(fn() -> V {
          let maximum : V = merge([
            obj([]),
            example.val,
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
          let result_value : V = verify_drawing(maximum)
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "parts"), "length"),
            v(16),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              coalesce(
                call(prop(prop(result_value, "exports"), "svg"), "match", [
                  make(global_value("RegExp"), [
                    v("data-legend-instance="),
                    v("g"),
                  ]),
                ]),
                () => sequence([]),
              ),
              "length",
            ),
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
                prop(prop(api_bindings, "dependency_7"), "drawReferenceLayout"),
                [maximum],
              )
            }),
            make(global_value("RegExp"), [v("1 through 16"), v("")]),
          ])
          |> ignore
          let tiny : V = invoke(copy.val, [example.val])
          put(
            tiny,
            "instances",
            sequence([lookup(prop(tiny, "instances"), v(0))]),
          )
          |> ignore
          put(
            lookup(prop(tiny, "instances"), v(0)),
            "transform",
            obj([
              ("scale", v(0.000001)),
              (
                "translation_mm",
                sequence([v(999999000), v(-999999000.0), v(100)]),
              ),
            ]),
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "doesNotMatch",
            [
              prop(prop(verify_drawing(tiny), "exports"), "svg"),
              make(global_value("RegExp"), [v("NaN|Infinity"), v("")]),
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
          "invalid layout, unsupported fields and bad units reject before any output",
        ),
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
                      "drawReferenceLayout",
                    ),
                    [bad],
                  )
                }),
                obj([("code", v("invalid-reference-layout"))]),
              ],
            )
            |> ignore
          }
          let bad : V = invoke(copy.val, [example.val])
          put(
            prop(lookup(prop(bad, "instances"), v(0)), "source"),
            "units",
            v("guess"),
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_7"), "drawReferenceLayout"),
                [bad],
              )
            }),
            obj([("code", v("invalid-reference-layout"))]),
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
          "CLI SVG/stdout/JSON agree; existing files, malformed UTF-8, bad flags and oversized inputs remain safe",
        ),
        v(fn() -> V {
          promise(() => {
            let dir : V = wait(() => invoke(workdir.val, []))
            let output : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_6"), "default"),
                "join",
                [dir, v("sheet.svg")],
              )
            })
            let cli : V = @host.checked(() => {
              prop(
                make(global_value("URL"), [
                  v("../bin/moonmold-reference-drawing.mjs"),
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
            let args : V = @host.checked(() => {
              sequence([
                v("--input"),
                prop(
                  invoke(fixture.val, [v("reference-drawing.layout.json")]),
                  "pathname",
                ),
              ])
            })
            let stdout : V = @host.checked(() => invoke(run, [args]))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(stdout, "status"), v(0), prop(stdout, "stderr")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(stdout, "stdout"),
                  prop(
                    prop(
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_7"),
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
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    invoke(run, [
                      sequence(
                        spread([
                          v(call(global_value("Array"), "from", [args])),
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
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  output,
                  v("utf8"),
                ])
              }),
              prop(stdout, "stdout"),
            ])
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    invoke(run, [
                      sequence(
                        spread([
                          v(call(global_value("Array"), "from", [args])),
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
              prop(stdout, "stdout"),
            ])
            |> ignore
            let json : V = @host.checked(() => {
              invoke(run, [
                sequence(
                  spread([
                    v(call(global_value("Array"), "from", [args])),
                    sequence([v("--format")]),
                    sequence([v("json")]),
                  ]).cast(),
                ),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(json, "status"), v(0), prop(json, "stderr")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(global_value("JSON"), "parse", [prop(json, "stdout")]),
                  invoke(metadata.val, [prop(stdout, "stdout")]),
                ],
              )
            })
            |> ignore
            for
              extra in entries(
                sequence([
                  sequence([v("--format"), v("obj")]),
                  sequence([v("--input"), v("duplicate")]),
                  sequence([v("--url"), v("x")]),
                  sequence([v("--format")]),
                ]),
              ) {
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      invoke(run, [
                        sequence(
                          spread([
                            v(call(global_value("Array"), "from", [args])),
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
            for
              element_10407 in entries(
                sequence([
                  sequence([v("bad.json"), v("{broken")]),
                  sequence([
                    v("utf8.json"),
                    call(global_value("Buffer"), "from", [sequence([v(255)])]),
                  ]),
                  sequence([
                    v("oversized.json"),
                    call(v(" "), "repeat", [v(3000001)]),
                  ]),
                ]),
              ) {
              let group_10407 : V = element_10407
              let name : V = opt(group_10407, "0")
              let contents : V = opt(group_10407, "1")
              let file : V = @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_6"), "default"),
                  "join",
                  [dir, name],
                )
              })
              let absent_value : V = @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_6"), "default"),
                  "join",
                  [dir, v(string(name) + ".svg")],
                )
              })
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                  file, contents,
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
                          file,
                          v("--output"),
                          absent_value,
                        ]),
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
                    invoke(prop(prop(api_bindings, "dependency_2"), "access"), [
                      absent_value,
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
          "real HTTP serves identical drawing and production page; invalid requests return 400",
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
                    prop(api_bindings, "dependency_10"),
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
                v(string(base) + "/api/reference-layout/drawing"),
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
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                wait(() => call(response, "json", [])),
                invoke(
                  prop(
                    prop(api_bindings, "dependency_7"),
                    "drawReferenceLayout",
                  ),
                  [example.val],
                ),
              ],
            )
            |> ignore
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
                    v("Prepare three-view drawing"),
                    v(""),
                  ]),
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
          "served UI draws only applied data, clears changed downloads and handles repeats, failures and last removal",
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
            let mut mismatch : V = v(false)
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
                        let children : V = @host.call(args_list, "slice", [
                          @host.v(0),
                        ])
                        call(
                          prop(receiver, "children"),
                          "push",
                          spread([
                            v(call(global_value("Array"), "from", [children])),
                          ]).cast(),
                        )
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
                      (
                        "createTextNode",
                        v(fn(text : V) -> V {
                          return obj([("textContent", text)])
                        }),
                      ),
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
                                    ("message", v("Drawing unavailable")),
                                  ])
                                })
                              }),
                            ),
                          ])
                        }
                        if truthy(
                            @host.checked(() => {
                              call(url, "endsWith", [v("/drawing")])
                            }),
                          ) {
                          let result_value : V = @host.checked(() => {
                            invoke(
                              prop(
                                prop(api_bindings, "dependency_7"),
                                "drawReferenceLayout",
                              ),
                              [input],
                            )
                          })
                          if truthy(mismatch) {
                            @host.checked(() => {
                              put(
                                result_value,
                                "layout_sha256",
                                call(v("0"), "repeat", [v(64)]),
                              )
                            })
                            |> ignore
                          }
                          return obj([
                            ("ok", v(true)),
                            (
                              "json",
                              v(fn() -> V {
                                promise(() => { return result_value })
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
              call(prop(el(v("drawing-export")), "handlers"), "click", [])
            })
            |> ignore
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
                [prop(el(v("drawing-export")), "disabled"), v(false)],
              )
            })
            |> ignore
            wait(() => {
              call(prop(el(v("drawing-export")), "handlers"), "click", [])
            })
            |> ignore
            let mut links : V = @host.checked(() => {
              call(prop(el(v("drawing-download")), "children"), "filter", [
                v(fn(c : V) -> V { return prop(c, "href") }),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(links, "length"), v(2)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(lookup(links, v(0)), "download"),
                  v(string(prop(example.val, "name")) + ".drawing.svg"),
                ],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => {
                call(
                  call(blobs, "get", [prop(lookup(links, v(0)), "href")]),
                  "text",
                  [],
                )
              }),
              prop(
                prop(
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_7"),
                      "drawReferenceLayout",
                    ),
                    [example.val],
                  ),
                  "exports",
                ),
                "svg",
              ),
            ])
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                call(global_value("JSON"), "parse", [
                  wait(() => {
                    call(
                      call(blobs, "get", [prop(lookup(links, v(1)), "href")]),
                      "text",
                      [],
                    )
                  }),
                ]),
                invoke(metadata.val, [
                  wait(() => {
                    call(
                      call(blobs, "get", [prop(lookup(links, v(0)), "href")]),
                      "text",
                      [],
                    )
                  }),
                ]),
              ],
            )
            |> ignore
            let first : V = prop(lookup(links, v(0)), "href")
            @host.checked(() => put(el(v("tx")), "value", v("500"))) |> ignore
            @host.checked(() => call(prop(el(v("tx")), "handlers"), "input", []))
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("drawing-export")), "disabled"), v(true)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(revoked, "includes", [first]),
              ])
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
            let count : V = prop(calls, "length")
            wait(() => {
              call(prop(el(v("drawing-export")), "handlers"), "click", [])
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
            wait(() => {
              call(prop(el(v("edit-form")), "handlers"), "submit", [event])
            })
            |> ignore
            wait(() => {
              call(prop(el(v("drawing-export")), "handlers"), "click", [])
            })
            |> ignore
            @host.checked(() => {
              links = call(
                prop(el(v("drawing-download")), "children"),
                "filter",
                [v(fn(c : V) -> V { return prop(c, "href") })],
              )
              links
            })
            |> ignore
            let second : V = prop(lookup(links, v(0)), "href")
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              lookup(
                prop(
                  prop(
                    lookup(
                      prop(
                        invoke(metadata.val, [
                          wait(() => {
                            call(call(blobs, "get", [second]), "text", [])
                          }),
                        ]),
                        "parts",
                      ),
                      v(0),
                    ),
                    "transform",
                  ),
                  "translation_mm",
                ),
                v(0),
              ),
              v(500),
            ])
            |> ignore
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
              wait(() => {
                call(prop(el(v("drawing-export")), "handlers"), "click", [])
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      lookup(
                        call(
                          prop(el(v("drawing-download")), "children"),
                          "filter",
                          [v(fn(c : V) -> V { return prop(c, "href") })],
                        ),
                        v(0),
                      ),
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
                    make(global_value("RegExp"), [
                      v("Drawing unavailable|does not match"),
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
            @host.checked(() => {
              hold = v(true)
              hold
            })
            |> ignore
            let pending : V = @host.checked(() => {
              call(prop(el(v("drawing-export")), "handlers"), "click", [])
            })
            let pending_count : V = prop(calls, "length")
            wait(() => {
              call(prop(el(v("drawing-export")), "handlers"), "click", [])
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
                [prop(el(v("drawing-export")), "disabled"), v(true)],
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
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(revoked, "includes", [second]),
              ])
            })
            |> ignore
            while truthy(v(!truthy(prop(el(v("drawing-export")), "disabled")))) {
              wait(() => call(prop(el(v("remove")), "handlers"), "click", []))
              |> ignore
            }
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
                "match",
                [
                  prop(el(v("status")), "textContent"),
                  make(global_value("RegExp"), [v("Layout is empty"), v("")]),
                ],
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
              prop(
                invoke(metadata.val, [
                  wait(() => {
                    call(
                      call(blobs, "get", [
                        prop(
                          lookup(
                            prop(el(v("drawing-download")), "children"),
                            v(0),
                          ),
                          "href",
                        ),
                      ]),
                      "text",
                      [],
                    )
                  }),
                ]),
                "layout_sha256",
              ),
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_8"),
                    "composeReferenceLayout",
                  ),
                  [example.val],
                ),
                "layout_sha256",
              ),
            ])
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
