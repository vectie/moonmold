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
  then_value,
  default_value,
  optional_method,
  optional_lookup,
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
let cube : Ref[V] = Ref(undef())

///|
let example : Ref[V] = Ref(undef())

///|
let test_root : Ref[V] = Ref(undef())

///|
let workdir : Ref[V] = Ref(undef())

///|
let layout : Ref[V] = Ref(undef())

///|
let slice : Ref[V] = Ref(undef())

///|
fn decode(text : V) -> V {
  let lines : V = call(call(text, "trimEnd", []), "split", [v("\r\n")])
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    v(scalar(lines, "length").mod(2.0)),
    v(0),
  ])
  |> ignore
  let pairs : V = sequence([])
  for i = v(0)
      truthy(v(number(i) < scalar(lines, "length")))
      i = combine(i, v(2)) {
    call(pairs, "push", [
      sequence([
        invoke(global_value("Number"), [lookup(lines, i)]),
        lookup(lines, combine(i, v(1))),
      ]),
    ])
    |> ignore
  }
  call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
    call(pairs, "every", [
      v(fn(arg_0 : V) -> V {
        let group_1519 : V = arg_0
        let code : V = opt(group_1519, "0")
        let value : V = opt(group_1519, "1")
        return then_value(call(global_value("Number"), "isInteger", [code]), () => {
          v(scalar(value, "length") <= 255.0)
        })
      }),
    ]),
  ])
  |> ignore
  let records : V = sequence([])
  let mut current_value : V = undef()
  for element_1634 in entries(pairs) {
    let group_1634 : V = element_1634
    let code : V = opt(group_1634, "0")
    let value : V = opt(group_1634, "1")
    if truthy(v(same(code, v(0)))) {
      ({
        current_value = obj([("type", value), ("pairs", sequence([]))])
        current_value
      })
      |> ignore
      call(records, "push", [current_value]) |> ignore
    } else {
      optional_method(opt(current_value, "pairs"), "push", [
        sequence([code, value]),
      ])
      |> ignore
    }
  }
  let value : V = v(fn(record : V, code : V) -> V {
    return optional_lookup(
      call(prop(record, "pairs"), "find", [
        v(fn(pair : V) -> V { return v(same(lookup(pair, v(0)), code)) }),
      ]),
      v(1),
    )
  })
  let point : V = v(fn(record : V, offset : V) -> V {
    return call(sequence([v(10), v(20), v(30)]), "map", [
      v(fn(code : V) -> V {
        return invoke(global_value("Number"), [
          invoke(value, [record, combine(code, offset)]),
        ])
      }),
    ])
  })
  let entities : V = call(records, "filter", [
    v(fn(r : V) -> V {
      return call(sequence([v("LINE"), v("POINT")]), "includes", [
        prop(r, "type"),
      ])
    }),
  ])
  let metadata : V = call(global_value("JSON"), "parse", [
    call(
      call(
        call(pairs, "filter", [
          v(fn(arg_0 : V) -> V {
            let group_2094 : V = arg_0
            let code : V = opt(group_2094, "0")
            let v_value : V = opt(group_2094, "1")
            return then_value(v(same(code, v(999))), () => {
              call(v_value, "startsWith", [v("MM_META ")])
            })
          }),
        ]),
        "map",
        [
          v(fn(arg_0 : V) -> V {
            let group_2154 : V = arg_0
            let v_value : V = opt(group_2154, "1")
            return call(v_value, "slice", [v(8)])
          }),
        ],
      ),
      "join",
      [v("")],
    ),
  ])
  let handles : V = call(
    call(pairs, "filter", [
      v(fn(arg_0 : V) -> V {
        let group_2218 : V = arg_0
        let code : V = opt(group_2218, "0")
        return v(same(code, v(5)))
      }),
    ]),
    "map",
    [
      v(fn(arg_0 : V) -> V {
        let group_2246 : V = arg_0
        let v_value : V = opt(group_2246, "1")
        return v_value
      }),
    ],
  )
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    prop(handles, "length"),
    prop(make(global_value("Set"), [handles]), "size"),
  ])
  |> ignore
  return obj([
    ("pairs", pairs),
    ("records", records),
    ("metadata", metadata),
    ("entities", entities),
    ("value", value),
    ("point", point),
  ])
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
    cube.val = obj([
      ("input_format", v("obj")),
      ("units", v("mm")),
      (
        "text",
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
            invoke(fixture.val, [v("reference-section-cube.obj")]),
            v("utf8"),
          ])
        }),
      ),
    ])
    example.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          invoke(fixture.val, [v("reference-section-dxf.layout.json")]),
          v("utf8"),
        ])
      }),
    ])
    test_root.val = @host.checked(() => {
      coalesce(
        prop(prop(global_value("process"), "env"), "MOONMOLD_DXF_TEST_ROOT"),
        () => {
          call(prop(prop(api_bindings, "dependency_6"), "default"), "join", [
            invoke(prop(prop(api_bindings, "dependency_5"), "tmpdir"), []),
            v("moonmold-dxf-tests"),
          ])
        },
      )
    })
    wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "mkdir"), [
        test_root.val,
        obj([("recursive", v(true))]),
      ])
    })
    |> ignore
    workdir.val = v(fn() -> V {
      return invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
        call(prop(prop(api_bindings, "dependency_6"), "default"), "join", [
          test_root.val,
          v("case-"),
        ]),
      ])
    })
    layout.val = v(fn(instances : V) -> V {
      return obj([
        ("contract_id", v("moonmold.reference-layout.v1")),
        ("name", v("dxf-study")),
        ("instances", instances),
      ])
    })
    slice.val = v(fn(input : V, arg_1 : V, arg_2 : V) -> V {
      let axis : V = default_value(arg_1, () => v("z"))
      let position_mm : V = default_value(arg_2, () => v(10))
      return invoke(
        prop(prop(api_bindings, "dependency_8"), "sectionReferenceLayout"),
        [input, obj([("axis", axis), ("position_mm", position_mm)])],
      )
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "DXF projects every section axis to literal unscaled mm LINE coordinates and retains identity",
        ),
        v(fn() -> V {
          for axis in entries(sequence([v("x"), v("y"), v("z")])) {
            let section : V = invoke(
              prop(prop(api_bindings, "dependency_7"), "sectionReferenceMesh"),
              [
                merge([
                  obj([]),
                  cube.val,
                  obj([
                    (
                      "transform",
                      obj([
                        ("translation_mm", sequence([v(100), v(-50.0), v(30)])),
                      ]),
                    ),
                    (
                      "section",
                      obj([
                        ("axis", axis),
                        (
                          "position_mm",
                          lookup(
                            obj([("x", v(110)), ("y", v(-40.0)), ("z", v(40))]),
                            axis,
                          ),
                        ),
                      ]),
                    ),
                  ]),
                ]),
              ],
            )
            let dxf : V = decode(prop(prop(section, "exports"), "dxf"))
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(prop(dxf, "entities"), "length"),
              v(8),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(prop(dxf, "metadata"), "units"),
              v("mm"),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(prop(dxf, "metadata"), "section_sha256"),
              prop(section, "section_sha256"),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(prop(dxf, "metadata"), "source_sha256"),
              prop(section, "source_sha256"),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(prop(dxf, "metadata"), "physical_authority"),
              v(false),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(lookup(prop(prop(dxf, "metadata"), "layers"), v(0)), "name"),
              v("MM_01_reference"),
            ])
            |> ignore
            for
              element_3081 in entries(
                call(prop(dxf, "entities"), "entries", []),
              ) {
              let group_3081 : V = element_3081
              let index : V = opt(group_3081, "0")
              let record : V = opt(group_3081, "1")
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(record, "type"), v("LINE")],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [call(dxf, "value", [record, v(8)]), v("MM_01_reference")],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(dxf, "point", [record, v(0)]),
                  sequence(
                    spread([
                      v(
                        call(global_value("Array"), "from", [
                          prop(
                            lookup(prop(section, "segments"), index),
                            "start_uv_mm",
                          ),
                        ]),
                      ),
                      sequence([v(0)]),
                    ]).cast(),
                  ),
                ],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(dxf, "point", [record, v(1)]),
                  sequence(
                    spread([
                      v(
                        call(global_value("Array"), "from", [
                          prop(
                            lookup(prop(section, "segments"), index),
                            "end_uv_mm",
                          ),
                        ]),
                      ),
                      sequence([v(0)]),
                    ]).cast(),
                  ),
                ],
              )
              |> ignore
            }
            let points : V = call(prop(dxf, "entities"), "flatMap", [
              v(fn(r : V) -> V {
                return sequence([
                  call(dxf, "point", [r, v(0)]),
                  call(dxf, "point", [r, v(1)]),
                ])
              }),
            ])
            let projected : V = lookup(
              obj([
                (
                  "x",
                  sequence([
                    sequence([v(-50.0), v(30)]),
                    sequence([v(-30.0), v(50)]),
                  ]),
                ),
                (
                  "y",
                  sequence([
                    sequence([v(100), v(30)]),
                    sequence([v(120), v(50)]),
                  ]),
                ),
                (
                  "z",
                  sequence([
                    sequence([v(100), v(-50.0)]),
                    sequence([v(120), v(-30.0)]),
                  ]),
                ),
              ]),
              axis,
            )
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                call(sequence([v(0), v(1)]), "map", [
                  v(fn(i : V) -> V {
                    return call(
                      global_value("Math"),
                      "min",
                      spread([
                        v(
                          call(global_value("Array"), "from", [
                            call(points, "map", [
                              v(fn(p : V) -> V { return lookup(p, i) }),
                            ]),
                          ]),
                        ),
                      ]).cast(),
                    )
                  }),
                ]),
                lookup(projected, v(0)),
              ],
            )
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                call(sequence([v(0), v(1)]), "map", [
                  v(fn(i : V) -> V {
                    return call(
                      global_value("Math"),
                      "max",
                      spread([
                        v(
                          call(global_value("Array"), "from", [
                            call(points, "map", [
                              v(fn(p : V) -> V { return lookup(p, i) }),
                            ]),
                          ]),
                        ),
                      ]).cast(),
                    )
                  }),
                ]),
                lookup(projected, v(1)),
              ],
            )
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              call(prop(dxf, "entities"), "reduce", [
                v(fn(sum : V, r : V) -> V {
                  return combine(
                    sum,
                    call(
                      global_value("Math"),
                      "hypot",
                      spread([
                        v(
                          call(global_value("Array"), "from", [
                            call(call(dxf, "point", [r, v(1)]), "map", [
                              v(fn(v_value : V, i : V) -> V {
                                return v(
                                  number(v_value) -
                                  number(
                                    lookup(call(dxf, "point", [r, v(0)]), i),
                                  ),
                                )
                              }),
                            ]),
                          ]),
                        ),
                      ]).cast(),
                    ),
                  )
                }),
                v(0),
              ]),
              v(80),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
              prop(prop(section, "exports"), "dxf"),
              make(global_value("RegExp"), [
                v("\\$INSUNITS\\r\\n70\\r\\n4\\r\\n"),
                v(""),
              ]),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(prop(section, "exports"), "dxf"),
              prop(
                prop(
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_7"),
                      "sectionReferenceMesh",
                    ),
                    [
                      merge([
                        obj([]),
                        cube.val,
                        obj([
                          (
                            "transform",
                            obj([
                              (
                                "translation_mm",
                                sequence([v(100), v(-50.0), v(30)]),
                              ),
                            ]),
                          ),
                          (
                            "section",
                            obj([
                              ("axis", axis),
                              (
                                "position_mm",
                                lookup(
                                  obj([
                                    ("x", v(110)),
                                    ("y", v(-40.0)),
                                    ("z", v(40)),
                                  ]),
                                  axis,
                                ),
                              ),
                            ]),
                          ),
                        ]),
                      ]),
                    ],
                  ),
                  "exports",
                ),
                "dxf",
              ),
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
          "layers remain unique for coincident, case-only, punctuated and truncated instance names",
        ),
        v(fn() -> V {
          let names : V = sequence([
            v("Panel.part"),
            v("panel.part"),
            call(v("A"), "repeat", [v(80)]),
            combine(call(v("A"), "repeat", [v(79)]), v("B")),
          ])
          let section : V = invoke(slice.val, [
            invoke(layout.val, [
              call(names, "map", [
                v(fn(id : V) -> V {
                  return obj([("id", id), ("source", cube.val)])
                }),
              ]),
            ]),
          ])
          let dxf : V = decode(prop(prop(section, "exports"), "dxf"))
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(dxf, "entities"), "length"),
            v(32),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              make(global_value("Set"), [
                call(prop(prop(dxf, "metadata"), "layers"), "map", [
                  v(fn(l : V) -> V {
                    return call(prop(l, "name"), "toLowerCase", [])
                  }),
                ]),
              ]),
              "size",
            ),
            v(4),
          ])
          |> ignore
          call(prop(prop(dxf, "metadata"), "layers"), "forEach", [
            v(fn(layer : V, i : V) -> V {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(layer, "instance_id"), lookup(names, i)],
              )
              |> ignore
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                v(scalar(prop(layer, "name"), "length") <= 31.0),
              ])
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(layer, "name"),
                  make(global_value("RegExp"), [v("^[A-Za-z0-9_]+$"), v("")]),
                ],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    call(prop(dxf, "entities"), "filter", [
                      v(fn(r : V) -> V {
                        return v(
                          same(
                            call(dxf, "value", [r, v(8)]),
                            prop(layer, "name"),
                          ),
                        )
                      }),
                    ]),
                    "length",
                  ),
                  v(8),
                ],
              )
              |> ignore
              undef()
            }),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(dxf, "metadata"), "layout_sha256"),
            prop(section, "layout_sha256"),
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
          "mixed source units, rotation, point contacts, omitted coplanar parts and empty layers remain honest",
        ),
        v(fn() -> V {
          let original : V = invoke(global_value("structuredClone"), [
            example.val,
          ])
          let section : V = invoke(slice.val, [example.val, v("z"), v(25)])
          let dxf : V = decode(prop(prop(section, "exports"), "dxf"))
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [example.val, original],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(section, "segment_count"),
            v(11),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(section, "point_contact_count"),
            v(1),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(prop(dxf, "metadata"), "layers"), "map", [
                v(fn(l : V) -> V { return prop(l, "status") }),
              ]),
              sequence([
                v("segments"),
                v("segments"),
                v("point-contact"),
                v("coplanar-only"),
                v("empty"),
              ]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              call(prop(dxf, "records"), "filter", [
                v(fn(r : V) -> V { return v(same(prop(r, "type"), v("LAYER"))) }),
              ]),
              "length",
            ),
            v(6),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              call(prop(dxf, "entities"), "filter", [
                v(fn(r : V) -> V { return v(same(prop(r, "type"), v("LINE"))) }),
              ]),
              "length",
            ),
            v(11),
          ])
          |> ignore
          let point : V = call(prop(dxf, "entities"), "find", [
            v(fn(r : V) -> V { return v(same(prop(r, "type"), v("POINT"))) }),
          ])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [call(dxf, "point", [point, v(0)]), sequence([v(0), v(0), v(0)])],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            call(dxf, "value", [point, v(8)]),
            prop(lookup(prop(prop(dxf, "metadata"), "layers"), v(2)), "name"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              lookup(prop(prop(dxf, "metadata"), "layers"), v(3)),
              "coplanar_triangles",
            ),
            v(1),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(
                invoke(slice.val, [
                  call(global_value("JSON"), "parse", [
                    prop(
                      prop(
                        invoke(
                          prop(
                            prop(api_bindings, "dependency_9"),
                            "composeReferenceLayout",
                          ),
                          [example.val],
                        ),
                        "exports",
                      ),
                      "layout",
                    ),
                  ]),
                  v("z"),
                  v(25),
                ]),
                "exports",
              ),
              "dxf",
            ),
            prop(prop(section, "exports"), "dxf"),
          ])
          |> ignore
          let empty : V = invoke(slice.val, [example.val, v("z"), v(-100.0)])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(decode(prop(prop(empty, "exports"), "dxf")), "entities"),
              "length",
            ),
            v(0),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(
                prop(decode(prop(prop(empty, "exports"), "dxf")), "metadata"),
                "layers",
              ),
              "length",
            ),
            v(5),
          ])
          |> ignore
          let moved : V = invoke(global_value("structuredClone"), [example.val])
          ({
            let prior = lookup(
              prop(
                prop(lookup(prop(moved, "instances"), v(0)), "transform"),
                "translation_mm",
              ),
              v(0),
            )
            put(
              prop(
                prop(lookup(prop(moved, "instances"), v(0)), "transform"),
                "translation_mm",
              ),
              string(v(0)),
              combine(
                lookup(
                  prop(
                    prop(lookup(prop(moved, "instances"), v(0)), "transform"),
                    "translation_mm",
                  ),
                  v(0),
                ),
                v(1),
              ),
            )
            |> ignore
            prior
          })
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [
              prop(
                prop(invoke(slice.val, [moved, v("z"), v(25)]), "exports"),
                "dxf",
              ),
              prop(prop(section, "exports"), "dxf"),
            ],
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
          "both real CLIs emit DXF and reject invalid modes/planes without overwriting output",
        ),
        v(fn() -> V {
          promise(() => {
            let dir : V = wait(() => invoke(workdir.val, []))
            let cases : V = sequence([
              sequence([
                v("layout"),
                v("reference-section-dxf.layout.json"),
                sequence([
                  v("--section-axis"),
                  v("z"),
                  v("--section-position"),
                  v("25"),
                ]),
              ]),
              sequence([
                v("mesh"),
                v("reference-section-cube.obj"),
                sequence([
                  v("--units"),
                  v("mm"),
                  v("--section-axis"),
                  v("z"),
                  v("--section-position-mm"),
                  v("10"),
                ]),
              ]),
            ])
            for element_6481 in entries(cases) {
              let group_6481 : V = element_6481
              let kind : V = opt(group_6481, "0")
              let input : V = opt(group_6481, "1")
              let args : V = opt(group_6481, "2")
              let cli : V = @host.checked(() => {
                prop(
                  make(global_value("URL"), [
                    v("../bin/moonmold-reference-" + string(kind) + ".mjs"),
                    prop(prop(api_bindings, "meta"), "url"),
                  ]),
                  "pathname",
                )
              })
              let run : V = v(fn(extra : V) -> V {
                return invoke(
                  prop(prop(api_bindings, "dependency_3"), "spawnSync"),
                  [
                    prop(global_value("process"), "execPath"),
                    sequence(
                      spread([
                        sequence([cli]),
                        sequence([v("--input")]),
                        sequence([
                          prop(invoke(fixture.val, [input]), "pathname"),
                        ]),
                        v(call(global_value("Array"), "from", [extra])),
                      ]).cast(),
                    ),
                    obj([("encoding", v("utf8"))]),
                  ],
                )
              })
              let output : V = @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_6"), "default"),
                  "join",
                  [dir, combine(kind, v(".dxf"))],
                )
              })
              let good : V = @host.checked(() => {
                invoke(run, [
                  sequence(
                    spread([
                      v(call(global_value("Array"), "from", [args])),
                      sequence([v("--format")]),
                      sequence([v("dxf")]),
                      sequence([v("--output")]),
                      sequence([output]),
                    ]).cast(),
                  ),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(good, "status"), v(0), prop(good, "stderr")],
                )
              })
              |> ignore
              let bytes : V = wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  output,
                  v("utf8"),
                ])
              })
              @host.checked(() => decode(bytes)) |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      invoke(run, [
                        sequence(
                          spread([
                            v(call(global_value("Array"), "from", [args])),
                            sequence([v("--format")]),
                            sequence([v("dxf")]),
                          ]).cast(),
                        ),
                      ]),
                      "stdout",
                    ),
                    bytes,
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
                        sequence(
                          spread([
                            v(call(global_value("Array"), "from", [args])),
                            sequence([v("--format")]),
                            sequence([v("dxf")]),
                            sequence([v("--output")]),
                            sequence([output]),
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
                      [output, v("utf8")],
                    )
                  }),
                  bytes,
                ],
              )
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      invoke(run, [
                        sequence(
                          spread([
                            v(
                              call(global_value("Array"), "from", [
                                if truthy(v(same(kind, v("mesh")))) {
                                  sequence([v("--units"), v("mm")])
                                } else {
                                  sequence([])
                                },
                              ]),
                            ),
                            sequence([v("--format")]),
                            sequence([v("dxf")]),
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
              let bad : V = @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_6"), "default"),
                  "join",
                  [dir, combine(kind, v("-bad.dxf"))],
                )
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      invoke(run, [
                        sequence(
                          spread([
                            v(
                              call(global_value("Array"), "from", [
                                call(args, "slice", [v(0), v(-1.0)]),
                              ]),
                            ),
                            sequence([v("NaN")]),
                            sequence([v("--format")]),
                            sequence([v("dxf")]),
                            sequence([v("--output")]),
                            sequence([bad]),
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
              wait(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "rejects",
                  [
                    invoke(prop(prop(api_bindings, "dependency_2"), "access"), [
                      bad,
                    ]),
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
        invoke(prop(prop(api_bindings, "dependency_1"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "loopback operator offers layout and single-source DXF without scene mutation",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let dir : V = wait(() => invoke(workdir.val, []))
            let server : V = @host.checked(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_10"),
                  "createOperatorServer",
                ),
                [obj([("workspaceRoot", dir)])],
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
            let send : V = v(fn(body : V) -> V {
              return invoke(global_value("fetch"), [
                combine(base, v("/api/reference-layout/section")),
                obj([("method", v("POST")), ("body", body)]),
              ])
            })
            let response : V = wait(() => {
              invoke(send, [
                call(global_value("JSON"), "stringify", [
                  obj([
                    ("layout", example.val),
                    ("plane", obj([("axis", v("z")), ("position_mm", v(25))])),
                  ]),
                ]),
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
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                wait(() => call(response, "json", [])),
                invoke(slice.val, [example.val, v("z"), v(25)]),
              ],
            )
            |> ignore
            for
              input in entries(
                sequence([
                  v("{broken"),
                  call(global_value("JSON"), "stringify", [
                    obj([
                      ("layout", example.val),
                      ("plane", obj([("axis", v("Q")), ("position_mm", v(25))])),
                    ]),
                  ]),
                  call(global_value("JSON"), "stringify", [
                    obj([
                      ("layout", example.val),
                      ("plane", obj([("axis", v("z")), ("position_mm", v(25))])),
                      ("script", v("bad")),
                    ]),
                  ]),
                  call(v(" "), "repeat", [v(3100001)]),
                ]),
              ) {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(wait(() => invoke(send, [input])), "status"), v(400)],
              )
              |> ignore
            }
            let single : V = wait(() => {
              invoke(global_value("fetch"), [
                combine(base, v("/api/reference-mesh/section")),
                obj([
                  ("method", v("POST")),
                  (
                    "body",
                    call(global_value("JSON"), "stringify", [
                      merge([
                        obj([]),
                        cube.val,
                        obj([
                          (
                            "section",
                            obj([("axis", v("z")), ("position_mm", v(10))]),
                          ),
                        ]),
                      ]),
                    ]),
                  ),
                ]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(single, "status"), v(200)],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                prop(
                  decode(
                    prop(
                      prop(wait(() => call(single, "json", [])), "exports"),
                      "dxf",
                    ),
                  ),
                  "entities",
                ),
                "length",
              ),
              v(8),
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
                  make(global_value("RegExp"), [
                    v("Calculate section and DXF"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            let checked_value : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_3"), "spawnSync"), [
                prop(global_value("process"), "execPath"),
                sequence([v("--input-type=module"), v("--check")]),
                obj([
                  (
                    "input",
                    lookup(
                      call(html, "match", [
                        make(global_value("RegExp"), [
                          v("<script type=\"module\">([\\s\\S]*?)<\\/script>"),
                          v(""),
                        ]),
                      ]),
                      v(1),
                    ),
                  ),
                  ("encoding", v("utf8")),
                ]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(checked_value, "status"),
                  v(0),
                  prop(checked_value, "stderr"),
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
          "production layout controls preserve last result on failure, block repeats/dirty edits and invalidate revised outputs",
        ),
        v(fn() -> V {
          promise(() => {
            let html : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                make(global_value("URL"), [
                  v("../ui/reference-layout/index.html"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                v("utf8"),
              ])
            })
            let elements : V = @host.checked(() => make(global_value("Map"), []))
            let blobs : V = @host.checked(() => make(global_value("Map"), []))
            let revoked : V = sequence([])
            let calls : V = sequence([])
            let mut serial : V = v(0)
            let mut fail : V = v(false)
            let mut mismatch : V = v(false)
            let mut hold : V = absent
            fn el(id : V) -> V {
              if truthy(v(!truthy(call(elements, "has", [id])))) {
                call(elements, "set", [
                  id,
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
                        let children : V = @host.call(args_list, "slice", [
                          @host.v(0),
                        ])
                        call(
                          prop(receiver, "children"),
                          "push",
                          spread([
                            v(call(global_value("Array"), "from", [children])),
                          ]).cast(),
                        )
                        |> ignore
                        undef()
                      }),
                    ),
                    (
                      "removeAttribute",
                      @host.wrap_method(fn(receiver : V, args_list : V) -> V {
                        let name : V = @host.prop(args_list, "0")
                        call(global_value("Reflect"), "deleteProperty", [
                          receiver,
                          v(string(name)),
                        ])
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
                            call(global_value("JSON"), "stringify", [
                              example.val,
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
            @host.checked(() => put(el(v("section-axis")), "value", v("z")))
            |> ignore
            @host.checked(() => put(el(v("section-position")), "value", v("25")))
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
                      (
                        "createTextNode",
                        v(fn(text : V) -> V {
                          return obj([("textContent", text)])
                        }),
                      ),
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
                        let input : V = @host.checked(() => {
                          call(global_value("JSON"), "parse", [
                            prop(options, "body"),
                          ])
                        })
                        @host.checked(() => {
                          call(calls, "push", [
                            obj([("url", url), ("input", input)]),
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
                        if truthy(fail) {
                          return obj([
                            ("ok", v(false)),
                            (
                              "json",
                              v(fn() -> V {
                                promise(() => {
                                  return obj([
                                    ("message", v("Section unavailable")),
                                  ])
                                })
                              }),
                            ),
                          ])
                        }
                        if truthy(
                            @host.checked(() => {
                              call(url, "endsWith", [v("/section")])
                            }),
                          ) {
                          let section : V = @host.checked(() => {
                            invoke(
                              prop(
                                prop(api_bindings, "dependency_8"),
                                "sectionReferenceLayout",
                              ),
                              [prop(input, "layout"), prop(input, "plane")],
                            )
                          })
                          if truthy(mismatch) {
                            @host.checked(() => {
                              put(
                                section,
                                "geometry_sha256",
                                call(v("0"), "repeat", [v(64)]),
                              )
                            })
                            |> ignore
                          }
                          return obj([
                            ("ok", v(true)),
                            (
                              "json",
                              v(fn() -> V { promise(() => { return section }) }),
                            ),
                          ])
                        }
                        return @host.checked(() => {
                          obj([
                            ("ok", v(true)),
                            (
                              "json",
                              v(fn() -> V {
                                promise(() => {
                                  return @host.checked(() => {
                                    invoke(
                                      prop(
                                        prop(api_bindings, "dependency_9"),
                                        "composeReferenceLayout",
                                      ),
                                      [input],
                                    )
                                  })
                                })
                              }),
                            ),
                          ])
                        })
                      })
                    }),
                  ),
                ]),
              ]
              @host.checked(() => {
                invoke(
                  prop(prop(api_bindings, "dependency_4"), "runInNewContext"),
                  arguments,
                )
              })
            })
            |> ignore
            let event : V = obj([("preventDefault", v(fn() -> V { undef() }))])
            let mut submit : V = undef()
            submit = v(fn() -> V {
              return call(prop(el(v("section-form")), "handlers"), "submit", [
                event,
              ])
            })
            wait(() => invoke(submit, [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(calls, "length"), v(0)],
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
                [prop(el(v("section-controls")), "disabled"), v(false)],
              )
            })
            |> ignore
            wait(() => invoke(submit, [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(prop(el(v("section-downloads")), "children"), "length"),
                  v(4),
                ],
              )
            })
            |> ignore
            let first : V = prop(
              lookup(prop(el(v("section-downloads")), "children"), v(0)),
              "href",
            )
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => call(call(blobs, "get", [first]), "text", [])),
              prop(
                prop(invoke(slice.val, [example.val, v("z"), v(25)]), "exports"),
                "dxf",
              ),
            ])
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("section-preview")), "hidden"), v(false)],
              )
            })
            |> ignore
            @host.checked(() => put(el(v("section-position")), "value", v("26")))
            |> ignore
            @host.checked(() => {
              call(prop(el(v("section-position")), "handlers"), "input", [])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    lookup(prop(el(v("section-downloads")), "children"), v(0)),
                    "href",
                  ),
                  first,
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(el(v("section-status")), "textContent"),
                  make(global_value("RegExp"), [v("last calculated"), v("")]),
                ],
              )
            })
            |> ignore
            for mode in entries(sequence([v("failure"), v("mismatch")])) {
              @host.checked(() => {
                fail = v(same(mode, v("failure")))
                fail
              })
              |> ignore
              @host.checked(() => {
                mismatch = v(same(mode, v("mismatch")))
                mismatch
              })
              |> ignore
              wait(() => invoke(submit, [])) |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      lookup(prop(el(v("section-downloads")), "children"), v(0)),
                      "href",
                    ),
                    first,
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
                    make(global_value("RegExp"), [
                      v("unavailable|does not match"),
                      v(""),
                    ]),
                  ],
                )
              })
              |> ignore
            }
            @host.checked(() => {
              fail = v(false)
              fail
            })
            |> ignore
            @host.checked(() => {
              mismatch = v(false)
              mismatch
            })
            |> ignore
            @host.checked(() => {
              hold = v(true)
              hold
            })
            |> ignore
            let pending : V = @host.checked(() => invoke(submit, []))
            let count : V = prop(calls, "length")
            wait(() => invoke(submit, [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(calls, "length"), count],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("section-controls")), "disabled"), v(true)],
              )
            })
            |> ignore
            let release : V = hold
            @host.checked(() => {
              hold = absent
              hold
            })
            |> ignore
            @host.checked(() => invoke(release, [])) |> ignore
            wait(() => pending) |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(revoked, "includes", [first]),
              ])
            })
            |> ignore
            @host.checked(() => put(el(v("tx")), "value", v("120"))) |> ignore
            @host.checked(() => call(prop(el(v("tx")), "handlers"), "input", []))
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("section-controls")), "disabled"), v(true)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(prop(el(v("section-downloads")), "children"), "length"),
                  v(0),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("section-preview")), "hidden"), v(true)],
              )
            })
            |> ignore
            let dirty_count : V = prop(calls, "length")
            wait(() => invoke(submit, [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(calls, "length"), dirty_count],
              )
            })
            |> ignore
            wait(() => {
              call(prop(el(v("edit-form")), "handlers"), "submit", [event])
            })
            |> ignore
            wait(() => invoke(submit, [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(prop(el(v("section-downloads")), "children"), "length"),
                  v(4),
                ],
              )
            })
            |> ignore
            let report : V = call(global_value("JSON"), "parse", [
              wait(() => {
                call(
                  call(blobs, "get", [
                    prop(
                      lookup(prop(el(v("section-downloads")), "children"), v(1)),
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
                  lookup(
                    prop(
                      prop(lookup(prop(report, "parts"), v(0)), "transform"),
                      "translation_mm",
                    ),
                    v(0),
                  ),
                  v(120),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(el(v("section-middle")), "handlers"), "click", [])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(el(v("section-status")), "textContent"),
                  make(global_value("RegExp"), [v("Midpoint selected"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(global_value("Number"), "isFinite", [
                  invoke(global_value("Number"), [
                    prop(el(v("section-position")), "value"),
                  ]),
                ]),
              ])
            })
            |> ignore
            while truthy(
                    v(!truthy(prop(el(v("section-controls")), "disabled"))),
                  ) {
              wait(() => call(prop(el(v("remove")), "handlers"), "click", []))
              |> ignore
            }
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(prop(el(v("section-downloads")), "children"), "length"),
                  v(0),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(el(v("section-preview")), "hidden"), v(true)],
              )
            })
            |> ignore
            wait(() => {
              call(prop(el(v("load-form")), "handlers"), "submit", [event])
            })
            |> ignore
            @host.checked(() => put(el(v("section-position")), "value", v("25")))
            |> ignore
            wait(() => invoke(submit, [])) |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => {
                call(
                  call(blobs, "get", [
                    prop(
                      lookup(prop(el(v("section-downloads")), "children"), v(0)),
                      "href",
                    ),
                  ]),
                  "text",
                  [],
                )
              }),
              prop(
                prop(invoke(slice.val, [example.val, v("z"), v(25)]), "exports"),
                "dxf",
              ),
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
