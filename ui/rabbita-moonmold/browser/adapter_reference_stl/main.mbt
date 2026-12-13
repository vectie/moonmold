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
  spread,
  fallback,
  coalesce,
  then_value,
  optional_method,
  scalar,
  throw_value,
}

///|
let api_bindings : V = obj([])

///|
let reject : Ref[V] = Ref(undef())

///|
let number_value : Ref[V] = Ref(undef())

///|
fn parse_reference_stl(bytes : V, factor : V) -> V {
  let vertices : V = sequence([])
  let triangles : V = sequence([])
  let indices : V = make(global_value("Map"), [])
  let losses : V = make(global_value("Set"), [
    sequence([v("facet normals (recomputed from winding)")]),
  ])
  fn facet(points : V, location : V) -> V {
    let scaled : V = call(points, "map", [
      v(fn(p : V) -> V {
        return call(p, "map", [
          v(fn(n : V) -> V { return v(number(n) * number(factor)) }),
        ])
      }),
    ])
    if truthy(
        call(scaled, "some", [
          v(fn(p : V) -> V {
            return call(p, "some", [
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
            ])
          }),
        ]),
      ) {
      invoke(reject.val, [
        v(string(location) + ": invalid or out-of-range STL coordinate"),
      ])
      |> ignore
    }
    let group_808 : V = scaled
    let a : V = opt(group_808, "0")
    let b : V = opt(group_808, "1")
    let c : V = opt(group_808, "2")
    let u : V = call(b, "map", [
      v(fn(n : V, i : V) -> V { return v(number(n) - number(lookup(a, i))) }),
    ])
    let v_value : V = call(c, "map", [
      v(fn(n : V, i : V) -> V { return v(number(n) - number(lookup(a, i))) }),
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
      invoke(reject.val, [v(string(location) + ": degenerate STL triangle")])
      |> ignore
    }
    call(triangles, "push", [
      call(scaled, "map", [
        v(fn(point : V) -> V {
          let key : V = call(point, "join", [v(",")])
          if truthy(v(!truthy(call(indices, "has", [key])))) {
            call(indices, "set", [key, prop(vertices, "length")]) |> ignore
            call(vertices, "push", [point]) |> ignore
          }
          return call(indices, "get", [key])
        }),
      ]),
    ])
    |> ignore
    undef()
  }
  let count : V = if truthy(v(scalar(bytes, "length") >= 84.0)) {
    call(bytes, "readUInt32LE", [v(80)])
  } else {
    v(0)
  }
  let mut encoding : V = undef()
  if truthy(
      then_value(v(scalar(bytes, "length") >= 84.0), () => {
        v(same(prop(bytes, "length"), combine(v(84), v(number(count) * 50.0))))
      }),
    ) {
    ({
      encoding = v("binary")
      encoding
    })
    |> ignore
    call(losses, "add", [v("binary header")]) |> ignore
    for i = v(0); truthy(v(number(i) < number(count))); i = v(number(i) + 1.0) {
      let offset : V = combine(v(84), v(number(i) * 50.0))
      let points : V = call(sequence([v(0), v(1), v(2)]), "map", [
        v(fn(p : V) -> V {
          return call(sequence([v(0), v(1), v(2)]), "map", [
            v(fn(axis : V) -> V {
              return call(bytes, "readFloatLE", [
                combine(
                  combine(combine(offset, v(12)), v(number(p) * 12.0)),
                  v(number(axis) * 4.0),
                ),
              ])
            }),
          ])
        }),
      ])
      facet(points, v("Facet " + string(combine(i, v(1))))) |> ignore
      if truthy(call(bytes, "readUInt16LE", [combine(offset, v(48))])) {
        call(losses, "add", [
          v("binary facet attributes (including possible colors)"),
        ])
        |> ignore
      }
    }
  } else {
    ({
      encoding = v("ascii")
      encoding
    })
    |> ignore
    let text : V = call(call(bytes, "toString", [v("utf8")]), "replace", [
      make(global_value("RegExp"), [v("^\\uFEFF"), v("")]),
      v(""),
    ])
    if truthy(
        fallback(
          v(
            !truthy(
              call(
                make(global_value("RegExp"), [v("^\\s*solid(?:\\s|$)"), v("")]),
                "test",
                [text],
              ),
            ),
          ),
          () => {
            call(
              make(global_value("RegExp"), [
                v("[^\\x09\\x0a\\x0d\\x20-\\x7e]"),
                v(""),
              ]),
              "test",
              [text],
            )
          },
        ),
      ) {
      invoke(reject.val, [
        v(
          "STL must be ASCII text or binary with an exact 84 + 50 × triangle count byte length",
        ),
      ])
      |> ignore
    }
    let lines : V = call(
      call(
        call(text, "split", [
          make(global_value("RegExp"), [v("\\r?\\n"), v("")]),
        ]),
        "map",
        [
          v(fn(raw_value : V, i : V) -> V {
            return obj([
              ("text", call(raw_value, "trim", [])),
              ("line", combine(i, v(1))),
            ])
          }),
        ],
      ),
      "filter",
      [v(fn(row : V) -> V { return prop(row, "text") })],
    )
    let mut cursor : V = v(0)
    fn take(pattern : V, label : V) -> V {
      let row : V = lookup(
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
      )
      let match_value : V = optional_method(opt(row, "text"), "match", [pattern])
      if truthy(v(!truthy(match_value))) {
        invoke(reject.val, [
          v(
            "Line " +
            string(
              coalesce(
                coalesce(opt(row, "line"), () => {
                  opt(call(lines, "at", [v(-1.0)]), "line")
                }),
                () => v(1),
              ),
            ) +
            ": expected " +
            string(label),
          ),
        ])
        |> ignore
      }
      return obj([("row", row), ("match", match_value)])
    }
    fn vector(prefix : V) -> V {
      let group_2628 : V = take(
        make(global_value("RegExp"), [
          v("^" + string(prefix) + "\\s+(\\S+)\\s+(\\S+)\\s+(\\S+)$"),
        ]),
        v(string(prefix) + " with three numbers"),
      )
      let row : V = prop(group_2628, "row")
      let match_value : V = prop(group_2628, "match")
      let values : V = call(match_value, "slice", [v(1)])
      if truthy(
          call(values, "some", [
            v(fn(value : V) -> V {
              return fallback(
                v(!truthy(call(number_value.val, "test", [value]))),
                () => {
                  v(
                    !truthy(
                      call(global_value("Number"), "isFinite", [
                        invoke(global_value("Number"), [value]),
                      ]),
                    ),
                  )
                },
              )
            }),
          ]),
        ) {
        invoke(reject.val, [
          v("Line " + string(prop(row, "line")) + ": invalid STL number"),
        ])
        |> ignore
      }
      return call(values, "map", [global_value("Number")])
    }
    let opening : V = coalesce(
      lookup(
        prop(
          take(
            make(global_value("RegExp"), [v("^solid(?:\\s+(.*))?$"), v("")]),
            v("solid"),
          ),
          "match",
        ),
        v(1),
      ),
      () => v(""),
    )
    call(losses, "add", [v("solid name")]) |> ignore
    while truthy(
            optional_method(opt(lookup(lines, cursor), "text"), "startsWith", [
              v("facet"),
            ]),
          ) {
      let line : V = prop(lookup(lines, cursor), "line")
      vector(v("facet\\s+normal")) |> ignore
      take(
        make(global_value("RegExp"), [v("^outer\\s+loop$"), v("")]),
        v("outer loop"),
      )
      |> ignore
      let points : V = sequence([
        vector(v("vertex")),
        vector(v("vertex")),
        vector(v("vertex")),
      ])
      take(make(global_value("RegExp"), [v("^endloop$"), v("")]), v("endloop"))
      |> ignore
      take(
        make(global_value("RegExp"), [v("^endfacet$"), v("")]),
        v("endfacet"),
      )
      |> ignore
      facet(points, v("Line " + string(line))) |> ignore
    }
    let closing : V = coalesce(
      lookup(
        prop(
          take(
            make(global_value("RegExp"), [v("^endsolid(?:\\s+(.*))?$"), v("")]),
            v("endsolid"),
          ),
          "match",
        ),
        v(1),
      ),
      () => v(""),
    )
    if truthy(then_value(closing, () => v(!same(closing, opening)))) {
      invoke(reject.val, [
        v(
          "STL solid and endsolid names must match when an endsolid name is supplied",
        ),
      ])
      |> ignore
    }
    if truthy(v(!same(cursor, prop(lines, "length")))) {
      invoke(reject.val, [
        v(
          "Line " +
          string(prop(lookup(lines, cursor), "line")) +
          ": only one ASCII STL solid is supported",
        ),
      ])
      |> ignore
    }
  }
  if truthy(v(!truthy(prop(triangles, "length")))) {
    invoke(reject.val, [v("STL requires at least one triangle")]) |> ignore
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
  number_value.val = make(global_value("RegExp"), [
    v("^[+-]?(?:\\d+\\.?\\d*|\\.\\d+)(?:[eE][+-]?\\d+)?$"),
    v(""),
  ])
  obj([("parseReferenceStl", v(parse_reference_stl))])
}
