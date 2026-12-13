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
let polygon : Ref[V] = Ref(undef())

///|
let from_value : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    fixture.val = @host.checked(() => {
      make(global_value("URL"), [
        v("../fixtures/reference-outlines.svg"),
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
      ("element", v(4)),
      ("units", v("mm")),
      ("units_per_svg_unit", v(1)),
      ("coordinate_convention", v("svg-y-down-to-xy-y-up")),
      ("height", v(8)),
      ("name", v("svg-outline")),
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
    svg.val = v(fn(shape : V, arg_1 : V) -> V {
      let attrs : V = default_value(arg_1, () => v(""))
      return v(
        "<svg xmlns=\"http://www.w3.org/2000/svg\" " +
        string(attrs) +
        ">" +
        string(shape) +
        "</svg>",
      )
    })
    polygon.val = v(fn(arg_0 : V, arg_1 : V) -> V {
      let points : V = default_value(arg_0, () => v("0,0 40,0 40,30 0,30"))
      let attrs : V = default_value(arg_1, () => v(""))
      return v(
        "<polygon points=\"" + string(points) + "\" " + string(attrs) + "/>",
      )
    })
    from_value.val = v(fn(drawing : V, arg_1 : V) -> V {
      let extra : V = default_value(arg_1, () => obj([]))
      return invoke(
        prop(prop(api_bindings, "dependency_7"), "importReferenceSvgProfile"),
        [
          merge([
            obj([]),
            options.val,
            obj([("text", drawing), ("element", v(2))]),
            extra,
            obj([]),
          ]),
        ],
      )
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "inventory lists stable element indices and useful closed/open diagnostics without unit inference",
        ),
        v(fn() -> V {
          let inventory : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "inspectReferenceSvg"),
            [obj([("text", text.val)])],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(inventory, "element_count"),
            v(7),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(inventory, "drawing_element_count"),
            v(4),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(inventory, "drawing_element_type_counts"),
              obj([("polygon", v(1)), ("polyline", v(2)), ("path", v(1))]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(inventory, "candidates"), "map", [
                v(fn(c : V) -> V {
                  return sequence([
                    prop(c, "element_index"),
                    prop(c, "element_id"),
                    prop(c, "vertex_count"),
                    prop(c, "supported"),
                  ])
                }),
              ]),
              sequence([
                sequence([v(4), v("stepped"), v(6), v(true)]),
                sequence([v(5), v("triangle"), v(3), v(true)]),
                sequence([v(6), v("open-guide"), absent, v(false)]),
                sequence([v(7), v("curve-needs-tolerance"), absent, v(true)]),
              ]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(lookup(prop(inventory, "candidates"), v(2)), "reason"),
            make(global_value("RegExp"), [v("explicitly repeat"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(inventory, "viewport_hints"), "width"),
            v("80mm"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(inventory, "source_sha256"),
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
            prop(inventory, "physical_authority"),
            v(false),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            call(global_value("Reflect"), "has", [inventory, v("units")]),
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
          "concave SVG becomes real editable extrusion, layout, OBJ/STL and measurable volume",
        ),
        v(fn() -> V {
          let built : V = invoke(
            prop(
              prop(api_bindings, "dependency_7"),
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
                ("min", sequence([v(0), v(-30.0), v(0)])),
                ("max", sequence([v(40), v(0), v(8)])),
                ("size", sequence([v(40), v(30), v(8)])),
              ]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(built, "extrusion"), "profile_area_mm2"),
            v(700),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(built, "triangle_count"),
            v(20),
          ])
          |> ignore
          let record : V = prop(built, "svg_import")
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(record, "element_index"),
            v(4),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(record, "element_type"),
            v("polygon"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(record, "omitted_drawing_element_count"),
            v(3),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(record, "recipe_sha256"),
            prop(prop(built, "extrusion"), "recipe_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(record, "physical_authority"),
            v(false),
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
                [
                  call(global_value("Buffer"), "from", [
                    prop(prop(record, "source"), "bytes"),
                    v("base64"),
                  ]),
                ],
              ),
              "digest",
              [v("hex")],
            ),
          ])
          |> ignore
          let recipe : V = call(global_value("JSON"), "parse", [
            prop(prop(built, "exports"), "recipe"),
          ])
          let layout : V = call(global_value("JSON"), "parse", [
            prop(prop(built, "exports"), "layout"),
          ])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(record, "recipe"), recipe],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(
                prop(
                  prop(api_bindings, "dependency_8"),
                  "extrudeReferenceProfile",
                ),
                [recipe],
              ),
              "geometry_sha256",
            ),
            prop(built, "geometry_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(
                prop(
                  prop(api_bindings, "dependency_9"),
                  "composeReferenceLayout",
                ),
                [layout],
              ),
              "geometry_sha256",
            ),
            prop(built, "geometry_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(
                prop(
                  prop(api_bindings, "dependency_11"),
                  "measureReferenceVolume",
                ),
                [
                  obj([
                    ("layout", layout),
                    ("instance_ids", sequence([prop(options.val, "name")])),
                  ]),
                ],
              ),
              "shell_sum_volume_mm3",
            ),
            v(5600),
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
                      prop(api_bindings, "dependency_10"),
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
          let changed : V = merge([
            obj([]),
            recipe,
            obj([
              ("height", v(12)),
              (
                "vertices",
                call(prop(recipe, "vertices"), "map", [
                  v(fn(arg_0 : V) -> V {
                    let group_3867 : V = arg_0
                    let x : V = opt(group_3867, "0")
                    let y : V = opt(group_3867, "1")
                    return sequence([v(number(x) * 2.0), y])
                  }),
                ]),
              ),
            ]),
          ])
          let revised : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "extrudeReferenceProfile"),
            [
              call(global_value("JSON"), "parse", [
                call(global_value("JSON"), "stringify", [changed]),
              ]),
            ],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(revised, "bounds"), "size"),
              sequence([v(80), v(30), v(12)]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(revised, "extrusion"), "profile_area_mm2"),
            v(1400),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [
              prop(prop(revised, "extrusion"), "recipe_sha256"),
              prop(record, "recipe_sha256"),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [prop(revised, "geometry_sha256"), prop(built, "geometry_sha256")],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(revised, "svg_import"),
            undef(),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(record, "recipe"), recipe],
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
          "closed polyline and explicit scaling retain origin; viewport hints never alter raw coordinates",
        ),
        v(fn() -> V {
          let triangle : V = invoke(
            prop(
              prop(api_bindings, "dependency_7"),
              "importReferenceSvgProfile",
            ),
            [
              merge([
                obj([]),
                options.val,
                obj([
                  ("element", v(5)),
                  ("units", v("cm")),
                  ("units_per_svg_unit", v(0.1)),
                  ("height", v(2)),
                ]),
              ]),
            ],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(triangle, "bounds"),
              obj([
                ("min", sequence([v(50), v(-20.0), v(0)])),
                ("max", sequence([v(70), v(0), v(20)])),
                ("size", sequence([v(20), v(20), v(20)])),
              ]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(triangle, "svg_import"), "removed_closing_endpoint"),
            v(true),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(prop(triangle, "svg_import"), "source_points"), "length"),
            v(3),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(prop(triangle, "extrusion"), "recipe"), "vertices"),
              sequence([
                sequence([v(5), v(0)]),
                sequence([v(7), v(0)]),
                sequence([v(5), v(-2.0)]),
              ]),
            ],
          )
          |> ignore
          for
            element_4871 in entries(
              call(global_value("Object"), "entries", [
                obj([
                  ("mm", v(1)),
                  ("cm", v(10)),
                  ("m", v(1000)),
                  ("in", v(25.4)),
                ]),
              ]),
            ) {
            let group_4871 : V = element_4871
            let units : V = opt(group_4871, "0")
            let factor : V = opt(group_4871, "1")
            let built : V = invoke(
              prop(
                prop(api_bindings, "dependency_7"),
                "importReferenceSvgProfile",
              ),
              [
                merge([
                  obj([]),
                  options.val,
                  obj([("units", units), ("units_per_svg_unit", v(2))]),
                ]),
              ],
            )
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(prop(built, "bounds"), "size"),
                sequence([
                  v(80.0 * number(factor)),
                  v(60.0 * number(factor)),
                  v(8.0 * number(factor)),
                ]),
              ],
            )
            |> ignore
          }
          let changed_hints : V = call(
            call(text.val, "replace", [
              v("width=\"80mm\""),
              v("width=\"400in\""),
            ]),
            "replace",
            [v("viewBox=\"0 0 80 60\""), v("viewBox=\"-100 -100 5 5\"")],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(
                prop(
                  prop(api_bindings, "dependency_7"),
                  "importReferenceSvgProfile",
                ),
                [merge([obj([]), options.val, obj([("text", changed_hints)])])],
              ),
              "geometry_sha256",
            ),
            prop(
              invoke(
                prop(
                  prop(api_bindings, "dependency_7"),
                  "importReferenceSvgProfile",
                ),
                [options.val],
              ),
              "geometry_sha256",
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
        v(
          "normal XML quoting, entities, BOM, CRLF, exponents and explicit polygon closure preserve source bytes",
        ),
        v(fn() -> V {
          let drawing : V = combine(
            v("﻿<?xml version=\"1.0\" encoding=\"UTF-8\"?>\r\n"),
            invoke(svg.val, [
              v(
                "<!-- café -->\r\n<polygon id='A&amp;B' points='0 0, 4e1 0, 40 3e1, 0 30, 0 0'></polygon>",
              ),
            ]),
          )
          let result_value : V = invoke(from_value.val, [drawing])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(global_value("Buffer"), "from", [
                prop(prop(prop(result_value, "svg_import"), "source"), "bytes"),
                v("base64"),
              ]),
              call(global_value("Buffer"), "from", [drawing]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "svg_import"), "element_id"),
            v("A&B"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "svg_import"), "removed_closing_endpoint"),
            v(true),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(result_value, "bounds"), "size"),
              sequence([v(40), v(30), v(8)]),
            ],
          )
          |> ignore
          let other : V = invoke(from_value.val, [
            call(drawing, "replaceAll", [v("\r\n"), v("\n")]),
          ])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [
              prop(prop(prop(other, "svg_import"), "source"), "sha256"),
              prop(prop(prop(result_value, "svg_import"), "source"), "sha256"),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(other, "geometry_sha256"),
            prop(result_value, "geometry_sha256"),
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
          "transforms, CSS, clipping and hidden-definition contexts report unsupported rather than guessed geometry",
        ),
        v(fn() -> V {
          for
            drawing in entries(
              sequence([
                invoke(svg.val, [
                  invoke(polygon.val, [
                    undef(),
                    v("transform=\"translate(10,20)\""),
                  ]),
                ]),
                invoke(svg.val, [
                  v(
                    "<g transform=\"scale(2)\">" +
                    string(invoke(polygon.val, [])) +
                    "</g>",
                  ),
                ]),
                invoke(svg.val, [
                  invoke(polygon.val, []),
                  v("transform=\"scale(2)\""),
                ]),
                invoke(svg.val, [
                  invoke(polygon.val, [
                    undef(),
                    v("style=\"transform:scale(2)\""),
                  ]),
                ]),
                invoke(svg.val, [
                  invoke(polygon.val, [undef(), v("clip-path=\"url(#clip)\"")]),
                ]),
                invoke(svg.val, [
                  v("<defs>" + string(invoke(polygon.val, [])) + "</defs>"),
                ]),
                invoke(svg.val, [
                  invoke(polygon.val, [undef(), v("class=\"scaled\"")]),
                ]),
              ]),
            ) {
            let candidate : V = lookup(
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_7"),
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
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
              prop(candidate, "reason"),
            ])
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(from_value.val, [
                    drawing,
                    obj([("element", prop(candidate, "element_index"))]),
                  ])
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
              return invoke(from_value.val, [
                invoke(svg.val, [v("<path d=\"M0 0 L40 0 L0 30 Z\"/>")]),
              ])
            }),
            make(global_value("RegExp"), [v("max_error"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(from_value.val, [
                invoke(svg.val, [v("<polyline points=\"0 0 40 0 0 30\"/>")]),
              ])
            }),
            make(global_value("RegExp"), [v("explicitly repeat"), v("")]),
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
          "malformed XML, executable SVG, ambiguous units and invalid geometry reject with clear diagnostics",
        ),
        v(fn() -> V {
          for
            drawing in entries(
              sequence([
                v(""),
                v("<svg>"),
                v("<svg><g></svg>"),
                v("<svg/><svg/>"),
                v("<!DOCTYPE svg><svg/>"),
                invoke(svg.val, [v("<script>ignored()</script>")]),
                invoke(svg.val, [
                  v("<style>polygon{transform:scale(2)}</style>"),
                ]),
                invoke(svg.val, [v("<svg/>")]),
                invoke(svg.val, [
                  invoke(polygon.val, [undef(), v("onclick=\"run()\"")]),
                ]),
                invoke(svg.val, [
                  invoke(polygon.val, [undef(), v("points=\"1 2\"")]),
                ]),
                invoke(svg.val, [invoke(polygon.val, [v("0 0 1")])]),
                invoke(svg.val, [invoke(polygon.val, [v("0 0,40 0,,0 30")])]),
                invoke(svg.val, [invoke(polygon.val, [v("0 0 NaN 0 0 30")])]),
                invoke(svg.val, [invoke(polygon.val, [v("0 0 1e-400 0 0 30")])]),
                invoke(svg.val, [
                  invoke(polygon.val, [v("0 0 20 20 0 20 20 0")]),
                ]),
                invoke(svg.val, [invoke(polygon.val, [v("0 0 20 0 40 0")])]),
                call(v(" "), "repeat", [v(400001)]),
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V { return invoke(from_value.val, [drawing]) }),
                undef(),
                call(drawing, "slice", [v(0), v(100)]),
              ],
            )
            |> ignore
          }
          for
            patch in entries(
              sequence([
                obj([("element", v(0))]),
                obj([("element", v(7))]),
                obj([("element", v(8))]),
                obj([("units", undef())]),
                obj([("units_per_svg_unit", undef())]),
                obj([("units_per_svg_unit", v(0))]),
                obj([("units_per_svg_unit", v(-1.0))]),
                obj([("units_per_svg_unit", global_value("Infinity"))]),
                obj([("units_per_svg_unit", v("1"))]),
                obj([("coordinate_convention", undef())]),
                obj([("coordinate_convention", v("xy-z-up"))]),
                obj([("height", undef())]),
                obj([("name", undef())]),
                obj([("code", v("run"))]),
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
                      "importReferenceSvgProfile",
                    ),
                    [merge([obj([]), options.val, obj([]), patch, obj([])])],
                  )
                }),
              ],
            )
            |> ignore
          }
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_7"), "inspectReferenceSvg"),
                [obj([("text", text.val), ("units", v("mm"))])],
              )
            }),
            make(global_value("RegExp"), [v("Expected"), v("")]),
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
          "real CLI imports, saves exact original bytes, revises recipe and reopens through existing extrusion CLI",
        ),
        v(fn() -> V {
          promise(() => {
            let dir : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_5"), "default"),
                  "join",
                  [root.val, v("cli-")],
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
            let base : V = sequence([
              v("--input"),
              prop(fixture.val, "pathname"),
              v("--element"),
              v("4"),
              v("--units"),
              v("mm"),
              v("--units-per-svg-unit"),
              v("1"),
              v("--coordinate-convention"),
              prop(options.val, "coordinate_convention"),
              v("--height"),
              v("8"),
              v("--name"),
              prop(options.val, "name"),
            ])
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(
                      call(global_value("JSON"), "parse", [
                        prop(
                          invoke(run, [
                            sequence([
                              v("--input"),
                              prop(fixture.val, "pathname"),
                            ]),
                          ]),
                          "stdout",
                        ),
                      ]),
                      "candidates",
                    ),
                    "length",
                  ),
                  v(4),
                ],
              )
            })
            |> ignore
            for
              format in entries(
                sequence([
                  v("recipe"),
                  v("layout"),
                  v("json"),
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
              let executed : V = @host.checked(() => {
                invoke(run, [
                  sequence(
                    spread([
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
                  [prop(executed, "status"), v(0), prop(executed, "stderr")],
                )
              })
              |> ignore
              let output : V = wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  file,
                  v("utf8"),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "ok",
                  [v(scalar(output, "length") > 0.0)],
                )
              })
              |> ignore
              if truthy(v(same(format, v("import")))) {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "deepEqual",
                  [
                    call(global_value("Buffer"), "from", [
                      prop(
                        prop(
                          call(global_value("JSON"), "parse", [output]),
                          "source",
                        ),
                        "bytes",
                      ),
                      v("base64"),
                    ]),
                    wait(() => {
                      invoke(
                        prop(prop(api_bindings, "dependency_2"), "readFile"),
                        [fixture.val],
                      )
                    }),
                  ],
                )
                |> ignore
              }
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      invoke(run, [
                        sequence(
                          spread([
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
                "equal",
                [
                  wait(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_2"), "readFile"),
                      [file, v("utf8")],
                    )
                  }),
                  output,
                ],
              )
              |> ignore
            }
            let profile : V = call(global_value("JSON"), "parse", [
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
            @host.checked(() => put(profile, "height", v(12))) |> ignore
            @host.checked(() => {
              put(
                profile,
                "vertices",
                call(prop(profile, "vertices"), "map", [
                  v(fn(arg_0 : V) -> V {
                    let group_9737 : V = arg_0
                    let x : V = opt(group_9737, "0")
                    let y : V = opt(group_9737, "1")
                    return sequence([v(2.0 * number(x)), y])
                  }),
                ]),
              )
            })
            |> ignore
            let revised_file : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_5"), "default"),
                "join",
                [dir, v("revised.profile.json")],
              )
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                revised_file,
                combine(
                  call(global_value("JSON"), "stringify", [
                    profile,
                    absent,
                    v(2),
                  ]),
                  v("\n"),
                ),
              ])
            })
            |> ignore
            let extrude_cli : V = @host.checked(() => {
              prop(
                make(global_value("URL"), [
                  v("../bin/moonmold-reference-extrude.mjs"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                "pathname",
              )
            })
            for
              format in entries(
                sequence([
                  v("layout"),
                  v("recipe"),
                  v("json"),
                  v("obj"),
                  v("stl"),
                ]),
              ) {
              let file : V = @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_5"), "default"),
                  "join",
                  [dir, v("revised." + string(format))],
                )
              })
              let execution : V = @host.checked(() => {
                invoke(prop(prop(api_bindings, "dependency_4"), "spawnSync"), [
                  prop(global_value("process"), "execPath"),
                  sequence([
                    extrude_cli,
                    v("--input"),
                    revised_file,
                    v("--format"),
                    format,
                    v("--output"),
                    file,
                  ]),
                  obj([("encoding", v("utf8"))]),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(execution, "status"), v(0), prop(execution, "stderr")],
                )
              })
              |> ignore
            }
            let reopened : V = {
              let arguments : FixedArray[V] = [
                call(global_value("JSON"), "parse", [
                  wait(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_2"), "readFile"),
                      [
                        call(
                          prop(prop(api_bindings, "dependency_5"), "default"),
                          "join",
                          [dir, v("revised.layout")],
                        ),
                        v("utf8"),
                      ],
                    )
                  }),
                ]),
              ]
              @host.checked(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_9"),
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
                  prop(prop(reopened, "bounds"), "size"),
                  sequence([v(80), v(30), v(12)]),
                ],
              )
            })
            |> ignore
            let revised : V = call(global_value("JSON"), "parse", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  call(
                    prop(prop(api_bindings, "dependency_5"), "default"),
                    "join",
                    [dir, v("revised.json")],
                  ),
                  v("utf8"),
                ])
              }),
            ])
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(revised, "geometry_sha256"),
                  prop(reopened, "geometry_sha256"),
                ],
              )
            })
            |> ignore
            let record : V = call(global_value("JSON"), "parse", [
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
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "notEqual",
                [
                  prop(record, "recipe_sha256"),
                  prop(prop(revised, "extrusion"), "recipe_sha256"),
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
            for
              args in entries(
                sequence([
                  base,
                  sequence(
                    spread([
                      v(call(global_value("Array"), "from", [base])),
                      sequence([v("--format")]),
                      sequence([v("mesh")]),
                    ]).cast(),
                  ),
                  sequence(
                    spread([
                      v(call(global_value("Array"), "from", [base])),
                      sequence([v("--format")]),
                      sequence([v("recipe")]),
                      sequence([v("--element")]),
                      sequence([v("5")]),
                    ]).cast(),
                  ),
                  sequence([v("--input"), dir]),
                ]),
              ) {
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(invoke(run, [args]), "status"), v(1)],
                )
              })
              |> ignore
            }
            let invalid : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_5"), "default"),
                "join",
                [dir, v("invalid.svg")],
              )
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                invalid,
                call(global_value("Buffer"), "from", [sequence([v(255)])]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    invoke(run, [sequence([v("--input"), invalid])]),
                    "status",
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
        invoke(prop(prop(api_bindings, "dependency_1"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "actual operator HTTP serves SVG intake, imports the source, and preserves meaningful rejection errors",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let workspace_root : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_5"), "default"),
                  "join",
                  [root.val, v("http-")],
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
            let page : V = wait(() => {
              invoke(global_value("fetch"), [
                combine(base, v("/reference-profile")),
              ])
            })
            call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
              wait(() => call(page, "text", [])),
              make(global_value("RegExp"), [v("Inspect SVG outlines"), v("")]),
            ])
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
                prop(wait(() => call(inspected, "json", [])), "candidates"),
                "length",
              ),
              v(4),
            ])
            |> ignore
            let imported : V = wait(() => {
              invoke(call_value, [v("svg-import"), options.val])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(imported, "status"), v(200)],
              )
            })
            |> ignore
            let built : V = wait(() => call(imported, "json", []))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(prop(built, "bounds"), "size"),
                  sequence([v(40), v(30), v(8)]),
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
                sequence([v(40), v(30), v(12)]),
              ],
            )
            |> ignore
            let invalid : V = wait(() => {
              invoke(call_value, [
                v("svg-import"),
                merge([obj([]), options.val, obj([("element", v(6))])]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(invalid, "status"), v(400)],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
              prop(wait(() => call(invalid, "json", [])), "message"),
              make(global_value("RegExp"), [v("explicitly repeat"), v("")]),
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
