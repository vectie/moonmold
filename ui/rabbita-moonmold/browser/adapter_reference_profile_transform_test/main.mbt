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
  wait,
  promise,
  scalar,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let recipe : Ref[V] = Ref(undef())

///|
let request : Ref[V] = Ref(undef())

///|
let near : Ref[V] = Ref(undef())

///|
let root : Ref[V] = Ref(undef())

///|
fn harness(html : V, base : V) -> V {
  let elements : V = make(global_value("Map"), [])
  let blobs : V = make(global_value("Map"), [])
  let calls : V = sequence([])
  let coordinates : V = sequence([])
  let state : V = obj([("hold", absent)])
  let mut serial : V = v(0)
  let el : V = v(fn(id : V) -> V {
    if truthy(v(!truthy(call(elements, "has", [id])))) {
      call(elements, "set", [
        id,
        obj([
          ("value", v("")),
          ("disabled", v(false)),
          ("textContent", v("")),
          ("children", sequence([])),
          ("handlers", obj([])),
          ("files", sequence([])),
          ("width", v(560)),
          ("height", v(300)),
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
                (
                  "moveTo",
                  @host.wrap_method(fn(_receiver : V, args_list : V) -> V {
                    let p : V = @host.call(args_list, "slice", [@host.v(0)])
                    call(coordinates, "push", [p]) |> ignore
                    undef()
                  }),
                ),
                (
                  "lineTo",
                  @host.wrap_method(fn(_receiver : V, args_list : V) -> V {
                    let p : V = @host.call(args_list, "slice", [@host.v(0)])
                    call(coordinates, "push", [p]) |> ignore
                    undef()
                  }),
                ),
                ("stroke", v(fn() -> V { undef() })),
              ])
            }),
          ),
        ]),
      ])
      |> ignore
    }
    return call(elements, "get", [id])
  })
  for
    element_5094 in entries(
      call(global_value("Object"), "entries", [
        obj([
          ("profile-name", prop(recipe.val, "name")),
          ("units", prop(recipe.val, "units")),
          (
            "points",
            call(global_value("JSON"), "stringify", [
              prop(recipe.val, "vertices"),
            ]),
          ),
          (
            "cutout",
            call(global_value("JSON"), "stringify", [prop(recipe.val, "cutout")]),
          ),
          (
            "height",
            invoke(global_value("String"), [prop(recipe.val, "height")]),
          ),
          ("transform-selection", v("all")),
          ("transform-x", v("0")),
          ("transform-y", v("0")),
          ("transform-angle", v("0")),
          ("transform-scale", v("1")),
          ("transform-pivot-x", v("0")),
          ("transform-pivot-y", v("0")),
        ]),
      ]),
    ) {
    let group_5094 : V = element_5094
    let id : V = opt(group_5094, "0")
    let value : V = opt(group_5094, "1")
    put(invoke(el, [id]), "value", value) |> ignore
  }
  invoke(prop(prop(api_bindings, "dependency_6"), "runInNewContext"), [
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
            @host.checked(() => {
              call(calls, "push", [
                obj([
                  ("url", url),
                  (
                    "request",
                    call(global_value("JSON"), "parse", [prop(options, "body")]),
                  ),
                ]),
              ])
            })
            |> ignore
            let response : V = wait(() => {
              invoke(global_value("fetch"), [combine(base, url), options])
            })
            if truthy(
                @host.checked(() => {
                  then_value(prop(state, "hold"), () => {
                    call(url, "endsWith", [v("/transform")])
                  })
                }),
              ) {
              let hold : V = prop(state, "hold")
              @host.checked(() => put(state, "hold", absent)) |> ignore
              @host.checked(() => call(hold, "ready", [])) |> ignore
              wait(() => prop(hold, "wait")) |> ignore
            }
            return response
          })
        }),
      ),
    ]),
  ])
  |> ignore
  let mut submit : V = undef()
  submit = v(fn(id : V) -> V {
    return call(prop(invoke(el, [id]), "handlers"), "submit", [
      obj([("preventDefault", v(fn() -> V { undef() }))]),
    ])
  })
  return obj([
    ("el", el),
    ("calls", calls),
    ("coordinates", coordinates),
    ("state", state),
    ("build", v(fn() -> V { return invoke(submit, [v("profile-form")]) })),
    ("preview", v(fn() -> V { return invoke(submit, [v("transform-form")]) })),
    (
      "apply",
      v(fn() -> V {
        return call(
          prop(invoke(el, [v("transform-apply")]), "handlers"),
          "click",
          [],
        )
      }),
    ),
    (
      "cancel",
      v(fn() -> V {
        return call(
          prop(invoke(el, [v("transform-cancel")]), "handlers"),
          "click",
          [],
        )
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
            if truthy(v(same(id, v("transform-selection")))) {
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
      "open",
      v(fn(value : V) -> V {
        promise(() => {
          let bytes : V = @host.checked(() => {
            call(global_value("Buffer"), "from", [
              call(global_value("JSON"), "stringify", [value]),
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
          wait(() => invoke(submit, [v("open-form")])) |> ignore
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
              v(fn(link : V) -> V {
                return call(prop(link, "download"), "endsWith", [suffix])
              }),
            ])
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
              link, suffix,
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
      "holdNext",
      v(fn() -> V {
        let mut ready : V = undef()
        let mut release : V = undef()
        let ready_promise : V = make(global_value("Promise"), [
          v(fn(resolve : V) -> V {
            ({
              ready = resolve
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
                v(fn(resolve : V) -> V {
                  ({
                    release = resolve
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
        return obj([("ready", ready_promise), ("release", release)])
      }),
    ),
  ])
}

///|
fn live(t : V) -> V {
  promise(() => {
    let dir : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
        call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
          root.val,
          v("journey-"),
        ]),
      ])
    })
    let server : V = @host.checked(() => {
      invoke(
        prop(prop(api_bindings, "dependency_10"), "createOperatorServer"),
        [obj([("workspaceRoot", dir)])],
      )
    })
    wait(() => {
      make(global_value("Promise"), [
        v(fn(resolve : V, reject : V) -> V {
          call(server, "once", [v("error"), reject]) |> ignore
          call(server, "listen", [v(0), v("127.0.0.1"), resolve]) |> ignore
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
      v("http://127.0.0.1:" + string(prop(call(server, "address", []), "port")))
    })
    let response : V = wait(() => {
      invoke(global_value("fetch"), [combine(base, v("/reference-profile"))])
    })
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(response, "status"),
        v(200),
      ])
    })
    |> ignore
    let html : V = wait(() => call(response, "text", []))
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
        html,
        make(global_value("RegExp"), [
          v("Transform editable profile rings"),
          v(""),
        ]),
      ])
    })
    |> ignore
    return obj([
      ("dir", dir),
      ("base", base),
      ("html", html),
      ("ui", harness(html, base)),
    ])
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    recipe.val = obj([
      ("contract_id", v("moonmold.reference-profile-extrusion.v2")),
      ("name", v("editable-plate")),
      ("units", v("cm")),
      ("coordinate_frame", v("xy-z-up")),
      (
        "vertices",
        sequence([
          sequence([v(0), v(0)]),
          sequence([v(4), v(0)]),
          sequence([v(4), v(3)]),
          sequence([v(0), v(3)]),
        ]),
      ),
      ("height", v(0.8)),
      (
        "cutout",
        sequence([
          sequence([v(1), v(1)]),
          sequence([v(3), v(1)]),
          sequence([v(3), v(2)]),
          sequence([v(1), v(2)]),
        ]),
      ),
    ])
    request.val = v(fn(patch : V) -> V {
      return merge([
        obj([
          (
            "contract_id",
            prop(
              prop(api_bindings, "dependency_7"),
              "PROFILE_TRANSFORM_CONTRACT",
            ),
          ),
          ("recipe", recipe.val),
          ("selection", v("all")),
          ("translation", sequence([v(0), v(0)])),
          ("rotation_degrees", v(0)),
          ("scale", v(1)),
          ("pivot", sequence([v(2), v(1.5)])),
        ]),
        patch,
        obj([]),
      ])
    })
    near.val = v(fn(a : V, b : V) -> V {
      return call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        v(
          number(call(global_value("Math"), "abs", [v(number(a) - number(b))])) <=
          1.0e-9 *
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
      coalesce(
        prop(
          prop(global_value("process"), "env"),
          "MOONMOLD_PROFILE_TRANSFORM_TEST_ROOT",
        ),
        () => {
          call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
            invoke(prop(prop(api_bindings, "dependency_3"), "tmpdir"), []),
            v("moonmold-profile-transform-tests"),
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
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "typed profile transforms edit the selected authored rings with explicit pivot/order/units and preserve height",
        ),
        v(fn() -> V {
          let original : V = invoke(global_value("structuredClone"), [
            recipe.val,
          ])
          let source : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "extrudeReferenceProfile"),
            [recipe.val],
          )
          let all : V = invoke(
            prop(
              prop(api_bindings, "dependency_7"),
              "transformReferenceProfile",
            ),
            [
              invoke(request.val, [
                obj([
                  ("translation", sequence([v(3), v(-1.0)])),
                  ("rotation_degrees", v(90)),
                  ("scale", v(2)),
                ]),
              ]),
            ],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(prop(all, "extrusion"), "recipe"), "vertices"),
              sequence([
                sequence([v(8), v(-3.5)]),
                sequence([v(8), v(4.5)]),
                sequence([v(2), v(4.5)]),
                sequence([v(2), v(-3.5)]),
              ]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(all, "bounds"),
              obj([
                ("min", sequence([v(20), v(-35.0), v(0)])),
                ("max", sequence([v(80), v(45), v(8)])),
                ("size", sequence([v(60), v(80), v(8)])),
              ]),
            ],
          )
          |> ignore
          invoke(near.val, [
            prop(prop(all, "extrusion"), "profile_area_mm2"),
            v(4000),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(prop(all, "extrusion"), "recipe"), "height"),
            prop(recipe.val, "height"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(all, "profile_transform"), "source_recipe_sha256"),
            prop(prop(source, "extrusion"), "recipe_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(all, "profile_transform"), "recipe_sha256"),
            prop(prop(all, "extrusion"), "recipe_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(all, "profile_transform"), "geometry_sha256"),
            prop(all, "geometry_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(all, "profile_transform"), "physical_authority"),
            v(false),
          ])
          |> ignore
          let outer : V = invoke(
            prop(
              prop(api_bindings, "dependency_7"),
              "transformReferenceProfile",
            ),
            [
              invoke(request.val, [
                obj([("selection", v("outer")), ("scale", v(1.5))]),
              ]),
            ],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(prop(outer, "extrusion"), "recipe"), "vertices"),
              sequence([
                sequence([v(-1.0), v(-0.75)]),
                sequence([v(5), v(-0.75)]),
                sequence([v(5), v(3.75)]),
                sequence([v(-1.0), v(3.75)]),
              ]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(prop(outer, "extrusion"), "recipe"), "cutout"),
              prop(recipe.val, "cutout"),
            ],
          )
          |> ignore
          invoke(near.val, [
            prop(prop(outer, "extrusion"), "profile_area_mm2"),
            v(2500),
          ])
          |> ignore
          let cutout : V = invoke(
            prop(
              prop(api_bindings, "dependency_7"),
              "transformReferenceProfile",
            ),
            [
              invoke(request.val, [
                obj([
                  ("selection", v("cutout")),
                  ("translation", sequence([v(0.25), v(0)])),
                  ("rotation_degrees", v(90)),
                  ("scale", v(0.5)),
                ]),
              ]),
            ],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(prop(cutout, "extrusion"), "recipe"), "vertices"),
              prop(recipe.val, "vertices"),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(prop(cutout, "extrusion"), "recipe"), "cutout"),
              sequence([
                sequence([v(2.5), v(1)]),
                sequence([v(2.5), v(2)]),
                sequence([v(2), v(2)]),
                sequence([v(2), v(1)]),
              ]),
            ],
          )
          |> ignore
          invoke(near.val, [
            prop(prop(cutout, "extrusion"), "profile_area_mm2"),
            v(1150),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [recipe.val, original],
          )
          |> ignore
          for result_value in entries(sequence([all, outer, cutout])) {
            let reopened : V = invoke(
              prop(
                prop(api_bindings, "dependency_8"),
                "extrudeReferenceProfile",
              ),
              [
                call(global_value("JSON"), "parse", [
                  prop(prop(result_value, "exports"), "recipe"),
                ]),
              ],
            )
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(reopened, "geometry_sha256"),
              prop(result_value, "geometry_sha256"),
            ])
            |> ignore
            invoke(near.val, [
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
                          prop(prop(result_value, "exports"), "layout"),
                        ]),
                      ),
                      ("instance_ids", sequence([prop(recipe.val, "name")])),
                    ]),
                  ],
                ),
                "shell_sum_volume_mm3",
              ),
              v(
                number(
                  prop(prop(result_value, "extrusion"), "profile_area_mm2"),
                ) *
                8.0,
              ),
            ])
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
          "concave v1 remains editable without a cutout; invalid transformed containment leaves input untouched",
        ),
        v(fn() -> V {
          promise(() => {
            let concave : V = call(global_value("JSON"), "parse", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  make(global_value("URL"), [
                    v("../fixtures/reference-extrusion.profile.json"),
                    prop(prop(api_bindings, "meta"), "url"),
                  ]),
                  v("utf8"),
                ])
              }),
            ])
            let rotated : V = @host.checked(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_7"),
                  "transformReferenceProfile",
                ),
                [
                  invoke(request.val, [
                    obj([
                      ("recipe", concave),
                      ("pivot", sequence([v(15), v(10)])),
                      ("rotation_degrees", v(-30.0)),
                      ("translation", sequence([v(4), v(6)])),
                      ("scale", v(1.2)),
                    ]),
                  ]),
                ],
              )
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(prop(rotated, "extrusion"), "recipe"),
                    "contract_id",
                  ),
                  prop(concave, "contract_id"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                v(
                  !truthy(
                    call(global_value("Object"), "hasOwn", [
                      prop(prop(rotated, "extrusion"), "recipe"),
                      v("cutout"),
                    ]),
                  ),
                ),
              ])
            })
            |> ignore
            @host.checked(() => {
              invoke(near.val, [
                prop(prop(rotated, "extrusion"), "profile_area_mm2"),
                v(
                  700.0 *
                  number(call(global_value("Math"), "pow", [v(1.2), v(2)])),
                ),
              ])
            })
            |> ignore
            let original : V = @host.checked(() => {
              invoke(global_value("structuredClone"), [recipe.val])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "throws",
                [
                  v(fn() -> V {
                    return invoke(
                      prop(
                        prop(api_bindings, "dependency_7"),
                        "transformReferenceProfile",
                      ),
                      [
                        invoke(request.val, [
                          obj([
                            ("selection", v("cutout")),
                            ("translation", sequence([v(100), v(0)])),
                          ]),
                        ]),
                      ],
                    )
                  }),
                  make(global_value("RegExp"), [
                    v("inside|outside|intersect"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "throws",
                [
                  v(fn() -> V {
                    return invoke(
                      prop(
                        prop(api_bindings, "dependency_7"),
                        "transformReferenceProfile",
                      ),
                      [
                        invoke(request.val, [
                          obj([("selection", v("outer")), ("scale", v(0.5))]),
                        ]),
                      ],
                    )
                  }),
                  make(global_value("RegExp"), [
                    v("inside|touch|intersect"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "throws",
                [
                  v(fn() -> V {
                    return invoke(
                      prop(
                        prop(api_bindings, "dependency_7"),
                        "transformReferenceProfile",
                      ),
                      [invoke(request.val, [obj([("scale", v(0))])])],
                    )
                  }),
                  make(global_value("RegExp"), [v("positive"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "throws",
                [
                  v(fn() -> V {
                    return invoke(
                      prop(
                        prop(api_bindings, "dependency_7"),
                        "transformReferenceProfile",
                      ),
                      [
                        invoke(request.val, [
                          obj([("recipe", concave), ("selection", v("cutout"))]),
                        ]),
                      ],
                    )
                  }),
                  make(global_value("RegExp"), [v("no cutout"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [recipe.val, original],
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
          "production UI over real HTTP previews/applies/cancels all selections, saves editable recipe, reopens and runs extrusion CLI",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let group_7975 : V = wait(() => live(t))
            let dir : V = prop(group_7975, "dir")
            let html : V = prop(group_7975, "html")
            let base : V = prop(group_7975, "base")
            let ui : V = prop(group_7975, "ui")
            wait(() => call(ui, "build", [])) |> ignore
            let original : V = wait(() => {
              call(ui, "saved", [v(".profile.json")])
            })
            let initial_report : V = wait(() => {
              call(ui, "saved", [v(".extrusion-report.json")])
            })
            let original_links : V = @host.checked(() => {
              prop(call(ui, "el", [v("downloads")]), "children")
            })
            @host.checked(() => {
              call(ui, "change", [v("transform-selection"), v("outer")])
            })
            |> ignore
            @host.checked(() => {
              call(ui, "change", [v("transform-scale"), v(1.5)])
            })
            |> ignore
            @host.checked(() => {
              call(ui, "change", [v("transform-pivot-x"), v(2)])
            })
            |> ignore
            @host.checked(() => {
              call(ui, "change", [v("transform-pivot-y"), v(1.5)])
            })
            |> ignore
            wait(() => call(ui, "preview", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("transform-apply")]), "disabled"),
                  v(false),
                ],
              )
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
                  prop(original, "vertices"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("downloads")]), "children"),
                  original_links,
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(ui, "el", [v("transform-status")]), "textContent"),
                  make(global_value("RegExp"), [
                    v("Candidate only: outer"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => call(ui, "cancel", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("transform-apply")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [v(".profile.json")])), original],
            )
            |> ignore
            wait(() => call(ui, "preview", [])) |> ignore
            wait(() => call(ui, "apply", [])) |> ignore
            let outer : V = wait(() => call(ui, "saved", [v(".profile.json")]))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(outer, "vertices"),
                  sequence([
                    sequence([v(-1.0), v(-0.75)]),
                    sequence([v(5), v(-0.75)]),
                    sequence([v(5), v(3.75)]),
                    sequence([v(-1.0), v(3.75)]),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [prop(outer, "cutout"), prop(original, "cutout")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(prop(ui, "calls"), "at", [v(-1.0)]), "url"),
                  v("/api/reference-profile/extrude"),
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
                  make(global_value("RegExp"), [v("applied and rebuilt"), v("")]),
                ],
              )
            })
            |> ignore
            wait(() => call(ui, "open", [original])) |> ignore
            @host.checked(() => {
              call(ui, "change", [v("transform-selection"), v("cutout")])
            })
            |> ignore
            @host.checked(() => {
              call(ui, "change", [v("transform-scale"), v(0.5)])
            })
            |> ignore
            @host.checked(() => {
              call(ui, "change", [v("transform-angle"), v(90)])
            })
            |> ignore
            @host.checked(() => call(ui, "change", [v("transform-x"), v(0.25)]))
            |> ignore
            wait(() => call(ui, "preview", [])) |> ignore
            wait(() => call(ui, "apply", [])) |> ignore
            let cutout : V = wait(() => call(ui, "saved", [v(".profile.json")]))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [prop(cutout, "vertices"), prop(original, "vertices")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(cutout, "cutout"),
                  sequence([
                    sequence([v(2.5), v(1)]),
                    sequence([v(2.5), v(2)]),
                    sequence([v(2), v(2)]),
                    sequence([v(2), v(1)]),
                  ]),
                ],
              )
            })
            |> ignore
            let transform : V = wait(() => {
              call(ui, "saved", [v(".profile-transform-report.json")])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(transform, "source_recipe_sha256"),
                  prop(initial_report, "recipe_sha256"),
                ],
              )
            })
            |> ignore
            ({
              let arguments : FixedArray[V] = [
                prop(
                  wait(() => call(ui, "saved", [v(".extrusion-report.json")])),
                  "profile_area_mm2",
                ),
                v(1150),
              ]
              @host.checked(() => invoke(near.val, arguments))
            })
            |> ignore
            @host.checked(() => {
              call(ui, "change", [v("transform-selection"), v("all")])
            })
            |> ignore
            @host.checked(() => call(ui, "change", [v("transform-scale"), v(2)]))
            |> ignore
            @host.checked(() => call(ui, "change", [v("transform-x"), v(3)]))
            |> ignore
            @host.checked(() => call(ui, "change", [v("transform-y"), v(-1.0)]))
            |> ignore
            wait(() => call(ui, "preview", [])) |> ignore
            wait(() => call(ui, "apply", [])) |> ignore
            let edited : V = wait(() => call(ui, "saved", [v(".profile.json")]))
            let report : V = wait(() => {
              call(ui, "saved", [v(".extrusion-report.json")])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(edited, "vertices"),
                  sequence([
                    sequence([v(8), v(-3.5)]),
                    sequence([v(8), v(4.5)]),
                    sequence([v(2), v(4.5)]),
                    sequence([v(2), v(-3.5)]),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(edited, "height"), prop(original, "height")],
              )
            })
            |> ignore
            @host.checked(() => {
              invoke(near.val, [prop(report, "profile_area_mm2"), v(4600)])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "notEqual",
                [
                  prop(report, "geometry_sha256"),
                  prop(initial_report, "geometry_sha256"),
                ],
              )
            })
            |> ignore
            let layout : V = wait(() => call(ui, "saved", [v(".layout.json")]))
            @host.checked(() => {
              invoke(near.val, [
                prop(
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_9"),
                      "measureReferenceVolume",
                    ),
                    [
                      obj([
                        ("layout", layout),
                        ("instance_ids", sequence([prop(edited, "name")])),
                      ]),
                    ],
                  ),
                  "shell_sum_volume_mm3",
                ),
                v(36800),
              ])
            })
            |> ignore
            let reopened : V = @host.checked(() => harness(html, base))
            wait(() => call(reopened, "open", [edited])) |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                wait(() => call(reopened, "saved", [v(".profile.json")])),
                edited,
              ],
            )
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                wait(() => {
                  call(reopened, "saved", [v(".extrusion-report.json")])
                }),
                "geometry_sha256",
              ),
              prop(report, "geometry_sha256"),
            ])
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(global_value("JSON"), "parse", [
                    prop(call(reopened, "el", [v("points")]), "value"),
                  ]),
                  prop(edited, "vertices"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(global_value("JSON"), "parse", [
                    prop(call(reopened, "el", [v("cutout")]), "value"),
                  ]),
                  prop(edited, "cutout"),
                ],
              )
            })
            |> ignore
            let input : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_4"), "default"),
                "join",
                [dir, v("edited.profile.json")],
              )
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                input,
                call(global_value("JSON"), "stringify", [edited]),
              ])
            })
            |> ignore
            let cli : V = @host.checked(() => {
              prop(
                make(global_value("URL"), [
                  v("../bin/moonmold-reference-extrude.mjs"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                "pathname",
              )
            })
            let execution : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_5"), "spawnSync"), [
                prop(global_value("process"), "execPath"),
                sequence([cli, v("--input"), input, v("--format"), v("json")]),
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
            let cli_result : V = @host.checked(() => {
              call(global_value("JSON"), "parse", [prop(execution, "stdout")])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(cli_result, "geometry_sha256"),
                  prop(report, "geometry_sha256"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(global_value("JSON"), "parse", [
                    prop(prop(cli_result, "exports"), "recipe"),
                  ]),
                  edited,
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                then_value(v(scalar(prop(ui, "coordinates"), "length") > 0.0), () => {
                  call(prop(ui, "coordinates"), "every", [
                    v(fn(p : V) -> V {
                      return call(p, "every", [
                        prop(global_value("Number"), "isFinite"),
                      ])
                    }),
                  ])
                }),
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
          "real HTTP invalid geometry, changed draft, repeat preview and pending cancellation preserve the applied build",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let group_11562 : V = wait(() => live(t))
            let ui : V = prop(group_11562, "ui")
            wait(() => call(ui, "build", [])) |> ignore
            let original : V = wait(() => {
              call(ui, "saved", [v(".profile.json")])
            })
            let links : V = @host.checked(() => {
              prop(call(ui, "el", [v("downloads")]), "children")
            })
            @host.checked(() => {
              call(ui, "change", [v("transform-selection"), v("cutout")])
            })
            |> ignore
            @host.checked(() => call(ui, "change", [v("transform-x"), v(100)]))
            |> ignore
            wait(() => call(ui, "preview", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("transform-apply")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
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
                  prop(call(ui, "el", [v("transform-status")]), "textContent"),
                  make(global_value("RegExp"), [v("unchanged"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(global_value("JSON"), "parse", [
                    prop(call(ui, "el", [v("cutout")]), "value"),
                  ]),
                  prop(original, "cutout"),
                ],
              )
            })
            |> ignore
            @host.checked(() => call(ui, "change", [v("transform-x"), v(0.1)]))
            |> ignore
            wait(() => call(ui, "preview", [])) |> ignore
            @host.checked(() => call(ui, "change", [v("height"), v(1.2)]))
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("transform-apply")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            wait(() => call(ui, "apply", [])) |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(ui, "saved", [v(".profile.json")])), original],
            )
            |> ignore
            wait(() => call(ui, "preview", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(ui, "el", [v("transform-status")]), "textContent"),
                  make(global_value("RegExp"), [v("Candidate only"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(ui, "change", [v("transform-angle"), v(15)])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("transform-apply")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            let hold : V = @host.checked(() => call(ui, "holdNext", []))
            let pending : V = @host.checked(() => call(ui, "preview", []))
            wait(() => prop(hold, "ready")) |> ignore
            let count : V = prop(prop(ui, "calls"), "length")
            wait(() => call(ui, "preview", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(ui, "calls"), "length"), count],
              )
            })
            |> ignore
            @host.checked(() => call(ui, "cancel", [])) |> ignore
            @host.checked(() => call(hold, "release", [])) |> ignore
            wait(() => pending) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("transform-apply")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(ui, "el", [v("transform-status")]), "textContent"),
                  make(global_value("RegExp"), [v("cancelled"), v("")]),
                ],
              )
            })
            |> ignore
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
                "equal",
                [prop(call(ui, "el", [v("height")]), "value"), v("1.2")],
              )
            })
            |> ignore
            wait(() => call(ui, "preview", [])) |> ignore
            wait(() => call(ui, "apply", [])) |> ignore
            ({
              let arguments : FixedArray[V] = [
                prop(
                  wait(() => call(ui, "saved", [v(".profile.json")])),
                  "height",
                ),
                v(1.2),
              ]
              @host.checked(() => invoke(near.val, arguments))
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(ui, "el", [v("transform-apply")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            let applied_calls : V = prop(prop(ui, "calls"), "length")
            wait(() => call(ui, "apply", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(ui, "calls"), "length"), applied_calls],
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
