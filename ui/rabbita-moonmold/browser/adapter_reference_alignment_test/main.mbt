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
  wait,
  promise,
  scalar,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let seed : Ref[V] = Ref(undef())

///|
let request : Ref[V] = Ref(undef())

///|
let close : Ref[V] = Ref(undef())

///|
let anchor : Ref[V] = Ref(undef())

///|
fn server_for(t : V) -> V {
  promise(() => {
    let dir : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "mkdtemp"), [
        call(prop(prop(api_bindings, "dependency_5"), "default"), "join", [
          call(prop(prop(api_bindings, "dependency_4"), "default"), "tmpdir", []),
          v("moonmold-alignment-http-"),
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
    seed.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
          make(global_value("URL"), [
            v("../fixtures/reference-alignment.layout.json"),
            prop(prop(api_bindings, "meta"), "url"),
          ]),
          v("utf8"),
        ])
      }),
    ])
    request.val = v(fn() -> V {
      return obj([
        ("layout", invoke(global_value("structuredClone"), [seed.val])),
        ("instance_id", v("panel")),
        ("reference_id", v("stand")),
        ("axis", v("z")),
        ("moving_anchor", v("min")),
        ("reference_anchor", v("max")),
        ("offset_mm", v(5)),
      ])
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
    anchor.val = v(fn(bounds : V, name : V, axis : V) -> V {
      return if truthy(v(same(name, v("center")))) {
        v(
          number(
            combine(
              lookup(prop(bounds, "min"), axis),
              lookup(prop(bounds, "max"), axis),
            ),
          ) /
          2.0,
        )
      } else {
        lookup(lookup(bounds, name), axis)
      }
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_6"), "default"), [
        v(
          "aligns a rotated scaled named OBJ panel above PLY bounds while preserving exact sources and lineage",
        ),
        v(fn() -> V {
          let input : V = invoke(request.val, [])
          let snapshot : V = invoke(global_value("structuredClone"), [input])
          let before : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "composeReferenceLayout"),
            [prop(input, "layout")],
          )
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "alignReferenceLayout"),
            [input],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [input, snapshot],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                prop(lookup(prop(result_value, "parts"), v(0)), "bounds"),
                "size",
              ),
              prop(prop(lookup(prop(before, "parts"), v(0)), "bounds"), "size"),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                lookup(prop(prop(result_value, "layout"), "instances"), v(0)),
                "transform",
              ),
              merge([
                obj([]),
                prop(
                  lookup(prop(prop(before, "layout"), "instances"), v(0)),
                  "transform",
                ),
                obj([("translation_mm", sequence([v(100), v(20), v(45)]))]),
              ]),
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
          for
            element_1621 in entries(
              call(prop(result_value, "parts"), "entries", []),
            ) {
            let group_1621 : V = element_1621
            let index : V = opt(group_1621, "0")
            let part : V = opt(group_1621, "1")
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  lookup(prop(prop(result_value, "layout"), "instances"), index),
                  "source",
                ),
                prop(
                  lookup(prop(prop(before, "layout"), "instances"), index),
                  "source",
                ),
              ],
            )
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(part, "source_sha256"),
              prop(lookup(prop(before, "parts"), index), "source_sha256"),
            ])
            |> ignore
          }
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
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(lookup(prop(result_value, "parts"), v(0)), "source_faces"),
              prop(lookup(prop(before, "parts"), v(0)), "source_faces"),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "alignment"), "parent_layout_sha256"),
            prop(before, "layout_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "alignment"), "translation_delta_mm"),
            v(40),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "alignment"), "actual_offset_mm"),
            v(5),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "alignment"), "residual_mm"),
            v(0),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "physical_authority"),
            v(false),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(prop(result_value, "alignment"), "semantics"),
            make(global_value("RegExp"), [v("No persistent constraint"), v("")]),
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
          "all three world axes and min/center/max anchor pairs obey signed offsets on transformed bounds",
        ),
        v(fn() -> V {
          for
            element_2579 in entries(
              call(sequence([v("x"), v("y"), v("z")]), "entries", []),
            ) {
            let group_2579 : V = element_2579
            let axis_index : V = opt(group_2579, "0")
            let axis : V = opt(group_2579, "1")
            for
              moving_anchor in entries(
                sequence([v("min"), v("center"), v("max")]),
              ) {
              for
                reference_anchor in entries(
                  sequence([v("min"), v("center"), v("max")]),
                ) {
                let input : V = merge([
                  obj([]),
                  invoke(request.val, []),
                  obj([
                    ("axis", axis),
                    ("moving_anchor", moving_anchor),
                    ("reference_anchor", reference_anchor),
                    (
                      "offset_mm",
                      if truthy(v(number(axis_index).mod(2.0))) {
                        v(-7.25)
                      } else {
                        v(9.5)
                      },
                    ),
                  ]),
                ])
                put(
                  prop(
                    lookup(prop(prop(input, "layout"), "instances"), v(0)),
                    "transform",
                  ),
                  "rotation_deg",
                  sequence([v(25), v(-30.0), v(63)]),
                )
                |> ignore
                put(
                  lookup(prop(prop(input, "layout"), "instances"), v(1)),
                  "transform",
                  obj([
                    ("scale", v(0.8)),
                    ("rotation_deg", sequence([v(-17.0), v(41), v(10)])),
                    ("translation_mm", sequence([v(-20.0), v(35), v(12)])),
                  ]),
                )
                |> ignore
                let before : V = invoke(
                  prop(
                    prop(api_bindings, "dependency_8"),
                    "composeReferenceLayout",
                  ),
                  [prop(input, "layout")],
                )
                let result_value : V = invoke(
                  prop(
                    prop(api_bindings, "dependency_7"),
                    "alignReferenceLayout",
                  ),
                  [input],
                )
                invoke(close.val, [
                  invoke(anchor.val, [
                    prop(lookup(prop(result_value, "parts"), v(0)), "bounds"),
                    moving_anchor,
                    axis_index,
                  ]),
                  combine(
                    invoke(anchor.val, [
                      prop(lookup(prop(before, "parts"), v(1)), "bounds"),
                      reference_anchor,
                      axis_index,
                    ]),
                    prop(input, "offset_mm"),
                  ),
                ])
                |> ignore
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "deepEqual",
                  [
                    lookup(
                      prop(prop(result_value, "layout"), "instances"),
                      v(1),
                    ),
                    lookup(prop(prop(before, "layout"), "instances"), v(1)),
                  ],
                )
                |> ignore
                for i = v(0); truthy(v(number(i) < 3.0)); i = v(number(i) + 1.0) {
                  if truthy(v(!same(i, axis_index))) {
                    call(
                      prop(prop(api_bindings, "dependency_0"), "default"),
                      "equal",
                      [
                        lookup(
                          prop(
                            prop(
                              lookup(prop(result_value, "parts"), v(0)),
                              "transform",
                            ),
                            "translation_mm",
                          ),
                          i,
                        ),
                        lookup(
                          prop(
                            prop(
                              lookup(prop(before, "parts"), v(0)),
                              "transform",
                            ),
                            "translation_mm",
                          ),
                          i,
                        ),
                      ],
                    )
                    |> ignore
                  }
                }
                for v_value = v(0)
                    truthy(
                     v(
                       number(v_value) <
                       scalar(
                         prop(
                           lookup(prop(before, "parts"), v(0)),
                           "vertex_range",
                         ),
                         "count",
                       ),
                     ),
                   )
                    v_value = v(number(v_value) + 1.0) {
                  for i = v(0)
                      truthy(v(number(i) < 3.0))
                      i = v(number(i) + 1.0) {
                    invoke(close.val, [
                      lookup(lookup(prop(result_value, "vertices"), v_value), i),
                      combine(
                        lookup(lookup(prop(before, "vertices"), v_value), i),
                        if truthy(v(same(i, axis_index))) {
                          prop(
                            prop(result_value, "alignment"),
                            "translation_delta_mm",
                          )
                        } else {
                          v(0)
                        },
                      ),
                    ])
                    |> ignore
                  }
                }
              }
            }
          }
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_6"), "default"), [
        v(
          "saved aligned layout reopens, derived OBJ/STL reimport, and later reference edits do not move the aligned part",
        ),
        v(fn() -> V {
          let aligned : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "alignReferenceLayout"),
            [invoke(request.val, [])],
          )
          let saved : V = call(global_value("JSON"), "parse", [
            prop(prop(aligned, "exports"), "layout"),
          ])
          let reopened : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "composeReferenceLayout"),
            [saved],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(reopened, "layout_sha256"),
            prop(aligned, "layout_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(reopened, "geometry_sha256"),
            prop(aligned, "geometry_sha256"),
          ])
          |> ignore
          for input_format in entries(sequence([v("obj"), v("stl")])) {
            let imported : V = invoke(
              prop(prop(api_bindings, "dependency_9"), "importReferenceMesh"),
              [
                obj([
                  ("input_format", input_format),
                  ("text", lookup(prop(aligned, "exports"), input_format)),
                  ("units", v("mm")),
                ]),
              ],
            )
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(imported, "triangle_count"),
              prop(aligned, "triangle_count"),
            ])
            |> ignore
            call(prop(prop(imported, "bounds"), "min"), "forEach", [
              v(fn(n : V, i : V) -> V {
                return invoke(close.val, [
                  n,
                  lookup(prop(prop(aligned, "bounds"), "min"), i),
                ])
              }),
            ])
            |> ignore
            call(prop(prop(imported, "bounds"), "max"), "forEach", [
              v(fn(n : V, i : V) -> V {
                return invoke(close.val, [
                  n,
                  lookup(prop(prop(aligned, "bounds"), "max"), i),
                ])
              }),
            ])
            |> ignore
          }
          put(
            prop(
              prop(lookup(prop(saved, "instances"), v(1)), "transform"),
              "translation_mm",
            ),
            string(v(2)),
            combine(
              lookup(
                prop(
                  prop(lookup(prop(saved, "instances"), v(1)), "transform"),
                  "translation_mm",
                ),
                v(2),
              ),
              v(50),
            ),
          )
          |> ignore
          let edited : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "composeReferenceLayout"),
            [saved],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              lookup(prop(edited, "parts"), v(0)),
              lookup(prop(aligned, "parts"), v(0)),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            lookup(
              prop(prop(lookup(prop(edited, "parts"), v(1)), "bounds"), "max"),
              v(2),
            ),
            combine(
              lookup(
                prop(
                  prop(lookup(prop(aligned, "parts"), v(1)), "bounds"),
                  "max",
                ),
                v(2),
              ),
              v(50),
            ),
          ])
          |> ignore
          let repeat : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "alignReferenceLayout"),
            [
              merge([
                obj([]),
                invoke(request.val, []),
                obj([("layout", prop(aligned, "layout"))]),
              ]),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(repeat, "alignment"), "translation_delta_mm"),
            v(0),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(repeat, "layout_sha256"),
            prop(aligned, "layout_sha256"),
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
          "binary STL in inches remains byte-identical and a third untouched placement stays unchanged",
        ),
        v(fn() -> V {
          promise(() => {
            let input : V = @host.checked(() => invoke(request.val, []))
            let bytes : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
                make(global_value("URL"), [
                  v("../fixtures/reference-tetrahedron-binary.stl"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
              ])
            })
            @host.checked(() => {
              put(
                lookup(prop(prop(input, "layout"), "instances"), v(0)),
                "source",
                obj([
                  ("input_format", v("stl")),
                  ("units", v("in")),
                  ("data_base64", call(bytes, "toString", [v("base64")])),
                ]),
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(input, "layout"), "instances"), "push", [
                merge([
                  obj([]),
                  invoke(global_value("structuredClone"), [
                    lookup(prop(prop(input, "layout"), "instances"), v(1)),
                  ]),
                  obj([("id", v("untouched"))]),
                ]),
              ])
            })
            |> ignore
            let before : V = @host.checked(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_8"),
                  "composeReferenceLayout",
                ),
                [prop(input, "layout")],
              )
            })
            let result_value : V = @host.checked(() => {
              invoke(
                prop(prop(api_bindings, "dependency_7"), "alignReferenceLayout"),
                [input],
              )
            })
            @host.checked(() => {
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
                      "source",
                    ),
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
                    lookup(prop(result_value, "parts"), v(0)),
                    "source_units",
                  ),
                  v("in"),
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
                    "source_encoding",
                  ),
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
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(prop(result_value, "parts"), "slice", [v(1)]),
                  call(prop(before, "parts"), "slice", [v(1)]),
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
                ],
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
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_6"), "default"), [
        v(
          "bounds include orphan vertices and floating-point residual is exposed rather than a contact claim",
        ),
        v(fn() -> V {
          let input : V = invoke(request.val, [])
          put(
            lookup(prop(prop(input, "layout"), "instances"), v(1)),
            "source",
            obj([
              ("input_format", v("obj")),
              ("units", v("mm")),
              ("text", v("v 0 0 0\nv 1 0 0\nv 0 1 0\nv 0 0 100\nf 1 2 3\n")),
            ]),
          )
          |> ignore
          let result_value : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "alignReferenceLayout"),
            [input],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            lookup(
              prop(
                prop(lookup(prop(result_value, "parts"), v(0)), "bounds"),
                "min",
              ),
              v(2),
            ),
            v(105),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "alignment"), "reference_anchor_mm"),
            v(100),
          ])
          |> ignore
          put(input, "axis", v("x")) |> ignore
          put(input, "offset_mm", v(1.0e-20)) |> ignore
          put(
            prop(
              lookup(prop(prop(input, "layout"), "instances"), v(1)),
              "transform",
            ),
            "translation_mm",
            sequence([v(100000000), v(0), v(0)]),
          )
          |> ignore
          let tiny : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "alignReferenceLayout"),
            [input],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(tiny, "alignment"), "offset_mm"),
            v(1.0e-20),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(tiny, "alignment"), "actual_offset_mm"),
            v(0),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(tiny, "alignment"), "residual_mm"),
            v(-1.0e-20),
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
          "invalid anchors, identities, offsets and out-of-range results reject without mutating the request",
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
                  invoke(request.val, []),
                  obj([("extra", v(true))]),
                ]),
                merge([
                  obj([]),
                  invoke(request.val, []),
                  obj([("axis", v("X"))]),
                ]),
                merge([
                  obj([]),
                  invoke(request.val, []),
                  obj([("instance_id", v("missing"))]),
                ]),
                merge([
                  obj([]),
                  invoke(request.val, []),
                  obj([("reference_id", v("panel"))]),
                ]),
                merge([
                  obj([]),
                  invoke(request.val, []),
                  obj([("reference_id", absent)]),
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
                      "alignReferenceLayout",
                    ),
                    [input],
                  )
                }),
              ],
            )
            |> ignore
          }
          for
            key in entries(
              sequence([v("moving_anchor"), v("reference_anchor")]),
            ) {
            for
              value in entries(
                sequence([absent, v("middle"), sequence([]), v(1)]),
              ) {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "throws",
                [
                  v(fn() -> V {
                    return invoke(
                      prop(
                        prop(api_bindings, "dependency_7"),
                        "alignReferenceLayout",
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
                  obj([("code", v("invalid-reference-alignment"))]),
                ],
              )
              |> ignore
            }
          }
          for
            offset_mm in entries(
              sequence([
                undef(),
                absent,
                v("5"),
                global_value("NaN"),
                global_value("Infinity"),
                v(-10000000000.0),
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
                      "alignReferenceLayout",
                    ),
                    [
                      merge([
                        obj([]),
                        invoke(request.val, []),
                        obj([("offset_mm", offset_mm)]),
                      ]),
                    ],
                  )
                }),
                obj([("code", v("invalid-reference-alignment"))]),
              ],
            )
            |> ignore
          }
          let input : V = merge([
            obj([]),
            invoke(request.val, []),
            obj([("offset_mm", v(1000000000.0))]),
          ])
          let original : V = invoke(global_value("structuredClone"), [input])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_7"), "alignReferenceLayout"),
                [input],
              )
            }),
            make(global_value("RegExp"), [v("coordinate exceeds"), v("")]),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [input, original],
          )
          |> ignore
          let malformed : V = invoke(request.val, [])
          put(
            prop(
              lookup(prop(prop(malformed, "layout"), "instances"), v(0)),
              "source",
            ),
            "units",
            v("guess"),
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_7"), "alignReferenceLayout"),
                [malformed],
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
          "CLI writes real editable source and reports/OBJ/STL, reopens, and refuses overwrites and malformed input",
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
                    v("moonmold-alignment-cli-"),
                  ],
                ),
              ])
            })
            let cli : V = @host.checked(() => {
              prop(
                make(global_value("URL"), [
                  v("../bin/moonmold-reference-align.mjs"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                "pathname",
              )
            })
            let input : V = @host.checked(() => {
              prop(
                make(global_value("URL"), [
                  v("../fixtures/reference-alignment.layout.json"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                "pathname",
              )
            })
            let args : V = sequence([
              v("--input"),
              input,
              v("--instance"),
              v("panel"),
              v("--reference"),
              v("stand"),
              v("--axis"),
              v("z"),
              v("--moving-anchor"),
              v("min"),
              v("--reference-anchor"),
              v("max"),
              v("--offset-mm"),
              v("5"),
            ])
            let run : V = v(fn(extra : V) -> V {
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
            let baseline : V = @host.checked(() => {
              invoke(
                prop(prop(api_bindings, "dependency_7"), "alignReferenceLayout"),
                [invoke(request.val, [])],
              )
            })
            let stdout : V = @host.checked(() => invoke(run, [sequence([])]))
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
                "equal",
                [
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_8"),
                        "composeReferenceLayout",
                      ),
                      [
                        call(global_value("JSON"), "parse", [
                          prop(stdout, "stdout"),
                        ]),
                      ],
                    ),
                    "layout_sha256",
                  ),
                  prop(baseline, "layout_sha256"),
                ],
              )
            })
            |> ignore
            for
              format in entries(
                sequence([v("layout"), v("json"), v("obj"), v("stl")]),
              ) {
              let output : V = @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_5"), "default"),
                  "join",
                  [dir, v("aligned." + string(format))],
                )
              })
              let written : V = @host.checked(() => {
                invoke(run, [
                  sequence([v("--format"), format, v("--output"), output]),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(written, "status"), v(0), prop(written, "stderr")],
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
                          baseline,
                          absent,
                          v(2),
                        ]),
                        v("\n"),
                      )
                    } else {
                      lookup(prop(baseline, "exports"), format)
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
            for
              extra in entries(
                sequence([
                  sequence([v("--format"), v("svg")]),
                  sequence([v("--axis"), v("x")]),
                  sequence([v("--wrong"), v("x")]),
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
            let negative : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "spawnSync"), [
                prop(global_value("process"), "execPath"),
                sequence(
                  spread([
                    sequence([cli]),
                    v(
                      call(global_value("Array"), "from", [
                        call(args, "slice", [v(0), v(-1.0)]),
                      ]),
                    ),
                    sequence([v("-2.5e1")]),
                  ]).cast(),
                ),
                obj([("encoding", v("utf8"))]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(negative, "status"), v(0), prop(negative, "stderr")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  lookup(
                    prop(
                      prop(
                        lookup(
                          prop(
                            call(global_value("JSON"), "parse", [
                              prop(negative, "stdout"),
                            ]),
                            "instances",
                          ),
                          v(0),
                        ),
                        "transform",
                      ),
                      "translation_mm",
                    ),
                    v(2),
                  ),
                  v(15),
                ],
              )
            })
            |> ignore
            let bad : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_5"), "default"),
                "join",
                [dir, v("bad.json")],
              )
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "writeFile"), [
                bad,
                call(global_value("Buffer"), "from", [sequence([v(255)])]),
              ])
            })
            |> ignore
            let bad_args : V = @host.checked(() => {
              sequence(
                spread([
                  sequence([cli]),
                  v(call(global_value("Array"), "from", [args])),
                ]).cast(),
              )
            })
            @host.checked(() => put(bad_args, string(v(2)), bad)) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    invoke(
                      prop(prop(api_bindings, "dependency_2"), "spawnSync"),
                      [prop(global_value("process"), "execPath"), bad_args],
                    ),
                    "status",
                  ),
                  v(1),
                ],
              )
            })
            |> ignore
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "writeFile"), [
                bad,
                call(v(" "), "repeat", [v(3000001)]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(
                    invoke(
                      prop(prop(api_bindings, "dependency_2"), "spawnSync"),
                      [
                        prop(global_value("process"), "execPath"),
                        bad_args,
                        obj([("encoding", v("utf8"))]),
                      ],
                    ),
                    "stderr",
                  ),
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
        invoke(prop(prop(api_bindings, "dependency_6"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "real HTTP aligns and reopens output; invalid requests fail with useful 400 response",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let base : V = wait(() => server_for(t))
            let post : V = v(fn(route : V, body : V) -> V {
              return invoke(global_value("fetch"), [
                combine(base, route),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  ("body", call(global_value("JSON"), "stringify", [body])),
                ]),
              ])
            })
            let response : V = wait(() => {
              invoke(post, [
                v("/api/reference-layout/align"),
                invoke(request.val, []),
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
                      "alignReferenceLayout",
                    ),
                    [invoke(request.val, [])],
                  ),
                ],
              )
            })
            |> ignore
            let reopened : V = wait(() => {
              invoke(post, [
                v("/api/reference-layout/compose"),
                call(global_value("JSON"), "parse", [
                  prop(prop(result_value, "exports"), "layout"),
                ]),
              ])
            })
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(wait(() => call(reopened, "json", [])), "geometry_sha256"),
              prop(result_value, "geometry_sha256"),
            ])
            |> ignore
            let bad : V = wait(() => {
              invoke(post, [
                v("/api/reference-layout/align"),
                merge([
                  obj([]),
                  invoke(request.val, []),
                  obj([("reference_id", v("panel"))]),
                ]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(bad, "status"), v(400)],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(wait(() => call(bad, "json", [])), "code"),
              v("invalid-reference-alignment"),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                wait(() => {
                  invoke(global_value("fetch"), [
                    combine(base, v("/api/reference-layout/align")),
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
          "served UI aligns last applied placement, saves/reopens, updates reference choices, and retains outputs on errors",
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
            let calls : V = sequence([])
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
                      ("revokeObjectURL", v(fn() -> V { undef() })),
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
            @host.checked(() => {
              put(
                el(v("layout-file")),
                "files",
                sequence([
                  obj([
                    ("size", v(2000)),
                    (
                      "text",
                      v(fn() -> V {
                        promise(() => {
                          return @host.checked(() => {
                            call(global_value("JSON"), "stringify", [seed.val])
                          })
                        })
                      }),
                    ),
                  ]),
                ]),
              )
            })
            |> ignore
            wait(() => {
              call(prop(el(v("load-form")), "handlers"), "submit", [event])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("align-controls")), "disabled"), v(false)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("align-reference")), "value"), v("stand")],
              )
            })
            |> ignore
            @host.checked(() => put(el(v("align-axis")), "value", v("z")))
            |> ignore
            @host.checked(() => put(el(v("moving-anchor")), "value", v("min")))
            |> ignore
            @host.checked(() => {
              put(el(v("reference-anchor")), "value", v("max"))
            })
            |> ignore
            @host.checked(() => put(el(v("align-offset")), "value", v("5")))
            |> ignore
            @host.checked(() => put(el(v("tz")), "value", v("999"))) |> ignore
            @host.checked(() => {
              hold = v(true)
              hold
            })
            |> ignore
            let pending : V = @host.checked(() => {
              call(prop(el(v("align-form")), "handlers"), "submit", [event])
            })
            let count : V = prop(calls, "length")
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("align-controls")), "disabled"), v(true)],
              )
            })
            |> ignore
            wait(() => {
              call(prop(el(v("align-form")), "handlers"), "submit", [event])
            })
            |> ignore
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
            let aligned : V = wait(() => invoke(saved, []))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  aligned,
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_7"),
                        "alignReferenceLayout",
                      ),
                      [invoke(request.val, [])],
                    ),
                    "layout",
                  ),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("selected")), "value"), v("panel")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("tz")), "value"), v("45")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(el(v("status")), "textContent"),
                  make(global_value("RegExp"), [v("actual: 5 mm"), v("")]),
                ],
              )
            })
            |> ignore
            let report : V = call(global_value("JSON"), "parse", [
              wait(() => {
                call(
                  call(blobs, "get", [
                    prop(
                      lookup(prop(el(v("downloads")), "children"), v(3)),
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
                [prop(prop(report, "alignment"), "offset_mm"), v(5)],
              )
            })
            |> ignore
            let old : V = prop(
              lookup(prop(el(v("downloads")), "children"), v(0)),
              "href",
            )
            @host.checked(() => {
              put(el(v("align-offset")), "value", v("1000000000"))
            })
            |> ignore
            wait(() => {
              call(prop(el(v("align-form")), "handlers"), "submit", [event])
            })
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
                  old,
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
                  make(global_value("RegExp"), [v("unchanged"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => put(el(v("align-offset")), "value", v("")))
            |> ignore
            wait(() => {
              call(prop(el(v("align-form")), "handlers"), "submit", [event])
            })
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
                  old,
                ],
              )
            })
            |> ignore
            @host.checked(() => put(el(v("selected")), "value", v("stand")))
            |> ignore
            @host.checked(() => {
              call(prop(el(v("selected")), "handlers"), "change", [])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("align-reference")), "value"), v("panel")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(prop(el(v("align-reference")), "children"), "map", [
                    v(fn(option : V) -> V { return prop(option, "value") }),
                  ]),
                  sequence([v("panel")]),
                ],
              )
            })
            |> ignore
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
                            call(global_value("JSON"), "stringify", [aligned])
                          })
                        })
                      }),
                    ),
                  ]),
                ]),
              )
            })
            |> ignore
            wait(() => {
              call(prop(el(v("load-form")), "handlers"), "submit", [event])
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => invoke(saved, [])), aligned],
            )
            |> ignore
            @host.checked(() => put(el(v("tx")), "value", v("120"))) |> ignore
            wait(() => {
              call(prop(el(v("edit-form")), "handlers"), "submit", [event])
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              lookup(
                prop(
                  prop(
                    lookup(
                      prop(wait(() => invoke(saved, [])), "instances"),
                      v(0),
                    ),
                    "transform",
                  ),
                  "translation_mm",
                ),
                v(0),
              ),
              v(120),
            ])
            |> ignore
            wait(() => call(prop(el(v("remove")), "handlers"), "click", []))
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("align-controls")), "disabled"), v(true)],
              )
            })
            |> ignore
            wait(() => call(prop(el(v("remove")), "handlers"), "click", []))
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(prop(el(v("align-reference")), "children"), "length"),
                  v(0),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(el(v("downloads")), "children"), "length"), v(0)],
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
