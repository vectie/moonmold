///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  call,
  invoke,
  make,
  put,
  lookup,
  string,
  number,
  combine,
  obj,
  merge,
  sequence,
  entries,
  spread,
  default_value,
  wait,
  promise,
}

///|
let api_bindings : V = obj([])

///|
let example : Ref[V] = Ref(undef())

///|
let near : Ref[V] = Ref(undef())

///|
let center : Ref[V] = Ref(undef())

///|
fn request(arg_0 : V, arg_1 : V) -> V {
  let layout : V = default_value(arg_0, () => example.val)
  let extra : V = default_value(arg_1, () => obj([]))
  let before : V = invoke(
    prop(prop(api_bindings, "dependency_5"), "composeReferenceLayout"),
    [layout],
  )
  return merge([
    obj([
      ("layout", layout),
      ("instance_id", prop(lookup(prop(layout, "instances"), v(0)), "id")),
      ("size_mm", sequence([v(1), v(1), v(1)])),
      ("allow_enlarge", v(false)),
      ("expected_layout_sha256", prop(before, "layout_sha256")),
      ("expected_geometry_sha256", prop(before, "geometry_sha256")),
    ]),
    extra,
    obj([]),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    example.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          make(global_value("URL"), [
            v("../fixtures/reference-layout.json"),
            prop(prop(api_bindings, "meta"), "url"),
          ]),
          v("utf8"),
        ])
      }),
    ])
    near.val = v(fn(a : V, b : V) -> V {
      return call(a, "forEach", [
        v(fn(n : V, i : V) -> V {
          return call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "ok",
            [
              v(
                number(
                  call(global_value("Math"), "abs", [
                    v(number(n) - number(lookup(b, i))),
                  ]),
                ) <
                1.0e-8,
              ),
              v(string(a) + " != " + string(b)),
            ],
          )
        }),
      ])
    })
    center.val = v(fn(b : V) -> V {
      return call(prop(b, "min"), "map", [
        v(fn(n : V, i : V) -> V {
          return v(number(combine(n, lookup(prop(b, "max"), i))) / 2.0)
        }),
      ])
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "fits rotated mixed-unit geometry uniformly in world XYZ, retaining center, sources and other placements",
        ),
        v(fn() -> V {
          for ground in entries(sequence([v(false), v(true)])) {
            let layout : V = invoke(global_value("structuredClone"), [
              example.val,
            ])
            put(
              prop(lookup(prop(layout, "instances"), v(0)), "source"),
              "units",
              v("in"),
            )
            |> ignore
            put(
              lookup(prop(layout, "instances"), v(0)),
              "transform",
              obj([
                ("scale", v(2)),
                ("rotation_deg", sequence([v(23), v(17), v(61)])),
                ("translation_mm", sequence([v(80), v(-23.0), v(12)])),
                ("center_and_ground", ground),
              ]),
            )
            |> ignore
            let frozen : V = call(global_value("JSON"), "stringify", [layout])
            let before : V = invoke(
              prop(prop(api_bindings, "dependency_5"), "composeReferenceLayout"),
              [layout],
            )
            let next : V = invoke(
              prop(prop(api_bindings, "dependency_6"), "fitReferenceEnvelope"),
              [
                request(
                  layout,
                  obj([("size_mm", sequence([v(19), v(11), v(7)]))]),
                ),
              ],
            )
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              call(global_value("JSON"), "stringify", [layout]),
              frozen,
            ])
            |> ignore
            invoke(near.val, [
              invoke(center.val, [
                prop(lookup(prop(next, "parts"), v(0)), "bounds"),
              ]),
              invoke(center.val, [
                prop(lookup(prop(before, "parts"), v(0)), "bounds"),
              ]),
            ])
            |> ignore
            let factor : V = call(
              global_value("Math"),
              "min",
              spread([
                v(
                  call(global_value("Array"), "from", [
                    call(
                      prop(
                        prop(lookup(prop(before, "parts"), v(0)), "bounds"),
                        "size",
                      ),
                      "map",
                      [
                        v(fn(n : V, i : V) -> V {
                          return v(
                            number(lookup(sequence([v(19), v(11), v(7)]), i)) /
                            number(n),
                          )
                        }),
                      ],
                    ),
                  ]),
                ),
              ]).cast(),
            )
            invoke(near.val, [
              prop(prop(lookup(prop(next, "parts"), v(0)), "bounds"), "size"),
              call(
                prop(
                  prop(lookup(prop(before, "parts"), v(0)), "bounds"),
                  "size",
                ),
                "map",
                [v(fn(n : V) -> V { return v(number(n) * number(factor)) })],
              ),
            ])
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  lookup(prop(prop(next, "layout"), "instances"), v(0)),
                  "source",
                ),
                prop(
                  lookup(prop(prop(before, "layout"), "instances"), v(0)),
                  "source",
                ),
              ],
            )
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                call(prop(prop(next, "layout"), "instances"), "slice", [v(1)]),
                call(prop(prop(before, "layout"), "instances"), "slice", [v(1)]),
              ],
            )
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                call(prop(next, "parts"), "slice", [v(1)]),
                call(prop(before, "parts"), "slice", [v(1)]),
              ],
            )
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  prop(
                    lookup(prop(prop(next, "layout"), "instances"), v(0)),
                    "transform",
                  ),
                  "rotation_deg",
                ),
                sequence([v(23), v(17), v(61)]),
              ],
            )
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                prop(
                  lookup(prop(prop(next, "layout"), "instances"), v(0)),
                  "transform",
                ),
                "center_and_ground",
              ),
              ground,
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(prop(next, "envelope_fit"), "physical_authority"),
              v(false),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(next, "physical_authority"),
              v(false),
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
                      prop(prop(next, "exports"), "layout"),
                    ]),
                  ],
                ),
                "geometry_sha256",
              ),
              prop(next, "geometry_sha256"),
            ])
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
          "planar references ignore zero-size axis; enlargement is opt-in and repeated fit is stable",
        ),
        v(fn() -> V {
          let before : V = invoke(
            prop(prop(api_bindings, "dependency_5"), "composeReferenceLayout"),
            [example.val],
          )
          let stay : V = invoke(
            prop(prop(api_bindings, "dependency_6"), "fitReferenceEnvelope"),
            [
              request(
                example.val,
                obj([("size_mm", sequence([v(100), v(100), v(100)]))]),
              ),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(stay, "layout_sha256"),
            prop(before, "layout_sha256"),
          ])
          |> ignore
          let next : V = invoke(
            prop(prop(api_bindings, "dependency_6"), "fitReferenceEnvelope"),
            [
              request(
                example.val,
                obj([
                  ("size_mm", sequence([v(4), v(6), v(1)])),
                  ("allow_enlarge", v(true)),
                ]),
              ),
            ],
          )
          invoke(near.val, [
            prop(prop(lookup(prop(next, "parts"), v(0)), "bounds"), "size"),
            sequence([v(4), v(6), v(0)]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(next, "envelope_fit"), "scale_factor"),
            v(2),
          ])
          |> ignore
          let repeat : V = invoke(
            prop(prop(api_bindings, "dependency_6"), "fitReferenceEnvelope"),
            [
              request(
                prop(next, "layout"),
                obj([
                  ("size_mm", sequence([v(4), v(6), v(1)])),
                  ("allow_enlarge", v(true)),
                ]),
              ),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(repeat, "geometry_sha256"),
            prop(next, "geometry_sha256"),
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
          "rejects invalid dimensions, stale identity, unknown selection, arbitrary fields and unsupported scales",
        ),
        v(fn() -> V {
          for
            size in entries(
              sequence([
                sequence([v(0), v(1), v(1)]),
                sequence([v(-1.0), v(1), v(1)]),
                sequence([global_value("Infinity"), v(1), v(1)]),
                sequence([global_value("NaN"), v(1), v(1)]),
                sequence([v("1"), v(1), v(1)]),
                sequence([v(1), v(1)]),
                sequence([v(10000000000.0), v(1), v(1)]),
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_6"),
                      "fitReferenceEnvelope",
                    ),
                    [request(example.val, obj([("size_mm", size)]))],
                  )
                }),
                make(global_value("RegExp"), [v("finite positive"), v("")]),
              ],
            )
            |> ignore
          }
          for
            extra in entries(
              sequence([
                obj([("expected_layout_sha256", v("bad"))]),
                obj([("expected_geometry_sha256", v("bad"))]),
                obj([("instance_id", v("missing"))]),
                obj([("allow_enlarge", v("yes"))]),
                obj([("script", v("x"))]),
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_6"),
                      "fitReferenceEnvelope",
                    ),
                    [request(example.val, extra)],
                  )
                }),
              ],
            )
            |> ignore
          }
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_6"), "fitReferenceEnvelope"),
                [
                  request(
                    example.val,
                    obj([
                      (
                        "size_mm",
                        sequence([v(1.0e-20), v(1.0e-20), v(1.0e-20)]),
                      ),
                    ]),
                  ),
                ],
              )
            }),
            make(global_value("RegExp"), [v("scale must"), v("")]),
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
          "actual operator HTTP route returns editable geometry and rejects stale requests without provider execution",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let workspace : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_4"), "default"),
                  "join",
                  [
                    call(
                      prop(prop(api_bindings, "dependency_3"), "default"),
                      "tmpdir",
                      [],
                    ),
                    v("moonmold-envelope-"),
                  ],
                ),
              ])
            })
            let server : V = @host.checked(() => {
              invoke(
                prop(prop(api_bindings, "dependency_7"), "createOperatorServer"),
                [obj([("workspaceRoot", workspace)])],
              )
            })
            wait(() => {
              make(global_value("Promise"), [
                v(fn(resolve : V) -> V {
                  return call(server, "listen", [v(0), v("127.0.0.1"), resolve])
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
                    invoke(prop(prop(api_bindings, "dependency_2"), "rm"), [
                      workspace,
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
            let post : V = v(fn(body : V) -> V {
              return invoke(global_value("fetch"), [
                combine(base, v("/api/reference-layout/fit-envelope")),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  ("body", call(global_value("JSON"), "stringify", [body])),
                ]),
              ])
            })
            let response : V = wait(() => {
              invoke(post, [request(undef(), undef())])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(response, "status"), v(200)],
              )
            })
            |> ignore
            let actual : V = wait(() => call(response, "json", []))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  actual,
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_6"),
                      "fitReferenceEnvelope",
                    ),
                    [request(undef(), undef())],
                  ),
                ],
              )
            })
            |> ignore
            let stale : V = wait(() => {
              invoke(post, [
                request(
                  example.val,
                  obj([("expected_layout_sha256", v("bad"))]),
                ),
              ])
            })
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                v(number(prop(stale, "status")) >= 400.0),
              ])
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
              prop(wait(() => call(stale, "json", [])), "message"),
              make(global_value("RegExp"), [v("current layout"), v("")]),
            ])
            |> ignore
            let page : V = {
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
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  page,
                  make(global_value("RegExp"), [
                    v("Fit selected reference inside a size envelope"),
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
