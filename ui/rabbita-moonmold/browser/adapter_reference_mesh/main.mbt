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
  fallback,
  coalesce,
  then_value,
  default_value,
  optional_lookup,
  type_name,
  scalar,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let reject : Ref[V] = Ref(undef())

///|
let cross : Ref[V] = Ref(undef())

///|
let sub : Ref[V] = Ref(undef())

///|
let dot : Ref[V] = Ref(undef())

///|
fn import_reference_mesh(arg_0 : V) -> V {
  let group_674 : V = default_value(arg_0, () => obj([]))
  let text : V = prop(group_674, "text")
  let data_base64 : V = prop(group_674, "data_base64")
  let input_format : V = default_value(prop(group_674, "input_format"), () => {
    v("obj")
  })
  let units : V = prop(group_674, "units")
  let name : V = default_value(prop(group_674, "name"), () => v("reference"))
  let part_ids : V = prop(group_674, "part_ids")
  let node_ids : V = prop(group_674, "node_ids")
  if truthy(
      v(
        !truthy(
          call(sequence([v("obj"), v("stl"), v("ply"), v("glb")]), "includes", [
            input_format,
          ]),
        ),
      ),
    ) {
    invoke(reject.val, [v("input_format must be obj, stl, ply or glb")])
    |> ignore
  }
  if truthy(
      then_value(v(!same(part_ids, undef())), () => {
        v(!same(input_format, v("obj")))
      }),
    ) {
    invoke(reject.val, [v("part_ids requires an OBJ source")]) |> ignore
  }
  if truthy(
      then_value(v(!same(node_ids, undef())), () => {
        v(!same(input_format, v("glb")))
      }),
    ) {
    invoke(reject.val, [v("node_ids requires a GLB source")]) |> ignore
  }
  if truthy(
      then_value(v(same(input_format, v("glb"))), () => v(!same(units, v("m")))),
    ) {
    invoke(reject.val, [
      v(
        "GLB requires units m; glTF defines metres/Y-up and import converts to mm/Z-up",
      ),
    ])
    |> ignore
  }
  let factor : V = lookup(
    obj([("mm", v(1)), ("cm", v(10)), ("m", v(1000)), ("in", v(25.4))]),
    units,
  )
  if truthy(
      fallback(v(!same(v(type_name(units)), v("string"))), () => {
        v(!same(v(type_name(factor)), v("number")))
      }),
    ) {
    invoke(reject.val, [v("Explicit units required: mm, cm, m, or in")])
    |> ignore
  }
  if truthy(
      fallback(v(!same(v(type_name(name)), v("string"))), () => {
        v(
          !truthy(
            call(
              make(global_value("RegExp"), [
                v("^[a-zA-Z0-9][a-zA-Z0-9._-]{0,79}$"),
                v(""),
              ]),
              "test",
              [name],
            ),
          ),
        )
      }),
    ) {
    invoke(reject.val, [v("Use a short alphanumeric mesh name")]) |> ignore
  }
  if truthy(
      call(sequence([v("ply"), v("stl"), v("glb")]), "includes", [input_format]),
    ) {
    let label : V = call(input_format, "toUpperCase", [])
    let mut bytes : V = undef()
    if truthy(v(!same(data_base64, undef()))) {
      if truthy(
          fallback(
            fallback(
              fallback(v(!same(text, undef())), () => {
                v(!same(v(type_name(data_base64)), v("string")))
              }),
              () => v(scalar(data_base64, "length") > 533336.0),
            ),
            () => {
              v(
                !truthy(
                  call(
                    make(global_value("RegExp"), [
                      v(
                        "^(?:[A-Za-z0-9+/]{4})*(?:[A-Za-z0-9+/]{2}==|[A-Za-z0-9+/]{3}=)?$",
                      ),
                      v(""),
                    ]),
                    "test",
                    [data_base64],
                  ),
                ),
              )
            },
          ),
        ) {
        invoke(reject.val, [
          v(string(label) + " needs text or canonical base64 bytes, never both"),
        ])
        |> ignore
      }
      ({
        bytes = call(global_value("Buffer"), "from", [data_base64, v("base64")])
        bytes
      })
      |> ignore
      if truthy(v(!same(call(bytes, "toString", [v("base64")]), data_base64))) {
        invoke(reject.val, [
          v(string(label) + " data_base64 must be canonical base64"),
        ])
        |> ignore
      }
    } else {
      if truthy(v(!same(v(type_name(text)), v("string")))) {
        invoke(reject.val, [v(string(label) + " needs text or data_base64")])
        |> ignore
      }
      if truthy(
          v(
            number(call(global_value("Buffer"), "byteLength", [text])) >
            400000.0,
          ),
        ) {
        invoke(reject.val, [
          v(string(label) + " input must be at most 400000 bytes"),
        ])
        |> ignore
      }
      ({
        bytes = call(global_value("Buffer"), "from", [text, v("utf8")])
        bytes
      })
      |> ignore
    }
    if truthy(v(scalar(bytes, "length") > 400000.0)) {
      invoke(reject.val, [
        v(string(label) + " input must be at most 400000 bytes"),
      ])
      |> ignore
    }
    if truthy(
        then_value(v(same(input_format, v("glb"))), () => {
          v(same(data_base64, undef()))
        }),
      ) {
      invoke(reject.val, [
        v("GLB requires data_base64 to preserve original binary bytes"),
      ])
      |> ignore
    }
    let parsed : V = if truthy(v(same(input_format, v("glb")))) {
      invoke(prop(prop(api_bindings, "dependency_4"), "parseReferenceGlb"), [
        bytes, node_ids,
      ])
    } else if truthy(v(same(input_format, v("ply")))) {
      invoke(prop(prop(api_bindings, "dependency_3"), "parseReferencePly"), [
        bytes, factor,
      ])
    } else {
      invoke(prop(prop(api_bindings, "dependency_2"), "parseReferenceStl"), [
        bytes, factor,
      ])
    }
    if truthy(
        then_value(
          then_value(v(same(input_format, v("ply"))), () => {
            v(!same(prop(parsed, "encoding"), v("ascii")))
          }),
          () => v(same(data_base64, undef())),
        ),
      ) {
      invoke(reject.val, [
        v("Binary PLY requires data_base64 to preserve its exact bytes"),
      ])
      |> ignore
    }
    return describe_reference_mesh(
      prop(parsed, "vertices"),
      prop(parsed, "triangles"),
      merge([
        obj([
          ("contract_id", v("moonmold.reference-mesh.v1")),
          ("name", name),
          ("representation", v("reference-set")),
          ("source_format", input_format),
          ("source_encoding", prop(parsed, "encoding")),
          ("source_units", units),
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
          ("losses", prop(parsed, "losses")),
        ]),
        if truthy(v(same(input_format, v("glb")))) {
          obj([
            (
              "source",
              obj([
                ("input_format", input_format),
                ("units", units),
                ("name", name),
                ("data_base64", data_base64),
                ("node_ids", prop(parsed, "glb_node_ids")),
              ]),
            ),
            ("glb_nodes", prop(parsed, "glb_nodes")),
            ("glb_scene_index", prop(parsed, "glb_scene_index")),
            ("glb_node_ids", prop(parsed, "glb_node_ids")),
            ("coordinate_mapping", prop(parsed, "coordinate_mapping")),
          ])
        } else {
          obj([])
        },
        obj([]),
      ]),
    )
  }
  if truthy(
      fallback(
        fallback(v(!same(data_base64, undef())), () => {
          v(!same(v(type_name(text)), v("string")))
        }),
        () => {
          v(
            number(call(global_value("Buffer"), "byteLength", [text])) >
            400000.0,
          )
        },
      ),
    ) {
    invoke(reject.val, [v("OBJ text must be at most 400000 UTF-8 bytes")])
    |> ignore
  }
  if truthy(
      v(
        !same(
          call(
            call(global_value("Buffer"), "from", [text, v("utf8")]),
            "toString",
            [v("utf8")],
          ),
          text,
        ),
      ),
    ) {
    invoke(reject.val, [v("OBJ text must be valid UTF-8")]) |> ignore
  }
  let vertices : V = sequence([])
  let triangles : V = sequence([])
  let ignored : V = make(global_value("Set"), [])
  let parts : V = sequence([])
  let faces : V = sequence([])
  let triangle_faces : V = sequence([])
  let mut object_number : V = v(0)
  let mut group_number : V = v(0)
  let mut active_groups : V = sequence([])
  let mut face_memberships : V = v(0)
  let make_part : V = v(fn(
    kind : V,
    number_value : V,
    label : V,
    line : V,
  ) -> V {
    if truthy(v(scalar(parts, "length") >= 256.0)) {
      invoke(reject.val, [
        v("OBJ supports at most 256 object/group occurrences"),
      ])
      |> ignore
    }
    let part : V = obj([
      ("id", v(string(kind) + "-" + string(number_value))),
      ("kind", kind),
      ("name", label),
      ("source_line", line),
      ("source_face_indices", sequence([])),
    ])
    call(parts, "push", [part]) |> ignore
    return part
  })
  let mut active_object : V = invoke(make_part, [
    v("object"),
    v(0),
    absent,
    v(0),
  ])
  let mut normals : V = v(0)
  let mut textures : V = v(0)
  fn index(value : V, count : V, line : V) -> V {
    if truthy(
        v(
          !truthy(
            call(
              make(global_value("RegExp"), [v("^-?[1-9][0-9]*$"), v("")]),
              "test",
              [value],
            ),
          ),
        ),
      ) {
      invoke(reject.val, [v("Line " + string(line) + ": invalid OBJ index")])
      |> ignore
    }
    let n : V = invoke(global_value("Number"), [value])
    let i : V = if truthy(v(number(n) > 0.0)) {
      v(number(n) - 1.0)
    } else {
      combine(count, n)
    }
    if truthy(
        fallback(
          fallback(
            v(!truthy(call(global_value("Number"), "isSafeInteger", [n]))),
            () => v(number(i) < 0.0),
          ),
          () => v(number(i) >= number(count)),
        ),
      ) {
      invoke(reject.val, [
        v("Line " + string(line) + ": index outside currently declared data"),
      ])
      |> ignore
    }
    return i
  }
  for
    element_4794 in entries(
      call(
        call(text, "split", [
          make(global_value("RegExp"), [v("\\r?\\n"), v("")]),
        ]),
        "entries",
        [],
      ),
    ) {
    let group_4794 : V = element_4794
    let offset : V = opt(group_4794, "0")
    let raw_value : V = opt(group_4794, "1")
    let fields : V = call(
      call(lookup(call(raw_value, "split", [v("#"), v(1)]), v(0)), "trim", []),
      "split",
      [make(global_value("RegExp"), [v("\\s+"), v("")])],
    )
    let op : V = call(fields, "shift", [])
    let line : V = combine(offset, v(1))
    if truthy(v(!truthy(op))) {
      continue
    }
    if truthy(
        fallback(fallback(v(same(op, v("v"))), () => v(same(op, v("vn")))), () => {
          v(same(op, v("vt")))
        }),
      ) {
      let expected : V = if truthy(v(same(op, v("vt")))) {
        sequence([v(1), v(2), v(3)])
      } else {
        sequence([v(3)])
      }
      if truthy(
          fallback(
            v(!truthy(call(expected, "includes", [prop(fields, "length")]))),
            () => {
              call(fields, "some", [
                v(fn(v_value : V) -> V {
                  return fallback(
                    v(
                      !truthy(
                        call(
                          make(global_value("RegExp"), [
                            v(
                              "^[+-]?(?:\\d+\\.?\\d*|\\.\\d+)(?:[eE][+-]?\\d+)?$",
                            ),
                            v(""),
                          ]),
                          "test",
                          [v_value],
                        ),
                      ),
                    ),
                    () => {
                      v(
                        !truthy(
                          call(global_value("Number"), "isFinite", [
                            invoke(global_value("Number"), [v_value]),
                          ]),
                        ),
                      )
                    },
                  )
                }),
              ])
            },
          ),
        ) {
        invoke(reject.val, [
          v("Line " + string(line) + ": invalid " + string(op) + " coordinates"),
        ])
        |> ignore
      }
      if truthy(v(same(op, v("v")))) {
        let point : V = call(fields, "map", [
          v(fn(v_value : V) -> V {
            return v(
              number(invoke(global_value("Number"), [v_value])) * number(factor),
            )
          }),
        ])
        if truthy(
            call(point, "some", [
              v(fn(v_value : V) -> V {
                return fallback(
                  v(
                    !truthy(call(global_value("Number"), "isFinite", [v_value])),
                  ),
                  () => {
                    v(
                      number(call(global_value("Math"), "abs", [v_value])) >
                      1000000000.0,
                    )
                  },
                )
              }),
            ]),
          ) {
          invoke(reject.val, [
            v("Line " + string(line) + ": coordinate exceeds reference range"),
          ])
          |> ignore
        }
        call(vertices, "push", [point]) |> ignore
      } else if truthy(v(same(op, v("vn")))) {
        ({
          let prior = normals
          ({
            normals = combine(normals, v(1))
            normals
          })
          |> ignore
          prior
        })
        |> ignore
        call(ignored, "add", [v("vertex normals")]) |> ignore
      } else {
        ({
          let prior = textures
          ({
            textures = combine(textures, v(1))
            textures
          })
          |> ignore
          prior
        })
        |> ignore
        call(ignored, "add", [v("texture coordinates")]) |> ignore
      }
    } else if truthy(v(same(op, v("f")))) {
      if truthy(
          fallback(v(scalar(fields, "length") < 3.0), () => {
            v(scalar(fields, "length") > 64.0)
          }),
        ) {
        invoke(reject.val, [
          v("Line " + string(line) + ": face needs 3 through 64 vertices"),
        ])
        |> ignore
      }
      let face : V = call(fields, "map", [
        v(fn(field : V) -> V {
          let parts : V = call(field, "split", [v("/")])
          if truthy(
              fallback(
                fallback(v(scalar(parts, "length") > 3.0), () => {
                  then_value(v(same(prop(parts, "length"), v(2))), () => {
                    v(!truthy(lookup(parts, v(1))))
                  })
                }),
                () => {
                  then_value(v(same(prop(parts, "length"), v(3))), () => {
                    v(!truthy(lookup(parts, v(2))))
                  })
                },
              ),
            ) {
            invoke(reject.val, [
              v("Line " + string(line) + ": invalid face reference"),
            ])
            |> ignore
          }
          if truthy(lookup(parts, v(1))) {
            index(lookup(parts, v(1)), textures, line) |> ignore
          }
          if truthy(lookup(parts, v(2))) {
            index(lookup(parts, v(2)), normals, line) |> ignore
          }
          return index(lookup(parts, v(0)), prop(vertices, "length"), line)
        }),
      ])
      if truthy(
          v(
            !same(
              prop(make(global_value("Set"), [face]), "size"),
              prop(face, "length"),
            ),
          ),
        ) {
        invoke(reject.val, [
          v("Line " + string(line) + ": repeated face vertex"),
        ])
        |> ignore
      }
      let points : V = call(face, "map", [
        v(fn(i : V) -> V { return lookup(vertices, i) }),
      ])
      let normal : V = invoke(cross.val, [
        invoke(sub.val, [lookup(points, v(1)), lookup(points, v(0))]),
        invoke(sub.val, [lookup(points, v(2)), lookup(points, v(0))]),
      ])
      let magnitude : V = call(
        global_value("Math"),
        "hypot",
        spread([v(call(global_value("Array"), "from", [normal]))]).cast(),
      )
      if truthy(v(same(magnitude, v(0)))) {
        invoke(reject.val, [v("Line " + string(line) + ": degenerate face")])
        |> ignore
      }
      let unit : V = call(normal, "map", [
        v(fn(v_value : V) -> V { return v(number(v_value) / number(magnitude)) }),
      ])
      let size : V = call(
        global_value("Math"),
        "max",
        spread([
          v(
            call(global_value("Array"), "from", [
              call(points, "map", [
                v(fn(p : V) -> V {
                  return call(
                    global_value("Math"),
                    "hypot",
                    spread([
                      v(
                        call(global_value("Array"), "from", [
                          invoke(sub.val, [p, lookup(points, v(0))]),
                        ]),
                      ),
                    ]).cast(),
                  )
                }),
              ]),
            ]),
          ),
        ]).cast(),
      )
      if truthy(
          call(points, "some", [
            v(fn(p : V) -> V {
              return v(
                number(
                  call(global_value("Math"), "abs", [
                    invoke(dot.val, [
                      invoke(sub.val, [p, lookup(points, v(0))]),
                      unit,
                    ]),
                  ]),
                ) >
                number(size) * 1.0e-8,
              )
            }),
          ]),
        ) {
        invoke(reject.val, [
          v(
            "Line " +
            string(line) +
            ": triangulate non-planar faces before import",
          ),
        ])
        |> ignore
      }
      for i = v(0)
          truthy(v(number(i) < scalar(points, "length")))
          i = v(number(i) + 1.0) {
        let edge : V = invoke(sub.val, [
          lookup(
            points,
            v(number(combine(i, v(1))).mod(scalar(points, "length"))),
          ),
          lookup(points, i),
        ])
        for j = v(0)
            truthy(v(number(j) < scalar(points, "length")))
            j = v(number(j) + 1.0) {
          if truthy(
              fallback(v(same(j, i)), () => {
                v(
                  same(
                    j,
                    v(number(combine(i, v(1))).mod(scalar(points, "length"))),
                  ),
                )
              }),
            ) {
            continue
          }
          if truthy(
              v(
                number(
                  invoke(dot.val, [
                    invoke(cross.val, [
                      edge,
                      invoke(sub.val, [lookup(points, j), lookup(points, i)]),
                    ]),
                    unit,
                  ]),
                ) <=
                0.0,
              ),
            ) {
            invoke(reject.val, [
              v(
                "Line " +
                string(line) +
                ": triangulate concave or collinear polygons before import",
              ),
            ])
            |> ignore
          }
        }
      }
      let face_index : V = prop(faces, "length")
      let start : V = prop(triangles, "length")
      ({
        face_memberships = combine(
          face_memberships,
          combine(v(1), prop(active_groups, "length")),
        )
        face_memberships
      })
      |> ignore
      if truthy(v(number(face_memberships) > 100000.0)) {
        invoke(reject.val, [
          v("OBJ supports at most 100000 face-to-part memberships"),
        ])
        |> ignore
      }
      for i = v(1)
          truthy(v(number(combine(i, v(1))) < scalar(face, "length")))
          i = v(number(i) + 1.0) {
        call(triangles, "push", [
          sequence([
            lookup(face, v(0)),
            lookup(face, i),
            lookup(face, combine(i, v(1))),
          ]),
        ])
        |> ignore
        call(triangle_faces, "push", [face_index]) |> ignore
      }
      if truthy(v(scalar(triangles, "length") > 40000.0)) {
        invoke(reject.val, [v("OBJ supports at most 40000 triangles")])
        |> ignore
      }
      call(prop(active_object, "source_face_indices"), "push", [face_index])
      |> ignore
      for group_value in entries(active_groups) {
        call(prop(group_value, "source_face_indices"), "push", [face_index])
        |> ignore
      }
      call(faces, "push", [
        obj([
          ("source_face_index", face_index),
          ("source_line", line),
          ("source_vertex_indices", face),
          ("object_id", prop(active_object, "id")),
          (
            "group_ids",
            call(active_groups, "map", [
              v(fn(part : V) -> V { return prop(part, "id") }),
            ]),
          ),
          (
            "source_triangle_range",
            obj([
              ("start", start),
              ("count", v(scalar(triangles, "length") - number(start))),
            ]),
          ),
        ]),
      ])
      |> ignore
    } else if truthy(fallback(v(same(op, v("o"))), () => v(same(op, v("g"))))) {
      if truthy(
          fallback(
            call(fields, "some", [
              v(fn(value : V) -> V {
                return call(
                  make(global_value("RegExp"), [
                    v("[\\u0000-\\u001f\\u007f]"),
                    v("u"),
                  ]),
                  "test",
                  [value],
                )
              }),
            ]),
            () => v(scalar(call(fields, "join", [v(" ")]), "length") > 200.0),
          ),
        ) {
        invoke(reject.val, [
          v(
            "Line " +
            string(line) +
            ": part names must be at most 200 characters without control characters",
          ),
        ])
        |> ignore
      }
      if truthy(v(same(op, v("o")))) {
        ({
          active_object = invoke(make_part, [
            v("object"),
            {
              object_number = combine(object_number, v(1))
              object_number
            },
            fallback(call(fields, "join", [v(" ")]), () => absent),
            line,
          ])
          active_object
        })
        |> ignore
      } else {
        if truthy(
            fallback(v(scalar(fields, "length") > 32.0), () => {
              v(
                !same(
                  prop(make(global_value("Set"), [fields]), "size"),
                  prop(fields, "length"),
                ),
              )
            }),
          ) {
          invoke(reject.val, [
            v("Line " + string(line) + ": use at most 32 distinct group names"),
          ])
          |> ignore
        }
        ({
          active_groups = call(fields, "map", [
            v(fn(label : V) -> V {
              return invoke(make_part, [
                v("group"),
                {
                  group_number = combine(group_number, v(1))
                  group_number
                },
                label,
                line,
              ])
            }),
          ])
          active_groups
        })
        |> ignore
      }
    } else if truthy(
        call(sequence([v("s"), v("usemtl"), v("mtllib")]), "includes", [op]),
      ) {
      call(ignored, "add", [op]) |> ignore
    } else {
      invoke(reject.val, [
        v("Line " + string(line) + ": unsupported OBJ directive " + string(op)),
      ])
      |> ignore
    }
  }
  if truthy(
      fallback(v(!truthy(prop(vertices, "length"))), () => {
        v(!truthy(prop(triangles, "length")))
      }),
    ) {
    invoke(reject.val, [v("OBJ requires vertices and faces")]) |> ignore
  }
  let bounds_of : V = v(fn(points : V) -> V {
    let min : V = call(sequence([v(0), v(1), v(2)]), "map", [
      v(fn(axis : V) -> V {
        return call(
          global_value("Math"),
          "min",
          spread([
            v(
              call(global_value("Array"), "from", [
                call(points, "map", [
                  v(fn(point : V) -> V { return lookup(point, axis) }),
                ]),
              ]),
            ),
          ]).cast(),
        )
      }),
    ])
    let max : V = call(sequence([v(0), v(1), v(2)]), "map", [
      v(fn(axis : V) -> V {
        return call(
          global_value("Math"),
          "max",
          spread([
            v(
              call(global_value("Array"), "from", [
                call(points, "map", [
                  v(fn(point : V) -> V { return lookup(point, axis) }),
                ]),
              ]),
            ),
          ]).cast(),
        )
      }),
    ])
    return obj([
      ("min", min),
      ("max", max),
      (
        "size",
        call(max, "map", [
          v(fn(value : V, axis : V) -> V {
            return v(number(value) - number(lookup(min, axis)))
          }),
        ]),
      ),
    ])
  })
  let catalog : V = call(
    call(parts, "filter", [
      v(fn(part : V) -> V {
        return prop(prop(part, "source_face_indices"), "length")
      }),
    ]),
    "map",
    [
      v(fn(part : V) -> V {
        let indices : V = sequence(
          spread([
            v(
              call(global_value("Array"), "from", [
                make(global_value("Set"), [
                  call(prop(part, "source_face_indices"), "flatMap", [
                    v(fn(i : V) -> V {
                      return prop(lookup(faces, i), "source_vertex_indices")
                    }),
                  ]),
                ]),
              ]),
            ),
          ]).cast(),
        )
        return merge([
          obj([]),
          part,
          obj([
            ("vertex_count", prop(indices, "length")),
            (
              "triangle_count",
              call(prop(part, "source_face_indices"), "reduce", [
                v(fn(sum : V, i : V) -> V {
                  return combine(
                    sum,
                    prop(
                      prop(lookup(faces, i), "source_triangle_range"),
                      "count",
                    ),
                  )
                }),
                v(0),
              ]),
            ),
            (
              "bounds",
              invoke(bounds_of, [
                call(indices, "map", [
                  v(fn(i : V) -> V { return lookup(vertices, i) }),
                ]),
              ]),
            ),
          ]),
        ])
      }),
    ],
  )
  let mut selected_ids : V = undef()
  if truthy(v(!same(part_ids, undef()))) {
    if truthy(
        fallback(
          fallback(
            fallback(
              fallback(
                v(!truthy(call(global_value("Array"), "isArray", [part_ids]))),
                () => v(!truthy(prop(part_ids, "length"))),
              ),
              () => v(scalar(part_ids, "length") > 256.0),
            ),
            () => {
              call(part_ids, "some", [
                v(fn(id : V) -> V {
                  return v(!same(v(type_name(id)), v("string")))
                }),
              ])
            },
          ),
          () => {
            v(
              !same(
                prop(make(global_value("Set"), [part_ids]), "size"),
                prop(part_ids, "length"),
              ),
            )
          },
        ),
      ) {
      invoke(reject.val, [
        v("part_ids needs 1 through 256 unique object/group IDs"),
      ])
      |> ignore
    }
    if truthy(
        call(part_ids, "some", [
          v(fn(id : V) -> V {
            return v(
              !truthy(
                call(catalog, "some", [
                  v(fn(part : V) -> V { return v(same(prop(part, "id"), id)) }),
                ]),
              ),
            )
          }),
        ]),
      ) {
      invoke(reject.val, [
        v("Unknown or empty OBJ part ID; inspect the current source first"),
      ])
      |> ignore
    }
    ({
      selected_ids = call(
        call(catalog, "filter", [
          v(fn(part : V) -> V {
            return call(part_ids, "includes", [prop(part, "id")])
          }),
        ]),
        "map",
        [v(fn(part : V) -> V { return prop(part, "id") })],
      )
      selected_ids
    })
    |> ignore
  }
  let selected_faces : V = if truthy(selected_ids) {
    make(global_value("Set"), [
      call(
        call(catalog, "filter", [
          v(fn(part : V) -> V {
            return call(selected_ids, "includes", [prop(part, "id")])
          }),
        ]),
        "flatMap",
        [v(fn(part : V) -> V { return prop(part, "source_face_indices") })],
      ),
    ])
  } else {
    absent
  }
  let selected_triangles : V = call(triangles, "filter", [
    v(fn(__value : V, i : V) -> V {
      return fallback(v(!truthy(selected_faces)), () => {
        call(selected_faces, "has", [lookup(triangle_faces, i)])
      })
    }),
  ])
  let vertex_indices : V = if truthy(selected_faces) {
    call(
      sequence(
        spread([
          v(
            call(global_value("Array"), "from", [
              make(global_value("Set"), [call(selected_triangles, "flat", [])]),
            ]),
          ),
        ]).cast(),
      ),
      "sort",
      [v(fn(a : V, b : V) -> V { return v(number(a) - number(b)) })],
    )
  } else {
    call(vertices, "map", [v(fn(__value : V, i : V) -> V { return i })])
  }
  let remap : V = make(global_value("Map"), [
    call(vertex_indices, "map", [
      v(fn(index : V, position : V) -> V {
        return sequence([v(index), position])
      }),
    ]),
  ])
  return describe_reference_mesh(
    call(vertex_indices, "map", [
      v(fn(i : V) -> V { return lookup(vertices, i) }),
    ]),
    call(selected_triangles, "map", [
      v(fn(face : V) -> V {
        return call(face, "map", [
          v(fn(i : V) -> V { return call(remap, "get", [i]) }),
        ])
      }),
    ]),
    merge([
      obj([
        ("contract_id", v("moonmold.reference-mesh.v1")),
        ("name", name),
        ("representation", v("reference-set")),
        ("source_format", v("obj")),
        ("source_units", units),
        (
          "source_sha256",
          call(
            call(
              invoke(prop(prop(api_bindings, "dependency_0"), "createHash"), [
                v("sha256"),
              ]),
              "update",
              [text],
            ),
            "digest",
            [v("hex")],
          ),
        ),
        (
          "losses",
          call(
            sequence(
              spread([v(call(global_value("Array"), "from", [ignored]))]).cast(),
            ),
            "sort",
            [],
          ),
        ),
        (
          "source",
          merge([
            obj([
              ("input_format", input_format),
              ("units", units),
              ("name", name),
              ("text", text),
            ]),
            if truthy(selected_ids) {
              obj([("part_ids", selected_ids)])
            } else {
              obj([])
            },
            obj([]),
          ]),
        ),
        ("obj_parts", catalog),
        (
          "source_faces",
          call(faces, "filter", [
            v(fn(face : V) -> V {
              return fallback(v(!truthy(selected_faces)), () => {
                call(selected_faces, "has", [prop(face, "source_face_index")])
              })
            }),
          ]),
        ),
        ("source_vertex_indices", vertex_indices),
        (
          "triangle_source_faces",
          call(triangle_faces, "filter", [
            v(fn(index : V) -> V {
              return fallback(v(!truthy(selected_faces)), () => {
                call(selected_faces, "has", [v(index)])
              })
            }),
          ]),
        ),
      ]),
      if truthy(selected_ids) {
        obj([
          (
            "selection",
            obj([
              ("part_ids", selected_ids),
              ("source_face_count", prop(faces, "length")),
              ("selected_face_count", prop(selected_faces, "size")),
            ]),
          ),
        ])
      } else {
        obj([])
      },
      obj([]),
    ]),
  )
}

///|
fn describe_reference_mesh(vertices : V, triangles : V, metadata : V) -> V {
  let group_11862 : V = metadata
  let name : V = prop(group_11862, "name")
  let min : V = call(sequence([v(0), v(1), v(2)]), "map", [
    v(fn(axis : V) -> V {
      return call(
        global_value("Math"),
        "min",
        spread([
          v(
            call(global_value("Array"), "from", [
              call(vertices, "map", [
                v(fn(p : V) -> V { return lookup(p, axis) }),
              ]),
            ]),
          ),
        ]).cast(),
      )
    }),
  ])
  let max : V = call(sequence([v(0), v(1), v(2)]), "map", [
    v(fn(axis : V) -> V {
      return call(
        global_value("Math"),
        "max",
        spread([
          v(
            call(global_value("Array"), "from", [
              call(vertices, "map", [
                v(fn(p : V) -> V { return lookup(p, axis) }),
              ]),
            ]),
          ),
        ]).cast(),
      )
    }),
  ])
  let part_map : V = make(global_value("Map"), [
    call(coalesce(prop(metadata, "obj_parts"), () => sequence([])), "map", [
      v(fn(part : V) -> V { return sequence([prop(part, "id"), part]) }),
    ]),
  ])
  let face_map : V = make(global_value("Map"), [
    call(coalesce(prop(metadata, "source_faces"), () => sequence([])), "map", [
      v(fn(face : V) -> V {
        return sequence([prop(face, "source_face_index"), face])
      }),
    ]),
  ])
  let mut previous_object : V = undef()
  let mut previous_groups : V = undef()
  let obj_faces : V = call(triangles, "map", [
    v(fn(triangle : V, i : V) -> V {
      let face : V = call(face_map, "get", [
        optional_lookup(prop(metadata, "triangle_source_faces"), i),
      ])
      let mut labels : V = v("")
      if truthy(face) {
        if truthy(v(!same(prop(face, "object_id"), previous_object))) {
          ({
            labels = combine(
              labels,
              v(
                "o" +
                string(
                  if truthy(
                      opt(
                        call(part_map, "get", [prop(face, "object_id")]),
                        "name",
                      ),
                    ) {
                    combine(
                      v(" "),
                      prop(
                        call(part_map, "get", [prop(face, "object_id")]),
                        "name",
                      ),
                    )
                  } else {
                    v("")
                  },
                ) +
                "\n",
              ),
            )
            labels
          })
          |> ignore
          ({
            previous_object = prop(face, "object_id")
            previous_object
          })
          |> ignore
        }
        let groups : V = call(prop(face, "group_ids"), "join", [v(",")])
        if truthy(v(!same(groups, previous_groups))) {
          ({
            labels = combine(
              labels,
              v(
                "g" +
                string(
                  if truthy(prop(prop(face, "group_ids"), "length")) {
                    combine(
                      v(" "),
                      call(
                        call(prop(face, "group_ids"), "map", [
                          v(fn(id : V) -> V {
                            return prop(call(part_map, "get", [id]), "name")
                          }),
                        ]),
                        "join",
                        [v(" ")],
                      ),
                    )
                  } else {
                    v("")
                  },
                ) +
                "\n",
              ),
            )
            labels
          })
          |> ignore
          ({
            previous_groups = groups
            previous_groups
          })
          |> ignore
        }
      }
      return combine(
        labels,
        v(
          "f " +
          string(
            call(
              call(triangle, "map", [
                v(fn(index : V) -> V { return combine(index, v(1)) }),
              ]),
              "join",
              [v(" ")],
            ),
          ),
        ),
      )
    }),
  ])
  let obj_value : V = v(
    "# MoonMold reference mesh; units mm\n" +
    string(
      call(
        call(vertices, "map", [
          v(fn(p : V) -> V {
            return v("v " + string(call(p, "join", [v(" ")])))
          }),
        ]),
        "join",
        [v("\n")],
      ),
    ) +
    "\n" +
    string(call(obj_faces, "join", [v("\n")])) +
    "\n",
  )
  let facets : V = call(triangles, "map", [
    v(fn(t : V) -> V {
      let group_13092 : V = call(t, "map", [
        v(fn(i : V) -> V { return lookup(vertices, i) }),
      ])
      let a : V = opt(group_13092, "0")
      let b : V = opt(group_13092, "1")
      let c : V = opt(group_13092, "2")
      let n : V = invoke(cross.val, [
        invoke(sub.val, [b, a]),
        invoke(sub.val, [c, a]),
      ])
      let length : V = call(
        global_value("Math"),
        "hypot",
        spread([v(call(global_value("Array"), "from", [n]))]).cast(),
      )
      return v(
        "  facet normal " +
        string(
          call(
            call(n, "map", [
              v(fn(v_value : V) -> V {
                return v(number(v_value) / number(length))
              }),
            ]),
            "join",
            [v(" ")],
          ),
        ) +
        "\n    outer loop\n" +
        string(
          call(
            call(sequence([a, b, c]), "map", [
              v(fn(p : V) -> V {
                return v("      vertex " + string(call(p, "join", [v(" ")])))
              }),
            ]),
            "join",
            [v("\n")],
          ),
        ) +
        "\n    endloop\n  endfacet",
      )
    }),
  ])
  return merge([
    obj([]),
    metadata,
    obj([
      ("units", v("mm")),
      ("vertices", vertices),
      ("triangles", triangles),
      (
        "bounds",
        obj([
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
        ]),
      ),
      ("vertex_count", prop(vertices, "length")),
      ("triangle_count", prop(triangles, "length")),
      (
        "qualification",
        v(
          "Unqualified reference geometry; topology, watertightness and physical suitability are not assessed",
        ),
      ),
      ("physical_authority", v(false)),
      (
        "exports",
        obj([
          ("obj", obj_value),
          (
            "stl",
            v(
              "solid " +
              string(name) +
              "\n" +
              string(call(facets, "join", [v("\n")])) +
              "\nendsolid " +
              string(name) +
              "\n",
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
  @host.set_thrower(prop(bindings, "throwValue"))
  reject.val = v(fn(message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_1"), "AdapterRejection"), [
        v("invalid-reference-mesh"),
        message,
      ]),
    )
  })
  cross.val = v(fn(a : V, b : V) -> V {
    return sequence([
      v(
        number(lookup(a, v(1))) * number(lookup(b, v(2))) -
        number(lookup(a, v(2))) * number(lookup(b, v(1))),
      ),
      v(
        number(lookup(a, v(2))) * number(lookup(b, v(0))) -
        number(lookup(a, v(0))) * number(lookup(b, v(2))),
      ),
      v(
        number(lookup(a, v(0))) * number(lookup(b, v(1))) -
        number(lookup(a, v(1))) * number(lookup(b, v(0))),
      ),
    ])
  })
  sub.val = v(fn(a : V, b : V) -> V {
    return call(a, "map", [
      v(fn(v_value : V, i : V) -> V {
        return v(number(v_value) - number(lookup(b, i)))
      }),
    ])
  })
  dot.val = v(fn(a : V, b : V) -> V {
    return call(a, "reduce", [
      v(fn(s : V, v_value : V, i : V) -> V {
        return combine(s, v(number(v_value) * number(lookup(b, i))))
      }),
      v(0),
    ])
  })
  obj([
    ("importReferenceMesh", v(import_reference_mesh)),
    ("describeReferenceMesh", v(describe_reference_mesh)),
  ])
}
