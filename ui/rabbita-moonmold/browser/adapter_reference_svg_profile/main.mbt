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
  wrap_exception,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let k_svg_profile_max_bytes : Ref[V] = Ref(undef())

///|
let k_svg_profile_import_contract : Ref[V] = Ref(undef())

///|
let k_svg_path_import_contract : Ref[V] = Ref(undef())

///|
let k_svg_basic_import_contract : Ref[V] = Ref(undef())

///|
let k_svg_cutout_import_contract : Ref[V] = Ref(undef())

///|
let outline_tags : Ref[V] = Ref(undef())

///|
let basic_attributes : Ref[V] = Ref(undef())

///|
let reject : Ref[V] = Ref(undef())

///|
let decimal : Ref[V] = Ref(undef())

///|
let drawing_tags : Ref[V] = Ref(undef())

///|
let containers : Ref[V] = Ref(undef())

///|
let display_attributes : Ref[V] = Ref(undef())

///|
let coordinate_convention : Ref[V] = Ref(undef())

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
fn decode_attribute(value : V) -> V {
  if truthy(
      call(
        make(global_value("RegExp"), [
          v("&(?!(?:amp|lt|gt|quot|apos|#\\d+|#x[0-9a-fA-F]+);)"),
          v(""),
        ]),
        "test",
        [value],
      ),
    ) {
    invoke(reject.val, [
      v("Only predefined and numeric XML entities are supported"),
    ])
    |> ignore
  }
  return call(value, "replace", [
    make(global_value("RegExp"), [
      v("&(amp|lt|gt|quot|apos|#\\d+|#x[0-9a-fA-F]+);"),
      v("g"),
    ]),
    v(fn(__value : V, entity : V) -> V {
      let named : V = obj([
        ("amp", v("&")),
        ("lt", v("<")),
        ("gt", v(">")),
        ("quot", v("\"")),
        ("apos", v("'")),
      ])
      if truthy(call(global_value("Reflect"), "has", [named, entity])) {
        return lookup(named, entity)
      }
      let point : V = if truthy(call(entity, "startsWith", [v("#x")])) {
        invoke(global_value("parseInt"), [call(entity, "slice", [v(2)]), v(16)])
      } else {
        @host.v(@host.number(call(entity, "slice", [v(1)])))
      }
      if truthy(
          fallback(
            fallback(
              fallback(
                fallback(
                  v(
                    !truthy(
                      call(global_value("Number"), "isSafeInteger", [point]),
                    ),
                  ),
                  () => {
                    then_value(v(number(point) < 32.0), () => {
                      v(
                        !truthy(
                          call(sequence([v(9), v(10), v(13)]), "includes", [
                            point,
                          ]),
                        ),
                      )
                    })
                  },
                ),
                () => v(number(point) > 1114111.0),
              ),
              () => {
                then_value(v(number(point) >= 55296.0), () => {
                  v(number(point) <= 57343.0)
                })
              },
            ),
            () => call(sequence([v(65534), v(65535)]), "includes", [point]),
          ),
        ) {
        invoke(reject.val, [v("Invalid XML character entity")]) |> ignore
      }
      return call(global_value("String"), "fromCodePoint", [point])
    }),
  ])
}

///|
fn attributes(raw_value : V) -> V {
  let attrs : V = call(global_value("Object"), "create", [absent])
  let attribute : V = make(global_value("RegExp"), [
    v("\\s+([A-Za-z_][A-Za-z0-9_.:-]*)\\s*=\\s*(?:\"([^\"<]*)\"|'([^'<]*)')"),
    v("y"),
  ])
  let mut offset : V = v(0)
  while truthy(call(call(raw_value, "slice", [offset]), "trim", [])) {
    put(attribute, "lastIndex", offset) |> ignore
    let match_value : V = call(attribute, "exec", [raw_value])
    if truthy(v(!truthy(match_value))) {
      invoke(reject.val, [
        v("SVG attributes must be distinct, quoted XML attributes"),
      ])
      |> ignore
    }
    if truthy(
        call(global_value("Object"), "hasOwn", [
          attrs,
          lookup(match_value, v(1)),
        ]),
      ) {
      invoke(reject.val, [
        v("Duplicate SVG attribute " + string(lookup(match_value, v(1)))),
      ])
      |> ignore
    }
    put(
      attrs,
      string(lookup(match_value, v(1))),
      decode_attribute(
        coalesce(lookup(match_value, v(2)), () => lookup(match_value, v(3))),
      ),
    )
    |> ignore
    ({
      offset = prop(attribute, "lastIndex")
      offset
    })
    |> ignore
  }
  return attrs
}

///|
fn parse_drawing(text : V) -> V {
  if truthy(
      fallback(v(!same(v(type_name(text)), v("string"))), () => {
        v(
          number(call(global_value("Buffer"), "byteLength", [text, v("utf8")])) >
          number(k_svg_profile_max_bytes.val),
        )
      }),
    ) {
    invoke(reject.val, [v("SVG must be UTF-8 text no larger than 400000 bytes")])
    |> ignore
  }
  let bytes : V = call(global_value("Buffer"), "from", [text, v("utf8")])
  if truthy(
      fallback(v(!same(call(bytes, "toString", [v("utf8")]), text)), () => {
        call(
          make(global_value("RegExp"), [
            v("[\\x00-\\x08\\x0b\\x0c\\x0e-\\x1f\\ufffe\\uffff]"),
            v(""),
          ]),
          "test",
          [text],
        )
      }),
    ) {
    invoke(reject.val, [v("SVG contains unsupported XML characters")]) |> ignore
  }
  let xml : V = call(
    call(text, "replace", [
      make(global_value("RegExp"), [v("^\\ufeff"), v("")]),
      v(""),
    ]),
    "replace",
    [
      make(global_value("RegExp"), [
        v(
          "^<\\?xml\\s+version\\s*=\\s*(['\"])1\\.0\\1(?:\\s+encoding\\s*=\\s*(['\"])UTF-8\\2)?(?:\\s+standalone\\s*=\\s*(['\"])(?:yes|no)\\3)?\\s*\\?>",
        ),
        v("i"),
      ]),
      v(""),
    ],
  )
  let tokens : V = make(global_value("RegExp"), [
    v(
      "<!--[\\s\\S]*?-->|<\\/[A-Za-z_][A-Za-z0-9_.:-]*\\s*>|<[A-Za-z_][A-Za-z0-9_.:-]*(?:\\s+[A-Za-z_][A-Za-z0-9_.:-]*\\s*=\\s*(?:\"[^\"<]*\"|'[^'<]*'))*\\s*\\/?>|[^<]+",
    ),
    v("gy"),
  ])
  let stack : V = sequence([])
  let elements : V = sequence([])
  let shapes : V = sequence([])
  let mut offset : V = v(0)
  let mut root : V = absent
  let mut comment_count : V = v(0)
  while truthy(v(number(offset) < scalar(xml, "length"))) {
    put(tokens, "lastIndex", offset) |> ignore
    let match_value : V = call(tokens, "exec", [xml])
    if truthy(v(!truthy(match_value))) {
      invoke(reject.val, [
        v(
          "Unsupported or malformed SVG XML; DTD, CDATA and processing instructions are not supported",
        ),
      ])
      |> ignore
    }
    let token : V = lookup(match_value, v(0))
    ({
      offset = prop(tokens, "lastIndex")
      offset
    })
    |> ignore
    if truthy(call(token, "startsWith", [v("<!--")])) {
      if truthy(
          call(call(token, "slice", [v(4), v(-3.0)]), "includes", [v("--")]),
        ) {
        invoke(reject.val, [v("Malformed SVG XML comment")]) |> ignore
      }
      ({
        let prior = comment_count
        ({
          comment_count = combine(comment_count, v(1))
          comment_count
        })
        |> ignore
        prior
      })
      |> ignore
      continue
    }
    if truthy(v(!truthy(call(token, "startsWith", [v("<")])))) {
      if truthy(
          then_value(call(token, "trim", []), () => {
            v(
              !truthy(
                call(sequence([v("title"), v("desc"), v("text")]), "includes", [
                  opt(call(stack, "at", [v(-1.0)]), "tag"),
                ]),
              ),
            )
          }),
        ) {
        invoke(reject.val, [v("Unexpected text outside an SVG text element")])
        |> ignore
      }
      decode_attribute(token) |> ignore
      continue
    }
    if truthy(call(token, "startsWith", [v("</")])) {
      let tag : V = call(call(token, "slice", [v(2), v(-1.0)]), "trim", [])
      if truthy(v(!same(opt(call(stack, "pop", []), "tag"), tag))) {
        invoke(reject.val, [v("SVG XML elements must close in order")])
        |> ignore
      }
      continue
    }
    let parts : V = call(
      make(global_value("RegExp"), [
        v("^<([A-Za-z_][A-Za-z0-9_.:-]*)([\\s\\S]*?)(\\/?)>$"),
        v(""),
      ]),
      "exec",
      [token],
    )
    let tag : V = lookup(parts, v(1))
    if truthy(
        then_value(
          then_value(v(!truthy(call(containers.val, "has", [tag]))), () => {
            v(!truthy(call(drawing_tags.val, "has", [tag])))
          }),
          () => {
            v(
              !truthy(
                call(sequence([v("title"), v("desc")]), "includes", [tag]),
              ),
            )
          },
        ),
      ) {
      invoke(reject.val, [
        v(
          "Unsupported SVG element <" +
          string(tag) +
          ">; convert to an unstyled polygon or closed polyline",
        ),
      ])
      |> ignore
    }
    if truthy(
        fallback(v(scalar(elements, "length") >= 1000.0), () => {
          v(scalar(stack, "length") >= 32.0)
        }),
      ) {
      invoke(reject.val, [v("SVG exceeds 1000 elements or 32 nesting levels")])
      |> ignore
    }
    if truthy(
        fallback(then_value(v(!truthy(root)), () => v(!same(tag, v("svg")))), () => {
          then_value(root, () => v(same(prop(stack, "length"), v(0))))
        }),
      ) {
      invoke(reject.val, [v("SVG requires exactly one root <svg> element")])
      |> ignore
    }
    if truthy(then_value(root, () => v(same(tag, v("svg"))))) {
      invoke(reject.val, [v("Nested SVG viewports are unsupported")]) |> ignore
    }
    if truthy(
        call(stack, "some", [
          v(fn(parent : V) -> V {
            return fallback(
              call(drawing_tags.val, "has", [prop(parent, "tag")]),
              () => {
                call(sequence([v("title"), v("desc")]), "includes", [
                  prop(parent, "tag"),
                ])
              },
            )
          }),
        ]),
      ) {
      invoke(reject.val, [
        v("Nested content inside drawing/text elements is unsupported"),
      ])
      |> ignore
    }
    let node : V = obj([
      ("tag", tag),
      ("attrs", attributes(lookup(parts, v(2)))),
      ("index", combine(prop(elements, "length"), v(1))),
      (
        "parents",
        sequence(
          spread([v(call(global_value("Array"), "from", [stack]))]).cast(),
        ),
      ),
    ])
    if truthy(
        then_value(
          then_value(v(same(tag, v("svg"))), () => {
            v(!same(prop(prop(node, "attrs"), "xmlns"), undef()))
          }),
          () => {
            v(
              !same(
                prop(prop(node, "attrs"), "xmlns"),
                v("http://www.w3.org/2000/svg"),
              ),
            )
          },
        ),
      ) {
      invoke(reject.val, [v("Root namespace must be the SVG namespace")])
      |> ignore
    }
    if truthy(
        call(
          call(global_value("Object"), "keys", [prop(node, "attrs")]),
          "some",
          [
            v(fn(key : V) -> V {
              return call(
                make(global_value("RegExp"), [v("^on"), v("i")]),
                "test",
                [key],
              )
            }),
          ],
        ),
      ) {
      invoke(reject.val, [v("SVG event handlers are unsupported")]) |> ignore
    }
    call(elements, "push", [node]) |> ignore
    if truthy(v(!truthy(root))) {
      ({
        root = node
        root
      })
      |> ignore
    }
    if truthy(call(drawing_tags.val, "has", [tag])) {
      call(shapes, "push", [node]) |> ignore
    }
    if truthy(v(!truthy(lookup(parts, v(3))))) {
      call(stack, "push", [node]) |> ignore
    }
  }
  if truthy(fallback(v(!truthy(root)), () => prop(stack, "length"))) {
    invoke(reject.val, [v("SVG requires a complete root element")]) |> ignore
  }
  return obj([
    ("root", root),
    ("elements", elements),
    ("shapes", shapes),
    ("commentCount", comment_count),
    ("bytes", bytes),
    (
      "source_sha256",
      call(
        call(
          invoke(prop(prop(api_bindings, "dependency_0"), "createHash"), [
            v("sha256"),
          ]),
          "update",
          [bytes],
        ),
        "digest",
        [v("hex")],
      ),
    ),
  ])
}

///|
fn outline(node : V) -> V {
  if truthy(
      fallback(v(!truthy(node)), () => {
        v(!truthy(call(outline_tags.val, "includes", [prop(node, "tag")])))
      }),
    ) {
    invoke(reject.val, [
      v("Select a supported closed outline or basic shape from the inventory"),
    ])
    |> ignore
  }
  for
    ancestor in entries(
      sequence(
        spread([
          v(call(global_value("Array"), "from", [prop(node, "parents")])),
          sequence([node]),
        ]).cast(),
      ),
    ) {
    if truthy(
        v(
          !truthy(
            call(
              sequence(
                spread([
                  sequence([v("svg")]),
                  sequence([v("g")]),
                  v(call(global_value("Array"), "from", [outline_tags.val])),
                ]).cast(),
              ),
              "includes",
              [prop(ancestor, "tag")],
            ),
          ),
        ),
      ) {
      invoke(reject.val, [
        v(
          "Outline inside <" +
          string(prop(ancestor, "tag")) +
          "> is unsupported; use a directly drawn outline",
        ),
      ])
      |> ignore
    }
    let allowed : V = make(global_value("Set"), [
      sequence(
        spread([
          v(call(global_value("Array"), "from", [display_attributes.val])),
          v(
            call(global_value("Array"), "from", [
              if truthy(v(same(prop(ancestor, "tag"), v("svg")))) {
                sequence([
                  v("xmlns"),
                  v("width"),
                  v("height"),
                  v("viewBox"),
                  v("preserveAspectRatio"),
                  v("version"),
                ])
              } else {
                sequence([])
              },
            ]),
          ),
          v(
            call(global_value("Array"), "from", [
              if truthy(
                  call(sequence([v("polygon"), v("polyline")]), "includes", [
                    prop(ancestor, "tag"),
                  ]),
                ) {
                sequence([v("points")])
              } else {
                sequence([])
              },
            ]),
          ),
          v(
            call(global_value("Array"), "from", [
              if truthy(v(same(prop(ancestor, "tag"), v("path")))) {
                sequence([v("d")])
              } else {
                sequence([])
              },
            ]),
          ),
          v(
            call(global_value("Array"), "from", [
              coalesce(lookup(basic_attributes.val, prop(ancestor, "tag")), () => {
                sequence([])
              }),
            ]),
          ),
        ]).cast(),
      ),
    ])
    for
      key in entries(
        call(global_value("Object"), "keys", [prop(ancestor, "attrs")]),
      ) {
      if truthy(v(!truthy(call(allowed, "has", [key])))) {
        invoke(reject.val, [
          v(
            "Unsupported " +
            string(key) +
            " on <" +
            string(prop(ancestor, "tag")) +
            ">; transforms, CSS, clipping and references must be resolved explicitly before import",
          ),
        ])
        |> ignore
      }
    }
    if truthy(
        then_value(v(same(prop(node, "tag"), v("path"))), () => {
          call(global_value("Reflect"), "has", [
            prop(ancestor, "attrs"),
            v("fill-rule"),
          ])
        }),
      ) {
      invoke(reject.val, [
        v(
          "Path fill-rule interpretation is unsupported; supply a single simple contour without fill-rule",
        ),
      ])
      |> ignore
    }
  }
  if truthy(v(same(prop(node, "tag"), v("path")))) {
    return obj([
      (
        "path",
        invoke(prop(prop(api_bindings, "dependency_3"), "parseAbsolutePath"), [
          prop(prop(node, "attrs"), "d"),
        ]),
      ),
      ("points", absent),
      ("removed_closing_endpoint", absent),
    ])
  }
  if truthy(lookup(basic_attributes.val, prop(node, "tag"))) {
    let read : V = v(fn(key : V, fallback_value : V) -> V {
      return number_value(
        coalesce(lookup(prop(node, "attrs"), key), () => fallback_value),
        v("SVG " + string(prop(node, "tag")) + " " + string(key)),
      )
    })
    if truthy(v(same(prop(node, "tag"), v("rect")))) {
      let x : V = invoke(read, [v("x"), v("0")])
      let y : V = invoke(read, [v("y"), v("0")])
      let width : V = invoke(read, [v("width")])
      let height : V = invoke(read, [v("height")])
      if truthy(
          fallback(v(number(width) <= 0.0), () => v(number(height) <= 0.0)),
        ) {
        invoke(reject.val, [v("Rectangle width and height must be positive")])
        |> ignore
      }
      if truthy(
          fallback(v(!same(invoke(read, [v("rx"), v("0")]), v(0))), () => {
            v(!same(invoke(read, [v("ry"), v("0")]), v(0)))
          }),
        ) {
        invoke(reject.val, [
          v(
            "Rounded rectangles are unsupported; rx and ry must be absent or zero",
          ),
        ])
        |> ignore
      }
      return obj([
        (
          "points",
          sequence([
            sequence([x, y]),
            sequence([combine(x, width), y]),
            sequence([combine(x, width), combine(y, height)]),
            sequence([x, combine(y, height)]),
          ]),
        ),
        ("removed_closing_endpoint", v(false)),
        (
          "basic",
          obj([("x", x), ("y", y), ("width", width), ("height", height)]),
        ),
      ])
    }
    let cx : V = invoke(read, [v("cx"), v("0")])
    let cy : V = invoke(read, [v("cy"), v("0")])
    let rx : V = invoke(read, [
      if truthy(v(same(prop(node, "tag"), v("circle")))) {
        v("r")
      } else {
        v("rx")
      },
    ])
    let ry : V = if truthy(v(same(prop(node, "tag"), v("circle")))) {
      rx
    } else {
      invoke(read, [v("ry")])
    }
    if truthy(fallback(v(number(rx) <= 0.0), () => v(number(ry) <= 0.0))) {
      invoke(reject.val, [v("Circle/ellipse radii must be positive")]) |> ignore
    }
    return obj([
      ("points", absent),
      ("ellipse", obj([("cx", cx), ("cy", cy), ("rx", rx), ("ry", ry)])),
      ("basic", obj([("cx", cx), ("cy", cy), ("rx", rx), ("ry", ry)])),
      ("removed_closing_endpoint", v(false)),
    ])
  }
  let raw_value : V = prop(prop(node, "attrs"), "points")
  if truthy(
      fallback(v(!same(v(type_name(raw_value)), v("string"))), () => {
        v(!truthy(call(raw_value, "trim", [])))
      }),
    ) {
    invoke(reject.val, [v("Selected outline requires a points attribute")])
    |> ignore
  }
  if truthy(
      call(
        make(global_value("RegExp"), [v("^\\s*,|,\\s*$|,\\s*,"), v("")]),
        "test",
        [raw_value],
      ),
    ) {
    invoke(reject.val, [
      v("points requires comma/whitespace-separated XY pairs"),
    ])
    |> ignore
  }
  let values : V = call(
    call(call(raw_value, "trim", []), "split", [
      make(global_value("RegExp"), [v("[\\s,]+"), v("")]),
    ]),
    "map",
    [v(fn(value : V) -> V { return number_value(value, v("SVG point")) })],
  )
  if truthy(v(scalar(values, "length").mod(2.0))) {
    invoke(reject.val, [v("points requires complete XY pairs")]) |> ignore
  }
  let points : V = sequence([])
  for i = v(0)
      truthy(v(number(i) < scalar(values, "length")))
      i = combine(i, v(2)) {
    call(points, "push", [
      sequence([lookup(values, i), lookup(values, combine(i, v(1)))]),
    ])
    |> ignore
  }
  let repeated : V = then_value(
    then_value(v(scalar(points, "length") > 1.0), () => {
      v(
        same(
          lookup(lookup(points, v(0)), v(0)),
          lookup(call(points, "at", [v(-1.0)]), v(0)),
        ),
      )
    }),
    () => {
      v(
        same(
          lookup(lookup(points, v(0)), v(1)),
          lookup(call(points, "at", [v(-1.0)]), v(1)),
        ),
      )
    },
  )
  if truthy(
      then_value(v(same(prop(node, "tag"), v("polyline"))), () => {
        v(!truthy(repeated))
      }),
    ) {
    invoke(reject.val, [
      v(
        "Polyline must explicitly repeat its first point at the end; open outlines are not closed automatically",
      ),
    ])
    |> ignore
  }
  if truthy(repeated) {
    call(points, "pop", []) |> ignore
  }
  if truthy(
      fallback(v(scalar(points, "length") < 3.0), () => {
        v(scalar(points, "length") > 128.0)
      }),
    ) {
    invoke(reject.val, [
      v(
        "Selected outline needs 3–128 vertices after removing one closing endpoint",
      ),
    ])
    |> ignore
  }
  return obj([("points", points), ("removed_closing_endpoint", repeated)])
}

///|
fn inventory(drawing : V) -> V {
  let counts : V = obj([])
  for node in entries(prop(drawing, "shapes")) {
    put(
      counts,
      string(prop(node, "tag")),
      combine(coalesce(lookup(counts, prop(node, "tag")), () => v(0)), v(1)),
    )
    |> ignore
  }
  let candidates : V = call(
    call(prop(drawing, "shapes"), "filter", [
      v(fn(node : V) -> V {
        return call(outline_tags.val, "includes", [prop(node, "tag")])
      }),
    ]),
    "map",
    [
      v(fn(node : V) -> V {
        let mut parsed : V = absent
        let mut reason : V = absent
        let attempted = wrap_exception(() => {
          ({
            parsed = outline(node)
            parsed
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
          ("element_index", prop(node, "index")),
          (
            "element_id",
            coalesce(prop(prop(node, "attrs"), "id"), () => absent),
          ),
          ("element_type", prop(node, "tag")),
          ("supported", v(!same(parsed, absent))),
          (
            "vertex_count",
            coalesce(opt(opt(parsed, "points"), "length"), () => absent),
          ),
          (
            "removed_closing_endpoint",
            coalesce(opt(parsed, "removed_closing_endpoint"), () => absent),
          ),
          (
            "requires_tolerance",
            call(sequence([v("path"), v("circle"), v("ellipse")]), "includes", [
              prop(node, "tag"),
            ]),
          ),
          (
            "source_segment_count",
            coalesce(opt(opt(opt(parsed, "path"), "segments"), "length"), () => {
              if truthy(opt(parsed, "ellipse")) {
                v(1)
              } else {
                absent
              }
            }),
          ),
          ("reason", reason),
        ])
      }),
    ],
  )
  return obj([
    ("contract_id", v("moonmold.reference-svg-inventory.v2")),
    ("source_sha256", prop(drawing, "source_sha256")),
    ("source_byte_length", prop(prop(drawing, "bytes"), "length")),
    ("element_count", prop(prop(drawing, "elements"), "length")),
    ("drawing_element_count", prop(prop(drawing, "shapes"), "length")),
    ("drawing_element_type_counts", counts),
    ("candidates", candidates),
    (
      "viewport_hints",
      obj([
        (
          "width",
          coalesce(prop(prop(prop(drawing, "root"), "attrs"), "width"), () =>
            absent),
        ),
        (
          "height",
          coalesce(prop(prop(prop(drawing, "root"), "attrs"), "height"), () =>
            absent),
        ),
        (
          "viewBox",
          coalesce(prop(prop(prop(drawing, "root"), "attrs"), "viewBox"), () =>
            absent),
        ),
        (
          "preserveAspectRatio",
          coalesce(
            prop(prop(prop(drawing, "root"), "attrs"), "preserveAspectRatio"),
            () => absent,
          ),
        ),
      ]),
    ),
    (
      "qualification",
      v(
        "Raw polygon/closed-polyline, unrounded rect, circle, ellipse or one absolute M/L/Q/C/Z closed path. Curves require explicit max_error; approximation limits and simple-ring geometry checked on import. Explicit scale, units and y-down-to-y-up convention required; viewport hints are never applied.",
      ),
    ),
    ("physical_authority", v(false)),
  ])
}

///|
fn inspect_reference_svg(input : V) -> V {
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
fn import_reference_svg_profile(input : V) -> V {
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
                      v("element"),
                      v("opening_element"),
                      v("units"),
                      v("units_per_svg_unit"),
                      v("coordinate_convention"),
                      v("height"),
                      v("name"),
                      v("max_error"),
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
    invoke(reject.val, [
      v(
        "Expected text, element, optional opening_element, units, units_per_svg_unit, coordinate_convention, height, name and optional curve max_error only",
      ),
    ])
    |> ignore
  }
  if truthy(
      fallback(
        v(
          !truthy(
            call(global_value("Number"), "isSafeInteger", [
              prop(input, "element"),
            ]),
          ),
        ),
        () => v(number(prop(input, "element")) < 1.0),
      ),
    ) {
    invoke(reject.val, [
      v("Choose an explicit one-based XML element index from the inventory"),
    ])
    |> ignore
  }
  let has_opening : V = call(global_value("Object"), "hasOwn", [
    input,
    v("opening_element"),
  ])
  if truthy(
      then_value(has_opening, () => {
        fallback(
          fallback(
            v(
              !truthy(
                call(global_value("Number"), "isSafeInteger", [
                  prop(input, "opening_element"),
                ]),
              ),
            ),
            () => v(number(prop(input, "opening_element")) < 1.0),
          ),
          () => v(same(prop(input, "opening_element"), prop(input, "element"))),
        )
      }),
    ) {
    invoke(reject.val, [
      v(
        "opening_element must be an explicit distinct one-based XML element index",
      ),
    ])
    |> ignore
  }
  if truthy(
      fallback(
        fallback(
          v(!same(v(type_name(prop(input, "units_per_svg_unit"))), v("number"))),
          () => {
            v(
              !truthy(
                call(global_value("Number"), "isFinite", [
                  prop(input, "units_per_svg_unit"),
                ]),
              ),
            )
          },
        ),
        () => v(number(prop(input, "units_per_svg_unit")) <= 0.0),
      ),
    ) {
    invoke(reject.val, [
      v(
        "units_per_svg_unit must be an explicit positive finite scale in the selected units",
      ),
    ])
    |> ignore
  }
  if truthy(
      v(!same(prop(input, "coordinate_convention"), coordinate_convention.val)),
    ) {
    invoke(reject.val, [
      v(
        "coordinate_convention must explicitly be " +
        string(coordinate_convention.val) +
        ": x = svg_x × scale, y = −svg_y × scale, z = 0",
      ),
    ])
    |> ignore
  }
  let drawing : V = parse_drawing(prop(input, "text"))
  let selected : V = lookup(
    prop(drawing, "elements"),
    v(number(prop(input, "element")) - 1.0),
  )
  let parsed : V = outline(selected)
  let opening : V = if truthy(has_opening) {
    lookup(
      prop(drawing, "elements"),
      v(number(prop(input, "opening_element")) - 1.0),
    )
  } else {
    absent
  }
  if truthy(
      then_value(has_opening, () => {
        v(
          !truthy(
            call(sequence([selected, opening]), "every", [
              v(fn(node : V) -> V {
                return call(
                  sequence([v("polygon"), v("polyline"), v("rect")]),
                  "includes",
                  [opt(node, "tag")],
                )
              }),
            ]),
          ),
        )
      }),
    ) {
    invoke(reject.val, [
      v(
        "Outer and opening selections must both be straight-edged polygon, closed polyline or unrounded rect; no paths, curves or inferred holes",
      ),
    ])
    |> ignore
  }
  let parsed_opening : V = if truthy(has_opening) {
    outline(opening)
  } else {
    absent
  }
  let scale : V = prop(input, "units_per_svg_unit")
  if truthy(
      then_value(
        then_value(v(!truthy(prop(parsed, "path"))), () => {
          v(!truthy(prop(parsed, "ellipse")))
        }),
        () => v(!same(prop(input, "max_error"), undef())),
      ),
    ) {
    invoke(reject.val, [
      v(
        "max_error is only for paths/circles/ellipses; omit it for polygon/polyline/rect",
      ),
    ])
    |> ignore
  }
  let flattened : V = if truthy(prop(parsed, "path")) {
    invoke(prop(prop(api_bindings, "dependency_3"), "flattenAbsolutePath"), [
      prop(parsed, "path"),
      obj([
        ("scale", scale),
        ("units", prop(input, "units")),
        ("max_error", prop(input, "max_error")),
      ]),
    ])
  } else if truthy(prop(parsed, "ellipse")) {
    invoke(prop(prop(api_bindings, "dependency_4"), "flattenBasicEllipse"), [
      prop(parsed, "ellipse"),
      obj([
        ("scale", scale),
        ("units", prop(input, "units")),
        ("max_error", prop(input, "max_error")),
      ]),
    ])
  } else {
    absent
  }
  let scaled : V = coalesce(opt(flattened, "points"), () => {
    call(prop(parsed, "points"), "map", [
      v(fn(arg_0 : V) -> V {
        let group_13999 : V = arg_0
        let x : V = opt(group_13999, "0")
        let y : V = opt(group_13999, "1")
        return sequence([
          v(number(x) * number(scale)),
          v(number(y) * number(scale)),
        ])
      }),
    ])
  })
  let vertices : V = call(scaled, "map", [
    v(fn(arg_0 : V) -> V {
      let group_14066 : V = arg_0
      let x : V = opt(group_14066, "0")
      let y : V = opt(group_14066, "1")
      return call(sequence([x, v(-number(y))]), "map", [
        v(fn(n : V) -> V {
          return if truthy(v(same(n, v(0)))) { v(0) } else { n }
        }),
      ])
    }),
  ])
  let cutout : V = optional_method(opt(parsed_opening, "points"), "map", [
    v(fn(arg_0 : V) -> V {
      let group_14157 : V = arg_0
      let x : V = opt(group_14157, "0")
      let y : V = opt(group_14157, "1")
      return call(
        sequence([v(number(x) * number(scale)), v(-number(y) * number(scale))]),
        "map",
        [
          v(fn(n : V) -> V {
            return if truthy(v(same(n, v(0)))) { v(0) } else { n }
          }),
        ],
      )
    }),
  ])
  let result_value : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "extrudeReferenceProfile"),
    [
      merge([
        obj([
          (
            "contract_id",
            if truthy(has_opening) {
              prop(
                prop(api_bindings, "dependency_2"),
                "EXTRUSION_CUTOUT_CONTRACT",
              )
            } else {
              prop(prop(api_bindings, "dependency_2"), "EXTRUSION_CONTRACT")
            },
          ),
          ("name", prop(input, "name")),
          ("units", prop(input, "units")),
          ("coordinate_frame", v("xy-z-up")),
          ("vertices", vertices),
          ("height", prop(input, "height")),
        ]),
        if truthy(has_opening) {
          obj([("cutout", cutout)])
        } else {
          obj([])
        },
        obj([]),
      ]),
    ],
  )
  let review : V = inventory(drawing)
  let approximation : V = if truthy(flattened) {
    merge([
      obj([]),
      prop(flattened, "approximation"),
      obj([
        ("vertices", vertices),
        ("coordinate_convention", coordinate_convention.val),
      ]),
    ])
  } else {
    absent
  }
  put(
    result_value,
    "svg_import",
    merge([
      obj([
        (
          "contract_id",
          if truthy(has_opening) {
            k_svg_cutout_import_contract.val
          } else if truthy(prop(parsed, "basic")) {
            k_svg_basic_import_contract.val
          } else if truthy(flattened) {
            k_svg_path_import_contract.val
          } else {
            k_svg_profile_import_contract.val
          },
        ),
        (
          "source",
          obj([
            ("media_type", v("image/svg+xml")),
            ("encoding", v("base64")),
            ("bytes", call(prop(drawing, "bytes"), "toString", [v("base64")])),
            ("byte_length", prop(prop(drawing, "bytes"), "length")),
            ("sha256", prop(drawing, "source_sha256")),
          ]),
        ),
        ("element_index", prop(selected, "index")),
        (
          "element_id",
          coalesce(prop(prop(selected, "attrs"), "id"), () => absent),
        ),
        ("element_type", prop(selected, "tag")),
        (
          "source_points",
          if truthy(flattened) {
            absent
          } else {
            prop(parsed, "points")
          },
        ),
        (
          "removed_closing_endpoint",
          coalesce(opt(flattened, "removed_closing_endpoint"), () => {
            prop(parsed, "removed_closing_endpoint")
          }),
        ),
      ]),
      if truthy(prop(parsed, "basic")) {
        obj([("source_basic_shape", prop(parsed, "basic"))])
      } else {
        obj([])
      },
      obj([]),
      if truthy(has_opening) {
        obj([
          (
            "opening",
            merge([
              obj([
                ("element_index", prop(opening, "index")),
                (
                  "element_id",
                  coalesce(prop(prop(opening, "attrs"), "id"), () => absent),
                ),
                ("element_type", prop(opening, "tag")),
                ("source_points", prop(parsed_opening, "points")),
                (
                  "removed_closing_endpoint",
                  prop(parsed_opening, "removed_closing_endpoint"),
                ),
              ]),
              if truthy(prop(parsed_opening, "basic")) {
                obj([("source_basic_shape", prop(parsed_opening, "basic"))])
              } else {
                obj([])
              },
              obj([]),
            ]),
          ),
        ])
      } else {
        obj([])
      },
      obj([]),
      if truthy(flattened) {
        merge([
          obj([]),
          if truthy(prop(parsed, "path")) {
            obj([("source_path", prop(prop(selected, "attrs"), "d"))])
          } else {
            obj([])
          },
          obj([
            ("approximation", approximation),
            (
              "approximation_sha256",
              call(
                call(
                  invoke(
                    prop(prop(api_bindings, "dependency_0"), "createHash"),
                    [v("sha256")],
                  ),
                  "update",
                  [
                    invoke(
                      prop(prop(api_bindings, "dependency_1"), "canonicalJson"),
                      [approximation],
                    ),
                  ],
                ),
                "digest",
                [v("hex")],
              ),
            ),
          ]),
        ])
      } else {
        obj([])
      },
      obj([
        ("units", prop(input, "units")),
        ("units_per_svg_unit", scale),
        ("coordinate_convention", coordinate_convention.val),
        ("viewport_hints", prop(review, "viewport_hints")),
        ("recipe", prop(prop(result_value, "extrusion"), "recipe")),
        (
          "recipe_sha256",
          prop(prop(result_value, "extrusion"), "recipe_sha256"),
        ),
        ("geometry_sha256", prop(result_value, "geometry_sha256")),
        ("layout_sha256", prop(result_value, "layout_sha256")),
        (
          "omitted_drawing_element_count",
          v(
            scalar(prop(drawing, "shapes"), "length") -
            number(if truthy(has_opening) { v(2) } else { v(1) }),
          ),
        ),
        (
          "drawing_element_type_counts",
          prop(review, "drawing_element_type_counts"),
        ),
        (
          "losses",
          sequence([
            if truthy(has_opening) {
              v(
                "Only the explicitly selected outer outline and opening become geometry. Both use the same scale, units and Y reflection; styling, fill rules, winding and other elements do not infer openings or islands",
              )
            } else {
              v(
                "Only the selected outline is imported; styling, stroke width, metadata and other drawing elements do not become geometry",
              )
            },
            v(
              "Root viewport/viewBox/physical size hints are retained but not applied; the operator explicitly supplies units per SVG user-space coordinate",
            ),
            if truthy(flattened) {
              v(
                "Curves are approximated by straight segments at explicit max_error in selected units; source curves are not editable curves in the point recipe. No tolerance relaxation, geometry repair, transforms, holes or fill-rule interpretation",
              )
            } else {
              v(
                "Y is reflected about the SVG origin; no auto-centering, viewport translation, transform, hole inference or tolerance repair",
              )
            },
            v(
              "Y is reflected about the SVG origin. Approximation, original source, editable recipe and derived geometry identities are distinct; no certified dimensional or manufacturing tolerance",
            ),
            v(
              "The original SVG bytes and initial recipe identity are retained here. Save this import record separately: later recipe edits are new revisions and do not inherit this import attestation",
            ),
          ]),
        ),
        ("qualification", prop(result_value, "qualification")),
        ("physical_authority", v(false)),
      ]),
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
  k_svg_profile_max_bytes.val = v(400000)
  k_svg_profile_import_contract.val = v(
    "moonmold.reference-svg-profile-import.v1",
  )
  k_svg_path_import_contract.val = v("moonmold.reference-svg-profile-import.v2")
  k_svg_basic_import_contract.val = v(
    "moonmold.reference-svg-profile-import.v3",
  )
  k_svg_cutout_import_contract.val = v(
    "moonmold.reference-svg-profile-import.v4",
  )
  outline_tags.val = sequence([
    v("polygon"),
    v("polyline"),
    v("path"),
    v("rect"),
    v("circle"),
    v("ellipse"),
  ])
  basic_attributes.val = obj([
    (
      "rect",
      sequence([v("x"), v("y"), v("width"), v("height"), v("rx"), v("ry")]),
    ),
    ("circle", sequence([v("cx"), v("cy"), v("r")])),
    ("ellipse", sequence([v("cx"), v("cy"), v("rx"), v("ry")])),
  ])
  reject.val = v(fn(message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_1"), "AdapterRejection"), [
        v("invalid-reference-svg-profile"),
        message,
      ]),
    )
  })
  decimal.val = make(global_value("RegExp"), [
    v("^[+-]?(?:\\d+(?:\\.\\d*)?|\\.\\d+)(?:[eE][+-]?\\d+)?$"),
    v(""),
  ])
  drawing_tags.val = make(global_value("Set"), [
    sequence([
      v("polygon"),
      v("polyline"),
      v("path"),
      v("rect"),
      v("circle"),
      v("ellipse"),
      v("line"),
      v("text"),
      v("use"),
      v("image"),
    ]),
  ])
  containers.val = make(global_value("Set"), [
    sequence([
      v("svg"),
      v("g"),
      v("defs"),
      v("symbol"),
      v("clipPath"),
      v("mask"),
    ]),
  ])
  display_attributes.val = sequence([
    v("id"),
    v("fill"),
    v("fill-rule"),
    v("fill-opacity"),
    v("stroke"),
    v("stroke-width"),
    v("stroke-linejoin"),
    v("stroke-linecap"),
    v("stroke-opacity"),
    v("opacity"),
  ])
  coordinate_convention.val = v("svg-y-down-to-xy-y-up")
  obj([
    ("SVG_PROFILE_MAX_BYTES", k_svg_profile_max_bytes.val),
    ("SVG_PROFILE_IMPORT_CONTRACT", k_svg_profile_import_contract.val),
    ("SVG_PATH_IMPORT_CONTRACT", k_svg_path_import_contract.val),
    ("SVG_BASIC_IMPORT_CONTRACT", k_svg_basic_import_contract.val),
    ("SVG_CUTOUT_IMPORT_CONTRACT", k_svg_cutout_import_contract.val),
    ("inspectReferenceSvg", v(inspect_reference_svg)),
    ("importReferenceSvgProfile", v(import_reference_svg_profile)),
  ])
}
