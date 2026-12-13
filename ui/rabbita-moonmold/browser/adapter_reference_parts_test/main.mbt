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
  lookup,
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
  wait,
  promise,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let fixture : Ref[V] = Ref(undef())

///|
let text : Ref[V] = Ref(undef())

///|
let input : Ref[V] = Ref(undef())

///|
let sha : Ref[V] = Ref(undef())

///|
let cli : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    fixture.val = @host.checked(() => {
      make(global_value("URL"), [
        v("../fixtures/reference-shelf-assembly.obj"),
        prop(prop(api_bindings, "meta"), "url"),
      ])
    })
    text.val = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
        fixture.val,
        v("utf8"),
      ])
    })
    input.val = obj([
      ("text", text.val),
      ("input_format", v("obj")),
      ("units", v("cm")),
      ("name", v("shelf")),
    ])
    sha.val = v(fn(value : V) -> V {
      return call(
        call(
          invoke(prop(prop(api_bindings, "dependency_1"), "createHash"), [
            v("sha256"),
          ]),
          "update",
          [value],
        ),
        "digest",
        [v("hex")],
      )
    })
    cli.val = @host.wrap_method(fn(_receiver : V, args_list : V) -> V {
      let args : V = @host.call(args_list, "slice", [@host.v(0)])
      return invoke(prop(prop(api_bindings, "dependency_3"), "spawnSync"), [
        prop(global_value("process"), "execPath"),
        sequence(
          spread([
            sequence([
              prop(
                make(global_value("URL"), [
                  v("../bin/moonmold-reference-mesh.mjs"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                "pathname",
              ),
            ]),
            v(call(global_value("Array"), "from", [args])),
          ]).cast(),
        ),
        obj([("encoding", v("utf8"))]),
      ])
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_6"), "default"), [
        v(
          "inspect source object/group occurrences, repeated names and source face fan provenance",
        ),
        v(fn() -> V {
          let mesh : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "importReferenceMesh"),
            [input.val],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(mesh, "triangle_count"),
            v(8),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(mesh, "vertex_count"),
            v(9),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(mesh, "bounds"), "size"),
              sequence([v(990), v(990), v(990)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(
                call(prop(mesh, "obj_parts"), "filter", [
                  v(fn(part : V) -> V {
                    return v(same(prop(part, "kind"), v("object")))
                  }),
                ]),
                "map",
                [
                  v(fn(part : V) -> V {
                    return sequence([prop(part, "id"), prop(part, "name")])
                  }),
                ],
              ),
              sequence([
                sequence([v("object-1"), v("shelf")]),
                sequence([v("object-2"), v("back")]),
                sequence([v("object-3"), v("bracket")]),
                sequence([v("object-4"), v("bracket")]),
              ]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                prop(
                  call(prop(mesh, "obj_parts"), "find", [
                    v(fn(part : V) -> V {
                      return v(same(prop(part, "id"), v("object-1")))
                    }),
                  ]),
                  "bounds",
                ),
                "size",
              ),
              sequence([v(60), v(40), v(0)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(mesh, "triangle_source_faces"),
              sequence([v(0), v(0), v(1), v(1), v(2), v(2), v(3), v(3)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              lookup(prop(mesh, "source_faces"), v(1)),
              obj([
                ("source_face_index", v(1)),
                ("source_line", v(17)),
                ("source_vertex_indices", sequence([v(3), v(2), v(5), v(4)])),
                ("object_id", v("object-2")),
                ("group_ids", sequence([v("group-3"), v("group-4")])),
                (
                  "source_triangle_range",
                  obj([("start", v(2)), ("count", v(2))]),
                ),
              ]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(mesh, "source"), "text"),
            text.val,
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(mesh, "source_sha256"),
            invoke(sha.val, [text.val]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(mesh, "physical_authority"),
            v(false),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(mesh, "losses"), sequence([])],
          )
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_6"), "default"), [
        v(
          "extract union once, compact shared indices without welding, preserve bytes and canonical selection",
        ),
        v(fn() -> V {
          let original : V = invoke(global_value("structuredClone"), [input.val])
          let mesh : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "importReferenceMesh"),
            [
              merge([
                obj([]),
                input.val,
                obj([
                  (
                    "part_ids",
                    sequence([v("group-4"), v("object-1"), v("object-2")]),
                  ),
                ]),
              ]),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(mesh, "triangle_count"),
            v(4),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(mesh, "vertex_count"),
            v(6),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(mesh, "bounds"), "size"),
              sequence([v(60), v(40), v(30)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(mesh, "source_vertex_indices"),
              sequence([v(0), v(1), v(2), v(3), v(4), v(5)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(mesh, "triangles"),
              sequence([
                sequence([v(0), v(1), v(2)]),
                sequence([v(0), v(2), v(3)]),
                sequence([v(3), v(2), v(5)]),
                sequence([v(3), v(5), v(4)]),
              ]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(mesh, "selection"),
              obj([
                (
                  "part_ids",
                  sequence([v("object-1"), v("object-2"), v("group-4")]),
                ),
                ("source_face_count", v(4)),
                ("selected_face_count", v(2)),
              ]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(mesh, "triangle_source_faces"),
              sequence([v(0), v(0), v(1), v(1)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [input.val, original],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(mesh, "source"), "text"),
            text.val,
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(mesh, "source_sha256"),
            invoke(sha.val, [text.val]),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(
                prop(prop(api_bindings, "dependency_7"), "importReferenceMesh"),
                [prop(mesh, "source")],
              ),
              mesh,
            ],
          )
          |> ignore
          let repeated : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "importReferenceMesh"),
            [
              merge([
                obj([]),
                input.val,
                obj([("part_ids", sequence([v("object-4")]))]),
              ]),
            ],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(repeated, "source_vertex_indices"),
              sequence([v(1), v(2), v(5), v(7)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(repeated, "triangle_source_faces"), sequence([v(3), v(3)])],
          )
          |> ignore
          let reopened : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "importReferenceMesh"),
            [
              obj([
                ("text", prop(prop(mesh, "exports"), "obj")),
                ("units", v("mm")),
              ]),
            ],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(reopened, "vertices"), prop(mesh, "vertices")],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(reopened, "triangles"), prop(mesh, "triangles")],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(
                call(prop(reopened, "obj_parts"), "filter", [
                  v(fn(part : V) -> V {
                    return v(same(prop(part, "kind"), v("object")))
                  }),
                ]),
                "map",
                [v(fn(part : V) -> V { return prop(part, "name") })],
              ),
              sequence([v("shelf"), v("back")]),
            ],
          )
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_6"), "default"), [
        v(
          "unassigned faces, empty directives, independent object/group state, and repeated group occurrences",
        ),
        v(fn() -> V {
          let text : V = v(
            "v 0 0 0\nv 1 0 0\nv 0 1 0\nf 1 2 3\ng shared other\no first\nf 1 2 3\no first\nf 1 2 3\ng\no\nf 1 2 3\ng shared\nf 1 2 3\n",
          )
          let mesh : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "importReferenceMesh"),
            [obj([("text", text), ("units", v("mm"))])],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                call(prop(mesh, "obj_parts"), "find", [
                  v(fn(part : V) -> V {
                    return v(same(prop(part, "id"), v("group-1")))
                  }),
                ]),
                "source_face_indices",
              ),
              sequence([v(1), v(2)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(
                call(prop(mesh, "obj_parts"), "filter", [
                  v(fn(part : V) -> V {
                    return v(same(prop(part, "kind"), v("object")))
                  }),
                ]),
                "map",
                [
                  v(fn(part : V) -> V {
                    return sequence([prop(part, "id"), prop(part, "name")])
                  }),
                ],
              ),
              sequence([
                sequence([v("object-0"), absent]),
                sequence([v("object-1"), v("first")]),
                sequence([v("object-2"), v("first")]),
                sequence([v("object-3"), absent]),
              ]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                call(prop(mesh, "obj_parts"), "find", [
                  v(fn(part : V) -> V {
                    return v(same(prop(part, "id"), v("group-3")))
                  }),
                ]),
                "source_face_indices",
              ),
              sequence([v(4)]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(
                prop(prop(api_bindings, "dependency_7"), "importReferenceMesh"),
                [
                  obj([
                    ("text", text),
                    ("units", v("mm")),
                    ("part_ids", sequence([v("object-0")])),
                  ]),
                ],
              ),
              "triangle_count",
            ),
            v(1),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(
                prop(prop(api_bindings, "dependency_7"), "importReferenceMesh"),
                [
                  obj([
                    ("text", text),
                    ("units", v("mm")),
                    ("part_ids", sequence([v("group-1"), v("group-2")])),
                  ]),
                ],
              ),
              "triangle_count",
            ),
            v(2),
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
          "selection keeps distinct coincident vertices and negative-index polygon face order",
        ),
        v(fn() -> V {
          let text : V = v(
            "v 0 0 0\nv 1 0 0\nv 0 1 0\nv 0 0 0\no same\nf 1 2 3\nf -1 -2 -3\n",
          )
          let mesh : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "importReferenceMesh"),
            [
              obj([
                ("text", text),
                ("units", v("in")),
                ("part_ids", sequence([v("object-1")])),
              ]),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(mesh, "vertex_count"),
            v(4),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              lookup(prop(mesh, "vertices"), v(0)),
              lookup(prop(mesh, "vertices"), v(3)),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                lookup(prop(mesh, "source_faces"), v(1)),
                "source_vertex_indices",
              ),
              sequence([v(3), v(2), v(1)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(mesh, "triangles"),
              sequence([
                sequence([v(0), v(1), v(2)]),
                sequence([v(3), v(2), v(1)]),
              ]),
            ],
          )
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_6"), "default"), [
        v(
          "adversarial BOM/CRLF assembly keeps overlapping groups across repeated object changes",
        ),
        v(fn() -> V {
          let records : V = sequence([
            v("# mixed membership example"),
            v("v 0 0 0"),
            v("v 2 0 0"),
            v("v 2 2 0"),
            v("v 0 2 0"),
            v("v 1 1 2"),
            v("v 0 0 0"),
            v("v 99 99 99"),
            v("f 1 2 3 4"),
            v("o assembly"),
            v("g shared accent"),
            v("f 1 2 5"),
            v("o assembly"),
            v("f 2 3 5"),
            v("g shared"),
            v("f 3 4 5"),
            v("g"),
            v("o"),
            v("f -2 -6 -3"),
            v(""),
          ])
          let text : V = combine(v("﻿"), call(records, "join", [v("\r\n")]))
          let source : V = obj([
            ("text", text),
            ("input_format", v("obj")),
            ("units", v("cm")),
            ("name", v("assembly")),
          ])
          let full : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "importReferenceMesh"),
            [source],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(full, "source"), "text"),
            text,
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(full, "source_sha256"),
            invoke(sha.val, [call(global_value("Buffer"), "from", [text])]),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(full, "obj_parts"), "map", [
                v(fn(p : V) -> V {
                  return sequence([
                    prop(p, "id"),
                    prop(p, "kind"),
                    prop(p, "name"),
                    prop(p, "source_face_indices"),
                  ])
                }),
              ]),
              sequence([
                sequence([v("object-0"), v("object"), absent, sequence([v(0)])]),
                sequence([
                  v("object-1"),
                  v("object"),
                  v("assembly"),
                  sequence([v(1)]),
                ]),
                sequence([
                  v("group-1"),
                  v("group"),
                  v("shared"),
                  sequence([v(1), v(2)]),
                ]),
                sequence([
                  v("group-2"),
                  v("group"),
                  v("accent"),
                  sequence([v(1), v(2)]),
                ]),
                sequence([
                  v("object-2"),
                  v("object"),
                  v("assembly"),
                  sequence([v(2), v(3)]),
                ]),
                sequence([
                  v("group-3"),
                  v("group"),
                  v("shared"),
                  sequence([v(3)]),
                ]),
                sequence([v("object-3"), v("object"), absent, sequence([v(4)])]),
              ]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(full, "source_faces"), "map", [
                v(fn(face : V) -> V { return prop(face, "source_line") }),
              ]),
              sequence([v(9), v(12), v(14), v(16), v(19)]),
            ],
          )
          |> ignore
          let chosen : V = merge([
            obj([]),
            source,
            obj([
              (
                "part_ids",
                sequence([v("object-3"), v("group-2"), v("group-1")]),
              ),
            ]),
          ])
          let mesh : V = invoke(
            prop(prop(api_bindings, "dependency_7"), "importReferenceMesh"),
            [chosen],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(mesh, "source_vertex_indices"),
              sequence([v(0), v(1), v(2), v(4), v(5)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(mesh, "triangle_source_faces"), sequence([v(1), v(2), v(4)])],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(mesh, "triangles"),
              sequence([
                sequence([v(0), v(1), v(3)]),
                sequence([v(1), v(2), v(3)]),
                sequence([v(4), v(1), v(3)]),
              ]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              lookup(prop(mesh, "vertices"), v(0)),
              lookup(prop(mesh, "vertices"), v(4)),
            ],
          )
          |> ignore
          let transform : V = obj([
            ("scale", v(2)),
            ("rotation_deg", sequence([v(0), v(0), v(90)])),
            ("translation_mm", sequence([v(20), v(30), v(40)])),
            ("center_and_ground", v(true)),
          ])
          let placed : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "transformReferenceMesh"),
            [merge([obj([]), chosen, obj([("transform", transform)])])],
          )
          let coordinates : V = v(fn(value : V) -> V {
            return call(prop(value, "triangles"), "map", [
              v(fn(face : V) -> V {
                return call(face, "map", [
                  v(fn(index : V) -> V {
                    return lookup(prop(value, "vertices"), index)
                  }),
                ])
              }),
            ])
          })
          for input_format in entries(sequence([v("obj"), v("stl")])) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                invoke(coordinates, [
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_7"),
                      "importReferenceMesh",
                    ),
                    [
                      obj([
                        ("text", lookup(prop(placed, "exports"), input_format)),
                        ("input_format", input_format),
                        ("units", v("mm")),
                      ]),
                    ],
                  ),
                ]),
                invoke(coordinates, [placed]),
              ],
            )
            |> ignore
          }
          let layout : V = invoke(
            prop(prop(api_bindings, "dependency_9"), "composeReferenceLayout"),
            [
              obj([
                ("contract_id", v("moonmold.reference-layout.v1")),
                ("name", v("assembly")),
                (
                  "instances",
                  sequence([
                    obj([
                      ("id", v("selected")),
                      ("source", prop(mesh, "source")),
                      ("transform", transform),
                    ]),
                  ]),
                ),
              ]),
            ],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [invoke(coordinates, [layout]), invoke(coordinates, [placed])],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(
                prop(
                  prop(api_bindings, "dependency_9"),
                  "composeReferenceLayout",
                ),
                [
                  call(global_value("JSON"), "parse", [
                    prop(prop(layout, "exports"), "layout"),
                  ]),
                ],
              ),
              layout,
            ],
          )
          |> ignore
          let section : V = invoke(
            prop(prop(api_bindings, "dependency_10"), "sectionReferenceMesh"),
            [
              merge([
                obj([]),
                chosen,
                obj([
                  ("section", obj([("axis", v("z")), ("position_mm", v(10))])),
                ]),
              ]),
            ],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(section, "triangle_source_faces"),
              sequence([v(1), v(2), v(4)]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(prop(section, "segments"), "every", [
              v(fn(segment : V) -> V {
                return call(prop(segment, "triangle_ids"), "every", [
                  v(fn(id : V) -> V {
                    return then_value(v(number(id) >= 0.0), () => {
                      v(number(id) < 3.0)
                    })
                  }),
                ])
              }),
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
          "selected transforms, layout source reopen and cross-sections retain original face identity",
        ),
        v(fn() -> V {
          let source : V = merge([
            obj([]),
            input.val,
            obj([("part_ids", sequence([v("object-2")]))]),
          ])
          let transform : V = obj([
            ("translation_mm", sequence([v(100), v(0), v(0)])),
          ])
          let mesh : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "transformReferenceMesh"),
            [merge([obj([]), source, obj([("transform", transform)])])],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(prop(mesh, "bounds"), "min"), sequence([v(100), v(40), v(0)])],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(mesh, "source_vertex_indices"),
              sequence([v(2), v(3), v(4), v(5)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(mesh, "triangle_source_faces"), sequence([v(1), v(1)])],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(mesh, "source"), "text"),
            text.val,
          ])
          |> ignore
          let layout : V = invoke(
            prop(prop(api_bindings, "dependency_9"), "composeReferenceLayout"),
            [
              obj([
                ("contract_id", v("moonmold.reference-layout.v1")),
                ("name", v("independent-panels")),
                (
                  "instances",
                  sequence([
                    obj([
                      ("id", v("back")),
                      ("source", source),
                      ("transform", transform),
                    ]),
                    obj([
                      ("id", v("shelf")),
                      (
                        "source",
                        merge([
                          obj([]),
                          input.val,
                          obj([("part_ids", sequence([v("object-1")]))]),
                        ]),
                      ),
                    ]),
                  ]),
                ),
              ]),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(layout, "triangle_count"),
            v(4),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(lookup(prop(layout, "parts"), v(0)), "triangle_source_faces"),
              sequence([v(1), v(1)]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(
                lookup(prop(prop(layout, "layout"), "instances"), v(0)),
                "source",
              ),
              "text",
            ),
            text.val,
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                prop(
                  lookup(prop(prop(layout, "layout"), "instances"), v(0)),
                  "source",
                ),
                "part_ids",
              ),
              sequence([v("object-2")]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(
                prop(
                  prop(api_bindings, "dependency_9"),
                  "composeReferenceLayout",
                ),
                [
                  call(global_value("JSON"), "parse", [
                    prop(prop(layout, "exports"), "layout"),
                  ]),
                ],
              ),
              layout,
            ],
          )
          |> ignore
          let section : V = invoke(
            prop(prop(api_bindings, "dependency_10"), "sectionReferenceMesh"),
            [
              merge([
                obj([]),
                source,
                obj([
                  ("section", obj([("axis", v("z")), ("position_mm", v(15))])),
                ]),
              ]),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(section, "segment_count"),
            v(2),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(section, "triangle_source_faces"), sequence([v(1), v(1)])],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(prop(section, "segments"), "every", [
              v(fn(segment : V) -> V {
                return call(prop(segment, "triangle_ids"), "every", [
                  v(fn(id : V) -> V {
                    return v(
                      same(
                        lookup(prop(section, "triangle_source_faces"), id),
                        v(1),
                      ),
                    )
                  }),
                ])
              }),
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
          "selection, labels and expansion limits fail explicitly without partial results",
        ),
        v(fn() -> V {
          for
            part_ids in entries(
              sequence([
                absent,
                sequence([]),
                v("object-1"),
                sequence([v("object-1"), v("object-1")]),
                sequence([v("missing")]),
                sequence([v("object-0")]),
                sequence([v(1)]),
                call(invoke(global_value("Array"), [v(257)]), "fill", [
                  v("object-1"),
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
                      "importReferenceMesh",
                    ),
                    [merge([obj([]), input.val, obj([("part_ids", part_ids)])])],
                  )
                }),
                obj([("code", v("invalid-reference-mesh"))]),
              ],
            )
            |> ignore
          }
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_7"), "importReferenceMesh"),
                [
                  merge([
                    obj([]),
                    input.val,
                    obj([
                      ("units", undef()),
                      ("part_ids", sequence([v("object-1")])),
                    ]),
                  ]),
                ],
              )
            }),
            make(global_value("RegExp"), [v("Explicit units"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_7"), "importReferenceMesh"),
                [
                  obj([
                    ("input_format", v("stl")),
                    ("text", v("")),
                    ("units", v("mm")),
                    ("part_ids", sequence([v("object-1")])),
                  ]),
                ],
              )
            }),
            make(global_value("RegExp"), [v("requires an OBJ"), v("")]),
          ])
          |> ignore
          for
            text in entries(
              sequence([
                combine(
                  combine(prop(input.val, "text"), v("o ")),
                  call(v("x"), "repeat", [v(201)]),
                ),
                combine(prop(input.val, "text"), v("g duplicate duplicate")),
                combine(
                  combine(prop(input.val, "text"), v("g ")),
                  call(
                    call(global_value("Array"), "from", [
                      obj([("length", v(33))]),
                      v(fn(__value : V, i : V) -> V {
                        return v("g" + string(i))
                      }),
                    ]),
                    "join",
                    [v(" ")],
                  ),
                ),
                combine(prop(input.val, "text"), v("o bad\u0000name")),
                combine(
                  prop(input.val, "text"),
                  @host.combine(
                    @host.v("# "),
                    @host.call(@host.global_value("String"), "fromCharCode", [
                      @host.v(55296),
                    ]),
                  ),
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
                      "importReferenceMesh",
                    ),
                    [merge([obj([]), input.val, obj([("text", text)])])],
                  )
                }),
                obj([("code", v("invalid-reference-mesh"))]),
              ],
            )
            |> ignore
          }
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_7"), "importReferenceMesh"),
                [
                  merge([
                    obj([]),
                    input.val,
                    obj([
                      (
                        "text",
                        combine(
                          prop(input.val, "text"),
                          call(v("o repeated\n"), "repeat", [v(256)]),
                        ),
                      ),
                    ]),
                  ]),
                ],
              )
            }),
            make(global_value("RegExp"), [v("256 object\\/group"), v("")]),
          ])
          |> ignore
          let many_groups : V = combine(
            combine(
              combine(
                v("v 0 0 0\nv 1 0 0\nv 0 1 0\ng "),
                call(
                  call(global_value("Array"), "from", [
                    obj([("length", v(32))]),
                    v(fn(__value : V, i : V) -> V { return v("g" + string(i)) }),
                  ]),
                  "join",
                  [v(" ")],
                ),
              ),
              v("\n"),
            ),
            call(v("f 1 2 3\n"), "repeat", [v(3100)]),
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_7"), "importReferenceMesh"),
                [obj([("text", many_groups), ("units", v("mm"))])],
              )
            }),
            make(global_value("RegExp"), [v("100000 face-to-part"), v("")]),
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
          "actual file CLI catalog, extraction, saved source, transform, overwrite refusal and strict UTF-8",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let directory : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_5"), "default"),
                  "join",
                  [
                    call(
                      prop(prop(api_bindings, "dependency_4"), "default"),
                      "tmpdir",
                      [],
                    ),
                    v("mold-parts-"),
                  ],
                ),
              ])
            })
            @host.checked(() => {
              call(t, "after", [
                v(fn() -> V {
                  return invoke(
                    prop(prop(api_bindings, "dependency_2"), "rm"),
                    [
                      directory,
                      obj([("recursive", v(true)), ("force", v(true))]),
                    ],
                  )
                }),
              ])
            })
            |> ignore
            let common : V = sequence([
              v("--input"),
              prop(fixture.val, "pathname"),
              v("--units"),
              v("cm"),
            ])
            let catalog : V = @host.checked(() => {
              invoke(
                cli.val,
                spread([
                  v(call(global_value("Array"), "from", [common])),
                  sequence([v("--format")]),
                  sequence([v("parts")]),
                ]).cast(),
              )
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(catalog, "status"), v(0), prop(catalog, "stderr")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    call(
                      prop(
                        call(global_value("JSON"), "parse", [
                          prop(catalog, "stdout"),
                        ]),
                        "obj_parts",
                      ),
                      "filter",
                      [
                        v(fn(part : V) -> V {
                          return v(same(prop(part, "kind"), v("object")))
                        }),
                      ],
                    ),
                    "length",
                  ),
                  v(4),
                ],
              )
            })
            |> ignore
            let saved : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_5"), "default"),
                "join",
                [directory, v("selected.source.json")],
              )
            })
            let obj_value : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_5"), "default"),
                "join",
                [directory, v("selected.obj")],
              )
            })
            let mut run : V = @host.checked(() => {
              invoke(
                cli.val,
                spread([
                  v(call(global_value("Array"), "from", [common])),
                  sequence([v("--parts")]),
                  sequence([v("object-2,object-4")]),
                  sequence([v("--format")]),
                  sequence([v("source")]),
                  sequence([v("--output")]),
                  sequence([saved]),
                ]).cast(),
              )
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(run, "status"), v(0), prop(run, "stderr")],
              )
            })
            |> ignore
            let source : V = call(global_value("JSON"), "parse", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  saved,
                  v("utf8"),
                ])
              }),
            ])
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(source, "text"), text.val],
              )
            })
            |> ignore
            @host.checked(() => {
              run = invoke(cli.val, [
                v("--source"),
                saved,
                v("--format"),
                v("obj"),
                v("--output"),
                obj_value,
              ])
              run
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(run, "status"), v(0), prop(run, "stderr")],
              )
            })
            |> ignore
            let reopened : V = {
              let arguments : FixedArray[V] = [
                obj([
                  (
                    "text",
                    wait(() => {
                      invoke(
                        prop(prop(api_bindings, "dependency_2"), "readFile"),
                        [obj_value, v("utf8")],
                      )
                    }),
                  ),
                  ("units", v("mm")),
                ]),
              ]
              @host.checked(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_7"),
                    "importReferenceMesh",
                  ),
                  arguments,
                )
              })
            }
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(reopened, "triangle_count"), v(4)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    invoke(cli.val, [
                      v("--source"),
                      saved,
                      v("--format"),
                      v("obj"),
                      v("--output"),
                      obj_value,
                    ]),
                    "status",
                  ),
                  v(1),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              run = invoke(cli.val, [
                v("--source"),
                saved,
                v("--transform"),
                prop(
                  make(global_value("URL"), [
                    v("../fixtures/reference-part-placement.json"),
                    prop(prop(api_bindings, "meta"), "url"),
                  ]),
                  "pathname",
                ),
              ])
              run
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(run, "status"), v(0), prop(run, "stderr")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(
                    call(global_value("JSON"), "parse", [prop(run, "stdout")]),
                    "triangle_source_faces",
                  ),
                  sequence([v(1), v(1), v(3), v(3)]),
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
                    invoke(cli.val, [
                      v("--source"),
                      saved,
                      v("--units"),
                      v("mm"),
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
                    invoke(
                      cli.val,
                      spread([
                        v(call(global_value("Array"), "from", [common])),
                        sequence([v("--parts")]),
                        sequence([v("object-99")]),
                      ]).cast(),
                    ),
                    "status",
                  ),
                  v(1),
                ],
              )
            })
            |> ignore
            let raw_value : V = @host.checked(() => {
              call(global_value("Buffer"), "from", [
                combine(
                  v("﻿"),
                  call(text.val, "replaceAll", [v("\n"), v("\r\n")]),
                ),
              ])
            })
            let original_path : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_5"), "default"),
                "join",
                [directory, v("original.obj")],
              )
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                original_path, raw_value,
              ])
            })
            |> ignore
            @host.checked(() => {
              run = invoke(cli.val, [
                v("--input"),
                original_path,
                v("--units"),
                v("cm"),
                v("--parts"),
                v("object-1"),
              ])
              run
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(run, "status"), v(0), prop(run, "stderr")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    call(global_value("JSON"), "parse", [prop(run, "stdout")]),
                    "source_sha256",
                  ),
                  invoke(sha.val, [raw_value]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(global_value("Buffer"), "from", [
                    prop(
                      prop(
                        call(global_value("JSON"), "parse", [
                          prop(run, "stdout"),
                        ]),
                        "source",
                      ),
                      "text",
                    ),
                  ]),
                  raw_value,
                ],
              )
            })
            |> ignore
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                call(
                  prop(prop(api_bindings, "dependency_5"), "default"),
                  "join",
                  [directory, v("bad.obj")],
                ),
                call(global_value("Buffer"), "concat", [
                  sequence([
                    call(global_value("Buffer"), "from", [text.val]),
                    call(global_value("Buffer"), "from", [sequence([v(255)])]),
                  ]),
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
                    invoke(cli.val, [
                      v("--input"),
                      call(
                        prop(prop(api_bindings, "dependency_5"), "default"),
                        "join",
                        [directory, v("bad.obj")],
                      ),
                      v("--units"),
                      v("cm"),
                    ]),
                    "status",
                  ),
                  v(1),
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
          "real HTTP inspect, selected extraction, placement, source replay, layout and useful 400s",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let server : V = @host.checked(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_11"),
                  "createOperatorServer",
                ),
                [
                  obj([
                    (
                      "workspaceRoot",
                      call(
                        prop(prop(api_bindings, "dependency_5"), "default"),
                        "dirname",
                        [prop(fixture.val, "pathname")],
                      ),
                    ),
                  ]),
                ],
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
            let post : V = v(fn(endpoint : V, body : V) -> V {
              return invoke(global_value("fetch"), [
                combine(base, endpoint),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  ("body", call(global_value("JSON"), "stringify", [body])),
                ]),
              ])
            })
            let inspected : V = wait(() => {
              invoke(post, [v("/api/reference-mesh/import"), input.val])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(inspected, "status"), v(200)],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                prop(wait(() => call(inspected, "json", [])), "obj_parts"),
                "length",
              ),
              v(10),
            ])
            |> ignore
            let extracted : V = wait(() => {
              invoke(post, [
                v("/api/reference-mesh/transform"),
                merge([
                  obj([]),
                  input.val,
                  obj([
                    ("part_ids", sequence([v("object-1")])),
                    (
                      "transform",
                      obj([("translation_mm", sequence([v(10), v(20), v(30)]))]),
                    ),
                  ]),
                ]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(extracted, "status"), v(200)],
              )
            })
            |> ignore
            let result_value : V = wait(() => call(extracted, "json", []))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(prop(result_value, "bounds"), "min"),
                  sequence([v(10), v(20), v(30)]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(result_value, "source"), "text"), text.val],
              )
            })
            |> ignore
            let replay : V = wait(() => {
              invoke(post, [
                v("/api/reference-mesh/import"),
                prop(result_value, "source"),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(replay, "status"), v(200)],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(
                  wait(() => call(replay, "json", [])),
                  "triangle_source_faces",
                ),
                sequence([v(0), v(0)]),
              ],
            )
            |> ignore
            let layout : V = wait(() => {
              invoke(post, [
                v("/api/reference-layout/compose"),
                obj([
                  ("contract_id", v("moonmold.reference-layout.v1")),
                  ("name", v("selected")),
                  (
                    "instances",
                    sequence([
                      obj([
                        ("id", v("shelf")),
                        ("source", prop(result_value, "source")),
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
                [prop(layout, "status"), v(200)],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(wait(() => call(layout, "json", [])), "triangle_count"),
              v(2),
            ])
            |> ignore
            for
              body in entries(
                sequence([
                  merge([obj([]), input.val, obj([("part_ids", sequence([]))])]),
                  merge([
                    obj([]),
                    input.val,
                    obj([("part_ids", sequence([v("object-99")]))]),
                  ]),
                ]),
              ) {
              let response : V = wait(() => {
                invoke(post, [v("/api/reference-mesh/import"), body])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(response, "status"), v(400)],
                )
              })
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(wait(() => call(response, "json", [])), "code"),
                  v("invalid-reference-mesh"),
                ],
              )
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
    obj([])
  })
}
