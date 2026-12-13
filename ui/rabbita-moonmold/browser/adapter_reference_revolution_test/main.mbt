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
  then_value,
  wait,
  promise,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let recipe : Ref[V] = Ref(undef())

///|
let near : Ref[V] = Ref(undef())

///|
let root : Ref[V] = Ref(undef())

///|
fn harness(html : V, base : V) -> V {
  let nodes : V = make(global_value("Map"), [])
  let blobs : V = make(global_value("Map"), [])
  let mut serial : V = v(0)
  let state : V = obj([("hold", absent), ("mismatch", v(false))])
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
          ("width", v(800)),
          ("height", v(460)),
          ("textContent", v("")),
          ("reportValidity", v(fn() -> V { return v(true) })),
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
              let a : V = @host.prop(args_list, "0")
              call(prop(receiver, "children"), "push", [a]) |> ignore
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
  put(invoke(el, [v("name")]), "value", prop(recipe.val, "name")) |> ignore
  put(invoke(el, [v("units")]), "value", prop(recipe.val, "units")) |> ignore
  put(
    invoke(el, [v("points")]),
    "value",
    call(global_value("JSON"), "stringify", [prop(recipe.val, "vertices")]),
  )
  |> ignore
  put(invoke(el, [v("segments")]), "value", v("32")) |> ignore
  invoke(prop(prop(api_bindings, "dependency_3"), "runInNewContext"), [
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
            let response : V = wait(() => {
              invoke(global_value("fetch"), [combine(base, url), opts])
            })
            if truthy(prop(state, "hold")) {
              let hold : V = prop(state, "hold")
              @host.checked(() => put(state, "hold", absent)) |> ignore
              @host.checked(() => call(hold, "ready", [])) |> ignore
              wait(() => prop(hold, "wait")) |> ignore
            }
            if truthy(prop(state, "mismatch")) {
              let next : V = wait(() => call(response, "json", []))
              ({
                let prior = prop(
                  prop(prop(next, "revolution"), "recipe"),
                  "segments",
                )
                put(
                  prop(prop(next, "revolution"), "recipe"),
                  "segments",
                  combine(
                    prop(prop(prop(next, "revolution"), "recipe"), "segments"),
                    v(1),
                  ),
                )
                |> ignore
                prior
              })
              |> ignore
              return obj([
                ("ok", v(true)),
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
    (
      "build",
      v(fn() -> V {
        return call(prop(invoke(el, [v("build-form")]), "handlers"), "submit", [
          obj([("preventDefault", v(fn() -> V { undef() }))]),
        ])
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
            if truthy(v(same(id, v("units")))) {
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
              link,
            ])
          })
          |> ignore
          return call(global_value("JSON"), "parse", [
            wait(() => {
              call(call(blobs, "get", [prop(link, "href")]), "text", [])
            }),
          ])
        })
      }),
    ),
    (
      "open",
      v(fn(r : V) -> V {
        promise(() => {
          let bytes : V = @host.checked(() => {
            call(global_value("Buffer"), "from", [
              call(global_value("JSON"), "stringify", [r]),
            ])
          })
          @host.checked(() => {
            put(
              invoke(el, [v("recipe-file")]),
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
          return @host.checked(() => {
            call(prop(invoke(el, [v("open-form")]), "handlers"), "submit", [
              obj([("preventDefault", v(fn() -> V { undef() }))]),
            ])
          })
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
            return {
              ready = r
              ready
            }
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
                  return {
                    release = r
                    release
                  }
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
    recipe.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          make(global_value("URL"), [
            v("../fixtures/reference-collar.revolution.json"),
            prop(prop(api_bindings, "meta"), "url"),
          ]),
          v("utf8"),
        ])
      }),
    ])
    near.val = v(fn(a : V, b : V) -> V {
      return call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        v(
          number(call(global_value("Math"), "abs", [v(number(a) - number(b))])) <
          1.0e-8 *
          number(
            call(global_value("Math"), "max", [
              v(1),
              call(global_value("Math"), "abs", [b]),
            ]),
          ),
        ),
        v(string(a) + " != " + string(b)),
      ])
    })
    root.val = @host.checked(() => {
      make(global_value("URL"), [
        v("../../evidence/http-workspace/"),
        prop(prop(api_bindings, "meta"), "url"),
      ])
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "stepped collar has closed outward facets, editable source and portable geometry",
        ),
        v(fn() -> V {
          let before : V = invoke(global_value("structuredClone"), [recipe.val])
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_4"), "revolveReferenceProfile"),
            [recipe.val],
          )
          let edges : V = make(global_value("Map"), [])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "vertices"), "length"),
            v(192),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "triangles"), "length"),
            v(384),
          ])
          |> ignore
          for t in entries(prop(result_value, "triangles")) {
            for i = v(0); truthy(v(number(i) < 3.0)); i = v(number(i) + 1.0) {
              let a : V = lookup(t, i)
              let b : V = lookup(t, v(number(combine(i, v(1))).mod(3.0)))
              let key : V = call(
                sequence([
                  call(global_value("Math"), "min", [a, b]),
                  call(global_value("Math"), "max", [a, b]),
                ]),
                "join",
                [v(",")],
              )
              let value : V = fallback(call(edges, "get", [key]), () => {
                sequence([v(0), v(0)])
              })
              ({
                let prior = lookup(value, v(0))
                put(value, string(v(0)), combine(lookup(value, v(0)), v(1)))
                |> ignore
                prior
              })
              |> ignore
              put(
                value,
                string(v(1)),
                combine(
                  lookup(value, v(1)),
                  if truthy(v(number(a) < number(b))) {
                    v(1)
                  } else {
                    v(-1.0)
                  },
                ),
              )
              |> ignore
              call(edges, "set", [key, value]) |> ignore
            }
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
                  let group_1263 : V = arg_0
                  let count : V = opt(group_1263, "0")
                  let direction : V = opt(group_1263, "1")
                  return then_value(v(same(count, v(2))), () => {
                    v(same(direction, v(0)))
                  })
                }),
              ],
            ),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(result_value, "bounds"), "size"),
              sequence([v(40), v(40), v(15)]),
            ],
          )
          |> ignore
          let expected : V = v(
            number(combine(v(300.0 * 5.0), v(125.0 * 10.0))) *
            32.0 *
            number(
              call(global_value("Math"), "sin", [
                v(2.0 * number(prop(global_value("Math"), "PI")) / 32.0),
              ]),
            ) /
            2.0,
          )
          invoke(near.val, [
            prop(
              invoke(
                prop(
                  prop(api_bindings, "dependency_6"),
                  "measureReferenceVolume",
                ),
                [
                  obj([
                    (
                      "layout",
                      call(global_value("JSON"), "parse", [
                        prop(prop(result_value, "exports"), "layout"),
                      ]),
                    ),
                    ("instance_ids", sequence([prop(recipe.val, "name")])),
                  ]),
                ],
              ),
              "shell_sum_volume_mm3",
            ),
            expected,
          ])
          |> ignore
          let mut signed : V = v(0)
          for element_1660 in entries(prop(result_value, "triangles")) {
            let group_1660 : V = element_1660
            let i : V = opt(group_1660, "0")
            let j : V = opt(group_1660, "1")
            let k : V = opt(group_1660, "2")
            let a : V = lookup(prop(result_value, "vertices"), i)
            let b : V = lookup(prop(result_value, "vertices"), j)
            let c : V = lookup(prop(result_value, "vertices"), k)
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
          invoke(near.val, [signed, expected]) |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(
                prop(
                  prop(api_bindings, "dependency_4"),
                  "revolveReferenceProfile",
                ),
                [
                  call(global_value("JSON"), "parse", [
                    prop(prop(result_value, "exports"), "recipe"),
                  ]),
                ],
              ),
              "geometry_sha256",
            ),
            prop(result_value, "geometry_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(
                prop(
                  prop(api_bindings, "dependency_5"),
                  "composeReferenceLayout",
                ),
                [
                  call(global_value("JSON"), "parse", [
                    prop(prop(result_value, "exports"), "layout"),
                  ]),
                ],
              ),
              "geometry_sha256",
            ),
            prop(result_value, "geometry_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(prop(result_value, "exports"), "obj"),
            make(global_value("RegExp"), [v("^#|^v "), v("m")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(prop(result_value, "exports"), "stl"),
            make(global_value("RegExp"), [v("solid"), v("")]),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [recipe.val, before],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "revolution"), "physical_authority"),
            v(false),
          ])
          |> ignore
          invoke(near.val, [
            prop(
              prop(result_value, "revolution"),
              "maximum_radial_chord_deviation_mm",
            ),
            v(
              20.0 *
              (
                1.0 -
                number(
                  call(global_value("Math"), "cos", [
                    v(number(prop(global_value("Math"), "PI")) / 32.0),
                  ]),
                )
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
        v(
          "units, winding and refinement remain explicit; unsupported profiles are rejected",
        ),
        v(fn() -> V {
          let base : V = invoke(
            prop(prop(api_bindings, "dependency_4"), "revolveReferenceProfile"),
            [recipe.val],
          )
          let cm : V = invoke(
            prop(prop(api_bindings, "dependency_4"), "revolveReferenceProfile"),
            [
              merge([
                obj([]),
                recipe.val,
                obj([
                  ("units", v("cm")),
                  (
                    "vertices",
                    call(prop(recipe.val, "vertices"), "map", [
                      v(fn(p : V) -> V {
                        return call(p, "map", [
                          v(fn(v_value : V) -> V {
                            return v(number(v_value) / 10.0)
                          }),
                        ])
                      }),
                    ]),
                  ),
                ]),
              ]),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(cm, "geometry_sha256"),
            prop(base, "geometry_sha256"),
          ])
          |> ignore
          let reversed : V = invoke(
            prop(prop(api_bindings, "dependency_4"), "revolveReferenceProfile"),
            [
              merge([
                obj([]),
                recipe.val,
                obj([
                  (
                    "vertices",
                    call(
                      sequence(
                        spread([
                          v(
                            call(global_value("Array"), "from", [
                              prop(recipe.val, "vertices"),
                            ]),
                          ),
                        ]).cast(),
                      ),
                      "reverse",
                      [],
                    ),
                  ),
                ]),
              ]),
            ],
          )
          invoke(near.val, [
            prop(
              invoke(
                prop(
                  prop(api_bindings, "dependency_6"),
                  "measureReferenceVolume",
                ),
                [
                  obj([
                    (
                      "layout",
                      call(global_value("JSON"), "parse", [
                        prop(prop(reversed, "exports"), "layout"),
                      ]),
                    ),
                    ("instance_ids", sequence([prop(recipe.val, "name")])),
                  ]),
                ],
              ),
              "shell_sum_volume_mm3",
            ),
            prop(
              invoke(
                prop(
                  prop(api_bindings, "dependency_6"),
                  "measureReferenceVolume",
                ),
                [
                  obj([
                    (
                      "layout",
                      call(global_value("JSON"), "parse", [
                        prop(prop(base, "exports"), "layout"),
                      ]),
                    ),
                    ("instance_ids", sequence([prop(recipe.val, "name")])),
                  ]),
                ],
              ),
              "shell_sum_volume_mm3",
            ),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            v(
              number(
                prop(
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_4"),
                        "revolveReferenceProfile",
                      ),
                      [merge([obj([]), recipe.val, obj([("segments", v(64))])])],
                    ),
                    "revolution",
                  ),
                  "maximum_radial_chord_deviation_mm",
                ),
              ) <
              number(
                prop(
                  prop(base, "revolution"),
                  "maximum_radial_chord_deviation_mm",
                ),
              ),
            ),
          ])
          |> ignore
          for
            patch in entries(
              sequence([
                obj([("segments", v(0))]),
                obj([("segments", v(8.5))]),
                obj([("segments", v(129))]),
                obj([("units", v("__proto__"))]),
                obj([("coordinate_frame", v("xy"))]),
                obj([
                  (
                    "vertices",
                    sequence([
                      sequence([v(0), v(0)]),
                      sequence([v(10), v(0)]),
                      sequence([v(10), v(10)]),
                    ]),
                  ),
                ]),
                obj([
                  (
                    "vertices",
                    sequence([
                      sequence([v(1), v(0)]),
                      sequence([v(4), v(3)]),
                      sequence([v(1), v(3)]),
                      sequence([v(4), v(0)]),
                    ]),
                  ),
                ]),
                obj([
                  (
                    "vertices",
                    sequence([
                      sequence([v(1), v(0)]),
                      sequence([v(2), v(0)]),
                      sequence([v(3), v(0)]),
                    ]),
                  ),
                ]),
                obj([
                  (
                    "vertices",
                    sequence([
                      sequence([v(1), v(0)]),
                      sequence([v(2), v(0)]),
                      sequence([v(2), v(2)]),
                      sequence([v(1), v(0)]),
                    ]),
                  ),
                ]),
                obj([
                  (
                    "vertices",
                    sequence([
                      sequence([v(1), v(0)]),
                      sequence([global_value("Infinity"), v(0)]),
                      sequence([v(2), v(2)]),
                    ]),
                  ),
                ]),
                obj([("script", v("anything"))]),
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_4"),
                      "revolveReferenceProfile",
                    ),
                    [merge([obj([]), recipe.val, obj([]), patch, obj([])])],
                  )
                }),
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
          "actual UI over loopback HTTP builds, revises, saves, reopens and retains good downloads after invalid input",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "mkdir"), [
                root.val,
                obj([("recursive", v(true))]),
              ])
            })
            |> ignore
            let server : V = @host.checked(() => {
              invoke(
                prop(prop(api_bindings, "dependency_7"), "createOperatorServer"),
                [obj([("workspaceRoot", prop(root.val, "pathname"))])],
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
                combine(base, v("/reference-revolution")),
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
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                wait(() => call(ui, "saved", [v(".revolution.json")])),
                recipe.val,
              ],
            )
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
                "match",
                [
                  prop(call(ui, "el", [v("summary")]), "textContent"),
                  make(global_value("RegExp"), [v("384 triangles"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => call(ui, "change", [v("segments"), v(64)]))
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                wait(() => call(ui, "saved", [v(".revolution.json")])),
                recipe.val,
              ],
            )
            |> ignore
            wait(() => call(ui, "build", [])) |> ignore
            let revised : V = wait(() => {
              call(ui, "saved", [v(".revolution.json")])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(revised, "segments"), v(64)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(ui, "el", [v("summary")]), "textContent"),
                  make(global_value("RegExp"), [v("768 triangles"), v("")]),
                ],
              )
            })
            |> ignore
            let independent : V = @host.checked(() => harness(html, base))
            wait(() => call(independent, "open", [revised])) |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                wait(() => call(independent, "saved", [v(".revolution.json")])),
                revised,
              ],
            )
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(independent, "el", [v("segments")]), "value"),
                  v("64"),
                ],
              )
            })
            |> ignore
            let layout : V = wait(() => {
              call(independent, "saved", [v(".layout.json")])
            })
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_5"),
                    "composeReferenceLayout",
                  ),
                  [layout],
                ),
                "geometry_sha256",
              ),
              prop(
                wait(() => call(independent, "saved", [v(".report.json")])),
                "geometry_sha256",
              ),
            ])
            |> ignore
            let wrist : V = call(global_value("JSON"), "parse", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  make(global_value("URL"), [
                    v("../fixtures/t1-wrist65.revolution.json"),
                    prop(prop(api_bindings, "meta"), "url"),
                  ]),
                  v("utf8"),
                ])
              }),
            ])
            wait(() => call(independent, "open", [wrist])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(independent, "el", [v("collar-seat")]), "value"),
                  v("65.6"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(independent, "change", [v("collar-seat"), v(73)])
            })
            |> ignore
            wait(() => {
              call(
                prop(call(independent, "el", [v("collar-build")]), "handlers"),
                "click",
                [],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(
                    call(independent, "el", [v("collar-status")]),
                    "textContent",
                  ),
                  make(global_value("RegExp"), [v("outside diameter"), v("")]),
                ],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                wait(() => call(independent, "saved", [v(".revolution.json")])),
                wrist,
              ],
            )
            |> ignore
            @host.checked(() => {
              call(independent, "change", [v("collar-seat"), v(66)])
            })
            |> ignore
            wait(() => {
              call(
                prop(call(independent, "el", [v("collar-build")]), "handlers"),
                "click",
                [],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                lookup(
                  prop(
                    wait(() => {
                      call(independent, "saved", [v(".revolution.json")])
                    }),
                    "vertices",
                  ),
                  v(3),
                ),
                sequence([v(33), v(10)]),
              ],
            )
            |> ignore
            @host.checked(() => {
              call(ui, "change", [v("points"), v("[[0,0],[20,0],[20,5]]")])
            })
            |> ignore
            wait(() => call(ui, "build", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(ui, "el", [v("status")]), "textContent"),
                  make(global_value("RegExp"), [v("axis"), v("")]),
                ],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [v(".revolution.json")])), revised],
            )
            |> ignore
            @host.checked(() => {
              call(prop(call(ui, "el", [v("restore")]), "handlers"), "click", [])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(global_value("JSON"), "parse", [
                    prop(call(ui, "el", [v("points")]), "value"),
                  ]),
                  prop(recipe.val, "vertices"),
                ],
              )
            })
            |> ignore
            @host.checked(() => put(prop(ui, "state"), "mismatch", v(true)))
            |> ignore
            wait(() => call(ui, "build", [])) |> ignore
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
              [wait(() => call(ui, "saved", [v(".revolution.json")])), revised],
            )
            |> ignore
            @host.checked(() => put(prop(ui, "state"), "mismatch", v(false)))
            |> ignore
            let hold : V = @host.checked(() => call(ui, "hold", []))
            let pending : V = @host.checked(() => call(ui, "build", []))
            wait(() => prop(hold, "started")) |> ignore
            @host.checked(() => call(ui, "change", [v("segments"), v(16)]))
            |> ignore
            @host.checked(() => call(hold, "release", [])) |> ignore
            wait(() => pending) |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [v(".revolution.json")])), revised],
            )
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(ui, "el", [v("status")]), "textContent"),
                  make(global_value("RegExp"), [v("Unbuilt edits"), v("")]),
                ],
              )
            })
            |> ignore
            let link_page : V = {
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
                  link_page,
                  make(global_value("RegExp"), [
                    v("href=\"\\/reference-revolution\""),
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
    obj([])
  })
}
