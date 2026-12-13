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
}

///|
let xml : Ref[V] = Ref(undef())

///|
let number_value : Ref[V] = Ref(undef())

///|
let csv : Ref[V] = Ref(undef())

///|
fn section_csv(section : V) -> V {
  let fields : V = sequence([
    v("record_type"),
    v("section_sha256"),
    v("source_sha256"),
    v("transformed_mesh_sha256"),
    v("transform_sha256"),
    v("units"),
    v("axis"),
    v("position_mm"),
    v("tolerance_mm"),
    v("status"),
    v("coplanar_triangles"),
    v("point_contact_count"),
    v("segment_id"),
    v("start_x_mm"),
    v("start_y_mm"),
    v("start_z_mm"),
    v("end_x_mm"),
    v("end_y_mm"),
    v("end_z_mm"),
    v("length_mm"),
    v("triangle_ids"),
    v("transform_json"),
  ])
  let identity : V = sequence([
    prop(section, "section_sha256"),
    prop(section, "source_sha256"),
    prop(section, "transformed_mesh_sha256"),
    prop(section, "transform_sha256"),
    prop(section, "units"),
    prop(prop(section, "plane"), "axis"),
    prop(prop(section, "plane"), "position_mm"),
    prop(section, "tolerance_mm"),
    prop(section, "status"),
    prop(prop(section, "diagnostics"), "coplanar_triangles"),
    prop(section, "point_contact_count"),
  ])
  let rows : V = sequence(
    spread([
      sequence([
        sequence(
          spread([
            sequence([v("metadata")]),
            v(call(global_value("Array"), "from", [identity])),
            v(
              call(global_value("Array"), "from", [
                call(invoke(global_value("Array"), [v(9)]), "fill", [v("")]),
              ]),
            ),
            sequence([
              call(global_value("JSON"), "stringify", [
                prop(section, "transform"),
              ]),
            ]),
          ]).cast(),
        ),
      ]),
      v(
        call(global_value("Array"), "from", [
          call(prop(section, "segments"), "map", [
            v(fn(line : V, i : V) -> V {
              return sequence(
                spread([
                  sequence([v("segment")]),
                  v(call(global_value("Array"), "from", [identity])),
                  sequence([i]),
                  v(
                    call(global_value("Array"), "from", [prop(line, "start_mm")]),
                  ),
                  v(call(global_value("Array"), "from", [prop(line, "end_mm")])),
                  sequence([prop(line, "length_mm")]),
                  sequence([call(prop(line, "triangle_ids"), "join", [v(";")])]),
                  sequence([
                    call(global_value("JSON"), "stringify", [
                      prop(section, "transform"),
                    ]),
                  ]),
                ]).cast(),
              )
            }),
          ]),
        ]),
      ),
    ]).cast(),
  )
  return combine(
    combine(
      combine(call(fields, "join", [v(",")]), v("\r\n")),
      call(
        call(rows, "map", [
          v(fn(row : V) -> V {
            return call(call(row, "map", [csv.val]), "join", [v(",")])
          }),
        ]),
        "join",
        [v("\r\n")],
      ),
    ),
    v("\r\n"),
  )
}

///|
fn section_svg(section : V) -> V {
  let bounds : V = prop(section, "bounds_uv_mm")
  let size : V = coalesce(opt(bounds, "size"), () => sequence([v(0), v(0)]))
  let extent : V = call(
    global_value("Math"),
    "max",
    spread([
      v(call(global_value("Array"), "from", [size])),
      sequence([v(1.0e-12)]),
    ]).cast(),
  )
  let scale : V = v(380.0 / number(extent))
  let center : V = if truthy(bounds) {
    call(prop(bounds, "min"), "map", [
      v(fn(n : V, i : V) -> V {
        return combine(n, v(number(lookup(size, i)) / 2.0))
      }),
    ])
  } else {
    sequence([v(0), v(0)])
  }
  let point : V = v(fn(p : V) -> V {
    return sequence([
      combine(
        v(500),
        v(
          (number(lookup(p, v(0))) - number(lookup(center, v(0)))) *
          number(scale),
        ),
      ),
      v(
        320.0 -
        (number(lookup(p, v(1))) - number(lookup(center, v(1)))) * number(scale),
      ),
    ])
  })
  let group_1788 : V = call(
    prop(prop(section, "plane"), "projected_axes"),
    "map",
    [v(fn(n : V) -> V { return call(n, "toUpperCase", []) })],
  )
  let u : V = opt(group_1788, "0")
  let v_value : V = opt(group_1788, "1")
  let title : V = v(
    string(prop(section, "name")) +
    ": " +
    string(call(prop(prop(section, "plane"), "axis"), "toUpperCase", [])) +
    " = " +
    string(
      invoke(number_value.val, [prop(prop(section, "plane"), "position_mm")]),
    ) +
    " mm",
  )
  let lines : V = call(
    call(prop(section, "segments"), "map", [
      v(fn(line : V) -> V {
        let group_2024 : V = invoke(point, [prop(line, "start_uv_mm")])
        let x1 : V = opt(group_2024, "0")
        let y1 : V = opt(group_2024, "1")
        let group_2060 : V = invoke(point, [prop(line, "end_uv_mm")])
        let x2 : V = opt(group_2060, "0")
        let y2 : V = opt(group_2060, "1")
        return v(
          "<line" +
          string(
            if truthy(prop(line, "instance_id")) {
              v(
                " data-instance-id=\"" +
                string(invoke(xml.val, [prop(line, "instance_id")])) +
                "\"",
              )
            } else {
              v("")
            },
          ) +
          " x1=\"" +
          string(x1) +
          "\" y1=\"" +
          string(y1) +
          "\" x2=\"" +
          string(x2) +
          "\" y2=\"" +
          string(y2) +
          "\">" +
          string(
            if truthy(prop(line, "instance_id")) {
              v(
                "<title>" +
                string(
                  invoke(xml.val, [
                    v(
                      string(prop(line, "instance_id")) +
                      "; source triangles " +
                      string(
                        call(prop(line, "triangle_ids"), "join", [v(", ")]),
                      ),
                    ),
                  ]),
                ) +
                "</title>",
              )
            } else {
              v("")
            },
          ) +
          "</line>",
        )
      }),
    ]),
    "join",
    [v("\n")],
  )
  let dots : V = call(
    call(prop(section, "point_contacts"), "map", [
      v(fn(contact : V) -> V {
        let group_2444 : V = invoke(point, [prop(contact, "uv_mm")])
        let cx : V = opt(group_2444, "0")
        let cy : V = opt(group_2444, "1")
        return v(
          "<circle" +
          string(
            if truthy(prop(contact, "instance_id")) {
              v(
                " data-instance-id=\"" +
                string(invoke(xml.val, [prop(contact, "instance_id")])) +
                "\"",
              )
            } else {
              v("")
            },
          ) +
          " cx=\"" +
          string(cx) +
          "\" cy=\"" +
          string(cy) +
          "\" r=\"3\">" +
          string(
            if truthy(prop(contact, "instance_id")) {
              v(
                "<title>" +
                string(
                  invoke(xml.val, [
                    v(
                      string(prop(contact, "instance_id")) +
                      "; source triangles " +
                      string(
                        call(prop(contact, "triangle_ids"), "join", [v(", ")]),
                      ),
                    ),
                  ]),
                ) +
                "</title>",
              )
            } else {
              v("")
            },
          ) +
          "</circle>",
        )
      }),
    ]),
    "join",
    [v("\n")],
  )
  let label : V = v(fn(y : V, text : V, arg_2 : V) -> V {
    let font : V = default_value(arg_2, () => v(14))
    return v(
      "<text x=\"24\" y=\"" +
      string(y) +
      "\" font-size=\"" +
      string(font) +
      "\">" +
      string(invoke(xml.val, [text])) +
      "</text>",
    )
  })
  return v(
    "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"1000\" height=\"730\" viewBox=\"0 0 1000 730\" role=\"img\" aria-labelledby=\"title description\">\n<title id=\"title\">" +
    string(invoke(xml.val, [title])) +
    "</title>\n<desc id=\"description\">" +
    string(invoke(xml.val, [prop(section, "qualification")])) +
    " " +
    string(invoke(xml.val, [prop(section, "coplanar_policy")])) +
    "</desc>\n<metadata>" +
    string(
      invoke(xml.val, [call(global_value("JSON"), "stringify", [section])]),
    ) +
    "</metadata>\n<rect width=\"1000\" height=\"730\" fill=\"#fff\"/>\n<g fill=\"#18313e\" font-family=\"sans-serif\">\n" +
    string(invoke(label, [v(32), title, v(22)])) +
    "\n" +
    string(
      invoke(label, [
        v(58),
        v(
          string(prop(section, "segment_count")) +
          " segments · " +
          string(prop(section, "point_contact_count")) +
          " point contacts · " +
          string(prop(prop(section, "diagnostics"), "coplanar_triangles")) +
          " coplanar triangles omitted",
        ),
      ]),
    ) +
    "\n" +
    string(
      invoke(label, [
        v(82),
        v(
          string(u) +
          " increases right; " +
          string(v_value) +
          " increases up. Units mm. Diagram auto-fitted; not a print-scale template.",
        ),
      ]),
    ) +
    "\n<g stroke=\"#137c70\" stroke-width=\"2\" fill=\"none\">" +
    string(lines) +
    "</g>\n<g fill=\"#b44b00\">" +
    string(dots) +
    "</g>\n" +
    string(
      if truthy(v(!truthy(bounds))) {
        invoke(label, [
          v(300),
          if truthy(v(same(prop(section, "status"), v("coplanar-only")))) {
            v("Coplanar triangles omitted. No finite segment section shown.")
          } else {
            v("No triangle intersection at this plane.")
          },
          v(18),
        ])
      } else {
        v("")
      },
    ) +
    "\n" +
    string(
      invoke(label, [
        v(548),
        if truthy(bounds) {
          v(
            string(u) +
            ": " +
            string(
              invoke(number_value.val, [lookup(prop(bounds, "min"), v(0))]),
            ) +
            " to " +
            string(
              invoke(number_value.val, [lookup(prop(bounds, "max"), v(0))]),
            ) +
            " mm; " +
            string(v_value) +
            ": " +
            string(
              invoke(number_value.val, [lookup(prop(bounds, "min"), v(1))]),
            ) +
            " to " +
            string(
              invoke(number_value.val, [lookup(prop(bounds, "max"), v(1))]),
            ) +
            " mm; spans " +
            string(
              call(call(size, "map", [number_value.val]), "join", [v(" × ")]),
            ) +
            " mm",
          )
        } else {
          v("No section bounds")
        },
      ]),
    ) +
    "\n" +
    string(
      invoke(label, [
        v(572),
        v(
          "Segment-length sum: " +
          string(
            invoke(number_value.val, [prop(section, "segment_length_sum_mm")]),
          ) +
          " mm. Tolerance: " +
          string(invoke(number_value.val, [prop(section, "tolerance_mm")])) +
          " mm. No closed contours inferred.",
        ),
      ]),
    ) +
    "\n" +
    string(
      invoke(label, [
        v(599),
        if truthy(prop(section, "layout_sha256")) {
          v("Layout SHA-256: " + string(prop(section, "layout_sha256")))
        } else {
          v(
            "Source " +
            string(call(prop(section, "source_format"), "toUpperCase", [])) +
            " (" +
            string(prop(section, "source_units")) +
            "): " +
            string(prop(section, "source_sha256")),
          )
        },
        v(12),
      ]),
    ) +
    "\n" +
    string(
      invoke(label, [
        v(620),
        v(
          "Transformed mesh SHA-256: " +
          string(
            coalesce(prop(section, "geometry_sha256"), () => {
              prop(section, "transformed_mesh_sha256")
            }),
          ),
        ),
        v(12),
      ]),
    ) +
    "\n" +
    string(
      invoke(label, [
        v(641),
        if truthy(prop(section, "layout_sha256")) {
          v(
            string(prop(section, "instance_count")) +
            " independent instances; per-instance identities and tolerances in metadata. Tolerance above is maximum.",
          )
        } else {
          v("Transform SHA-256: " + string(prop(section, "transform_sha256")))
        },
        v(12),
      ]),
    ) +
    "\n" +
    string(
      invoke(label, [
        v(662),
        v("Section SHA-256: " + string(prop(section, "section_sha256"))),
        v(12),
      ]),
    ) +
    "\n" +
    string(
      invoke(label, [
        v(687),
        v(
          "Coplanar facets are omitted; neighboring on-plane edges can remain. Point contacts are orange.",
        ),
        v(13),
      ]),
    ) +
    "\n" +
    string(
      invoke(label, [
        v(710),
        v(
          "Unqualified reference geometry. No solid, watertightness or manufacturing suitability assessment.",
        ),
        v(13),
      ]),
    ) +
    "\n</g></svg>\n",
  )
}

///|
fn layout_section_csv(section : V) -> V {
  let fields : V = sequence([
    v("record_type"),
    v("section_sha256"),
    v("layout_sha256"),
    v("geometry_sha256"),
    v("instance_id"),
    v("source_sha256"),
    v("transform_sha256"),
    v("transformed_mesh_sha256"),
    v("part_section_sha256"),
    v("units"),
    v("axis"),
    v("position_mm"),
    v("tolerance_mm"),
    v("status"),
    v("coplanar_triangles"),
    v("observation_id"),
    v("observation_json"),
    v("transform_json"),
  ])
  let rows : V = sequence([])
  for part in entries(prop(section, "parts")) {
    let identity : V = sequence([
      prop(section, "section_sha256"),
      prop(section, "layout_sha256"),
      prop(section, "geometry_sha256"),
      prop(part, "instance_id"),
      prop(part, "source_sha256"),
      prop(part, "transform_sha256"),
      prop(part, "transformed_mesh_sha256"),
      prop(part, "section_sha256"),
      prop(section, "units"),
      prop(prop(section, "plane"), "axis"),
      prop(prop(section, "plane"), "position_mm"),
      prop(part, "tolerance_mm"),
      prop(part, "status"),
      prop(prop(part, "diagnostics"), "coplanar_triangles"),
    ])
    call(rows, "push", [
      sequence(
        spread([
          sequence([v("metadata")]),
          v(call(global_value("Array"), "from", [identity])),
          sequence([v("")]),
          sequence([
            call(global_value("JSON"), "stringify", [
              obj([
                ("diagnostics", prop(part, "diagnostics")),
                ("point_contact_count", prop(part, "point_contact_count")),
                ("triangle_range", prop(part, "triangle_range")),
                ("qualification", prop(section, "qualification")),
                ("coplanar_policy", prop(section, "coplanar_policy")),
              ]),
            ]),
          ]),
          sequence([
            call(global_value("JSON"), "stringify", [prop(part, "transform")]),
          ]),
        ]).cast(),
      ),
    ])
    |> ignore
    for
      element_6356 in entries(
        sequence([
          sequence([v("segment"), prop(part, "segments")]),
          sequence([v("point-contact"), prop(part, "point_contacts")]),
        ]),
      ) {
      let group_6356 : V = element_6356
      let type_value : V = opt(group_6356, "0")
      let items : V = opt(group_6356, "1")
      for element_6462 in entries(call(items, "entries", [])) {
        let group_6462 : V = element_6462
        let index : V = opt(group_6462, "0")
        let item : V = opt(group_6462, "1")
        call(rows, "push", [
          sequence(
            spread([
              sequence([type_value]),
              v(call(global_value("Array"), "from", [identity])),
              sequence([index]),
              sequence([
                call(global_value("JSON"), "stringify", [
                  merge([
                    obj([]),
                    item,
                    obj([
                      (
                        "layout_triangle_ids",
                        call(prop(item, "triangle_ids"), "map", [
                          v(fn(id : V) -> V {
                            return combine(
                              id,
                              prop(prop(part, "triangle_range"), "start"),
                            )
                          }),
                        ]),
                      ),
                    ]),
                  ]),
                ]),
              ]),
              sequence([
                call(global_value("JSON"), "stringify", [
                  prop(part, "transform"),
                ]),
              ]),
            ]).cast(),
          ),
        ])
        |> ignore
      }
    }
  }
  return combine(
    combine(
      combine(call(fields, "join", [v(",")]), v("\r\n")),
      call(
        call(rows, "map", [
          v(fn(row : V) -> V {
            return call(call(row, "map", [csv.val]), "join", [v(",")])
          }),
        ]),
        "join",
        [v("\r\n")],
      ),
    ),
    v("\r\n"),
  )
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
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
  number_value.val = v(fn(value : V) -> V {
    return call(
      invoke(global_value("Number"), [call(value, "toPrecision", [v(9)])]),
      "toString",
      [],
    )
  })
  csv.val = v(fn(value : V) -> V {
    return v(
      "\"" +
      string(
        call(invoke(global_value("String"), [value]), "replaceAll", [
          v("\""),
          v("\"\""),
        ]),
      ) +
      "\"",
    )
  })
  obj([
    ("sectionCsv", v(section_csv)),
    ("sectionSvg", v(section_svg)),
    ("layoutSectionCsv", v(layout_section_csv)),
  ])
}
