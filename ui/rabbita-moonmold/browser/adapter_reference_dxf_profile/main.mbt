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
  fallback,
  coalesce,
  then_value,
  type_name,
  scalar,
  throw_value,
  wrap_exception,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let k_dxf_profile_max_bytes : Ref[V] = Ref(undef())

///|
let reject : Ref[V] = Ref(undef())

///|
let decimal : Ref[V] = Ref(undef())

///|
fn number_value(value : V, label : V) -> V {
  if truthy(
      fallback(v(!truthy(call(decimal.val, "test", [value]))), () => {
        v(
          !truthy(
            call(global_value("Number"), "isFinite", [
              @host.v(@host.number(value)),
            ]),
          ),
        )
      }),
    ) {
    invoke(reject.val, [v(string(label) + " must be a finite decimal")])
    |> ignore
  }
  if truthy(
      then_value(v(same(@host.v(@host.number(value)), v(0))), () => {
        call(make(global_value("RegExp"), [v("[1-9]"), v("")]), "test", [
          lookup(
            call(value, "split", [
              make(global_value("RegExp"), [v("[eE]"), v("")]),
            ]),
            v(0),
          ),
        ])
      }),
    ) {
    invoke(reject.val, [
      v(string(label) + " underflows the supported numeric range"),
    ])
    |> ignore
  }
  return @host.v(@host.number(value))
}

///|
fn integer(value : V, label : V) -> V {
  if truthy(
      fallback(
        v(
          !truthy(
            call(
              make(global_value("RegExp"), [v("^[+-]?\\d+$"), v("")]),
              "test",
              [value],
            ),
          ),
        ),
        () => {
          v(
            !truthy(
              call(global_value("Number"), "isSafeInteger", [
                @host.v(@host.number(value)),
              ]),
            ),
          )
        },
      ),
    ) {
    invoke(reject.val, [v(string(label) + " must be an exact integer")])
    |> ignore
  }
  return @host.v(@host.number(value))
}

///|
fn one(groups : V, code : V, fallback_value : V) -> V {
  let values : V = call(groups, "filter", [
    v(fn(g : V) -> V { return v(same(prop(g, "code"), code)) }),
  ])
  if truthy(v(scalar(values, "length") > 1.0)) {
    invoke(reject.val, [v("Duplicate DXF group " + string(code))]) |> ignore
  }
  return if truthy(prop(values, "length")) {
    prop(lookup(values, v(0)), "value")
  } else {
    fallback_value
  }
}

///|
fn parse_drawing(text : V) -> V {
  if truthy(
      fallback(v(!same(v(type_name(text)), v("string"))), () => {
        v(
          number(call(global_value("Buffer"), "byteLength", [text, v("utf8")])) >
          number(k_dxf_profile_max_bytes.val),
        )
      }),
    ) {
    invoke(reject.val, [v("DXF must be text no larger than 400000 UTF-8 bytes")])
    |> ignore
  }
  if truthy(
      call(
        make(global_value("RegExp"), [v("[^\\x09\\x0a\\x0d\\x20-\\x7e]"), v("")]),
        "test",
        [text],
      ),
    ) {
    invoke(reject.val, [
      v(
        "Only ASCII DXF is supported; binary and non-ASCII drawings must be converted first",
      ),
    ])
    |> ignore
  }
  let lines : V = call(
    call(text, "replaceAll", [v("\r\n"), v("\n")]),
    "split",
    [v("\n")],
  )
  if truthy(v(same(call(lines, "at", [v(-1.0)]), v("")))) {
    call(lines, "pop", []) |> ignore
  }
  if truthy(
      fallback(
        fallback(
          call(lines, "some", [
            v(fn(line : V) -> V { return call(line, "includes", [v("\r")]) }),
          ]),
          () => v(scalar(lines, "length").mod(2.0)),
        ),
        () => v(scalar(lines, "length") > 40000.0),
      ),
    ) {
    invoke(reject.val, [
      v("DXF needs complete code/value line pairs, at most 20000 pairs"),
    ])
    |> ignore
  }
  let pairs : V = sequence([])
  for i = v(0)
      truthy(v(number(i) < scalar(lines, "length")))
      i = combine(i, v(2)) {
    let code : V = integer(
      call(lookup(lines, i), "trim", []),
      v("Group code at line " + string(combine(i, v(1)))),
    )
    if truthy(fallback(v(number(code) < 0.0), () => v(number(code) > 1071.0))) {
      invoke(reject.val, [
        v("Unsupported group code at line " + string(combine(i, v(1)))),
      ])
      |> ignore
    }
    call(pairs, "push", [
      obj([
        ("code", code),
        ("value", call(lookup(lines, combine(i, v(1))), "trim", [])),
        ("line", combine(i, v(1))),
      ]),
    ])
    |> ignore
  }
  let sections : V = sequence([])
  let entities : V = sequence([])
  let mut active : V = absent
  let mut record : V = absent
  let mut ended : V = v(false)
  let mut comments : V = v(0)
  let mut i = v(0)
  while truthy(v(number(i) < scalar(pairs, "length"))) {
    defer {
      i = v(number(i) + 1.0)
    }
    let pair : V = lookup(pairs, i)
    if truthy(ended) {
      invoke(reject.val, [v("Data follows the DXF EOF marker")]) |> ignore
    }
    if truthy(v(same(prop(pair, "code"), v(999)))) {
      ({
        let prior = comments
        ({
          comments = combine(comments, v(1))
          comments
        })
        |> ignore
        prior
      })
      |> ignore
      continue
    }
    if truthy(
        then_value(v(same(prop(pair, "code"), v(0))), () => {
          v(same(prop(pair, "value"), v("SECTION")))
        }),
      ) {
      if truthy(
          fallback(v(!same(active, absent)), () => {
            v(!same(opt(lookup(pairs, combine(i, v(1))), "code"), v(2)))
          }),
        ) {
        invoke(reject.val, [v("Malformed DXF section start")]) |> ignore
      }
      ({
        active = prop(
          lookup(
            pairs,
            {
              i = combine(i, v(1))
              i
            },
          ),
          "value",
        )
        active
      })
      |> ignore
      if truthy(
          fallback(v(!truthy(active)), () => {
            call(sections, "includes", [active])
          }),
        ) {
        invoke(reject.val, [v("DXF section names must be nonempty and unique")])
        |> ignore
      }
      call(sections, "push", [active]) |> ignore
      ({
        record = absent
        record
      })
      |> ignore
    } else if truthy(
        then_value(v(same(prop(pair, "code"), v(0))), () => {
          v(same(prop(pair, "value"), v("ENDSEC")))
        }),
      ) {
      if truthy(v(same(active, absent))) {
        invoke(reject.val, [v("Unexpected DXF ENDSEC")]) |> ignore
      }
      ({
        active = absent
        active
      })
      |> ignore
      ({
        record = absent
        record
      })
      |> ignore
    } else if truthy(
        then_value(v(same(prop(pair, "code"), v(0))), () => {
          v(same(prop(pair, "value"), v("EOF")))
        }),
      ) {
      if truthy(v(!same(active, absent))) {
        invoke(reject.val, [v("DXF section is not closed before EOF")])
        |> ignore
      }
      ({
        ended = v(true)
        ended
      })
      |> ignore
    } else {
      if truthy(v(same(active, absent))) {
        invoke(reject.val, [v("DXF data outside a section")]) |> ignore
      }
      if truthy(v(same(active, v("ENTITIES")))) {
        if truthy(v(same(prop(pair, "code"), v(0)))) {
          if truthy(
              v(
                !truthy(
                  call(
                    make(global_value("RegExp"), [v("^[A-Z][A-Z0-9_]*$"), v("")]),
                    "test",
                    [prop(pair, "value")],
                  ),
                ),
              ),
            ) {
            invoke(reject.val, [v("Invalid DXF entity type")]) |> ignore
          }
          if truthy(v(scalar(entities, "length") >= 1000.0)) {
            invoke(reject.val, [v("DXF exceeds 1000 entities")]) |> ignore
          }
          ({
            record = obj([
              ("type", prop(pair, "value")),
              ("index", combine(prop(entities, "length"), v(1))),
              ("line", prop(pair, "line")),
              ("groups", sequence([])),
            ])
            record
          })
          |> ignore
          call(entities, "push", [record]) |> ignore
        } else {
          if truthy(v(!truthy(record))) {
            invoke(reject.val, [
              v("DXF ENTITIES contains data before its first entity"),
            ])
            |> ignore
          }
          call(prop(record, "groups"), "push", [pair]) |> ignore
        }
      }
    }
  }
  if truthy(
      fallback(fallback(v(!truthy(ended)), () => v(!same(active, absent))), () => {
        v(!truthy(call(sections, "includes", [v("ENTITIES")])))
      }),
    ) {
    invoke(reject.val, [v("DXF requires a complete ENTITIES section and EOF")])
    |> ignore
  }
  return obj([
    ("entities", entities),
    ("sections", sections),
    ("comments", comments),
    (
      "source_sha256",
      call(
        call(
          invoke(prop(prop(api_bindings, "dependency_0"), "createHash"), [
            v("sha256"),
          ]),
          "update",
          [text, v("utf8")],
        ),
        "digest",
        [v("hex")],
      ),
    ),
  ])
}

///|
fn polyline(entity : V) -> V {
  let g : V = prop(entity, "groups")
  one(g, v(8), v("0")) |> ignore
  one(g, v(5), absent) |> ignore
  let allowed : V = make(global_value("Set"), [
    sequence([
      v(5),
      v(330),
      v(100),
      v(8),
      v(6),
      v(62),
      v(420),
      v(430),
      v(440),
      v(48),
      v(60),
      v(370),
      v(390),
      v(347),
      v(67),
      v(410),
      v(90),
      v(70),
      v(43),
      v(38),
      v(39),
      v(10),
      v(20),
      v(91),
      v(40),
      v(41),
      v(42),
      v(210),
      v(220),
      v(230),
    ]),
  ])
  for group_value in entries(g) {
    if truthy(v(!truthy(call(allowed, "has", [prop(group_value, "code")])))) {
      invoke(reject.val, [
        v("Unsupported LWPOLYLINE group " + string(prop(group_value, "code"))),
      ])
      |> ignore
    }
  }
  let count : V = integer(one(g, v(90), v("")), v("Vertex count"))
  if truthy(fallback(v(number(count) < 3.0), () => v(number(count) > 128.0))) {
    invoke(reject.val, [v("Selected outline needs 3–128 vertices")]) |> ignore
  }
  let flags : V = integer(one(g, v(70), v("0")), v("Polyline flags"))
  if truthy(then_value(v(!same(flags, v(1))), () => v(!same(flags, v(129))))) {
    invoke(reject.val, [
      v("Select a closed straight LWPOLYLINE (closed flag required)"),
    ])
    |> ignore
  }
  if truthy(v(!same(integer(one(g, v(67), v("0")), v("Space flag")), v(0)))) {
    invoke(reject.val, [
      v("Paper-space outlines are unsupported; choose model-space geometry"),
    ])
    |> ignore
  }
  if truthy(v(!same(one(g, v(410), v("Model")), v("Model")))) {
    invoke(reject.val, [
      v(
        "Only the Model layout is supported; paper-space layouts are not imported",
      ),
    ])
    |> ignore
  }
  for code in entries(sequence([v(38), v(39), v(43)])) {
    if truthy(
        v(
          !same(
            number_value(one(g, code, v("0")), v("Group " + string(code))),
            v(0),
          ),
        ),
      ) {
      invoke(reject.val, [
        v("Nonzero elevation, thickness or width is unsupported"),
      ])
      |> ignore
    }
  }
  for
    element_5129 in entries(
      sequence([
        sequence([v(210), v(0)]),
        sequence([v(220), v(0)]),
        sequence([v(230), v(1)]),
      ]),
    ) {
    let group_5129 : V = element_5129
    let code : V = opt(group_5129, "0")
    let expected : V = opt(group_5129, "1")
    if truthy(
        v(
          !same(
            number_value(
              one(g, code, invoke(global_value("String"), [expected])),
              v("Group " + string(code)),
            ),
            expected,
          ),
        ),
      ) {
      invoke(reject.val, [
        v("Only the default XY extrusion normal (0,0,1) is supported"),
      ])
      |> ignore
    }
  }
  let vertices : V = sequence([])
  let mut vertex : V = absent
  for group_value in entries(g) {
    if truthy(v(same(prop(group_value, "code"), v(10)))) {
      if truthy(then_value(vertex, () => v(same(prop(vertex, "y"), undef())))) {
        invoke(reject.val, [v("Each vertex requires one X and one Y")])
        |> ignore
      }
      ({
        vertex = obj([
          ("x", number_value(prop(group_value, "value"), v("Vertex X"))),
          ("tags", make(global_value("Set"), [sequence([v(10)])])),
        ])
        vertex
      })
      |> ignore
      call(vertices, "push", [vertex]) |> ignore
    } else if truthy(
        call(sequence([v(20), v(40), v(41), v(42), v(91)]), "includes", [
          prop(group_value, "code"),
        ]),
      ) {
      if truthy(
          fallback(v(!truthy(vertex)), () => {
            call(prop(vertex, "tags"), "has", [prop(group_value, "code")])
          }),
        ) {
        invoke(reject.val, [v("Misordered or duplicate per-vertex group")])
        |> ignore
      }
      call(prop(vertex, "tags"), "add", [prop(group_value, "code")]) |> ignore
      if truthy(v(same(prop(group_value, "code"), v(20)))) {
        put(
          vertex,
          "y",
          number_value(prop(group_value, "value"), v("Vertex Y")),
        )
        |> ignore
      } else if truthy(v(same(prop(group_value, "code"), v(91)))) {
        integer(prop(group_value, "value"), v("Vertex identifier")) |> ignore
      } else if truthy(
          v(
            !same(
              number_value(
                prop(group_value, "value"),
                v("Vertex group " + string(prop(group_value, "code"))),
              ),
              v(0),
            ),
          ),
        ) {
        invoke(reject.val, [
          v(
            "Curved bulges and variable widths are unsupported; convert to a straight zero-width outline explicitly",
          ),
        ])
        |> ignore
      }
    }
  }
  if truthy(
      fallback(v(!same(prop(vertices, "length"), count)), () => {
        call(vertices, "some", [
          v(fn(v_value : V) -> V { return v(same(prop(v_value, "y"), undef())) }),
        ])
      }),
    ) {
    invoke(reject.val, [
      v("Declared vertex count and complete XY pairs must agree"),
    ])
    |> ignore
  }
  return call(vertices, "map", [
    v(fn(v_value : V) -> V {
      return sequence([prop(v_value, "x"), prop(v_value, "y")])
    }),
  ])
}

///|
fn inventory(drawing : V) -> V {
  let counts : V = obj([])
  let candidates : V = call(
    call(prop(drawing, "entities"), "filter", [
      v(fn(e : V) -> V { return v(same(prop(e, "type"), v("LWPOLYLINE"))) }),
    ]),
    "map",
    [
      v(fn(entity : V) -> V {
        let mut vertices : V = absent
        let mut reason : V = absent
        let attempted = wrap_exception(() => {
          ({
            vertices = polyline(entity)
            vertices
          })
          |> ignore
          fallthrough
        })
        match attempted {
          Ok(value) => if !same(value, fallthrough) { return value }
          Err(thrown) => {
            let error_value = thrown
            ({
              reason = prop(error_value, "message")
              reason
            })
            |> ignore
          }
        }
        return obj([
          ("entity_index", prop(entity, "index")),
          ("source_line", prop(entity, "line")),
          (
            "layer",
            coalesce(
              opt(
                call(prop(entity, "groups"), "find", [
                  v(fn(g : V) -> V { return v(same(prop(g, "code"), v(8))) }),
                ]),
                "value",
              ),
              () => v("0"),
            ),
          ),
          (
            "handle",
            coalesce(
              opt(
                call(prop(entity, "groups"), "find", [
                  v(fn(g : V) -> V { return v(same(prop(g, "code"), v(5))) }),
                ]),
                "value",
              ),
              () => absent,
            ),
          ),
          ("supported", v(!same(vertices, absent))),
          ("vertex_count", coalesce(opt(vertices, "length"), () => absent)),
          ("reason", reason),
        ])
      }),
    ],
  )
  for entity in entries(prop(drawing, "entities")) {
    put(
      counts,
      string(prop(entity, "type")),
      combine(coalesce(lookup(counts, prop(entity, "type")), () => v(0)), v(1)),
    )
    |> ignore
  }
  return obj([
    ("contract_id", v("moonmold.reference-dxf-inventory.v1")),
    ("source_sha256", prop(drawing, "source_sha256")),
    ("entity_count", prop(prop(drawing, "entities"), "length")),
    ("entity_type_counts", counts),
    ("candidates", candidates),
    (
      "omitted_sections",
      call(prop(drawing, "sections"), "filter", [
        v(fn(s : V) -> V { return v(!same(s, v("ENTITIES"))) }),
      ]),
    ),
    ("comment_count", prop(drawing, "comments")),
    (
      "qualification",
      v(
        "Straight closed model-space LWPOLYLINE candidates only; simple-ring geometry is validated when built. Units must be chosen explicitly; header unit hints are not applied.",
      ),
    ),
    ("physical_authority", v(false)),
  ])
}

///|
fn inspect_reference_dxf(input : V) -> V {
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
            v(fn(key : V) -> V { return v(!same(key, v("text"))) }),
          ])
        },
      ),
    ) {
    invoke(reject.val, [v("Expected {text} only")]) |> ignore
  }
  return inventory(parse_drawing(prop(input, "text")))
}

///|
fn import_reference_dxf_profile(input : V) -> V {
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
                    sequence([
                      v("text"),
                      v("entity"),
                      v("units"),
                      v("height"),
                      v("name"),
                    ]),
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
    invoke(reject.val, [v("Expected text, entity, units, height and name only")])
    |> ignore
  }
  let drawing : V = parse_drawing(prop(input, "text"))
  if truthy(
      fallback(
        v(
          !truthy(
            call(global_value("Number"), "isSafeInteger", [
              prop(input, "entity"),
            ]),
          ),
        ),
        () => v(number(prop(input, "entity")) < 1.0),
      ),
    ) {
    invoke(reject.val, [v("Choose an explicit one-based ENTITIES entity index")])
    |> ignore
  }
  let selected : V = lookup(
    prop(drawing, "entities"),
    v(number(prop(input, "entity")) - 1.0),
  )
  if truthy(
      fallback(v(!truthy(selected)), () => {
        v(!same(prop(selected, "type"), v("LWPOLYLINE")))
      }),
    ) {
    invoke(reject.val, [
      v("Selected entity must be a LWPOLYLINE in this drawing"),
    ])
    |> ignore
  }
  let vertices : V = polyline(selected)
  let result_value : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "extrudeReferenceProfile"),
    [
      obj([
        (
          "contract_id",
          prop(prop(api_bindings, "dependency_2"), "EXTRUSION_CONTRACT"),
        ),
        ("name", prop(input, "name")),
        ("units", prop(input, "units")),
        ("coordinate_frame", v("xy-z-up")),
        ("vertices", vertices),
        ("height", prop(input, "height")),
      ]),
    ],
  )
  let review : V = inventory(drawing)
  put(
    result_value,
    "dxf_import",
    obj([
      ("contract_id", v("moonmold.reference-dxf-profile-import.v1")),
      ("source_sha256", prop(drawing, "source_sha256")),
      ("entity_index", prop(input, "entity")),
      ("source_line", prop(selected, "line")),
      ("layer", one(prop(selected, "groups"), v(8), v("0"))),
      ("handle", one(prop(selected, "groups"), v(5), absent)),
      ("source_units", prop(input, "units")),
      ("recipe_sha256", prop(prop(result_value, "extrusion"), "recipe_sha256")),
      ("geometry_sha256", prop(result_value, "geometry_sha256")),
      ("layout_sha256", prop(result_value, "layout_sha256")),
      (
        "omitted_entity_count",
        v(scalar(prop(drawing, "entities"), "length") - 1.0),
      ),
      ("entity_type_counts", prop(review, "entity_type_counts")),
      ("omitted_sections", prop(review, "omitted_sections")),
      ("comment_count", prop(drawing, "comments")),
      (
        "losses",
        sequence([
          v(
            "Only the selected outline was imported; other entities, sections, display styling and drawing constraints are not modeled",
          ),
          v(
            "Drawing header unit hints are not applied; the operator explicitly interprets XY coordinates and extrusion height in the chosen units",
          ),
          v(
            "Profile JSON is an editable derivative, not a DXF archive. Keep original drawing bytes and this report to correlate the original import; later recipe edits have new identity",
          ),
        ]),
      ),
      ("qualification", prop(result_value, "qualification")),
      ("physical_authority", v(false)),
    ]),
  )
  |> ignore
  return result_value
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  k_dxf_profile_max_bytes.val = v(400000)
  reject.val = v(fn(message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_1"), "AdapterRejection"), [
        v("invalid-reference-dxf-profile"),
        message,
      ]),
    )
  })
  decimal.val = make(global_value("RegExp"), [
    v("^[+-]?(?:\\d+(?:\\.\\d*)?|\\.\\d+)(?:[eE][+-]?\\d+)?$"),
    v(""),
  ])
  obj([
    ("DXF_PROFILE_MAX_BYTES", k_dxf_profile_max_bytes.val),
    ("inspectReferenceDxf", v(inspect_reference_dxf)),
    ("importReferenceDxfProfile", v(import_reference_dxf_profile)),
  ])
}
