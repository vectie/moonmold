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
  then_value,
  default_value,
  type_name,
  scalar,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let k_delivery_backend : Ref[V] = Ref(undef())

///|
fn reconstruct_model(operations : V, arg_1 : V) -> V {
  let group_476 : V = default_value(arg_1, () => obj([]))
  let allow_empty : V = default_value(prop(group_476, "allowEmpty"), () => {
    v(false)
  })
  let mut model : V = absent
  let objects : V = make(global_value("Map"), [])
  for operation in entries(operations) {
    let p : V = prop(operation, "params")
    if truthy(
        call(
          sequence([
            v("scene.create-model"),
            v("scene.create-box"),
            v("scene.create-cylinder"),
            v("scene.set-transform"),
            v("scene.assign-material"),
          ]),
          "includes",
          [prop(operation, "method")],
        ),
      ) {
      if truthy(
          fallback(
            fallback(v(!truthy(p)), () => v(!same(v(type_name(p)), v("object")))),
            () => call(global_value("Array"), "isArray", [p]),
          ),
        ) {
        return throw_value(
          make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
            v("invalid-parameters"),
            v("Semantic params must be an object"),
          ]),
        )
      }
      invoke(
        prop(prop(api_bindings, "dependency_0"), "validateMethodParameters"),
        [prop(operation, "method"), p],
      )
      |> ignore
      for element_1148 in entries(call(global_value("Object"), "entries", [p])) {
        let group_1148 : V = element_1148
        let key : V = opt(group_1148, "0")
        let value : V = opt(group_1148, "1")
        if truthy(
            then_value(call(key, "endsWith", [v("Mm")]), () => {
              fallback(
                fallback(
                  v(!truthy(call(global_value("Number"), "isInteger", [value]))),
                  () => v(number(value) < -2147483648.0),
                ),
                () => v(number(value) > 2147483647.0),
              )
            }),
          ) {
          return throw_value(
            make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
              v("invalid-geometry"),
              v(string(key) + " must be a signed 32-bit integer in mm"),
            ]),
          )
        }
      }
    }
    let variant_code = prop(operation, "method")
    if same(variant_code, v("scene.create-model")) {
      ({
        model = obj([
          ("name", prop(p, "name")),
          ("units", prop(p, "units")),
          ("coordinate_frame", prop(p, "coordinateFrame")),
        ])
        model
      })
      |> ignore
      call(objects, "clear", []) |> ignore
    } else if same(variant_code, v("scene.create-box")) {
      if truthy(v(!truthy(model))) {
        return throw_value(
          make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
            v("missing-editable-source"),
            v("Create a model before adding a box"),
          ]),
        )
      }
      call(objects, "set", [
        prop(p, "objectId"),
        obj([
          ("object_id", prop(p, "objectId")),
          ("kind", v("box")),
          (
            "dimensions_mm",
            obj([
              ("width", prop(p, "widthMm")),
              ("depth", prop(p, "depthMm")),
              ("height", prop(p, "heightMm")),
            ]),
          ),
          ("translation_mm", obj([("x", v(0)), ("y", v(0)), ("z", v(0))])),
          ("material_id", absent),
        ]),
      ])
      |> ignore
    } else if same(variant_code, v("scene.create-cylinder")) {
      if truthy(v(!truthy(model))) {
        return throw_value(
          make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
            v("missing-editable-source"),
            v("Create a model before adding a cylinder"),
          ]),
        )
      }
      call(objects, "set", [
        prop(p, "objectId"),
        obj([
          ("object_id", prop(p, "objectId")),
          ("kind", v("cylinder")),
          (
            "dimensions_mm",
            obj([
              ("radius", prop(p, "radiusMm")),
              ("height", prop(p, "heightMm")),
            ]),
          ),
          ("sides", prop(p, "sides")),
          ("translation_mm", obj([("x", v(0)), ("y", v(0)), ("z", v(0))])),
          ("material_id", absent),
        ]),
      ])
      |> ignore
    } else if same(variant_code, v("scene.set-transform")) {
      let object_value : V = call(objects, "get", [prop(p, "objectId")])
      if truthy(v(!truthy(object_value))) {
        return throw_value(
          make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
            v("unknown-delivery-object"),
            v("No primitive exists for " + string(prop(p, "objectId"))),
          ]),
        )
      }
      put(
        object_value,
        "translation_mm",
        obj([
          ("x", prop(p, "xMm")),
          ("y", prop(p, "yMm")),
          ("z", prop(p, "zMm")),
        ]),
      )
      |> ignore
    } else if same(variant_code, v("scene.assign-material")) {
      let object_value : V = call(objects, "get", [prop(p, "objectId")])
      if truthy(v(!truthy(object_value))) {
        return throw_value(
          make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
            v("unknown-delivery-object"),
            v("No primitive exists for " + string(prop(p, "objectId"))),
          ]),
        )
      }
      put(object_value, "material_id", prop(p, "materialId")) |> ignore
    } else if same(variant_code, v("representation.export")) ||
      same(variant_code, v("scene.validate")) {

    } else {
      return throw_value(
        make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
          v("unsupported-delivery-operation"),
          v(
            string(prop(operation, "method")) +
            " is retained in the adapter evidence but is not supported by the box/cylinder delivery renderer; no approximate geometry was produced",
          ),
        ]),
      )
    }
  }
  if truthy(
      fallback(v(!truthy(model)), () => {
        then_value(v(!truthy(allow_empty)), () => {
          v(same(prop(objects, "size"), v(0)))
        })
      }),
    ) {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
        v("missing-editable-source"),
        v("Delivery needs a created model with at least one box or cylinder"),
      ]),
    )
  }
  if truthy(v(!same(prop(model, "coordinate_frame"), v("z-up-right-handed")))) {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
        v("unsupported-delivery-frame"),
        v(
          "The delivery renderer supports z-up-right-handed only; the source frame was not converted",
        ),
      ]),
    )
  }
  return merge([
    obj([]),
    model,
    obj([
      (
        "objects",
        call(
          sequence(
            spread([
              v(
                call(global_value("Array"), "from", [
                  call(objects, "values", []),
                ]),
              ),
            ]).cast(),
          ),
          "sort",
          [
            v(fn(a : V, b : V) -> V {
              return call(prop(a, "object_id"), "localeCompare", [
                prop(b, "object_id"),
              ])
            }),
          ],
        ),
      ),
    ]),
  ])
}

///|
let reconstruct_boxes : Ref[V] = Ref(undef())

///|
fn primary_dimensions(object_value : V) -> V {
  return if truthy(v(same(prop(object_value, "kind"), v("cylinder")))) {
    obj([
      ("width", v(2.0 * scalar(prop(object_value, "dimensions_mm"), "radius"))),
      ("depth", v(2.0 * scalar(prop(object_value, "dimensions_mm"), "radius"))),
      ("height", prop(prop(object_value, "dimensions_mm"), "height")),
    ])
  } else {
    prop(object_value, "dimensions_mm")
  }
}

///|
fn cylinder_vertices(object_value : V) -> V {
  let group_4504 : V = prop(object_value, "dimensions_mm")
  let radius : V = prop(group_4504, "radius")
  let height : V = prop(group_4504, "height")
  let group_4555 : V = prop(object_value, "translation_mm")
  let x : V = prop(group_4555, "x")
  let y : V = prop(group_4555, "y")
  let z : V = prop(group_4555, "z")
  let ring : V = call(global_value("Array"), "from", [
    obj([("length", prop(object_value, "sides"))]),
    v(fn(__value : V, i : V) -> V {
      let quarter : V = v(4.0 * number(i) / number(prop(object_value, "sides")))
      let group_4708 : V = if truthy(
          call(global_value("Number"), "isInteger", [quarter]),
        ) {
        lookup(
          sequence([
            sequence([v(1), v(0)]),
            sequence([v(0), v(1)]),
            sequence([v(-1.0), v(0)]),
            sequence([v(0), v(-1.0)]),
          ]),
          quarter,
        )
      } else {
        sequence([
          call(global_value("Math"), "cos", [
            v(
              2.0 *
              number(prop(global_value("Math"), "PI")) *
              number(i) /
              number(prop(object_value, "sides")),
            ),
          ]),
          call(global_value("Math"), "sin", [
            v(
              2.0 *
              number(prop(global_value("Math"), "PI")) *
              number(i) /
              number(prop(object_value, "sides")),
            ),
          ]),
        ])
      }
      let cos : V = opt(group_4708, "0")
      let sin : V = opt(group_4708, "1")
      return sequence([
        combine(x, v(number(radius) * number(cos))),
        combine(y, v(number(radius) * number(sin))),
      ])
    }),
  ])
  return call(
    sequence([v(-number(height) / 2.0), v(number(height) / 2.0)]),
    "flatMap",
    [
      v(fn(dz : V) -> V {
        return call(ring, "map", [
          v(fn(arg_0 : V) -> V {
            let group_5009 : V = arg_0
            let vx : V = opt(group_5009, "0")
            let vy : V = opt(group_5009, "1")
            return sequence([vx, vy, combine(z, dz)])
          }),
        ])
      }),
    ],
  )
}

///|
fn object_mesh(object_value : V) -> V {
  if truthy(v(same(prop(object_value, "kind"), v("box")))) {
    return obj([
      ("vertices", box_vertices(object_value)),
      (
        "faces",
        sequence([
          sequence([v(1), v(4), v(3), v(2)]),
          sequence([v(5), v(6), v(7), v(8)]),
          sequence([v(1), v(2), v(6), v(5)]),
          sequence([v(2), v(3), v(7), v(6)]),
          sequence([v(3), v(4), v(8), v(7)]),
          sequence([v(4), v(1), v(5), v(8)]),
        ]),
      ),
    ])
  }
  if truthy(v(!same(prop(object_value, "kind"), v("cylinder")))) {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
        v("unsupported-delivery-object"),
        v("Only boxes and cylinders have a delivery mesh"),
      ]),
    )
  }
  let n : V = prop(object_value, "sides")
  return obj([
    ("vertices", cylinder_vertices(object_value)),
    (
      "faces",
      sequence(
        spread([
          sequence([
            call(global_value("Array"), "from", [
              obj([("length", n)]),
              v(fn(__value : V, i : V) -> V { return v(number(n) - number(i)) }),
            ]),
          ]),
          sequence([
            call(global_value("Array"), "from", [
              obj([("length", n)]),
              v(fn(__value : V, i : V) -> V {
                return combine(combine(n, i), v(1))
              }),
            ]),
          ]),
          v(
            call(global_value("Array"), "from", [
              call(global_value("Array"), "from", [
                obj([("length", n)]),
                v(fn(__value : V, i : V) -> V {
                  return sequence([
                    combine(i, v(1)),
                    combine(v(number(combine(i, v(1))).mod(number(n))), v(1)),
                    combine(
                      combine(v(number(combine(i, v(1))).mod(number(n))), n),
                      v(1),
                    ),
                    combine(combine(i, n), v(1)),
                  ])
                }),
              ]),
            ]),
          ),
        ]).cast(),
      ),
    ),
  ])
}

///|
fn box_vertices(object_value : V) -> V {
  let group_5758 : V = prop(object_value, "dimensions_mm")
  let w : V = prop(group_5758, "width")
  let d : V = prop(group_5758, "depth")
  let h : V = prop(group_5758, "height")
  let group_5824 : V = prop(object_value, "translation_mm")
  let x : V = prop(group_5824, "x")
  let y : V = prop(group_5824, "y")
  let z : V = prop(group_5824, "z")
  return call(
    sequence([
      sequence([v(-number(w) / 2.0), v(-number(d) / 2.0), v(-number(h) / 2.0)]),
      sequence([v(number(w) / 2.0), v(-number(d) / 2.0), v(-number(h) / 2.0)]),
      sequence([v(number(w) / 2.0), v(number(d) / 2.0), v(-number(h) / 2.0)]),
      sequence([v(-number(w) / 2.0), v(number(d) / 2.0), v(-number(h) / 2.0)]),
      sequence([v(-number(w) / 2.0), v(-number(d) / 2.0), v(number(h) / 2.0)]),
      sequence([v(number(w) / 2.0), v(-number(d) / 2.0), v(number(h) / 2.0)]),
      sequence([v(number(w) / 2.0), v(number(d) / 2.0), v(number(h) / 2.0)]),
      sequence([v(-number(w) / 2.0), v(number(d) / 2.0), v(number(h) / 2.0)]),
    ]),
    "map",
    [
      v(fn(arg_0 : V) -> V {
        let group_6093 : V = arg_0
        let vx : V = opt(group_6093, "0")
        let vy : V = opt(group_6093, "1")
        let vz : V = opt(group_6093, "2")
        return sequence([combine(vx, x), combine(vy, y), combine(vz, z)])
      }),
    ],
  )
}

///|
fn model_bounds(model : V) -> V {
  let vertices : V = call(prop(model, "objects"), "flatMap", [
    v(fn(object_value : V) -> V {
      return prop(object_mesh(object_value), "vertices")
    }),
  ])
  return obj([
    (
      "min",
      call(sequence([v(0), v(1), v(2)]), "map", [
        v(fn(i : V) -> V {
          return call(
            global_value("Math"),
            "min",
            spread([
              v(
                call(global_value("Array"), "from", [
                  call(vertices, "map", [
                    v(fn(v_value : V) -> V { return lookup(v_value, i) }),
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
      call(sequence([v(0), v(1), v(2)]), "map", [
        v(fn(i : V) -> V {
          return call(
            global_value("Math"),
            "max",
            spread([
              v(
                call(global_value("Array"), "from", [
                  call(vertices, "map", [
                    v(fn(v_value : V) -> V { return lookup(v_value, i) }),
                  ]),
                ]),
              ),
            ]).cast(),
          )
        }),
      ]),
    ),
    ("units", v("mm")),
    ("coordinate_frame", prop(model, "coordinate_frame")),
  ])
}

///|
fn render_obj(model : V, source_digest : V) -> V {
  let divisor : V = lookup(
    obj([("mm", v(1)), ("cm", v(10)), ("m", v(1000))]),
    prop(model, "units"),
  )
  if truthy(v(!truthy(divisor))) {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
        v("unsupported-delivery-units"),
        v("Missing declared scene units"),
      ]),
    )
  }
  let lines : V = sequence([
    v("# MoonMold deterministic-mock-reference / fixture-reference-only"),
    if truthy(
        call(prop(model, "objects"), "some", [
          v(fn(object_value : V) -> V {
            return v(same(prop(object_value, "kind"), v("cylinder")))
          }),
        ]),
      ) {
      v(
        "# Digital box/cylinder geometry only. Not Blender evidence. No physical authority.",
      )
    } else {
      v(
        "# Digital box geometry only. Not Blender evidence. No physical authority.",
      )
    },
    v("# source_sha256 " + string(source_digest)),
    v(
      "# units " +
      string(prop(model, "units")) +
      "; coordinate_frame " +
      string(prop(model, "coordinate_frame")),
    ),
    v("# OBJ is unitless: configure your importer to the units above."),
  ])
  let mut offset : V = v(0)
  for object_value in entries(prop(model, "objects")) {
    let mesh : V = object_mesh(object_value)
    call(lines, "push", [v("o " + string(prop(object_value, "object_id")))])
    |> ignore
    if truthy(v(same(prop(object_value, "kind"), v("cylinder")))) {
      call(lines, "push", [
        v(
          "# cylinder radius_mm " +
          string(prop(prop(object_value, "dimensions_mm"), "radius")) +
          "; height_mm " +
          string(prop(prop(object_value, "dimensions_mm"), "height")) +
          "; sides " +
          string(prop(object_value, "sides")) +
          "; axis +Z; inscribed regular polygon; flat faces; no smooth normals",
        ),
      ])
      |> ignore
    }
    for vertex in entries(prop(mesh, "vertices")) {
      call(lines, "push", [
        v(
          "v " +
          string(
            call(
              call(vertex, "map", [
                v(fn(n : V) -> V { return v(number(n) / number(divisor)) }),
              ]),
              "join",
              [v(" ")],
            ),
          ),
        ),
      ])
      |> ignore
    }
    for face in entries(prop(mesh, "faces")) {
      call(lines, "push", [
        v(
          "f " +
          string(
            call(
              call(face, "map", [
                v(fn(index : V) -> V { return combine(index, offset) }),
              ]),
              "join",
              [v(" ")],
            ),
          ),
        ),
      ])
      |> ignore
    }
    ({
      offset = combine(offset, prop(prop(mesh, "vertices"), "length"))
      offset
    })
    |> ignore
  }
  return v(string(call(lines, "join", [v("\n")])) + "\n")
}

///|
fn xml(text : V) -> V {
  return call(
    call(
      call(
        call(invoke(global_value("String"), [text]), "replaceAll", [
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
  )
}

///|
fn render_svg(model : V, source_digest : V) -> V {
  let project : V = v(fn(arg_0 : V) -> V {
    let group_8096 : V = arg_0
    let x : V = opt(group_8096, "0")
    let y : V = opt(group_8096, "1")
    let z : V = opt(group_8096, "2")
    return sequence([
      v(number(x) - number(y)),
      v(number(combine(x, y)) / 2.0 - number(z)),
    ])
  })
  let has_cylinders : V = call(prop(model, "objects"), "some", [
    v(fn(object_value : V) -> V {
      return v(same(prop(object_value, "kind"), v("cylinder")))
    }),
  ])
  let all : V = call(
    call(prop(model, "objects"), "flatMap", [
      v(fn(object_value : V) -> V {
        return prop(object_mesh(object_value), "vertices")
      }),
    ]),
    "map",
    [project],
  )
  let min_x : V = call(
    global_value("Math"),
    "min",
    spread([
      v(
        call(global_value("Array"), "from", [
          call(all, "map", [
            v(fn(v_value : V) -> V { return lookup(v_value, v(0)) }),
          ]),
        ]),
      ),
    ]).cast(),
  )
  let max_x : V = call(
    global_value("Math"),
    "max",
    spread([
      v(
        call(global_value("Array"), "from", [
          call(all, "map", [
            v(fn(v_value : V) -> V { return lookup(v_value, v(0)) }),
          ]),
        ]),
      ),
    ]).cast(),
  )
  let min_y : V = call(
    global_value("Math"),
    "min",
    spread([
      v(
        call(global_value("Array"), "from", [
          call(all, "map", [
            v(fn(v_value : V) -> V { return lookup(v_value, v(1)) }),
          ]),
        ]),
      ),
    ]).cast(),
  )
  let max_y : V = call(
    global_value("Math"),
    "max",
    spread([
      v(
        call(global_value("Array"), "from", [
          call(all, "map", [
            v(fn(v_value : V) -> V { return lookup(v_value, v(1)) }),
          ]),
        ]),
      ),
    ]).cast(),
  )
  let scale : V = call(global_value("Math"), "min", [
    v(
      700.0 /
      number(
        call(global_value("Math"), "max", [
          v(1),
          v(number(max_x) - number(min_x)),
        ]),
      ),
    ),
    v(
      360.0 /
      number(
        call(global_value("Math"), "max", [
          v(1),
          v(number(max_y) - number(min_y)),
        ]),
      ),
    ),
  ])
  let screen : V = v(fn(point : V) -> V {
    let group_8640 : V = invoke(project, [point])
    let x : V = opt(group_8640, "0")
    let y : V = opt(group_8640, "1")
    return v(
      string(
        call(
          combine(
            v(400),
            v((number(x) - number(combine(min_x, max_x)) / 2.0) * number(scale)),
          ),
          "toFixed",
          [v(3)],
        ),
      ) +
      "," +
      string(
        call(
          combine(
            v(265),
            v((number(y) - number(combine(min_y, max_y)) / 2.0) * number(scale)),
          ),
          "toFixed",
          [v(3)],
        ),
      ),
    )
  })
  let shapes : V = call(
    call(prop(model, "objects"), "map", [
      v(fn(object_value : V) -> V {
        if truthy(v(same(prop(object_value, "kind"), v("cylinder")))) {
          let group_8891 : V = object_mesh(object_value)
          let vertices : V = prop(group_8891, "vertices")
          let faces : V = prop(group_8891, "faces")
          let visible : V = call(call(faces, "slice", [v(2)]), "filter", [
            v(fn(face : V) -> V {
              let a : V = lookup(vertices, v(number(lookup(face, v(0))) - 1.0))
              let b : V = lookup(vertices, v(number(lookup(face, v(1))) - 1.0))
              return v(
                number(lookup(b, v(1))) -
                number(lookup(a, v(1))) -
                (number(lookup(b, v(0))) - number(lookup(a, v(0)))) >
                0.0,
              )
            }),
          ])
          return v(
            "<g><title>" +
            string(xml(prop(object_value, "object_id"))) +
            " · cylinder · " +
            string(prop(object_value, "sides")) +
            " sides</title>" +
            string(
              call(
                call(
                  sequence(
                    spread([
                      v(call(global_value("Array"), "from", [visible])),
                      sequence([lookup(faces, v(1))]),
                    ]).cast(),
                  ),
                  "map",
                  [
                    v(fn(face : V, i : V) -> V {
                      return v(
                        "<polygon points=\"" +
                        string(
                          call(
                            call(face, "map", [
                              v(fn(index : V) -> V {
                                return invoke(screen, [
                                  lookup(vertices, v(number(index) - 1.0)),
                                ])
                              }),
                            ]),
                            "join",
                            [v(" ")],
                          ),
                        ) +
                        "\" fill=\"" +
                        string(
                          if truthy(v(same(i, prop(visible, "length")))) {
                            v("#a5b9ce")
                          } else {
                            v("#4b6584")
                          },
                        ) +
                        "\" stroke=\"#24364b\" stroke-width=\"1.5\"/>",
                      )
                    }),
                  ],
                ),
                "join",
                [v("")],
              ),
            ) +
            "</g>",
          )
        }
        let vertices : V = box_vertices(object_value)
        return v(
          "<g><title>" +
          string(xml(prop(object_value, "object_id"))) +
          "</title>" +
          string(
            call(
              call(
                sequence([
                  sequence([sequence([v(2), v(3), v(7), v(6)]), v("#778ca5")]),
                  sequence([sequence([v(1), v(2), v(6), v(5)]), v("#4b6584")]),
                  sequence([sequence([v(4), v(5), v(6), v(7)]), v("#a5b9ce")]),
                ]),
                "map",
                [
                  v(fn(arg_0 : V) -> V {
                    let group_9725 : V = arg_0
                    let face : V = opt(group_9725, "0")
                    let fill : V = opt(group_9725, "1")
                    return v(
                      "<polygon points=\"" +
                      string(
                        call(
                          call(face, "map", [
                            v(fn(i : V) -> V {
                              return invoke(screen, [lookup(vertices, i)])
                            }),
                          ]),
                          "join",
                          [v(" ")],
                        ),
                      ) +
                      "\" fill=\"" +
                      string(fill) +
                      "\" stroke=\"#24364b\" stroke-width=\"1.5\"/>",
                    )
                  }),
                ],
              ),
              "join",
              [v("")],
            ),
          ) +
          "</g>",
        )
      }),
    ]),
    "join",
    [v("\n")],
  )
  let label : V = if truthy(has_cylinders) {
    v("box/cylinder")
  } else {
    v("box")
  }
  return v(
    "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"800\" height=\"560\" viewBox=\"0 0 800 560\" role=\"img\" aria-label=\"Fixture-only digital " +
    string(label) +
    " preview\">\n<rect width=\"800\" height=\"560\" fill=\"#f5f7fa\"/>\n<text x=\"30\" y=\"35\" font-family=\"sans-serif\" font-size=\"20\" fill=\"#24364b\">" +
    string(xml(prop(model, "name"))) +
    " · digital " +
    string(label) +
    " preview</text>\n<text x=\"30\" y=\"60\" font-family=\"sans-serif\" font-size=\"13\" fill=\"#7b341e\">DETERMINISTIC MOCK · FIXTURE ONLY · NOT BLENDER · NO PHYSICAL AUTHORITY</text>\n" +
    string(shapes) +
    "\n<text x=\"30\" y=\"500\" font-family=\"sans-serif\" font-size=\"13\" fill=\"#24364b\">" +
    string(xml(prop(model, "units"))) +
    " · " +
    string(xml(prop(model, "coordinate_frame"))) +
    " · illustration, not a dimensioned engineering drawing</text>\n<text x=\"30\" y=\"526\" font-family=\"monospace\" font-size=\"10\" fill=\"#526477\">Editable source " +
    string(xml(source_digest)) +
    "</text>\n</svg>\n",
  )
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  k_delivery_backend.val = call(global_value("Object"), "freeze", [
    obj([
      ("mode", v("deterministic-mock-reference")),
      ("evidence_class", v("fixture-reference-only")),
      ("blender_evidence", v(false)),
      ("production_qualified", v(false)),
    ]),
  ])
  reconstruct_boxes.val = v(reconstruct_model)
  obj([
    ("DELIVERY_BACKEND", k_delivery_backend.val),
    ("reconstructModel", v(reconstruct_model)),
    ("reconstructBoxes", reconstruct_boxes.val),
    ("primaryDimensions", v(primary_dimensions)),
    ("cylinderVertices", v(cylinder_vertices)),
    ("objectMesh", v(object_mesh)),
    ("boxVertices", v(box_vertices)),
    ("modelBounds", v(model_bounds)),
    ("renderObj", v(render_obj)),
    ("renderSvg", v(render_svg)),
  ])
}
