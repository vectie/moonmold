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
  default_value,
  wait,
  promise,
}

///|
let api_bindings : V = obj([])

///|
let fixture : Ref[V] = Ref(undef())

///|
let inspect : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    fixture.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          make(global_value("URL"), [
            v("../fixtures/reference-volume.layout.json"),
            prop(prop(api_bindings, "meta"), "url"),
          ]),
        ])
      }),
    ])
    inspect.val = v(fn(arg_0 : V, arg_1 : V) -> V {
      let layout : V = default_value(arg_0, () => fixture.val)
      let instance_id : V = default_value(arg_1, () => v("open-panel"))
      return invoke(
        prop(prop(api_bindings, "dependency_3"), "locateReferenceDefects"),
        [obj([("layout", layout), ("instance_id", instance_id)])],
      )
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
        v(
          "boundary, winding and nonmanifold locators agree with existing volume incidence without modifying originals",
        ),
        v(fn() -> V {
          for
            mode in entries(
              sequence([
                v("boundary"),
                v("inconsistent"),
                v("nonmanifold"),
                v("closed"),
              ]),
            ) {
            let layout : V = invoke(global_value("structuredClone"), [
              fixture.val,
            ])
            let item : V = lookup(prop(layout, "instances"), v(0))
            if truthy(v(same(mode, v("inconsistent")))) {
              put(
                prop(item, "source"),
                "text",
                call(prop(prop(item, "source"), "text"), "replace", [
                  v("f 1 3 2"),
                  v("f 2 3 1"),
                ]),
              )
              |> ignore
            }
            if truthy(v(same(mode, v("nonmanifold")))) {
              put(
                prop(item, "source"),
                "text",
                combine(prop(prop(item, "source"), "text"), v("f 1 3 2\n")),
              )
              |> ignore
            }
            let id : V = if truthy(v(same(mode, v("boundary")))) {
              v("open-panel")
            } else {
              prop(item, "id")
            }
            let before : V = call(global_value("JSON"), "stringify", [layout])
            let r : V = invoke(inspect.val, [layout, id])
            let v_value : V = lookup(
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_4"),
                    "measureReferenceVolume",
                  ),
                  [obj([("layout", layout), ("instance_ids", sequence([id]))])],
                ),
                "parts",
              ),
              v(0),
            )
            for
              kind in entries(
                sequence([v("boundary"), v("nonmanifold"), v("inconsistent")]),
              ) {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  lookup(prop(r, "counts"), kind),
                  lookup(prop(v_value, "topology"), combine(kind, v("_edges"))),
                ],
              )
              |> ignore
            }
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              call(global_value("JSON"), "stringify", [layout]),
              before,
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(r, "physical_authority"),
              v(false),
            ])
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [r, invoke(inspect.val, [layout, id])],
            )
            |> ignore
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(r, "defect_count"),
              if truthy(v(same(mode, v("closed")))) {
                v(0)
              } else {
                v(3)
              },
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              prop(prop(r, "exports"), "svg"),
              make(global_value("RegExp"), [v("DEFECT EDGE LOCATORS"), v("")]),
            ])
            |> ignore
          }
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
        v(
          "selected OBJ group preserves original face, line and vertex identity across remapping and placement",
        ),
        v(fn() -> V {
          let layout : V = obj([
            ("contract_id", v("moonmold.reference-layout.v1")),
            ("name", v("selected")),
            (
              "instances",
              sequence([
                obj([
                  ("id", v("chosen")),
                  (
                    "source",
                    obj([
                      ("input_format", v("obj")),
                      ("units", v("cm")),
                      (
                        "text",
                        v(
                          "v 0 0 0\nv 1 0 0\nv 0 1 0\nv 5 0 0\nv 6 0 0\nv 5 1 0\no first\nf 1 2 3\no chosen\nf 4 5 6\n",
                        ),
                      ),
                      ("part_ids", sequence([v("object-2")])),
                    ]),
                  ),
                  (
                    "transform",
                    obj([("translation_mm", sequence([v(7), v(8), v(9)]))]),
                  ),
                ]),
              ]),
            ),
          ])
          let r : V = invoke(inspect.val, [layout, v("chosen")])
          let use_value : V = lookup(
            prop(lookup(prop(r, "defects"), v(0)), "uses"),
            v(0),
          )
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(use_value, "source_locator"), "face_index"),
            v(1),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(use_value, "source_locator"), "line"),
            v(10),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [prop(use_value, "local_vertex_indices"), sequence([v(0), v(1)])],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(prop(use_value, "source_locator"), "vertex_indices"),
              sequence([v(3), v(4)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(prop(use_value, "source_locator"), "obj_vertex_numbers"),
              sequence([v(4), v(5)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(lookup(prop(r, "defects"), v(0)), "coordinates_mm"),
              sequence([
                sequence([v(57), v(8), v(9)]),
                sequence([v(67), v(8), v(9)]),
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
      invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
        v(
          "non-OBJ observations explicitly withhold original face mapping, and source-only changes change binding",
        ),
        v(fn() -> V {
          let layout : V = obj([
            ("contract_id", v("moonmold.reference-layout.v1")),
            ("name", v("stl")),
            (
              "instances",
              sequence([
                obj([
                  ("id", v("part")),
                  (
                    "source",
                    obj([
                      ("input_format", v("stl")),
                      ("units", v("mm")),
                      (
                        "text",
                        v(
                          "solid test\nfacet normal 0 0 1\nouter loop\nvertex 0 0 0\nvertex 1 0 0\nvertex 0 1 0\nendloop\nendfacet\nendsolid test\n",
                        ),
                      ),
                    ]),
                  ),
                ]),
              ]),
            ),
          ])
          let r : V = invoke(inspect.val, [layout, v("part")])
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(
                lookup(prop(lookup(prop(r, "defects"), v(0)), "uses"), v(0)),
                "source_locator",
              ),
              "kind",
            ),
            v("retained-triangulation-only"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(prop(r, "exports"), "svg"),
            make(global_value("RegExp"), [
              v("original face mapping unavailable"),
              v(""),
            ]),
          ])
          |> ignore
          let next : V = invoke(global_value("structuredClone"), [fixture.val])
          let a : V = invoke(inspect.val, [next])
          put(
            prop(lookup(prop(next, "instances"), v(2)), "source"),
            "text",
            combine(
              prop(
                prop(lookup(prop(next, "instances"), v(2)), "source"),
                "text",
              ),
              v("# source revision\n"),
            ),
          )
          |> ignore
          let b : V = invoke(inspect.val, [next])
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "notEqual",
            [prop(a, "source_sha256"), prop(b, "source_sha256")],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "notEqual",
            [prop(a, "layout_sha256"), prop(b, "layout_sha256")],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(a, "geometry_sha256"),
            prop(b, "geometry_sha256"),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
        v(
          "unknown selections, arbitrary fields and defect overflow fail explicitly rather than silently truncating",
        ),
        v(fn() -> V {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V {
              return invoke(inspect.val, [fixture.val, v("missing")])
            }),
            make(global_value("RegExp"), [
              v("existing retained instance"),
              v(""),
            ]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(
                  prop(api_bindings, "dependency_3"),
                  "locateReferenceDefects",
                ),
                [
                  obj([
                    ("layout", fixture.val),
                    ("instance_id", v("open-panel")),
                    ("repair", v(true)),
                  ]),
                ],
              )
            }),
            make(global_value("RegExp"), [v("only layout"), v("")]),
          ])
          |> ignore
          let text : V = call(
            call(global_value("Array"), "from", [
              obj([("length", v(86))]),
              v(fn(__value : V, i : V) -> V {
                return v(
                  "v " +
                  string(v(number(i) * 3.0)) +
                  " 0 0\nv " +
                  string(combine(v(number(i) * 3.0), v(1))) +
                  " 0 0\nv " +
                  string(v(number(i) * 3.0)) +
                  " 1 0\nf " +
                  string(combine(v(number(i) * 3.0), v(1))) +
                  " " +
                  string(combine(v(number(i) * 3.0), v(2))) +
                  " " +
                  string(combine(v(number(i) * 3.0), v(3))) +
                  "\n",
                )
              }),
            ]),
            "join",
            [v("")],
          )
          let layout : V = obj([
            ("contract_id", v("moonmold.reference-layout.v1")),
            ("name", v("limit")),
            (
              "instances",
              sequence([
                obj([
                  ("id", v("part")),
                  (
                    "source",
                    obj([
                      ("input_format", v("obj")),
                      ("units", v("mm")),
                      ("text", text),
                    ]),
                  ),
                ]),
              ]),
            ),
          ])
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V { return invoke(inspect.val, [layout, v("part")]) }),
            make(global_value("RegExp"), [v("256 defect edges"), v("")]),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    obj([])
  })
}
