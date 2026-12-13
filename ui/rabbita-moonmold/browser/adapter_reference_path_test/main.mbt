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
  string,
  number,
  combine,
  obj,
  merge,
  sequence,
  entries,
  default_value,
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
let near : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  seed.val = obj([
    ("contract_id", v("moonmold.reference-layout.v1")),
    ("name", v("ordered-review")),
    (
      "instances",
      sequence([
        obj([
          ("id", v("panel")),
          (
            "source",
            obj([
              ("input_format", v("obj")),
              ("units", v("mm")),
              ("name", v("path-points")),
              (
                "text",
                v(
                  "v 0 0 0\nv 3 0 0\nv 3 4 0\nv 0 4 0\nv 0 4 12\nv 0 0 12\nf 1 2 3 4\n",
                ),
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
          ("transform", obj([("translation_mm", sequence([v(0), v(0), v(5)]))])),
        ]),
      ]),
    ),
  ])
  ep.val = v(fn(vertex_index : V, arg_1 : V) -> V {
    let instance_id : V = default_value(arg_1, () => v("panel"))
    return obj([("instance_id", instance_id), ("vertex_index", vertex_index)])
  })
  request.val = v(fn(arg_0 : V, arg_1 : V, arg_2 : V) -> V {
    let layout : V = default_value(arg_0, () => seed.val)
    let endpoints : V = default_value(arg_1, () => {
      call(sequence([v(0), v(1), v(2), v(3)]), "map", [
        v(fn(i : V) -> V { return invoke(ep.val, [i]) }),
      ])
    })
    let closed : V = default_value(arg_2, () => v(false))
    let composed : V = invoke(
      prop(prop(api_bindings, "dependency_6"), "composeReferenceLayout"),
      [layout],
    )
    return obj([
      ("layout", invoke(global_value("structuredClone"), [layout])),
      ("endpoints", endpoints),
      ("closed", closed),
      ("expected_layout_sha256", prop(composed, "layout_sha256")),
      ("expected_geometry_sha256", prop(composed, "geometry_sha256")),
    ])
  })
  near.val = v(fn(a : V, b : V) -> V {
    return call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
      v(
        number(call(global_value("Math"), "abs", [v(number(a) - number(b))])) <
        1.0e-9,
      ),
      v(string(a) + " != " + string(b)),
    ])
  })
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "three, four and five segments preserve order, literal lengths and cumulative totals without mutation",
    ),
    v(fn() -> V {
      for
        element_1387 in entries(
          sequence([
            sequence([
              sequence([v(0), v(1), v(2), v(3)]),
              sequence([v(3), v(4), v(3)]),
              sequence([v(3), v(7), v(10)]),
            ]),
            sequence([
              sequence([v(0), v(1), v(2), v(3), v(4)]),
              sequence([v(3), v(4), v(3), v(12)]),
              sequence([v(3), v(7), v(10), v(22)]),
            ]),
            sequence([
              sequence([v(0), v(1), v(2), v(3), v(4), v(5)]),
              sequence([v(3), v(4), v(3), v(12), v(4)]),
              sequence([v(3), v(7), v(10), v(22), v(26)]),
            ]),
          ]),
        ) {
        let group_1387 : V = element_1387
        let indices : V = opt(group_1387, "0")
        let lengths : V = opt(group_1387, "1")
        let cumulative : V = opt(group_1387, "2")
        let input : V = invoke(request.val, [
          seed.val,
          call(indices, "map", [
            v(fn(i : V) -> V { return invoke(ep.val, [i]) }),
          ]),
        ])
        let before : V = invoke(global_value("structuredClone"), [input])
        let report : V = invoke(
          prop(prop(api_bindings, "dependency_5"), "measureReferencePath"),
          [input],
        )
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          input, before,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(report, "segment_count"),
          prop(lengths, "length"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(report, "endpoint_count"),
          prop(indices, "length"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          call(prop(report, "endpoints"), "map", [
            v(fn(e : V) -> V { return prop(e, "vertex_index") }),
          ]),
          indices,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          call(prop(report, "segments"), "map", [
            v(fn(s : V) -> V { return prop(s, "length_mm") }),
          ]),
          lengths,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          call(prop(report, "segments"), "map", [
            v(fn(s : V) -> V { return prop(s, "cumulative_length_mm") }),
          ]),
          cumulative,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(report, "total_length_mm"),
          call(cumulative, "at", [v(-1.0)]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          call(prop(report, "segments"), "map", [
            v(fn(s : V) -> V {
              return sequence([
                prop(s, "index"),
                prop(s, "from_endpoint_index"),
                prop(s, "to_endpoint_index"),
                prop(s, "closing"),
              ])
            }),
          ]),
          call(lengths, "map", [
            v(fn(__value : V, i : V) -> V {
              return sequence([i, i, combine(i, v(1)), v(false)])
            }),
          ]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(report, "physical_authority"),
          v(false),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
          prop(report, "qualification"),
          make(global_value("RegExp"), [v("Not a surface or geodesic"), v("")]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(report, "units"),
          v("mm"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          call(global_value("JSON"), "parse", [
            call(global_value("JSON"), "stringify", [report]),
          ]),
          report,
        ])
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "optional closure, arbitrary order, repeated selectors and coincident points remain explicit",
    ),
    v(fn() -> V {
      let open_value : V = invoke(request.val, [])
      call(global_value("Reflect"), "deleteProperty", [open_value, v("closed")])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(
          invoke(
            prop(prop(api_bindings, "dependency_5"), "measureReferencePath"),
            [open_value],
          ),
          "closed",
        ),
        v(false),
      ])
      |> ignore
      let closed : V = invoke(
        prop(prop(api_bindings, "dependency_5"), "measureReferencePath"),
        [
          invoke(request.val, [
            seed.val,
            call(sequence([v(0), v(1), v(2), v(3)]), "map", [
              v(fn(i : V) -> V { return invoke(ep.val, [i]) }),
            ]),
            v(true),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(closed, "total_length_mm"),
        v(14),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        lookup(prop(closed, "segments"), v(3)),
        obj([
          ("index", v(3)),
          ("from_endpoint_index", v(3)),
          ("to_endpoint_index", v(0)),
          ("closing", v(true)),
          ("delta_mm", sequence([v(0), v(-4.0), v(0)])),
          ("length_mm", v(4)),
          ("cumulative_length_mm", v(14)),
        ]),
      ])
      |> ignore
      let reordered : V = invoke(
        prop(prop(api_bindings, "dependency_5"), "measureReferencePath"),
        [
          invoke(request.val, [
            seed.val,
            call(sequence([v(0), v(2), v(1), v(3)]), "map", [
              v(fn(i : V) -> V { return invoke(ep.val, [i]) }),
            ]),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        call(prop(reordered, "segments"), "map", [
          v(fn(s : V) -> V { return prop(s, "length_mm") }),
        ]),
        sequence([v(5), v(4), v(5)]),
      ])
      |> ignore
      let repeated : V = invoke(
        prop(prop(api_bindings, "dependency_5"), "measureReferencePath"),
        [
          invoke(request.val, [
            seed.val,
            call(sequence([v(0), v(0), v(1), v(0)]), "map", [
              v(fn(i : V) -> V { return invoke(ep.val, [i]) }),
            ]),
            v(true),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        call(prop(repeated, "segments"), "map", [
          v(fn(s : V) -> V { return prop(s, "length_mm") }),
        ]),
        sequence([v(0), v(3), v(3), v(0)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        call(prop(repeated, "segments"), "map", [
          v(fn(s : V) -> V { return prop(s, "cumulative_length_mm") }),
        ]),
        sequence([v(0), v(3), v(6), v(6)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(prop(repeated, "endpoints"), "length"),
        v(4),
      ])
      |> ignore
      let zero : V = invoke(
        prop(prop(api_bindings, "dependency_5"), "measureReferencePath"),
        [
          invoke(request.val, [
            seed.val,
            sequence([invoke(ep.val, [v(0)]), invoke(ep.val, [v(0)])]),
            v(true),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(zero, "total_length_mm"),
        v(0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(zero, "segment_count"),
        v(2),
      ])
      |> ignore
      let cross : V = invoke(
        prop(prop(api_bindings, "dependency_5"), "measureReferencePath"),
        [
          invoke(request.val, [
            seed.val,
            sequence([
              invoke(ep.val, [v(0)]),
              invoke(ep.val, [v(0), v("other")]),
              invoke(ep.val, [v(3)]),
            ]),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        call(prop(cross, "endpoints"), "map", [
          v(fn(e : V) -> V { return prop(e, "layout_vertex_index") }),
        ]),
        sequence([v(0), v(6), v(3)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(lookup(prop(cross, "segments"), v(0)), "length_mm"),
        v(5),
      ])
      |> ignore
      invoke(near.val, [
        prop(cross, "total_length_mm"),
        combine(v(5), call(global_value("Math"), "sqrt", [v(41)])),
      ])
      |> ignore
      let max : V = invoke(
        prop(prop(api_bindings, "dependency_5"), "measureReferencePath"),
        [
          invoke(request.val, [
            seed.val,
            call(global_value("Array"), "from", [
              obj([
                (
                  "length",
                  prop(prop(api_bindings, "dependency_5"), "PATH_MAX_ENDPOINTS"),
                ),
              ]),
              v(fn() -> V { return invoke(ep.val, [v(0)]) }),
            ]),
            v(true),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(max, "segment_count"),
        v(64),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "unit conversion, scale, rotation, grounding and translation use true placed coordinates",
    ),
    v(fn() -> V {
      for
        element_3924 in entries(
          sequence([
            sequence([v("mm"), v(1)]),
            sequence([v("cm"), v(10)]),
            sequence([v("m"), v(1000)]),
            sequence([v("in"), v(25.4)]),
          ]),
        ) {
        let group_3924 : V = element_3924
        let units : V = opt(group_3924, "0")
        let factor : V = opt(group_3924, "1")
        let layout : V = invoke(global_value("structuredClone"), [seed.val])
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
            ("rotation_deg", sequence([v(35), v(20), v(91)])),
            ("center_and_ground", v(true)),
            ("translation_mm", sequence([v(100), v(-30.0), v(4)])),
          ]),
        )
        |> ignore
        let report : V = invoke(
          prop(prop(api_bindings, "dependency_5"), "measureReferencePath"),
          [
            invoke(request.val, [
              layout,
              call(sequence([v(0), v(1), v(2), v(3), v(4), v(5)]), "map", [
                v(fn(i : V) -> V { return invoke(ep.val, [i]) }),
              ]),
            ]),
          ],
        )
        invoke(near.val, [
          prop(report, "total_length_mm"),
          v(26.0 * 2.0 * number(factor)),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          prop(lookup(prop(report, "endpoints"), v(4)), "coordinates_mm"),
          lookup(
            prop(
              invoke(
                prop(
                  prop(api_bindings, "dependency_6"),
                  "composeReferenceLayout",
                ),
                [layout],
              ),
              "vertices",
            ),
            v(4),
          ),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          prop(lookup(prop(report, "endpoints"), v(0)), "transform"),
          prop(
            lookup(
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_6"),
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
        ])
        |> ignore
      }
      let layout : V = invoke(global_value("structuredClone"), [seed.val])
      put(
        prop(lookup(prop(layout, "instances"), v(0)), "source"),
        "units",
        v("cm"),
      )
      |> ignore
      put(
        lookup(prop(layout, "instances"), v(0)),
        "transform",
        obj([
          ("scale", v(2)),
          ("rotation_deg", sequence([v(0), v(0), v(90)])),
          ("center_and_ground", v(true)),
          ("translation_mm", sequence([v(100), v(-30.0), v(4)])),
        ]),
      )
      |> ignore
      let report : V = invoke(
        prop(prop(api_bindings, "dependency_5"), "measureReferencePath"),
        [invoke(request.val, [layout])],
      )
      call(
        prop(lookup(prop(report, "endpoints"), v(0)), "coordinates_mm"),
        "forEach",
        [
          v(fn(n : V, i : V) -> V {
            return invoke(near.val, [
              n,
              lookup(sequence([v(140), v(-60.0), v(4)]), i),
            ])
          }),
        ],
      )
      |> ignore
      invoke(near.val, [prop(report, "total_length_mm"), v(200)]) |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "part-selected local order carries original source indices and saved layouts reopen identically",
    ),
    v(fn() -> V {
      promise(() => {
        let layout : V = call(global_value("JSON"), "parse", [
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
        @host.checked(() => {
          put(
            prop(lookup(prop(layout, "instances"), v(0)), "source"),
            "part_ids",
            sequence([v("object-2")]),
          )
        })
        |> ignore
        let input : V = @host.checked(() => {
          invoke(request.val, [
            layout,
            sequence([
              invoke(ep.val, [v(0)]),
              invoke(ep.val, [v(1)]),
              invoke(ep.val, [v(2)]),
              invoke(ep.val, [v(0)]),
            ]),
          ])
        })
        let report : V = @host.checked(() => {
          invoke(
            prop(prop(api_bindings, "dependency_5"), "measureReferencePath"),
            [input],
          )
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(report, "endpoints"), "map", [
                v(fn(e : V) -> V { return prop(e, "source_vertex_index") }),
              ]),
              sequence([v(0), v(1), v(4), v(0)]),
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
                prop(lookup(prop(report, "endpoints"), v(2)), "selection"),
                "part_ids",
              ),
              sequence([v("object-2")]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(lookup(prop(report, "endpoints"), v(2)), "vertex_index"),
            v(2),
          ])
        })
        |> ignore
        let reopened : V = @host.checked(() => {
          call(global_value("JSON"), "parse", [
            prop(
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_6"),
                    "composeReferenceLayout",
                  ),
                  [layout],
                ),
                "exports",
              ),
              "layout",
            ),
          ])
        })
        let saved : V = @host.checked(() => {
          call(global_value("JSON"), "parse", [
            call(global_value("JSON"), "stringify", [report]),
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(
                prop(prop(api_bindings, "dependency_5"), "measureReferencePath"),
                [
                  invoke(request.val, [
                    reopened,
                    call(prop(saved, "endpoints"), "map", [
                      v(fn(arg_0 : V) -> V {
                        let group_5616 : V = arg_0
                        let instance_id : V = prop(group_5616, "instance_id")
                        let vertex_index : V = prop(group_5616, "vertex_index")
                        return obj([
                          ("instance_id", instance_id),
                          ("vertex_index", vertex_index),
                        ])
                      }),
                    ]),
                    prop(saved, "closed"),
                  ]),
                ],
              ),
              report,
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_5"), "measureReferencePath"),
                [
                  invoke(request.val, [
                    layout,
                    sequence([invoke(ep.val, [v(0)]), invoke(ep.val, [v(4)])]),
                  ]),
                ],
              )
            }),
            make(global_value("RegExp"), [v("zero-based"), v("")]),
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
      "strict bounds, invalid indices and stale layout or geometry identities reject without changing input",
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
              obj([("execute", v("shell"))]),
            ]),
            merge([
              obj([]),
              invoke(request.val, []),
              obj([("endpoints", sequence([]))]),
            ]),
            merge([
              obj([]),
              invoke(request.val, []),
              obj([("endpoints", sequence([invoke(ep.val, [v(0)])]))]),
            ]),
            merge([
              obj([]),
              invoke(request.val, []),
              obj([
                (
                  "endpoints",
                  call(global_value("Array"), "from", [
                    obj([("length", v(65))]),
                    v(fn() -> V { return invoke(ep.val, [v(0)]) }),
                  ]),
                ),
              ]),
            ]),
            merge([
              obj([]),
              invoke(request.val, []),
              obj([("endpoints", obj([]))]),
            ]),
            merge([obj([]), invoke(request.val, []), obj([("closed", absent)])]),
            merge([
              obj([]),
              invoke(request.val, []),
              obj([("closed", v("false"))]),
            ]),
            merge([obj([]), invoke(request.val, []), obj([("closed", v(1))])]),
          ]),
        ) {
        call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
          v(fn() -> V {
            return invoke(
              prop(prop(api_bindings, "dependency_5"), "measureReferencePath"),
              [input],
            )
          }),
        ])
        |> ignore
      }
      for
        value in entries(
          sequence([
            invoke(ep.val, [v(-1.0)]),
            invoke(ep.val, [v(6)]),
            invoke(ep.val, [v(0.5)]),
            invoke(ep.val, [v("0")]),
            invoke(ep.val, [
              combine(prop(global_value("Number"), "MAX_SAFE_INTEGER"), v(1)),
            ]),
            invoke(ep.val, [v(0), v("absent")]),
            merge([
              obj([]),
              invoke(ep.val, [v(0)]),
              obj([("triangle_index", v(0))]),
            ]),
            absent,
            sequence([]),
          ]),
        ) {
        call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
          v(fn() -> V {
            return invoke(
              prop(prop(api_bindings, "dependency_5"), "measureReferencePath"),
              [
                merge([
                  obj([]),
                  invoke(request.val, []),
                  obj([("endpoints", sequence([invoke(ep.val, [v(0)]), value]))]),
                ]),
              ],
            )
          }),
        ])
        |> ignore
      }
      for
        key in entries(
          sequence([v("expected_layout_sha256"), v("expected_geometry_sha256")]),
        ) {
        for
          value in entries(
            sequence([undef(), v("wrong"), call(v("0"), "repeat", [v(64)])]),
          ) {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_5"), "measureReferencePath"),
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
                  v("# revised\n"),
                ),
              )
            }),
            v(fn(i : V) -> V {
              return put(
                prop(
                  lookup(prop(prop(i, "layout"), "instances"), v(0)),
                  "source",
                ),
                "text",
                call(
                  prop(
                    prop(
                      lookup(prop(prop(i, "layout"), "instances"), v(0)),
                      "source",
                    ),
                    "text",
                  ),
                  "replace",
                  [v("v 3 0 0"), v("v 6 0 0")],
                ),
              )
            }),
            v(fn(i : V) -> V {
              return put(
                lookup(prop(prop(i, "layout"), "instances"), v(0)),
                "transform",
                obj([("translation_mm", sequence([v(1), v(2), v(3)]))]),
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
            v(fn(i : V) -> V {
              return put(prop(i, "layout"), "name", v("renamed"))
            }),
          ]),
        ) {
        let input : V = invoke(request.val, [])
        invoke(mutate, [input]) |> ignore
        let before : V = invoke(global_value("structuredClone"), [input])
        call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
          v(fn() -> V {
            return invoke(
              prop(prop(api_bindings, "dependency_5"), "measureReferencePath"),
              [input],
            )
          }),
          make(global_value("RegExp"), [v("Stale path"), v("")]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          input, before,
        ])
        |> ignore
      }
      let comment : V = invoke(request.val, [])
      put(
        prop(lookup(prop(prop(comment, "layout"), "instances"), v(0)), "source"),
        "text",
        combine(
          prop(
            prop(
              lookup(prop(prop(comment, "layout"), "instances"), v(0)),
              "source",
            ),
            "text",
          ),
          v("# identity only\n"),
        ),
      )
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(
          invoke(
            prop(prop(api_bindings, "dependency_6"), "composeReferenceLayout"),
            [prop(comment, "layout")],
          ),
          "geometry_sha256",
        ),
        prop(comment, "expected_geometry_sha256"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_5"), "measureReferencePath"),
            [comment],
          )
        }),
        make(global_value("RegExp"), [v("Stale path"), v("")]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "production HTTP route returns exact source-bound observation, strict errors and bounded JSON",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let dir : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
            call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
              invoke(prop(prop(api_bindings, "dependency_3"), "tmpdir"), []),
              v("path-http-"),
            ]),
          ])
        })
        let server : V = @host.checked(() => {
          invoke(
            prop(prop(api_bindings, "dependency_7"), "createOperatorServer"),
            [obj([("workspaceRoot", dir)])],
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
                  dir,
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
            combine(base, v("/api/reference-layout/path")),
            obj([
              ("method", v("POST")),
              ("body", call(global_value("JSON"), "stringify", [body])),
            ]),
          ])
        })
        let response : V = wait(() => {
          invoke(post, [
            invoke(request.val, [
              seed.val,
              call(sequence([v(0), v(1), v(2), v(3), v(4), v(5)]), "map", [
                v(fn(i : V) -> V { return invoke(ep.val, [i]) }),
              ]),
              v(true),
            ]),
          ])
        })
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
            prop(prop(api_bindings, "dependency_5"), "measureReferencePath"),
            [
              invoke(request.val, [
                seed.val,
                call(sequence([v(0), v(1), v(2), v(3), v(4), v(5)]), "map", [
                  v(fn(i : V) -> V { return invoke(ep.val, [i]) }),
                ]),
                v(true),
              ]),
            ],
          ),
        ])
        |> ignore
        for
          body in entries(
            sequence([
              merge([obj([]), invoke(request.val, []), obj([("closed", v(1))])]),
              merge([
                obj([]),
                invoke(request.val, []),
                obj([
                  ("expected_geometry_sha256", call(v("0"), "repeat", [v(64)])),
                ]),
              ]),
              merge([
                obj([]),
                invoke(request.val, []),
                obj([
                  (
                    "endpoints",
                    sequence([invoke(ep.val, [v(0)]), invoke(ep.val, [v(9)])]),
                  ),
                ]),
              ]),
            ]),
          ) {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(wait(() => invoke(post, [body])), "status"),
            v(400),
          ])
          |> ignore
        }
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            wait(() => {
              invoke(global_value("fetch"), [
                combine(base, v("/api/reference-layout/path")),
                obj([("method", v("POST")), ("body", v("{broken"))]),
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
                combine(base, v("/api/reference-layout/path")),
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
            make(global_value("RegExp"), [v("id=\"path-form\""), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            html,
            make(global_value("RegExp"), [
              v("Reopen matching path choices"),
              v(""),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            html,
            make(global_value("RegExp"), [
              v("not a surface\\/geodesic distance"),
              v(""),
            ]),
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
      "maximum selected OBJ part count and endpoint count preserve all provenance within the observation bound",
    ),
    v(fn() -> V {
      let parts : V = v(256)
      let source : V = combine(
        v("v 0 0 0\nv 1 0 0\nv 0 1 0\nf 1 2 3\n"),
        call(
          call(global_value("Array"), "from", [
            obj([("length", v(number(parts) - 1.0))]),
            v(fn(__value : V, i : V) -> V {
              return v("o p" + string(combine(i, v(1))) + "\nf 1 2 3\n")
            }),
          ]),
          "join",
          [v("")],
        ),
      )
      let ids : V = call(global_value("Array"), "from", [
        obj([("length", parts)]),
        v(fn(__value : V, i : V) -> V { return v("object-" + string(i)) }),
      ])
      let layout : V = obj([
        ("contract_id", prop(seed.val, "contract_id")),
        ("name", v("max-parts")),
        (
          "instances",
          sequence([
            obj([
              ("id", v("panel")),
              (
                "source",
                obj([
                  ("input_format", v("obj")),
                  ("units", v("mm")),
                  ("text", source),
                  ("part_ids", ids),
                ]),
              ),
              ("transform", obj([])),
            ]),
          ]),
        ),
      ])
      let endpoints : V = call(global_value("Array"), "from", [
        obj([("length", v(64))]),
        v(fn(__value : V, i : V) -> V {
          return invoke(ep.val, [v(number(i).mod(3.0))])
        }),
      ])
      let report : V = invoke(
        prop(prop(api_bindings, "dependency_5"), "measureReferencePath"),
        [invoke(request.val, [layout, endpoints, v(true)])],
      )
      let bytes : V = call(global_value("Buffer"), "byteLength", [
        combine(
          call(global_value("JSON"), "stringify", [report, absent, v(2)]),
          v("\n"),
        ),
      ])
      call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        v(number(bytes) > 200000.0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        v(
          number(bytes) <=
          number(
            prop(
              prop(api_bindings, "dependency_5"),
              "PATH_MAX_OBSERVATION_BYTES",
            ),
          ),
        ),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(prop(report, "endpoints"), "length"),
        v(64),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(report, "segment_count"),
        v(64),
      ])
      |> ignore
      for endpoint in entries(prop(report, "endpoints")) {
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          prop(prop(endpoint, "selection"), "part_ids"),
          ids,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(endpoint, "source_vertex_index"),
          prop(endpoint, "vertex_index"),
        ])
        |> ignore
      }
      let reopened : V = call(global_value("JSON"), "parse", [
        call(global_value("JSON"), "stringify", [report, absent, v(2)]),
      ])
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        reopened, report,
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        invoke(
          prop(prop(api_bindings, "dependency_5"), "measureReferencePath"),
          [
            invoke(request.val, [
              call(global_value("JSON"), "parse", [
                prop(
                  prop(
                    invoke(
                      prop(
                        prop(api_bindings, "dependency_6"),
                        "composeReferenceLayout",
                      ),
                      [layout],
                    ),
                    "exports",
                  ),
                  "layout",
                ),
              ]),
              endpoints,
              v(true),
            ]),
          ],
        ),
        reopened,
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  obj([])
}
