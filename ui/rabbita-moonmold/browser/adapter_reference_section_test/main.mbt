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
  without,
  merge,
  sequence,
  entries,
  spread,
  coalesce,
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
let cube : Ref[V] = Ref(undef())

///|
let tetra : Ref[V] = Ref(undef())

///|
let slice : Ref[V] = Ref(undef())

///|
let near : Ref[V] = Ref(undef())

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
      (
        "text",
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
            invoke(fixture.val, [v("reference-section-cube.obj")]),
            v("utf8"),
          ])
        }),
      ),
      ("units", v("mm")),
      ("name", v("cube")),
    ])
    tetra.val = obj([
      (
        "text",
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
            invoke(fixture.val, [v("reference-tetrahedron.obj")]),
            v("utf8"),
          ])
        }),
      ),
      ("units", v("cm")),
    ])
    slice.val = v(fn(input : V, arg_1 : V, arg_2 : V) -> V {
      let axis : V = default_value(arg_1, () => v("z"))
      let position_mm : V = default_value(arg_2, () => v(10))
      return invoke(
        prop(prop(api_bindings, "dependency_8"), "sectionReferenceMesh"),
        [
          merge([
            obj([]),
            input,
            obj([
              ("section", obj([("axis", axis), ("position_mm", position_mm)])),
            ]),
          ]),
        ],
      )
    })
    near.val = v(fn(actual : V, expected : V, arg_2 : V) -> V {
      let tolerance : V = default_value(arg_2, () => v(1.0e-9))
      return call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        v(
          number(
            call(global_value("Math"), "abs", [
              v(number(actual) - number(expected)),
            ]),
          ) <
          number(tolerance),
        ),
        v(string(actual) + " != " + string(expected)),
      ])
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_7"), "default"), [
        v(
          "cube midpoint along every axis has 8 finite segments, 20×20 mm bounds and 80 mm length sum",
        ),
        v(fn() -> V {
          for axis in entries(sequence([v("x"), v("y"), v("z")])) {
            let result_value : V = invoke(slice.val, [cube.val, axis])
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(result_value, "segment_count"),
              v(8),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(result_value, "point_contact_count"),
              v(0),
            ])
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(result_value, "bounds_uv_mm"),
                obj([
                  ("min", sequence([v(0), v(0)])),
                  ("max", sequence([v(20), v(20)])),
                  ("size", sequence([v(20), v(20)])),
                ]),
              ],
            )
            |> ignore
            invoke(near.val, [
              prop(result_value, "segment_length_sum_mm"),
              v(80),
            ])
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(prop(result_value, "plane"), "projected_axes"),
                call(sequence([v("x"), v("y"), v("z")]), "filter", [
                  v(fn(n : V) -> V { return v(!same(n, axis)) }),
                ]),
              ],
            )
            |> ignore
            for line in entries(prop(result_value, "segments")) {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  lookup(
                    prop(line, "start_mm"),
                    call(sequence([v("x"), v("y"), v("z")]), "indexOf", [axis]),
                  ),
                  v(10),
                ],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  lookup(
                    prop(line, "end_mm"),
                    call(sequence([v("x"), v("y"), v("z")]), "indexOf", [axis]),
                  ),
                  v(10),
                ],
              )
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(line, "triangle_ids"), "length"), v(1)],
              )
              |> ignore
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                v(number(prop(line, "length_mm")) > 0.0),
              ])
              |> ignore
            }
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(result_value, "physical_authority"),
              v(false),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
              prop(result_value, "qualification"),
              make(global_value("RegExp"), [v("No closed contour"), v("")]),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(prop(result_value, "diagnostics"), "coplanar_triangles"),
              v(0),
            ])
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
          "tetrahedron gives the known triangle, outside planes are empty, and apex is a point contact",
        ),
        v(fn() -> V {
          let middle : V = invoke(slice.val, [tetra.val, v("z"), v(20)])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(middle, "segment_count"),
            v(3),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(middle, "bounds_uv_mm"),
              obj([
                ("min", sequence([v(0), v(0)])),
                ("max", sequence([v(10), v(15)])),
                ("size", sequence([v(10), v(15)])),
              ]),
            ],
          )
          |> ignore
          invoke(near.val, [
            prop(middle, "segment_length_sum_mm"),
            combine(v(25), call(global_value("Math"), "hypot", [v(10), v(15)])),
          ])
          |> ignore
          for position in entries(sequence([v(-1.0), v(41)])) {
            let result_value : V = invoke(slice.val, [
              tetra.val,
              v("z"),
              position,
            ])
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(result_value, "status"),
              v("empty"),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(result_value, "segment_count"),
              v(0),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(result_value, "bounds_uv_mm"),
              absent,
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
              prop(prop(result_value, "exports"), "svg"),
              make(global_value("RegExp"), [
                v("No triangle intersection"),
                v(""),
              ]),
            ])
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                call(
                  call(prop(prop(result_value, "exports"), "csv"), "trim", []),
                  "split",
                  [v("\r\n")],
                ),
                "length",
              ),
              v(2),
            ])
            |> ignore
          }
          let apex : V = invoke(slice.val, [tetra.val, v("z"), v(40)])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(apex, "status"),
            v("point-contact"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(apex, "segment_count"),
            v(0),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(apex, "point_contact_count"),
            v(1),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(lookup(prop(apex, "point_contacts"), v(0)), "point_mm"),
              sequence([v(0), v(0), v(40)]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(lookup(prop(apex, "point_contacts"), v(0)), "triangle_ids"),
              "length",
            ),
            v(3),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(prop(apex, "exports"), "svg"),
            make(global_value("RegExp"), [v("<circle"), v("")]),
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
          "coplanar facets are counted and omitted, while neighboring on-plane edges remain",
        ),
        v(fn() -> V {
          let bottom : V = invoke(slice.val, [cube.val, v("z"), v(0)])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(bottom, "diagnostics"), "coplanar_triangles"),
            v(2),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(bottom, "segment_count"),
            v(4),
          ])
          |> ignore
          invoke(near.val, [prop(bottom, "segment_length_sum_mm"), v(80)])
          |> ignore
          let planar : V = obj([
            ("text", v("v 0 0 0\nv 2 0 0\nv 0 3 0\nf 1 2 3")),
            ("units", v("mm")),
          ])
          let result_value : V = invoke(slice.val, [planar, v("z"), v(0)])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "status"),
            v("coplanar-only"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "segment_count"),
            v(0),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(result_value, "diagnostics"), "coplanar_triangles"),
            v(1),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(prop(result_value, "exports"), "svg"),
            make(global_value("RegExp"), [
              v("Coplanar triangles omitted"),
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
      invoke(prop(prop(api_bindings, "dependency_7"), "default"), [
        v(
          "vertex crossings and edge tangencies preserve segments without forcing closure",
        ),
        v(fn() -> V {
          let crossing : V = invoke(slice.val, [
            obj([
              ("text", v("v 0 0 0\nv 2 0 -2\nv 0 2 2\nf 1 2 3")),
              ("units", v("mm")),
            ]),
            v("z"),
            v(0),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(crossing, "segment_count"),
            v(1),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(lookup(prop(crossing, "segments"), v(0)), "start_mm"),
              sequence([v(0), v(0), v(0)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(lookup(prop(crossing, "segments"), v(0)), "end_mm"),
              sequence([v(1), v(1), v(0)]),
            ],
          )
          |> ignore
          let tangent : V = invoke(slice.val, [
            obj([
              ("text", v("v 0 0 0\nv 3 0 0\nv 0 2 1\nf 1 2 3\nf 2 1 3")),
              ("units", v("mm")),
            ]),
            v("z"),
            v(0),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(tangent, "segment_count"),
            v(1),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(lookup(prop(tangent, "segments"), v(0)), "triangle_ids"),
              sequence([v(0), v(1)]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(tangent, "diagnostics"), "merged_duplicate_segments"),
            v(1),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(tangent, "diagnostics"), "on_plane_edge_triangles"),
            v(2),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(tangent, "segment_length_sum_mm"),
            v(3),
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
          "tolerance is finite, disclosed, axis-relative and distinguishes near-plane observations",
        ),
        v(fn() -> V {
          let almost : V = invoke(slice.val, [cube.val, v("z"), v(-1.0e-10)])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(almost, "diagnostics"), "coplanar_triangles"),
            v(2),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(almost, "tolerance_mm"),
            v(2.0e-9),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(prop(almost, "segments"), "every", [
              v(fn(line : V) -> V {
                return v(
                  same(lookup(prop(line, "start_mm"), v(2)), v(-1.0e-10)),
                )
              }),
            ]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(invoke(slice.val, [cube.val, v("z"), v(-0.00001)]), "status"),
            v("empty"),
          ])
          |> ignore
          let far : V = invoke(slice.val, [
            merge([
              obj([]),
              cube.val,
              obj([
                (
                  "transform",
                  obj([("translation_mm", sequence([v(0), v(0), v(900000000)]))]),
                ),
              ]),
            ]),
            v("z"),
            v(900000010),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(global_value("Number"), "isFinite", [prop(far, "tolerance_mm")]),
          ])
          |> ignore
          invoke(near.val, [prop(far, "segment_length_sum_mm"), v(80)])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "doesNotMatch",
            [
              prop(prop(far, "exports"), "svg"),
              make(global_value("RegExp"), [v("NaN|Infinity"), v("")]),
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
          "section uses final scale, rotation, grounding and translation with stable exact identities",
        ),
        v(fn() -> V {
          let transform : V = obj([
            ("scale", v(2)),
            ("rotation_deg", sequence([v(90), v(0), v(0)])),
            ("center_and_ground", v(true)),
            ("translation_mm", sequence([v(100), v(50), v(0)])),
          ])
          let result_value : V = invoke(slice.val, [
            merge([obj([]), tetra.val, obj([("transform", transform)])]),
            v("z"),
            v(30),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "segment_count"),
            v(3),
          ])
          |> ignore
          invoke(near.val, [
            lookup(prop(prop(result_value, "bounds_uv_mm"), "min"), v(0)),
            v(80),
          ])
          |> ignore
          invoke(near.val, [
            lookup(prop(prop(result_value, "bounds_uv_mm"), "max"), v(0)),
            v(100),
          ])
          |> ignore
          invoke(near.val, [
            lookup(prop(prop(result_value, "bounds_uv_mm"), "min"), v(1)),
            v(50),
          ])
          |> ignore
          invoke(near.val, [
            lookup(prop(prop(result_value, "bounds_uv_mm"), "max"), v(1)),
            v(90),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [prop(result_value, "transform"), transform],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "source_units"),
            v("cm"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "units"),
            v("mm"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "source_sha256"),
            call(
              call(
                invoke(prop(prop(api_bindings, "dependency_3"), "createHash"), [
                  v("sha256"),
                ]),
                "update",
                [prop(tetra.val, "text")],
              ),
              "digest",
              [v("hex")],
            ),
          ])
          |> ignore
          let mesh : V = invoke(
            prop(prop(api_bindings, "dependency_10"), "transformReferenceMesh"),
            [merge([obj([]), tetra.val, obj([("transform", transform)])])],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "transformed_mesh_sha256"),
            call(
              call(
                invoke(prop(prop(api_bindings, "dependency_3"), "createHash"), [
                  v("sha256"),
                ]),
                "update",
                [
                  invoke(
                    prop(prop(api_bindings, "dependency_11"), "canonicalJson"),
                    [
                      obj([
                        ("units", v("mm")),
                        ("vertices", prop(mesh, "vertices")),
                        ("triangles", prop(mesh, "triangles")),
                      ]),
                    ],
                  ),
                ],
              ),
              "digest",
              [v("hex")],
            ),
          ])
          |> ignore
          let group_6104 : V = result_value
          let exports : V = prop(group_6104, "exports")
          let section_sha256 : V = prop(group_6104, "section_sha256")
          let data : V = without(group_6104, ["exports", "section_sha256"])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            section_sha256,
            call(
              call(
                invoke(prop(prop(api_bindings, "dependency_3"), "createHash"), [
                  v("sha256"),
                ]),
                "update",
                [
                  invoke(
                    prop(prop(api_bindings, "dependency_11"), "canonicalJson"),
                    [data],
                  ),
                ],
              ),
              "digest",
              [v("hex")],
            ),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              result_value,
              invoke(slice.val, [
                merge([obj([]), tetra.val, obj([("transform", transform)])]),
                v("z"),
                v(30),
              ]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [
              prop(result_value, "section_sha256"),
              prop(
                invoke(slice.val, [
                  merge([obj([]), tetra.val, obj([("transform", transform)])]),
                  v("z"),
                  v(31),
                ]),
                "section_sha256",
              ),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "transform_sha256"),
            prop(
              invoke(slice.val, [
                merge([obj([]), tetra.val, obj([("transform", transform)])]),
                v("z"),
                v(31),
              ]),
              "transform_sha256",
            ),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [
              prop(result_value, "transformed_mesh_sha256"),
              prop(
                invoke(slice.val, [tetra.val, v("z"), v(30)]),
                "transformed_mesh_sha256",
              ),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(prop(exports, "svg"), "includes", [section_sha256]),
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
          "binary and ASCII STL use the same section path while retaining byte-source identity",
        ),
        v(fn() -> V {
          promise(() => {
            for
              file in entries(
                sequence([
                  v("reference-tetrahedron-ascii.stl"),
                  v("reference-tetrahedron-binary.stl"),
                ]),
              ) {
              let bytes : V = wait(() => {
                invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
                  invoke(fixture.val, [file]),
                ])
              })
              let result_value : V = @host.checked(() => {
                invoke(slice.val, [
                  obj([
                    ("input_format", v("stl")),
                    ("data_base64", call(bytes, "toString", [v("base64")])),
                    ("units", v("cm")),
                  ]),
                  v("z"),
                  v(20),
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(result_value, "segment_count"), v(3)],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "deepEqual",
                  [
                    prop(prop(result_value, "bounds_uv_mm"), "size"),
                    sequence([v(10), v(15)]),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(result_value, "source_sha256"),
                    call(
                      call(
                        invoke(
                          prop(prop(api_bindings, "dependency_3"), "createHash"),
                          [v("sha256")],
                        ),
                        "update",
                        [bytes],
                      ),
                      "digest",
                      [v("hex")],
                    ),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(result_value, "source_format"), v("stl")],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "ok",
                  [prop(result_value, "source_encoding")],
                )
              })
              |> ignore
            }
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
          "SVG escapes text and metadata; CSV preserves exact numeric values and quoted recipe",
        ),
        v(fn() -> V {
          let result_value : V = invoke(slice.val, [cube.val])
          let escaped : V = invoke(
            prop(prop(api_bindings, "dependency_9"), "sectionSvg"),
            [
              merge([
                obj([]),
                result_value,
                obj([("name", v("mesh<&\"'><script>alert(1)</script>"))]),
              ]),
            ],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "doesNotMatch",
            [escaped, make(global_value("RegExp"), [v("<script>"), v("")])],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            escaped,
            make(global_value("RegExp"), [v("&lt;script&gt;"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            escaped,
            make(global_value("RegExp"), [v("&amp;"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            escaped,
            make(global_value("RegExp"), [v("&quot;"), v("")]),
          ])
          |> ignore
          let csv : V = invoke(
            prop(prop(api_bindings, "dependency_9"), "sectionCsv"),
            [result_value],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(call(call(csv, "trim", []), "split", [v("\r\n")]), "length"),
            combine(prop(result_value, "segment_count"), v(2)),
          ])
          |> ignore
          let rows : V = call(
            call(call(call(csv, "trim", []), "split", [v("\r\n")]), "slice", [
              v(1),
            ]),
            "map",
            [
              v(fn(line : V) -> V {
                return call(
                  call(line, "match", [
                    make(global_value("RegExp"), [
                      v("\"(?:[^\"]|\"\")*\""),
                      v("g"),
                    ]),
                  ]),
                  "map",
                  [
                    v(fn(cell : V) -> V {
                      return call(
                        call(cell, "slice", [v(1), v(-1.0)]),
                        "replaceAll",
                        [v("\"\""), v("\"")],
                      )
                    }),
                  ],
                )
              }),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(rows, "every", [
              v(fn(row : V) -> V { return v(same(prop(row, "length"), v(22))) }),
            ]),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(call(lookup(rows, v(1)), "slice", [v(13), v(19)]), "map", [
                global_value("Number"),
              ]),
              sequence(
                spread([
                  v(
                    call(global_value("Array"), "from", [
                      prop(
                        lookup(prop(result_value, "segments"), v(0)),
                        "start_mm",
                      ),
                    ]),
                  ),
                  v(
                    call(global_value("Array"), "from", [
                      prop(
                        lookup(prop(result_value, "segments"), v(0)),
                        "end_mm",
                      ),
                    ]),
                  ),
                ]).cast(),
              ),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(global_value("JSON"), "parse", [
                lookup(lookup(rows, v(1)), v(21)),
              ]),
              prop(result_value, "transform"),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(csv, "includes", [
              v("\"" + string(prop(result_value, "source_sha256")) + "\""),
            ]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(csv, "includes", [v("\"metadata\"")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(csv, "includes", [v("\"\"translation_mm\"\"")]),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "doesNotMatch",
            [csv, make(global_value("RegExp"), [v("NaN|Infinity"), v("")])],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(slice.val, [
                merge([obj([]), cube.val, obj([("name", v("<script>"))])]),
              ])
            }),
            obj([("code", v("invalid-reference-mesh"))]),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_7"), "default"), [
        v("invalid section choices fail explicitly"),
        v(fn() -> V {
          for
            section in entries(
              sequence([
                absent,
                sequence([]),
                obj([]),
                obj([("axis", v("Z")), ("position_mm", v(0))]),
                obj([("axis", v("x")), ("position_mm", v("1"))]),
                obj([("axis", v("x")), ("position_mm", global_value("NaN"))]),
                obj([
                  ("axis", v("x")),
                  ("position_mm", global_value("Infinity")),
                ]),
                obj([("axis", v("x")), ("position_mm", v(10000000000.0))]),
                obj([("axis", v("z")), ("position_mm", v(0)), ("fill", v(true))]),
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
                      "sectionReferenceMesh",
                    ),
                    [merge([obj([]), cube.val, obj([("section", section)])])],
                  )
                }),
                obj([("code", v("invalid-reference-section"))]),
              ],
            )
            |> ignore
          }
          undef()
        }),
      ])
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "CLI writes real section siblings, accepts recipes, rejects malformed flags and refuses overwrite",
        ),
        v(fn() -> V {
          promise(() => {
            let root : V = @host.checked(() => {
              coalesce(
                prop(
                  prop(global_value("process"), "env"),
                  "MOONMOLD_SECTION_TEST_ROOT",
                ),
                () => {
                  call(
                    prop(prop(api_bindings, "dependency_5"), "default"),
                    "tmpdir",
                    [],
                  )
                },
              )
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "mkdir"), [
                root,
                obj([("recursive", v(true))]),
              ])
            })
            |> ignore
            let temp : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_6"), "default"),
                  "join",
                  [root, v("moonmold-section-")],
                ),
              ])
            })
            let base : V = @host.checked(() => {
              sequence([
                prop(
                  make(global_value("URL"), [
                    v("../bin/moonmold-reference-mesh.mjs"),
                    prop(prop(api_bindings, "meta"), "url"),
                  ]),
                  "pathname",
                ),
                v("--input"),
                prop(
                  invoke(fixture.val, [v("reference-section-cube.obj")]),
                  "pathname",
                ),
                v("--units"),
                v("mm"),
              ])
            })
            for format in entries(sequence([v("json"), v("svg"), v("csv")])) {
              let file : V = @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_6"), "default"),
                  "join",
                  [temp, v("section." + string(format))],
                )
              })
              let args : V = @host.checked(() => {
                sequence(
                  spread([
                    v(call(global_value("Array"), "from", [base])),
                    sequence([v("--section-axis")]),
                    sequence([v("z")]),
                    sequence([v("--section-position-mm")]),
                    sequence([v("10")]),
                    sequence([v("--format")]),
                    sequence([format]),
                    sequence([v("--output")]),
                    sequence([file]),
                  ]).cast(),
                )
              })
              let result_value : V = @host.checked(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "spawnSync"), [
                  prop(global_value("process"), "execPath"),
                  args,
                  obj([("encoding", v("utf8"))]),
                ])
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
                  file,
                  v("utf8"),
                ])
              })
              let expected : V = @host.checked(() => {
                invoke(slice.val, [
                  merge([obj([]), cube.val, obj([("name", v("reference"))])]),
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
              if truthy(v(same(format, v("json")))) {
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "equal",
                    [
                      prop(
                        call(global_value("JSON"), "parse", [bytes]),
                        "segment_count",
                      ),
                      v(8),
                    ],
                  )
                })
                |> ignore
              }
              if truthy(v(same(format, v("svg")))) {
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "match",
                    [bytes, make(global_value("RegExp"), [v("<svg"), v("")])],
                  )
                })
                |> ignore
              }
              if truthy(v(same(format, v("csv")))) {
                @host.checked(() => {
                  call(
                    prop(prop(api_bindings, "dependency_0"), "default"),
                    "match",
                    [
                      bytes,
                      make(global_value("RegExp"), [v("^record_type,"), v("")]),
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
                      invoke(
                        prop(prop(api_bindings, "dependency_2"), "spawnSync"),
                        [prop(global_value("process"), "execPath"), args],
                      ),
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
                      [file, v("utf8")],
                    )
                  }),
                  bytes,
                ],
              )
              |> ignore
            }
            for
              extra in entries(
                sequence([
                  sequence([v("--section-axis"), v("z")]),
                  sequence([v("--section-position-mm"), v("10")]),
                  sequence([
                    v("--section-axis"),
                    v("z"),
                    v("--section-position-mm"),
                    v("0x10"),
                  ]),
                  sequence([
                    v("--section-axis"),
                    v("z"),
                    v("--section-position-mm"),
                    v("10"),
                    v("--format"),
                    v("obj"),
                  ]),
                ]),
              ) {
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
                              v(call(global_value("Array"), "from", [base])),
                              v(call(global_value("Array"), "from", [extra])),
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
            let placed : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "spawnSync"), [
                prop(global_value("process"), "execPath"),
                sequence([
                  lookup(base, v(0)),
                  v("--input"),
                  prop(
                    invoke(fixture.val, [v("reference-tetrahedron.obj")]),
                    "pathname",
                  ),
                  v("--units"),
                  v("cm"),
                  v("--transform"),
                  prop(
                    invoke(fixture.val, [v("reference-placement.json")]),
                    "pathname",
                  ),
                  v("--section-axis"),
                  v("z"),
                  v("--section-position-mm"),
                  v("30"),
                ]),
                obj([("encoding", v("utf8"))]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(placed, "status"), v(0), prop(placed, "stderr")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    call(global_value("JSON"), "parse", [prop(placed, "stdout")]),
                    "segment_count",
                  ),
                  v(3),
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
          "real HTTP section route and served JavaScript syntax work without a native adapter",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let root : V = @host.checked(() => {
              coalesce(
                prop(
                  prop(global_value("process"), "env"),
                  "MOONMOLD_SECTION_TEST_ROOT",
                ),
                () => {
                  call(
                    prop(prop(api_bindings, "dependency_5"), "default"),
                    "tmpdir",
                    [],
                  )
                },
              )
            })
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "mkdir"), [
                root,
                obj([("recursive", v(true))]),
              ])
            })
            |> ignore
            let workspace : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_6"), "default"),
                  "join",
                  [root, v("moonmold-section-http-")],
                ),
              ])
            })
            let server : V = @host.checked(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_12"),
                  "createOperatorServer",
                ),
                [obj([("workspaceRoot", workspace)])],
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
            let request : V = v(fn(section : V) -> V {
              return invoke(global_value("fetch"), [
                combine(base, v("/api/reference-mesh/section")),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  (
                    "body",
                    call(global_value("JSON"), "stringify", [
                      merge([obj([]), cube.val, obj([("section", section)])]),
                    ]),
                  ),
                ]),
              ])
            })
            let response : V = wait(() => {
              invoke(request, [obj([("axis", v("z")), ("position_mm", v(10))])])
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
                invoke(slice.val, [cube.val]),
              ],
            )
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                wait(() => {
                  invoke(request, [
                    obj([("axis", v("z")), ("position_mm", absent)]),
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
                    combine(base, v("/reference-mesh")),
                  ])
                }),
                "text",
                [],
              )
              wait(() => pending_item)
            }
            for
              marker in entries(
                sequence([
                  v("section-form"),
                  v("Calculate section"),
                  v("Use mesh midpoint"),
                  v("/api/reference-mesh/section"),
                ]),
              ) {
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "ok",
                  [call(html, "includes", [marker])],
                )
              })
              |> ignore
            }
            let script : V = @host.checked(() => {
              lookup(
                call(html, "match", [
                  make(global_value("RegExp"), [
                    v("<script type=\"module\">([\\s\\S]*?)<\\/script>"),
                    v(""),
                  ]),
                ]),
                v(1),
              )
            })
            let check : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "spawnSync"), [
                prop(global_value("process"), "execPath"),
                sequence([v("--input-type=module"), v("--check")]),
                obj([("input", script), ("encoding", v("utf8"))]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(check, "status"), v(0), prop(check, "stderr")],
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
          "served UI sections the applied mesh, preserves failed attempts, and invalidates changed geometry",
        ),
        v(fn() -> V {
          promise(() => {
            let html : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
                make(global_value("URL"), [
                  v("../ui/reference-mesh/index.html"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                v("utf8"),
              ])
            })
            let elements : V = @host.checked(() => make(global_value("Map"), []))
            let blobs : V = @host.checked(() => make(global_value("Map"), []))
            let revoked : V = sequence([])
            let requests : V = sequence([])
            let mut fail : V = v(false)
            let mut hold : V = absent
            let mut serial : V = v(0)
            fn element(id : V) -> V {
              if truthy(v(!truthy(call(elements, "has", [id])))) {
                call(elements, "set", [
                  id,
                  obj([
                    ("value", v("0")),
                    ("checked", v(false)),
                    ("disabled", v(false)),
                    ("hidden", v(true)),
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
                    ("setPointerCapture", v(fn() -> V { undef() })),
                  ]),
                ])
                |> ignore
              }
              return call(elements, "get", [id])
            }
            @host.checked(() => {
              put(
                element(v("preview")),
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
            @host.checked(() => {
              put(
                element(v("file")),
                "files",
                sequence([
                  obj([
                    ("name", v("cube.obj")),
                    ("size", prop(prop(cube.val, "text"), "length")),
                    (
                      "text",
                      v(fn() -> V {
                        promise(() => { return prop(cube.val, "text") })
                      }),
                    ),
                  ]),
                ]),
              )
            })
            |> ignore
            @host.checked(() => put(element(v("units")), "value", v("mm")))
            |> ignore
            @host.checked(() => put(element(v("section-axis")), "value", v("z")))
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
                      ("getElementById", v(element)),
                      (
                        "querySelector",
                        v(fn() -> V { return element(v("import-button")) }),
                      ),
                      ("createElement", v(fn() -> V { return obj([]) })),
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
                          call(requests, "push", [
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
                                    ("message", v("synthetic failed request")),
                                  ])
                                })
                              }),
                            ),
                          ])
                        }
                        let result_value : V = @host.checked(() => {
                          if truthy(call(url, "endsWith", [v("/section")])) {
                            invoke(
                              prop(
                                prop(api_bindings, "dependency_8"),
                                "sectionReferenceMesh",
                              ),
                              [input],
                            )
                          } else {
                            invoke(
                              prop(
                                prop(api_bindings, "dependency_10"),
                                "transformReferenceMesh",
                              ),
                              [input],
                            )
                          }
                        })
                        return obj([
                          ("ok", v(true)),
                          (
                            "json",
                            v(fn() -> V {
                              promise(() => { return result_value })
                            }),
                          ),
                        ])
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
            let settle : V = v(fn() -> V {
              return make(global_value("Promise"), [
                v(fn(resolve : V) -> V {
                  return invoke(global_value("setImmediate"), [resolve])
                }),
              ])
            })
            wait(() => {
              call(prop(element(v("import-form")), "handlers"), "submit", [
                event,
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(element(v("section-controls")), "disabled"), v(false)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(element(v("section-middle")), "handlers"), "click", [])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(element(v("section-position")), "value"), v(10)],
              )
            })
            |> ignore
            @host.checked(() => {
              put(element(v("section-position")), "value", v("10"))
            })
            |> ignore
            @host.checked(() => put(element(v("scale")), "value", v("3")))
            |> ignore
            wait(() => {
              call(prop(element(v("section-form")), "handlers"), "submit", [
                event,
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(
                      prop(call(requests, "at", [v(-1.0)]), "input"),
                      "transform",
                    ),
                    "scale",
                  ),
                  v(1),
                ],
              )
            })
            |> ignore
            let download : V = lookup(
              prop(element(v("section-downloads")), "children"),
              v(0),
            )
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                call(global_value("JSON"), "parse", [
                  wait(() => {
                    call(call(blobs, "get", [prop(download, "href")]), "text", [])
                  }),
                ]),
                "segment_count",
              ),
              v(8),
            ])
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(element(v("section-preview")), "hidden"), v(false)],
              )
            })
            |> ignore
            let prior_preview : V = prop(element(v("section-preview")), "src")
            @host.checked(() => {
              fail = v(true)
              fail
            })
            |> ignore
            wait(() => {
              call(prop(element(v("section-form")), "handlers"), "submit", [
                event,
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(element(v("section-preview")), "src"), prior_preview],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(element(v("section-status")), "textContent"),
                  make(global_value("RegExp"), [
                    v("Previous calculated section"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              fail = v(false)
              fail
            })
            |> ignore
            @host.checked(() => {
              hold = v(true)
              hold
            })
            |> ignore
            let pending : V = @host.checked(() => {
              call(prop(element(v("section-form")), "handlers"), "submit", [
                event,
              ])
            })
            let before : V = prop(requests, "length")
            wait(() => {
              call(prop(element(v("section-form")), "handlers"), "submit", [
                event,
              ])
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(requests, "length"), before],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(element(v("section-controls")), "disabled"), v(true)],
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
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(revoked, "includes", [prior_preview]),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(prop(element(v("edit-form")), "handlers"), "submit", [event])
            })
            |> ignore
            wait(() => invoke(settle, [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(element(v("section-preview")), "hidden"), v(true)],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(element(v("section-downloads")), "children"),
                    "length",
                  ),
                  v(0),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              put(element(v("section-position")), "value", v("30"))
            })
            |> ignore
            wait(() => {
              call(prop(element(v("section-form")), "handlers"), "submit", [
                event,
              ])
            })
            |> ignore
            let edited : V = call(global_value("JSON"), "parse", [
              wait(() => {
                call(
                  call(blobs, "get", [
                    prop(
                      lookup(
                        prop(element(v("section-downloads")), "children"),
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
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(prop(edited, "bounds_uv_mm"), "size"),
                  sequence([v(60), v(60)]),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(prop(element(v("reset")), "handlers"), "click", [])
            })
            |> ignore
            wait(() => invoke(settle, [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(element(v("section-downloads")), "children"),
                    "length",
                  ),
                  v(0),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(element(v("section-preview")), "hidden"), v(true)],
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
