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
  default_value,
  wait,
  promise,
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
let change_entity : Ref[V] = Ref(undef())

///|
let import_text : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    fixture.val = @host.checked(() => {
      make(global_value("URL"), [
        v("../fixtures/reference-outlines.dxf"),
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
      ("entity", v(1)),
      ("units", v("mm")),
      ("height", v(8)),
      ("name", v("drawing-outline")),
    ])
    root.val = @host.checked(() => {
      coalesce(
        prop(prop(global_value("process"), "env"), "MOONMOLD_DXF_TEST_ROOT"),
        () => {
          call(prop(prop(api_bindings, "dependency_5"), "default"), "join", [
            invoke(prop(prop(api_bindings, "dependency_6"), "tmpdir"), []),
            v("moonmold-dxf-tests"),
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
    change_entity.val = v(fn(extra : V, arg_1 : V, arg_2 : V) -> V {
      let head : V = default_value(arg_1, () => v("90\n3\n70\n1\n"))
      let points : V = default_value(arg_2, () => {
        v("10\n0\n20\n0\n10\n20\n20\n0\n10\n0\n20\n20\n")
      })
      return v(
        "0\nSECTION\n2\nENTITIES\n0\nLWPOLYLINE\n" +
        string(head) +
        string(extra) +
        string(points) +
        "0\nENDSEC\n0\nEOF\n",
      )
    })
    import_text.val = v(fn(value : V) -> V {
      return invoke(
        prop(prop(api_bindings, "dependency_7"), "importReferenceDxfProfile"),
        [merge([obj([]), options.val, obj([("text", value)])])],
      )
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "inspect drawing candidates and omissions without choosing or inferring units",
        ),
        v(fn() -> V {
          let review : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "inspectReferenceDxf"),
            [obj([("text", text.val)])],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(review, "entity_count"),
            v(3),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(review, "entity_type_counts"),
              obj([("LWPOLYLINE", v(2)), ("LINE", v(1))]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(review, "candidates"), "map", [
                v(fn(c : V) -> V {
                  return sequence([
                    prop(c, "entity_index"),
                    prop(c, "layer"),
                    prop(c, "vertex_count"),
                    prop(c, "supported"),
                  ])
                }),
              ]),
              sequence([
                sequence([v(1), v("STEPPED"), v(6), v(true)]),
                sequence([v(3), v("TRIANGLE"), v(3), v(true)]),
              ]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(review, "omitted_sections"), sequence([v("HEADER")])],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(review, "physical_authority"),
            v(false),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(review, "source_sha256"),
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
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            call(global_value("Reflect"), "has", [
              lookup(prop(review, "candidates"), v(0)),
              v("vertices"),
            ]),
            v(false),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            call(global_value("Reflect"), "has", [review, v("units")]),
            v(false),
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
          "selected concave outline becomes editable profile and a measured capped mesh",
        ),
        v(fn() -> V {
          let built : V = invoke(
            prop(
              prop(api_bindings, "dependency_7"),
              "importReferenceDxfProfile",
            ),
            [options.val],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(built, "bounds"), "size"),
              sequence([v(40), v(30), v(8)]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(built, "triangle_count"),
            v(20),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(built, "extrusion"), "profile_area_mm2"),
            v(700),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(built, "dxf_import"), "entity_index"),
            v(1),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(built, "dxf_import"), "layer"),
            v("STEPPED"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(built, "dxf_import"), "omitted_entity_count"),
            v(2),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(built, "dxf_import"), "source_units"),
            v("mm"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(built, "dxf_import"), "recipe_sha256"),
            prop(prop(built, "extrusion"), "recipe_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(built, "dxf_import"), "physical_authority"),
            v(false),
          ])
          |> ignore
          let recipe : V = call(global_value("JSON"), "parse", [
            prop(prop(built, "exports"), "recipe"),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(
                prop(
                  prop(api_bindings, "dependency_8"),
                  "extrudeReferenceProfile",
                ),
                [recipe],
              ),
              "geometry_sha256",
            ),
            prop(built, "geometry_sha256"),
          ])
          |> ignore
          let layout : V = call(global_value("JSON"), "parse", [
            prop(prop(built, "exports"), "layout"),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(
                prop(
                  prop(api_bindings, "dependency_9"),
                  "composeReferenceLayout",
                ),
                [layout],
              ),
              "geometry_sha256",
            ),
            prop(built, "geometry_sha256"),
          ])
          |> ignore
          let volume : V = invoke(
            prop(prop(api_bindings, "dependency_11"), "measureReferenceVolume"),
            [
              obj([
                ("layout", layout),
                ("instance_ids", sequence([prop(options.val, "name")])),
              ]),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(volume, "shell_sum_volume_mm3"),
            v(5600),
          ])
          |> ignore
          for input_format in entries(sequence([v("obj"), v("stl")])) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_10"),
                        "importReferenceMesh",
                      ),
                      [
                        obj([
                          ("input_format", input_format),
                          ("text", lookup(prop(built, "exports"), input_format)),
                          ("units", v("mm")),
                        ]),
                      ],
                    ),
                    "bounds",
                  ),
                  "size",
                ),
                sequence([v(40), v(30), v(8)]),
              ],
            )
            |> ignore
          }
          let edited : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "extrudeReferenceProfile"),
            [merge([obj([]), recipe, obj([("height", v(12))])])],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(edited, "bounds"), "size"),
              sequence([v(40), v(30), v(12)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [
              prop(prop(edited, "extrusion"), "recipe_sha256"),
              prop(prop(built, "dxf_import"), "recipe_sha256"),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(edited, "dxf_import"),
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
          "select another layer, reinterpret explicit units and retain original byte identity",
        ),
        v(fn() -> V {
          let triangle : V = invoke(
            prop(
              prop(api_bindings, "dependency_7"),
              "importReferenceDxfProfile",
            ),
            [
              merge([
                obj([]),
                options.val,
                obj([("entity", v(3)), ("units", v("cm")), ("height", v(2))]),
              ]),
            ],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(triangle, "bounds"), "size"),
              sequence([v(200), v(200), v(20)]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(triangle, "triangle_count"),
            v(8),
          ])
          |> ignore
          for
            element_3833 in entries(
              call(global_value("Object"), "entries", [
                obj([
                  ("mm", v(1)),
                  ("cm", v(10)),
                  ("m", v(1000)),
                  ("in", v(25.4)),
                ]),
              ]),
            ) {
            let group_3833 : V = element_3833
            let units : V = opt(group_3833, "0")
            let factor : V = opt(group_3833, "1")
            let result_value : V = invoke(
              prop(
                prop(api_bindings, "dependency_7"),
                "importReferenceDxfProfile",
              ),
              [merge([obj([]), options.val, obj([("units", units)])])],
            )
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(prop(result_value, "bounds"), "size"),
                sequence([
                  v(40.0 * number(factor)),
                  v(30.0 * number(factor)),
                  v(8.0 * number(factor)),
                ]),
              ],
            )
            |> ignore
          }
          let crlf : V = call(text.val, "replaceAll", [v("\n"), v("\r\n")])
          let built : V = invoke(import_text.val, [crlf])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(built, "geometry_sha256"),
            prop(invoke(import_text.val, [text.val]), "geometry_sha256"),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [
              prop(prop(built, "dxf_import"), "source_sha256"),
              prop(
                prop(invoke(import_text.val, [text.val]), "dxf_import"),
                "source_sha256",
              ),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                prop(
                  invoke(import_text.val, [call(text.val, "trimEnd", [])]),
                  "bounds",
                ),
                "size",
              ),
              sequence([v(40), v(30), v(8)]),
            ],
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
          "no automatic closing, curve flattening, width erasure, OCS flattening or paper-space import",
        ),
        v(fn() -> V {
          for
            element_4507 in entries(
              sequence([
                sequence([v(""), v("90\n3\n70\n0\n")]),
                sequence([v("38\n2\n")]),
                sequence([v("39\n1\n")]),
                sequence([v("43\n1\n")]),
                sequence([v("210\n1\n")]),
                sequence([v("230\n-1\n")]),
                sequence([v("67\n1\n")]),
                sequence([v("410\nLayout1\n")]),
                sequence([
                  v(""),
                  undef(),
                  v("10\n0\n20\n0\n42\n0.5\n10\n20\n20\n0\n10\n0\n20\n20\n"),
                ]),
                sequence([
                  v(""),
                  undef(),
                  v("10\n0\n20\n0\n40\n1\n10\n20\n20\n0\n10\n0\n20\n20\n"),
                ]),
                sequence([
                  v(""),
                  undef(),
                  v("10\n0\n20\n0\n42\n1e-400\n10\n20\n20\n0\n10\n0\n20\n20\n"),
                ]),
                sequence([v("102\n{ACAD_REACTORS\n")]),
                sequence([v("1001\nEXTENSION\n")]),
              ]),
            ) {
            let group_4507 : V = element_4507
            let extra : V = opt(group_4507, "0")
            let head : V = opt(group_4507, "1")
            let points : V = opt(group_4507, "2")
            let drawing : V = invoke(change_entity.val, [extra, head, points])
            let candidate : V = lookup(
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_7"),
                    "inspectReferenceDxf",
                  ),
                  [obj([("text", drawing)])],
                ),
                "candidates",
              ),
              v(0),
            )
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(candidate, "supported"),
              v(false),
              drawing,
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
              prop(candidate, "reason"),
            ])
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [v(fn() -> V { return invoke(import_text.val, [drawing]) })],
            )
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
          "malformed selected entity groups and invalid geometry reject without repair",
        ),
        v(fn() -> V {
          for
            drawing in entries(
              sequence([
                invoke(change_entity.val, [v(""), v("90\n4\n70\n1\n")]),
                invoke(change_entity.val, [v("90\n3\n")]),
                invoke(change_entity.val, [v("8\nA\n8\nB\n")]),
                invoke(change_entity.val, [v("20\n0\n")]),
                invoke(change_entity.val, [
                  v(""),
                  undef(),
                  v("10\n0\n20\n0\n20\n1\n10\n20\n20\n0\n10\n0\n20\n20\n"),
                ]),
                invoke(change_entity.val, [
                  v(""),
                  undef(),
                  v("10\n0\n20\n0\n10\n20\n20\n0\n10\n0\n"),
                ]),
                invoke(change_entity.val, [
                  v(""),
                  undef(),
                  v("10\n0\n20\n0\n10\n20\n20\n0\n10\n0\n20\n0\n"),
                ]),
                invoke(change_entity.val, [
                  v(""),
                  undef(),
                  v("10\n0\n20\n0\n10\n10\n20\n0\n10\n20\n20\n0\n"),
                ]),
                invoke(change_entity.val, [
                  v(""),
                  v("90\n4\n70\n1\n"),
                  v(
                    "10\n0\n20\n0\n10\n20\n20\n20\n10\n0\n20\n20\n10\n20\n20\n0\n",
                  ),
                ]),
                invoke(change_entity.val, [
                  v(""),
                  undef(),
                  v("10\n0\n20\n0\n10\nNaN\n20\n0\n10\n0\n20\n20\n"),
                ]),
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [v(fn() -> V { return invoke(import_text.val, [drawing]) })],
            )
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
          "drawing structure, resource limits and explicit selection reject unsupported input",
        ),
        v(fn() -> V {
          for
            drawing in entries(
              sequence([
                v(""),
                call(text.val, "slice", [v(0), v(-6.0)]),
                combine(text.val, v("0\nEOF\n")),
                combine(text.val, v("999\ncomment\n")),
                call(text.val, "replace", [v("0\nENDSEC"), v("0\nSECTION")]),
                call(text.val, "replace", [v("2\nENTITIES"), v("2\nBLOCKS")]),
                v("AutoCAD Binary DXF\r\n\u001a\u0000"),
                v("é"),
                call(v(" "), "repeat", [v(400001)]),
                call(v("999\nx\n"), "repeat", [v(20001)]),
                combine(
                  combine(
                    v("0\nSECTION\n2\nENTITIES\n"),
                    call(v("0\nPOINT\n"), "repeat", [v(1001)]),
                  ),
                  v("0\nENDSEC\n0\nEOF\n"),
                ),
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
                      "inspectReferenceDxf",
                    ),
                    [obj([("text", drawing)])],
                  )
                }),
              ],
            )
            |> ignore
          }
          for
            patch in entries(
              sequence([
                obj([("entity", v(2))]),
                obj([("entity", v(4))]),
                obj([("entity", v(0))]),
                obj([("entity", v(1.5))]),
                obj([("entity", v("1"))]),
                obj([("units", undef())]),
                obj([("height", undef())]),
                obj([("name", undef())]),
                obj([("script", v("eval"))]),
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
                      "importReferenceDxfProfile",
                    ),
                    [merge([obj([]), options.val, obj([]), patch, obj([])])],
                  )
                }),
              ],
            )
            |> ignore
          }
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_7"), "inspectReferenceDxf"),
                [obj([("text", text.val), ("units", v("mm"))])],
              )
            }),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(import_text.val, [
                call(text.val, "replace", [v("90\n6"), v("90\n129")]),
              ])
            }),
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
          "blocks and nonselected unsupported polylines are accounted for without execution or hidden geometry",
        ),
        v(fn() -> V {
          let with_blocks : V = call(
            call(text.val, "replace", [
              v("0\nSECTION\n2\nENTITIES"),
              v(
                "0\nSECTION\n2\nBLOCKS\n0\nINSERT\n2\nexternal-file\n0\nENDSEC\n0\nSECTION\n2\nENTITIES",
              ),
            ]),
            "replace",
            [v("70\n129"), v("70\n0")],
          )
          let inventory : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "inspectReferenceDxf"),
            [obj([("text", with_blocks)])],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(lookup(prop(inventory, "candidates"), v(1)), "supported"),
            v(false),
          ])
          |> ignore
          let result_value : V = invoke(import_text.val, [with_blocks])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(result_value, "bounds"), "size"),
              sequence([v(40), v(30), v(8)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(result_value, "dxf_import"), "omitted_sections"),
              sequence([v("HEADER"), v("BLOCKS")]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "dxf_import"), "omitted_entity_count"),
            v(2),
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
          "real CLI writes only new files and reopens editable profile/layout with original input intact",
        ),
        v(fn() -> V {
          promise(() => {
            let dir : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_5"), "default"),
                  "join",
                  [root.val, v("cli-")],
                ),
              ])
            })
            let cli : V = @host.checked(() => {
              prop(
                make(global_value("URL"), [
                  v("../bin/moonmold-reference-dxf.mjs"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                "pathname",
              )
            })
            let run : V = v(fn(args : V) -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_4"), "spawnSync"),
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
            let base : V = sequence([
              v("--input"),
              prop(fixture.val, "pathname"),
              v("--entity"),
              v("1"),
              v("--units"),
              v("mm"),
              v("--height"),
              v("8"),
              v("--name"),
              prop(options.val, "name"),
            ])
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    call(global_value("JSON"), "parse", [
                      prop(
                        invoke(run, [
                          sequence([v("--input"), prop(fixture.val, "pathname")]),
                        ]),
                        "stdout",
                      ),
                    ]),
                    "entity_count",
                  ),
                  v(3),
                ],
              )
            })
            |> ignore
            for
              format in entries(
                sequence([
                  v("recipe"),
                  v("layout"),
                  v("json"),
                  v("obj"),
                  v("stl"),
                ]),
              ) {
              let file : V = @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_5"), "default"),
                  "join",
                  [dir, format],
                )
              })
              let execution : V = @host.checked(() => {
                invoke(run, [
                  sequence(
                    spread([
                      v(call(global_value("Array"), "from", [base])),
                      sequence([v("--format")]),
                      sequence([format]),
                      sequence([v("--output")]),
                      sequence([file]),
                    ]).cast(),
                  ),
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
              let output : V = wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  file,
                  v("utf8"),
                ])
              })
              if truthy(v(same(format, v("recipe")))) {
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "deepEqual",
                    [
                      prop(
                        prop(
                          invoke(
                            prop(
                              prop(api_bindings, "dependency_8"),
                              "extrudeReferenceProfile",
                            ),
                            [call(global_value("JSON"), "parse", [output])],
                          ),
                          "bounds",
                        ),
                        "size",
                      ),
                      sequence([v(40), v(30), v(8)]),
                    ],
                  )
                })
                |> ignore
              }
              if truthy(v(same(format, v("layout")))) {
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "deepEqual",
                    [
                      prop(
                        prop(
                          invoke(
                            prop(
                              prop(api_bindings, "dependency_9"),
                              "composeReferenceLayout",
                            ),
                            [call(global_value("JSON"), "parse", [output])],
                          ),
                          "bounds",
                        ),
                        "size",
                      ),
                      sequence([v(40), v(30), v(8)]),
                    ],
                  )
                })
                |> ignore
              }
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      invoke(run, [
                        sequence(
                          spread([
                            v(call(global_value("Array"), "from", [base])),
                            sequence([v("--format")]),
                            sequence([format]),
                            sequence([v("--output")]),
                            sequence([file]),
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
                      [file, v("utf8")],
                    )
                  }),
                  output,
                ],
              )
              |> ignore
            }
            for
              args in entries(
                sequence([
                  base,
                  sequence(
                    spread([
                      v(call(global_value("Array"), "from", [base])),
                      sequence([v("--format")]),
                      sequence([v("mesh")]),
                    ]).cast(),
                  ),
                  sequence(
                    spread([
                      v(call(global_value("Array"), "from", [base])),
                      sequence([v("--format")]),
                      sequence([v("obj")]),
                      sequence([v("--entity")]),
                      sequence([v("3")]),
                    ]).cast(),
                  ),
                  sequence([
                    v("--input"),
                    prop(fixture.val, "pathname"),
                    v("--bad"),
                    v("value"),
                  ]),
                  sequence([v("--input"), dir]),
                ]),
              ) {
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(invoke(run, [args]), "status"), v(1)],
                )
              })
              |> ignore
            }
            let bad : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_5"), "default"),
                "join",
                [dir, v("bad.dxf")],
              )
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                bad,
                call(global_value("Buffer"), "from", [sequence([v(255)])]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(invoke(run, [sequence([v("--input"), bad])]), "status"),
                  v(1),
                ],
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
          "actual operator HTTP supports inspect/import and preserves clear errors",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let workspace_root : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_5"), "default"),
                  "join",
                  [root.val, v("http-")],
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
            let page : V = wait(() => {
              invoke(global_value("fetch"), [
                combine(base, v("/reference-profile")),
              ])
            })
            call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
              wait(() => call(page, "text", [])),
              make(global_value("RegExp"), [
                v("Inspect drawing outlines"),
                v(""),
              ]),
            ])
            |> ignore
            let call_value : V = v(fn(route : V, body : V) -> V {
              return invoke(global_value("fetch"), [
                combine(combine(base, v("/api/reference-profile/")), route),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("content-type", v("application/json"))])),
                  ("body", call(global_value("JSON"), "stringify", [body])),
                ]),
              ])
            })
            let inspect : V = wait(() => {
              invoke(call_value, [v("dxf-inspect"), obj([("text", text.val)])])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(inspect, "status"), v(200)],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                prop(wait(() => call(inspect, "json", [])), "candidates"),
                "length",
              ),
              v(2),
            ])
            |> ignore
            let build : V = wait(() => {
              invoke(call_value, [v("dxf-import"), options.val])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(build, "status"), v(200)],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  prop(wait(() => call(build, "json", [])), "bounds"),
                  "size",
                ),
                sequence([v(40), v(30), v(8)]),
              ],
            )
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                wait(() => {
                  invoke(call_value, [
                    v("dxf-import"),
                    merge([obj([]), options.val, obj([("entity", v(2))])]),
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
                  invoke(call_value, [
                    v("dxf-inspect"),
                    obj([("text", call(v(" "), "repeat", [v(400001)]))]),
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
        invoke(prop(prop(api_bindings, "dependency_1"), "default"), arguments)
      })
    })
    |> ignore
    obj([])
  })
}
