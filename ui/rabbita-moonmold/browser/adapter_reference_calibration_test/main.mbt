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
let close : Ref[V] = Ref(undef())

///|
let vector : Ref[V] = Ref(undef())

///|
fn request(arg_0 : V, arg_1 : V, arg_2 : V, arg_3 : V, arg_4 : V) -> V {
  let layout : V = default_value(arg_0, () => seed.val)
  let a : V = default_value(arg_1, () => v(0))
  let b : V = default_value(arg_2, () => v(1))
  let length : V = default_value(arg_3, () => v(120))
  let id : V = default_value(arg_4, () => v("panel"))
  let composed : V = invoke(
    prop(prop(api_bindings, "dependency_8"), "composeReferenceLayout"),
    [layout],
  )
  return obj([
    ("layout", invoke(global_value("structuredClone"), [layout])),
    ("endpoint_a", obj([("instance_id", id), ("vertex_index", a)])),
    ("endpoint_b", obj([("instance_id", id), ("vertex_index", b)])),
    ("target_distance_mm", length),
    ("expected_layout_sha256", prop(composed, "layout_sha256")),
    ("expected_geometry_sha256", prop(composed, "geometry_sha256")),
  ])
}

///|
fn server_for(t : V) -> V {
  promise(() => {
    let dir : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "mkdtemp"), [
        call(prop(prop(api_bindings, "dependency_5"), "default"), "join", [
          call(prop(prop(api_bindings, "dependency_4"), "default"), "tmpdir", []),
          v("moonmold-calibration-http-"),
        ]),
      ])
    })
    let server : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_9"), "createOperatorServer"), [
        obj([("workspaceRoot", dir)]),
      ])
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
        combine(v("../fixtures/"), name),
        prop(prop(api_bindings, "meta"), "url"),
      ])
    })
    seed.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
          invoke(fixture.val, [v("reference-calibration.layout.json")]),
          v("utf8"),
        ])
      }),
    ])
    close.val = v(fn(a : V, b : V, arg_2 : V) -> V {
      let tolerance : V = default_value(arg_2, () => v(1.0e-7))
      return call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        v(
          number(call(global_value("Math"), "abs", [v(number(a) - number(b))])) <
          number(tolerance),
        ),
        v(string(a) + " != " + string(b)),
      ])
    })
    vector.val = v(fn(a : V, b : V) -> V {
      return call(a, "forEach", [
        v(fn(n : V, i : V) -> V { return invoke(close.val, [n, lookup(b, i)]) }),
      ])
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_6"), "default"), [
        v(
          "R405 calibrates the named cm panel from 90 to 120 mm around A and preserves PLY neighbor and original bytes",
        ),
        v(fn() -> V {
          let input : V = request(undef(), undef(), undef(), undef(), undef())
          let snapshot : V = invoke(global_value("structuredClone"), [input])
          let before : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "composeReferenceLayout"),
            [prop(input, "layout")],
          )
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "calibrateReferenceLayout"),
            [input],
          )
          let op : V = prop(result_value, "calibration")
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [input, snapshot],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(op, "before_distance_mm"),
            v(90),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(op, "after_distance_mm"),
            v(120),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(op, "residual_mm"),
            v(0),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(op, "after_transform"), "scale"),
            v(2),
          ])
          |> ignore
          invoke(vector.val, [
            prop(prop(op, "after_transform"), "translation_mm"),
            sequence([v(90), v(35), v(5)]),
          ])
          |> ignore
          call(
            sequence([
              sequence([v(130), v(-25.0), v(5)]),
              sequence([v(130), v(95), v(5)]),
              sequence([v(50), v(95), v(5)]),
              sequence([v(50), v(-25.0), v(5)]),
            ]),
            "forEach",
            [
              v(fn(point : V, i : V) -> V {
                return invoke(vector.val, [
                  lookup(prop(result_value, "vertices"), i),
                  point,
                ])
              }),
            ],
          )
          |> ignore
          invoke(vector.val, [
            prop(op, "anchor_before_mm"),
            sequence([v(130), v(-25.0), v(5)]),
          ])
          |> ignore
          invoke(vector.val, [
            prop(op, "anchor_after_mm"),
            sequence([v(130), v(-25.0), v(5)]),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              lookup(prop(result_value, "parts"), v(1)),
              lookup(prop(before, "parts"), v(1)),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              lookup(prop(prop(result_value, "layout"), "instances"), v(1)),
              lookup(prop(prop(before, "layout"), "instances"), v(1)),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                lookup(prop(prop(result_value, "layout"), "instances"), v(0)),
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
              prop(
                prop(lookup(prop(result_value, "parts"), v(0)), "selection"),
                "part_ids",
              ),
              sequence([v("object-1")]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                lookup(prop(result_value, "parts"), v(0)),
                "triangle_source_faces",
              ),
              prop(lookup(prop(before, "parts"), v(0)), "triangle_source_faces"),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(op, "source_sha256"),
            prop(lookup(prop(before, "parts"), v(0)), "source_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(op, "parent_layout_sha256"),
            prop(before, "layout_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(op, "parent_geometry_sha256"),
            prop(before, "geometry_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(op, "layout_sha256"),
            prop(result_value, "layout_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(op, "geometry_sha256"),
            prop(result_value, "geometry_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(op, "physical_authority"),
            v(false),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            call(prop(op, "limitations"), "join", [v(" ")]),
            make(global_value("RegExp"), [
              v("not a verified physical measurement"),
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
      invoke(prop(prop(api_bindings, "dependency_6"), "default"), [
        v(
          "R405 non-origin anchors, all-axis rotations, shrink/enlarge and ground modes obey world-pivot scaling",
        ),
        v(fn() -> V {
          for ground in entries(sequence([v(true), v(false)])) {
            for
              rotation in entries(
                sequence([
                  sequence([v(0), v(0), v(0)]),
                  sequence([v(90), v(0), v(0)]),
                  sequence([v(0), v(90), v(0)]),
                  sequence([v(0), v(0), v(90)]),
                  sequence([v(23), v(-41.0), v(67)]),
                ]),
              ) {
              for factor in entries(sequence([v(0.25), v(3)])) {
                let layout : V = invoke(global_value("structuredClone"), [
                  seed.val,
                ])
                put(
                  lookup(prop(layout, "instances"), v(0)),
                  "transform",
                  obj([
                    ("scale", v(1.25)),
                    ("rotation_deg", rotation),
                    ("center_and_ground", ground),
                    ("translation_mm", sequence([v(-130.0), v(70), v(11)])),
                  ]),
                )
                |> ignore
                let before : V = invoke(
                  prop(
                    prop(api_bindings, "dependency_8"),
                    "composeReferenceLayout",
                  ),
                  [layout],
                )
                let anchor : V = lookup(prop(before, "vertices"), v(2))
                let distance : V = call(
                  global_value("Math"),
                  "hypot",
                  spread([
                    v(
                      call(global_value("Array"), "from", [
                        call(lookup(prop(before, "vertices"), v(3)), "map", [
                          v(fn(n : V, i : V) -> V {
                            return v(number(n) - number(lookup(anchor, i)))
                          }),
                        ]),
                      ]),
                    ),
                  ]).cast(),
                )
                let result_value : V = invoke(
                  prop(
                    prop(api_bindings, "dependency_7"),
                    "calibrateReferenceLayout",
                  ),
                  [
                    request(
                      layout,
                      v(2),
                      v(3),
                      v(number(distance) * number(factor)),
                      undef(),
                    ),
                  ],
                )
                call(
                  call(prop(before, "vertices"), "slice", [v(0), v(4)]),
                  "forEach",
                  [
                    v(fn(point : V, i : V) -> V {
                      return invoke(vector.val, [
                        lookup(prop(result_value, "vertices"), i),
                        call(point, "map", [
                          v(fn(n : V, axis : V) -> V {
                            return combine(
                              lookup(anchor, axis),
                              v(
                                number(factor) *
                                (number(n) - number(lookup(anchor, axis))),
                              ),
                            )
                          }),
                        ]),
                      ])
                    }),
                  ],
                )
                |> ignore
                invoke(vector.val, [
                  lookup(prop(result_value, "vertices"), v(2)),
                  anchor,
                ])
                |> ignore
                invoke(close.val, [
                  prop(prop(result_value, "calibration"), "after_distance_mm"),
                  v(number(distance) * number(factor)),
                ])
                |> ignore
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "deepEqual",
                  [
                    prop(
                      prop(
                        lookup(
                          prop(prop(result_value, "layout"), "instances"),
                          v(0),
                        ),
                        "transform",
                      ),
                      "rotation_deg",
                    ),
                    rotation,
                  ],
                )
                |> ignore
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      prop(
                        lookup(
                          prop(prop(result_value, "layout"), "instances"),
                          v(0),
                        ),
                        "transform",
                      ),
                      "center_and_ground",
                    ),
                    ground,
                  ],
                )
                |> ignore
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "deepEqual",
                  [
                    lookup(prop(result_value, "parts"), v(1)),
                    lookup(prop(before, "parts"), v(1)),
                  ],
                )
                |> ignore
              }
            }
          }
          undef()
        }),
      ])
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "R405 binary STL, binary PLY and selected GLB retain byte payloads, units and selection during calibration",
        ),
        v(fn() -> V {
          promise(() => {
            let stl : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
                invoke(fixture.val, [v("reference-tetrahedron-binary.stl")]),
              ])
            })
            let glb : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
                invoke(fixture.val, [v("reference-scene.glb")]),
              ])
            })
            let ply : V = call(global_value("JSON"), "parse", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
                  invoke(fixture.val, [v("reference-binary-ply.layout.json")]),
                  v("utf8"),
                ])
              }),
            ])
            let sources : V = @host.checked(() => {
              sequence([
                obj([
                  ("input_format", v("stl")),
                  ("units", v("in")),
                  ("data_base64", call(stl, "toString", [v("base64")])),
                ]),
                prop(lookup(prop(ply, "instances"), v(0)), "source"),
                obj([
                  ("input_format", v("glb")),
                  ("units", v("m")),
                  ("data_base64", call(glb, "toString", [v("base64")])),
                  ("node_ids", sequence([v(1)])),
                ]),
              ])
            })
            for source in entries(sources) {
              let layout : V = @host.checked(() => {
                invoke(global_value("structuredClone"), [seed.val])
              })
              @host.checked(() => {
                put(lookup(prop(layout, "instances"), v(0)), "source", source)
              })
              |> ignore
              let before : V = @host.checked(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_8"),
                    "composeReferenceLayout",
                  ),
                  [layout],
                )
              })
              let a : V = lookup(prop(before, "vertices"), v(0))
              let b : V = lookup(prop(before, "vertices"), v(1))
              let distance : V = @host.checked(() => {
                call(
                  global_value("Math"),
                  "hypot",
                  spread([
                    v(
                      call(global_value("Array"), "from", [
                        call(b, "map", [
                          v(fn(n : V, i : V) -> V {
                            return v(number(n) - number(lookup(a, i)))
                          }),
                        ]),
                      ]),
                    ),
                  ]).cast(),
                )
              })
              let result_value : V = @host.checked(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_7"),
                    "calibrateReferenceLayout",
                  ),
                  [
                    request(
                      layout,
                      v(0),
                      v(1),
                      v(number(distance) * 2.0),
                      undef(),
                    ),
                  ],
                )
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "deepEqual",
                  [
                    prop(
                      lookup(
                        prop(prop(result_value, "layout"), "instances"),
                        v(0),
                      ),
                      "source",
                    ),
                    prop(
                      lookup(prop(prop(before, "layout"), "instances"), v(0)),
                      "source",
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
                      lookup(prop(result_value, "parts"), v(0)),
                      "source_sha256",
                    ),
                    prop(lookup(prop(before, "parts"), v(0)), "source_sha256"),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                invoke(vector.val, [
                  lookup(prop(result_value, "vertices"), v(0)),
                  a,
                ])
              })
              |> ignore
              @host.checked(() => {
                invoke(close.val, [
                  prop(prop(result_value, "calibration"), "after_distance_mm"),
                  v(number(distance) * 2.0),
                ])
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "deepEqual",
                  [
                    lookup(prop(result_value, "parts"), v(1)),
                    lookup(prop(before, "parts"), v(1)),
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
        invoke(prop(prop(api_bindings, "dependency_6"), "default"), arguments)
      })
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_6"), "default"), [
        v(
          "R405 saved calibration reopens exactly and equal-length request is idempotent without cumulative baking",
        ),
        v(fn() -> V {
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "calibrateReferenceLayout"),
            [request(undef(), undef(), undef(), undef(), undef())],
          )
          let reopened : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "composeReferenceLayout"),
            [
              call(global_value("JSON"), "parse", [
                prop(prop(result_value, "exports"), "layout"),
              ]),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(reopened, "layout_sha256"),
            prop(result_value, "layout_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(reopened, "geometry_sha256"),
            prop(result_value, "geometry_sha256"),
          ])
          |> ignore
          let repeated : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "calibrateReferenceLayout"),
            [
              request(
                prop(reopened, "layout"),
                undef(),
                undef(),
                undef(),
                undef(),
              ),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(repeated, "layout_sha256"),
            prop(result_value, "layout_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(repeated, "geometry_sha256"),
            prop(result_value, "geometry_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(repeated, "calibration"), "scale_factor"),
            v(1),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                lookup(prop(prop(repeated, "layout"), "instances"), v(0)),
                "source",
              ),
              prop(
                lookup(prop(prop(result_value, "layout"), "instances"), v(0)),
                "source",
              ),
            ],
          )
          |> ignore
          let smaller : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "calibrateReferenceLayout"),
            [request(prop(reopened, "layout"), v(0), v(1), v(60), undef())],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(prop(smaller, "calibration"), "after_transform"), "scale"),
            v(1),
          ])
          |> ignore
          invoke(vector.val, [
            prop(prop(smaller, "calibration"), "anchor_after_mm"),
            prop(prop(result_value, "calibration"), "anchor_before_mm"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(smaller, "layout"), "calibration"),
            undef(),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_6"), "default"), [
        v(
          "R405 malformed, cross-instance, coincident, stale, unrepresentable and out-of-range calibration stops before changing input",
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
                  request(undef(), undef(), undef(), undef(), undef()),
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
                      prop(api_bindings, "dependency_7"),
                      "calibrateReferenceLayout",
                    ),
                    [input],
                  )
                }),
              ],
            )
            |> ignore
          }
          for
            target_distance_mm in entries(
              sequence([
                absent,
                undef(),
                v("12"),
                v(-1.0),
                v(0),
                global_value("NaN"),
                global_value("Infinity"),
                v(10000000000.0),
                v(1.0e-300),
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
                      "calibrateReferenceLayout",
                    ),
                    [
                      merge([
                        obj([]),
                        request(undef(), undef(), undef(), undef(), undef()),
                        obj([("target_distance_mm", target_distance_mm)]),
                      ]),
                    ],
                  )
                }),
              ],
            )
            |> ignore
          }
          for
            endpoint_b in entries(
              sequence([
                absent,
                obj([("instance_id", v("stand")), ("vertex_index", v(0))]),
                obj([("instance_id", v("panel")), ("vertex_index", v(0))]),
                obj([("instance_id", v("panel")), ("vertex_index", v(99))]),
                obj([("instance_id", v("panel")), ("vertex_index", v(1.2))]),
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
                      "calibrateReferenceLayout",
                    ),
                    [
                      merge([
                        obj([]),
                        request(undef(), undef(), undef(), undef(), undef()),
                        obj([("endpoint_b", endpoint_b)]),
                      ]),
                    ],
                  )
                }),
              ],
            )
            |> ignore
          }
          for
            mutate in entries(
              sequence([
                v(fn(input : V) -> V {
                  return put(
                    input,
                    "expected_layout_sha256",
                    call(v("0"), "repeat", [v(64)]),
                  )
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
                      v("# revision\n"),
                    ),
                  )
                }),
                v(fn(input : V) -> V {
                  return {
                    let prior = lookup(
                      prop(
                        prop(
                          lookup(prop(prop(input, "layout"), "instances"), v(0)),
                          "transform",
                        ),
                        "translation_mm",
                      ),
                      v(0),
                    )
                    put(
                      prop(
                        prop(
                          lookup(prop(prop(input, "layout"), "instances"), v(0)),
                          "transform",
                        ),
                        "translation_mm",
                      ),
                      string(v(0)),
                      combine(
                        lookup(
                          prop(
                            prop(
                              lookup(
                                prop(prop(input, "layout"), "instances"),
                                v(0),
                              ),
                              "transform",
                            ),
                            "translation_mm",
                          ),
                          v(0),
                        ),
                        v(1),
                      ),
                    )
                    |> ignore
                    prior
                  }
                }),
              ]),
            ) {
            let input : V = request(undef(), undef(), undef(), undef(), undef())
            invoke(mutate, [input]) |> ignore
            let saved : V = invoke(global_value("structuredClone"), [input])
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_7"),
                      "calibrateReferenceLayout",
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
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [input, saved],
            )
            |> ignore
          }
          let far : V = invoke(global_value("structuredClone"), [seed.val])
          put(
            prop(lookup(prop(far, "instances"), v(0)), "transform"),
            "translation_mm",
            sequence([v(0), v(999999900), v(0)]),
          )
          |> ignore
          let input : V = request(far, v(0), v(1), v(10000), undef())
          let saved : V = invoke(global_value("structuredClone"), [input])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(
                  prop(api_bindings, "dependency_7"),
                  "calibrateReferenceLayout",
                ),
                [input],
              )
            }),
            make(global_value("RegExp"), [v("coordinate exceeds"), v("i")]),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [input, saved],
          )
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "R405 command writes real layout/report/OBJ/STL, reopens, honors identity and keeps every invalid fixture",
        ),
        v(fn() -> V {
          promise(() => {
            let dir : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_5"), "default"),
                  "join",
                  [
                    call(
                      prop(prop(api_bindings, "dependency_4"), "default"),
                      "tmpdir",
                      [],
                    ),
                    v("moonmold-calibration-cli-"),
                  ],
                ),
              ])
            })
            let cli : V = @host.checked(() => {
              prop(
                make(global_value("URL"), [
                  v("../bin/moonmold-reference-calibrate.mjs"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                "pathname",
              )
            })
            let input : V = @host.checked(() => {
              prop(
                invoke(fixture.val, [v("reference-calibration.layout.json")]),
                "pathname",
              )
            })
            let args : V = sequence([
              v("--input"),
              input,
              v("--instance"),
              v("panel"),
              v("--a-vertex"),
              v("0"),
              v("--b-vertex"),
              v("1"),
              v("--length-mm"),
              v("120"),
            ])
            let run : V = v(fn(arg_0 : V, arg_1 : V) -> V {
              let extra : V = default_value(arg_0, () => sequence([]))
              let argv : V = default_value(arg_1, () => args)
              return invoke(
                prop(prop(api_bindings, "dependency_2"), "spawnSync"),
                [
                  prop(global_value("process"), "execPath"),
                  sequence(
                    spread([
                      sequence([cli]),
                      v(call(global_value("Array"), "from", [argv])),
                      v(call(global_value("Array"), "from", [extra])),
                    ]).cast(),
                  ),
                  obj([("encoding", v("utf8"))]),
                ],
              )
            })
            let result_value : V = @host.checked(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_7"),
                  "calibrateReferenceLayout",
                ),
                [request(undef(), undef(), undef(), undef(), undef())],
              )
            })
            for
              format in entries(
                sequence([v("layout"), v("json"), v("obj"), v("stl")]),
              ) {
              let output : V = @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_5"), "default"),
                  "join",
                  [dir, v("calibrated." + string(format))],
                )
              })
              let child : V = @host.checked(() => {
                invoke(run, [
                  sequence([v("--format"), format, v("--output"), output]),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(child, "status"), v(0), prop(child, "stderr")],
                )
              })
              |> ignore
              let text : V = wait(() => {
                invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
                  output,
                  v("utf8"),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    text,
                    if truthy(v(same(format, v("json")))) {
                      combine(
                        call(global_value("JSON"), "stringify", [
                          result_value,
                          absent,
                          v(2),
                        ]),
                        v("\n"),
                      )
                    } else {
                      lookup(prop(result_value, "exports"), format)
                    },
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
                        sequence([v("--format"), format, v("--output"), output]),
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
                      prop(prop(api_bindings, "dependency_1"), "readFile"),
                      [output, v("utf8")],
                    )
                  }),
                  text,
                ],
              )
              |> ignore
            }
            let reopened : V = {
              let arguments : FixedArray[V] = [
                call(global_value("JSON"), "parse", [
                  wait(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_1"), "readFile"),
                      [
                        call(
                          prop(prop(api_bindings, "dependency_5"), "default"),
                          "join",
                          [dir, v("calibrated.layout")],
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
                    prop(api_bindings, "dependency_8"),
                    "composeReferenceLayout",
                  ),
                  arguments,
                )
              })
            }
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(reopened, "geometry_sha256"),
                  prop(result_value, "geometry_sha256"),
                ],
              )
            })
            |> ignore
            let bound : V = @host.checked(() => {
              request(undef(), undef(), undef(), undef(), undef())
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
                        prop(bound, "expected_layout_sha256"),
                        v("--expect-geometry-sha256"),
                        prop(bound, "expected_geometry_sha256"),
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
                  sequence([v("--format"), v("svg")]),
                  sequence([v("--instance"), v("stand")]),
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
                    prop(bound, "expected_geometry_sha256"),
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
              element_9466 in entries(
                sequence([
                  sequence([
                    v("--a-vertex"),
                    sequence([
                      v("-1"),
                      v("1.5"),
                      v("1e0"),
                      v("01"),
                      v("9007199254740992"),
                    ]),
                  ]),
                  sequence([
                    v("--length-mm"),
                    sequence([
                      v("0"),
                      v("-1"),
                      v("NaN"),
                      v("Infinity"),
                      v("0x10"),
                    ]),
                  ]),
                ]),
              ) {
              let group_9466 : V = element_9466
              let key : V = opt(group_9466, "0")
              let values : V = opt(group_9466, "1")
              for value in entries(values) {
                let bad : V = @host.checked(() => {
                  sequence(
                    spread([v(call(global_value("Array"), "from", [args]))]).cast(),
                  )
                })
                @host.checked(() => {
                  put(
                    bad,
                    string(combine(call(bad, "indexOf", [key]), v(1))),
                    value,
                  )
                })
                |> ignore
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "equal",
                    [prop(invoke(run, [sequence([]), bad]), "status"), v(1)],
                  )
                })
                |> ignore
              }
            }
            for
              element_9726 in entries(
                call(
                  sequence([
                    call(global_value("Buffer"), "from", [sequence([v(255)])]),
                    call(global_value("Buffer"), "from", [v("{oops")]),
                    call(global_value("Buffer"), "from", [
                      call(v(" "), "repeat", [v(3000001)]),
                    ]),
                  ]),
                  "entries",
                  [],
                ),
              ) {
              let group_9726 : V = element_9726
              let i : V = opt(group_9726, "0")
              let bytes : V = opt(group_9726, "1")
              let filename : V = @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_5"), "default"),
                  "join",
                  [dir, v("invalid-" + string(i) + ".json")],
                )
              })
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_1"), "writeFile"), [
                  filename,
                  bytes,
                  obj([("flag", v("wx"))]),
                ])
              })
              |> ignore
              let bad : V = @host.checked(() => {
                sequence(
                  spread([v(call(global_value("Array"), "from", [args]))]).cast(),
                )
              })
              @host.checked(() => put(bad, string(v(1)), filename)) |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(invoke(run, [sequence([]), bad]), "status"), v(1)],
                )
              })
              |> ignore
            }
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_6"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "R405 loopback endpoint returns calibrated editable layout and rejects stale/oversized requests",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let base : V = wait(() => server_for(t))
            let post : V = v(fn(body : V) -> V {
              return invoke(global_value("fetch"), [
                combine(base, v("/api/reference-layout/calibrate")),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  ("body", call(global_value("JSON"), "stringify", [body])),
                ]),
              ])
            })
            let response : V = wait(() => {
              invoke(post, [
                request(undef(), undef(), undef(), undef(), undef()),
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
            let result_value : V = wait(() => call(response, "json", []))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  result_value,
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_7"),
                      "calibrateReferenceLayout",
                    ),
                    [request(undef(), undef(), undef(), undef(), undef())],
                  ),
                ],
              )
            })
            |> ignore
            let reopen : V = wait(() => {
              invoke(global_value("fetch"), [
                combine(base, v("/api/reference-layout/compose")),
                obj([
                  ("method", v("POST")),
                  (
                    "body",
                    call(global_value("JSON"), "stringify", [
                      prop(result_value, "layout"),
                    ]),
                  ),
                ]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(reopen, "status"), v(200)],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(wait(() => call(reopen, "json", [])), "geometry_sha256"),
              prop(result_value, "geometry_sha256"),
            ])
            |> ignore
            for
              body in entries(
                sequence([
                  merge([
                    obj([]),
                    request(undef(), undef(), undef(), undef(), undef()),
                    obj([("target_distance_mm", v(0))]),
                  ]),
                  merge([
                    obj([]),
                    request(undef(), undef(), undef(), undef(), undef()),
                    obj([
                      (
                        "expected_layout_sha256",
                        call(v("0"), "repeat", [v(64)]),
                      ),
                    ]),
                  ]),
                ]),
              ) {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(wait(() => invoke(post, [body])), "status"), v(400)],
              )
              |> ignore
            }
            for
              body in entries(
                sequence([v("{"), call(v(" "), "repeat", [v(3000001)])]),
              ) {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    wait(() => {
                      invoke(global_value("fetch"), [
                        combine(base, v("/api/reference-layout/calibrate")),
                        obj([("method", v("POST")), ("body", body)]),
                      ])
                    }),
                    "status",
                  ),
                  v(400),
                ],
              )
              |> ignore
            }
            call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
              {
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
              },
              make(global_value("RegExp"), [
                v("Scale measured instance, keep A fixed"),
                v(""),
              ]),
            ])
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_6"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "R405 served operator calibrates measurement, gates repeats and edits, retains failures, invalidates old outputs, and reopens",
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
            let mut serial : V = v(0)
            let mut hold : V = absent
            let mut mode : V = v("normal")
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
                        if truthy(
                            @host.checked(() => {
                              then_value(
                                call(route, "endsWith", [v("/calibrate")]),
                                () => v(same(mode, v("fail"))),
                              )
                            }),
                          ) {
                          return obj([
                            ("ok", v(false)),
                            (
                              "json",
                              v(fn() -> V {
                                promise(() => {
                                  return obj([
                                    (
                                      "message",
                                      v("Synthetic calibration refusal"),
                                    ),
                                  ])
                                })
                              }),
                            ),
                          ])
                        }
                        let response : V = wait(() => {
                          invoke(global_value("fetch"), [
                            combine(base, route),
                            options,
                          ])
                        })
                        if truthy(
                            @host.checked(() => {
                              then_value(
                                call(route, "endsWith", [v("/calibrate")]),
                                () => v(same(mode, v("mismatch"))),
                              )
                            }),
                          ) {
                          let body : V = wait(() => call(response, "json", []))
                          @host.checked(() => {
                            put(
                              prop(body, "calibration"),
                              "target_distance_mm",
                              v(999),
                            )
                          })
                          |> ignore
                          return obj([
                            ("ok", v(true)),
                            (
                              "json",
                              v(fn() -> V { promise(() => { return body }) }),
                            ),
                          ])
                        }
                        return response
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
            fn choose(arg_0 : V, arg_1 : V) -> V {
              promise(() => {
                let b_id : V = default_value(arg_0, () => v("panel"))
                let b_index : V = default_value(arg_1, () => v("1"))
                for
                  element_13342 in entries(
                    sequence([
                      sequence([v("a"), v("panel"), v("0")]),
                      sequence([v("b"), b_id, b_index]),
                    ]),
                  ) {
                  let group_13342 : V = element_13342
                  let side : V = opt(group_13342, "0")
                  let id : V = opt(group_13342, "1")
                  let index : V = opt(group_13342, "2")
                  @host.checked(() => {
                    put(
                      el(v("measure-" + string(side) + "-instance")),
                      "value",
                      id,
                    )
                  })
                  |> ignore
                  @host.checked(() => {
                    invoke(fire, [
                      v("measure-" + string(side) + "-instance"),
                      v("change"),
                    ])
                  })
                  |> ignore
                  @host.checked(() => {
                    put(
                      el(v("measure-" + string(side) + "-vertex")),
                      "value",
                      index,
                    )
                  })
                  |> ignore
                  @host.checked(() => {
                    invoke(fire, [
                      v("measure-" + string(side) + "-vertex"),
                      v("input"),
                    ])
                  })
                  |> ignore
                }
                wait(() => invoke(fire, [v("measure-form"), v("submit")]))
                |> ignore
                undef()
              })
            }
            let saved : V = v(fn() -> V {
              promise(() => {
                return call(global_value("JSON"), "parse", [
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
              })
            })
            wait(() => load(seed.val)) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("calibrate-controls")), "disabled"), v(true)],
              )
            })
            |> ignore
            wait(() => choose(v("stand"), v("0"))) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("calibrate-controls")), "disabled"), v(true)],
              )
            })
            |> ignore
            wait(() => choose(v("panel"), v("0"))) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("calibrate-controls")), "disabled"), v(true)],
              )
            })
            |> ignore
            wait(() => choose(undef(), undef())) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("calibrate-controls")), "disabled"), v(false)],
              )
            })
            |> ignore
            @host.checked(() => {
              put(el(v("calibrate-length")), "value", v("120"))
            })
            |> ignore
            let initial : V = prop(
              lookup(prop(el(v("downloads")), "children"), v(0)),
              "href",
            )
            for failure in entries(sequence([v("fail"), v("mismatch")])) {
              @host.checked(() => {
                mode = failure
                mode
              })
              |> ignore
              wait(() => invoke(fire, [v("calibrate-form"), v("submit")]))
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      lookup(prop(el(v("downloads")), "children"), v(0)),
                      "href",
                    ),
                    initial,
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(el(v("calibrate-controls")), "disabled"), v(false)],
                )
              })
              |> ignore
            }
            @host.checked(() => {
              mode = v("normal")
              mode
            })
            |> ignore
            @host.checked(() => {
              hold = v(true)
              hold
            })
            |> ignore
            let stale : V = @host.checked(() => {
              invoke(fire, [v("calibrate-form"), v("submit")])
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
            wait(() => stale) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    lookup(prop(el(v("downloads")), "children"), v(0)),
                    "href",
                  ),
                  initial,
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
                  make(global_value("RegExp"), [v("selection changed"), v("")]),
                ],
              )
            })
            |> ignore
            wait(() => choose(undef(), undef())) |> ignore
            @host.checked(() => put(el(v("scale")), "value", v("2"))) |> ignore
            @host.checked(() => invoke(fire, [v("scale"), v("input")]))
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("calibrate-controls")), "disabled"), v(true)],
              )
            })
            |> ignore
            let count : V = prop(calls, "length")
            wait(() => invoke(fire, [v("calibrate-form"), v("submit")]))
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(calls, "length"), count],
              )
            })
            |> ignore
            wait(() => load(seed.val)) |> ignore
            wait(() => choose(undef(), undef())) |> ignore
            wait(() => invoke(fire, [v("drawing-export"), v("click")]))
            |> ignore
            wait(() => invoke(fire, [v("glb-export"), v("click")])) |> ignore
            let old_measurement : V = prop(
              lookup(prop(el(v("measure-download")), "children"), v(0)),
              "href",
            )
            @host.checked(() => {
              hold = v(true)
              hold
            })
            |> ignore
            let pending : V = @host.checked(() => {
              invoke(fire, [v("calibrate-form"), v("submit")])
            })
            let sent : V = prop(calls, "length")
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("calibrate-controls")), "disabled"), v(true)],
              )
            })
            |> ignore
            wait(() => invoke(fire, [v("calibrate-form"), v("submit")]))
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(calls, "length"), sent],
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
            let calibrated : V = wait(() => invoke(saved, []))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_8"),
                        "composeReferenceLayout",
                      ),
                      [calibrated],
                    ),
                    "geometry_sha256",
                  ),
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_7"),
                        "calibrateReferenceLayout",
                      ),
                      [request(undef(), undef(), undef(), undef(), undef())],
                    ),
                    "geometry_sha256",
                  ),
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
                  make(global_value("RegExp"), [v("90 → 120 mm"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("scale")), "value"), v("2")],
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
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(revoked, "includes", [old_measurement]),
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
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(el(v("glb-download")), "children"), "length"), v(0)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("calibrate-controls")), "disabled"), v(true)],
              )
            })
            |> ignore
            wait(() => load(calibrated)) |> ignore
            wait(() => choose(undef(), undef())) |> ignore
            let measured : V = call(global_value("JSON"), "parse", [
              wait(() => {
                call(
                  call(blobs, "get", [
                    prop(
                      lookup(prop(el(v("measure-download")), "children"), v(0)),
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
                [prop(measured, "distance_mm"), v(120)],
              )
            })
            |> ignore
            wait(() => invoke(fire, [v("calibrate-form"), v("submit")]))
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_8"),
                    "composeReferenceLayout",
                  ),
                  [wait(() => invoke(saved, []))],
                ),
                "geometry_sha256",
              ),
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_8"),
                    "composeReferenceLayout",
                  ),
                  [calibrated],
                ),
                "geometry_sha256",
              ),
            ])
            |> ignore
            wait(() => invoke(fire, [v("remove"), v("click")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("calibrate-controls")), "disabled"), v(true)],
              )
            })
            |> ignore
            wait(() => invoke(fire, [v("remove"), v("click")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("calibrate-controls")), "disabled"), v(true)],
              )
            })
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_6"), "default"), arguments)
      })
    })
    |> ignore
    obj([])
  })
}
