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
  absent,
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
let svg : Ref[V] = Ref(undef())

///|
let build : Ref[V] = Ref(undef())

///|
let distance : Ref[V] = Ref(undef())

///|
let evaluate : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    fixture.val = @host.checked(() => {
      make(global_value("URL"), [
        v("../fixtures/reference-curved-outline.svg"),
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
      ("max_error", v(0.25)),
      ("height", v(8)),
      ("name", v("curved-outline")),
    ])
    root.val = @host.checked(() => {
      coalesce(
        prop(prop(global_value("process"), "env"), "MOONMOLD_SVG_TEST_ROOT"),
        () => {
          call(prop(prop(api_bindings, "dependency_5"), "default"), "join", [
            invoke(prop(prop(api_bindings, "dependency_6"), "tmpdir"), []),
            v("moonmold-svg-tests"),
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
    svg.val = v(fn(d : V) -> V {
      return v(
        "<svg xmlns=\"http://www.w3.org/2000/svg\"><path d=\"" +
        string(d) +
        "\"/></svg>",
      )
    })
    build.val = v(fn(d : V, arg_1 : V) -> V {
      let extra : V = default_value(arg_1, () => obj([]))
      return invoke(
        prop(prop(api_bindings, "dependency_8"), "importReferenceSvgProfile"),
        [
          merge([
            obj([]),
            options.val,
            obj([("text", invoke(svg.val, [d]))]),
            extra,
            obj([]),
          ]),
        ],
      )
    })
    distance.val = v(fn(p : V, a : V, b : V) -> V {
      let dx : V = v(number(lookup(b, v(0))) - number(lookup(a, v(0))))
      let dy : V = v(number(lookup(b, v(1))) - number(lookup(a, v(1))))
      let t : V = call(global_value("Math"), "max", [
        v(0),
        call(global_value("Math"), "min", [
          v(1),
          v(
            number(
              combine(
                v(
                  (number(lookup(p, v(0))) - number(lookup(a, v(0)))) *
                  number(dx),
                ),
                v(
                  (number(lookup(p, v(1))) - number(lookup(a, v(1)))) *
                  number(dy),
                ),
              ),
            ) /
            number(
              combine(v(number(dx) * number(dx)), v(number(dy) * number(dy))),
            ),
          ),
        ]),
      ])
      return call(global_value("Math"), "hypot", [
        v(
          number(lookup(p, v(0))) -
          number(lookup(a, v(0))) -
          number(t) * number(dx),
        ),
        v(
          number(lookup(p, v(1))) -
          number(lookup(a, v(1))) -
          number(t) * number(dy),
        ),
      ])
    })
    evaluate.val = v(fn(controls : V, t : V) -> V {
      let mut row : V = controls
      while truthy(v(scalar(row, "length") > 1.0)) {
        ({
          row = call(call(row, "slice", [v(1)]), "map", [
            v(fn(p : V, i : V) -> V {
              return sequence([
                combine(
                  v(number(lookup(lookup(row, i), v(0))) * (1.0 - number(t))),
                  v(number(lookup(p, v(0))) * number(t)),
                ),
                combine(
                  v(number(lookup(lookup(row, i), v(1))) * (1.0 - number(t))),
                  v(number(lookup(p, v(1))) * number(t)),
                ),
              ])
            }),
          ])
          row
        })
        |> ignore
      }
      return lookup(row, v(0))
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "quadratic and cubic paths flatten deterministically inside declared error, with source/approximation/recipe identities",
        ),
        v(fn() -> V {
          let inventory : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "inspectReferenceSvg"),
            [obj([("text", text.val)])],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(inventory, "contract_id"),
            v("moonmold.reference-svg-inventory.v2"),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(inventory, "candidates"), "map", [
                v(fn(c : V) -> V {
                  return sequence([
                    prop(c, "supported"),
                    prop(c, "requires_tolerance"),
                    prop(c, "source_segment_count"),
                    prop(c, "vertex_count"),
                  ])
                }),
              ]),
              sequence([sequence([v(true), v(true), v(3), absent])]),
            ],
          )
          |> ignore
          let built : V = invoke(
            prop(
              prop(api_bindings, "dependency_8"),
              "importReferenceSvgProfile",
            ),
            [options.val],
          )
          let record : V = prop(built, "svg_import")
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(built, "bounds"), "size"),
              sequence([v(45), v(39), v(8)]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(record, "contract_id"),
            v("moonmold.reference-svg-profile-import.v2"),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(global_value("Buffer"), "from", [
                prop(prop(record, "source"), "bytes"),
                v("base64"),
              ]),
              call(global_value("Buffer"), "from", [text.val]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(record, "source"), "sha256"),
            call(
              call(
                invoke(prop(prop(api_bindings, "dependency_3"), "createHash"), [
                  v("sha256"),
                ]),
                "update",
                [text.val],
              ),
              "digest",
              [v("hex")],
            ),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(record, "source_points"),
            absent,
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(record, "approximation"), "units"),
            v("mm"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(record, "approximation"), "max_error"),
            v(0.25),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            v(
              number(
                prop(prop(record, "approximation"), "maximum_accepted_bound"),
              ) <=
              0.25,
            ),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [
              prop(record, "approximation_sha256"),
              prop(record, "recipe_sha256"),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(
                prop(
                  prop(api_bindings, "dependency_8"),
                  "importReferenceSvgProfile",
                ),
                [options.val],
              ),
              built,
            ],
          )
          |> ignore
          let points : V = call(
            prop(prop(prop(built, "extrusion"), "recipe"), "vertices"),
            "map",
            [
              v(fn(arg_0 : V) -> V {
                let group_2974 : V = arg_0
                let x : V = opt(group_2974, "0")
                let y : V = opt(group_2974, "1")
                return sequence([x, v(-number(y))])
              }),
            ],
          )
          for
            controls in entries(
              sequence([
                sequence([sequence([v(0), v(0)]), sequence([v(40), v(0)])]),
                sequence([
                  sequence([v(40), v(0)]),
                  sequence([v(50), v(15)]),
                  sequence([v(40), v(30)]),
                ]),
                sequence([
                  sequence([v(40), v(30)]),
                  sequence([v(30), v(42)]),
                  sequence([v(10), v(42)]),
                  sequence([v(0), v(30)]),
                ]),
              ]),
            ) {
            for step = v(0)
                truthy(v(number(step) <= 1000.0))
                step = v(number(step) + 1.0) {
              let sample : V = invoke(evaluate.val, [
                controls,
                v(number(step) / 1000.0),
              ])
              let error_value : V = call(
                global_value("Math"),
                "min",
                spread([
                  v(
                    call(global_value("Array"), "from", [
                      call(points, "map", [
                        v(fn(point : V, index : V) -> V {
                          return invoke(distance.val, [
                            sample,
                            point,
                            lookup(
                              points,
                              v(
                                number(combine(index, v(1))).mod(
                                  scalar(points, "length"),
                                ),
                              ),
                            ),
                          ])
                        }),
                      ]),
                    ]),
                  ),
                ]).cast(),
              )
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                v(number(error_value) <= 0.25),
                v("Geometric sample deviation " + string(error_value)),
              ])
              |> ignore
            }
          }
          let fine : V = invoke(
            prop(
              prop(api_bindings, "dependency_8"),
              "importReferenceSvgProfile",
            ),
            [merge([obj([]), options.val, obj([("max_error", v(0.05))])])],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            v(
              scalar(
                prop(prop(prop(fine, "extrusion"), "recipe"), "vertices"),
                "length",
              ) >
              scalar(points, "length"),
            ),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [
              prop(prop(fine, "svg_import"), "approximation_sha256"),
              prop(record, "approximation_sha256"),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [
              prop(prop(fine, "extrusion"), "recipe_sha256"),
              prop(record, "recipe_sha256"),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(prop(fine, "svg_import"), "source"), "sha256"),
            prop(prop(record, "source"), "sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(
                prop(
                  prop(api_bindings, "dependency_10"),
                  "composeReferenceLayout",
                ),
                [
                  call(global_value("JSON"), "parse", [
                    prop(prop(built, "exports"), "layout"),
                  ]),
                ],
              ),
              "geometry_sha256",
            ),
            prop(built, "geometry_sha256"),
          ])
          |> ignore
          for input_format in entries(sequence([v("obj"), v("stl")])) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_11"),
                      "importReferenceMesh",
                    ),
                    [
                      obj([
                        ("input_format", input_format),
                        ("text", lookup(prop(built, "exports"), input_format)),
                        ("units", v("mm")),
                      ]),
                    ],
                  ),
                  "bounds",
                ),
                prop(built, "bounds"),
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
          "absolute repeated groups, comma/sign/exponent grammar, units and closure are explicit",
        ),
        v(fn() -> V {
          let value : V = invoke(build.val, [
            v("M0,0 4e1,0 Q50 15 40 30 C30 42 10 42 0 30 Z"),
          ])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(value, "bounds"), "size"),
              sequence([v(45), v(39), v(8)]),
            ],
          )
          |> ignore
          let repeat : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "parseAbsolutePath"),
            [v("M0 0 L10 0 10 10 Q5 15 0 10 -5 5 0 0 Z")],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(repeat, "segments"), "length"),
            v(4),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(
                invoke(build.val, [v("M0 0L40 0L40 30L0 30L0 0Z")]),
                "svg_import",
              ),
              "removed_closing_endpoint",
            ),
            v(true),
          ])
          |> ignore
          let cm : V = invoke(
            prop(
              prop(api_bindings, "dependency_8"),
              "importReferenceSvgProfile",
            ),
            [
              merge([
                obj([]),
                options.val,
                obj([
                  ("units", v("cm")),
                  ("units_per_svg_unit", v(0.1)),
                  ("max_error", v(0.025)),
                  ("height", v(0.8)),
                ]),
              ]),
            ],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(prop(cm, "bounds"), "size"), sequence([v(45), v(39), v(8)])],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(prop(cm, "svg_import"), "approximation"), "units"),
            v("cm"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(prop(cm, "svg_import"), "approximation"), "vertex_count"),
            prop(
              prop(prop(value, "svg_import"), "approximation"),
              "vertex_count",
            ),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(
                  prop(api_bindings, "dependency_8"),
                  "importReferenceSvgProfile",
                ),
                [merge([obj([]), options.val, obj([("max_error", undef())])])],
              )
            }),
            make(global_value("RegExp"), [v("max_error"), v("")]),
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
          "relative commands, arcs, implicit closure, compound contours, bad numbers and unsupported source semantics reject",
        ),
        v(fn() -> V {
          for
            d in entries(
              sequence([
                v("m0 0 L40 0 L0 30 Z"),
                v("M0 0 A1 1 0 0 0 40 0 L0 30 Z"),
                v("M0 0 H40 V30 Z"),
                v("M0 0 Q20 20 40 0 L0 30"),
                v("M0 0 L40 0 L0 30 Z M5 5 L6 5 L5 6 Z"),
                v("M0 0 L40 0 Z L0 30 Z"),
                v("M0 0 Q1 2 3 Z"),
                v("M0,,0 L40 0 L0 30 Z"),
                v("M,0 0 L40 0 L0 30 Z"),
                v("M0 0 L40 0 L0 30, Z"),
                v("M0 0 L40 0 L0 30 Z,"),
                v("M0 0 L1e400 0 L0 30 Z"),
                v("M0 0 L1e-400 0 L0 30 Z"),
                v("M0 0 LNaN 0 L0 30 Z"),
                v("M0 0 C0 0 0 0 0 0 Z"),
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [v(fn() -> V { return invoke(build.val, [d]) }), undef(), d],
            )
            |> ignore
          }
          for
            changed in entries(
              sequence([
                call(text.val, "replace", [
                  v("<path "),
                  v("<path transform=\"scale(2)\" "),
                ]),
                call(text.val, "replace", [
                  v("<path "),
                  v("<path fill-rule=\"evenodd\" "),
                ]),
                call(text.val, "replace", [
                  v("<path "),
                  v("<path style=\"fill:none\" "),
                ]),
                call(text.val, "replace", [
                  v("<path "),
                  v("<path xmlns=\"urn:foreign\" "),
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
                      "importReferenceSvgProfile",
                    ),
                    [merge([obj([]), options.val, obj([("text", changed)])])],
                  )
                }),
                make(global_value("RegExp"), [
                  v("Unsupported|unsupported"),
                  v(""),
                ]),
              ],
            )
            |> ignore
          }
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(build.val, [v("M0 0 L40 30 L0 30 L40 0 Z")])
            }),
            make(global_value("RegExp"), [
              v("cross|intersect|area|simple|degenerate"),
              v("i"),
            ]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(build.val, [v("M0 0 L40 0 L0 0 L0 30 Z")])
            }),
            make(global_value("RegExp"), [
              v("duplicate|repeated|touch|intersect"),
              v("i"),
            ]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(build.val, [
                v("M0 0 C30 30 -20 30 10 0 L10 -20 L0 -20 Z"),
                obj([("max_error", v(100))]),
              ])
            }),
            make(global_value("RegExp"), [
              v("cross|touch|simple|subdivision"),
              v("i"),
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
          "resource/precision limits never silently relax tolerance or repair degenerate geometry",
        ),
        v(fn() -> V {
          for
            max_error in entries(
              sequence([
                v(0),
                v(-1.0),
                global_value("NaN"),
                global_value("Infinity"),
                v("0.1"),
                v(1.0e-20),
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
                      "importReferenceSvgProfile",
                    ),
                    [
                      merge([
                        obj([]),
                        options.val,
                        obj([("max_error", max_error)]),
                      ]),
                    ],
                  )
                }),
                make(global_value("RegExp"), [v("max_error|tolerance"), v("")]),
              ],
            )
            |> ignore
          }
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(
                  prop(api_bindings, "dependency_8"),
                  "importReferenceSvgProfile",
                ),
                [
                  merge([
                    obj([]),
                    options.val,
                    obj([("max_error", v(0.000001))]),
                  ]),
                ],
              )
            }),
            make(global_value("RegExp"), [v("128|subdivision"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(
                  prop(api_bindings, "dependency_8"),
                  "importReferenceSvgProfile",
                ),
                [
                  merge([
                    obj([]),
                    options.val,
                    obj([("units_per_svg_unit", v(1.0e+308))]),
                  ]),
                ],
              )
            }),
            make(global_value("RegExp"), [v("controls"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(build.val, [v("M0 0 Q20 0 40 0 L0 0 Z")])
            }),
            make(global_value("RegExp"), [
              v("3–128|collinear|area|degenerate"),
              v("i"),
            ]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_7"), "parseAbsolutePath"),
                [
                  combine(
                    combine(
                      v("M0 0 "),
                      call(
                        call(global_value("Array"), "from", [
                          obj([("length", v(513))]),
                          v(fn(__value : V, i : V) -> V {
                            return v("L" + string(combine(i, v(1))) + " 1")
                          }),
                        ]),
                        "join",
                        [v(" ")],
                      ),
                    ),
                    v(" Z"),
                  ),
                ],
              )
            }),
            make(global_value("RegExp"), [v("512"), v("")]),
          ])
          |> ignore
          let parsed : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "parseAbsolutePath"),
            [v("M0 0 Q50 15 40 30 L0 30 Z")],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_7"), "flattenAbsolutePath"),
                [
                  parsed,
                  obj([
                    ("scale", v(1)),
                    ("units", v("bad")),
                    ("max_error", v(0.1)),
                  ]),
                ],
              )
            }),
            make(global_value("RegExp"), [v("units"), v("")]),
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
          "real curved SVG CLI saves recipe/layout/OBJ/STL, reopens edited points and keeps import identity separate",
        ),
        v(fn() -> V {
          promise(() => {
            let dir : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_5"), "default"),
                  "join",
                  [root.val, v("path-cli-")],
                ),
              ])
            })
            let cli : V = @host.checked(() => {
              prop(
                make(global_value("URL"), [
                  v("../bin/moonmold-reference-svg.mjs"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                "pathname",
              )
            })
            let base : V = sequence([
              v("--input"),
              prop(fixture.val, "pathname"),
              v("--element"),
              v("2"),
              v("--units"),
              v("mm"),
              v("--units-per-svg-unit"),
              v("1"),
              v("--coordinate-convention"),
              prop(options.val, "coordinate_convention"),
              v("--max-error"),
              v("0.25"),
              v("--height"),
              v("8"),
              v("--name"),
              prop(options.val, "name"),
            ])
            let runs : V = sequence([])
            let run : V = v(fn(program : V, args : V) -> V {
              let result_value : V = invoke(
                prop(prop(api_bindings, "dependency_4"), "spawnSync"),
                [program, args, obj([("encoding", v("utf8"))])],
              )
              call(runs, "push", [
                obj([
                  ("program", program),
                  ("args", args),
                  ("status", prop(result_value, "status")),
                  ("stderr", prop(result_value, "stderr")),
                ]),
              ])
              |> ignore
              return result_value
            })
            for
              format in entries(
                sequence([
                  v("recipe"),
                  v("layout"),
                  v("import"),
                  v("obj"),
                  v("stl"),
                ]),
              ) {
              let file : V = @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_5"), "default"),
                  "join",
                  [dir, format],
                )
              })
              let result_value : V = @host.checked(() => {
                invoke(run, [
                  prop(global_value("process"), "execPath"),
                  sequence(
                    spread([
                      sequence([cli]),
                      v(call(global_value("Array"), "from", [base])),
                      sequence([v("--format")]),
                      sequence([format]),
                      sequence([v("--output")]),
                      sequence([file]),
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
              let bytes : V = wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  file,
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "ok",
                  [prop(bytes, "length")],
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
                        prop(global_value("process"), "execPath"),
                        sequence(
                          spread([
                            sequence([cli]),
                            v(call(global_value("Array"), "from", [base])),
                            sequence([v("--format")]),
                            sequence([format]),
                            sequence([v("--output")]),
                            sequence([file]),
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
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  wait(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_2"), "readFile"),
                      [file],
                    )
                  }),
                  bytes,
                ],
              )
              |> ignore
            }
            let imported : V = call(global_value("JSON"), "parse", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  call(
                    prop(prop(api_bindings, "dependency_5"), "default"),
                    "join",
                    [dir, v("import")],
                  ),
                  v("utf8"),
                ])
              }),
            ])
            let recipe : V = call(global_value("JSON"), "parse", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  call(
                    prop(prop(api_bindings, "dependency_5"), "default"),
                    "join",
                    [dir, v("recipe")],
                  ),
                  v("utf8"),
                ])
              }),
            ])
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                call(global_value("Buffer"), "from", [
                  prop(prop(imported, "source"), "bytes"),
                  v("base64"),
                ]),
                wait(() => {
                  invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                    fixture.val,
                  ])
                }),
              ],
            )
            |> ignore
            @host.checked(() => put(recipe, "height", v(12))) |> ignore
            @host.checked(() => {
              put(lookup(prop(recipe, "vertices"), v(0)), string(v(0)), v(-2.0))
            })
            |> ignore
            let revised : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_5"), "default"),
                "join",
                [dir, v("revised.profile.json")],
              )
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                revised,
                call(global_value("JSON"), "stringify", [recipe]),
              ])
            })
            |> ignore
            let cli2 : V = @host.checked(() => {
              prop(
                make(global_value("URL"), [
                  v("../bin/moonmold-reference-extrude.mjs"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                "pathname",
              )
            })
            let layout : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_5"), "default"),
                "join",
                [dir, v("revised.layout.json")],
              )
            })
            let reopened : V = @host.checked(() => {
              invoke(run, [
                prop(global_value("process"), "execPath"),
                sequence([
                  cli2,
                  v("--input"),
                  revised,
                  v("--format"),
                  v("layout"),
                  v("--output"),
                  layout,
                ]),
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
            let model : V = {
              let arguments : FixedArray[V] = [
                call(global_value("JSON"), "parse", [
                  wait(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_2"), "readFile"),
                      [layout, v("utf8")],
                    )
                  }),
                ]),
              ]
              @host.checked(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_10"),
                    "composeReferenceLayout",
                  ),
                  arguments,
                )
              })
            }
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(prop(model, "bounds"), "size"),
                  sequence([v(47), v(39), v(12)]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "notEqual",
                [
                  prop(
                    prop(
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_9"),
                          "extrudeReferenceProfile",
                        ),
                        [recipe],
                      ),
                      "extrusion",
                    ),
                    "recipe_sha256",
                  ),
                  prop(imported, "recipe_sha256"),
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
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_9"),
                        "extrudeReferenceProfile",
                      ),
                      [recipe],
                    ),
                    "svg_import",
                  ),
                  undef(),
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
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                call(
                  prop(prop(api_bindings, "dependency_5"), "default"),
                  "join",
                  [dir, v("commands.json")],
                ),
                call(global_value("JSON"), "stringify", [runs, absent, v(2)]),
              ])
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
          "actual loopback HTTP imports curved profiles, exposes tolerance and preserves rejection detail",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let workspace_root : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_5"), "default"),
                  "join",
                  [root.val, v("path-http-")],
                ),
              ])
            })
            let server : V = @host.checked(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_12"),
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
                  make(global_value("RegExp"), [v("svg-max-error"), v("")]),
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
                    v("formnovalidate>Inspect SVG outlines"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            let call_value : V = v(fn(route : V, body : V) -> V {
              return invoke(global_value("fetch"), [
                combine(combine(base, v("/api/reference-profile/")), route),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("content-type", v("application/json"))])),
                  ("body", call(global_value("JSON"), "stringify", [body])),
                ]),
              ])
            })
            let inspected : V = wait(() => {
              invoke(call_value, [v("svg-inspect"), obj([("text", text.val)])])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(inspected, "status"), v(200)],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                lookup(
                  prop(wait(() => call(inspected, "json", [])), "candidates"),
                  v(0),
                ),
                "requires_tolerance",
              ),
              v(true),
            ])
            |> ignore
            let response : V = wait(() => {
              invoke(call_value, [v("svg-import"), options.val])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(response, "status"), v(200)],
              )
            })
            |> ignore
            let built : V = wait(() => call(response, "json", []))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(prop(built, "bounds"), "size"),
                  sequence([v(45), v(39), v(8)]),
                ],
              )
            })
            |> ignore
            let revised : V = wait(() => {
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
                "equal",
                [prop(revised, "status"), v(200)],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  prop(wait(() => call(revised, "json", [])), "bounds"),
                  "size",
                ),
                sequence([v(45), v(39), v(12)]),
              ],
            )
            |> ignore
            let refused : V = wait(() => {
              invoke(call_value, [
                v("svg-import"),
                merge([obj([]), options.val, obj([("max_error", undef())])]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(refused, "status"), v(400)],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
              prop(wait(() => call(refused, "json", [])), "message"),
              make(global_value("RegExp"), [v("max_error"), v("")]),
            ])
            |> ignore
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                call(
                  prop(prop(api_bindings, "dependency_5"), "default"),
                  "join",
                  [workspace_root, v("http-checks.json")],
                ),
                call(global_value("JSON"), "stringify", [
                  obj([
                    ("host", v("127.0.0.1")),
                    ("inspect", v(200)),
                    ("import", v(200)),
                    ("edit", v(200)),
                    ("missing_tolerance", v(400)),
                    (
                      "recipe_sha256",
                      prop(prop(built, "extrusion"), "recipe_sha256"),
                    ),
                    (
                      "approximation_sha256",
                      prop(prop(built, "svg_import"), "approximation_sha256"),
                    ),
                    ("graphical_browser", v(false)),
                  ]),
                  absent,
                  v(2),
                ]),
              ])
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
