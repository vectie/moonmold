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
  scalar,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let xml : Ref[V] = Ref(undef())

///|
let label_number : Ref[V] = Ref(undef())

///|
let sheet_number : Ref[V] = Ref(undef())

///|
let colors : Ref[V] = Ref(undef())

///|
let view_specs : Ref[V] = Ref(undef())

///|
let axis_names : Ref[V] = Ref(undef())

///|
fn reference_wireframe(composed : V, part : V) -> V {
  let seen : V = make(global_value("Set"), [])
  let used : V = make(global_value("Set"), [])
  let edges : V = sequence([])
  for
    face in entries(
      call(prop(composed, "triangles"), "slice", [
        prop(prop(part, "triangle_range"), "start"),
        combine(
          prop(prop(part, "triangle_range"), "start"),
          prop(prop(part, "triangle_range"), "count"),
        ),
      ]),
    ) {
    for i = v(0); truthy(v(number(i) < 3.0)); i = v(number(i) + 1.0) {
      let a : V = lookup(face, i)
      let b : V = lookup(face, v(number(combine(i, v(1))).mod(3.0)))
      call(used, "add", [a]) |> ignore
      call(used, "add", [b]) |> ignore
      let key : V = v(
        string(call(global_value("Math"), "min", [a, b])) +
        ":" +
        string(call(global_value("Math"), "max", [a, b])),
      )
      if truthy(v(!truthy(call(seen, "has", [key])))) {
        call(seen, "add", [key]) |> ignore
        call(edges, "push", [sequence([a, b])]) |> ignore
      }
    }
  }
  let orphan_indices : V = sequence([])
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
    if truthy(v(!truthy(call(used, "has", [i])))) {
      call(orphan_indices, "push", [i]) |> ignore
    }
  }
  return obj([("edges", edges), ("orphanIndices", orphan_indices)])
}

///|
fn draw_reference_layout(layout : V) -> V {
  return draw_composed_reference_layout(
    invoke(prop(prop(api_bindings, "dependency_0"), "composeReferenceLayout"), [
      layout,
    ]),
    undef(),
  )
}

///|
fn draw_composed_reference_layout(composed : V, arg_1 : V) -> V {
  let dimension_report : V = default_value(arg_1, () => absent)
  let center : V = call(prop(prop(composed, "bounds"), "min"), "map", [
    v(fn(n : V, i : V) -> V {
      return combine(
        n,
        v(number(lookup(prop(prop(composed, "bounds"), "size"), i)) / 2.0),
      )
    }),
  ])
  let scale : V = v(
    280.0 /
    number(
      call(
        global_value("Math"),
        "max",
        spread([
          v(
            call(global_value("Array"), "from", [
              prop(prop(composed, "bounds"), "size"),
            ]),
          ),
          sequence([v(1.0e-12)]),
        ]).cast(),
      ),
    ),
  )
  let wires : V = call(prop(composed, "parts"), "map", [
    v(fn(part : V) -> V { return reference_wireframe(composed, part) }),
  ])
  let views : V = call(view_specs.val, "map", [
    v(fn(spec : V, i : V) -> V {
      return obj([
        ("id", prop(spec, "id")),
        ("title", prop(spec, "name")),
        (
          "projected_axes",
          call(prop(spec, "axes"), "map", [
            v(fn(a : V) -> V {
              return call(lookup(axis_names.val, a), "toLowerCase", [])
            }),
          ]),
        ),
        ("viewing_direction", prop(spec, "direction")),
        ("positive_axes", v("first right, second up")),
        (
          "bounds_uv_mm",
          obj([
            (
              "min",
              call(prop(spec, "axes"), "map", [
                v(fn(a : V) -> V {
                  return lookup(prop(prop(composed, "bounds"), "min"), a)
                }),
              ]),
            ),
            (
              "max",
              call(prop(spec, "axes"), "map", [
                v(fn(a : V) -> V {
                  return lookup(prop(prop(composed, "bounds"), "max"), a)
                }),
              ]),
            ),
            (
              "size",
              call(prop(spec, "axes"), "map", [
                v(fn(a : V) -> V {
                  return lookup(prop(prop(composed, "bounds"), "size"), a)
                }),
              ]),
            ),
          ]),
        ),
        (
          "sheet_center",
          sequence([combine(v(240), v(number(i) * 470.0)), v(370)]),
        ),
        (
          "center_uv_mm",
          call(prop(spec, "axes"), "map", [
            v(fn(a : V) -> V { return lookup(center, a) }),
          ]),
        ),
        ("sheet_units_per_mm", scale),
      ])
    }),
  ])
  let parts : V = call(prop(composed, "parts"), "map", [
    v(fn(part : V, i : V) -> V {
      return merge([
        obj([
          ("id", prop(part, "id")),
          ("color", lookup(colors.val, i)),
          ("source_name", prop(part, "source_name")),
          ("source_format", prop(part, "source_format")),
          ("source_units", prop(part, "source_units")),
          ("source_sha256", prop(part, "source_sha256")),
        ]),
        if truthy(prop(part, "source_encoding")) {
          obj([("source_encoding", prop(part, "source_encoding"))])
        } else {
          obj([])
        },
        obj([]),
        if truthy(prop(part, "selection")) {
          obj([("selection", prop(part, "selection"))])
        } else {
          obj([])
        },
        obj([]),
        if truthy(prop(part, "glb_nodes")) {
          obj([
            ("glb_nodes", prop(part, "glb_nodes")),
            ("glb_scene_index", prop(part, "glb_scene_index")),
            ("coordinate_mapping", prop(part, "coordinate_mapping")),
          ])
        } else {
          obj([])
        },
        obj([
          ("transform", prop(part, "transform")),
          ("bounds", prop(part, "bounds")),
          ("source_losses", prop(part, "losses")),
          ("vertex_count", prop(prop(part, "vertex_range"), "count")),
          ("triangle_count", prop(prop(part, "triangle_range"), "count")),
          (
            "unique_index_edge_count",
            prop(prop(lookup(wires, i), "edges"), "length"),
          ),
          (
            "unreferenced_vertex_count",
            prop(prop(lookup(wires, i), "orphanIndices"), "length"),
          ),
        ]),
      ])
    }),
  ])
  let report : V = obj([
    ("contract_id", v("moonmold.reference-layout-drawing.v1")),
    ("name", prop(composed, "name")),
    ("representation", v("reference-layout-orthographic-drawing")),
    ("layout_sha256", prop(composed, "layout_sha256")),
    ("geometry_sha256", prop(composed, "geometry_sha256")),
    ("units", v("mm")),
    ("coordinate_frame", v("right-handed XYZ; Z up")),
    ("bounds", prop(composed, "bounds")),
    ("instance_count", prop(parts, "length")),
    ("vertex_count", prop(composed, "vertex_count")),
    ("triangle_count", prop(composed, "triangle_count")),
    ("views", views),
    ("parts", parts),
    ("backend", v("deterministic reference projection; no Blender execution")),
    (
      "scale_policy",
      v(
        "Common auto-fitted scale across the three views; not a print-scale template",
      ),
    ),
    (
      "edge_policy",
      v(
        "All triangle edges, including hidden edges and triangulation diagonals; repeated index edges merge within each instance only; unreferenced vertices appear as dots",
      ),
    ),
    (
      "dimension_policy",
      v(
        "Overall world-axis bounds over all retained vertices; numeric labels rounded to 9 significant digits, exact doubles retained in metadata",
      ),
    ),
    (
      "losses",
      sequence([
        v(
          "2D projection removes depth along each viewing direction; overlapping lines are not a visibility or contact result",
        ),
        v(
          "SVG paths round fitted sheet coordinates to 6 decimal places; numeric labels are descriptive bounds, not tolerances or design dimensions",
        ),
        v(
          "No original source bytes, editable placements or surface/material shading in SVG; keep the editable layout JSON",
        ),
        v(
          "Source import losses are retained separately for each instance in metadata",
        ),
      ]),
    ),
    (
      "qualification",
      v(
        "Unqualified reference drawing. No live Blender, solid, collision, clearance, engineering or manufacturing suitability assessment.",
      ),
    ),
    ("physical_authority", v(false)),
  ])
  let sheet : V = if truthy(dimension_report) {
    merge([obj([]), report, obj([]), dimension_report, obj([])])
  } else {
    report
  }
  return merge([
    obj([]),
    sheet,
    obj([
      (
        "exports",
        obj([("svg", render_drawing(sheet, prop(composed, "vertices"), wires))]),
      ),
    ]),
  ])
}

///|
fn render_drawing(report : V, vertices : V, wires : V) -> V {
  let dimensions : V = coalesce(prop(report, "dimensions"), () => sequence([]))
  let defects : V = coalesce(prop(report, "defects"), () => sequence([]))
  let height : V = combine(
    combine(
      combine(
        if truthy(prop(report, "defects")) {
          combine(
            v(100),
            call(defects, "reduce", [
              v(fn(n : V, e : V) -> V {
                return combine(
                  combine(n, v(48)),
                  v(20.0 * scalar(prop(e, "uses"), "length")),
                )
              }),
              v(0),
            ]),
          )
        } else {
          v(0)
        },
        v(825),
      ),
      v(62.0 * scalar(prop(report, "parts"), "length")),
    ),
    if truthy(prop(dimensions, "length")) {
      combine(v(94), v(scalar(dimensions, "length") * 74.0))
    } else {
      v(0)
    },
  )
  let text : V = v(fn(x : V, y : V, value : V, arg_3 : V, arg_4 : V) -> V {
    let size : V = default_value(arg_3, () => v(14))
    let extra : V = default_value(arg_4, () => v(""))
    return v(
      "<text x=\"" +
      string(x) +
      "\" y=\"" +
      string(y) +
      "\" font-size=\"" +
      string(size) +
      "\"" +
      string(extra) +
      ">" +
      string(invoke(xml.val, [value])) +
      "</text>",
    )
  })
  let panels : V = call(
    call(prop(report, "views"), "map", [
      v(fn(view : V, index : V) -> V {
        let axes : V = prop(lookup(view_specs.val, index), "axes")
        let x : V = combine(v(20), v(470.0 * number(index)))
        let project : V = v(fn(point : V) -> V {
          return sequence([
            combine(
              lookup(prop(view, "sheet_center"), v(0)),
              v(
                (
                  number(lookup(point, lookup(axes, v(0)))) -
                  number(lookup(prop(view, "center_uv_mm"), v(0)))
                ) *
                number(prop(view, "sheet_units_per_mm")),
              ),
            ),
            v(
              number(lookup(prop(view, "sheet_center"), v(1))) -
              (
                number(lookup(point, lookup(axes, v(1)))) -
                number(lookup(prop(view, "center_uv_mm"), v(1)))
              ) *
              number(prop(view, "sheet_units_per_mm")),
            ),
          ])
        })
        let group_6318 : V = prop(prop(view, "bounds_uv_mm"), "min")
        let min_u : V = opt(group_6318, "0")
        let min_v : V = opt(group_6318, "1")
        let group_6356 : V = prop(prop(view, "bounds_uv_mm"), "max")
        let max_u : V = opt(group_6356, "0")
        let max_v : V = opt(group_6356, "1")
        let left : V = v(
          number(lookup(prop(view, "sheet_center"), v(0))) -
          number(lookup(prop(prop(view, "bounds_uv_mm"), "size"), v(0))) *
          number(prop(view, "sheet_units_per_mm")) /
          2.0,
        )
        let right : V = combine(
          lookup(prop(view, "sheet_center"), v(0)),
          v(
            number(lookup(prop(prop(view, "bounds_uv_mm"), "size"), v(0))) *
            number(prop(view, "sheet_units_per_mm")) /
            2.0,
          ),
        )
        let top : V = v(
          number(lookup(prop(view, "sheet_center"), v(1))) -
          number(lookup(prop(prop(view, "bounds_uv_mm"), "size"), v(1))) *
          number(prop(view, "sheet_units_per_mm")) /
          2.0,
        )
        let bottom : V = combine(
          lookup(prop(view, "sheet_center"), v(1)),
          v(
            number(lookup(prop(prop(view, "bounds_uv_mm"), "size"), v(1))) *
            number(prop(view, "sheet_units_per_mm")) /
            2.0,
          ),
        )
        let drawings : V = call(
          call(prop(report, "parts"), "map", [
            v(fn(part : V, p : V) -> V {
              let path : V = call(
                call(prop(lookup(wires, p), "edges"), "map", [
                  v(fn(arg_0 : V) -> V {
                    let group_6876 : V = arg_0
                    let a : V = opt(group_6876, "0")
                    let b : V = opt(group_6876, "1")
                    return v(
                      "M" +
                      string(
                        call(
                          call(invoke(project, [lookup(vertices, a)]), "map", [
                            sheet_number.val,
                          ]),
                          "join",
                          [v(" ")],
                        ),
                      ) +
                      "L" +
                      string(
                        call(
                          call(invoke(project, [lookup(vertices, b)]), "map", [
                            sheet_number.val,
                          ]),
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
              let dots : V = call(
                call(prop(lookup(wires, p), "orphanIndices"), "map", [
                  v(fn(i : V) -> V {
                    let group_7062 : V = invoke(project, [lookup(vertices, i)])
                    let cx : V = opt(group_7062, "0")
                    let cy : V = opt(group_7062, "1")
                    return v(
                      "<circle cx=\"" +
                      string(invoke(sheet_number.val, [cx])) +
                      "\" cy=\"" +
                      string(invoke(sheet_number.val, [cy])) +
                      "\" r=\"2\"/>",
                    )
                  }),
                ]),
                "join",
                [v("")],
              )
              return v(
                "<g data-instance-id=\"" +
                string(invoke(xml.val, [prop(part, "id")])) +
                "\" stroke=\"" +
                string(prop(part, "color")) +
                "\" fill=\"" +
                string(prop(part, "color")) +
                "\"><title>" +
                string(invoke(xml.val, [prop(part, "id")])) +
                "</title><path data-edge-count=\"" +
                string(prop(prop(lookup(wires, p), "edges"), "length")) +
                "\" d=\"" +
                string(path) +
                "\" fill=\"none\" stroke-width=\"1.2\"/>" +
                string(dots) +
                "</g>",
              )
            }),
          ]),
          "join",
          [v("\n")],
        )
        let defect_marks : V = call(
          call(defects, "map", [
            v(fn(edge : V) -> V {
              let group_7492 : V = call(prop(edge, "coordinates_mm"), "map", [
                project,
              ])
              let a : V = opt(group_7492, "0")
              let b : V = opt(group_7492, "1")
              let color : V = lookup(
                obj([
                  ("boundary", v("#bd3a00")),
                  ("nonmanifold", v("#a000b8")),
                  ("inconsistent", v("#0066bb")),
                ]),
                prop(edge, "kind"),
              )
              return v(
                "<g data-defect-id=\"" +
                string(prop(edge, "id")) +
                "\" stroke=\"" +
                string(color) +
                "\" fill=\"" +
                string(color) +
                "\"><title>" +
                string(
                  invoke(xml.val, [
                    v(
                      string(prop(edge, "id")) +
                      " " +
                      string(prop(edge, "kind")) +
                      " · " +
                      string(prop(report, "instance_id")),
                    ),
                  ]),
                ) +
                "</title><path d=\"M" +
                string(
                  call(call(a, "map", [sheet_number.val]), "join", [v(" ")]),
                ) +
                "L" +
                string(
                  call(call(b, "map", [sheet_number.val]), "join", [v(" ")]),
                ) +
                "\" stroke-width=\"3\" fill=\"none\"/>" +
                string(
                  invoke(text, [
                    invoke(sheet_number.val, [
                      combine(
                        v(
                          number(combine(lookup(a, v(0)), lookup(b, v(0)))) /
                          2.0,
                        ),
                        v(5),
                      ),
                    ]),
                    invoke(sheet_number.val, [
                      v(
                        number(combine(lookup(a, v(1)), lookup(b, v(1)))) / 2.0 -
                        5.0,
                      ),
                    ]),
                    prop(edge, "id"),
                    v(11),
                    v(" stroke=\"none\""),
                  ]),
                ) +
                "</g>",
              )
            }),
          ]),
          "join",
          [v("")],
        )
        let annotations : V = call(
          call(dimensions, "map", [
            v(fn(dimension : V, _d : V) -> V {
              let ends : V = call(
                sequence([
                  prop(dimension, "endpoint_a"),
                  prop(dimension, "endpoint_b"),
                ]),
                "map",
                [
                  v(fn(endpoint : V) -> V {
                    return invoke(project, [prop(endpoint, "coordinates_mm")])
                  }),
                ],
              )
              let group_8199 : V = ends
              let a : V = opt(group_8199, "0")
              let b : V = opt(group_8199, "1")
              return v(
                "<g data-named-dimension=\"" +
                string(prop(dimension, "id")) +
                "\" stroke=\"#ad1766\" fill=\"#ad1766\">\n<path d=\"M" +
                string(
                  call(call(a, "map", [sheet_number.val]), "join", [v(" ")]),
                ) +
                "L" +
                string(
                  call(call(b, "map", [sheet_number.val]), "join", [v(" ")]),
                ) +
                "\" stroke-width=\"2\" stroke-dasharray=\"5 3\" fill=\"none\"/>\n" +
                string(
                  call(
                    call(ends, "map", [
                      v(fn(arg_0 : V, i : V) -> V {
                        let group_8444 : V = arg_0
                        let cx : V = opt(group_8444, "0")
                        let cy : V = opt(group_8444, "1")
                        return v(
                          "<circle cx=\"" +
                          string(invoke(sheet_number.val, [cx])) +
                          "\" cy=\"" +
                          string(invoke(sheet_number.val, [cy])) +
                          "\" r=\"4\" fill=\"white\" stroke-width=\"2\"/>" +
                          string(
                            invoke(text, [
                              invoke(sheet_number.val, [combine(cx, v(6))]),
                              invoke(sheet_number.val, [
                                combine(
                                  cy,
                                  if truthy(i) {
                                    v(15)
                                  } else {
                                    v(-8.0)
                                  },
                                ),
                              ]),
                              v(
                                string(prop(dimension, "id")) +
                                string(if truthy(i) { v("B") } else { v("A") }),
                              ),
                              v(11),
                              v(" stroke=\"none\""),
                            ]),
                          ),
                        )
                      }),
                    ]),
                    "join",
                    [v("")],
                  ),
                ) +
                "\n</g>",
              )
            }),
          ]),
          "join",
          [v("\n")],
        )
        return v(
          "<g id=\"view-" +
          string(prop(view, "id")) +
          "\" data-axes=\"" +
          string(call(prop(view, "projected_axes"), "join", [v(",")])) +
          "\">\n<rect x=\"" +
          string(x) +
          "\" y=\"155\" width=\"440\" height=\"480\" rx=\"8\" fill=\"#f8fafb\" stroke=\"#c7d3da\"/>\n" +
          string(
            invoke(text, [combine(x, v(16)), v(184), prop(view, "title"), v(18)]),
          ) +
          "\n" +
          string(
            invoke(text, [
              combine(x, v(16)),
              v(209),
              v(
                "+" +
                string(
                  call(
                    lookup(prop(view, "projected_axes"), v(0)),
                    "toUpperCase",
                    [],
                  ),
                ) +
                " right · +" +
                string(
                  call(
                    lookup(prop(view, "projected_axes"), v(1)),
                    "toUpperCase",
                    [],
                  ),
                ) +
                " up",
              ),
              v(13),
            ]),
          ) +
          "\n" +
          string(drawings) +
          string(annotations) +
          string(defect_marks) +
          "\n<g stroke=\"#637681\" stroke-width=\"1\" fill=\"none\">\n<path data-dimension=\"" +
          string(lookup(prop(view, "projected_axes"), v(0))) +
          "\" d=\"M" +
          string(invoke(sheet_number.val, [left])) +
          " 539V551M" +
          string(invoke(sheet_number.val, [left])) +
          " 545H" +
          string(invoke(sheet_number.val, [right])) +
          "M" +
          string(invoke(sheet_number.val, [right])) +
          " 539V551\"/>\n<path data-dimension=\"" +
          string(lookup(prop(view, "projected_axes"), v(1))) +
          "\" d=\"M" +
          string(combine(x, v(30))) +
          " " +
          string(invoke(sheet_number.val, [top])) +
          "H" +
          string(combine(x, v(42))) +
          "M" +
          string(combine(x, v(36))) +
          " " +
          string(invoke(sheet_number.val, [top])) +
          "V" +
          string(invoke(sheet_number.val, [bottom])) +
          "M" +
          string(combine(x, v(30))) +
          " " +
          string(invoke(sheet_number.val, [bottom])) +
          "H" +
          string(combine(x, v(42))) +
          "\"/>\n</g>\n" +
          string(
            invoke(text, [
              lookup(prop(view, "sheet_center"), v(0)),
              v(567),
              v(
                string(
                  call(
                    lookup(prop(view, "projected_axes"), v(0)),
                    "toUpperCase",
                    [],
                  ),
                ) +
                " span " +
                string(
                  invoke(label_number.val, [v(number(max_u) - number(min_u))]),
                ) +
                " mm",
              ),
              v(14),
              v(" text-anchor=\"middle\""),
            ]),
          ) +
          "\n" +
          string(
            invoke(text, [
              combine(x, v(20)),
              v(370),
              v(
                string(
                  call(
                    lookup(prop(view, "projected_axes"), v(1)),
                    "toUpperCase",
                    [],
                  ),
                ) +
                " span " +
                string(
                  invoke(label_number.val, [v(number(max_v) - number(min_v))]),
                ) +
                " mm",
              ),
              v(14),
              v(
                " text-anchor=\"middle\" transform=\"rotate(-90 " +
                string(combine(x, v(20))) +
                " 370)\"",
              ),
            ]),
          ) +
          "\n" +
          string(
            invoke(text, [
              combine(x, v(16)),
              v(597),
              v(
                string(
                  call(
                    lookup(prop(view, "projected_axes"), v(0)),
                    "toUpperCase",
                    [],
                  ),
                ) +
                ": " +
                string(invoke(label_number.val, [min_u])) +
                " to " +
                string(invoke(label_number.val, [max_u])) +
                " mm",
              ),
              v(12),
            ]),
          ) +
          "\n" +
          string(
            invoke(text, [
              combine(x, v(16)),
              v(619),
              v(
                string(
                  call(
                    lookup(prop(view, "projected_axes"), v(1)),
                    "toUpperCase",
                    [],
                  ),
                ) +
                ": " +
                string(invoke(label_number.val, [min_v])) +
                " to " +
                string(invoke(label_number.val, [max_v])) +
                " mm",
              ),
              v(12),
            ]),
          ) +
          "\n</g>",
        )
      }),
    ]),
    "join",
    [v("\n")],
  )
  let legend : V = call(
    call(prop(report, "parts"), "map", [
      v(fn(part : V, i : V) -> V {
        let y : V = combine(v(731), v(number(i) * 62.0))
        let title : V = v(
          string(combine(i, v(1))) +
          ". " +
          string(prop(part, "id")) +
          " · " +
          string(call(prop(part, "source_format"), "toUpperCase", [])) +
          " (" +
          string(prop(part, "source_units")) +
          ") · XYZ " +
          string(
            call(
              call(prop(prop(part, "bounds"), "size"), "map", [label_number.val]),
              "join",
              [v(" × ")],
            ),
          ) +
          " mm",
        )
        return v(
          "<g data-legend-instance=\"" +
          string(invoke(xml.val, [prop(part, "id")])) +
          "\"><rect x=\"24\" y=\"" +
          string(v(number(y) - 12.0)) +
          "\" width=\"12\" height=\"12\" fill=\"" +
          string(prop(part, "color")) +
          "\"/>\n" +
          string(
            invoke(text, [
              v(46),
              y,
              title,
              v(13),
              if truthy(v(scalar(title, "length") > 160.0)) {
                v(" textLength=\"1345\" lengthAdjust=\"spacingAndGlyphs\"")
              } else {
                v("")
              },
            ]),
          ) +
          "\n" +
          string(
            invoke(text, [
              v(46),
              combine(y, v(20)),
              v("Source SHA-256: " + string(prop(part, "source_sha256"))),
              v(12),
            ]),
          ) +
          "\n" +
          string(
            invoke(text, [
              v(46),
              combine(y, v(38)),
              v(
                string(prop(part, "unique_index_edge_count")) +
                " index edges · " +
                string(prop(part, "unreferenced_vertex_count")) +
                " unreferenced vertex dots · " +
                string(prop(prop(part, "source_losses"), "length")) +
                " source-loss notes in metadata",
              ),
              v(12),
            ]),
          ) +
          "\n</g>",
        )
      }),
    ]),
    "join",
    [v("\n")],
  )
  let footer : V = combine(
    v(741),
    v(scalar(prop(report, "parts"), "length") * 62.0),
  )
  let dimension_ledger : V = if truthy(prop(dimensions, "length")) {
    v(
      "\n" +
      string(
        invoke(text, [
          v(24),
          combine(footer, v(87)),
          v(
            "NAMED VERTEX DIMENSIONS · true 3D distance; dashed view lines are projections",
          ),
          v(18),
        ]),
      ) +
      "\n" +
      string(
        invoke(text, [
          v(24),
          combine(footer, v(110)),
          v(
            "Markers can overlap or coincide. Values below describe selected points only, not minimum separation or tolerances.",
          ),
          v(13),
        ]),
      ) +
      "\n" +
      string(
        call(
          call(dimensions, "map", [
            v(fn(dimension : V, i : V) -> V {
              let y : V = combine(combine(footer, v(140)), v(number(i) * 74.0))
              let endpoint : V = v(fn(value : V) -> V {
                return v(
                  string(prop(value, "instance_id")) +
                  "[" +
                  string(prop(value, "vertex_index")) +
                  "]",
                )
              })
              let title : V = v(
                string(prop(dimension, "id")) +
                ". " +
                string(prop(dimension, "name")) +
                " · 3D distance " +
                string(
                  invoke(label_number.val, [prop(dimension, "distance_mm")]),
                ) +
                " mm",
              )
              return v(
                "<g data-dimension-row=\"" +
                string(prop(dimension, "id")) +
                "\">" +
                string(
                  invoke(text, [
                    v(24),
                    y,
                    title,
                    v(15),
                    if truthy(v(scalar(title, "length") > 125.0)) {
                      v(
                        " textLength=\"1360\" lengthAdjust=\"spacingAndGlyphs\"",
                      )
                    } else {
                      v("")
                    },
                  ]),
                ) +
                "\n" +
                string(
                  invoke(text, [
                    v(24),
                    combine(y, v(22)),
                    v(
                      "A " +
                      string(invoke(endpoint, [prop(dimension, "endpoint_a")])) +
                      " → B " +
                      string(invoke(endpoint, [prop(dimension, "endpoint_b")])) +
                      " · signed B − A: X " +
                      string(
                        invoke(label_number.val, [
                          prop(prop(dimension, "delta_b_minus_a_mm"), "x"),
                        ]),
                      ) +
                      ", Y " +
                      string(
                        invoke(label_number.val, [
                          prop(prop(dimension, "delta_b_minus_a_mm"), "y"),
                        ]),
                      ) +
                      ", Z " +
                      string(
                        invoke(label_number.val, [
                          prop(prop(dimension, "delta_b_minus_a_mm"), "z"),
                        ]),
                      ) +
                      " mm",
                    ),
                    v(12),
                    if truthy(
                        v(
                          number(
                            combine(
                              prop(
                                invoke(endpoint, [prop(dimension, "endpoint_a")]),
                                "length",
                              ),
                              prop(
                                invoke(endpoint, [prop(dimension, "endpoint_b")]),
                                "length",
                              ),
                            ),
                          ) >
                          110.0,
                        ),
                      ) {
                      v(
                        " textLength=\"1320\" lengthAdjust=\"spacingAndGlyphs\"",
                      )
                    } else {
                      v("")
                    },
                  ]),
                ) +
                "\n" +
                string(
                  invoke(text, [
                    v(24),
                    combine(y, v(42)),
                    v(
                      "A XYZ " +
                      string(
                        call(
                          call(
                            prop(
                              prop(dimension, "endpoint_a"),
                              "coordinates_mm",
                            ),
                            "map",
                            [label_number.val],
                          ),
                          "join",
                          [v(", ")],
                        ),
                      ) +
                      " · B XYZ " +
                      string(
                        call(
                          call(
                            prop(
                              prop(dimension, "endpoint_b"),
                              "coordinates_mm",
                            ),
                            "map",
                            [label_number.val],
                          ),
                          "join",
                          [v(", ")],
                        ),
                      ) +
                      " mm",
                    ),
                    v(12),
                  ]),
                ) +
                "\n</g>",
              )
            }),
          ]),
          "join",
          [v("\n")],
        ),
      ) +
      "\n" +
      string(
        invoke(text, [
          v(24),
          v(number(height) - 18.0),
          v(
            "Dimension set SHA-256: " +
            string(prop(report, "dimension_set_sha256")) +
            " · save the companion JSON and editable layout",
          ),
          v(12),
        ]),
      ) +
      "\n",
    )
  } else {
    v("")
  }
  let mut defect_y : V = combine(footer, v(100))
  let defect_ledger : V = if truthy(prop(report, "defects")) {
    combine(
      combine(
        invoke(text, [
          v(24),
          v(number(defect_y) - 22.0),
          v(
            "DEFECT EDGE LOCATORS · " +
            string(prop(report, "instance_id")) +
            " · " +
            string(prop(defects, "length")) +
            " observed edges",
          ),
          v(17),
        ]),
        call(
          call(defects, "map", [
            v(fn(edge : V) -> V {
              let y : V = defect_y
              ({
                defect_y = combine(
                  defect_y,
                  combine(v(48), v(20.0 * scalar(prop(edge, "uses"), "length"))),
                )
                defect_y
              })
              |> ignore
              return combine(
                invoke(text, [
                  v(24),
                  y,
                  v(
                    string(prop(edge, "id")) +
                    " " +
                    string(prop(edge, "kind")) +
                    " · placed XYZ endpoints: " +
                    string(
                      call(
                        call(prop(edge, "coordinates_mm"), "map", [
                          v(fn(p : V) -> V {
                            return call(
                              call(p, "map", [label_number.val]),
                              "join",
                              [v(", ")],
                            )
                          }),
                        ]),
                        "join",
                        [v(" → ")],
                      ),
                    ) +
                    " mm",
                  ),
                  v(12),
                ]),
                call(
                  call(prop(edge, "uses"), "map", [
                    v(fn(use_value : V, i : V) -> V {
                      let l : V = prop(use_value, "source_locator")
                      return invoke(text, [
                        v(24),
                        combine(combine(y, v(20)), v(number(i) * 20.0)),
                        if truthy(v(same(prop(l, "kind"), v("original-obj")))) {
                          v(
                            "Triangle " +
                            string(prop(use_value, "triangle_index")) +
                            " · original OBJ face " +
                            string(prop(l, "face_index")) +
                            ", line " +
                            string(prop(l, "line")) +
                            ", vertex numbers " +
                            string(
                              call(prop(l, "obj_vertex_numbers"), "join", [
                                v(" → "),
                              ]),
                            ) +
                            " (one-based)",
                          )
                        } else {
                          v(
                            "Retained triangle " +
                            string(prop(use_value, "triangle_index")) +
                            ", vertices " +
                            string(
                              call(
                                prop(use_value, "local_vertex_indices"),
                                "join",
                                [v(" → ")],
                              ),
                            ) +
                            " (zero-based); original face mapping unavailable",
                          )
                        },
                        v(12),
                      ])
                    }),
                  ]),
                  "join",
                  [v("")],
                ),
              )
            }),
          ]),
          "join",
          [v("")],
        ),
      ),
      invoke(text, [
        v(24),
        v(number(height) - 18.0),
        v(
          "Exact-coordinate incidence only; no tolerance welding or repair. Original source SHA and locators are embedded in metadata.",
        ),
        v(12),
      ]),
    )
  } else {
    v("")
  }
  return v(
    "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"1440\" height=\"" +
    string(height) +
    "\" viewBox=\"0 0 1440 " +
    string(height) +
    "\" role=\"img\" aria-labelledby=\"drawing-title drawing-description\">\n<title id=\"drawing-title\">" +
    string(
      invoke(xml.val, [
        v(string(prop(report, "name")) + " · three-view reference drawing"),
      ]),
    ) +
    "</title>\n<desc id=\"drawing-description\">" +
    string(
      invoke(xml.val, [
        v(
          string(prop(report, "scale_policy")) +
          ". " +
          string(prop(report, "edge_policy")) +
          ". " +
          string(prop(report, "qualification")),
        ),
      ]),
    ) +
    "</desc>\n<metadata>" +
    string(invoke(xml.val, [call(global_value("JSON"), "stringify", [report])])) +
    "</metadata>\n<rect width=\"1440\" height=\"" +
    string(height) +
    "\" fill=\"white\"/>\n<g fill=\"#18313e\" font-family=\"sans-serif\">\n" +
    string(
      invoke(text, [
        v(24),
        v(38),
        v(string(prop(report, "name")) + " · reference drawing"),
        v(23),
        if truthy(v(scalar(prop(report, "name"), "length") > 70.0)) {
          v(" textLength=\"1360\" lengthAdjust=\"spacingAndGlyphs\"")
        } else {
          v("")
        },
      ]),
    ) +
    "\n" +
    string(
      invoke(text, [
        v(24),
        v(66),
        v(
          "XYZ spans " +
          string(
            call(
              call(prop(prop(report, "bounds"), "size"), "map", [
                label_number.val,
              ]),
              "join",
              [v(" × ")],
            ),
          ) +
          " mm · " +
          string(prop(report, "instance_count")) +
          " instances · Z up · common auto-fit; NOT a print-scale template",
        ),
        v(15),
      ]),
    ) +
    "\n" +
    string(
      invoke(text, [
        v(24),
        v(92),
        v("Layout SHA-256: " + string(prop(report, "layout_sha256"))),
        v(12),
      ]),
    ) +
    "\n" +
    string(
      invoke(text, [
        v(24),
        v(113),
        v("Geometry SHA-256: " + string(prop(report, "geometry_sha256"))),
        v(12),
      ]),
    ) +
    "\n" +
    string(
      invoke(text, [
        v(24),
        v(136),
        v(
          "Reference projection only; no Blender execution. Save the editable layout JSON with this drawing.",
        ),
        v(13),
      ]),
    ) +
    "\n" +
    string(panels) +
    "\n" +
    string(
      invoke(text, [
        v(24),
        v(663),
        v(
          "All triangle edges are shown, including hidden edges and diagonals. Dots mark retained vertices without faces.",
        ),
        v(14),
      ]),
    ) +
    "\n" +
    string(
      invoke(text, [
        v(24),
        v(686),
        if truthy(prop(dimensions, "length")) {
          v(
            "Overall spans describe world-axis bounds. Named vertex observations are in the ledger; neither defines tolerances or physical suitability.",
          )
        } else {
          v(
            "Dimensions describe world-axis bounds, not surface distances, tolerances, collision checks or fabrication instructions.",
          )
        },
        v(14),
      ]),
    ) +
    "\n" +
    string(
      invoke(text, [
        v(24),
        v(712),
        v("PLACED REFERENCES · original source identities"),
        v(13),
      ]),
    ) +
    "\n" +
    string(legend) +
    "\n" +
    string(
      invoke(text, [
        v(24),
        footer,
        v(
          "Projection discards depth; colors identify instances, not source materials. Overlapping lines do not prove contact.",
        ),
        v(14),
      ]),
    ) +
    "\n" +
    string(
      invoke(text, [
        v(24),
        combine(footer, v(24)),
        v(
          "Labels use 9 significant digits. Exact bounds, transforms, source losses and view mapping are embedded in metadata.",
        ),
        v(14),
      ]),
    ) +
    "\n" +
    string(
      invoke(text, [
        v(24),
        combine(footer, v(48)),
        prop(report, "qualification"),
        v(13),
      ]),
    ) +
    string(dimension_ledger) +
    string(defect_ledger) +
    "\n</g></svg>\n",
  )
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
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
  label_number.val = v(fn(value : V) -> V {
    return call(
      invoke(global_value("Number"), [call(value, "toPrecision", [v(9)])]),
      "toString",
      [],
    )
  })
  sheet_number.val = v(fn(value : V) -> V {
    return call(
      invoke(global_value("Number"), [call(value, "toFixed", [v(6)])]),
      "toString",
      [],
    )
  })
  colors.val = sequence([
    v("#146b82"),
    v("#a7461b"),
    v("#5d3a92"),
    v("#287448"),
    v("#9a335f"),
    v("#756016"),
    v("#2459ad"),
    v("#935328"),
    v("#77588a"),
    v("#38716d"),
    v("#963745"),
    v("#586823"),
    v("#4e5c91"),
    v("#77572d"),
    v("#86527c"),
    v("#4c6c53"),
  ])
  view_specs.val = sequence([
    obj([
      ("id", v("top")),
      ("name", v("Top · looking from +Z")),
      ("axes", sequence([v(0), v(1)])),
      ("direction", sequence([v(0), v(0), v(-1.0)])),
    ]),
    obj([
      ("id", v("front")),
      ("name", v("Front · looking from −Y")),
      ("axes", sequence([v(0), v(2)])),
      ("direction", sequence([v(0), v(1), v(0)])),
    ]),
    obj([
      ("id", v("right")),
      ("name", v("Right · looking from +X")),
      ("axes", sequence([v(1), v(2)])),
      ("direction", sequence([v(-1.0), v(0), v(0)])),
    ]),
  ])
  axis_names.val = sequence([v("X"), v("Y"), v("Z")])
  obj([
    ("referenceWireframe", v(reference_wireframe)),
    ("drawReferenceLayout", v(draw_reference_layout)),
    ("drawComposedReferenceLayout", v(draw_composed_reference_layout)),
  ])
}
