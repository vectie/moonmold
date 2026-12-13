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
  coalesce,
  then_value,
  default_value,
  type_name,
  scalar,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let k_revision_max_request_bytes : Ref[V] = Ref(undef())

///|
let hash : Ref[V] = Ref(undef())

///|
let equal : Ref[V] = Ref(undef())

///|
let xml : Ref[V] = Ref(undef())

///|
let num_value : Ref[V] = Ref(undef())

///|
let sheet_num : Ref[V] = Ref(undef())

///|
fn describe_part(composed : V, part : V, index : V) -> V {
  let vertices : V = call(prop(composed, "vertices"), "slice", [
    prop(prop(part, "vertex_range"), "start"),
    combine(
      prop(prop(part, "vertex_range"), "start"),
      prop(prop(part, "vertex_range"), "count"),
    ),
  ])
  let triangles : V = call(
    call(prop(composed, "triangles"), "slice", [
      prop(prop(part, "triangle_range"), "start"),
      combine(
        prop(prop(part, "triangle_range"), "start"),
        prop(prop(part, "triangle_range"), "count"),
      ),
    ]),
    "map",
    [
      v(fn(face : V) -> V {
        return call(face, "map", [
          v(fn(i : V) -> V {
            return v(
              number(i) - number(prop(prop(part, "vertex_range"), "start")),
            )
          }),
        ])
      }),
    ],
  )
  let source : V = prop(
    lookup(prop(prop(composed, "layout"), "instances"), index),
    "source",
  )
  return obj([
    ("index", index),
    ("source_sha256", prop(part, "source_sha256")),
    (
      "source",
      obj([
        ("name", prop(source, "name")),
        ("input_format", prop(source, "input_format")),
        ("units", prop(source, "units")),
        ("part_ids", coalesce(prop(source, "part_ids"), () => absent)),
        ("node_ids", coalesce(prop(source, "node_ids"), () => absent)),
      ]),
    ),
    ("transform", prop(part, "transform")),
    ("bounds", prop(part, "bounds")),
    ("vertex_count", prop(vertices, "length")),
    ("triangle_count", prop(triangles, "length")),
    (
      "placed_geometry_sha256",
      invoke(hash.val, [
        obj([
          ("units", v("mm")),
          ("vertices", vertices),
          ("triangles", triangles),
        ]),
      ]),
    ),
    ("source_losses", prop(part, "losses")),
  ])
}

///|
fn compare_reference_revisions(input : V) -> V {
  if truthy(
      fallback(
        fallback(
          fallback(v(!truthy(input)), () => {
            v(!same(v(type_name(input)), v("object")))
          }),
          () => call(global_value("Array"), "isArray", [input]),
        ),
        () => {
          call(call(global_value("Object"), "keys", [input]), "some", [
            v(fn(key : V) -> V {
              return v(
                !truthy(
                  call(
                    sequence([v("before"), v("after"), v("same_world_frame")]),
                    "includes",
                    [key],
                  ),
                ),
              )
            }),
          ])
        },
      ),
    ) {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_1"), "AdapterRejection"), [
        v("invalid-reference-revision"),
        v(
          "Expected before and after editable layouts and same_world_frame only",
        ),
      ]),
    )
  }
  if truthy(v(!same(prop(input, "same_world_frame"), v(true)))) {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_1"), "AdapterRejection"), [
        v("invalid-reference-revision"),
        v(
          "Declare same_world_frame: true only after establishing matching intended origin and axes",
        ),
      ]),
    )
  }
  let before : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "composeReferenceLayout"),
    [prop(input, "before")],
  )
  let after : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "composeReferenceLayout"),
    [prop(input, "after")],
  )
  let old_parts : V = make(global_value("Map"), [
    call(prop(before, "parts"), "map", [
      v(fn(p : V, i : V) -> V {
        return sequence([prop(p, "id"), describe_part(before, p, i)])
      }),
    ]),
  ])
  let new_parts : V = make(global_value("Map"), [
    call(prop(after, "parts"), "map", [
      v(fn(p : V, i : V) -> V {
        return sequence([prop(p, "id"), describe_part(after, p, i)])
      }),
    ]),
  ])
  let ids : V = sequence(
    spread([
      v(call(global_value("Array"), "from", [call(old_parts, "keys", [])])),
      v(
        call(global_value("Array"), "from", [
          call(
            sequence(
              spread([
                v(
                  call(global_value("Array"), "from", [
                    call(new_parts, "keys", []),
                  ]),
                ),
              ]).cast(),
            ),
            "filter",
            [
              v(fn(id : V) -> V {
                return v(!truthy(call(old_parts, "has", [id])))
              }),
            ],
          ),
        ]),
      ),
    ]).cast(),
  )
  let changes : V = call(ids, "map", [
    v(fn(id : V) -> V {
      let a : V = coalesce(call(old_parts, "get", [id]), () => absent)
      let b : V = coalesce(call(new_parts, "get", [id]), () => absent)
      let changed_fields : V = sequence([])
      if truthy(then_value(a, () => b)) {
        if truthy(v(!same(prop(a, "source_sha256"), prop(b, "source_sha256")))) {
          call(changed_fields, "push", [v("source-bytes")]) |> ignore
        }
        for
          key in entries(
            sequence([
              v("name"),
              v("input_format"),
              v("units"),
              v("part_ids"),
              v("node_ids"),
            ]),
          ) {
          if truthy(
              v(
                !truthy(
                  invoke(equal.val, [
                    lookup(prop(a, "source"), key),
                    lookup(prop(b, "source"), key),
                  ]),
                ),
              ),
            ) {
            call(changed_fields, "push", [v("source-" + string(key))]) |> ignore
          }
        }
        if truthy(
            v(
              !truthy(
                invoke(equal.val, [prop(a, "transform"), prop(b, "transform")]),
              ),
            ),
          ) {
          call(changed_fields, "push", [v("placement")]) |> ignore
        }
        if truthy(
            v(
              !same(
                prop(a, "placed_geometry_sha256"),
                prop(b, "placed_geometry_sha256"),
              ),
            ),
          ) {
          call(changed_fields, "push", [v("indexed-placed-geometry")]) |> ignore
        }
        if truthy(v(!same(prop(a, "index"), prop(b, "index")))) {
          call(changed_fields, "push", [v("export-index")]) |> ignore
        }
      }
      let bounds_delta_mm : V = if truthy(then_value(a, () => b)) {
        call(global_value("Object"), "fromEntries", [
          call(sequence([v("min"), v("max"), v("size")]), "map", [
            v(fn(key : V) -> V {
              return sequence([
                key,
                call(lookup(prop(b, "bounds"), key), "map", [
                  v(fn(n : V, i : V) -> V {
                    return v(
                      number(n) -
                      number(lookup(lookup(prop(a, "bounds"), key), i)),
                    )
                  }),
                ]),
              ])
            }),
          ]),
        ])
      } else {
        absent
      }
      return obj([
        ("id", id),
        (
          "status",
          if truthy(v(!truthy(a))) {
            v("added")
          } else if truthy(v(!truthy(b))) {
            v("removed")
          } else if truthy(prop(changed_fields, "length")) {
            v("changed")
          } else {
            v("unchanged")
          },
        ),
        ("changed_fields", changed_fields),
        ("before", a),
        ("after", b),
        ("bounds_delta_mm", bounds_delta_mm),
      ])
    }),
  ])
  let revision : V = v(fn(composed : V) -> V {
    return obj([
      ("name", prop(composed, "name")),
      ("layout_sha256", prop(composed, "layout_sha256")),
      ("geometry_sha256", prop(composed, "geometry_sha256")),
      ("bounds", prop(composed, "bounds")),
      (
        "instance_order",
        call(prop(composed, "parts"), "map", [
          v(fn(p : V) -> V { return prop(p, "id") }),
        ]),
      ),
    ])
  })
  let min : V = call(prop(prop(before, "bounds"), "min"), "map", [
    v(fn(v_value : V, i : V) -> V {
      return call(global_value("Math"), "min", [
        v_value,
        lookup(prop(prop(after, "bounds"), "min"), i),
      ])
    }),
  ])
  let max : V = call(prop(prop(before, "bounds"), "max"), "map", [
    v(fn(v_value : V, i : V) -> V {
      return call(global_value("Math"), "max", [
        v_value,
        lookup(prop(prop(after, "bounds"), "max"), i),
      ])
    }),
  ])
  let bounds : V = obj([
    ("min", min),
    ("max", max),
    (
      "size",
      call(max, "map", [
        v(fn(v_value : V, i : V) -> V {
          return v(number(v_value) - number(lookup(min, i)))
        }),
      ]),
    ),
  ])
  let center : V = call(min, "map", [
    v(fn(v_value : V, i : V) -> V {
      return combine(v_value, v(number(lookup(prop(bounds, "size"), i)) / 2.0))
    }),
  ])
  let scale : V = v(
    280.0 /
    number(
      call(
        global_value("Math"),
        "max",
        spread([
          v(call(global_value("Array"), "from", [prop(bounds, "size")])),
          sequence([v(1.0e-12)]),
        ]).cast(),
      ),
    ),
  )
  let views : V = call(
    sequence([
      sequence([v("top"), sequence([v(0), v(1)])]),
      sequence([v("front"), sequence([v(0), v(2)])]),
      sequence([v("right"), sequence([v(1), v(2)])]),
    ]),
    "map",
    [
      v(fn(arg_0 : V, i : V) -> V {
        let group_4320 : V = arg_0
        let id : V = opt(group_4320, "0")
        let axes : V = opt(group_4320, "1")
        return obj([
          ("id", id),
          (
            "projected_axes",
            call(axes, "map", [
              v(fn(a : V) -> V {
                return lookup(sequence([v("x"), v("y"), v("z")]), a)
              }),
            ]),
          ),
          (
            "sheet_center",
            sequence([combine(v(240), v(number(i) * 470.0)), v(360)]),
          ),
          (
            "center_uv_mm",
            call(axes, "map", [v(fn(a : V) -> V { return lookup(center, a) })]),
          ),
          ("sheet_units_per_mm", scale),
        ])
      }),
    ],
  )
  let report : V = obj([
    ("contract_id", v("moonmold.reference-revision-comparison.v1")),
    ("units", v("mm")),
    ("coordinate_frame", v("right-handed XYZ; Z up")),
    ("before", invoke(revision, [before])),
    ("after", invoke(revision, [after])),
    ("same_world_frame_declared", v(true)),
    ("name_changed", v(!same(prop(before, "name"), prop(after, "name")))),
    (
      "instance_order_changed",
      v(
        !truthy(
          invoke(equal.val, [
            call(prop(before, "parts"), "map", [
              v(fn(p : V) -> V { return prop(p, "id") }),
            ]),
            call(prop(after, "parts"), "map", [
              v(fn(p : V) -> V { return prop(p, "id") }),
            ]),
          ]),
        ),
      ),
    ),
    (
      "summary",
      call(global_value("Object"), "fromEntries", [
        call(
          sequence([v("added"), v("removed"), v("changed"), v("unchanged")]),
          "map",
          [
            v(fn(status : V) -> V {
              return sequence([
                status,
                prop(
                  call(changes, "filter", [
                    v(fn(c : V) -> V {
                      return v(same(prop(c, "status"), status))
                    }),
                  ]),
                  "length",
                ),
              ])
            }),
          ],
        ),
      ]),
    ),
    (
      "bounds_delta_mm",
      call(global_value("Object"), "fromEntries", [
        call(sequence([v("min"), v("max"), v("size")]), "map", [
          v(fn(key : V) -> V {
            return sequence([
              key,
              call(lookup(prop(after, "bounds"), key), "map", [
                v(fn(n : V, i : V) -> V {
                  return v(
                    number(n) -
                    number(lookup(lookup(prop(before, "bounds"), key), i)),
                  )
                }),
              ]),
            ])
          }),
        ]),
      ]),
    ),
    ("changes", changes),
    ("overlay_bounds_mm", bounds),
    ("views", views),
    (
      "matching_policy",
      v(
        "Exact instance IDs only; renaming appears as removal plus addition. No inferred source, vertex or object correspondence.",
      ),
    ),
    (
      "comparison_policy",
      v(
        "Exact normalized declarations and binary64 indexed placed geometry, without tolerances. Index order changes can change a digest even when the represented surface is equivalent.",
      ),
    ),
    (
      "frame_policy",
      v(
        "Both inputs use the layout contract right-handed XYZ / Z-up frame after explicit source-unit conversion to millimetres. No registration or reprojection; caller must establish the same intended world origin and axes.",
      ),
    ),
    (
      "overlay_policy",
      v(
        "Before is orange dashed, after is blue solid. Same common auto-fit scale and world origin in all views; all triangle edges, including hidden edges, plus orphan vertex dots. Not print scale.",
      ),
    ),
    (
      "losses",
      sequence([
        v(
          "Projection removes depth; overlaps do not establish contact or clearance.",
        ),
        v(
          "SVG coordinates round to six decimals, labels to nine significant digits; exact values remain in JSON metadata.",
        ),
        v(
          "Comparison omits original source bytes; keep both editable layout files to reopen and reproduce.",
        ),
        v(
          "Source comments and unused vertices affect identity; geometry equality does not establish design or physical equivalence.",
        ),
      ]),
    ),
    (
      "backend",
      v("deterministic reference recomposition; no Blender execution"),
    ),
    (
      "qualification",
      v(
        "Digital revision inspection only; no engineering acceptance, design tolerance, collision, clearance or physical suitability assessment.",
      ),
    ),
    ("physical_authority", v(false)),
  ])
  put(report, "comparison_sha256", invoke(hash.val, [report])) |> ignore
  return merge([
    obj([]),
    report,
    obj([("exports", obj([("svg", render_comparison(report, before, after))]))]),
  ])
}

///|
fn render_comparison(report : V, before : V, after : V) -> V {
  let height : V = combine(
    v(855),
    v(76.0 * scalar(prop(report, "changes"), "length")),
  )
  let text : V = v(fn(x : V, y : V, value : V, arg_3 : V) -> V {
    let size : V = default_value(arg_3, () => v(14))
    return v(
      "<text x=\"" +
      string(x) +
      "\" y=\"" +
      string(y) +
      "\" font-size=\"" +
      string(size) +
      "\">" +
      string(invoke(xml.val, [value])) +
      "</text>",
    )
  })
  let wires : V = call(sequence([before, after]), "map", [
    v(fn(c : V) -> V {
      return call(prop(c, "parts"), "map", [
        v(fn(p : V) -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_3"), "referenceWireframe"),
            [c, p],
          )
        }),
      ])
    }),
  ])
  let panels : V = call(
    call(prop(report, "views"), "map", [
      v(fn(view : V, v_value : V) -> V {
        let axes : V = call(prop(view, "projected_axes"), "map", [
          v(fn(a : V) -> V {
            return call(sequence([v("x"), v("y"), v("z")]), "indexOf", [a])
          }),
        ])
        let project : V = v(fn(p : V) -> V {
          return sequence([
            combine(
              lookup(prop(view, "sheet_center"), v(0)),
              v(
                (
                  number(lookup(p, lookup(axes, v(0)))) -
                  number(lookup(prop(view, "center_uv_mm"), v(0)))
                ) *
                number(prop(view, "sheet_units_per_mm")),
              ),
            ),
            v(
              number(lookup(prop(view, "sheet_center"), v(1))) -
              (
                number(lookup(p, lookup(axes, v(1)))) -
                number(lookup(prop(view, "center_uv_mm"), v(1)))
              ) *
              number(prop(view, "sheet_units_per_mm")),
            ),
          ])
        })
        let layers : V = call(
          call(sequence([before, after]), "map", [
            v(fn(c : V, revision : V) -> V {
              return call(
                call(prop(c, "parts"), "map", [
                  v(fn(part : V, i : V) -> V {
                    let wire : V = lookup(lookup(wires, revision), i)
                    let color : V = if truthy(revision) {
                      v("#146b82")
                    } else {
                      v("#a7461b")
                    }
                    let path : V = call(
                      call(prop(wire, "edges"), "map", [
                        v(fn(arg_0 : V) -> V {
                          let group_7693 : V = arg_0
                          let a : V = opt(group_7693, "0")
                          let b : V = opt(group_7693, "1")
                          return v(
                            "M" +
                            string(
                              call(
                                call(
                                  invoke(project, [
                                    lookup(prop(c, "vertices"), a),
                                  ]),
                                  "map",
                                  [sheet_num.val],
                                ),
                                "join",
                                [v(" ")],
                              ),
                            ) +
                            "L" +
                            string(
                              call(
                                call(
                                  invoke(project, [
                                    lookup(prop(c, "vertices"), b),
                                  ]),
                                  "map",
                                  [sheet_num.val],
                                ),
                                "join",
                                [v(" ")],
                              ),
                            ),
                          )
                        }),
                      ]),
                      "join",
                      [v("")],
                    )
                    return v(
                      "<g data-revision=\"" +
                      string(
                        if truthy(revision) {
                          v("after")
                        } else {
                          v("before")
                        },
                      ) +
                      "\" data-instance-id=\"" +
                      string(invoke(xml.val, [prop(part, "id")])) +
                      "\" stroke=\"" +
                      string(color) +
                      "\" fill=\"" +
                      string(color) +
                      "\"><title>" +
                      string(invoke(xml.val, [prop(part, "id")])) +
                      "</title><path data-edge-count=\"" +
                      string(prop(prop(wire, "edges"), "length")) +
                      "\" d=\"" +
                      string(path) +
                      "\" fill=\"none\" stroke-width=\"" +
                      string(if truthy(revision) { v(1.3) } else { v(2) }) +
                      "\"" +
                      string(
                        if truthy(revision) {
                          v("")
                        } else {
                          v(" stroke-dasharray=\"5 3\"")
                        },
                      ) +
                      "/>" +
                      string(
                        call(
                          call(prop(wire, "orphanIndices"), "map", [
                            v(fn(i : V) -> V {
                              let group_8172 : V = invoke(project, [
                                lookup(prop(c, "vertices"), i),
                              ])
                              let x : V = opt(group_8172, "0")
                              let y : V = opt(group_8172, "1")
                              return v(
                                "<circle cx=\"" +
                                string(invoke(sheet_num.val, [x])) +
                                "\" cy=\"" +
                                string(invoke(sheet_num.val, [y])) +
                                "\" r=\"" +
                                string(
                                  if truthy(revision) {
                                    v(2)
                                  } else {
                                    v(3)
                                  },
                                ) +
                                "\"/>",
                              )
                            }),
                          ]),
                          "join",
                          [v("")],
                        ),
                      ) +
                      "</g>",
                    )
                  }),
                ]),
                "join",
                [v("")],
              )
            }),
          ]),
          "join",
          [v("")],
        )
        return v(
          "<g id=\"view-" +
          string(prop(view, "id")) +
          "\"><rect x=\"" +
          string(combine(v(20), v(number(v_value) * 470.0))) +
          "\" y=\"175\" width=\"440\" height=\"405\" fill=\"#f8fafb\" stroke=\"#c7d3da\"/>" +
          string(
            invoke(text, [
              combine(v(36), v(number(v_value) * 470.0)),
              v(203),
              v(
                string(call(prop(view, "id"), "toUpperCase", [])) +
                ": +" +
                string(lookup(prop(view, "projected_axes"), v(0))) +
                " right, +" +
                string(lookup(prop(view, "projected_axes"), v(1))) +
                " up",
              ),
              v(18),
            ]),
          ) +
          string(layers) +
          "</g>",
        )
      }),
    ]),
    "join",
    [v("")],
  )
  let ledger : V = call(
    call(prop(report, "changes"), "map", [
      v(fn(item : V, i : V) -> V {
        let y : V = combine(v(689), v(number(i) * 76.0))
        return v(
          "<g data-change-id=\"" +
          string(invoke(xml.val, [prop(item, "id")])) +
          "\">" +
          string(
            invoke(text, [
              v(24),
              y,
              v(
                string(prop(item, "id")) +
                ": " +
                string(prop(item, "status")) +
                " " +
                string(call(prop(item, "changed_fields"), "join", [v(", ")])),
              ),
              v(13),
            ]),
          ) +
          "\n" +
          string(
            invoke(text, [
              v(24),
              combine(y, v(20)),
              v(
                "Before source: " +
                string(
                  coalesce(opt(prop(item, "before"), "source_sha256"), () => {
                    v("(absent)")
                  }),
                ),
              ),
              v(12),
            ]),
          ) +
          "\n" +
          string(
            invoke(text, [
              v(24),
              combine(y, v(38)),
              v(
                "After source:  " +
                string(
                  coalesce(opt(prop(item, "after"), "source_sha256"), () => {
                    v("(absent)")
                  }),
                ),
              ),
              v(12),
            ]),
          ) +
          "\n" +
          string(
            invoke(text, [
              v(24),
              combine(y, v(56)),
              if truthy(prop(item, "bounds_delta_mm")) {
                v(
                  "World bound span change XYZ: " +
                  string(
                    call(
                      call(prop(prop(item, "bounds_delta_mm"), "size"), "map", [
                        num_value.val,
                      ]),
                      "join",
                      [v(", ")],
                    ),
                  ) +
                  " mm",
                )
              } else {
                v("No paired bound delta for an added or removed ID.")
              },
              v(12),
            ]),
          ) +
          "</g>",
        )
      }),
    ]),
    "join",
    [v("")],
  )
  return v(
    "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"1440\" height=\"" +
    string(height) +
    "\" viewBox=\"0 0 1440 " +
    string(height) +
    "\" role=\"img\" aria-labelledby=\"revision-title revision-desc\">\n<title id=\"revision-title\">Layout revision comparison</title><desc id=\"revision-desc\">" +
    string(
      invoke(xml.val, [
        combine(
          combine(prop(report, "overlay_policy"), v(" ")),
          prop(report, "qualification"),
        ),
      ]),
    ) +
    "</desc><metadata>" +
    string(invoke(xml.val, [call(global_value("JSON"), "stringify", [report])])) +
    "</metadata>\n<rect width=\"1440\" height=\"" +
    string(height) +
    "\" fill=\"white\"/><g font-family=\"sans-serif\" fill=\"#18313e\">\n" +
    string(
      invoke(text, [
        v(24),
        v(34),
        v("Saved layout revision → current applied layout"),
        v(23),
      ]),
    ) +
    "\n" +
    string(
      invoke(text, [
        v(24),
        v(59),
        v(
          "Before: " +
          string(prop(prop(report, "before"), "name")) +
          " · orange dashed | After: " +
          string(prop(prop(report, "after"), "name")) +
          " · blue solid",
        ),
        v(14),
      ]),
    ) +
    "\n" +
    string(
      invoke(text, [
        v(24),
        v(84),
        v(
          "Before layout SHA-256: " +
          string(prop(prop(report, "before"), "layout_sha256")),
        ),
        v(12),
      ]),
    ) +
    "\n" +
    string(
      invoke(text, [
        v(24),
        v(104),
        v(
          "After layout SHA-256:  " +
          string(prop(prop(report, "after"), "layout_sha256")),
        ),
        v(12),
      ]),
    ) +
    "\n" +
    string(
      invoke(text, [
        v(24),
        v(128),
        v(
          "Millimetres · shared XYZ world frame · common auto-fit · NOT print scale · no automatic registration",
        ),
        v(14),
      ]),
    ) +
    "\n" +
    string(
      invoke(text, [
        v(24),
        v(151),
        v(
          "Added " +
          string(prop(prop(report, "summary"), "added")) +
          " · Removed " +
          string(prop(prop(report, "summary"), "removed")) +
          " · Changed " +
          string(prop(prop(report, "summary"), "changed")) +
          " · Unchanged " +
          string(prop(prop(report, "summary"), "unchanged")),
        ),
        v(14),
      ]),
    ) +
    "\n" +
    string(panels) +
    string(
      invoke(text, [
        v(24),
        v(610),
        v(
          "Orange dashes may be covered by identical blue edges. All hidden edges and triangulation diagonals remain visible.",
        ),
        v(14),
      ]),
    ) +
    "\n" +
    string(
      invoke(text, [
        v(24),
        v(634),
        v(
          "Matched by exact instance ID. Renames are removals/additions. Exact indexed geometry; no tolerances or physical claims.",
        ),
        v(14),
      ]),
    ) +
    "\n" +
    string(
      invoke(text, [
        v(24),
        v(658),
        v(
          "Layout name changed: " +
          string(prop(report, "name_changed")) +
          "; instance list/order changed: " +
          string(prop(report, "instance_order_changed")),
        ),
        v(13),
      ]),
    ) +
    "\n" +
    string(ledger) +
    string(
      invoke(text, [
        v(24),
        v(number(height) - 76.0),
        v("Comparison SHA-256: " + string(prop(report, "comparison_sha256"))),
        v(12),
      ]),
    ) +
    "\n" +
    string(
      invoke(text, [
        v(24),
        v(number(height) - 53.0),
        v(
          "Keep both editable layouts. JSON metadata contains exact changes, transforms, bounds, identities and source-loss notes.",
        ),
        v(14),
      ]),
    ) +
    "\n" +
    string(
      invoke(text, [
        v(24),
        v(number(height) - 30.0),
        prop(report, "qualification"),
        v(13),
      ]),
    ) +
    "\n</g></svg>\n",
  )
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  k_revision_max_request_bytes.val = v(6100000)
  hash.val = v(fn(value : V) -> V {
    return call(
      call(
        invoke(prop(prop(api_bindings, "dependency_0"), "createHash"), [
          v("sha256"),
        ]),
        "update",
        [
          invoke(prop(prop(api_bindings, "dependency_1"), "canonicalJson"), [
            value,
          ]),
        ],
      ),
      "digest",
      [v("hex")],
    )
  })
  equal.val = v(fn(a : V, b : V) -> V {
    return v(
      same(
        invoke(prop(prop(api_bindings, "dependency_1"), "canonicalJson"), [a]),
        invoke(prop(prop(api_bindings, "dependency_1"), "canonicalJson"), [b]),
      ),
    )
  })
  xml.val = v(fn(value : V) -> V {
    return call(
      call(
        call(
          call(
            call(invoke(global_value("String"), [value]), "replaceAll", [
              v("&"),
              v("&amp;"),
            ]),
            "replaceAll",
            [v("<"), v("&lt;")],
          ),
          "replaceAll",
          [v(">"), v("&gt;")],
        ),
        "replaceAll",
        [v("\""), v("&quot;")],
      ),
      "replaceAll",
      [v("'"), v("&apos;")],
    )
  })
  num_value.val = v(fn(value : V) -> V {
    return call(
      invoke(global_value("Number"), [call(value, "toPrecision", [v(9)])]),
      "toString",
      [],
    )
  })
  sheet_num.val = v(fn(value : V) -> V {
    return call(
      invoke(global_value("Number"), [call(value, "toFixed", [v(6)])]),
      "toString",
      [],
    )
  })
  obj([
    ("REVISION_MAX_REQUEST_BYTES", k_revision_max_request_bytes.val),
    ("compareReferenceRevisions", v(compare_reference_revisions)),
  ])
}
