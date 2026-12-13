///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  call,
  invoke,
  put,
  lookup,
  truthy,
  number,
  combine,
  obj,
  without,
  merge,
  sequence,
  spread,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let hash : Ref[V] = Ref(undef())

///|
fn section_reference_layout(layout : V, plane : V) -> V {
  let composed : V = invoke(
    prop(prop(api_bindings, "dependency_3"), "composeReferenceLayout"),
    [layout],
  )
  let parts : V = call(prop(prop(composed, "layout"), "instances"), "map", [
    v(fn(instance : V, index : V) -> V {
      let group_791 : V = invoke(
        prop(prop(api_bindings, "dependency_4"), "sectionReferenceMesh"),
        [
          merge([
            obj([]),
            prop(instance, "source"),
            obj([("transform", prop(instance, "transform")), ("section", plane)]),
          ]),
        ],
      )
      let _ignored : V = prop(group_791, "exports")
      let section : V = without(group_791, ["exports"])
      return merge([
        obj([
          ("instance_id", prop(instance, "id")),
          (
            "triangle_range",
            prop(lookup(prop(composed, "parts"), index), "triangle_range"),
          ),
        ]),
        section,
        obj([]),
      ])
    }),
  ])
  let flatten : V = v(fn(field : V) -> V {
    return call(parts, "flatMap", [
      v(fn(part : V) -> V {
        return call(lookup(part, field), "map", [
          v(fn(observation : V) -> V {
            return merge([
              obj([
                ("instance_id", prop(part, "instance_id")),
                ("source_sha256", prop(part, "source_sha256")),
                (
                  "transformed_mesh_sha256",
                  prop(part, "transformed_mesh_sha256"),
                ),
                ("transform_sha256", prop(part, "transform_sha256")),
                ("part_section_sha256", prop(part, "section_sha256")),
              ]),
              observation,
              obj([
                (
                  "layout_triangle_ids",
                  call(prop(observation, "triangle_ids"), "map", [
                    v(fn(id : V) -> V {
                      return combine(
                        id,
                        prop(prop(part, "triangle_range"), "start"),
                      )
                    }),
                  ]),
                ),
              ]),
            ])
          }),
        ])
      }),
    ])
  })
  let segments : V = invoke(flatten, [v("segments")])
  let point_contacts : V = invoke(flatten, [v("point_contacts")])
  let diagnostics : V = call(global_value("Object"), "fromEntries", [
    call(
      call(global_value("Object"), "keys", [
        prop(lookup(parts, v(0)), "diagnostics"),
      ]),
      "map",
      [
        v(fn(key : V) -> V {
          return sequence([
            key,
            call(parts, "reduce", [
              v(fn(sum : V, part : V) -> V {
                return combine(sum, lookup(prop(part, "diagnostics"), key))
              }),
              v(0),
            ]),
          ])
        }),
      ],
    ),
  ])
  let bounds : V = call(
    call(parts, "map", [
      v(fn(part : V) -> V { return prop(part, "bounds_uv_mm") }),
    ]),
    "filter",
    [global_value("Boolean")],
  )
  let bounds_uv_mm : V = if truthy(prop(bounds, "length")) {
    obj([
      (
        "min",
        call(sequence([v(0), v(1)]), "map", [
          v(fn(i : V) -> V {
            return call(
              global_value("Math"),
              "min",
              spread([
                v(
                  call(global_value("Array"), "from", [
                    call(bounds, "map", [
                      v(fn(b : V) -> V { return lookup(prop(b, "min"), i) }),
                    ]),
                  ]),
                ),
              ]).cast(),
            )
          }),
        ]),
      ),
      (
        "max",
        call(sequence([v(0), v(1)]), "map", [
          v(fn(i : V) -> V {
            return call(
              global_value("Math"),
              "max",
              spread([
                v(
                  call(global_value("Array"), "from", [
                    call(bounds, "map", [
                      v(fn(b : V) -> V { return lookup(prop(b, "max"), i) }),
                    ]),
                  ]),
                ),
              ]).cast(),
            )
          }),
        ]),
      ),
    ])
  } else {
    absent
  }
  if truthy(bounds_uv_mm) {
    put(
      bounds_uv_mm,
      "size",
      call(prop(bounds_uv_mm, "max"), "map", [
        v(fn(n : V, i : V) -> V {
          return v(number(n) - number(lookup(prop(bounds_uv_mm, "min"), i)))
        }),
      ]),
    )
    |> ignore
  }
  let result_value : V = obj([
    ("contract_id", v("moonmold.reference-layout-section.v1")),
    ("name", prop(composed, "name")),
    ("layout_sha256", prop(composed, "layout_sha256")),
    ("geometry_sha256", prop(composed, "geometry_sha256")),
    ("units", v("mm")),
    ("coordinate_frame", prop(lookup(parts, v(0)), "coordinate_frame")),
    ("plane", prop(lookup(parts, v(0)), "plane")),
    ("instance_count", prop(parts, "length")),
    ("parts", parts),
    (
      "tolerance_mm",
      call(
        global_value("Math"),
        "max",
        spread([
          v(
            call(global_value("Array"), "from", [
              call(parts, "map", [
                v(fn(part : V) -> V { return prop(part, "tolerance_mm") }),
              ]),
            ]),
          ),
        ]).cast(),
      ),
    ),
    (
      "tolerance_policy",
      v(
        "Tolerance computed independently per placed instance; aggregate value is the maximum, not a layout-wide intersection tolerance",
      ),
    ),
    ("coplanar_policy", prop(lookup(parts, v(0)), "coplanar_policy")),
    (
      "duplicate_policy",
      v(
        "Exact duplicate segments merge only within each instance, never across instances; local and layout triangle IDs are zero-based",
      ),
    ),
    (
      "status",
      if truthy(prop(segments, "length")) {
        v("segments")
      } else if truthy(prop(point_contacts, "length")) {
        v("point-contact")
      } else if truthy(prop(diagnostics, "coplanar_triangles")) {
        v("coplanar-only")
      } else {
        v("empty")
      },
    ),
    ("segment_count", prop(segments, "length")),
    ("point_contact_count", prop(point_contacts, "length")),
    ("source_triangle_count", prop(composed, "triangle_count")),
    ("diagnostics", diagnostics),
    ("bounds_uv_mm", bounds_uv_mm),
    (
      "segment_length_sum_mm",
      call(parts, "reduce", [
        v(fn(sum : V, part : V) -> V {
          return combine(sum, prop(part, "segment_length_sum_mm"))
        }),
        v(0),
      ]),
    ),
    ("segments", segments),
    ("point_contacts", point_contacts),
    (
      "qualification",
      v(
        "Unqualified placed reference layout section. No collision, clearance, closed contour, area, solid, engineering, watertightness or manufacturing suitability assessment.",
      ),
    ),
    ("physical_authority", v(false)),
  ])
  put(result_value, "section_sha256", invoke(hash.val, [result_value]))
  |> ignore
  return merge([
    obj([]),
    result_value,
    obj([
      (
        "exports",
        obj([
          (
            "dxf",
            invoke(prop(prop(api_bindings, "dependency_0"), "sectionDxf"), [
              result_value,
            ]),
          ),
          (
            "svg",
            invoke(prop(prop(api_bindings, "dependency_5"), "sectionSvg"), [
              result_value,
            ]),
          ),
          (
            "csv",
            invoke(
              prop(prop(api_bindings, "dependency_5"), "layoutSectionCsv"),
              [result_value],
            ),
          ),
        ]),
      ),
    ]),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  hash.val = v(fn(value : V) -> V {
    return call(
      call(
        invoke(prop(prop(api_bindings, "dependency_1"), "createHash"), [
          v("sha256"),
        ]),
        "update",
        [
          invoke(prop(prop(api_bindings, "dependency_2"), "canonicalJson"), [
            value,
          ]),
        ],
      ),
      "digest",
      [v("hex")],
    )
  })
  obj([("sectionReferenceLayout", v(section_reference_layout))])
}
