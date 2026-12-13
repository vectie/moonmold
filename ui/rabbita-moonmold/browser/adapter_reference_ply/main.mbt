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
  optional_method,
  type_name,
  scalar,
  throw_value,
}

///|
let api_bindings : V = obj([])

///|
let reject : Ref[V] = Ref(undef())

///|
let numeric : Ref[V] = Ref(undef())

///|
let integers : Ref[V] = Ref(undef())

///|
let integer_type : Ref[V] = Ref(undef())

///|
let scalar_type : Ref[V] = Ref(undef())

///|
let normals : Ref[V] = Ref(undef())

///|
let colors : Ref[V] = Ref(undef())

///|
let readers : Ref[V] = Ref(undef())

///|
fn parse_reference_ply(input : V, factor : V) -> V {
  let bytes : V = if truthy(v(same(v(type_name(input)), v("string")))) {
    call(global_value("Buffer"), "from", [input, v("utf8")])
  } else {
    input
  }
  if truthy(
      fallback(v(!truthy(call(global_value("Buffer"), "isBuffer", [bytes]))), () => {
        v(scalar(bytes, "length") > 400000.0)
      }),
    ) {
    invoke(reject.val, [v("PLY input must be at most 400000 bytes")]) |> ignore
  }
  let mut offset : V = v(0)
  let mut line_number : V = v(0)
  fn header_line() -> V {
    let end : V = call(bytes, "indexOf", [v(10), offset])
    if truthy(v(number(end) < 0.0)) {
      invoke(reject.val, [
        v("PLY requires a complete LF or CRLF terminated header"),
      ])
      |> ignore
    }
    let raw_value : V = call(
      call(bytes, "subarray", [offset, end]),
      "toString",
      [v("latin1")],
    )
    if truthy(
        call(
          make(global_value("RegExp"), [v("[^\\x09\\x0d\\x20-\\x7e]"), v("")]),
          "test",
          [raw_value],
        ),
      ) {
      invoke(reject.val, [v("PLY header must be ASCII text")]) |> ignore
    }
    ({
      offset = combine(end, v(1))
      offset
    })
    |> ignore
    ({
      let prior = line_number
      ({
        line_number = combine(line_number, v(1))
        line_number
      })
      |> ignore
      prior
    })
    |> ignore
    return call(raw_value, "trim", [])
  }
  if truthy(v(!same(header_line(), v("ply")))) {
    invoke(reject.val, [v("PLY requires a ply header line")]) |> ignore
  }
  let format : V = call(
    make(global_value("RegExp"), [
      v("^format (ascii|binary_little_endian|binary_big_endian) 1\\.0$"),
      v(""),
    ]),
    "exec",
    [header_line()],
  )
  if truthy(v(!truthy(format))) {
    invoke(reject.val, [
      v(
        "PLY requires format ascii, binary_little_endian or binary_big_endian 1.0",
      ),
    ])
    |> ignore
  }
  let encoding : V = lookup(format, v(1))
  let elements : V = sequence([])
  let losses : V = make(global_value("Set"), [])
  let mut element : V = undef()
  let mut ended : V = v(false)
  while truthy(v(number(offset) < scalar(bytes, "length"))) {
    let line : V = header_line()
    let fields : V = call(line, "split", [
      make(global_value("RegExp"), [v("\\s+"), v("")]),
    ])
    if truthy(v(same(line, v("end_header")))) {
      ({
        ended = v(true)
        ended
      })
      |> ignore
      break
    }
    if truthy(
        call(sequence([v("comment"), v("obj_info")]), "includes", [
          lookup(fields, v(0)),
        ]),
      ) {
      call(losses, "add", [v("PLY comments and object information")]) |> ignore
      continue
    }
    if truthy(v(same(lookup(fields, v(0)), v("element")))) {
      if truthy(
          fallback(
            fallback(
              fallback(v(!same(prop(fields, "length"), v(3))), () => {
                v(
                  !truthy(
                    call(sequence([v("vertex"), v("face")]), "includes", [
                      lookup(fields, v(1)),
                    ]),
                  ),
                )
              }),
              () => {
                v(
                  !truthy(
                    call(
                      make(global_value("RegExp"), [v("^[1-9]\\d*$"), v("")]),
                      "test",
                      [lookup(fields, v(2))],
                    ),
                  ),
                )
              },
            ),
            () => {
              v(
                number(invoke(global_value("Number"), [lookup(fields, v(2))])) >
                40000.0,
              )
            },
          ),
        ) {
        invoke(reject.val, [
          v(
            "PLY supports only nonempty vertex and face elements, at most 40000 records each",
          ),
        ])
        |> ignore
      }
      if truthy(
          v(
            !same(
              lookup(fields, v(1)),
              lookup(
                sequence([v("vertex"), v("face")]),
                prop(elements, "length"),
              ),
            ),
          ),
        ) {
        invoke(reject.val, [
          v("PLY requires one vertex element followed by one face element"),
        ])
        |> ignore
      }
      ({
        element = obj([
          ("name", lookup(fields, v(1))),
          ("count", invoke(global_value("Number"), [lookup(fields, v(2))])),
          ("properties", sequence([])),
        ])
        element
      })
      |> ignore
      call(elements, "push", [element]) |> ignore
    } else if truthy(
        then_value(v(same(lookup(fields, v(0)), v("property"))), () => element),
      ) {
      let mut property : V = undef()
      if truthy(v(same(lookup(fields, v(1)), v("list")))) {
        if truthy(
            fallback(
              fallback(
                fallback(
                  fallback(v(!same(prop(element, "name"), v("face"))), () => {
                    v(!same(prop(fields, "length"), v(5)))
                  }),
                  () => {
                    v(!truthy(invoke(integer_type.val, [lookup(fields, v(2))])))
                  },
                ),
                () => {
                  v(!truthy(invoke(integer_type.val, [lookup(fields, v(3))])))
                },
              ),
              () => {
                v(
                  !truthy(
                    call(
                      sequence([v("vertex_indices"), v("vertex_index")]),
                      "includes",
                      [lookup(fields, v(4))],
                    ),
                  ),
                )
              },
            ),
          ) {
          invoke(reject.val, [
            v("PLY supports only an integer face vertex_indices list"),
          ])
          |> ignore
        }
        ({
          property = obj([
            ("name", v("vertex_indices")),
            ("countType", lookup(fields, v(2))),
            ("type", lookup(fields, v(3))),
            ("list", v(true)),
          ])
          property
        })
        |> ignore
      } else {
        if truthy(
            fallback(v(!same(prop(fields, "length"), v(3))), () => {
              v(!truthy(invoke(scalar_type.val, [lookup(fields, v(1))])))
            }),
          ) {
          invoke(reject.val, [v("Unsupported PLY scalar property type")])
          |> ignore
        }
        let name : V = lookup(fields, v(2))
        if truthy(
            then_value(
              then_value(
                v(
                  !truthy(
                    then_value(v(same(prop(element, "name"), v("vertex"))), () => {
                      call(sequence([v("x"), v("y"), v("z")]), "includes", [
                        name,
                      ])
                    }),
                  ),
                ),
                () => v(!truthy(call(normals.val, "includes", [name]))),
              ),
              () => v(!truthy(call(colors.val, "includes", [name]))),
            ),
          ) {
          invoke(reject.val, [
            v(
              "Unsupported PLY " +
              string(prop(element, "name")) +
              " property: " +
              string(name),
            ),
          ])
          |> ignore
        }
        ({
          property = obj([("name", name), ("type", lookup(fields, v(1)))])
          property
        })
        |> ignore
        if truthy(call(normals.val, "includes", [name])) {
          call(losses, "add", [
            v(
              string(prop(element, "name")) +
              " normals (recomputed from winding for STL)",
            ),
          ])
          |> ignore
        }
        if truthy(call(colors.val, "includes", [name])) {
          call(losses, "add", [v(string(prop(element, "name")) + " colors")])
          |> ignore
        }
      }
      if truthy(
          call(prop(element, "properties"), "some", [
            v(fn(p : V) -> V {
              return v(same(prop(p, "name"), prop(property, "name")))
            }),
          ]),
        ) {
        invoke(reject.val, [v("Duplicate PLY property")]) |> ignore
      }
      call(prop(element, "properties"), "push", [property]) |> ignore
    } else {
      invoke(reject.val, [
        v("Unsupported PLY header at line " + string(line_number)),
      ])
      |> ignore
    }
  }
  if truthy(
      fallback(
        fallback(
          fallback(v(!truthy(ended)), () => {
            v(!same(prop(elements, "length"), v(2)))
          }),
          () => {
            v(
              !truthy(
                call(sequence([v("x"), v("y"), v("z")]), "every", [
                  v(fn(name : V) -> V {
                    return call(
                      prop(lookup(elements, v(0)), "properties"),
                      "some",
                      [
                        v(fn(p : V) -> V {
                          return v(same(prop(p, "name"), name))
                        }),
                      ],
                    )
                  }),
                ]),
              ),
            )
          },
        ),
        () => {
          v(
            !truthy(
              call(prop(lookup(elements, v(1)), "properties"), "some", [
                v(fn(p : V) -> V { return prop(p, "list") }),
              ]),
            ),
          )
        },
      ),
    ) {
    invoke(reject.val, [
      v(
        "PLY requires a complete header with XYZ vertices and face vertex_indices",
      ),
    ])
    |> ignore
  }
  let mut lines : V = undef()
  let mut cursor : V = v(0)
  if truthy(v(same(encoding, v("ascii")))) {
    let body : V = call(call(bytes, "subarray", [offset]), "toString", [
      v("latin1"),
    ])
    if truthy(
        call(
          make(global_value("RegExp"), [
            v("[^\\x09\\x0a\\x0d\\x20-\\x7e]"),
            v(""),
          ]),
          "test",
          [body],
        ),
      ) {
      invoke(reject.val, [v("ASCII PLY body must be ASCII text")]) |> ignore
    }
    ({
      lines = call(body, "split", [
        make(global_value("RegExp"), [v("\\r?\\n"), v("")]),
      ])
      lines
    })
    |> ignore
  }
  fn ascii_value(token : V, type_value : V, label : V) -> V {
    let n : V = invoke(global_value("Number"), [token])
    if truthy(
        fallback(
          v(!truthy(call(numeric.val, "test", [coalesce(token, () => v(""))]))),
          () => v(!truthy(call(global_value("Number"), "isFinite", [n]))),
        ),
      ) {
      invoke(reject.val, [v(string(label) + ": invalid PLY number")]) |> ignore
    }
    if truthy(
        then_value(invoke(integer_type.val, [type_value]), () => {
          fallback(
            fallback(
              v(
                !truthy(
                  call(
                    make(global_value("RegExp"), [v("^[+-]?\\d+$"), v("")]),
                    "test",
                    [token],
                  ),
                ),
              ),
              () => {
                v(
                  number(n) <
                  number(lookup(lookup(integers.val, type_value), v(0))),
                )
              },
            ),
            () => {
              v(
                number(n) >
                number(lookup(lookup(integers.val, type_value), v(1))),
              )
            },
          )
        }),
      ) {
      invoke(reject.val, [v(string(label) + ": invalid PLY integer")]) |> ignore
    }
    if truthy(
        then_value(
          call(sequence([v("float"), v("float32")]), "includes", [type_value]),
          () => {
            v(
              !truthy(
                call(global_value("Number"), "isFinite", [
                  call(global_value("Math"), "fround", [n]),
                ]),
              ),
            )
          },
        ),
      ) {
      invoke(reject.val, [v(string(label) + ": PLY float out of range")])
      |> ignore
    }
    return n
  }
  fn binary_value(type_value : V, label : V) -> V {
    let group_5434 : V = lookup(readers.val, type_value)
    let width : V = opt(group_5434, "0")
    let method_value : V = opt(group_5434, "1")
    if truthy(v(number(combine(offset, width)) > scalar(bytes, "length"))) {
      invoke(reject.val, [
        v(
          string(label) +
          ": truncated binary PLY " +
          string(type_value) +
          " at byte " +
          string(offset),
        ),
      ])
      |> ignore
    }
    let suffix : V = if truthy(v(same(width, v(1)))) {
      v("")
    } else if truthy(v(same(encoding, v("binary_little_endian")))) {
      v("LE")
    } else {
      v("BE")
    }
    let value : V = call(bytes, string(combine(method_value, suffix)), [offset])
    ({
      offset = combine(offset, width)
      offset
    })
    |> ignore
    if truthy(v(!truthy(call(global_value("Number"), "isFinite", [value])))) {
      invoke(reject.val, [
        v(string(label) + ": nonfinite binary PLY " + string(type_value)),
      ])
      |> ignore
    }
    return value
  }
  let vertices : V = sequence([])
  let triangles : V = sequence([])
  for item in entries(elements) {
    for i = v(0)
        truthy(v(number(i) < scalar(item, "count")))
        i = v(number(i) + 1.0) {
      let label : V = v(
        string(prop(item, "name")) + " " + string(combine(i, v(1))),
      )
      let mut fields : V = undef()
      let mut field_offset : V = v(0)
      if truthy(lines) {
        let row : V = optional_method(
          lookup(
            lines,
            {
              let prior = cursor
              ({
                cursor = combine(cursor, v(1))
                cursor
              })
              |> ignore
              prior
            },
          ),
          "trim",
          [],
        )
        if truthy(v(!truthy(row))) {
          invoke(reject.val, [v(string(label) + ": missing PLY record")])
          |> ignore
        }
        ({
          fields = call(row, "split", [
            make(global_value("RegExp"), [v("\\s+"), v("")]),
          ])
          fields
        })
        |> ignore
      }
      let value : V = v(fn(type_value : V) -> V {
        return if truthy(fields) {
          ascii_value(
            lookup(
              fields,
              {
                let prior = field_offset
                ({
                  field_offset = combine(field_offset, v(1))
                  field_offset
                })
                |> ignore
                prior
              },
            ),
            type_value,
            label,
          )
        } else {
          binary_value(type_value, label)
        }
      })
      let values : V = obj([])
      for property in entries(prop(item, "properties")) {
        if truthy(prop(property, "list")) {
          if truthy(
              v(!same(invoke(value, [prop(property, "countType")]), v(3))),
            ) {
            invoke(reject.val, [
              v(string(label) + ": only triangular PLY faces are supported"),
            ])
            |> ignore
          }
          put(
            values,
            "vertex_indices",
            call(sequence([v(0), v(1), v(2)]), "map", [
              v(fn() -> V { return invoke(value, [prop(property, "type")]) }),
            ]),
          )
          |> ignore
        } else {
          put(
            values,
            string(prop(property, "name")),
            invoke(value, [prop(property, "type")]),
          )
          |> ignore
        }
      }
      if truthy(
          then_value(fields, () => {
            v(!same(field_offset, prop(fields, "length")))
          }),
        ) {
        invoke(reject.val, [v(string(label) + ": extra PLY fields")]) |> ignore
      }
      if truthy(v(same(prop(item, "name"), v("vertex")))) {
        let point : V = call(sequence([v("x"), v("y"), v("z")]), "map", [
          v(fn(axis : V) -> V {
            return v(number(lookup(values, axis)) * number(factor))
          }),
        ])
        if truthy(
            call(point, "some", [
              v(fn(n : V) -> V {
                return fallback(
                  v(!truthy(call(global_value("Number"), "isFinite", [n]))),
                  () => {
                    v(
                      number(call(global_value("Math"), "abs", [n])) >
                      1000000000.0,
                    )
                  },
                )
              }),
            ]),
          ) {
          invoke(reject.val, [
            v(string(label) + ": coordinate exceeds reference range"),
          ])
          |> ignore
        }
        call(vertices, "push", [point]) |> ignore
      } else {
        let face : V = prop(values, "vertex_indices")
        if truthy(
            fallback(
              call(face, "some", [
                v(fn(n : V) -> V {
                  return fallback(v(number(n) < 0.0), () => {
                    v(number(n) >= scalar(vertices, "length"))
                  })
                }),
              ]),
              () => {
                v(!same(prop(make(global_value("Set"), [face]), "size"), v(3)))
              },
            ),
          ) {
          invoke(reject.val, [v(string(label) + ": invalid PLY vertex index")])
          |> ignore
        }
        let group_7225 : V = call(face, "map", [
          v(fn(index : V) -> V { return lookup(vertices, index) }),
        ])
        let a : V = opt(group_7225, "0")
        let b : V = opt(group_7225, "1")
        let c : V = opt(group_7225, "2")
        let u : V = call(b, "map", [
          v(fn(n : V, j : V) -> V { return v(number(n) - number(lookup(a, j))) }),
        ])
        let v_value : V = call(c, "map", [
          v(fn(n : V, j : V) -> V { return v(number(n) - number(lookup(a, j))) }),
        ])
        if truthy(
            v(
              same(
                call(global_value("Math"), "hypot", [
                  v(
                    number(lookup(u, v(1))) * number(lookup(v_value, v(2))) -
                    number(lookup(u, v(2))) * number(lookup(v_value, v(1))),
                  ),
                  v(
                    number(lookup(u, v(2))) * number(lookup(v_value, v(0))) -
                    number(lookup(u, v(0))) * number(lookup(v_value, v(2))),
                  ),
                  v(
                    number(lookup(u, v(0))) * number(lookup(v_value, v(1))) -
                    number(lookup(u, v(1))) * number(lookup(v_value, v(0))),
                  ),
                ]),
                v(0),
              ),
            ),
          ) {
          invoke(reject.val, [v(string(label) + ": degenerate PLY triangle")])
          |> ignore
        }
        call(triangles, "push", [face]) |> ignore
      }
    }
  }
  if truthy(
      if truthy(lines) {
        call(call(lines, "slice", [cursor]), "some", [
          v(fn(line : V) -> V { return call(line, "trim", []) }),
        ])
      } else {
        v(!same(offset, prop(bytes, "length")))
      },
    ) {
    invoke(reject.val, [v("Trailing PLY records or bytes are unsupported")])
    |> ignore
  }
  return obj([
    ("vertices", vertices),
    ("triangles", triangles),
    ("encoding", encoding),
    (
      "losses",
      call(
        sequence(
          spread([v(call(global_value("Array"), "from", [losses]))]).cast(),
        ),
        "sort",
        [],
      ),
    ),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  reject.val = v(fn(message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
        v("invalid-reference-mesh"),
        message,
      ]),
    )
  })
  numeric.val = make(global_value("RegExp"), [
    v("^[+-]?(?:\\d+\\.?\\d*|\\.\\d+)(?:[eE][+-]?\\d+)?$"),
    v(""),
  ])
  integers.val = obj([
    ("char", sequence([v(-128.0), v(127)])),
    ("int8", sequence([v(-128.0), v(127)])),
    ("uchar", sequence([v(0), v(255)])),
    ("uint8", sequence([v(0), v(255)])),
    ("short", sequence([v(-32768.0), v(32767)])),
    ("int16", sequence([v(-32768.0), v(32767)])),
    ("ushort", sequence([v(0), v(65535)])),
    ("uint16", sequence([v(0), v(65535)])),
    ("int", sequence([v(-2147483648.0), v(2147483647.0)])),
    ("int32", sequence([v(-2147483648.0), v(2147483647.0)])),
    ("uint", sequence([v(0), v(4294967295.0)])),
    ("uint32", sequence([v(0), v(4294967295.0)])),
  ])
  integer_type.val = v(fn(type_value : V) -> V {
    return call(global_value("Object"), "hasOwn", [integers.val, type_value])
  })
  scalar_type.val = v(fn(type_value : V) -> V {
    return fallback(invoke(integer_type.val, [type_value]), () => {
      call(
        sequence([v("float"), v("float32"), v("double"), v("float64")]),
        "includes",
        [type_value],
      )
    })
  })
  normals.val = sequence([v("nx"), v("ny"), v("nz")])
  colors.val = sequence([v("red"), v("green"), v("blue"), v("alpha")])
  readers.val = obj([
    ("char", sequence([v(1), v("readInt8")])),
    ("int8", sequence([v(1), v("readInt8")])),
    ("uchar", sequence([v(1), v("readUInt8")])),
    ("uint8", sequence([v(1), v("readUInt8")])),
    ("short", sequence([v(2), v("readInt16")])),
    ("int16", sequence([v(2), v("readInt16")])),
    ("ushort", sequence([v(2), v("readUInt16")])),
    ("uint16", sequence([v(2), v("readUInt16")])),
    ("int", sequence([v(4), v("readInt32")])),
    ("int32", sequence([v(4), v("readInt32")])),
    ("uint", sequence([v(4), v("readUInt32")])),
    ("uint32", sequence([v(4), v("readUInt32")])),
    ("float", sequence([v(4), v("readFloat")])),
    ("float32", sequence([v(4), v("readFloat")])),
    ("double", sequence([v(8), v("readDouble")])),
    ("float64", sequence([v(8), v("readDouble")])),
  ])
  obj([("parseReferencePly", v(parse_reference_ply))])
}
