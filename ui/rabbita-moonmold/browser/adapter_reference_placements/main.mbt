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
  type_name,
  scalar,
  throw_value,
}

///|
let api_bindings : V = obj([])

///|
let k_placements_contract : Ref[V] = Ref(undef())

///|
let k_placements_max_bytes : Ref[V] = Ref(undef())

///|
let k_placement_columns : Ref[V] = Ref(undef())

///|
let reject : Ref[V] = Ref(undef())

///|
let sha256 : Ref[V] = Ref(undef())

///|
fn parse_csv(csv : V) -> V {
  if truthy(
      fallback(
        fallback(
          fallback(v(!same(v(type_name(csv)), v("string"))), () => {
            v(!truthy(prop(csv, "length")))
          }),
          () => {
            v(
              number(call(global_value("Buffer"), "byteLength", [csv])) >
              number(k_placements_max_bytes.val),
            )
          },
        ),
        () => {
          call(
            make(global_value("RegExp"), [v("[\\uD800-\\uDFFF]"), v("u")]),
            "test",
            [csv],
          )
        },
      ),
    ) {
    invoke(reject.val, [
      v("Placement CSV must be valid UTF-8 text, 1–16000 bytes"),
    ])
    |> ignore
  }
  let text : V = call(csv, "replace", [
    make(global_value("RegExp"), [v("^\\uFEFF"), v("")]),
    v(""),
  ])
  let rows : V = sequence([])
  let mut row : V = sequence([])
  let mut cell : V = v("")
  let mut state : V = v("start")
  let finish_cell : V = v(fn() -> V {
    call(row, "push", [cell]) |> ignore
    ({
      cell = v("")
      cell
    })
    |> ignore
    ({
      state = v("start")
      state
    })
    |> ignore
    undef()
  })
  let finish_row : V = v(fn() -> V {
    invoke(finish_cell, []) |> ignore
    call(rows, "push", [row]) |> ignore
    ({
      row = sequence([])
      row
    })
    |> ignore
    if truthy(v(scalar(rows, "length") > 17.0)) {
      invoke(reject.val, [
        v("Placement CSV allows one header and at most 16 rows"),
      ])
      |> ignore
    }
    undef()
  })
  let mut i = v(0)
  while truthy(v(number(i) < scalar(text, "length"))) {
    defer {
      i = v(number(i) + 1.0)
    }
    let c : V = lookup(text, i)
    if truthy(v(same(state, v("quoted")))) {
      if truthy(v(same(c, v("\"")))) {
        if truthy(v(same(lookup(text, combine(i, v(1))), v("\"")))) {
          ({
            cell = combine(cell, v("\""))
            cell
          })
          |> ignore
          ({
            let prior = i
            ({
              i = combine(i, v(1))
              i
            })
            |> ignore
            prior
          })
          |> ignore
        } else {
          ({
            state = v("closed")
            state
          })
          |> ignore
        }
      } else {
        ({
          cell = combine(cell, c)
          cell
        })
        |> ignore
      }
    } else if truthy(v(same(c, v(",")))) {
      invoke(finish_cell, []) |> ignore
    } else if truthy(fallback(v(same(c, v("\n"))), () => v(same(c, v("\r"))))) {
      if truthy(v(same(c, v("\r")))) {
        if truthy(v(!same(lookup(text, combine(i, v(1))), v("\n")))) {
          invoke(reject.val, [v("Use LF or CRLF line endings")]) |> ignore
        }
        ({
          let prior = i
          ({
            i = combine(i, v(1))
            i
          })
          |> ignore
          prior
        })
        |> ignore
      }
      invoke(finish_row, []) |> ignore
    } else if truthy(v(same(state, v("closed")))) {
      invoke(reject.val, [v("Unexpected text after closing CSV quote")])
      |> ignore
    } else if truthy(v(same(c, v("\"")))) {
      if truthy(v(!same(state, v("start")))) {
        invoke(reject.val, [v("Quote must begin a CSV cell")]) |> ignore
      }
      ({
        state = v("quoted")
        state
      })
      |> ignore
    } else {
      ({
        cell = combine(cell, c)
        cell
      })
      |> ignore
      ({
        state = v("plain")
        state
      })
      |> ignore
    }
  }
  if truthy(v(same(state, v("quoted")))) {
    invoke(reject.val, [v("Unterminated quoted CSV cell")]) |> ignore
  }
  if truthy(
      fallback(fallback(prop(row, "length"), () => prop(cell, "length")), () => {
        v(!same(state, v("start")))
      }),
    ) {
    invoke(finish_row, []) |> ignore
  }
  if truthy(
      fallback(v(scalar(rows, "length") < 2.0), () => {
        v(
          !same(
            invoke(prop(prop(api_bindings, "dependency_1"), "canonicalJson"), [
              lookup(rows, v(0)),
            ]),
            invoke(prop(prop(api_bindings, "dependency_1"), "canonicalJson"), [
              k_placement_columns.val,
            ]),
          ),
        )
      }),
    ) {
    invoke(reject.val, [
      v("Use the complete exported placement CSV header, unchanged"),
    ])
    |> ignore
  }
  return call(rows, "slice", [v(1)])
}

///|
fn export_reference_placements(layout : V) -> V {
  let current_value : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "composeReferenceLayout"),
    [layout],
  )
  let rows : V = call(prop(current_value, "parts"), "map", [
    v(fn(part : V) -> V {
      return sequence(
        spread([
          sequence([k_placements_contract.val]),
          sequence([prop(current_value, "layout_sha256")]),
          sequence([prop(part, "id")]),
          sequence([prop(part, "source_sha256")]),
          sequence([prop(part, "source_format")]),
          sequence([prop(part, "source_units")]),
          sequence([prop(prop(part, "transform"), "scale")]),
          v(
            call(global_value("Array"), "from", [
              prop(prop(part, "transform"), "rotation_deg"),
            ]),
          ),
          sequence([prop(prop(part, "transform"), "center_and_ground")]),
          v(
            call(global_value("Array"), "from", [
              prop(prop(part, "transform"), "translation_mm"),
            ]),
          ),
        ]).cast(),
      )
    }),
  ])
  return obj([
    ("contract_id", k_placements_contract.val),
    ("layout_sha256", prop(current_value, "layout_sha256")),
    ("geometry_sha256", prop(current_value, "geometry_sha256")),
    ("instance_count", prop(current_value, "instance_count")),
    (
      "csv",
      combine(
        call(
          call(
            sequence(
              spread([
                sequence([k_placement_columns.val]),
                v(call(global_value("Array"), "from", [rows])),
              ]).cast(),
            ),
            "map",
            [v(fn(row : V) -> V { return call(row, "join", [v(",")]) })],
          ),
          "join",
          [v("\r\n")],
        ),
        v("\r\n"),
      ),
    ),
    ("physical_authority", v(false)),
  ])
}

///|
fn apply_reference_placements(input : V) -> V {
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
                  call(sequence([v("layout"), v("csv")]), "includes", [key]),
                ),
              )
            }),
          ])
        },
      ),
    ) {
    invoke(reject.val, [v("Placement request accepts only layout and csv")])
    |> ignore
  }
  let rows : V = parse_csv(prop(input, "csv"))
  let before : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "composeReferenceLayout"),
    [prop(input, "layout")],
  )
  if truthy(v(!same(prop(rows, "length"), prop(before, "instance_count")))) {
    invoke(reject.val, [
      v("Keep exactly one row for every instance; do not add or remove rows"),
    ])
    |> ignore
  }
  let candidate : V = invoke(global_value("structuredClone"), [
    prop(before, "layout"),
  ])
  let used : V = make(global_value("Set"), [])
  let decimal : V = v(fn(text : V, label : V) -> V {
    let value : V = call(text, "trim", [])
    if truthy(
        fallback(
          v(
            !truthy(
              call(
                make(global_value("RegExp"), [
                  v("^[+-]?(?:\\d+(?:\\.\\d*)?|\\.\\d+)(?:[eE][+-]?\\d+)?$"),
                  v(""),
                ]),
                "test",
                [value],
              ),
            ),
          ),
          () => {
            v(
              !truthy(
                call(global_value("Number"), "isFinite", [
                  invoke(global_value("Number"), [value]),
                ]),
              ),
            )
          },
        ),
      ) {
      invoke(reject.val, [
        v(string(label) + " must be a finite decimal number, not a formula"),
      ])
      |> ignore
    }
    return invoke(global_value("Number"), [value])
  })
  for element_4154 in entries(call(rows, "entries", [])) {
    let group_4154 : V = element_4154
    let index : V = opt(group_4154, "0")
    let row : V = opt(group_4154, "1")
    if truthy(
        v(!same(prop(row, "length"), prop(k_placement_columns.val, "length"))),
      ) {
      invoke(reject.val, [
        v(
          "Row " +
          string(combine(index, v(2))) +
          " must have " +
          string(prop(k_placement_columns.val, "length")) +
          " cells",
        ),
      ])
      |> ignore
    }
    let group_4319 : V = row
    let contract : V = opt(group_4319, "0")
    let base : V = opt(group_4319, "1")
    let id : V = opt(group_4319, "2")
    let source_sha : V = opt(group_4319, "3")
    let format : V = opt(group_4319, "4")
    let units : V = opt(group_4319, "5")
    if truthy(v(!same(contract, k_placements_contract.val))) {
      invoke(reject.val, [
        v(
          "Row " + string(combine(index, v(2))) + " has an unsupported contract",
        ),
      ])
      |> ignore
    }
    if truthy(v(!same(base, prop(before, "layout_sha256")))) {
      invoke(reject.val, [
        v("Stale placement table: export again from this exact applied layout"),
      ])
      |> ignore
    }
    let part : V = call(prop(before, "parts"), "find", [
      v(fn(item : V) -> V { return v(same(prop(item, "id"), id)) }),
    ])
    if truthy(fallback(v(!truthy(part)), () => call(used, "has", [id]))) {
      invoke(reject.val, [v("Unknown or duplicate instance: " + string(id))])
      |> ignore
    }
    if truthy(
        fallback(
          fallback(v(!same(source_sha, prop(part, "source_sha256"))), () => {
            v(!same(format, prop(part, "source_format")))
          }),
          () => v(!same(units, prop(part, "source_units"))),
        ),
      ) {
      invoke(reject.val, [
        v(
          "Source identity or units changed for " +
          string(id) +
          "; keep identity columns unchanged",
        ),
      ])
      |> ignore
    }
    call(used, "add", [id]) |> ignore
    if truthy(
        v(
          !truthy(
            call(
              make(global_value("RegExp"), [v("^(true|false)$"), v("i")]),
              "test",
              [call(lookup(row, v(10)), "trim", [])],
            ),
          ),
        ),
      ) {
      invoke(reject.val, [
        v(string(id) + ": center_and_ground must be true or false"),
      ])
      |> ignore
    }
    put(
      call(prop(candidate, "instances"), "find", [
        v(fn(item : V) -> V { return v(same(prop(item, "id"), id)) }),
      ]),
      "transform",
      obj([
        (
          "scale",
          invoke(decimal, [lookup(row, v(6)), v(string(id) + " scale")]),
        ),
        (
          "rotation_deg",
          call(call(row, "slice", [v(7), v(10)]), "map", [
            v(fn(cell : V, axis : V) -> V {
              return invoke(decimal, [
                cell,
                v(string(id) + " rotation " + string(axis)),
              ])
            }),
          ]),
        ),
        (
          "center_and_ground",
          v(
            same(
              call(call(lookup(row, v(10)), "trim", []), "toLowerCase", []),
              v("true"),
            ),
          ),
        ),
        (
          "translation_mm",
          call(call(row, "slice", [v(11), v(14)]), "map", [
            v(fn(cell : V, axis : V) -> V {
              return invoke(decimal, [
                cell,
                v(string(id) + " translation " + string(axis)),
              ])
            }),
          ]),
        ),
      ]),
    )
    |> ignore
  }
  let result_value : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "composeReferenceLayout"),
    [candidate],
  )
  put(
    result_value,
    "placement_table",
    obj([
      ("contract_id", k_placements_contract.val),
      ("parent_layout_sha256", prop(before, "layout_sha256")),
      ("parent_geometry_sha256", prop(before, "geometry_sha256")),
      ("layout_sha256", prop(result_value, "layout_sha256")),
      ("geometry_sha256", prop(result_value, "geometry_sha256")),
      ("csv_sha256", invoke(sha256.val, [prop(input, "csv")])),
      (
        "changed_instances",
        call(prop(before, "parts"), "flatMap", [
          v(fn(part : V, i : V) -> V {
            return if truthy(
                v(
                  same(
                    invoke(
                      prop(prop(api_bindings, "dependency_1"), "canonicalJson"),
                      [prop(part, "transform")],
                    ),
                    invoke(
                      prop(prop(api_bindings, "dependency_1"), "canonicalJson"),
                      [
                        prop(
                          lookup(prop(result_value, "parts"), i),
                          "transform",
                        ),
                      ],
                    ),
                  ),
                ),
              ) {
              sequence([])
            } else {
              sequence([
                obj([
                  ("instance_id", prop(part, "id")),
                  ("source_sha256", prop(part, "source_sha256")),
                  ("source_format", prop(part, "source_format")),
                  ("source_units", prop(part, "source_units")),
                  ("before_transform", prop(part, "transform")),
                  (
                    "after_transform",
                    prop(lookup(prop(result_value, "parts"), i), "transform"),
                  ),
                  ("before_bounds_mm", prop(part, "bounds")),
                  (
                    "after_bounds_mm",
                    prop(lookup(prop(result_value, "parts"), i), "bounds"),
                  ),
                ]),
              ])
            }
          }),
        ]),
      ),
      (
        "semantics",
        v(
          "Absolute placement replacement, keyed by instance ID. Row order does not reorder instances. Source bytes, units and selectors are retained.",
        ),
      ),
      (
        "limitations",
        sequence([
          v(
            "One-time batch placement edit, not a spreadsheet link or persistent constraint.",
          ),
          v(
            "Existing scale/rotation/ground/translation order and reference bounds apply. No topology, collision, accuracy or physical-use qualification.",
          ),
          v(
            "Save the editable layout and this inspection report; CSV alone does not contain source meshes.",
          ),
        ]),
      ),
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
  k_placements_contract.val = v("moonmold.reference-placements.v1")
  k_placements_max_bytes.val = v(16000)
  k_placement_columns.val = call(global_value("Object"), "freeze", [
    sequence([
      v("contract_id"),
      v("base_layout_sha256"),
      v("instance_id"),
      v("source_sha256"),
      v("source_format"),
      v("source_units"),
      v("scale"),
      v("rotation_x_deg"),
      v("rotation_y_deg"),
      v("rotation_z_deg"),
      v("center_and_ground"),
      v("translation_x_mm"),
      v("translation_y_mm"),
      v("translation_z_mm"),
    ]),
  ])
  reject.val = v(fn(message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_1"), "AdapterRejection"), [
        v("invalid-reference-placements"),
        message,
      ]),
    )
  })
  sha256.val = v(fn(text : V) -> V {
    return call(
      call(
        invoke(prop(prop(api_bindings, "dependency_0"), "createHash"), [
          v("sha256"),
        ]),
        "update",
        [text],
      ),
      "digest",
      [v("hex")],
    )
  })
  obj([
    ("PLACEMENTS_CONTRACT", k_placements_contract.val),
    ("PLACEMENTS_MAX_BYTES", k_placements_max_bytes.val),
    ("PLACEMENT_COLUMNS", k_placement_columns.val),
    ("exportReferencePlacements", v(export_reference_placements)),
    ("applyReferencePlacements", v(apply_reference_placements)),
  ])
}
