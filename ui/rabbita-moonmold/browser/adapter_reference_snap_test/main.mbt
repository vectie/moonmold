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
fn request(arg_0 : V, arg_1 : V) -> V {
  let layout : V = default_value(arg_0, () => seed.val)
  let offset : V = default_value(arg_1, () => sequence([v(5), v(-10.0), v(2)]))
  let before : V = invoke(
    prop(prop(api_bindings, "dependency_7"), "composeReferenceLayout"),
    [layout],
  )
  return obj([
    ("layout", layout),
    ("endpoint_a", obj([("instance_id", v("panel")), ("vertex_index", v(0))])),
    ("endpoint_b", obj([("instance_id", v("stand")), ("vertex_index", v(3))])),
    ("offset_mm", offset),
    ("expected_layout_sha256", prop(before, "layout_sha256")),
    ("expected_geometry_sha256", prop(before, "geometry_sha256")),
  ])
}

///|
let vector : Ref[V] = Ref(undef())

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
    vector.val = v(fn(a : V, b : V) -> V {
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
                1.0e-7,
              ),
              v(string(a) + " != " + string(b)),
            ],
          )
        }),
      ])
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
        v(
          "R420 places a rotated grounded cm panel on a PLY vertex plus signed world offset",
        ),
        v(fn() -> V {
          let input : V = request(undef(), undef())
          let saved : V = invoke(global_value("structuredClone"), [input])
          let before : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "composeReferenceLayout"),
            [seed.val],
          )
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_6"), "snapReferenceLayout"),
            [input],
          )
          let op : V = prop(result_value, "snap")
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [input, saved],
          )
          |> ignore
          invoke(vector.val, [
            prop(prop(op, "endpoint_a"), "coordinates_mm"),
            sequence([v(130), v(-25.0), v(5)]),
          ])
          |> ignore
          invoke(vector.val, [
            prop(prop(op, "endpoint_b"), "coordinates_mm"),
            sequence([v(10), v(20), v(40)]),
          ])
          |> ignore
          invoke(vector.val, [
            prop(op, "translation_delta_mm"),
            sequence([v(-115.0), v(35), v(37)]),
          ])
          |> ignore
          invoke(vector.val, [
            prop(prop(op, "after_transform"), "translation_mm"),
            sequence([v(-15.0), v(55), v(42)]),
          ])
          |> ignore
          call(
            sequence([
              sequence([v(15), v(10), v(42)]),
              sequence([v(15), v(100), v(42)]),
              sequence([v(-45.0), v(100), v(42)]),
              sequence([v(-45.0), v(10), v(42)]),
            ]),
            "forEach",
            [
              v(fn(p : V, i : V) -> V {
                return invoke(vector.val, [
                  lookup(prop(result_value, "vertices"), i),
                  p,
                ])
              }),
            ],
          )
          |> ignore
          invoke(vector.val, [
            prop(op, "actual_offset_mm"),
            sequence([v(5), v(-10.0), v(2)]),
          ])
          |> ignore
          invoke(vector.val, [
            prop(op, "residual_mm"),
            sequence([v(0), v(0), v(0)]),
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
          for
            field in entries(
              sequence([v("scale"), v("rotation_deg"), v("center_and_ground")]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                lookup(prop(op, "after_transform"), field),
                lookup(prop(op, "before_transform"), field),
              ],
            )
            |> ignore
          }
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(op, "endpoint_a"), "source_sha256"),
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
          undef()
        }),
      ])
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "R420 binary STL, selected GLB and binary PLY preserve exact embedded sources",
        ),
        v(fn() -> V {
          promise(() => {
            let sources : V = sequence([
              obj([
                ("input_format", v("stl")),
                ("units", v("in")),
                (
                  "data_base64",
                  call(
                    wait(() => {
                      invoke(
                        prop(prop(api_bindings, "dependency_1"), "readFile"),
                        [
                          invoke(fixture.val, [
                            v("reference-tetrahedron-binary.stl"),
                          ]),
                        ],
                      )
                    }),
                    "toString",
                    [v("base64")],
                  ),
                ),
              ]),
              obj([
                ("input_format", v("glb")),
                ("units", v("m")),
                ("node_ids", sequence([v(1)])),
                (
                  "data_base64",
                  call(
                    wait(() => {
                      invoke(
                        prop(prop(api_bindings, "dependency_1"), "readFile"),
                        [invoke(fixture.val, [v("reference-scene.glb")])],
                      )
                    }),
                    "toString",
                    [v("base64")],
                  ),
                ),
              ]),
              prop(
                lookup(
                  prop(
                    call(global_value("JSON"), "parse", [
                      wait(() => {
                        invoke(
                          prop(prop(api_bindings, "dependency_1"), "readFile"),
                          [
                            invoke(fixture.val, [
                              v("reference-binary-ply.layout.json"),
                            ]),
                            v("utf8"),
                          ],
                        )
                      }),
                    ]),
                    "instances",
                  ),
                  v(0),
                ),
                "source",
              ),
            ])
            for source in entries(sources) {
              let layout : V = @host.checked(() => {
                invoke(global_value("structuredClone"), [seed.val])
              })
              @host.checked(() => {
                put(lookup(prop(layout, "instances"), v(0)), "source", source)
              })
              |> ignore
              @host.checked(() => {
                put(
                  lookup(prop(layout, "instances"), v(0)),
                  "transform",
                  obj([
                    ("scale", v(0.75)),
                    ("rotation_deg", sequence([v(23), v(-41.0), v(67)])),
                    ("center_and_ground", v(false)),
                    ("translation_mm", sequence([v(-18.0), v(9), v(37)])),
                  ]),
                )
              })
              |> ignore
              let before : V = @host.checked(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_7"),
                    "composeReferenceLayout",
                  ),
                  [layout],
                )
              })
              let result_value : V = @host.checked(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_6"),
                    "snapReferenceLayout",
                  ),
                  [request(layout, sequence([v(0), v(0), v(0)]))],
                )
              })
              @host.checked(() => {
                invoke(vector.val, [
                  lookup(prop(result_value, "vertices"), v(0)),
                  sequence([v(10), v(20), v(40)]),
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
              let delta : V = prop(
                prop(result_value, "snap"),
                "translation_delta_mm",
              )
              @host.checked(() => {
                call(
                  call(prop(before, "vertices"), "slice", [
                    v(0),
                    prop(
                      prop(lookup(prop(before, "parts"), v(0)), "vertex_range"),
                      "count",
                    ),
                  ]),
                  "forEach",
                  [
                    v(fn(p : V, i : V) -> V {
                      return invoke(vector.val, [
                        lookup(prop(result_value, "vertices"), i),
                        call(p, "map", [
                          v(fn(n : V, a : V) -> V {
                            return combine(n, lookup(delta, a))
                          }),
                        ]),
                      ])
                    }),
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
        invoke(prop(prop(api_bindings, "dependency_5"), "default"), arguments)
      })
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
        v(
          "R420 saved layout reopens, repeat snap is idempotent and reverse direction moves only B",
        ),
        v(fn() -> V {
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_6"), "snapReferenceLayout"),
            [request(undef(), undef())],
          )
          let reopened : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "composeReferenceLayout"),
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
          let repeat : V = invoke(
            prop(prop(api_bindings, "dependency_6"), "snapReferenceLayout"),
            [request(prop(reopened, "layout"), undef())],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(repeat, "layout_sha256"),
            prop(result_value, "layout_sha256"),
          ])
          |> ignore
          let input : V = request(
            prop(reopened, "layout"),
            sequence([v(0), v(0), v(0)]),
          )
          ({
            let assigned = sequence([
              prop(input, "endpoint_b"),
              prop(input, "endpoint_a"),
            ])
            put(input, "endpoint_a", prop(assigned, "0")) |> ignore
            put(input, "endpoint_b", prop(assigned, "1")) |> ignore
            assigned
          })
          |> ignore
          let reverse : V = invoke(
            prop(prop(api_bindings, "dependency_6"), "snapReferenceLayout"),
            [input],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              lookup(prop(reverse, "parts"), v(0)),
              lookup(prop(result_value, "parts"), v(0)),
            ],
          )
          |> ignore
          invoke(vector.val, [
            prop(prop(reverse, "snap"), "endpoint_a_after_mm"),
            prop(prop(reverse, "snap"), "endpoint_b_after_mm"),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_5"), "default"), [
        v(
          "R420 rejects malformed, same-instance, stale, invalid-index and out-of-bounds requests without mutation",
        ),
        v(fn() -> V {
          let invalid : V = sequence([
            absent,
            sequence([]),
            obj([]),
            merge([
              obj([]),
              request(undef(), undef()),
              obj([("extra", v(true))]),
            ]),
          ])
          for
            offset_mm in entries(
              sequence([
                undef(),
                sequence([]),
                sequence([v(1), v(2)]),
                sequence([v(1), v(2), v(3), v(4)]),
                sequence([v(0), global_value("NaN"), v(0)]),
                sequence([v(0), global_value("Infinity"), v(0)]),
                sequence([v("1"), v(0), v(0)]),
                sequence([v(10000000000.0), v(0), v(0)]),
              ]),
            ) {
            call(invalid, "push", [
              merge([
                obj([]),
                request(undef(), undef()),
                obj([("offset_mm", offset_mm)]),
              ]),
            ])
            |> ignore
          }
          for
            endpoint_b in entries(
              sequence([
                absent,
                obj([("instance_id", v("panel")), ("vertex_index", v(1))]),
                obj([("instance_id", v("missing")), ("vertex_index", v(0))]),
                obj([("instance_id", v("stand")), ("vertex_index", v(4))]),
                obj([("instance_id", v("stand")), ("vertex_index", v(0.5))]),
              ]),
            ) {
            call(invalid, "push", [
              merge([
                obj([]),
                request(undef(), undef()),
                obj([("endpoint_b", endpoint_b)]),
              ]),
            ])
            |> ignore
          }
          call(invalid, "push", [
            merge([
              obj([]),
              request(undef(), undef()),
              obj([("expected_layout_sha256", call(v("0"), "repeat", [v(64)]))]),
            ]),
            merge([
              obj([]),
              request(undef(), undef()),
              obj([
                ("expected_geometry_sha256", call(v("0"), "repeat", [v(64)])),
              ]),
            ]),
          ])
          |> ignore
          call(invalid, "push", [
            request(seed.val, sequence([v(1000000000.0), v(0), v(0)])),
          ])
          |> ignore
          for input in entries(invalid) {
            let saved : V = invoke(global_value("structuredClone"), [input])
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_6"),
                      "snapReferenceLayout",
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
              [input, saved],
            )
            |> ignore
          }
          let stale : V = request(
            invoke(global_value("structuredClone"), [seed.val]),
            undef(),
          )
          put(
            prop(
              lookup(prop(prop(stale, "layout"), "instances"), v(0)),
              "source",
            ),
            "text",
            combine(
              prop(
                prop(
                  lookup(prop(prop(stale, "layout"), "instances"), v(0)),
                  "source",
                ),
                "text",
              ),
              v("# revision\n"),
            ),
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_6"), "snapReferenceLayout"),
                [stale],
              )
            }),
            make(global_value("RegExp"), [v("Stale endpoint"), v("")]),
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
          "R420 CLI exports, reopens, refuses overwrite and retains every error/fixture",
        ),
        v(fn() -> V {
          promise(() => {
            let dir : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_4"), "default"),
                  "join",
                  [
                    call(
                      prop(prop(api_bindings, "dependency_3"), "default"),
                      "tmpdir",
                      [],
                    ),
                    v("moonmold-snap-cli-"),
                  ],
                ),
              ])
            })
            let cli : V = @host.checked(() => {
              prop(
                make(global_value("URL"), [
                  v("../bin/moonmold-reference-snap.mjs"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                "pathname",
              )
            })
            let argv : V = @host.checked(() => {
              sequence([
                v("--input"),
                prop(
                  invoke(fixture.val, [v("reference-calibration.layout.json")]),
                  "pathname",
                ),
                v("--moving"),
                v("panel"),
                v("--reference"),
                v("stand"),
                v("--a-vertex"),
                v("0"),
                v("--b-vertex"),
                v("3"),
                v("--offset-mm"),
                v("5,-10,2"),
              ])
            })
            let mut count : V = v(0)
            fn run(args : V) -> V {
              promise(() => {
                let result_value : V = @host.checked(() => {
                  invoke(
                    prop(prop(api_bindings, "dependency_2"), "spawnSync"),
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
                let id : V = @host.checked(() => {
                  call(
                    invoke(global_value("String"), [
                      {
                        count = combine(count, v(1))
                        count
                      },
                    ]),
                    "padStart",
                    [v(2), v("0")],
                  )
                })
                wait(() => {
                  invoke(
                    prop(prop(api_bindings, "dependency_1"), "writeFile"),
                    [
                      call(
                        prop(prop(api_bindings, "dependency_4"), "default"),
                        "join",
                        [dir, combine(id, v(".json"))],
                      ),
                      call(global_value("JSON"), "stringify", [
                        obj([
                          (
                            "argv",
                            sequence(
                              spread([
                                sequence([
                                  prop(global_value("process"), "execPath"),
                                ]),
                                sequence([cli]),
                                v(call(global_value("Array"), "from", [args])),
                              ]).cast(),
                            ),
                          ),
                          ("status", prop(result_value, "status")),
                          ("stdout", prop(result_value, "stdout")),
                          ("stderr", prop(result_value, "stderr")),
                        ]),
                        absent,
                        v(2),
                      ]),
                      obj([("flag", v("wx"))]),
                    ],
                  )
                })
                |> ignore
                return result_value
              })
            }
            let expected : V = @host.checked(() => {
              invoke(
                prop(prop(api_bindings, "dependency_6"), "snapReferenceLayout"),
                [request(undef(), undef())],
              )
            })
            for
              format in entries(
                sequence([v("layout"), v("json"), v("obj"), v("stl")]),
              ) {
              let output : V = @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_4"), "default"),
                  "join",
                  [dir, combine(v("result."), format)],
                )
              })
              let result_value : V = wait(() => {
                run(
                  sequence(
                    spread([
                      v(call(global_value("Array"), "from", [argv])),
                      sequence([v("--format")]),
                      sequence([format]),
                      sequence([v("--output")]),
                      sequence([output]),
                    ]).cast(),
                  ),
                )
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
                    bytes,
                    if truthy(v(same(format, v("json")))) {
                      combine(
                        call(global_value("JSON"), "stringify", [
                          expected,
                          absent,
                          v(2),
                        ]),
                        v("\n"),
                      )
                    } else {
                      lookup(prop(expected, "exports"), format)
                    },
                  ],
                )
              })
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    wait(() => {
                      run(
                        sequence(
                          spread([
                            v(call(global_value("Array"), "from", [argv])),
                            sequence([v("--format")]),
                            sequence([format]),
                            sequence([v("--output")]),
                            sequence([output]),
                          ]).cast(),
                        ),
                      )
                    }),
                    "status",
                  ),
                  v(1),
                ],
              )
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
                  bytes,
                ],
              )
              |> ignore
            }
            let reopened : V = wait(() => {
              run(
                sequence(
                  spread([
                    sequence([v("--input")]),
                    sequence([
                      call(
                        prop(prop(api_bindings, "dependency_4"), "default"),
                        "join",
                        [dir, v("result.layout")],
                      ),
                    ]),
                    v(
                      call(global_value("Array"), "from", [
                        call(argv, "slice", [v(2)]),
                      ]),
                    ),
                    sequence([v("--format")]),
                    sequence([v("json")]),
                  ]).cast(),
                ),
              )
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(reopened, "status"), v(0)],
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
                      prop(reopened, "stdout"),
                    ]),
                    "layout_sha256",
                  ),
                  prop(expected, "layout_sha256"),
                ],
              )
            })
            |> ignore
            for
              extra in entries(
                sequence([
                  sequence([
                    v("--expect-layout-sha256"),
                    call(v("0"), "repeat", [v(64)]),
                  ]),
                  sequence([v("--format"), v("wat")]),
                  sequence([
                    v("--expect-layout-sha256"),
                    call(v("0"), "repeat", [v(64)]),
                    v("--expect-geometry-sha256"),
                    call(v("0"), "repeat", [v(64)]),
                  ]),
                ]),
              ) {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    wait(() => {
                      run(
                        sequence(
                          spread([
                            v(call(global_value("Array"), "from", [argv])),
                            v(call(global_value("Array"), "from", [extra])),
                          ]).cast(),
                        ),
                      )
                    }),
                    "status",
                  ),
                  v(1),
                ],
              )
              |> ignore
            }
            for
              bad in entries(
                sequence([
                  v(""),
                  v("1,2"),
                  v("1,,3"),
                  v("1,2,NaN"),
                  v("0x10,0,0"),
                  v("1e309,0,0"),
                ]),
              ) {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    wait(() => {
                      run(
                        sequence(
                          spread([
                            v(
                              call(global_value("Array"), "from", [
                                call(argv, "slice", [v(0), v(-1.0)]),
                              ]),
                            ),
                            sequence([bad]),
                          ]).cast(),
                        ),
                      )
                    }),
                    "status",
                  ),
                  v(1),
                ],
              )
              |> ignore
            }
            let invalid : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_4"), "default"),
                "join",
                [dir, v("invalid.json")],
              )
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "writeFile"), [
                invalid,
                v("{broken"),
                obj([("flag", v("wx"))]),
              ])
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                wait(() => {
                  run(
                    sequence(
                      spread([
                        sequence([v("--input")]),
                        sequence([invalid]),
                        v(
                          call(global_value("Array"), "from", [
                            call(argv, "slice", [v(2)]),
                          ]),
                        ),
                      ]).cast(),
                    ),
                  )
                }),
                "status",
              ),
              v(1),
            ])
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_5"), "default"), arguments)
      })
    })
    |> ignore
    obj([])
  })
}
