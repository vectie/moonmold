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
  then_value,
  default_value,
  type_name,
  wait,
  promise,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let seed : Ref[V] = Ref(undef())

///|
let ep : Ref[V] = Ref(undef())

///|
let request : Ref[V] = Ref(undef())

///|
let close : Ref[V] = Ref(undef())

///|
fn serve(t : V) -> V {
  promise(() => {
    let dir : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
        call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
          invoke(prop(prop(api_bindings, "dependency_3"), "tmpdir"), []),
          v("moonmold-angle-"),
        ]),
      ])
    })
    let server : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_8"), "createOperatorServer"), [
        obj([("workspaceRoot", dir)]),
      ])
    })
    wait(() => {
      make(global_value("Promise"), [
        v(fn(resolve : V) -> V {
          return call(server, "listen", [v(0), v("127.0.0.1"), resolve])
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      call(t, "after", [
        v(fn() -> V {
          return make(global_value("Promise"), [
            v(fn(resolve : V) -> V { return call(server, "close", [resolve]) }),
          ])
        }),
      ])
    })
    |> ignore
    return @host.checked(() => {
      v("http://127.0.0.1:" + string(prop(call(server, "address", []), "port")))
    })
  })
}

///|
fn harness(t : V) -> V {
  promise(() => {
    let base : V = wait(() => serve(t))
    let html : V = {
      let pending_item = call(
        wait(() => {
          invoke(global_value("fetch"), [combine(base, v("/reference-layout"))])
        }),
        "text",
        [],
      )
      wait(() => pending_item)
    }
    let elements : V = @host.checked(() => make(global_value("Map"), []))
    let blobs : V = @host.checked(() => make(global_value("Map"), []))
    let revoked : V = sequence([])
    let calls : V = sequence([])
    let draw : V = sequence([])
    let mut serial : V = v(0)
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
                  let k : V = @host.prop(args_list, "0")
                  let v_value : V = @host.prop(args_list, "1")
                  put(prop(receiver, "handlers"), string(k), v_value) |> ignore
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
                  let a : V = @host.call(args_list, "slice", [@host.v(0)])
                  call(
                    prop(receiver, "children"),
                    "push",
                    spread([v(call(global_value("Array"), "from", [a]))]).cast(),
                  )
                  |> ignore
                  undef()
                }),
              ),
              (
                "removeAttribute",
                @host.wrap_method(fn(receiver : V, args_list : V) -> V {
                  let k : V = @host.prop(args_list, "0")
                  call(global_value("Reflect"), "deleteProperty", [
                    receiver,
                    v(string(k)),
                  ])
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
    let ctx : V = @host.checked(() => {
      obj([
        (
          "clearRect",
          v(fn() -> V {
            put(draw, "length", v(0)) |> ignore
            undef()
          }),
        ),
        ("beginPath", v(fn() -> V { undef() })),
        (
          "moveTo",
          @host.wrap_method(fn(receiver : V, args_list : V) -> V {
            let p : V = @host.call(args_list, "slice", [@host.v(0)])
            call(draw, "push", [
              sequence(
                spread([
                  sequence([v("move")]),
                  v(call(global_value("Array"), "from", [p])),
                  sequence([prop(receiver, "strokeStyle")]),
                ]).cast(),
              ),
            ])
            |> ignore
            undef()
          }),
        ),
        (
          "lineTo",
          @host.wrap_method(fn(receiver : V, args_list : V) -> V {
            let p : V = @host.call(args_list, "slice", [@host.v(0)])
            call(draw, "push", [
              sequence(
                spread([
                  sequence([v("line")]),
                  v(call(global_value("Array"), "from", [p])),
                  sequence([prop(receiver, "strokeStyle")]),
                ]).cast(),
              ),
            ])
            |> ignore
            undef()
          }),
        ),
        ("stroke", v(fn() -> V { undef() })),
        (
          "fillText",
          @host.wrap_method(fn(_receiver : V, args_list : V) -> V {
            let p : V = @host.call(args_list, "slice", [@host.v(0)])
            call(draw, "push", [
              sequence(
                spread([
                  sequence([v("text")]),
                  v(call(global_value("Array"), "from", [p])),
                ]).cast(),
              ),
            ])
            |> ignore
            undef()
          }),
        ),
      ])
    })
    @host.checked(() => {
      put(el(v("preview")), "getContext", v(fn() -> V { return ctx }))
    })
    |> ignore
    @host.checked(() => put(el(v("preview")), "width", v(1000))) |> ignore
    @host.checked(() => put(el(v("preview")), "height", v(400))) |> ignore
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
                let response : V = wait(() => {
                  invoke(global_value("fetch"), [combine(base, url), options])
                })
                if truthy(
                    @host.checked(() => call(url, "endsWith", [v("/angle")])),
                  ) {
                  if truthy(hold) {
                    wait(() => {
                      make(global_value("Promise"), [
                        v(fn(resolve : V) -> V {
                          return {
                            hold = resolve
                            hold
                          }
                        }),
                      ])
                    })
                    |> ignore
                  }
                  if truthy(mismatch) {
                    let report : V = wait(() => call(response, "json", []))
                    @host.checked(() => {
                      put(prop(report, "endpoint_c"), "vertex_index", v(99))
                    })
                    |> ignore
                    return obj([
                      ("ok", v(true)),
                      (
                        "json",
                        v(fn() -> V { promise(() => { return report }) }),
                      ),
                    ])
                  }
                }
                return response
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
    let fire : V = v(fn(id : V, arg_1 : V) -> V {
      let type_value : V = default_value(arg_1, () => v("click"))
      return call(prop(el(id), "handlers"), string(type_value), [
        obj([("preventDefault", v(fn() -> V { undef() }))]),
      ])
    })
    let load : V = v(fn(layout : V) -> V {
      promise(() => {
        @host.checked(() => {
          put(
            el(v("layout-file")),
            "files",
            sequence([
              obj([
                ("size", v(5000)),
                (
                  "text",
                  v(fn() -> V {
                    promise(() => {
                      return @host.checked(() => {
                        call(global_value("JSON"), "stringify", [
                          coalesce(layout, () => seed.val),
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
        wait(() => invoke(fire, [v("load-form"), v("submit")])) |> ignore
        undef()
      })
    })
    let choose : V = v(fn(side : V, index : V, arg_2 : V) -> V {
      let instance : V = default_value(arg_2, () => v("arms"))
      put(el(v("angle-" + string(side) + "-instance")), "value", instance)
      |> ignore
      invoke(fire, [v("angle-" + string(side) + "-instance"), v("change")])
      |> ignore
      put(
        el(v("angle-" + string(side) + "-vertex")),
        "value",
        invoke(global_value("String"), [index]),
      )
      |> ignore
      invoke(fire, [v("angle-" + string(side) + "-vertex"), v("input")])
      |> ignore
      undef()
    })
    return @host.checked(() => {
      obj([
        ("el", v(el)),
        ("blobs", blobs),
        ("revoked", revoked),
        ("calls", calls),
        ("draw", draw),
        ("fire", fire),
        ("load", load),
        ("choose", choose),
        (
          "select",
          v(fn() -> V {
            invoke(choose, [v("a"), v(0)]) |> ignore
            invoke(choose, [v("b"), v(1)]) |> ignore
            invoke(choose, [v("c"), v(2)]) |> ignore
            undef()
          }),
        ),
        (
          "measure",
          v(fn() -> V { return invoke(fire, [v("angle-form"), v("submit")]) }),
        ),
        (
          "hold",
          v(fn() -> V {
            ({
              hold = v(true)
              hold
            })
            |> ignore
            undef()
          }),
        ),
        (
          "isHeld",
          v(fn() -> V { return v(same(v(type_name(hold)), v("function"))) }),
        ),
        (
          "release",
          v(fn() -> V {
            let resolve : V = hold
            ({
              hold = absent
              hold
            })
            |> ignore
            invoke(resolve, []) |> ignore
            undef()
          }),
        ),
        (
          "mismatch",
          v(fn(v_value : V) -> V {
            ({
              mismatch = v_value
              mismatch
            })
            |> ignore
            undef()
          }),
        ),
      ])
    })
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  seed.val = obj([
    ("contract_id", v("moonmold.reference-layout.v1")),
    ("name", v("three-point-review")),
    (
      "instances",
      sequence([
        obj([
          ("id", v("arms")),
          (
            "source",
            obj([
              ("input_format", v("obj")),
              ("units", v("mm")),
              ("name", v("orthogonal-arms")),
              (
                "text",
                v("v 1 0 0\nv 0 0 0\nv 0 1 0\nv -1 0 0\nv 0 0 1\nf 1 2 3\n"),
              ),
            ]),
          ),
          ("transform", obj([])),
        ]),
        obj([
          ("id", v("other")),
          (
            "source",
            obj([
              ("input_format", v("obj")),
              ("units", v("mm")),
              ("text", v("v 0 0 0\nv 1 0 0\nv 0 1 0\nf 1 2 3\n")),
            ]),
          ),
          ("transform", obj([("translation_mm", sequence([v(0), v(0), v(3)]))])),
        ]),
      ]),
    ),
  ])
  ep.val = v(fn(vertex_index : V, arg_1 : V) -> V {
    let instance_id : V = default_value(arg_1, () => v("arms"))
    return obj([("instance_id", instance_id), ("vertex_index", vertex_index)])
  })
  request.val = v(fn(arg_0 : V, arg_1 : V, arg_2 : V, arg_3 : V) -> V {
    let layout : V = default_value(arg_0, () => seed.val)
    let a : V = default_value(arg_1, () => invoke(ep.val, [v(0)]))
    let b : V = default_value(arg_2, () => invoke(ep.val, [v(1)]))
    let c : V = default_value(arg_3, () => invoke(ep.val, [v(2)]))
    let composed : V = invoke(
      prop(prop(api_bindings, "dependency_7"), "composeReferenceLayout"),
      [layout],
    )
    return obj([
      ("layout", invoke(global_value("structuredClone"), [layout])),
      ("endpoint_a", a),
      ("vertex_b", b),
      ("endpoint_c", c),
      ("expected_layout_sha256", prop(composed, "layout_sha256")),
      ("expected_geometry_sha256", prop(composed, "geometry_sha256")),
    ])
  })
  close.val = v(fn(a : V, b : V) -> V {
    return call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
      v(
        number(call(global_value("Math"), "abs", [v(number(a) - number(b))])) <
        1.0e-10,
      ),
      v(string(a) + " != " + string(b)),
    ])
  })
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "right, acute, obtuse, collinear, reversed and cross-instance 3D arms retain exact provenance",
    ),
    v(fn() -> V {
      let input : V = invoke(request.val, [])
      let before : V = invoke(global_value("structuredClone"), [input])
      let report : V = invoke(
        prop(prop(api_bindings, "dependency_6"), "measureReferenceAngle"),
        [input],
      )
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        input, before,
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(report, "angle_abc_degrees"),
        v(90),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        prop(prop(report, "vertex_b"), "coordinates_mm"),
        sequence([v(0), v(0), v(0)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(report, "arm_ba_length_mm"),
        v(1),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(report, "arm_bc_length_mm"),
        v(1),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(report, "physical_authority"),
        v(false),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
        prop(report, "qualification"),
        make(global_value("RegExp"), [v("not a dihedral"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(
          invoke(
            prop(prop(api_bindings, "dependency_6"), "measureReferenceAngle"),
            [
              invoke(request.val, [
                seed.val,
                invoke(ep.val, [v(2)]),
                invoke(ep.val, [v(1)]),
                invoke(ep.val, [v(0)]),
              ]),
            ],
          ),
          "angle_abc_degrees",
        ),
        v(90),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(
          invoke(
            prop(prop(api_bindings, "dependency_6"), "measureReferenceAngle"),
            [
              invoke(request.val, [
                seed.val,
                invoke(ep.val, [v(0)]),
                invoke(ep.val, [v(1)]),
                invoke(ep.val, [v(0)]),
              ]),
            ],
          ),
          "angle_abc_degrees",
        ),
        v(0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(
          invoke(
            prop(prop(api_bindings, "dependency_6"), "measureReferenceAngle"),
            [
              invoke(request.val, [
                seed.val,
                invoke(ep.val, [v(0)]),
                invoke(ep.val, [v(1)]),
                invoke(ep.val, [v(3)]),
              ]),
            ],
          ),
          "angle_abc_degrees",
        ),
        v(180),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(
          invoke(
            prop(prop(api_bindings, "dependency_6"), "measureReferenceAngle"),
            [
              invoke(request.val, [
                seed.val,
                invoke(ep.val, [v(0)]),
                invoke(ep.val, [v(1)]),
                invoke(ep.val, [v(0), v("other")]),
              ]),
            ],
          ),
          "angle_abc_degrees",
        ),
        v(90),
      ])
      |> ignore
      for
        element_2143 in entries(
          sequence([
            sequence([v(1), v(1), v(45)]),
            sequence([v(-1.0), v(1), v(135)]),
            sequence([
              v(1),
              v(1.0e-12),
              v(
                number(call(global_value("Math"), "atan2", [v(1.0e-12), v(1)])) *
                180.0 /
                number(prop(global_value("Math"), "PI")),
              ),
            ]),
          ]),
        ) {
        let group_2143 : V = element_2143
        let x : V = opt(group_2143, "0")
        let y : V = opt(group_2143, "1")
        let expected : V = opt(group_2143, "2")
        let layout : V = invoke(global_value("structuredClone"), [seed.val])
        put(
          prop(lookup(prop(layout, "instances"), v(0)), "source"),
          "text",
          combine(
            prop(
              prop(lookup(prop(layout, "instances"), v(0)), "source"),
              "text",
            ),
            v("v " + string(x) + " " + string(y) + " 0\n"),
          ),
        )
        |> ignore
        invoke(close.val, [
          prop(
            invoke(
              prop(prop(api_bindings, "dependency_6"), "measureReferenceAngle"),
              [
                invoke(request.val, [
                  layout,
                  invoke(ep.val, [v(0)]),
                  invoke(ep.val, [v(1)]),
                  invoke(ep.val, [v(5)]),
                ]),
              ],
            ),
            "angle_abc_degrees",
          ),
          expected,
        ])
        |> ignore
      }
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(prop(report, "endpoint_a"), "source_sha256"),
        prop(
          lookup(
            prop(
              invoke(
                prop(
                  prop(api_bindings, "dependency_7"),
                  "composeReferenceLayout",
                ),
                [seed.val],
              ),
              "parts",
            ),
            v(0),
          ),
          "source_sha256",
        ),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
        call(prop(report, "limitations"), "join", [v(" ")]),
        make(global_value("RegExp"), [v("IEEE double precision"), v("")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "shared placed extraction honors units, rotation, scale, grounding and part-selected local order",
    ),
    v(fn() -> V {
      promise(() => {
        for units in entries(sequence([v("mm"), v("cm"), v("m"), v("in")])) {
          let layout : V = @host.checked(() => {
            invoke(global_value("structuredClone"), [seed.val])
          })
          @host.checked(() => {
            put(
              prop(lookup(prop(layout, "instances"), v(0)), "source"),
              "units",
              units,
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              lookup(prop(layout, "instances"), v(0)),
              "transform",
              obj([
                ("scale", v(2)),
                ("rotation_deg", sequence([v(35), v(20), v(91)])),
                ("translation_mm", sequence([v(100), v(-30.0), v(4)])),
                ("center_and_ground", v(true)),
              ]),
            )
          })
          |> ignore
          let composed : V = @host.checked(() => {
            invoke(
              prop(prop(api_bindings, "dependency_7"), "composeReferenceLayout"),
              [layout],
            )
          })
          let report : V = @host.checked(() => {
            invoke(
              prop(prop(api_bindings, "dependency_6"), "measureReferenceAngle"),
              [invoke(request.val, [layout])],
            )
          })
          @host.checked(() => {
            invoke(close.val, [prop(report, "angle_abc_degrees"), v(90)])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(prop(report, "endpoint_a"), "coordinates_mm"),
                lookup(prop(composed, "vertices"), v(0)),
              ],
            )
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(prop(report, "endpoint_c"), "transform"),
                prop(lookup(prop(composed, "parts"), v(0)), "transform"),
              ],
            )
          })
          |> ignore
        }
        let selected : V = call(global_value("JSON"), "parse", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
              make(global_value("URL"), [
                v("../fixtures/reference-alignment.layout.json"),
                prop(prop(api_bindings, "meta"), "url"),
              ]),
              v("utf8"),
            ])
          }),
        ])
        let report : V = @host.checked(() => {
          invoke(
            prop(prop(api_bindings, "dependency_6"), "measureReferenceAngle"),
            [
              invoke(request.val, [
                selected,
                invoke(ep.val, [v(0), v("panel")]),
                invoke(ep.val, [v(1), v("panel")]),
                invoke(ep.val, [v(2), v("panel")]),
              ]),
            ],
          )
        })
        @host.checked(() => {
          invoke(close.val, [prop(report, "angle_abc_degrees"), v(90)])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(report, "endpoint_c"), "source_vertex_index"),
            v(2),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(prop(report, "endpoint_a"), "selection"), "part_ids"),
              sequence([v("object-1")]),
            ],
          )
        })
        |> ignore
        let saved : V = @host.checked(() => {
          call(global_value("JSON"), "parse", [
            prop(
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_7"),
                    "composeReferenceLayout",
                  ),
                  [selected],
                ),
                "exports",
              ),
              "layout",
            ),
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(
                prop(
                  prop(api_bindings, "dependency_6"),
                  "measureReferenceAngle",
                ),
                [
                  invoke(request.val, [
                    saved,
                    invoke(ep.val, [v(0), v("panel")]),
                    invoke(ep.val, [v(1), v("panel")]),
                    invoke(ep.val, [v(2), v("panel")]),
                  ]),
                ],
              ),
              report,
            ],
          )
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "zero represented arms, invalid selectors, stale revisions and arbitrary fields fail without mutation",
    ),
    v(fn() -> V {
      for
        input in entries(
          sequence([
            invoke(request.val, [seed.val, invoke(ep.val, [v(1)])]),
            invoke(request.val, [
              seed.val,
              invoke(ep.val, [v(0)]),
              invoke(ep.val, [v(1)]),
              invoke(ep.val, [v(1)]),
            ]),
            merge([
              obj([]),
              invoke(request.val, []),
              obj([("execute", v("shell"))]),
            ]),
            absent,
            sequence([]),
            obj([]),
          ]),
        ) {
        call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
          v(fn() -> V {
            return invoke(
              prop(prop(api_bindings, "dependency_6"), "measureReferenceAngle"),
              [input],
            )
          }),
        ])
        |> ignore
      }
      for
        key in entries(
          sequence([v("endpoint_a"), v("vertex_b"), v("endpoint_c")]),
        ) {
        for
          value in entries(
            sequence([
              invoke(ep.val, [v(-1.0)]),
              invoke(ep.val, [v(99)]),
              invoke(ep.val, [v(0.5)]),
              invoke(ep.val, [v("1")]),
              invoke(ep.val, [v(0), v("missing")]),
              merge([
                obj([]),
                invoke(ep.val, [v(0)]),
                obj([("unknown", v(true))]),
              ]),
              absent,
            ]),
          ) {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(
                  prop(api_bindings, "dependency_6"),
                  "measureReferenceAngle",
                ),
                [
                  merge([
                    obj([]),
                    invoke(request.val, []),
                    obj([(string(key), value)]),
                  ]),
                ],
              )
            }),
          ])
          |> ignore
        }
      }
      for
        key in entries(
          sequence([v("expected_layout_sha256"), v("expected_geometry_sha256")]),
        ) {
        for
          value in entries(
            sequence([undef(), v("no"), call(v("0"), "repeat", [v(64)])]),
          ) {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(
                  prop(api_bindings, "dependency_6"),
                  "measureReferenceAngle",
                ),
                [
                  merge([
                    obj([]),
                    invoke(request.val, []),
                    obj([(string(key), value)]),
                  ]),
                ],
              )
            }),
          ])
          |> ignore
        }
      }
      for
        mutate in entries(
          sequence([
            v(fn(i : V) -> V {
              return put(
                lookup(prop(prop(i, "layout"), "instances"), v(0)),
                "transform",
                obj([("translation_mm", sequence([v(1), v(0), v(0)]))]),
              )
            }),
            v(fn(i : V) -> V {
              return put(
                prop(
                  lookup(prop(prop(i, "layout"), "instances"), v(0)),
                  "source",
                ),
                "text",
                combine(
                  prop(
                    prop(
                      lookup(prop(prop(i, "layout"), "instances"), v(0)),
                      "source",
                    ),
                    "text",
                  ),
                  v("# changed\n"),
                ),
              )
            }),
            v(fn(i : V) -> V {
              return put(
                prop(
                  lookup(prop(prop(i, "layout"), "instances"), v(0)),
                  "source",
                ),
                "units",
                v("cm"),
              )
            }),
            v(fn(i : V) -> V {
              return call(prop(prop(i, "layout"), "instances"), "reverse", [])
            }),
            v(fn(i : V) -> V { return put(prop(i, "layout"), "name", v("new")) }),
          ]),
        ) {
        let input : V = invoke(request.val, [])
        invoke(mutate, [input]) |> ignore
        let before : V = invoke(global_value("structuredClone"), [input])
        call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
          v(fn() -> V {
            return invoke(
              prop(prop(api_bindings, "dependency_6"), "measureReferenceAngle"),
              [input],
            )
          }),
          make(global_value("RegExp"), [v("Stale angle"), v("")]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          input, before,
        ])
        |> ignore
      }
      let coincident : V = invoke(global_value("structuredClone"), [seed.val])
      put(lookup(prop(coincident, "instances"), v(1)), "transform", obj([]))
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_6"), "measureReferenceAngle"),
            [
              invoke(request.val, [
                coincident,
                invoke(ep.val, [v(0)]),
                invoke(ep.val, [v(1)]),
                invoke(ep.val, [v(0), v("other")]),
              ]),
            ],
          )
        }),
        make(global_value("RegExp"), [v("nonzero"), v("")]),
      ])
      |> ignore
      let precision : V = invoke(global_value("structuredClone"), [seed.val])
      put(
        prop(lookup(prop(precision, "instances"), v(0)), "source"),
        "text",
        combine(
          prop(
            prop(lookup(prop(precision, "instances"), v(0)), "source"),
            "text",
          ),
          v("v 1e-20 0 0\n"),
        ),
      )
      |> ignore
      put(
        lookup(prop(precision, "instances"), v(0)),
        "transform",
        obj([("translation_mm", sequence([v(100000000), v(0), v(0)]))]),
      )
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_6"), "measureReferenceAngle"),
            [invoke(request.val, [precision, invoke(ep.val, [v(5)])])],
          )
        }),
        make(global_value("RegExp"), [v("nonzero"), v("")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "production loopback endpoint serves bound angle, strict errors and bounded bodies",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let base : V = wait(() => serve(t))
        let post : V = v(fn(body : V) -> V {
          return invoke(global_value("fetch"), [
            combine(base, v("/api/reference-layout/angle")),
            obj([
              ("method", v("POST")),
              ("body", call(global_value("JSON"), "stringify", [body])),
            ]),
          ])
        })
        let response : V = wait(() => invoke(post, [invoke(request.val, [])]))
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(response, "status"),
            v(200),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          wait(() => call(response, "json", [])),
          invoke(
            prop(prop(api_bindings, "dependency_6"), "measureReferenceAngle"),
            [invoke(request.val, [])],
          ),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            wait(() => {
              invoke(post, [
                merge([
                  obj([]),
                  invoke(request.val, []),
                  obj([
                    ("expected_layout_sha256", call(v("0"), "repeat", [v(64)])),
                  ]),
                ]),
              ])
            }),
            "status",
          ),
          v(400),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            wait(() => {
              invoke(global_value("fetch"), [
                combine(base, v("/api/reference-layout/angle")),
                obj([
                  ("method", v("POST")),
                  ("body", call(v(" "), "repeat", [v(3000001)])),
                ]),
              ])
            }),
            "status",
          ),
          v(400),
        ])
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
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            html,
            make(global_value("RegExp"), [v("id=\"angle-form\""), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            html,
            make(global_value("RegExp"), [v("canvas is a projection"), v("")]),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "served production handlers preview true placed XYZ and both arms, download exact report, retain independent distance workflow",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let h : V = wait(() => harness(t))
        wait(() => call(h, "load", [])) |> ignore
        @host.checked(() => call(h, "select", [])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(call(h, "el", [v("angle-selection")]), "textContent"),
            make(global_value("RegExp"), [
              v("B \\(angle vertex\\) arms\\[1\\]: 0, 0, 0 mm"),
              v(""),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(prop(h, "draw"), "some", [
              v(fn(row : V) -> V {
                return v(same(lookup(row, v(1)), v("Angle B (vertex)")))
              }),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              call(prop(h, "draw"), "filter", [
                v(fn(row : V) -> V {
                  return then_value(v(same(lookup(row, v(0)), v("line"))), () => {
                    v(same(call(row, "at", [v(-1.0)]), v("#a5ed90")))
                  })
                }),
              ]),
              "length",
            ),
            v(6),
          ])
        })
        |> ignore
        wait(() => call(h, "measure", [])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(call(h, "el", [v("angle-status")]), "textContent"),
            make(global_value("RegExp"), [v("90 degrees"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(call(h, "el", [v("angle-download")]), "children"),
              "length",
            ),
            v(1),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          call(global_value("JSON"), "parse", [
            wait(() => {
              call(
                call(prop(h, "blobs"), "get", [
                  prop(
                    lookup(
                      prop(call(h, "el", [v("angle-download")]), "children"),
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
          invoke(
            prop(prop(api_bindings, "dependency_6"), "measureReferenceAngle"),
            [invoke(request.val, [])],
          ),
        ])
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(prop(h, "draw"), "some", [
              v(fn(row : V) -> V {
                return v(same(lookup(row, v(1)), v("ABC at B: 90° (3D)")))
              }),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => put(call(h, "el", [v("yaw")]), "value", v("80")))
        |> ignore
        @host.checked(() => call(h, "fire", [v("yaw"), v("input")])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(prop(h, "draw"), "some", [
              v(fn(row : V) -> V {
                return v(same(lookup(row, v(1)), v("ABC at B: 90° (3D)")))
              }),
            ]),
          ])
        })
        |> ignore
        for
          element_9429 in entries(
            sequence([sequence([v("a"), v(0)]), sequence([v("b"), v(1)])]),
          ) {
          let group_9429 : V = element_9429
          let side : V = opt(group_9429, "0")
          let index : V = opt(group_9429, "1")
          @host.checked(() => {
            put(
              call(h, "el", [v("measure-" + string(side) + "-instance")]),
              "value",
              v("arms"),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              call(h, "el", [v("measure-" + string(side) + "-vertex")]),
              "value",
              invoke(global_value("String"), [index]),
            )
          })
          |> ignore
        }
        wait(() => call(h, "fire", [v("measure-form"), v("submit")])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(call(h, "el", [v("measure-status")]), "textContent"),
            make(global_value("RegExp"), [v("Euclidean distance: 1 mm"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(call(h, "el", [v("angle-download")]), "children"),
              "length",
            ),
            v(1),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "placement edits, apply, undo/redo, empty layouts and reopen revoke reports and require fresh selections",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let h : V = wait(() => harness(t))
        wait(() => call(h, "load", [])) |> ignore
        @host.checked(() => call(h, "select", [])) |> ignore
        wait(() => call(h, "measure", [])) |> ignore
        let link : V = @host.checked(() => {
          prop(
            lookup(prop(call(h, "el", [v("angle-download")]), "children"), v(0)),
            "href",
          )
        })
        @host.checked(() => put(call(h, "el", [v("tx")]), "value", v("3")))
        |> ignore
        @host.checked(() => call(h, "fire", [v("tx"), v("input")])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(prop(h, "revoked"), "includes", [link]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(call(h, "el", [v("angle-controls")]), "disabled"),
            v(true),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(call(h, "el", [v("angle-a-instance")]), "value"),
            v(""),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(call(h, "el", [v("angle-download")]), "children"),
              "length",
            ),
            v(0),
          ])
        })
        |> ignore
        let count : V = prop(prop(h, "calls"), "length")
        wait(() => call(h, "measure", [])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(h, "calls"), "length"),
            count,
          ])
        })
        |> ignore
        wait(() => call(h, "fire", [v("edit-form"), v("submit")])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(call(h, "el", [v("angle-controls")]), "disabled"),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => call(h, "select", [])) |> ignore
        wait(() => call(h, "measure", [])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(call(h, "el", [v("angle-selection")]), "textContent"),
            make(global_value("RegExp"), [v("A arms\\[0\\]: 4, 0, 0 mm"), v("")]),
          ])
        })
        |> ignore
        wait(() => call(h, "fire", [v("layout-undo")])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(call(h, "el", [v("angle-download")]), "children"),
              "length",
            ),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(call(h, "el", [v("angle-b-instance")]), "value"),
            v(""),
          ])
        })
        |> ignore
        wait(() => call(h, "fire", [v("layout-redo")])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(call(h, "el", [v("angle-c-instance")]), "value"),
            v(""),
          ])
        })
        |> ignore
        let single : V = @host.checked(() => {
          merge([
            obj([]),
            invoke(global_value("structuredClone"), [seed.val]),
            obj([
              (
                "instances",
                sequence([
                  invoke(global_value("structuredClone"), [
                    lookup(prop(seed.val, "instances"), v(0)),
                  ]),
                ]),
              ),
            ]),
          ])
        })
        wait(() => call(h, "load", [single])) |> ignore
        @host.checked(() => call(h, "select", [])) |> ignore
        wait(() => call(h, "measure", [])) |> ignore
        wait(() => call(h, "fire", [v("remove")])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(call(h, "el", [v("angle-download")]), "children"),
              "length",
            ),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(call(h, "el", [v("angle-controls")]), "disabled"),
            v(true),
          ])
        })
        |> ignore
        wait(() => call(h, "fire", [v("layout-undo")])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(call(h, "el", [v("angle-a-instance")]), "value"),
            v(""),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "repeated submits, interrupted selection, same-identity mismatched responses and invalid arms cannot publish stale evidence",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let h : V = wait(() => harness(t))
        wait(() => call(h, "load", [])) |> ignore
        @host.checked(() => call(h, "select", [])) |> ignore
        @host.checked(() => call(h, "hold", [])) |> ignore
        let pending : V = @host.checked(() => call(h, "measure", []))
        while truthy(
                v(
                  !same(
                    opt(call(prop(h, "calls"), "at", [v(-1.0)]), "url"),
                    v("/api/reference-layout/angle"),
                  ),
                ),
              ) {
          wait(() => {
            make(global_value("Promise"), [
              v(fn(resolve : V) -> V {
                return invoke(global_value("setImmediate"), [resolve])
              }),
            ])
          })
          |> ignore
        }
        let count : V = prop(prop(h, "calls"), "length")
        wait(() => call(h, "measure", [])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(h, "calls"), "length"),
            count,
          ])
        })
        |> ignore
        @host.checked(() => call(h, "choose", [v("c"), v(4)])) |> ignore
        while truthy(v(!truthy(call(h, "isHeld", [])))) {
          wait(() => {
            make(global_value("Promise"), [
              v(fn(resolve : V) -> V {
                return invoke(global_value("setImmediate"), [resolve])
              }),
            ])
          })
          |> ignore
        }
        @host.checked(() => call(h, "release", [])) |> ignore
        wait(() => pending) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(call(h, "el", [v("angle-download")]), "children"),
              "length",
            ),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => call(h, "select", [])) |> ignore
        @host.checked(() => call(h, "mismatch", [v(true)])) |> ignore
        wait(() => call(h, "measure", [])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(call(h, "el", [v("angle-status")]), "textContent"),
            make(global_value("RegExp"), [v("does not match"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(call(h, "el", [v("angle-download")]), "children"),
              "length",
            ),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => call(h, "mismatch", [v(false)])) |> ignore
        @host.checked(() => call(h, "choose", [v("a"), v(1)])) |> ignore
        wait(() => call(h, "measure", [])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(call(h, "el", [v("angle-status")]), "textContent"),
            make(global_value("RegExp"), [v("nonzero"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => call(h, "choose", [v("a"), v(0)])) |> ignore
        wait(() => call(h, "measure", [])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(call(h, "el", [v("angle-download")]), "children"),
              "length",
            ),
            v(1),
          ])
        })
        |> ignore
        let link : V = @host.checked(() => {
          prop(
            lookup(prop(call(h, "el", [v("angle-download")]), "children"), v(0)),
            "href",
          )
        })
        @host.checked(() => call(h, "choose", [v("a"), v(99)])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(prop(h, "revoked"), "includes", [link]),
          ])
        })
        |> ignore
        wait(() => call(h, "measure", [])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(call(h, "el", [v("angle-status")]), "textContent"),
            make(global_value("RegExp"), [v("zero-based"), v("")]),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  obj([])
}
