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
  combine,
  obj,
  merge,
  sequence,
  entries,
  spread,
  coalesce,
  scalar,
}

///|
fn section_dxf(section : V) -> V {
  let parts : V = coalesce(prop(section, "parts"), () => {
    sequence([merge([obj([]), section, obj([("instance_id", v("reference"))])])])
  })
  let layers : V = call(parts, "map", [
    v(fn(part : V, index : V) -> V {
      return obj([
        (
          "name",
          call(
            v(
              "MM_" +
              string(
                call(
                  invoke(global_value("String"), [combine(index, v(1))]),
                  "padStart",
                  [v(2), v("0")],
                ),
              ) +
              "_" +
              string(
                call(prop(part, "instance_id"), "replace", [
                  make(global_value("RegExp"), [v("[^A-Za-z0-9_-]"), v("g")]),
                  v("_"),
                ]),
              ),
            ),
            "slice",
            [v(0), v(31)],
          ),
        ),
        ("instance_id", prop(part, "instance_id")),
        ("source_sha256", prop(part, "source_sha256")),
        ("transform_sha256", prop(part, "transform_sha256")),
        ("section_sha256", prop(part, "section_sha256")),
        ("status", prop(part, "status")),
        ("segment_count", prop(part, "segment_count")),
        ("point_contact_count", prop(part, "point_contact_count")),
        (
          "coplanar_triangles",
          prop(prop(part, "diagnostics"), "coplanar_triangles"),
        ),
      ])
    }),
  ])
  let metadata : V = merge([
    obj([
      ("contract_id", v("moonmold.reference-section-dxf.v1")),
      ("version", v("AC1015")),
      ("units", v("mm")),
      ("section_sha256", prop(section, "section_sha256")),
    ]),
    if truthy(prop(section, "layout_sha256")) {
      obj([
        ("layout_sha256", prop(section, "layout_sha256")),
        ("geometry_sha256", prop(section, "geometry_sha256")),
      ])
    } else {
      obj([
        ("source_sha256", prop(section, "source_sha256")),
        ("transformed_mesh_sha256", prop(section, "transformed_mesh_sha256")),
      ])
    },
    obj([
      ("plane", prop(section, "plane")),
      ("layers", layers),
      (
        "projection",
        v(
          "DXF X = first projected axis, Y = second projected axis, Z = 0; world origin retained; no auto-fit, shift, reflection or rounding",
        ),
      ),
      (
        "losses",
        sequence([
          v(
            "Normal-axis coordinate is replaced by zero; original plane remains in metadata and section JSON",
          ),
          v(
            "Independent LINE segments and POINT contacts; no closed contours, joining or coplanar faces",
          ),
          v(
            "Comments may be discarded by CAD tools; keep the section JSON for full triangle lineage and tolerance",
          ),
        ]),
      ),
      ("qualification", prop(section, "qualification")),
      ("physical_authority", v(false)),
    ]),
  ])
  let lines : V = sequence([])
  let pair : V = v(fn(code : V, value : V) -> V {
    call(lines, "push", [
      invoke(global_value("String"), [code]),
      invoke(global_value("String"), [value]),
    ])
    |> ignore
    undef()
  })
  let values : V = @host.wrap_method(fn(_receiver : V, args_list : V) -> V {
    let entries_value : V = @host.call(args_list, "slice", [@host.v(0)])
    for i = v(0)
        truthy(v(number(i) < scalar(entries_value, "length")))
        i = combine(i, v(2)) {
      invoke(pair, [
        lookup(entries_value, i),
        lookup(entries_value, combine(i, v(1))),
      ])
      |> ignore
    }
    undef()
  })
  let mut next_handle : V = v(16)
  let handle : V = v(fn() -> V {
    return call(
      call(
        {
          let prior = next_handle
          ({
            next_handle = combine(next_handle, v(1))
            next_handle
          })
          |> ignore
          prior
        },
        "toString",
        [v(16)],
      ),
      "toUpperCase",
      [],
    )
  })
  let ltype_table : V = invoke(handle, [])
  let continuous : V = invoke(handle, [])
  let byblock : V = invoke(handle, [])
  let bylayer : V = invoke(handle, [])
  let layer_table : V = invoke(handle, [])
  let layer_handles : V = call(
    sequence(
      spread([
        sequence([v("0")]),
        v(
          call(global_value("Array"), "from", [
            call(layers, "map", [
              v(fn(layer : V) -> V { return prop(layer, "name") }),
            ]),
          ]),
        ),
      ]).cast(),
    ),
    "map",
    [v(fn() -> V { return invoke(handle, []) })],
  )
  let block_table : V = invoke(handle, [])
  let model : V = invoke(handle, [])
  let paper : V = invoke(handle, [])
  let block_handles : V = sequence([
    sequence([invoke(handle, []), invoke(handle, [])]),
    sequence([invoke(handle, []), invoke(handle, [])]),
  ])
  let entity_count : V = combine(
    prop(section, "segment_count"),
    prop(section, "point_contact_count"),
  )
  invoke(values, [
    v(0),
    v("SECTION"),
    v(2),
    v("HEADER"),
    v(9),
    v("$ACADVER"),
    v(1),
    v("AC1015"),
    v(9),
    v("$DWGCODEPAGE"),
    v(3),
    v("ANSI_1252"),
    v(9),
    v("$HANDSEED"),
    v(5),
    call(
      call(combine(next_handle, entity_count), "toString", [v(16)]),
      "toUpperCase",
      [],
    ),
    v(9),
    v("$INSUNITS"),
    v(70),
    v(4),
    v(9),
    v("$MEASUREMENT"),
    v(70),
    v(1),
    v(9),
    v("$LUNITS"),
    v(70),
    v(2),
    v(9),
    v("$LUPREC"),
    v(70),
    v(8),
    v(9),
    v("$PDMODE"),
    v(70),
    v(3),
    v(9),
    v("$PDSIZE"),
    v(40),
    v(-2.0),
  ])
  |> ignore
  for
    element_2941 in entries(
      sequence([
        sequence([
          v("$EXTMIN"),
          coalesce(opt(prop(section, "bounds_uv_mm"), "min"), () => {
            sequence([v(0), v(0)])
          }),
        ]),
        sequence([
          v("$EXTMAX"),
          coalesce(opt(prop(section, "bounds_uv_mm"), "max"), () => {
            sequence([v(0), v(0)])
          }),
        ]),
      ]),
    ) {
    let group_2941 : V = element_2941
    let key : V = opt(group_2941, "0")
    let point : V = opt(group_2941, "1")
    invoke(values, [
      v(9),
      key,
      v(10),
      lookup(point, v(0)),
      v(20),
      lookup(point, v(1)),
      v(30),
      v(0),
    ])
    |> ignore
  }
  invoke(pair, [
    v(999),
    v(
      "MoonMold digital reference section. One drawing unit = 1 mm. Not fabrication authority.",
    ),
  ])
  |> ignore
  let encoded : V = call(
    call(global_value("JSON"), "stringify", [metadata]),
    "replace",
    [
      make(global_value("RegExp"), [v("[\\u007f-\\uffff]"), v("g")]),
      v(fn(c : V) -> V {
        return v(
          "\\u" +
          string(
            call(
              call(call(c, "charCodeAt", [v(0)]), "toString", [v(16)]),
              "padStart",
              [v(4), v("0")],
            ),
          ),
        )
      }),
    ],
  )
  for i = v(0)
      truthy(v(number(i) < scalar(encoded, "length")))
      i = combine(i, v(230)) {
    invoke(pair, [
      v(999),
      combine(v("MM_META "), call(encoded, "slice", [i, combine(i, v(230))])),
    ])
    |> ignore
  }
  invoke(values, [v(0), v("ENDSEC"), v(0), v("SECTION"), v(2), v("TABLES")])
  |> ignore
  let table : V = v(fn(name : V, id : V, count : V) -> V {
    return invoke(values, [
      v(0),
      v("TABLE"),
      v(2),
      name,
      v(5),
      id,
      v(330),
      v(0),
      v(100),
      v("AcDbSymbolTable"),
      v(70),
      count,
    ])
  })
  invoke(table, [v("LTYPE"), ltype_table, v(3)]) |> ignore
  for
    element_3822 in entries(
      sequence([
        sequence([continuous, v("CONTINUOUS")]),
        sequence([byblock, v("BYBLOCK")]),
        sequence([bylayer, v("BYLAYER")]),
      ]),
    ) {
    let group_3822 : V = element_3822
    let id : V = opt(group_3822, "0")
    let name : V = opt(group_3822, "1")
    invoke(values, [
      v(0),
      v("LTYPE"),
      v(5),
      id,
      v(330),
      ltype_table,
      v(100),
      v("AcDbSymbolTableRecord"),
      v(100),
      v("AcDbLinetypeTableRecord"),
      v(2),
      name,
      v(70),
      v(0),
      v(3),
      v(""),
      v(72),
      v(65),
      v(73),
      v(0),
      v(40),
      v(0),
    ])
    |> ignore
  }
  invoke(values, [v(0), v("ENDTAB")]) |> ignore
  invoke(table, [v("LAYER"), layer_table, combine(prop(layers, "length"), v(1))])
  |> ignore
  for
    element_4162 in entries(
      call(
        sequence(
          spread([
            sequence([v("0")]),
            v(
              call(global_value("Array"), "from", [
                call(layers, "map", [
                  v(fn(layer : V) -> V { return prop(layer, "name") }),
                ]),
              ]),
            ),
          ]).cast(),
        ),
        "entries",
        [],
      ),
    ) {
    let group_4162 : V = element_4162
    let index : V = opt(group_4162, "0")
    let name : V = opt(group_4162, "1")
    invoke(values, [
      v(0),
      v("LAYER"),
      v(5),
      lookup(layer_handles, index),
      v(330),
      layer_table,
      v(100),
      v("AcDbSymbolTableRecord"),
      v(100),
      v("AcDbLayerTableRecord"),
      v(2),
      name,
      v(70),
      v(0),
      v(62),
      if truthy(index) {
        combine(v((number(index) - 1.0).mod(6.0)), v(1))
      } else {
        v(7)
      },
      v(6),
      v("CONTINUOUS"),
    ])
    |> ignore
  }
  invoke(values, [v(0), v("ENDTAB")]) |> ignore
  invoke(table, [v("BLOCK_RECORD"), block_table, v(2)]) |> ignore
  for
    element_4516 in entries(
      sequence([
        sequence([model, v("*Model_Space")]),
        sequence([paper, v("*Paper_Space")]),
      ]),
    ) {
    let group_4516 : V = element_4516
    let id : V = opt(group_4516, "0")
    let name : V = opt(group_4516, "1")
    invoke(values, [
      v(0),
      v("BLOCK_RECORD"),
      v(5),
      id,
      v(330),
      block_table,
      v(100),
      v("AcDbSymbolTableRecord"),
      v(100),
      v("AcDbBlockTableRecord"),
      v(2),
      name,
    ])
    |> ignore
  }
  invoke(values, [
    v(0),
    v("ENDTAB"),
    v(0),
    v("ENDSEC"),
    v(0),
    v("SECTION"),
    v(2),
    v("BLOCKS"),
  ])
  |> ignore
  for
    element_4787 in entries(
      call(
        sequence([
          sequence([model, v("*Model_Space")]),
          sequence([paper, v("*Paper_Space")]),
        ]),
        "entries",
        [],
      ),
    ) {
    let group_4787 : V = element_4787
    let index : V = opt(group_4787, "0")
    let group_4795 : V = opt(group_4787, "1")
    let owner : V = opt(group_4795, "0")
    let name : V = opt(group_4795, "1")
    invoke(values, [
      v(0),
      v("BLOCK"),
      v(5),
      lookup(lookup(block_handles, index), v(0)),
      v(330),
      owner,
      v(100),
      v("AcDbEntity"),
      v(8),
      v("0"),
      v(100),
      v("AcDbBlockBegin"),
      v(2),
      name,
      v(70),
      v(0),
      v(10),
      v(0),
      v(20),
      v(0),
      v(30),
      v(0),
      v(3),
      name,
      v(1),
      v(""),
      v(0),
      v("ENDBLK"),
      v(5),
      lookup(lookup(block_handles, index), v(1)),
      v(330),
      owner,
      v(100),
      v("AcDbEntity"),
      v(8),
      v("0"),
      v(100),
      v("AcDbBlockEnd"),
    ])
    |> ignore
  }
  invoke(values, [v(0), v("ENDSEC"), v(0), v("SECTION"), v(2), v("ENTITIES")])
  |> ignore
  for element_5224 in entries(call(parts, "entries", [])) {
    let group_5224 : V = element_5224
    let index : V = opt(group_5224, "0")
    let part : V = opt(group_5224, "1")
    let begin : V = v(fn(type_value : V, subclass : V) -> V {
      return invoke(values, [
        v(0),
        type_value,
        v(5),
        invoke(handle, []),
        v(330),
        model,
        v(100),
        v("AcDbEntity"),
        v(8),
        prop(lookup(layers, index), "name"),
        v(100),
        subclass,
      ])
    })
    for segment in entries(prop(part, "segments")) {
      invoke(begin, [v("LINE"), v("AcDbLine")]) |> ignore
      invoke(values, [
        v(10),
        lookup(prop(segment, "start_uv_mm"), v(0)),
        v(20),
        lookup(prop(segment, "start_uv_mm"), v(1)),
        v(30),
        v(0),
        v(11),
        lookup(prop(segment, "end_uv_mm"), v(0)),
        v(21),
        lookup(prop(segment, "end_uv_mm"), v(1)),
        v(31),
        v(0),
      ])
      |> ignore
    }
    for contact in entries(prop(part, "point_contacts")) {
      invoke(begin, [v("POINT"), v("AcDbPoint")]) |> ignore
      invoke(values, [
        v(10),
        lookup(prop(contact, "uv_mm"), v(0)),
        v(20),
        lookup(prop(contact, "uv_mm"), v(1)),
        v(30),
        v(0),
      ])
      |> ignore
    }
  }
  invoke(values, [v(0), v("ENDSEC"), v(0), v("EOF")]) |> ignore
  return combine(call(lines, "join", [v("\r\n")]), v("\r\n"))
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  obj([("sectionDxf", v(section_dxf))])
}
