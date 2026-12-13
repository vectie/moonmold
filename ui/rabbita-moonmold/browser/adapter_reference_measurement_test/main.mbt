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
  then_value,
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
let seed : Ref[V] = Ref(undef())

///|
let panel_seed : Ref[V] = Ref(undef())

///|
let endpoint : Ref[V] = Ref(undef())

///|
fn request(arg_0 : V, arg_1 : V, arg_2 : V) -> V {
  let layout : V = default_value(arg_0, () => seed.val)
  let a : V = default_value(arg_1, () => {
    invoke(endpoint.val, [v("triangle"), v(0)])
  })
  let b : V = default_value(arg_2, () => {
    invoke(endpoint.val, [v("triangle"), v(1)])
  })
  let composed : V = invoke(
    prop(prop(api_bindings, "dependency_9"), "composeReferenceLayout"),
    [layout],
  )
  return obj([
    ("layout", invoke(global_value("structuredClone"), [layout])),
    ("endpoint_a", a),
    ("endpoint_b", b),
    ("expected_layout_sha256", prop(composed, "layout_sha256")),
    ("expected_geometry_sha256", prop(composed, "geometry_sha256")),
  ])
}

///|
let close : Ref[V] = Ref(undef())

///|
let vector : Ref[V] = Ref(undef())

///|
let sha : Ref[V] = Ref(undef())

///|
fn server_for(t : V) -> V {
  promise(() => {
    let dir : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "mkdtemp"), [
        call(prop(prop(api_bindings, "dependency_6"), "default"), "join", [
          call(prop(prop(api_bindings, "dependency_5"), "default"), "tmpdir", []),
          v("moonmold-measure-http-"),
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
    seed.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
          invoke(fixture.val, [v("reference-measurement.layout.json")]),
          v("utf8"),
        ])
      }),
    ])
    panel_seed.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
          invoke(fixture.val, [v("reference-alignment.layout.json")]),
          v("utf8"),
        ])
      }),
    ])
    endpoint.val = v(fn(instance_id : V, vertex_index : V) -> V {
      return obj([("instance_id", instance_id), ("vertex_index", vertex_index)])
    })
    close.val = v(fn(a : V, b : V) -> V {
      return call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        v(
          number(call(global_value("Math"), "abs", [v(number(a) - number(b))])) <
          1.0e-8,
        ),
        v(string(a) + " != " + string(b)),
      ])
    })
    vector.val = v(fn(a : V, b : V) -> V {
      return call(a, "forEach", [
        v(fn(n : V, i : V) -> V { return invoke(close.val, [n, lookup(b, i)]) }),
      ])
    })
    sha.val = v(fn(bytes : V) -> V {
      return call(
        call(
          invoke(prop(prop(api_bindings, "dependency_4"), "createHash"), [
            v("sha256"),
          ]),
          "update",
          [bytes],
        ),
        "digest",
        [v("hex")],
      )
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_7"), "default"), [
        v(
          "literal 3-4-5, signed XYZ, reversed, zero and same/cross-instance distances",
        ),
        v(fn() -> V {
          let input : V = request(undef(), undef(), undef())
          let before : V = invoke(global_value("structuredClone"), [input])
          let report : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "measureReferenceLayout"),
            [input],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [input, before],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(report, "endpoint_a"), "coordinates_mm"),
              sequence([v(0), v(0), v(0)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(report, "endpoint_b"), "coordinates_mm"),
              sequence([v(3), v(4), v(0)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(report, "delta_b_minus_a_mm"),
              obj([("x", v(3)), ("y", v(4)), ("z", v(0))]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(report, "distance_mm"),
            v(5),
          ])
          |> ignore
          let reverse : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "measureReferenceLayout"),
            [
              request(
                seed.val,
                invoke(endpoint.val, [v("triangle"), v(1)]),
                invoke(endpoint.val, [v("triangle"), v(0)]),
              ),
            ],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(reverse, "delta_b_minus_a_mm"),
              obj([("x", v(-3.0)), ("y", v(-4.0)), ("z", v(0))]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(reverse, "distance_mm"),
            v(5),
          ])
          |> ignore
          let signed : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "measureReferenceLayout"),
            [
              request(
                seed.val,
                invoke(endpoint.val, [v("triangle"), v(0)]),
                invoke(endpoint.val, [v("triangle"), v(3)]),
              ),
            ],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(signed, "delta_b_minus_a_mm"),
              obj([("x", v(-3.0)), ("y", v(-4.0)), ("z", v(-12.0))]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(signed, "distance_mm"),
            v(13),
          ])
          |> ignore
          let cross : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "measureReferenceLayout"),
            [
              request(
                seed.val,
                invoke(endpoint.val, [v("triangle"), v(0)]),
                invoke(endpoint.val, [v("translated"), v(0)]),
              ),
            ],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(cross, "delta_b_minus_a_mm"),
              obj([("x", v(3)), ("y", v(4)), ("z", v(12))]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(cross, "distance_mm"),
            v(13),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(cross, "endpoint_b"), "layout_vertex_index"),
            v(4),
          ])
          |> ignore
          let zero : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "measureReferenceLayout"),
            [
              request(
                seed.val,
                invoke(endpoint.val, [v("triangle"), v(1)]),
                invoke(endpoint.val, [v("triangle"), v(1)]),
              ),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(zero, "distance_mm"),
            v(0),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(zero, "delta_b_minus_a_mm"),
              obj([("x", v(0)), ("y", v(0)), ("z", v(0))]),
            ],
          )
          |> ignore
          let coincident : V = invoke(global_value("structuredClone"), [
            seed.val,
          ])
          put(lookup(prop(coincident, "instances"), v(1)), "transform", obj([]))
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(
                prop(
                  prop(api_bindings, "dependency_8"),
                  "measureReferenceLayout",
                ),
                [
                  request(
                    coincident,
                    invoke(endpoint.val, [v("triangle"), v(0)]),
                    invoke(endpoint.val, [v("translated"), v(0)]),
                  ),
                ],
              ),
              "distance_mm",
            ),
            v(0),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(report, "physical_authority"),
            v(false),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(report, "qualification"),
            make(global_value("RegExp"), [
              v("Not minimum mesh separation"),
              v(""),
            ]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(report, "units"),
            v("mm"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(report, "endpoint_a"), "source_sha256"),
            invoke(sha.val, [
              prop(
                prop(lookup(prop(seed.val, "instances"), v(0)), "source"),
                "text",
              ),
            ]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(report, "layout"),
            undef(),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(report, "exports"),
            undef(),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_7"), "default"), [
        v(
          "unit conversion, scale, independent X/Y/Z rotation, translation and grounding use placed coordinates",
        ),
        v(fn() -> V {
          for
            element_3375 in entries(
              sequence([
                sequence([v("mm"), v(1)]),
                sequence([v("cm"), v(10)]),
                sequence([v("m"), v(1000)]),
                sequence([v("in"), v(25.4)]),
              ]),
            ) {
            let group_3375 : V = element_3375
            let units : V = opt(group_3375, "0")
            let factor : V = opt(group_3375, "1")
            let layout : V = invoke(global_value("structuredClone"), [seed.val])
            put(
              layout,
              "instances",
              sequence([lookup(prop(layout, "instances"), v(0))]),
            )
            |> ignore
            put(
              prop(lookup(prop(layout, "instances"), v(0)), "source"),
              "units",
              units,
            )
            |> ignore
            put(
              lookup(prop(layout, "instances"), v(0)),
              "transform",
              obj([
                ("scale", v(2)),
                ("rotation_deg", sequence([v(0), v(0), v(90)])),
                ("translation_mm", sequence([v(10), v(-20.0), v(30)])),
              ]),
            )
            |> ignore
            let report : V = invoke(
              prop(prop(api_bindings, "dependency_8"), "measureReferenceLayout"),
              [request(layout, undef(), undef())],
            )
            invoke(vector.val, [
              prop(prop(report, "endpoint_a"), "coordinates_mm"),
              sequence([v(10), v(-20.0), v(30)]),
            ])
            |> ignore
            invoke(vector.val, [
              prop(prop(report, "endpoint_b"), "coordinates_mm"),
              sequence([
                v(10.0 - 8.0 * number(factor)),
                combine(v(-20.0), v(6.0 * number(factor))),
                v(30),
              ]),
            ])
            |> ignore
            invoke(close.val, [
              prop(report, "distance_mm"),
              v(10.0 * number(factor)),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(prop(report, "endpoint_a"), "source_units"),
              units,
            ])
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(prop(report, "endpoint_a"), "transform"),
                prop(
                  lookup(
                    prop(
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_9"),
                          "composeReferenceLayout",
                        ),
                        [layout],
                      ),
                      "parts",
                    ),
                    v(0),
                  ),
                  "transform",
                ),
              ],
            )
            |> ignore
          }
          for
            element_4071 in entries(
              sequence([
                sequence([
                  sequence([v(90), v(0), v(0)]),
                  sequence([v(3), v(0), v(4)]),
                ]),
                sequence([
                  sequence([v(0), v(90), v(0)]),
                  sequence([v(0), v(4), v(-3.0)]),
                ]),
                sequence([
                  sequence([v(0), v(0), v(90)]),
                  sequence([v(-4.0), v(3), v(0)]),
                ]),
                sequence([
                  sequence([v(90), v(90), v(90)]),
                  sequence([v(0), v(4), v(-3.0)]),
                ]),
              ]),
            ) {
            let group_4071 : V = element_4071
            let rotation_deg : V = opt(group_4071, "0")
            let expected : V = opt(group_4071, "1")
            let layout : V = invoke(global_value("structuredClone"), [seed.val])
            put(
              lookup(prop(layout, "instances"), v(0)),
              "transform",
              obj([("rotation_deg", rotation_deg)]),
            )
            |> ignore
            invoke(vector.val, [
              prop(
                prop(
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "measureReferenceLayout",
                    ),
                    [request(layout, undef(), undef())],
                  ),
                  "endpoint_b",
                ),
                "coordinates_mm",
              ),
              expected,
            ])
            |> ignore
          }
          let layout : V = invoke(global_value("structuredClone"), [seed.val])
          put(
            lookup(prop(layout, "instances"), v(0)),
            "transform",
            obj([
              ("center_and_ground", v(true)),
              ("translation_mm", sequence([v(10), v(20), v(30)])),
            ]),
          )
          |> ignore
          let report : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "measureReferenceLayout"),
            [request(layout, undef(), undef())],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(report, "endpoint_a"), "coordinates_mm"),
              sequence([v(10), v(20), v(42)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(report, "endpoint_b"), "coordinates_mm"),
              sequence([v(13), v(24), v(42)]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(report, "distance_mm"),
            v(5),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_7"), "default"), [
        v(
          "selected OBJ local order maps to original source vertices; PLY coordinates and source bytes remain exact",
        ),
        v(fn() -> V {
          let input : V = request(
            panel_seed.val,
            invoke(endpoint.val, [v("panel"), v(0)]),
            invoke(endpoint.val, [v("panel"), v(2)]),
          )
          let snapshot : V = invoke(global_value("structuredClone"), [input])
          let report : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "measureReferenceLayout"),
            [input],
          )
          let composed : V = invoke(
            prop(prop(api_bindings, "dependency_9"), "composeReferenceLayout"),
            [panel_seed.val],
          )
          invoke(vector.val, [
            prop(prop(report, "endpoint_a"), "coordinates_mm"),
            sequence([v(130), v(-25.0), v(5)]),
          ])
          |> ignore
          invoke(vector.val, [
            prop(prop(report, "endpoint_b"), "coordinates_mm"),
            sequence([v(70), v(65), v(5)]),
          ])
          |> ignore
          invoke(close.val, [
            prop(report, "distance_mm"),
            call(global_value("Math"), "hypot", [v(60), v(90)]),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(prop(report, "endpoint_a"), "selection"), "part_ids"),
              sequence([v("object-1")]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(report, "endpoint_b"), "source_vertex_index"),
            v(2),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [input, snapshot],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(report, "endpoint_a"), "source_sha256"),
            invoke(sha.val, [
              prop(
                prop(lookup(prop(panel_seed.val, "instances"), v(0)), "source"),
                "text",
              ),
            ]),
          ])
          |> ignore
          let cross : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "measureReferenceLayout"),
            [
              request(
                panel_seed.val,
                invoke(endpoint.val, [v("panel"), v(0)]),
                invoke(endpoint.val, [v("stand"), v(3)]),
              ),
            ],
          )
          invoke(vector.val, [
            prop(prop(cross, "endpoint_b"), "coordinates_mm"),
            sequence([v(10), v(20), v(40)]),
          ])
          |> ignore
          invoke(vector.val, [
            call(global_value("Object"), "values", [
              prop(cross, "delta_b_minus_a_mm"),
            ]),
            sequence([v(-120.0), v(45), v(35)]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(cross, "endpoint_b"), "source_format"),
            v("ply"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(cross, "endpoint_b"), "layout_vertex_index"),
            v(7),
          ])
          |> ignore
          let saved : V = call(global_value("JSON"), "parse", [
            prop(prop(composed, "exports"), "layout"),
          ])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(
                prop(
                  prop(api_bindings, "dependency_8"),
                  "measureReferenceLayout",
                ),
                [
                  request(
                    saved,
                    prop(input, "endpoint_a"),
                    prop(input, "endpoint_b"),
                  ),
                ],
              ),
              report,
            ],
          )
          |> ignore
          let selected : V = invoke(global_value("structuredClone"), [
            panel_seed.val,
          ])
          put(
            prop(lookup(prop(selected, "instances"), v(0)), "source"),
            "part_ids",
            sequence([v("object-2")]),
          )
          |> ignore
          let fresh : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "measureReferenceLayout"),
            [
              request(
                selected,
                invoke(endpoint.val, [v("panel"), v(0)]),
                invoke(endpoint.val, [v("panel"), v(2)]),
              ),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(fresh, "endpoint_b"), "source_vertex_index"),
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
          "binary STL in inches, repeated triangle vertices and retained unreferenced OBJ vertices are selectable",
        ),
        v(fn() -> V {
          promise(() => {
            let bytes : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
                invoke(fixture.val, [v("reference-tetrahedron-binary.stl")]),
              ])
            })
            let layout : V = @host.checked(() => {
              invoke(global_value("structuredClone"), [seed.val])
            })
            @host.checked(() => {
              put(
                lookup(prop(layout, "instances"), v(0)),
                "source",
                obj([
                  ("input_format", v("stl")),
                  ("units", v("in")),
                  ("data_base64", call(bytes, "toString", [v("base64")])),
                ]),
              )
            })
            |> ignore
            let composed : V = @host.checked(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_9"),
                  "composeReferenceLayout",
                ),
                [layout],
              )
            })
            let report : V = @host.checked(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_8"),
                  "measureReferenceLayout",
                ),
                [request(layout, undef(), undef())],
              )
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(prop(report, "endpoint_a"), "source_encoding"),
                  v("binary"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(prop(report, "endpoint_a"), "source_sha256"),
                  invoke(sha.val, [bytes]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(prop(report, "endpoint_b"), "coordinates_mm"),
                  lookup(prop(composed, "vertices"), v(1)),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(prop(report, "endpoint_a"), "coordinates_mm"),
                  sequence([v(0), v(0), v(0)]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(report, "distance_mm"), v(76.19999999999999)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(lookup(prop(layout, "instances"), v(0)), "source"),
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
                "equal",
                [
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_8"),
                        "measureReferenceLayout",
                      ),
                      [
                        request(
                          seed.val,
                          invoke(endpoint.val, [v("triangle"), v(0)]),
                          invoke(endpoint.val, [v("triangle"), v(3)]),
                        ),
                      ],
                    ),
                    "distance_mm",
                  ),
                  v(13),
                ],
              )
            })
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_7"), "default"), arguments)
      })
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_7"), "default"), [
        v(
          "stale source/placement/units/selection/name/order hashes reject; explicit new measurements recompute",
        ),
        v(fn() -> V {
          let original : V = request(undef(), undef(), undef())
          for
            mutate in entries(
              sequence([
                v(fn(input : V) -> V {
                  return put(
                    prop(
                      lookup(prop(prop(input, "layout"), "instances"), v(0)),
                      "source",
                    ),
                    "text",
                    combine(
                      prop(
                        prop(
                          lookup(prop(prop(input, "layout"), "instances"), v(0)),
                          "source",
                        ),
                        "text",
                      ),
                      v("# changed bytes\n"),
                    ),
                  )
                }),
                v(fn(input : V) -> V {
                  return put(
                    prop(
                      lookup(prop(prop(input, "layout"), "instances"), v(0)),
                      "source",
                    ),
                    "units",
                    v("cm"),
                  )
                }),
                v(fn(input : V) -> V {
                  return put(
                    lookup(prop(prop(input, "layout"), "instances"), v(0)),
                    "transform",
                    obj([("translation_mm", sequence([v(1), v(2), v(3)]))]),
                  )
                }),
                v(fn(input : V) -> V {
                  return put(
                    lookup(prop(prop(input, "layout"), "instances"), v(0)),
                    "id",
                    v("renamed"),
                  )
                }),
                v(fn(input : V) -> V {
                  return call(
                    prop(prop(input, "layout"), "instances"),
                    "reverse",
                    [],
                  )
                }),
                v(fn(input : V) -> V {
                  return put(prop(input, "layout"), "name", v("renamed"))
                }),
                v(fn(input : V) -> V {
                  return put(
                    input,
                    "expected_geometry_sha256",
                    call(v("0"), "repeat", [v(64)]),
                  )
                }),
                v(fn(input : V) -> V {
                  return put(
                    input,
                    "expected_layout_sha256",
                    call(v("0"), "repeat", [v(64)]),
                  )
                }),
              ]),
            ) {
            let input : V = invoke(global_value("structuredClone"), [original])
            invoke(mutate, [input]) |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "measureReferenceLayout",
                    ),
                    [input],
                  )
                }),
                make(global_value("RegExp"), [
                  v("Stale endpoint selection"),
                  v(""),
                ]),
              ],
            )
            |> ignore
          }
          let input : V = request(
            panel_seed.val,
            invoke(endpoint.val, [v("panel"), v(0)]),
            invoke(endpoint.val, [v("panel"), v(1)]),
          )
          put(
            prop(
              lookup(prop(prop(input, "layout"), "instances"), v(0)),
              "source",
            ),
            "part_ids",
            sequence([v("object-2")]),
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(
                  prop(api_bindings, "dependency_8"),
                  "measureReferenceLayout",
                ),
                [input],
              )
            }),
            make(global_value("RegExp"), [v("Stale endpoint selection"), v("")]),
          ])
          |> ignore
          let moved : V = invoke(global_value("structuredClone"), [seed.val])
          put(
            prop(lookup(prop(moved, "instances"), v(1)), "transform"),
            "translation_mm",
            sequence([v(6), v(8), v(0)]),
          )
          |> ignore
          let fresh : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "measureReferenceLayout"),
            [
              request(
                moved,
                invoke(endpoint.val, [v("triangle"), v(0)]),
                invoke(endpoint.val, [v("translated"), v(0)]),
              ),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(fresh, "distance_mm"),
            v(10),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(fresh, "delta_b_minus_a_mm"),
              obj([("x", v(6)), ("y", v(8)), ("z", v(0))]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [
              prop(fresh, "layout_sha256"),
              prop(original, "expected_layout_sha256"),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                prop(lookup(prop(seed.val, "instances"), v(1)), "transform"),
                "translation_mm",
              ),
              sequence([v(3), v(4), v(12)]),
            ],
          )
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_7"), "default"), [
        v(
          "strict request shape, indices, hashes and existing layout bounds fail without mutation",
        ),
        v(fn() -> V {
          for
            input in entries(
              sequence([
                absent,
                sequence([]),
                obj([]),
                merge([
                  obj([]),
                  request(undef(), undef(), undef()),
                  obj([("extra", v(true))]),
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
                      "measureReferenceLayout",
                    ),
                    [input],
                  )
                }),
                obj([("code", v("invalid-reference-measurement"))]),
              ],
            )
            |> ignore
          }
          for key in entries(sequence([v("endpoint_a"), v("endpoint_b")])) {
            for
              value in entries(
                sequence(
                  spread([
                    sequence([absent]),
                    sequence([sequence([])]),
                    sequence([obj([])]),
                    sequence([invoke(endpoint.val, [v("missing"), v(0)])]),
                    sequence([invoke(endpoint.val, [v(1), v(0)])]),
                    sequence([
                      merge([
                        obj([]),
                        invoke(endpoint.val, [v("triangle"), v(0)]),
                        obj([("extra", v(true))]),
                      ]),
                    ]),
                    v(
                      call(global_value("Array"), "from", [
                        call(
                          sequence([
                            v(-1.0),
                            v(4),
                            v(0.5),
                            global_value("NaN"),
                            global_value("Infinity"),
                            v("1"),
                            absent,
                            undef(),
                            combine(
                              prop(global_value("Number"), "MAX_SAFE_INTEGER"),
                              v(1),
                            ),
                          ]),
                          "map",
                          [
                            v(fn(index : V) -> V {
                              return invoke(endpoint.val, [v("triangle"), index])
                            }),
                          ],
                        ),
                      ]),
                    ),
                  ]).cast(),
                ),
              ) {
              let input : V = merge([
                obj([]),
                request(undef(), undef(), undef()),
                obj([(string(key), value)]),
              ])
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "throws",
                [
                  v(fn() -> V {
                    return invoke(
                      prop(
                        prop(api_bindings, "dependency_8"),
                        "measureReferenceLayout",
                      ),
                      [input],
                    )
                  }),
                  obj([("code", v("invalid-reference-measurement"))]),
                ],
              )
              |> ignore
            }
          }
          for
            key in entries(
              sequence([
                v("expected_layout_sha256"),
                v("expected_geometry_sha256"),
              ]),
            ) {
            for
              value in entries(
                sequence([
                  undef(),
                  absent,
                  v(1),
                  v("abc"),
                  call(v("G"), "repeat", [v(64)]),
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
                        "measureReferenceLayout",
                      ),
                      [
                        merge([
                          obj([]),
                          request(undef(), undef(), undef()),
                          obj([(string(key), value)]),
                        ]),
                      ],
                    )
                  }),
                  obj([("code", v("invalid-reference-measurement"))]),
                ],
              )
              |> ignore
            }
          }
          for
            mutate in entries(
              sequence([
                v(fn(layout : V) -> V {
                  return put(
                    prop(lookup(prop(layout, "instances"), v(0)), "source"),
                    "units",
                    v("guess"),
                  )
                }),
                v(fn(layout : V) -> V {
                  return put(
                    prop(lookup(prop(layout, "instances"), v(0)), "source"),
                    "input_format",
                    v("gltf"),
                  )
                }),
                v(fn(layout : V) -> V {
                  return put(
                    lookup(prop(layout, "instances"), v(0)),
                    "transform",
                    obj([
                      (
                        "translation_mm",
                        sequence([v(10000000000.0), v(0), v(0)]),
                      ),
                    ]),
                  )
                }),
              ]),
            ) {
            let input : V = request(undef(), undef(), undef())
            invoke(mutate, [prop(input, "layout")]) |> ignore
            let snapshot : V = invoke(global_value("structuredClone"), [input])
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "measureReferenceLayout",
                    ),
                    [input],
                  )
                }),
              ],
            )
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [input, snapshot],
            )
            |> ignore
          }
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_7"), "default"), [
        v(
          "reported zero at large coordinates is represented double precision, never an accuracy claim",
        ),
        v(fn() -> V {
          let layout : V = invoke(global_value("structuredClone"), [seed.val])
          put(
            layout,
            "instances",
            sequence([lookup(prop(layout, "instances"), v(0))]),
          )
          |> ignore
          put(
            prop(lookup(prop(layout, "instances"), v(0)), "source"),
            "text",
            v("v 0 0 0\nv 1 0 0\nv 0 1 0\nv 1e-20 0 0\nf 1 2 3\n"),
          )
          |> ignore
          put(
            lookup(prop(layout, "instances"), v(0)),
            "transform",
            obj([("translation_mm", sequence([v(100000000), v(0), v(0)]))]),
          )
          |> ignore
          let report : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "measureReferenceLayout"),
            [
              request(
                layout,
                invoke(endpoint.val, [v("triangle"), v(0)]),
                invoke(endpoint.val, [v("triangle"), v(3)]),
              ),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(report, "distance_mm"),
            v(0),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            lookup(prop(prop(report, "endpoint_a"), "coordinates_mm"), v(0)),
            v(100000000),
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
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "CLI makes real standalone JSON, supports expected hashes, preserves input, refuses overwrites and bad files/flags",
        ),
        v(fn() -> V {
          promise(() => {
            let dir : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_6"), "default"),
                  "join",
                  [
                    call(
                      prop(prop(api_bindings, "dependency_5"), "default"),
                      "tmpdir",
                      [],
                    ),
                    v("moonmold-measure-cli-"),
                  ],
                ),
              ])
            })
            let cli : V = @host.checked(() => {
              prop(
                make(global_value("URL"), [
                  v("../bin/moonmold-reference-measure.mjs"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                "pathname",
              )
            })
            let input : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_6"), "default"),
                "join",
                [dir, v("layout.json")],
              )
            })
            let output : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_6"), "default"),
                "join",
                [dir, v("measurement.json")],
              )
            })
            let text : V = @host.checked(() => {
              call(global_value("JSON"), "stringify", [seed.val])
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "writeFile"), [
                input, text,
              ])
            })
            |> ignore
            let args : V = sequence([
              v("--input"),
              input,
              v("--a-instance"),
              v("triangle"),
              v("--a-vertex"),
              v("0"),
              v("--b-instance"),
              v("triangle"),
              v("--b-vertex"),
              v("1"),
            ])
            let run : V = v(fn(arg_0 : V) -> V {
              let extra : V = default_value(arg_0, () => sequence([]))
              return invoke(
                prop(prop(api_bindings, "dependency_2"), "spawnSync"),
                [
                  prop(global_value("process"), "execPath"),
                  sequence(
                    spread([
                      sequence([cli]),
                      v(call(global_value("Array"), "from", [args])),
                      v(call(global_value("Array"), "from", [extra])),
                    ]).cast(),
                  ),
                  obj([("encoding", v("utf8"))]),
                ],
              )
            })
            let stdout : V = @host.checked(() => invoke(run, []))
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
                "deepEqual",
                [
                  call(global_value("JSON"), "parse", [prop(stdout, "stdout")]),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "measureReferenceLayout",
                    ),
                    [request(undef(), undef(), undef())],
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
                    invoke(run, [sequence([v("--output"), output])]),
                    "status",
                  ),
                  v(0),
                ],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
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
                    invoke(run, [sequence([v("--output"), output])]),
                    "status",
                  ),
                  v(1),
                ],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
                  output,
                  v("utf8"),
                ])
              }),
              prop(stdout, "stdout"),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
                  input,
                  v("utf8"),
                ])
              }),
              text,
            ])
            |> ignore
            let binding : V = @host.checked(() => {
              request(undef(), undef(), undef())
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    invoke(run, [
                      sequence([
                        v("--expect-layout-sha256"),
                        prop(binding, "expected_layout_sha256"),
                        v("--expect-geometry-sha256"),
                        prop(binding, "expected_geometry_sha256"),
                      ]),
                    ]),
                    "status",
                  ),
                  v(0),
                ],
              )
            })
            |> ignore
            for
              extra in entries(
                sequence([
                  sequence([v("--a-vertex"), v("1")]),
                  sequence([v("--wrong"), v("1")]),
                  sequence([v("--output")]),
                  sequence([
                    v("--expect-layout-sha256"),
                    call(v("0"), "repeat", [v(64)]),
                  ]),
                  sequence([
                    v("--expect-layout-sha256"),
                    call(v("0"), "repeat", [v(64)]),
                    v("--expect-geometry-sha256"),
                    prop(binding, "expected_geometry_sha256"),
                  ]),
                ]),
              ) {
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(invoke(run, [extra]), "status"), v(1)],
                )
              })
              |> ignore
            }
            for
              index in entries(
                sequence([
                  v("-1"),
                  v("1.5"),
                  v("1e0"),
                  v("01"),
                  v("9007199254740992"),
                  v("4"),
                ]),
              ) {
              let bad : V = @host.checked(() => {
                sequence(
                  spread([v(call(global_value("Array"), "from", [args]))]).cast(),
                )
              })
              @host.checked(() => put(bad, string(v(5)), index)) |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      invoke(
                        prop(prop(api_bindings, "dependency_2"), "spawnSync"),
                        [
                          prop(global_value("process"), "execPath"),
                          sequence(
                            spread([
                              sequence([cli]),
                              v(call(global_value("Array"), "from", [bad])),
                            ]).cast(),
                          ),
                        ],
                      ),
                      "status",
                    ),
                    v(1),
                  ],
                )
              })
              |> ignore
            }
            let changed : V = @host.checked(() => {
              invoke(global_value("structuredClone"), [seed.val])
            })
            @host.checked(() => {
              put(
                lookup(prop(changed, "instances"), v(0)),
                "transform",
                obj([("scale", v(2))]),
              )
            })
            |> ignore
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "writeFile"), [
                input,
                call(global_value("JSON"), "stringify", [changed]),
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
                        v("--expect-layout-sha256"),
                        prop(binding, "expected_layout_sha256"),
                        v("--expect-geometry-sha256"),
                        prop(binding, "expected_geometry_sha256"),
                      ]),
                    ]),
                    "status",
                  ),
                  v(1),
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
                    call(global_value("JSON"), "parse", [
                      prop(invoke(run, []), "stdout"),
                    ]),
                    "distance_mm",
                  ),
                  v(10),
                ],
              )
            })
            |> ignore
            for
              bad in entries(
                sequence([
                  call(global_value("Buffer"), "from", [sequence([v(255)])]),
                  v("{oops"),
                  call(global_value("JSON"), "stringify", [
                    merge([obj([]), seed.val, obj([("extra", v(true))])]),
                  ]),
                ]),
              ) {
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_1"), "writeFile"), [
                  input, bad,
                ])
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(invoke(run, []), "status"), v(1)],
                )
              })
              |> ignore
            }
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "truncate"), [
                input,
                v(3000001),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(invoke(run, []), "stderr"),
                  make(global_value("RegExp"), [v("exceeds 3000000"), v("")]),
                ],
              )
            })
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_7"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "real loopback HTTP returns same bound report, rejects stale and oversized requests, and serves controls",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let base : V = wait(() => server_for(t))
            let post : V = v(fn(body : V) -> V {
              return invoke(global_value("fetch"), [
                combine(base, v("/api/reference-layout/measure")),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  ("body", call(global_value("JSON"), "stringify", [body])),
                ]),
              ])
            })
            let response : V = wait(() => {
              invoke(post, [request(undef(), undef(), undef())])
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
                    prop(api_bindings, "dependency_8"),
                    "measureReferenceLayout",
                  ),
                  [request(undef(), undef(), undef())],
                ),
              ],
            )
            |> ignore
            for
              input in entries(
                sequence([
                  merge([
                    obj([]),
                    request(undef(), undef(), undef()),
                    obj([
                      (
                        "endpoint_b",
                        invoke(endpoint.val, [v("triangle"), v(99)]),
                      ),
                    ]),
                  ]),
                  merge([
                    obj([]),
                    request(undef(), undef(), undef()),
                    obj([
                      (
                        "expected_layout_sha256",
                        call(v("0"), "repeat", [v(64)]),
                      ),
                    ]),
                  ]),
                ]),
              ) {
              let bad : V = wait(() => invoke(post, [input]))
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(bad, "status"), v(400)],
                )
              })
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(wait(() => call(bad, "json", [])), "code"),
                  v("invalid-reference-measurement"),
                ],
              )
              |> ignore
            }
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                wait(() => {
                  invoke(global_value("fetch"), [
                    combine(base, v("/api/reference-layout/measure")),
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
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                wait(() => {
                  invoke(global_value("fetch"), [
                    combine(base, v("/api/reference-layout/measure")),
                    obj([("method", v("POST")), ("body", v("{"))]),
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
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  html,
                  make(global_value("RegExp"), [v("id=\"measure-form\""), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [html, make(global_value("RegExp"), [v("zero-based"), v("")])],
              )
            })
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_7"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "served UI executes endpoints, overlay, view controls, JSON download, pending edit invalidation and recomputation",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let base : V = wait(() => server_for(t))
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
            let elements : V = @host.checked(() => make(global_value("Map"), []))
            let blobs : V = @host.checked(() => make(global_value("Map"), []))
            let revoked : V = sequence([])
            let calls : V = sequence([])
            let draw : V = sequence([])
            let mut serial : V = v(0)
            let mut hold : V = absent
            fn el(id : V) -> V {
              if truthy(v(!truthy(call(elements, "has", [id])))) {
                call(elements, "set", [
                  id,
                  obj([
                    ("value", v("0")),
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
                        let child : V = @host.prop(args_list, "0")
                        call(prop(receiver, "children"), "push", [child])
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
                    let a : V = @host.call(args_list, "slice", [@host.v(0)])
                    call(draw, "push", [
                      sequence(
                        spread([
                          sequence([v("text")]),
                          v(call(global_value("Array"), "from", [a])),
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
            @host.checked(() => put(el(v("preview")), "width", v(1000)))
            |> ignore
            @host.checked(() => put(el(v("preview")), "height", v(400)))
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
                    ]),
                  ),
                  ("Blob", global_value("Blob")),
                  ("Uint8Array", global_value("Uint8Array")),
                  ("btoa", global_value("btoa")),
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
                    v(fn(route : V, options : V) -> V {
                      promise(() => {
                        @host.checked(() => {
                          call(calls, "push", [
                            obj([
                              ("route", route),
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
                        return @host.checked(() => {
                          invoke(global_value("fetch"), [
                            combine(base, route),
                            options,
                          ])
                        })
                      })
                    }),
                  ),
                ]),
              ]
              @host.checked(() => {
                invoke(
                  prop(prop(api_bindings, "dependency_3"), "runInNewContext"),
                  arguments,
                )
              })
            })
            |> ignore
            let event : V = obj([("preventDefault", v(fn() -> V { undef() }))])
            let fire : V = v(fn(id : V, type_value : V) -> V {
              return call(prop(el(id), "handlers"), string(type_value), [event])
            })
            fn load(layout : V) -> V {
              promise(() => {
                @host.checked(() => {
                  put(
                    el(v("layout-file")),
                    "files",
                    sequence([
                      obj([
                        ("size", v(3000)),
                        (
                          "text",
                          v(fn() -> V {
                            promise(() => {
                              return @host.checked(() => {
                                call(global_value("JSON"), "stringify", [layout])
                              })
                            })
                          }),
                        ),
                      ]),
                    ]),
                  )
                })
                |> ignore
                wait(() => invoke(fire, [v("load-form"), v("submit")]))
                |> ignore
                undef()
              })
            }
            fn choose(arg_0 : V, arg_1 : V, arg_2 : V, arg_3 : V) -> V {
              let a : V = default_value(arg_0, () => v("triangle"))
              let ai : V = default_value(arg_1, () => v("0"))
              let b : V = default_value(arg_2, () => v("triangle"))
              let bi : V = default_value(arg_3, () => v("1"))
              for
                element_15939 in entries(
                  sequence([
                    sequence([v("a"), a, ai]),
                    sequence([v("b"), b, bi]),
                  ]),
                ) {
                let group_15939 : V = element_15939
                let side : V = opt(group_15939, "0")
                let id : V = opt(group_15939, "1")
                let index : V = opt(group_15939, "2")
                put(el(v("measure-" + string(side) + "-instance")), "value", id)
                |> ignore
                invoke(fire, [
                  v("measure-" + string(side) + "-instance"),
                  v("change"),
                ])
                |> ignore
                put(
                  el(v("measure-" + string(side) + "-vertex")),
                  "value",
                  index,
                )
                |> ignore
                invoke(fire, [
                  v("measure-" + string(side) + "-vertex"),
                  v("input"),
                ])
                |> ignore
              }
              undef()
            }
            let report : V = v(fn() -> V {
              promise(() => {
                return call(global_value("JSON"), "parse", [
                  wait(() => {
                    call(
                      call(blobs, "get", [
                        prop(
                          lookup(
                            prop(el(v("measure-download")), "children"),
                            v(0),
                          ),
                          "href",
                        ),
                      ]),
                      "text",
                      [],
                    )
                  }),
                ])
              })
            })
            wait(() => load(seed.val)) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("measure-controls")), "disabled"), v(false)],
              )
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
            @host.checked(() => choose(undef(), undef(), undef(), undef()))
            |> ignore
            @host.checked(() => {
              hold = v(true)
              hold
            })
            |> ignore
            let pending : V = @host.checked(() => {
              invoke(fire, [v("measure-form"), v("submit")])
            })
            let count : V = prop(calls, "length")
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("measure-controls")), "disabled"), v(true)],
              )
            })
            |> ignore
            wait(() => invoke(fire, [v("measure-form"), v("submit")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(calls, "length"), count],
              )
            })
            |> ignore
            @host.checked(() => invoke(hold, [])) |> ignore
            @host.checked(() => {
              hold = absent
              hold
            })
            |> ignore
            wait(() => pending) |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(wait(() => invoke(report, [])), "distance_mm"),
              v(5),
            ])
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(el(v("measure-status")), "textContent"),
                  make(global_value("RegExp"), [
                    v("Signed B − A: X 3, Y 4, Z 0"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(draw, "some", [
                  v(fn(item : V) -> V {
                    return then_value(v(same(lookup(item, v(0)), v("text"))), () => {
                      v(same(lookup(item, v(1)), v("A")))
                    })
                  }),
                ]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(draw, "some", [
                  v(fn(item : V) -> V {
                    return then_value(v(same(lookup(item, v(0)), v("text"))), () => {
                      v(same(lookup(item, v(1)), v("B")))
                    })
                  }),
                ]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(draw, "some", [
                  v(fn(item : V) -> V {
                    return then_value(v(same(lookup(item, v(0)), v("line"))), () => {
                      v(same(lookup(item, v(3)), v("#ff80d5")))
                    })
                  }),
                ]),
              ])
            })
            |> ignore
            let downloaded : V = prop(
              lookup(prop(el(v("measure-download")), "children"), v(0)),
              "href",
            )
            wait(() => invoke(fire, [v("top"), v("click")])) |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(draw, "some", [
                  v(fn(item : V) -> V {
                    return then_value(v(same(lookup(item, v(0)), v("text"))), () => {
                      v(same(lookup(item, v(1)), v("A")))
                    })
                  }),
                ]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    lookup(prop(el(v("measure-download")), "children"), v(0)),
                    "href",
                  ),
                  downloaded,
                ],
              )
            })
            |> ignore
            let line : V = @host.checked(() => {
              call(draw, "find", [
                v(fn(item : V) -> V {
                  return then_value(v(same(lookup(item, v(0)), v("line"))), () => {
                    v(same(lookup(item, v(3)), v("#ff80d5")))
                  })
                }),
              ])
            })
            @host.checked(() => {
              invoke(vector.val, [
                call(line, "slice", [v(1), v(3)]),
                sequence([v(542.5), v(256.6666666666667)]),
              ])
            })
            |> ignore
            let start : V = @host.checked(() => {
              call(draw, "find", [
                v(fn(item : V) -> V {
                  return then_value(v(same(lookup(item, v(0)), v("move"))), () => {
                    v(same(lookup(item, v(3)), v("#ff80d5")))
                  })
                }),
              ])
            })
            @host.checked(() => {
              invoke(vector.val, [
                call(start, "slice", [v(1), v(3)]),
                sequence([v(457.5), v(143.33333333333334)]),
              ])
            })
            |> ignore
            let saved_layout : V = call(global_value("JSON"), "parse", [
              wait(() => {
                call(
                  call(blobs, "get", [
                    prop(
                      lookup(prop(el(v("downloads")), "children"), v(0)),
                      "href",
                    ),
                  ]),
                  "text",
                  [],
                )
              }),
            ])
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(saved_layout, "contract_id"),
                  v("moonmold.reference-layout.v1"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(saved_layout, "measurement"), undef()],
              )
            })
            |> ignore
            @host.checked(() => put(el(v("scale")), "value", v("2"))) |> ignore
            @host.checked(() => invoke(fire, [v("scale"), v("input")]))
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(prop(el(v("measure-download")), "children"), "length"),
                  v(0),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(revoked, "includes", [downloaded]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("measure-controls")), "disabled"), v(true)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                v(
                  !truthy(
                    call(draw, "some", [
                      v(fn(item : V) -> V {
                        return then_value(
                          v(same(lookup(item, v(0)), v("text"))),
                          () => v(same(lookup(item, v(1)), v("A"))),
                        )
                      }),
                    ]),
                  ),
                ),
              ])
            })
            |> ignore
            let pre : V = prop(calls, "length")
            wait(() => invoke(fire, [v("measure-form"), v("submit")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(calls, "length"), pre],
              )
            })
            |> ignore
            wait(() => invoke(fire, [v("edit-form"), v("submit")])) |> ignore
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
            @host.checked(() => choose(undef(), undef(), undef(), undef()))
            |> ignore
            wait(() => invoke(fire, [v("measure-form"), v("submit")])) |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(wait(() => invoke(report, [])), "distance_mm"),
              v(10),
            ])
            |> ignore
            @host.checked(() => put(el(v("measure-b-vertex")), "value", v("99")))
            |> ignore
            @host.checked(() => {
              invoke(fire, [v("measure-b-vertex"), v("input")])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(prop(el(v("measure-download")), "children"), "length"),
                  v(0),
                ],
              )
            })
            |> ignore
            wait(() => invoke(fire, [v("measure-form"), v("submit")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(el(v("measure-status")), "textContent"),
                  make(global_value("RegExp"), [
                    v("Measurement unavailable"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(prop(el(v("measure-download")), "children"), "length"),
                  v(0),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              choose(v("triangle"), v("1"), v("triangle"), v("0"))
            })
            |> ignore
            wait(() => invoke(fire, [v("measure-form"), v("submit")])) |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(wait(() => invoke(report, [])), "delta_b_minus_a_mm"),
                obj([("x", v(-6.0)), ("y", v(-8.0)), ("z", v(0))]),
              ],
            )
            |> ignore
            @host.checked(() => {
              choose(v("triangle"), v("1"), v("triangle"), v("1"))
            })
            |> ignore
            wait(() => invoke(fire, [v("measure-form"), v("submit")])) |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(wait(() => invoke(report, [])), "distance_mm"),
              v(0),
            ])
            |> ignore
            @host.checked(() => choose(undef(), undef(), undef(), undef()))
            |> ignore
            @host.checked(() => {
              hold = v(true)
              hold
            })
            |> ignore
            let racing : V = @host.checked(() => {
              invoke(fire, [v("measure-form"), v("submit")])
            })
            @host.checked(() => put(el(v("measure-a-vertex")), "value", v("2")))
            |> ignore
            @host.checked(() => {
              invoke(fire, [v("measure-a-vertex"), v("input")])
            })
            |> ignore
            @host.checked(() => invoke(hold, [])) |> ignore
            @host.checked(() => {
              hold = absent
              hold
            })
            |> ignore
            wait(() => racing) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(prop(el(v("measure-download")), "children"), "length"),
                  v(0),
                ],
              )
            })
            |> ignore
            wait(() => load(saved_layout)) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(prop(el(v("measure-download")), "children"), "length"),
                  v(0),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              choose(v("triangle"), v("0"), v("translated"), v("0"))
            })
            |> ignore
            wait(() => invoke(fire, [v("measure-form"), v("submit")])) |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(wait(() => invoke(report, [])), "distance_mm"),
              v(13),
            ])
            |> ignore
            wait(() => invoke(fire, [v("remove"), v("click")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(prop(el(v("measure-download")), "children"), "length"),
                  v(0),
                ],
              )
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
            wait(() => invoke(fire, [v("remove"), v("click")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("measure-controls")), "disabled"), v(true)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(prop(el(v("measure-download")), "children"), "length"),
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
        invoke(prop(prop(api_bindings, "dependency_7"), "default"), arguments)
      })
    })
    |> ignore
    obj([])
  })
}
