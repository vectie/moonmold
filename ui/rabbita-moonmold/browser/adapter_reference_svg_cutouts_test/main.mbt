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
  then_value,
  wait,
  promise,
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
let volume : Ref[V] = Ref(undef())

///|
let near : Ref[V] = Ref(undef())

///|
fn harness(html : V, base : V) -> V {
  let nodes : V = make(global_value("Map"), [])
  let blobs : V = make(global_value("Map"), [])
  let calls : V = sequence([])
  let mut serial : V = v(0)
  let state : V = obj([("hold", absent), ("tamper", absent)])
  let el : V = v(fn(id : V) -> V {
    if truthy(v(!truthy(call(nodes, "has", [id])))) {
      call(nodes, "set", [
        id,
        obj([
          ("value", v("")),
          ("disabled", v(false)),
          ("children", sequence([])),
          ("files", sequence([])),
          ("handlers", obj([])),
          ("width", v(560)),
          ("height", v(440)),
          ("textContent", v("")),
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
            "getContext",
            v(fn() -> V {
              return obj([
                ("clearRect", v(fn() -> V { undef() })),
                ("beginPath", v(fn() -> V { undef() })),
                ("moveTo", v(fn() -> V { undef() })),
                ("lineTo", v(fn() -> V { undef() })),
                ("stroke", v(fn() -> V { undef() })),
              ])
            }),
          ),
        ]),
      ])
      |> ignore
    }
    return call(nodes, "get", [id])
  })
  put(invoke(el, [v("profile-name")]), "value", prop(options.val, "name"))
  |> ignore
  put(invoke(el, [v("units")]), "value", v("mm")) |> ignore
  put(invoke(el, [v("height")]), "value", v("8")) |> ignore
  put(invoke(el, [v("points")]), "value", v("[[0,0],[40,0],[40,30],[0,30]]"))
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_5"), "runInNewContext"), [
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
          ("getElementById", el),
          ("createElement", v(fn() -> V { return obj([]) })),
        ]),
      ),
      ("Blob", global_value("Blob")),
      ("TextDecoder", global_value("TextDecoder")),
      (
        "URL",
        obj([
          (
            "createObjectURL",
            v(fn(blob : V) -> V {
              let id : V = combine(
                v("blob:"),
                {
                  serial = combine(serial, v(1))
                  serial
                },
              )
              call(blobs, "set", [id, blob]) |> ignore
              return id
            }),
          ),
          ("revokeObjectURL", v(fn() -> V { undef() })),
        ]),
      ),
      (
        "fetch",
        v(fn(url : V, opts : V) -> V {
          promise(() => {
            @host.checked(() => {
              call(calls, "push", [
                obj([
                  ("url", url),
                  (
                    "input",
                    call(global_value("JSON"), "parse", [prop(opts, "body")]),
                  ),
                ]),
              ])
            })
            |> ignore
            let response : V = wait(() => {
              invoke(global_value("fetch"), [combine(base, url), opts])
            })
            if truthy(prop(state, "hold")) {
              let hold : V = prop(state, "hold")
              @host.checked(() => put(state, "hold", absent)) |> ignore
              @host.checked(() => call(hold, "ready", [])) |> ignore
              wait(() => prop(hold, "wait")) |> ignore
            }
            if truthy(
                @host.checked(() => {
                  then_value(prop(state, "tamper"), () => {
                    call(url, "endsWith", [v("svg-import")])
                  })
                }),
              ) {
              let next : V = wait(() => call(response, "json", []))
              @host.checked(() => call(state, "tamper", [next])) |> ignore
              return obj([
                ("ok", prop(response, "ok")),
                ("json", v(fn() -> V { promise(() => { return next }) })),
              ])
            }
            return response
          })
        }),
      ),
    ]),
  ])
  |> ignore
  return obj([
    ("el", el),
    ("state", state),
    ("calls", calls),
    (
      "build",
      v(fn() -> V {
        return call(
          prop(invoke(el, [v("profile-form")]), "handlers"),
          "submit",
          [obj([("preventDefault", v(fn() -> V { undef() }))])],
        )
      }),
    ),
    (
      "import",
      v(fn() -> V {
        return call(prop(invoke(el, [v("svg-import")]), "handlers"), "click", [])
      }),
    ),
    (
      "change",
      v(fn(id : V, value : V) -> V {
        put(invoke(el, [id]), "value", invoke(global_value("String"), [value]))
        |> ignore
        call(
          prop(invoke(el, [id]), "handlers"),
          string(
            if truthy(
                call(
                  sequence([
                    v("svg-element"),
                    v("svg-opening"),
                    v("svg-convention"),
                  ]),
                  "includes",
                  [id],
                ),
              ) {
              v("change")
            } else {
              v("input")
            },
          ),
          [],
        )
        |> ignore
        undef()
      }),
    ),
    (
      "inspect",
      v(fn() -> V {
        promise(() => {
          let bytes : V = @host.checked(() => {
            call(global_value("Buffer"), "from", [text.val])
          })
          @host.checked(() => {
            put(
              invoke(el, [v("svg-file")]),
              "files",
              sequence([
                obj([
                  ("size", prop(bytes, "length")),
                  (
                    "arrayBuffer",
                    v(fn() -> V { promise(() => { return bytes }) }),
                  ),
                ]),
              ]),
            )
          })
          |> ignore
          wait(() => {
            call(prop(invoke(el, [v("svg-form")]), "handlers"), "submit", [
              obj([("preventDefault", v(fn() -> V { undef() }))]),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ),
    (
      "saved",
      v(fn(suffix : V) -> V {
        promise(() => {
          let link : V = @host.checked(() => {
            call(prop(invoke(el, [v("downloads")]), "children"), "find", [
              v(fn(x : V) -> V {
                return call(prop(x, "download"), "endsWith", [suffix])
              }),
            ])
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
              link, suffix,
            ])
          })
          |> ignore
          return @host.checked(() => {
            call(call(blobs, "get", [prop(link, "href")]), "text", [])
          })
        })
      }),
    ),
    (
      "json",
      @host.wrap_method(fn(receiver : V, args_list : V) -> V {
        promise(() => {
          let suffix : V = @host.prop(args_list, "0")
          return call(global_value("JSON"), "parse", [
            wait(() => call(receiver, "saved", [suffix])),
          ])
        })
      }),
    ),
    (
      "open",
      v(fn(recipe : V) -> V {
        promise(() => {
          let bytes : V = @host.checked(() => {
            call(global_value("Buffer"), "from", [
              call(global_value("JSON"), "stringify", [recipe]),
            ])
          })
          @host.checked(() => {
            put(
              invoke(el, [v("profile-file")]),
              "files",
              sequence([
                obj([
                  ("size", prop(bytes, "length")),
                  (
                    "arrayBuffer",
                    v(fn() -> V { promise(() => { return bytes }) }),
                  ),
                ]),
              ]),
            )
          })
          |> ignore
          wait(() => {
            call(prop(invoke(el, [v("open-form")]), "handlers"), "submit", [
              obj([("preventDefault", v(fn() -> V { undef() }))]),
            ])
          })
          |> ignore
          undef()
        })
      }),
    ),
    (
      "hold",
      v(fn() -> V {
        let mut ready : V = undef()
        let mut release : V = undef()
        let started : V = make(global_value("Promise"), [
          v(fn(r : V) -> V {
            ({
              ready = r
              ready
            })
            |> ignore
            undef()
          }),
        ])
        put(
          state,
          "hold",
          obj([
            ("ready", ready),
            (
              "wait",
              make(global_value("Promise"), [
                v(fn(r : V) -> V {
                  ({
                    release = r
                    release
                  })
                  |> ignore
                  undef()
                }),
              ]),
            ),
          ]),
        )
        |> ignore
        return obj([("started", started), ("release", release)])
      }),
    ),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    fixture.val = @host.checked(() => {
      make(global_value("URL"), [
        v("../fixtures/reference-opening.svg"),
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
      ("opening_element", v(3)),
      ("units", v("mm")),
      ("units_per_svg_unit", v(1)),
      ("coordinate_convention", v("svg-y-down-to-xy-y-up")),
      ("height", v(8)),
      ("name", v("svg-opening")),
    ])
    root.val = @host.checked(() => {
      coalesce(
        prop(prop(global_value("process"), "env"), "MOONMOLD_SVG_TEST_ROOT"),
        () => {
          call(prop(prop(api_bindings, "dependency_7"), "default"), "join", [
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
    volume.val = v(fn(result_value : V) -> V {
      return prop(
        invoke(
          prop(prop(api_bindings, "dependency_11"), "measureReferenceVolume"),
          [
            obj([
              (
                "layout",
                call(global_value("JSON"), "parse", [
                  prop(prop(result_value, "exports"), "layout"),
                ]),
              ),
              ("instance_ids", sequence([prop(result_value, "name")])),
            ]),
          ],
        ),
        "shell_sum_volume_mm3",
      )
    })
    near.val = v(fn(actual : V, expected : V) -> V {
      return call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        v(
          number(
            call(global_value("Math"), "abs", [
              v(number(actual) - number(expected)),
            ]),
          ) <
          1.0e-8 *
          number(
            call(global_value("Math"), "max", [
              v(1),
              call(global_value("Math"), "abs", [expected]),
            ]),
          ),
        ),
        v(string(actual) + " != " + string(expected)),
      ])
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "explicit SVG opening retains both selections and exact source, with closed manifold geometry and editable v2 recipe",
        ),
        v(fn() -> V {
          let before : V = invoke(global_value("structuredClone"), [options.val])
          let built : V = invoke(
            prop(
              prop(api_bindings, "dependency_8"),
              "importReferenceSvgProfile",
            ),
            [options.val],
          )
          let record : V = prop(built, "svg_import")
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(record, "contract_id"),
            prop(
              prop(api_bindings, "dependency_8"),
              "SVG_CUTOUT_IMPORT_CONTRACT",
            ),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(prop(built, "extrusion"), "recipe"), "contract_id"),
            prop(
              prop(api_bindings, "dependency_9"),
              "EXTRUSION_CUTOUT_CONTRACT",
            ),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              sequence([
                prop(record, "element_index"),
                prop(record, "element_id"),
                prop(record, "element_type"),
              ]),
              sequence([v(2), v("plate"), v("polygon")]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              sequence([
                prop(prop(record, "opening"), "element_index"),
                prop(prop(record, "opening"), "element_id"),
                prop(prop(record, "opening"), "element_type"),
              ]),
              sequence([v(3), v("opening"), v("polyline")]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(record, "opening"), "removed_closing_endpoint"),
            v(true),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(record, "omitted_drawing_element_count"),
            v(2),
          ])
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
            prop(prop(record, "source"), "byte_length"),
            call(global_value("Buffer"), "byteLength", [text.val]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(record, "viewport_hints"), "width"),
            v("400mm"),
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
              prop(built, "bounds"),
              obj([
                ("min", sequence([v(10), v(-50.0), v(0)])),
                ("max", sequence([v(50), v(-20.0), v(8)])),
                ("size", sequence([v(40), v(30), v(8)])),
              ]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(record, "recipe"), "cutout"),
              sequence([
                sequence([v(20), v(-30.0)]),
                sequence([v(40), v(-30.0)]),
                sequence([v(40), v(-40.0)]),
                sequence([v(20), v(-40.0)]),
              ]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(built, "extrusion"), "profile_area_mm2"),
            v(1000),
          ])
          |> ignore
          invoke(near.val, [invoke(volume.val, [built]), v(8000)]) |> ignore
          let edges : V = make(global_value("Map"), [])
          let mut signed : V = v(0)
          for element_2879 in entries(prop(built, "triangles")) {
            let group_2879 : V = element_2879
            let i : V = opt(group_2879, "0")
            let j : V = opt(group_2879, "1")
            let k : V = opt(group_2879, "2")
            for
              element_2926 in entries(
                sequence([sequence([i, j]), sequence([j, k]), sequence([k, i])]),
              ) {
              let group_2926 : V = element_2926
              let a : V = opt(group_2926, "0")
              let b : V = opt(group_2926, "1")
              let key : V = call(
                sequence([
                  call(global_value("Math"), "min", [a, b]),
                  call(global_value("Math"), "max", [a, b]),
                ]),
                "join",
                [v(",")],
              )
              let count : V = coalesce(call(edges, "get", [key]), () => {
                sequence([v(0), v(0)])
              })
              ({
                let prior = lookup(count, v(0))
                put(count, string(v(0)), combine(lookup(count, v(0)), v(1)))
                |> ignore
                prior
              })
              |> ignore
              put(
                count,
                string(v(1)),
                combine(
                  lookup(count, v(1)),
                  if truthy(v(number(a) < number(b))) {
                    v(1)
                  } else {
                    v(-1.0)
                  },
                ),
              )
              |> ignore
              call(edges, "set", [key, count]) |> ignore
            }
            let a : V = lookup(prop(built, "vertices"), i)
            let b : V = lookup(prop(built, "vertices"), j)
            let c : V = lookup(prop(built, "vertices"), k)
            ({
              signed = combine(
                signed,
                v(
                  number(
                    combine(
                      combine(
                        v(
                          number(lookup(a, v(0))) *
                          (
                            number(lookup(b, v(1))) * number(lookup(c, v(2))) -
                            number(lookup(b, v(2))) * number(lookup(c, v(1)))
                          ),
                        ),
                        v(
                          number(lookup(a, v(1))) *
                          (
                            number(lookup(b, v(2))) * number(lookup(c, v(0))) -
                            number(lookup(b, v(0))) * number(lookup(c, v(2)))
                          ),
                        ),
                      ),
                      v(
                        number(lookup(a, v(2))) *
                        (
                          number(lookup(b, v(0))) * number(lookup(c, v(1))) -
                          number(lookup(b, v(1))) * number(lookup(c, v(0)))
                        ),
                      ),
                    ),
                  ) /
                  6.0,
                ),
              )
              signed
            })
            |> ignore
          }
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(
              sequence(
                spread([
                  v(
                    call(global_value("Array"), "from", [
                      call(edges, "values", []),
                    ]),
                  ),
                ]).cast(),
              ),
              "every",
              [
                v(fn(arg_0 : V) -> V {
                  let group_3371 : V = arg_0
                  let count : V = opt(group_3371, "0")
                  let balance : V = opt(group_3371, "1")
                  return then_value(v(same(count, v(2))), () => {
                    v(same(balance, v(0)))
                  })
                }),
              ],
            ),
          ])
          |> ignore
          invoke(near.val, [signed, v(8000)]) |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(
                prop(
                  prop(api_bindings, "dependency_9"),
                  "extrudeReferenceProfile",
                ),
                [
                  call(global_value("JSON"), "parse", [
                    prop(prop(built, "exports"), "recipe"),
                  ]),
                ],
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
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(record, "recipe_sha256"),
            prop(prop(built, "extrusion"), "recipe_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(record, "geometry_sha256"),
            prop(built, "geometry_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(record, "layout_sha256"),
            prop(built, "layout_sha256"),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [options.val, before],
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
          "straight-edge role combinations, either winding and shared unit/scale transformations do not infer holes",
        ),
        v(fn() -> V {
          let shapes : V = v(fn(outer : V, opening : V) -> V {
            return v(
              "<svg><" + string(outer) + "/><" + string(opening) + "/></svg>",
            )
          })
          for
            outer in entries(
              sequence([
                v("polygon id=\"same\" points=\"10,20 50,20 50,50 10,50\""),
                v("polyline points=\"10,20 10,50 50,50 50,20 10,20\""),
                v("rect x=\"10\" y=\"20\" width=\"40\" height=\"30\""),
              ]),
            ) {
            for
              opening in entries(
                sequence([
                  v("polygon id=\"same\" points=\"20,30 20,40 40,40 40,30\""),
                  v("polyline points=\"20,30 40,30 40,40 20,40 20,30\""),
                  v(
                    "rect x=\"20\" y=\"30\" width=\"20\" height=\"10\" rx=\"0\"",
                  ),
                ]),
              ) {
              let result_value : V = invoke(
                prop(
                  prop(api_bindings, "dependency_8"),
                  "importReferenceSvgProfile",
                ),
                [
                  merge([
                    obj([]),
                    options.val,
                    obj([("text", invoke(shapes, [outer, opening]))]),
                  ]),
                ],
              )
              invoke(near.val, [invoke(volume.val, [result_value]), v(8000)])
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(result_value, "svg_import"),
                    "omitted_drawing_element_count",
                  ),
                  v(0),
                ],
              )
              |> ignore
            }
          }
          for
            element_4677 in entries(
              call(global_value("Object"), "entries", [
                obj([
                  ("mm", v(1)),
                  ("cm", v(10)),
                  ("m", v(1000)),
                  ("in", v(25.4)),
                ]),
              ]),
            ) {
            let group_4677 : V = element_4677
            let units : V = opt(group_4677, "0")
            let factor : V = opt(group_4677, "1")
            let result_value : V = invoke(
              prop(
                prop(api_bindings, "dependency_8"),
                "importReferenceSvgProfile",
              ),
              [
                merge([
                  obj([]),
                  options.val,
                  obj([("units", units), ("units_per_svg_unit", v(0.5))]),
                ]),
              ],
            )
            invoke(near.val, [
              prop(prop(result_value, "extrusion"), "profile_area_mm2"),
              v(
                250.0 *
                number(call(global_value("Math"), "pow", [factor, v(2)])),
              ),
            ])
            |> ignore
            invoke(near.val, [
              invoke(volume.val, [result_value]),
              v(
                2000.0 *
                number(call(global_value("Math"), "pow", [factor, v(3)])),
              ),
            ])
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(prop(prop(result_value, "extrusion"), "recipe"), "cutout"),
                sequence([
                  sequence([v(10), v(-15.0)]),
                  sequence([v(20), v(-15.0)]),
                  sequence([v(20), v(-20.0)]),
                  sequence([v(10), v(-20.0)]),
                ]),
              ],
            )
            |> ignore
          }
          let group_5064 : V = options.val
          let _opening_element : V = prop(group_5064, "opening_element")
          let single : V = without(group_5064, ["opening_element"])
          let solid : V = invoke(
            prop(
              prop(api_bindings, "dependency_8"),
              "importReferenceSvgProfile",
            ),
            [single],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(prop(solid, "extrusion"), "recipe"), "contract_id"),
            v("moonmold.reference-profile-extrusion.v1"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(solid, "extrusion"), "profile_area_mm2"),
            v(1200),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(solid, "svg_import"), "opening"),
            undef(),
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
          "ambiguous selections, unsupported shapes and invalid ring relationships reject without repairs",
        ),
        v(fn() -> V {
          for
            patch in entries(
              sequence([
                obj([("opening_element", absent)]),
                obj([("opening_element", v(0))]),
                obj([("opening_element", v(2))]),
                obj([("opening_element", v(2.5))]),
                obj([("opening_element", v("3"))]),
                obj([("opening_element", v(99))]),
                obj([("opening_element", v(1))]),
                obj([("opening_element", v(5))]),
                obj([("element", v(5))]),
                obj([("units", v("px"))]),
                obj([("units_per_svg_unit", v(0))]),
                obj([("coordinate_convention", v("guess"))]),
                obj([("max_error", v(0.1))]),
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
                    [merge([obj([]), options.val, obj([]), patch, obj([])])],
                  )
                }),
              ],
            )
            |> ignore
          }
          let outer : V = v("<polygon points=\"0,0 40,0 40,30 0,30\"/>")
          for
            opening in entries(
              sequence([
                v("<polygon points=\"40,10 50,10 50,20 40,20\"/>"),
                v("<polygon points=\"35,10 45,10 45,20 35,20\"/>"),
                v("<polygon points=\"50,10 60,10 60,20 50,20\"/>"),
                v("<polygon points=\"10,10 30,20 10,20 30,10\"/>"),
                v("<polygon points=\"10,10 20,10 30,10\"/>"),
                v("<polygon points=\"10,10 10,10 30,20\"/>"),
                v("<polyline points=\"10,10 30,10 30,20 10,20\"/>"),
                v(
                  "<rect x=\"10\" y=\"10\" width=\"20\" height=\"10\" rx=\"1\"/>",
                ),
                v(
                  "<polygon points=\"10,10 30,10 30,20 10,20\" transform=\"translate(1)\"/>",
                ),
                v("<path d=\"M10 10 L30 10 L30 20 L10 20 Z\"/>"),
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
                        obj([
                          (
                            "text",
                            v(
                              "<svg>" +
                              string(outer) +
                              string(opening) +
                              "</svg>",
                            ),
                          ),
                        ]),
                      ]),
                    ],
                  )
                }),
                opening,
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
                    obj([
                      (
                        "text",
                        v(
                          "<svg><polygon points=\"0,0 40,0 40,30 25,30 25,10 15,10 15,30 0,30\"/><polygon points=\"5,20 35,20 35,25 5,25\"/></svg>",
                        ),
                      ),
                    ]),
                  ]),
                ],
              )
            }),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_8"),
                    "inspectReferenceSvg",
                  ),
                  [obj([("text", text.val)])],
                ),
                "candidates",
              ),
              "length",
            ),
            v(4),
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
          "CLI imports explicit opening, saves source record and reopens a revised recipe with source unchanged",
        ),
        v(fn() -> V {
          promise(() => {
            let dir : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_7"), "default"),
                  "join",
                  [root.val, v("opening-cli-")],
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
            let args : V = sequence([
              v("--input"),
              prop(fixture.val, "pathname"),
              v("--element"),
              v("2"),
              v("--opening-element"),
              v("3"),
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
            let saved_path : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_7"), "default"),
                "join",
                [dir, v("import.json")],
              )
            })
            let imported : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_4"), "spawnSync"), [
                prop(global_value("process"), "execPath"),
                sequence(
                  spread([
                    sequence([cli]),
                    v(call(global_value("Array"), "from", [args])),
                    sequence([v("--format")]),
                    sequence([v("json")]),
                    sequence([v("--output")]),
                    sequence([saved_path]),
                  ]).cast(),
                ),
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
            let saved : V = call(global_value("JSON"), "parse", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  saved_path,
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
                    prop(prop(saved, "svg_import"), "opening"),
                    "element_index",
                  ),
                  v(3),
                ],
              )
            })
            |> ignore
            let revised : V = @host.checked(() => {
              call(global_value("JSON"), "parse", [
                prop(prop(saved, "exports"), "recipe"),
              ])
            })
            @host.checked(() => {
              put(lookup(prop(revised, "cutout"), v(0)), string(v(0)), v(22))
            })
            |> ignore
            @host.checked(() => put(revised, "height", v(12))) |> ignore
            let recipe_path : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_7"), "default"),
                "join",
                [dir, v("edited.profile.json")],
              )
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                recipe_path,
                call(global_value("JSON"), "stringify", [revised]),
              ])
            })
            |> ignore
            let reopened : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_4"), "spawnSync"), [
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
                  recipe_path,
                  v("--format"),
                  v("json"),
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
                      call(global_value("JSON"), "parse", [
                        prop(reopened, "stdout"),
                      ]),
                      "extrusion",
                    ),
                    "recipe",
                  ),
                  revised,
                ],
              )
            })
            |> ignore
            let duplicate : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_4"), "spawnSync"), [
                prop(global_value("process"), "execPath"),
                sequence(
                  spread([
                    sequence([cli]),
                    v(call(global_value("Array"), "from", [args])),
                    sequence([v("--format")]),
                    sequence([v("json")]),
                    sequence([v("--output")]),
                    sequence([saved_path]),
                  ]).cast(),
                ),
                obj([("encoding", v("utf8"))]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "notEqual",
                [prop(duplicate, "status"), v(0)],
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
            for bad in entries(sequence([v("0"), v("2"), v("3.5"), v("3junk")])) {
              let invalid : V = @host.checked(() => {
                sequence(
                  spread([v(call(global_value("Array"), "from", [args]))]).cast(),
                )
              })
              @host.checked(() => {
                put(
                  invalid,
                  string(
                    combine(
                      call(invalid, "indexOf", [v("--opening-element")]),
                      v(1),
                    ),
                  ),
                  bad,
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "notEqual",
                  [
                    prop(
                      invoke(
                        prop(prop(api_bindings, "dependency_4"), "spawnSync"),
                        [
                          prop(global_value("process"), "execPath"),
                          sequence(
                            spread([
                              sequence([cli]),
                              v(call(global_value("Array"), "from", [invalid])),
                              sequence([v("--format")]),
                              sequence([v("recipe")]),
                            ]).cast(),
                          ),
                        ],
                      ),
                      "status",
                    ),
                    v(0),
                  ],
                )
              })
              |> ignore
            }
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "notEqual",
                [
                  prop(
                    invoke(
                      prop(prop(api_bindings, "dependency_4"), "spawnSync"),
                      [
                        prop(global_value("process"), "execPath"),
                        sequence([
                          cli,
                          v("--input"),
                          prop(fixture.val, "pathname"),
                          v("--opening-element"),
                          v("3"),
                          v("--format"),
                          v("inventory"),
                        ]),
                      ],
                    ),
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
        invoke(prop(prop(api_bindings, "dependency_1"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "production profile UI over actual HTTP imports both rings, edits, saves and independently reopens the actual recipe",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let workspace_root : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_7"), "default"),
                  "join",
                  [root.val, v("opening-ui-")],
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
                      call(server, "close", [resolve]) |> ignore
                      call(server, "closeAllConnections", []) |> ignore
                      undef()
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
            let response : V = wait(() => {
              invoke(global_value("fetch"), [
                combine(base, v("/reference-profile")),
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
            let html : V = wait(() => call(response, "text", []))
            let ui : V = @host.checked(() => harness(html, base))
            wait(() => call(ui, "build", [])) |> ignore
            wait(() => call(ui, "inspect", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(ui, "el", [v("svg-opening")]), "value"), v("")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(call(ui, "el", [v("svg-opening")]), "children"),
                    "length",
                  ),
                  v(4),
                ],
              )
            })
            |> ignore
            @host.checked(() => call(ui, "change", [v("svg-scale"), v(1)]))
            |> ignore
            @host.checked(() => {
              call(ui, "change", [
                v("svg-convention"),
                prop(options.val, "coordinate_convention"),
              ])
            })
            |> ignore
            @host.checked(() => call(ui, "change", [v("svg-opening"), v(3)]))
            |> ignore
            wait(() => call(ui, "import", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(call(prop(ui, "calls"), "at", [v(-1.0)]), "input"),
                    "opening_element",
                  ),
                  v(3),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(ui, "el", [v("status")]), "textContent"),
                  make(global_value("RegExp"), [
                    v("with opening element 3"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            let imported : V = wait(() => call(ui, "json", [v(".profile.json")]))
            let original_record : V = wait(() => {
              call(ui, "json", [v(".svg-import-record.json")])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(global_value("JSON"), "parse", [
                    prop(call(ui, "el", [v("cutout")]), "value"),
                  ]),
                  prop(imported, "cutout"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(imported, "contract_id"),
                  prop(
                    prop(api_bindings, "dependency_9"),
                    "EXTRUSION_CUTOUT_CONTRACT",
                  ),
                ],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => call(ui, "saved", [v(".original.svg")])),
              text.val,
            ])
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(prop(original_record, "opening"), "element_id"),
                  v("opening"),
                ],
              )
            })
            |> ignore
            let first_links : V = @host.checked(() => {
              prop(call(ui, "el", [v("downloads")]), "children")
            })
            @host.checked(() => {
              call(ui, "change", [
                v("cutout"),
                v("[[22,-30],[38,-30],[38,-40],[22,-40]]"),
              ])
            })
            |> ignore
            @host.checked(() => call(ui, "change", [v("height"), v(12)]))
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("downloads")]), "children"),
                  first_links,
                ],
              )
            })
            |> ignore
            wait(() => call(ui, "build", [])) |> ignore
            let edited : V = wait(() => call(ui, "json", [v(".profile.json")]))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(edited, "height"), v(12)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(call(ui, "el", [v("downloads")]), "children"),
                    "length",
                  ),
                  v(5),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(original_record, "recipe"), "height"), v(8)],
              )
            })
            |> ignore
            let fresh : V = @host.checked(() => harness(html, base))
            wait(() => call(fresh, "open", [edited])) |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(fresh, "json", [v(".profile.json")])), edited],
            )
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(global_value("JSON"), "parse", [
                    prop(call(fresh, "el", [v("cutout")]), "value"),
                  ]),
                  prop(edited, "cutout"),
                ],
              )
            })
            |> ignore
            let layout : V = wait(() => call(fresh, "json", [v(".layout.json")]))
            @host.checked(() => {
              invoke(near.val, [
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
                v(12480),
              ])
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_10"),
                    "composeReferenceLayout",
                  ),
                  [layout],
                ),
                "geometry_sha256",
              ),
              prop(
                wait(() => call(fresh, "json", [v(".extrusion-report.json")])),
                "geometry_sha256",
              ),
            ])
            |> ignore
            let links : V = @host.checked(() => {
              prop(call(ui, "el", [v("downloads")]), "children")
            })
            @host.checked(() => call(ui, "change", [v("svg-opening"), v(2)]))
            |> ignore
            wait(() => call(ui, "import", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(ui, "el", [v("downloads")]), "children"), links],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(ui, "el", [v("status")]), "textContent"),
                  make(global_value("RegExp"), [v("distinct"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => call(ui, "change", [v("svg-element"), v(4)]))
            |> ignore
            @host.checked(() => call(ui, "change", [v("svg-opening"), v(3)]))
            |> ignore
            wait(() => call(ui, "import", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(ui, "el", [v("downloads")]), "children"), links],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(ui, "el", [v("status")]), "textContent"),
                  make(global_value("RegExp"), [v("unchanged"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => call(ui, "change", [v("svg-element"), v(2)]))
            |> ignore
            for
              tamper in entries(
                sequence([
                  v(fn(next : V) -> V {
                    put(
                      prop(prop(next, "svg_import"), "opening"),
                      "element_index",
                      v(4),
                    )
                    |> ignore
                    undef()
                  }),
                  v(fn(next : V) -> V {
                    put(
                      prop(prop(next, "extrusion"), "recipe"),
                      "cutout",
                      absent,
                    )
                    |> ignore
                    undef()
                  }),
                  v(fn(next : V) -> V {
                    put(
                      prop(prop(next, "svg_import"), "opening"),
                      "element_id",
                      v("wrong"),
                    )
                    |> ignore
                    undef()
                  }),
                ]),
              ) {
              @host.checked(() => put(prop(ui, "state"), "tamper", tamper))
              |> ignore
              wait(() => call(ui, "import", [])) |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(call(ui, "el", [v("downloads")]), "children"), links],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "match",
                  [
                    prop(call(ui, "el", [v("status")]), "textContent"),
                    make(global_value("RegExp"), [v("does not match"), v("")]),
                  ],
                )
              })
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [wait(() => call(ui, "json", [v(".profile.json")])), edited],
              )
              |> ignore
            }
            @host.checked(() => put(prop(ui, "state"), "tamper", absent))
            |> ignore
            let hold : V = @host.checked(() => call(ui, "hold", []))
            let pending : V = @host.checked(() => call(ui, "import", []))
            wait(() => prop(hold, "started")) |> ignore
            let call_count : V = prop(prop(ui, "calls"), "length")
            wait(() => call(ui, "import", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(ui, "calls"), "length"), call_count],
              )
            })
            |> ignore
            @host.checked(() => call(ui, "change", [v("svg-opening"), v(4)]))
            |> ignore
            @host.checked(() => call(hold, "release", [])) |> ignore
            wait(() => pending) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(ui, "el", [v("downloads")]), "children"), links],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "json", [v(".profile.json")])), edited],
            )
            |> ignore
            wait(() => call(ui, "import", [])) |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                prop(
                  wait(() => call(ui, "json", [v(".svg-import-record.json")])),
                  "opening",
                ),
                "element_index",
              ),
              v(4),
            ])
            |> ignore
            wait(() => call(ui, "inspect", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(ui, "el", [v("svg-opening")]), "value"), v("")],
              )
            })
            |> ignore
            wait(() => call(ui, "import", [])) |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                wait(() => call(ui, "json", [v(".profile.json")])),
                "contract_id",
              ),
              v("moonmold.reference-profile-extrusion.v1"),
            ])
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(call(ui, "el", [v("cutout")]), "value"), v("")],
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
