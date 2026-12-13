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
  coalesce,
  then_value,
  default_value,
  wait,
  promise,
  scalar,
}

///|
let api_bindings : V = obj([])

///|
let fixture : Ref[V] = Ref(undef())

///|
let text : Ref[V] = Ref(undef())

///|
let options : Ref[V] = Ref(undef())

///|
let root : Ref[V] = Ref(undef())

///|
let shape : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    fixture.val = @host.checked(() => {
      make(global_value("URL"), [
        v("../fixtures/reference-basic-shapes.svg"),
        prop(prop(api_bindings, "meta"), "url"),
      ])
    })
    text.val = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
        fixture.val,
        v("utf8"),
      ])
    })
    options.val = obj([
      ("text", text.val),
      ("element", v(2)),
      ("units", v("mm")),
      ("units_per_svg_unit", v(1)),
      ("coordinate_convention", v("svg-y-down-to-xy-y-up")),
      ("height", v(5)),
      ("name", v("basic-shape")),
    ])
    root.val = @host.checked(() => {
      coalesce(
        prop(prop(global_value("process"), "env"), "MOONMOLD_BASIC_TEST_ROOT"),
        () => {
          call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
            invoke(prop(prop(api_bindings, "dependency_5"), "tmpdir"), []),
            v("moonmold-basic-tests"),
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
    shape.val = v(fn(tag : V, arg_1 : V) -> V {
      let extra : V = default_value(arg_1, () => obj([]))
      return invoke(
        prop(prop(api_bindings, "dependency_6"), "importReferenceSvgProfile"),
        [
          merge([
            obj([]),
            options.val,
            obj([("text", v("<svg>" + string(tag) + "</svg>"))]),
            extra,
            obj([]),
          ]),
        ],
      )
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "basic shape inventory and exact rectangle retain source and editable representation lineage",
        ),
        v(fn() -> V {
          let inventory : V = invoke(
            prop(prop(api_bindings, "dependency_6"), "inspectReferenceSvg"),
            [obj([("text", text.val)])],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(inventory, "candidates"), "map", [
                v(fn(c : V) -> V {
                  return sequence([
                    prop(c, "element_type"),
                    prop(c, "supported"),
                    prop(c, "requires_tolerance"),
                  ])
                }),
              ]),
              sequence([
                sequence([v("rect"), v(true), v(false)]),
                sequence([v("circle"), v(true), v(true)]),
                sequence([v("ellipse"), v(true), v(true)]),
              ]),
            ],
          )
          |> ignore
          let built : V = invoke(
            prop(
              prop(api_bindings, "dependency_6"),
              "importReferenceSvgProfile",
            ),
            [options.val],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(built, "bounds"),
              obj([
                ("min", sequence([v(5), v(-30.0), v(0)])),
                ("max", sequence([v(45), v(-10.0), v(5)])),
                ("size", sequence([v(40), v(20), v(5)])),
              ]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(built, "extrusion"), "profile_area_mm2"),
            v(800),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(
                prop(
                  prop(api_bindings, "dependency_9"),
                  "measureReferenceVolume",
                ),
                [
                  obj([
                    (
                      "layout",
                      call(global_value("JSON"), "parse", [
                        prop(prop(built, "exports"), "layout"),
                      ]),
                    ),
                    ("instance_ids", sequence([v("basic-shape")])),
                  ]),
                ],
              ),
              "shell_sum_volume_mm3",
            ),
            v(4000),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(built, "svg_import"), "contract_id"),
            v("moonmold.reference-svg-profile-import.v3"),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(built, "svg_import"), "source_basic_shape"),
              obj([
                ("x", v(5)),
                ("y", v(10)),
                ("width", v(40)),
                ("height", v(20)),
              ]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            call(
              call(global_value("Buffer"), "from", [
                prop(prop(prop(built, "svg_import"), "source"), "bytes"),
                v("base64"),
              ]),
              "toString",
              [],
            ),
            text.val,
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(built, "svg_import"), "approximation"),
            undef(),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                prop(
                  invoke(shape.val, [
                    v("<rect width=\"2e1\" height=\"10\" rx=\"0\"/>"),
                  ]),
                  "bounds",
                ),
                "size",
              ),
              sequence([v(20), v(10), v(5)]),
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
          "circle and ellipse chord bounds hold on dense samples with deterministic cardinal extrema and scaling",
        ),
        v(fn() -> V {
          for element in entries(sequence([v(3), v(4)])) {
            for
              element_2424 in entries(
                call(global_value("Object"), "entries", [
                  obj([
                    ("mm", v(1)),
                    ("cm", v(10)),
                    ("m", v(1000)),
                    ("in", v(25.4)),
                  ]),
                ]),
              ) {
              let group_2424 : V = element_2424
              let units : V = opt(group_2424, "0")
              let factor : V = opt(group_2424, "1")
              let built : V = invoke(
                prop(
                  prop(api_bindings, "dependency_6"),
                  "importReferenceSvgProfile",
                ),
                [
                  merge([
                    obj([]),
                    options.val,
                    obj([
                      ("element", element),
                      ("units", units),
                      ("units_per_svg_unit", v(0.5)),
                      ("max_error", v(0.05)),
                    ]),
                  ]),
                ],
              )
              let again : V = invoke(
                prop(
                  prop(api_bindings, "dependency_6"),
                  "importReferenceSvgProfile",
                ),
                [
                  merge([
                    obj([]),
                    options.val,
                    obj([
                      ("element", element),
                      ("units", units),
                      ("units_per_svg_unit", v(0.5)),
                      ("max_error", v(0.05)),
                    ]),
                  ]),
                ],
              )
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(built, "geometry_sha256"), prop(again, "geometry_sha256")],
              )
              |> ignore
              let record : V = prop(built, "svg_import")
              let a : V = prop(record, "approximation")
              let s : V = prop(record, "source_basic_shape")
              let points : V = prop(a, "vertices")
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                then_value(v(number(prop(a, "vertex_count")) <= 128.0), () => {
                  v(same(v(number(prop(a, "vertex_count")).mod(4.0)), v(0)))
                }),
              ])
              |> ignore
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                v(number(prop(a, "maximum_accepted_bound")) <= 0.05),
              ])
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(a, "units"), units],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(record, "physical_authority"), v(false)],
              )
              |> ignore
              call(
                sequence([
                  v(number(prop(s, "rx")) * number(factor)),
                  v(number(prop(s, "ry")) * number(factor)),
                  v(5.0 * number(factor)),
                ]),
                "forEach",
                [
                  v(fn(expected : V, i : V) -> V {
                    return call(
                      prop(prop(api_bindings, "dependency_0"), "default"),
                      "ok",
                      [
                        v(
                          number(
                            call(global_value("Math"), "abs", [
                              v(
                                number(
                                  lookup(prop(prop(built, "bounds"), "size"), i),
                                ) -
                                number(expected),
                              ),
                            ]),
                          ) <
                          1.0e-9,
                        ),
                      ],
                    )
                  }),
                ],
              )
              |> ignore
              for i = v(0)
                  truthy(v(number(i) < scalar(points, "length")))
                  i = v(number(i) + 1.0) {
                for j = v(0)
                    truthy(v(number(j) <= 32.0))
                    j = v(number(j) + 1.0) {
                  let t : V = v(
                    2.0 *
                    number(prop(global_value("Math"), "PI")) *
                    number(combine(i, v(number(j) / 32.0))) /
                    scalar(points, "length"),
                  )
                  let p : V = sequence([
                    v(
                      number(
                        combine(
                          prop(s, "cx"),
                          v(
                            number(prop(s, "rx")) *
                            number(call(global_value("Math"), "cos", [t])),
                          ),
                        ),
                      ) *
                      0.5,
                    ),
                    v(
                      -number(
                        combine(
                          prop(s, "cy"),
                          v(
                            number(prop(s, "ry")) *
                            number(call(global_value("Math"), "sin", [t])),
                          ),
                        ),
                      ) *
                      0.5,
                    ),
                  ])
                  let q : V = lookup(points, i)
                  let r : V = lookup(
                    points,
                    v(number(combine(i, v(1))).mod(scalar(points, "length"))),
                  )
                  let dx : V = v(
                    number(lookup(r, v(0))) - number(lookup(q, v(0))),
                  )
                  let dy : V = v(
                    number(lookup(r, v(1))) - number(lookup(q, v(1))),
                  )
                  let u : V = call(global_value("Math"), "max", [
                    v(0),
                    call(global_value("Math"), "min", [
                      v(1),
                      v(
                        number(
                          combine(
                            v(
                              (
                                number(lookup(p, v(0))) -
                                number(lookup(q, v(0)))
                              ) *
                              number(dx),
                            ),
                            v(
                              (
                                number(lookup(p, v(1))) -
                                number(lookup(q, v(1)))
                              ) *
                              number(dy),
                            ),
                          ),
                        ) /
                        number(
                          combine(
                            v(number(dx) * number(dx)),
                            v(number(dy) * number(dy)),
                          ),
                        ),
                      ),
                    ]),
                  ])
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "ok",
                    [
                      v(
                        number(
                          call(global_value("Math"), "hypot", [
                            v(
                              number(lookup(p, v(0))) -
                              number(lookup(q, v(0))) -
                              number(u) * number(dx),
                            ),
                            v(
                              number(lookup(p, v(1))) -
                              number(lookup(q, v(1))) -
                              number(u) * number(dy),
                            ),
                          ]),
                        ) <=
                        number(prop(a, "maximum_accepted_bound")),
                      ),
                    ],
                  )
                  |> ignore
                }
              }
              let recipe : V = call(global_value("JSON"), "parse", [
                prop(prop(built, "exports"), "recipe"),
              ])
              put(recipe, "height", v(8)) |> ignore
              put(
                recipe,
                "vertices",
                call(prop(recipe, "vertices"), "map", [
                  v(fn(arg_0 : V) -> V {
                    let group_3893 : V = arg_0
                    let x : V = opt(group_3893, "0")
                    let y : V = opt(group_3893, "1")
                    return sequence([combine(x, v(1)), y])
                  }),
                ]),
              )
              |> ignore
              let revised : V = invoke(
                prop(
                  prop(api_bindings, "dependency_7"),
                  "extrudeReferenceProfile",
                ),
                [
                  call(global_value("JSON"), "parse", [
                    call(global_value("JSON"), "stringify", [recipe]),
                  ]),
                ],
              )
              let reopened : V = invoke(
                prop(
                  prop(api_bindings, "dependency_8"),
                  "composeReferenceLayout",
                ),
                [
                  call(global_value("JSON"), "parse", [
                    prop(prop(revised, "exports"), "layout"),
                  ]),
                ],
              )
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(reopened, "geometry_sha256"),
                  prop(revised, "geometry_sha256"),
                ],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "notEqual",
                [
                  prop(revised, "geometry_sha256"),
                  prop(built, "geometry_sha256"),
                ],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(revised, "svg_import"), undef()],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(record, "recipe"), "height"), v(5)],
              )
              |> ignore
            }
          }
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "invalid, transformed, rounded, degenerate and over-budget shapes reject without guesses",
        ),
        v(fn() -> V {
          for
            tag in entries(
              sequence([
                v("<rect width=\"0\" height=\"5\"/>"),
                v("<rect width=\"-1\" height=\"5\"/>"),
                v("<rect width=\"5px\" height=\"5\"/>"),
                v("<rect width=\"5\"/>"),
                v("<rect width=\"5\" height=\"5\" rx=\"1\"/>"),
                v("<rect width=\"5\" height=\"5\" ry=\"-1\"/>"),
                v("<circle r=\"0\"/>"),
                v("<circle r=\"NaN\"/>"),
                v("<circle r=\"1e-400\"/>"),
                v("<ellipse rx=\"4\"/>"),
                v("<ellipse rx=\"4\" ry=\"-1\"/>"),
                v("<circle r=\"4\" transform=\"scale(2)\"/>"),
                v("<g transform=\"scale(2)\"><circle r=\"4\"/></g>"),
                v("<defs><ellipse rx=\"3\" ry=\"2\"/></defs>"),
              ]),
            ) {
            let drawing : V = v("<svg>" + string(tag) + "</svg>")
            let candidate : V = lookup(
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_6"),
                    "inspectReferenceSvg",
                  ),
                  [obj([("text", drawing)])],
                ),
                "candidates",
              ),
              v(0),
            )
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(candidate, "supported"),
              v(false),
              tag,
            ])
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_6"),
                      "importReferenceSvgProfile",
                    ),
                    [
                      merge([
                        obj([]),
                        options.val,
                        obj([
                          ("text", drawing),
                          ("element", prop(candidate, "element_index")),
                          ("max_error", v(0.1)),
                        ]),
                      ]),
                    ],
                  )
                }),
              ],
            )
            |> ignore
          }
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V { return invoke(shape.val, [v("<circle r=\"10\"/>")]) }),
            make(global_value("RegExp"), [v("max_error"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(shape.val, [
                v("<circle r=\"10\"/>"),
                obj([("max_error", v(0.000001))]),
              ])
            }),
            make(global_value("RegExp"), [v("128"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(shape.val, [
                v("<circle cx=\"1000000\" r=\"10\"/>"),
                obj([("max_error", v(0.1))]),
              ])
            }),
            make(global_value("RegExp"), [v("1000000"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(shape.val, [
                v("<rect width=\"10\" height=\"5\"/>"),
                obj([("max_error", v(0.1))]),
              ])
            }),
            make(global_value("RegExp"), [v("omit"), v("")]),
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
          "CLI saves circle recipe, edits height, reopens through extrusion and layout with source unchanged",
        ),
        v(fn() -> V {
          promise(() => {
            let dir : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_4"), "default"),
                  "join",
                  [root.val, v("cli-")],
                ),
              ])
            })
            let recipe_path : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_4"), "default"),
                "join",
                [dir, v("circle.json")],
              )
            })
            let revised_path : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_4"), "default"),
                "join",
                [dir, v("revised.json")],
              )
            })
            let imported : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_3"), "spawnSync"), [
                prop(global_value("process"), "execPath"),
                sequence([
                  prop(
                    make(global_value("URL"), [
                      v("../bin/moonmold-reference-svg.mjs"),
                      prop(prop(api_bindings, "meta"), "url"),
                    ]),
                    "pathname",
                  ),
                  v("--input"),
                  prop(fixture.val, "pathname"),
                  v("--element"),
                  v("3"),
                  v("--units"),
                  v("mm"),
                  v("--units-per-svg-unit"),
                  v("1"),
                  v("--coordinate-convention"),
                  prop(options.val, "coordinate_convention"),
                  v("--max-error"),
                  v("0.1"),
                  v("--height"),
                  v("5"),
                  v("--name"),
                  prop(options.val, "name"),
                  v("--format"),
                  v("recipe"),
                  v("--output"),
                  recipe_path,
                ]),
                obj([("encoding", v("utf8"))]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(imported, "status"), v(0), prop(imported, "stderr")],
              )
            })
            |> ignore
            let recipe : V = call(global_value("JSON"), "parse", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  recipe_path,
                  v("utf8"),
                ])
              }),
            ])
            @host.checked(() => put(recipe, "height", v(9))) |> ignore
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                revised_path,
                call(global_value("JSON"), "stringify", [recipe]),
              ])
            })
            |> ignore
            let reopened : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_3"), "spawnSync"), [
                prop(global_value("process"), "execPath"),
                sequence([
                  prop(
                    make(global_value("URL"), [
                      v("../bin/moonmold-reference-extrude.mjs"),
                      prop(prop(api_bindings, "meta"), "url"),
                    ]),
                    "pathname",
                  ),
                  v("--input"),
                  revised_path,
                  v("--format"),
                  v("layout"),
                ]),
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
                "deepEqual",
                [
                  prop(
                    prop(
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_8"),
                          "composeReferenceLayout",
                        ),
                        [
                          call(global_value("JSON"), "parse", [
                            prop(reopened, "stdout"),
                          ]),
                        ],
                      ),
                      "bounds",
                    ),
                    "size",
                  ),
                  sequence([v(20), v(20), v(9)]),
                ],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  fixture.val,
                  v("utf8"),
                ])
              }),
              text.val,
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
    ({
      let arguments : FixedArray[V] = [
        v(
          "operator HTTP imports ellipse into existing editable profile endpoint and serves curve-aware controls",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let workspace_root : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_4"), "default"),
                  "join",
                  [root.val, v("http-")],
                ),
              ])
            })
            let server : V = @host.checked(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_10"),
                  "createOperatorServer",
                ),
                [obj([("workspaceRoot", workspace_root)])],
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
            let page : V = {
              let pending_item = call(
                wait(() => {
                  invoke(global_value("fetch"), [
                    combine(base, v("/reference-profile")),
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
                  page,
                  make(global_value("RegExp"), [
                    v("paths, circles, ellipses"),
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
                  page,
                  make(global_value("RegExp"), [
                    v("\"requires_tolerance\"\\)"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            let call_value : V = v(fn(route : V, body : V) -> V {
              promise(() => {
                let response : V = wait(() => {
                  invoke(global_value("fetch"), [
                    combine(combine(base, v("/api/reference-profile/")), route),
                    obj([
                      ("method", v("POST")),
                      (
                        "headers",
                        obj([("content-type", v("application/json"))]),
                      ),
                      ("body", call(global_value("JSON"), "stringify", [body])),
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
                return @host.checked(() => call(response, "json", []))
              })
            })
            let built : V = wait(() => {
              invoke(call_value, [
                v("svg-import"),
                merge([
                  obj([]),
                  options.val,
                  obj([("element", v(4)), ("max_error", v(0.1))]),
                ]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(prop(built, "bounds"), "size"),
                  sequence([v(40), v(16), v(5)]),
                ],
              )
            })
            |> ignore
            let edited : V = wait(() => {
              invoke(call_value, [
                v("extrude"),
                merge([
                  obj([]),
                  prop(prop(built, "extrusion"), "recipe"),
                  obj([("height", v(12))]),
                ]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(
                    prop(
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_8"),
                          "composeReferenceLayout",
                        ),
                        [
                          call(global_value("JSON"), "parse", [
                            prop(prop(edited, "exports"), "layout"),
                          ]),
                        ],
                      ),
                      "bounds",
                    ),
                    "size",
                  ),
                  sequence([v(40), v(16), v(12)]),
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
