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
  fallback,
  default_value,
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
let tetra : Ref[V] = Ref(undef())

///|
let near : Ref[V] = Ref(undef())

///|
let length : Ref[V] = Ref(undef())

///|
let cross : Ref[V] = Ref(undef())

///|
let sub : Ref[V] = Ref(undef())

///|
fn example() -> V {
  let layout : V = invoke(global_value("structuredClone"), [fixture.val])
  put(
    lookup(prop(layout, "instances"), v(1)),
    "source",
    obj([
      ("name", v("chosen-tetra")),
      ("input_format", v("obj")),
      ("units", v("cm")),
      ("text", tetra.val),
    ]),
  )
  |> ignore
  put(
    lookup(prop(layout, "instances"), v(1)),
    "transform",
    obj([
      ("scale", v(1.7)),
      ("rotation_deg", sequence([v(34), v(-57.0), v(113)])),
      ("center_and_ground", v(true)),
      ("translation_mm", sequence([v(21), v(-11.0), v(47)])),
    ]),
  )
  |> ignore
  return layout
}

///|
fn request(arg_0 : V, arg_1 : V) -> V {
  let layout : V = default_value(arg_0, () => example())
  let extra : V = default_value(arg_1, () => obj([]))
  let before : V = invoke(
    prop(prop(api_bindings, "dependency_5"), "composeReferenceLayout"),
    [layout],
  )
  return merge([
    obj([
      ("layout", layout),
      ("instance_id", prop(lookup(prop(layout, "instances"), v(1)), "id")),
      ("triangle_index", v(0)),
      ("height_mm", v(7)),
      ("expected_layout_sha256", prop(before, "layout_sha256")),
      ("expected_geometry_sha256", prop(before, "geometry_sha256")),
    ]),
    extra,
    obj([]),
  ])
}

///|
fn verify(layout : V, triangle : V, height : V) -> V {
  let original : V = call(global_value("JSON"), "stringify", [layout])
  let before : V = invoke(
    prop(prop(api_bindings, "dependency_5"), "composeReferenceLayout"),
    [layout],
  )
  let next : V = invoke(
    prop(prop(api_bindings, "dependency_6"), "placeReferenceFace"),
    [
      request(
        layout,
        obj([("triangle_index", triangle), ("height_mm", height)]),
      ),
    ],
  )
  let part : V = lookup(prop(before, "parts"), v(1))
  let indices : V = lookup(
    prop(before, "triangles"),
    combine(prop(prop(part, "triangle_range"), "start"), triangle),
  )
  let group_1830 : V = call(indices, "map", [
    v(fn(i : V) -> V { return lookup(prop(next, "vertices"), i) }),
  ])
  let a : V = opt(group_1830, "0")
  let b : V = opt(group_1830, "1")
  let c : V = opt(group_1830, "2")
  let old : V = call(indices, "map", [
    v(fn(i : V) -> V { return lookup(prop(before, "vertices"), i) }),
  ])
  invoke(near.val, [
    a,
    sequence([
      lookup(lookup(old, v(0)), v(0)),
      lookup(lookup(old, v(0)), v(1)),
      height,
    ]),
  ])
  |> ignore
  invoke(near.val, [
    sequence([lookup(a, v(2)), lookup(b, v(2)), lookup(c, v(2))]),
    sequence([height, height, height]),
  ])
  |> ignore
  invoke(near.val, [sequence([lookup(b, v(1))]), sequence([lookup(a, v(1))])])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
    v(number(lookup(b, v(0))) > number(lookup(a, v(0)))),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
    v(
      number(
        lookup(
          invoke(cross.val, [invoke(sub.val, [b, a]), invoke(sub.val, [c, a])]),
          v(2),
        ),
      ) >
      0.0,
    ),
  ])
  |> ignore
  for i = prop(prop(part, "vertex_range"), "start")
      truthy(
       v(
         number(i) <
         number(
           combine(
             prop(prop(part, "vertex_range"), "start"),
             prop(prop(part, "vertex_range"), "count"),
           ),
         ),
       ),
     )
      i = v(number(i) + 1.0) {
    invoke(near.val, [
      sequence([invoke(length.val, [lookup(prop(next, "vertices"), i), a])]),
      sequence([
        invoke(length.val, [
          lookup(prop(before, "vertices"), i),
          lookup(old, v(0)),
        ]),
      ]),
    ])
    |> ignore
    let expected : V = call(
      prop(prop(next, "face_placement"), "world_to_face_rotation"),
      "map",
      [
        v(fn(axis : V, k : V) -> V {
          return combine(
            lookup(
              sequence([
                lookup(lookup(old, v(0)), v(0)),
                lookup(lookup(old, v(0)), v(1)),
                height,
              ]),
              k,
            ),
            call(axis, "reduce", [
              v(fn(v_value : V, n : V, j : V) -> V {
                return combine(
                  v_value,
                  v(
                    number(n) *
                    (
                      number(lookup(lookup(prop(before, "vertices"), i), j)) -
                      number(lookup(lookup(old, v(0)), j))
                    ),
                  ),
                )
              }),
              v(0),
            ]),
          )
        }),
      ],
    )
    invoke(near.val, [lookup(prop(next, "vertices"), i), expected]) |> ignore
  }
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    call(global_value("JSON"), "stringify", [layout]),
    original,
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
    prop(lookup(prop(prop(next, "layout"), "instances"), v(1)), "source"),
    prop(lookup(prop(prop(before, "layout"), "instances"), v(1)), "source"),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    prop(
      prop(lookup(prop(prop(next, "layout"), "instances"), v(1)), "transform"),
      "scale",
    ),
    prop(
      prop(lookup(prop(prop(before, "layout"), "instances"), v(1)), "transform"),
      "scale",
    ),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    prop(
      prop(lookup(prop(prop(next, "layout"), "instances"), v(1)), "transform"),
      "center_and_ground",
    ),
    prop(
      prop(lookup(prop(prop(before, "layout"), "instances"), v(1)), "transform"),
      "center_and_ground",
    ),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
    call(prop(prop(next, "layout"), "instances"), "filter", [
      v(fn(__value : V, i : V) -> V { return v(!same(i, v(1))) }),
    ]),
    call(prop(prop(before, "layout"), "instances"), "filter", [
      v(fn(__value : V, i : V) -> V { return v(!same(i, v(1))) }),
    ]),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
    call(prop(next, "parts"), "filter", [
      v(fn(__value : V, i : V) -> V { return v(!same(i, v(1))) }),
    ]),
    call(prop(before, "parts"), "filter", [
      v(fn(__value : V, i : V) -> V { return v(!same(i, v(1))) }),
    ]),
  ])
  |> ignore
  for i = v(0)
      truthy(v(number(i) < scalar(prop(before, "vertices"), "length")))
      i = v(number(i) + 1.0) {
    if truthy(
        fallback(
          v(number(i) < number(prop(prop(part, "vertex_range"), "start"))),
          () => {
            v(
              number(i) >=
              number(
                combine(
                  prop(prop(part, "vertex_range"), "start"),
                  prop(prop(part, "vertex_range"), "count"),
                ),
              ),
            )
          },
        ),
      ) {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        lookup(prop(next, "vertices"), i),
        lookup(prop(before, "vertices"), i),
      ])
      |> ignore
    }
  }
  call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
    prop(next, "triangles"),
    prop(before, "triangles"),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    prop(prop(next, "face_placement"), "physical_authority"),
    v(false),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    prop(next, "physical_authority"),
    v(false),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
    prop(prop(next, "face_placement"), "vertex_indices"),
    call(indices, "map", [
      v(fn(i : V) -> V {
        return v(number(i) - number(prop(prop(part, "vertex_range"), "start")))
      }),
    ]),
  ])
  |> ignore
  let reopened : V = invoke(
    prop(prop(api_bindings, "dependency_5"), "composeReferenceLayout"),
    [
      call(global_value("JSON"), "parse", [
        prop(prop(next, "exports"), "layout"),
      ]),
    ],
  )
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    prop(reopened, "layout_sha256"),
    prop(next, "layout_sha256"),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    prop(reopened, "geometry_sha256"),
    prop(next, "geometry_sha256"),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    prop(prop(reopened, "exports"), "obj"),
    prop(prop(next, "exports"), "obj"),
  ])
  |> ignore
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    prop(prop(reopened, "exports"), "stl"),
    prop(prop(next, "exports"), "stl"),
  ])
  |> ignore
  return next
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    fixture.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          make(global_value("URL"), [
            v("../fixtures/reference-layout.json"),
            prop(prop(api_bindings, "meta"), "url"),
          ]),
          v("utf8"),
        ])
      }),
    ])
    tetra.val = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
        make(global_value("URL"), [
          v("../fixtures/reference-tetrahedron.obj"),
          prop(prop(api_bindings, "meta"), "url"),
        ]),
        v("utf8"),
      ])
    })
    near.val = v(fn(a : V, b : V, arg_2 : V) -> V {
      let tolerance : V = default_value(arg_2, () => v(1.0e-8))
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
                ) <=
                number(tolerance),
              ),
              v(string(a) + " != " + string(b)),
            ],
          )
        }),
      ])
    })
    length.val = v(fn(a : V, b : V) -> V {
      return call(
        global_value("Math"),
        "hypot",
        spread([
          v(
            call(global_value("Array"), "from", [
              call(a, "map", [
                v(fn(n : V, i : V) -> V {
                  return v(number(n) - number(lookup(b, i)))
                }),
              ]),
            ]),
          ),
        ]).cast(),
      )
    })
    cross.val = v(fn(a : V, b : V) -> V {
      return sequence([
        v(
          number(lookup(a, v(1))) * number(lookup(b, v(2))) -
          number(lookup(a, v(2))) * number(lookup(b, v(1))),
        ),
        v(
          number(lookup(a, v(2))) * number(lookup(b, v(0))) -
          number(lookup(a, v(0))) * number(lookup(b, v(2))),
        ),
        v(
          number(lookup(a, v(0))) * number(lookup(b, v(1))) -
          number(lookup(a, v(1))) * number(lookup(b, v(0))),
        ),
      ])
    })
    sub.val = v(fn(a : V, b : V) -> V {
      return call(a, "map", [
        v(fn(n : V, i : V) -> V { return v(number(n) - number(lookup(b, i))) }),
      ])
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "all picked faces flatten rigidly from current placements, preserving winding, anchors, other instances and editable round trips",
        ),
        v(fn() -> V {
          for ground in entries(sequence([v(false), v(true)])) {
            for
              rotation in entries(
                sequence([
                  sequence([v(34), v(-57.0), v(113)]),
                  sequence([v(0), v(90), v(17)]),
                  sequence([v(28), v(-90.0), v(63)]),
                  sequence([v(3), v(89.999999999), v(141)]),
                  sequence([v(360), v(720), v(-360.0)]),
                ]),
              ) {
              let layout : V = example()
              put(
                prop(lookup(prop(layout, "instances"), v(1)), "transform"),
                "center_and_ground",
                ground,
              )
              |> ignore
              put(
                prop(lookup(prop(layout, "instances"), v(1)), "transform"),
                "rotation_deg",
                rotation,
              )
              |> ignore
              let count : V = prop(
                prop(
                  lookup(
                    prop(
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_5"),
                          "composeReferenceLayout",
                        ),
                        [layout],
                      ),
                      "parts",
                    ),
                    v(1),
                  ),
                  "triangle_range",
                ),
                "count",
              )
              for triangle = v(0)
                  truthy(v(number(triangle) < number(count)))
                  triangle = v(number(triangle) + 1.0) {
                verify(
                  layout,
                  triangle,
                  if truthy(v(number(triangle).mod(2.0))) {
                    v(-22.0)
                  } else {
                    v(7)
                  },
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
          "binary, selected OBJ parts and GLB nodes retain exact source fields and scale",
        ),
        v(fn() -> V {
          promise(() => {
            let layouts : V = sequence([
              v("reference-binary-ply.layout.json"),
              v("reference-ply-layout.json"),
              v("reference-arrangement.layout.json"),
            ])
            for file in entries(layouts) {
              let input : V = call(global_value("JSON"), "parse", [
                wait(() => {
                  invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                    make(global_value("URL"), [
                      combine(v("../fixtures/"), file),
                      prop(prop(api_bindings, "meta"), "url"),
                    ]),
                    v("utf8"),
                  ])
                }),
              ])
              for source_item in entries(prop(input, "instances")) {
                let layout : V = @host.checked(() => example())
                @host.checked(() => {
                  put(
                    lookup(prop(layout, "instances"), v(1)),
                    "source",
                    prop(source_item, "source"),
                  )
                })
                |> ignore
                @host.checked(() => verify(layout, v(0), v(3))) |> ignore
              }
            }
            for
              element_4851 in entries(
                sequence([
                  sequence([v("reference-tetrahedron-binary.stl"), v("stl")]),
                  sequence([v("reference-scene.glb"), v("glb")]),
                ]),
              ) {
              let group_4851 : V = element_4851
              let file : V = opt(group_4851, "0")
              let format : V = opt(group_4851, "1")
              let layout : V = @host.checked(() => example())
              put(
                lookup(prop(layout, "instances"), v(1)),
                "source",
                obj([
                  ("input_format", format),
                  ("name", v("binary")),
                  ("units", v("mm")),
                  (
                    "data_base64",
                    call(
                      wait(() => {
                        invoke(
                          prop(prop(api_bindings, "dependency_2"), "readFile"),
                          [
                            make(global_value("URL"), [
                              combine(v("../fixtures/"), file),
                              prop(prop(api_bindings, "meta"), "url"),
                            ]),
                          ],
                        )
                      }),
                      "toString",
                      [v("base64")],
                    ),
                  ),
                ]),
              )
              |> ignore
              if truthy(v(same(format, v("glb")))) {
                @host.checked(() => {
                  put(
                    prop(lookup(prop(layout, "instances"), v(1)), "source"),
                    "units",
                    v("m"),
                  )
                })
                |> ignore
                @host.checked(() => {
                  put(
                    prop(lookup(prop(layout, "instances"), v(1)), "source"),
                    "node_ids",
                    sequence([v(2)]),
                  )
                })
                |> ignore
              }
              @host.checked(() => verify(layout, v(0), v(0))) |> ignore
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
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "triangle on a negative normal flips right-handed, tiny well-resolved geometry works, repeated placement stays flat",
        ),
        v(fn() -> V {
          let layout : V = example()
          put(
            lookup(prop(layout, "instances"), v(1)),
            "source",
            obj([
              ("input_format", v("obj")),
              ("units", v("mm")),
              ("name", v("negative")),
              (
                "text",
                v("v 2 3 8\nv 2 5 8\nv 5 3 8\nv 4 4 10\nf 1 2 3\nf 1 4 2\n"),
              ),
            ]),
          )
          |> ignore
          let first : V = verify(layout, v(0), v(0))
          verify(prop(first, "layout"), v(0), v(0)) |> ignore
          put(
            prop(lookup(prop(layout, "instances"), v(1)), "source"),
            "text",
            v("v 0 0 0\nv 0.00001 0 0\nv 0 0.00001 0\nf 1 2 3\n"),
          )
          |> ignore
          put(lookup(prop(layout, "instances"), v(1)), "transform", obj([]))
          |> ignore
          verify(layout, v(0), v(0)) |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "rejects stale selection, malformed semantic requests, near-collinearity and unresolved tiny edges",
        ),
        v(fn() -> V {
          for
            extra in entries(
              sequence([
                obj([("triangle_index", v(-1.0))]),
                obj([("triangle_index", v(0.1))]),
                obj([("triangle_index", v("0"))]),
                obj([("triangle_index", v(999))]),
                obj([("height_mm", global_value("Infinity"))]),
                obj([("height_mm", global_value("NaN"))]),
                obj([("height_mm", v("0"))]),
                obj([("height_mm", v(10000000000.0))]),
                obj([("instance_id", v("absent"))]),
                obj([("expected_layout_sha256", v("old"))]),
                obj([("expected_geometry_sha256", v("old"))]),
                obj([("script", v("x"))]),
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_6"),
                      "placeReferenceFace",
                    ),
                    [request(example(), extra)],
                  )
                }),
              ],
            )
            |> ignore
          }
          for
            input in entries(
              sequence([
                absent,
                sequence([]),
                obj([]),
                request(undef(), undef()),
              ]),
            ) {
            if truthy(opt(input, "layout")) {
              call(global_value("Reflect"), "deleteProperty", [
                input,
                v("height_mm"),
              ])
              |> ignore
            }
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_6"),
                      "placeReferenceFace",
                    ),
                    [input],
                  )
                }),
              ],
            )
            |> ignore
          }
          let thin : V = example()
          put(
            lookup(prop(thin, "instances"), v(1)),
            "source",
            obj([
              ("input_format", v("obj")),
              ("units", v("mm")),
              ("name", v("thin")),
              ("text", v("v 0 0 0\nv 1 0 0\nv 1 0.000000000001 0\nf 1 2 3\n")),
            ]),
          )
          |> ignore
          put(lookup(prop(thin, "instances"), v(1)), "transform", obj([]))
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_6"), "placeReferenceFace"),
                [request(thin, undef())],
              )
            }),
            make(global_value("RegExp"), [v("nearly collinear"), v("")]),
          ])
          |> ignore
          put(
            prop(lookup(prop(thin, "instances"), v(1)), "source"),
            "text",
            v("v 0 0 0\nv 0.0000001 0 0\nv 0 0.0000001 0\nf 1 2 3\n"),
          )
          |> ignore
          put(
            lookup(prop(thin, "instances"), v(1)),
            "transform",
            obj([
              ("translation_mm", sequence([v(100000000), v(100000000), v(0)])),
            ]),
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_6"), "placeReferenceFace"),
                [request(thin, undef())],
              )
            }),
            make(global_value("RegExp"), [v("coordinate precision"), v("")]),
          ])
          |> ignore
          put(
            prop(lookup(prop(thin, "instances"), v(1)), "source"),
            "text",
            v("v 0 0 0\nv 1 0 0\nv 2 0 0\nf 1 2 3\n"),
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V { return request(thin, undef()) }),
            make(global_value("RegExp"), [v("degenerate"), v("")]),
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
          "height can cross the full supported coordinate interval without a spurious delta bound",
        ),
        v(fn() -> V {
          let layout : V = example()
          put(
            lookup(prop(layout, "instances"), v(1)),
            "source",
            obj([
              ("input_format", v("obj")),
              ("units", v("mm")),
              ("name", v("far")),
              ("text", v("v 0 0 0\nv 1 0 0\nv 0 1 0\nf 1 2 3\n")),
            ]),
          )
          |> ignore
          put(
            lookup(prop(layout, "instances"), v(1)),
            "transform",
            obj([("translation_mm", sequence([v(0), v(0), v(-900000000.0)]))]),
          )
          |> ignore
          let next : V = invoke(
            prop(prop(api_bindings, "dependency_6"), "placeReferenceFace"),
            [request(layout, obj([("height_mm", v(900000000))]))],
          )
          invoke(near.val, [
            call(
              prop(prop(next, "face_placement"), "after_vertices_mm"),
              "map",
              [v(fn(p : V) -> V { return lookup(p, v(2)) })],
            ),
            sequence([v(900000000), v(900000000), v(900000000)]),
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
          "real HTTP route validates requests and serves the connected workflow without provider execution",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let root : V = @host.checked(() => {
              fallback(
                prop(
                  prop(global_value("process"), "env"),
                  "MOONMOLD_TEST_OUTPUT_ROOT",
                ),
                () => {
                  call(
                    prop(prop(api_bindings, "dependency_3"), "default"),
                    "tmpdir",
                    [],
                  )
                },
              )
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "mkdir"), [
                root,
                obj([("recursive", v(true))]),
              ])
            })
            |> ignore
            let workspace : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_4"), "default"),
                  "join",
                  [root, v("face-placement-http-")],
                ),
              ])
            })
            let server : V = @host.checked(() => {
              invoke(
                prop(prop(api_bindings, "dependency_7"), "createOperatorServer"),
                [obj([("workspaceRoot", workspace)])],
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
            let post : V = v(fn(input : V) -> V {
              return invoke(global_value("fetch"), [
                combine(base, v("/api/reference-layout/place-face")),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  ("body", call(global_value("JSON"), "stringify", [input])),
                ]),
              ])
            })
            let valid : V = wait(() => invoke(post, [request(undef(), undef())]))
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(valid, "status"), v(200)],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                wait(() => call(valid, "json", [])),
                invoke(
                  prop(prop(api_bindings, "dependency_6"), "placeReferenceFace"),
                  [request(undef(), undef())],
                ),
              ],
            )
            |> ignore
            for
              extra in entries(
                sequence([
                  obj([("expected_layout_sha256", v("stale"))]),
                  obj([("triangle_index", v(999))]),
                  obj([("height_mm", v("1"))]),
                  obj([("command", v("print"))]),
                ]),
              ) {
              let response : V = wait(() => {
                invoke(post, [request(example(), extra)])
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
                "match",
                [
                  prop(wait(() => call(response, "json", [])), "message"),
                  make(global_value("RegExp"), [
                    v("current|triangle|height|exactly"),
                    v(""),
                  ]),
                ],
              )
              |> ignore
            }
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
                    v("Lay a picked face flat"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  html,
                  make(global_value("RegExp"), [
                    v("\\/api\\/reference-layout\\/place-face"),
                    v(""),
                  ]),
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
    obj([])
  })
}
