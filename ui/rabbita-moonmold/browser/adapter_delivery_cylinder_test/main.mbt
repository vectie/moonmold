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
  scalar,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let op : Ref[V] = Ref(undef())

///|
let create : Ref[V] = Ref(undef())

///|
let cylinder : Ref[V] = Ref(undef())

///|
let translate : Ref[V] = Ref(undef())

///|
fn parse_obj(text : V) -> V {
  let vertices : V = sequence([])
  let faces : V = sequence([])
  let objects : V = sequence([])
  for line in entries(call(text, "split", [v("\n")])) {
    let group_785 : V = call(line, "split", [v(" ")])
    let kind : V = opt(group_785, "0")
    let values : V = call(group_785, "slice", [v(1)])
    if truthy(v(same(kind, v("v")))) {
      call(vertices, "push", [call(values, "map", [global_value("Number")])])
      |> ignore
    }
    if truthy(v(same(kind, v("f")))) {
      call(faces, "push", [call(values, "map", [global_value("Number")])])
      |> ignore
    }
    if truthy(v(same(kind, v("o")))) {
      call(objects, "push", [
        obj([
          ("name", lookup(values, v(0))),
          ("vertexStart", prop(vertices, "length")),
          ("faceStart", prop(faces, "length")),
        ]),
      ])
      |> ignore
    }
  }
  for v_value in entries(vertices) {
    call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
      then_value(v(same(prop(v_value, "length"), v(3))), () => {
        call(v_value, "every", [prop(global_value("Number"), "isFinite")])
      }),
    ])
    |> ignore
  }
  for f in entries(faces) {
    call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
      then_value(v(scalar(f, "length") >= 3.0), () => {
        call(f, "every", [
          v(fn(i : V) -> V {
            return then_value(
              then_value(call(global_value("Number"), "isSafeInteger", [i]), () => {
                v(number(i) >= 1.0)
              }),
              () => v(number(i) <= scalar(vertices, "length")),
            )
          }),
        ])
      }),
    ])
    |> ignore
  }
  return obj([("vertices", vertices), ("faces", faces), ("objects", objects)])
}

///|
fn near(actual : V, expected : V, arg_2 : V) -> V {
  let scale : V = default_value(arg_2, () => v(1))
  call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
    v(
      number(
        call(global_value("Math"), "abs", [v(number(actual) - number(expected))]),
      ) <=
      1.0e-10 * number(scale),
    ),
    v(string(actual) + " != " + string(expected)),
  ])
  |> ignore
  undef()
}

///|
fn outward_closed(arg_0 : V, center : V) -> V {
  let group_1457 : V = arg_0
  let vertices : V = prop(group_1457, "vertices")
  let faces : V = prop(group_1457, "faces")
  let edges : V = make(global_value("Map"), [])
  for face in entries(faces) {
    let group_1555 : V = call(face, "map", [
      v(fn(i : V) -> V { return lookup(vertices, v(number(i) - 1.0)) }),
    ])
    let a : V = opt(group_1555, "0")
    let b : V = opt(group_1555, "1")
    let c : V = opt(group_1555, "2")
    let u : V = call(b, "map", [
      v(fn(x : V, i : V) -> V { return v(number(x) - number(lookup(a, i))) }),
    ])
    let v_value : V = call(c, "map", [
      v(fn(x : V, i : V) -> V { return v(number(x) - number(lookup(a, i))) }),
    ])
    let normal : V = sequence([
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
    ])
    call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
      v(
        number(
          call(normal, "reduce", [
            v(fn(sum : V, n : V, i : V) -> V {
              return combine(
                sum,
                v(
                  number(n) * (number(lookup(a, i)) - number(lookup(center, i))),
                ),
              )
            }),
            v(0),
          ]),
        ) >
        0.0,
      ),
      v("face winding must point outward"),
    ])
    |> ignore
    for i = v(0)
        truthy(v(number(i) < scalar(face, "length")))
        i = v(number(i) + 1.0) {
      let a : V = lookup(face, i)
      let b : V = lookup(
        face,
        v(number(combine(i, v(1))).mod(scalar(face, "length"))),
      )
      let key : V = call(
        sequence([
          call(global_value("Math"), "min", [a, b]),
          call(global_value("Math"), "max", [a, b]),
        ]),
        "join",
        [v(":")],
      )
      let directions : V = coalesce(call(edges, "get", [key]), () => {
        sequence([])
      })
      call(directions, "push", [
        if truthy(v(number(a) < number(b))) {
          v(1)
        } else {
          v(-1.0)
        },
      ])
      |> ignore
      call(edges, "set", [key, directions]) |> ignore
    }
  }
  for directions in entries(call(edges, "values", [])) {
    call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
      call(directions, "toSorted", []),
      sequence([v(-1.0), v(1)]),
    ])
    |> ignore
  }
  call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
    combine(
      v(scalar(vertices, "length") - number(prop(edges, "size"))),
      prop(faces, "length"),
    ),
    v(2),
  ])
  |> ignore
  undef()
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  op.val = v(fn(method_value : V, params : V) -> V {
    return obj([("method", method_value), ("params", params)])
  })
  create.val = v(fn(arg_0 : V) -> V {
    let units : V = default_value(arg_0, () => v("mm"))
    return invoke(op.val, [
      v("scene.create-model"),
      obj([
        ("name", v("cylinder-fixture")),
        ("units", units),
        ("coordinateFrame", v("z-up-right-handed")),
      ]),
    ])
  })
  cylinder.val = v(fn(arg_0 : V, arg_1 : V) -> V {
    let sides : V = default_value(arg_0, () => v(32))
    let more : V = default_value(arg_1, () => obj([]))
    return invoke(op.val, [
      v("scene.create-cylinder"),
      merge([
        obj([
          ("objectId", v("primary-mass")),
          ("radiusMm", v(300)),
          ("heightMm", v(700)),
          ("sides", sides),
        ]),
        more,
        obj([]),
      ]),
    ])
  })
  translate.val = invoke(op.val, [
    v("scene.set-transform"),
    obj([
      ("objectId", v("primary-mass")),
      ("xMm", v(100)),
      ("yMm", v(-200.0)),
      ("zMm", v(350)),
    ]),
  ])
  for sides in entries(sequence([v(8), v(9), v(31), v(32), v(255), v(256)])) {
    invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
      v(
        string(sides) +
        "-sided cylinder has parsed radius, height, outward faces and closed directed edges",
      ),
      v(fn() -> V {
        let model : V = invoke(
          prop(prop(api_bindings, "dependency_2"), "reconstructModel"),
          [
            sequence([
              invoke(create.val, []),
              invoke(cylinder.val, [sides]),
              translate.val,
            ]),
          ],
        )
        let obj_value : V = invoke(
          prop(prop(api_bindings, "dependency_2"), "renderObj"),
          [model, v("sha256:fixture")],
        )
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          invoke(prop(prop(api_bindings, "dependency_2"), "renderObj"), [
            model,
            v("sha256:fixture"),
          ]),
          obj_value,
        ])
        |> ignore
        let parsed : V = parse_obj(obj_value)
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(prop(parsed, "vertices"), "length"),
          v(2.0 * number(sides)),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(prop(parsed, "faces"), "length"),
          combine(sides, v(2)),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(lookup(prop(parsed, "faces"), v(0)), "length"),
          sides,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(lookup(prop(parsed, "faces"), v(1)), "length"),
          sides,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
          call(call(prop(parsed, "faces"), "slice", [v(2)]), "every", [
            v(fn(face : V) -> V { return v(same(prop(face, "length"), v(4))) }),
          ]),
        ])
        |> ignore
        for element_3007 in entries(prop(parsed, "vertices")) {
          let group_3007 : V = element_3007
          let x : V = opt(group_3007, "0")
          let y : V = opt(group_3007, "1")
          let z : V = opt(group_3007, "2")
          near(
            call(global_value("Math"), "hypot", [
              v(number(x) - 100.0),
              combine(y, v(200)),
            ]),
            v(300),
            undef(),
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            fallback(v(same(z, v(0))), () => v(same(z, v(700)))),
          ])
          |> ignore
        }
        outward_closed(parsed, sequence([v(100), v(-200.0), v(350)])) |> ignore
        let bounds : V = invoke(
          prop(prop(api_bindings, "dependency_2"), "modelBounds"),
          [model],
        )
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          prop(bounds, "min"),
          call(sequence([v(0), v(1), v(2)]), "map", [
            v(fn(i : V) -> V {
              return call(
                global_value("Math"),
                "min",
                spread([
                  v(
                    call(global_value("Array"), "from", [
                      call(prop(parsed, "vertices"), "map", [
                        v(fn(v_value : V) -> V { return lookup(v_value, i) }),
                      ]),
                    ]),
                  ),
                ]).cast(),
              )
            }),
          ]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          prop(bounds, "max"),
          call(sequence([v(0), v(1), v(2)]), "map", [
            v(fn(i : V) -> V {
              return call(
                global_value("Math"),
                "max",
                spread([
                  v(
                    call(global_value("Array"), "from", [
                      call(prop(parsed, "vertices"), "map", [
                        v(fn(v_value : V) -> V { return lookup(v_value, i) }),
                      ]),
                    ]),
                  ),
                ]).cast(),
              )
            }),
          ]),
        ])
        |> ignore
        if truthy(v(same(v(number(sides).mod(4.0)), v(0)))) {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              bounds,
              obj([
                ("min", sequence([v(-200.0), v(-500.0), v(0)])),
                ("max", sequence([v(400), v(100), v(700)])),
                ("units", v("mm")),
                ("coordinate_frame", v("z-up-right-handed")),
              ]),
            ],
          )
          |> ignore
        }
        if truthy(v(number(sides).mod(2.0))) {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            v(number(lookup(prop(bounds, "min"), v(0))) > -200.0),
            v("odd polygon bounds must not pretend to be nominal diameter"),
          ])
          |> ignore
        }
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          invoke(
            prop(prop(api_bindings, "dependency_2"), "primaryDimensions"),
            [lookup(prop(model, "objects"), v(0))],
          ),
          obj([("width", v(600)), ("depth", v(600)), ("height", v(700))]),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          invoke(prop(prop(api_bindings, "dependency_2"), "cylinderVertices"), [
            lookup(prop(model, "objects"), v(0)),
          ]),
          prop(parsed, "vertices"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
          obj_value,
          make(global_value("RegExp"), [
            v("inscribed regular polygon; flat faces; no smooth normals"),
            v(""),
          ]),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
  }
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v("mm/cm/m preserve both primitive geometry and translations"),
    v(fn() -> V {
      for
        element_4040 in entries(
          sequence([
            sequence([v("mm"), v(1)]),
            sequence([v("cm"), v(10)]),
            sequence([v("m"), v(1000)]),
          ]),
        ) {
        let group_4040 : V = element_4040
        let units : V = opt(group_4040, "0")
        let divisor : V = opt(group_4040, "1")
        let model : V = invoke(
          prop(prop(api_bindings, "dependency_2"), "reconstructModel"),
          [
            sequence([
              invoke(create.val, [units]),
              invoke(cylinder.val, [v(16)]),
              translate.val,
            ]),
          ],
        )
        let group_4188 : V = parse_obj(
          invoke(prop(prop(api_bindings, "dependency_2"), "renderObj"), [
            model,
            v("sha256:units"),
          ]),
        )
        let vertices : V = prop(group_4188, "vertices")
        let expected : V = invoke(
          prop(prop(api_bindings, "dependency_2"), "cylinderVertices"),
          [lookup(prop(model, "objects"), v(0))],
        )
        for i = v(0)
            truthy(v(number(i) < scalar(vertices, "length")))
            i = v(number(i) + 1.0) {
          for j = v(0); truthy(v(number(j) < 3.0)); j = v(number(j) + 1.0) {
            near(
              v(number(lookup(lookup(vertices, i), j)) * number(divisor)),
              lookup(lookup(expected, i), j),
              undef(),
            )
            |> ignore
          }
        }
      }
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "mixed scene face indices, bounds, editable reconstruction and SVG use actual primitives",
    ),
    v(fn() -> V {
      let operations : V = sequence([
        invoke(create.val, []),
        invoke(cylinder.val, [v(12)]),
        translate.val,
        invoke(op.val, [
          v("scene.create-box"),
          obj([
            ("objectId", v("z-box")),
            ("widthMm", v(20)),
            ("depthMm", v(40)),
            ("heightMm", v(60)),
          ]),
        ]),
        invoke(op.val, [
          v("scene.set-transform"),
          obj([
            ("objectId", v("z-box")),
            ("xMm", v(1000)),
            ("yMm", v(0)),
            ("zMm", v(0)),
          ]),
        ]),
        invoke(op.val, [
          v("scene.assign-material"),
          obj([
            ("objectId", v("primary-mass")),
            ("materialId", v("reference-blue")),
          ]),
        ]),
      ])
      let model : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "reconstructModel"),
        [operations],
      )
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        invoke(prop(prop(api_bindings, "dependency_2"), "reconstructModel"), [
          call(global_value("JSON"), "parse", [
            call(global_value("JSON"), "stringify", [operations]),
          ]),
        ]),
        model,
      ])
      |> ignore
      let obj_value : V = parse_obj(
        invoke(prop(prop(api_bindings, "dependency_2"), "renderObj"), [
          model,
          v("sha256:mixed"),
        ]),
      )
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(prop(obj_value, "vertices"), "length"),
        v(32),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(prop(obj_value, "faces"), "length"),
        v(20),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        call(prop(obj_value, "objects"), "map", [
          v(fn(o : V) -> V { return prop(o, "name") }),
        ]),
        sequence([v("primary-mass"), v("z-box")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        call(call(prop(obj_value, "faces"), "slice", [v(14)]), "every", [
          v(fn(f : V) -> V {
            return call(f, "every", [
              v(fn(v_value : V) -> V {
                return then_value(v(number(v_value) >= 25.0), () => {
                  v(number(v_value) <= 32.0)
                })
              }),
            ])
          }),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        invoke(prop(prop(api_bindings, "dependency_2"), "modelBounds"), [model]),
        obj([
          ("min", sequence([v(-200.0), v(-500.0), v(-30.0)])),
          ("max", sequence([v(1010), v(100), v(700)])),
          ("units", v("mm")),
          ("coordinate_frame", v("z-up-right-handed")),
        ]),
      ])
      |> ignore
      let svg : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "renderSvg"),
        [model, v("sha256:mixed")],
      )
      call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
        svg,
        make(global_value("RegExp"), [
          v("primary-mass · cylinder · 12 sides"),
          v(""),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
        svg,
        make(global_value("RegExp"), [v("<title>z-box<\\/title>"), v("")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
        svg,
        make(global_value("RegExp"), [
          v("FIXTURE ONLY · NOT BLENDER · NO PHYSICAL AUTHORITY"),
          v(""),
        ]),
      ])
      |> ignore
      call(
        prop(prop(api_bindings, "dependency_0"), "default"),
        "doesNotMatch",
        [svg, make(global_value("RegExp"), [v("NaN|Infinity|<script"), v("")])],
      )
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        v(
          scalar(
            coalesce(
              call(svg, "match", [
                make(global_value("RegExp"), [v("<polygon "), v("g")]),
              ]),
              () => sequence([]),
            ),
            "length",
          ) >
          4.0,
        ),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "redeclared cylinders reset pose/material; model reset and kind replacement are exact",
    ),
    v(fn() -> V {
      let model : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "reconstructModel"),
        [
          sequence([
            invoke(create.val, []),
            invoke(cylinder.val, []),
            translate.val,
            invoke(op.val, [
              v("scene.assign-material"),
              obj([("objectId", v("primary-mass")), ("materialId", v("blue"))]),
            ]),
            invoke(cylinder.val, [v(8), obj([("radiusMm", v(50))])]),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        lookup(prop(model, "objects"), v(0)),
        obj([
          ("object_id", v("primary-mass")),
          ("kind", v("cylinder")),
          ("dimensions_mm", obj([("radius", v(50)), ("height", v(700))])),
          ("sides", v(8)),
          ("translation_mm", obj([("x", v(0)), ("y", v(0)), ("z", v(0))])),
          ("material_id", absent),
        ]),
      ])
      |> ignore
      let replaced : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "reconstructModel"),
        [
          sequence([
            invoke(create.val, []),
            invoke(cylinder.val, []),
            invoke(op.val, [
              v("scene.create-box"),
              obj([
                ("objectId", v("primary-mass")),
                ("widthMm", v(5)),
                ("depthMm", v(6)),
                ("heightMm", v(7)),
              ]),
            ]),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(lookup(prop(replaced, "objects"), v(0)), "kind"),
        v("box"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(
          prop(
            invoke(prop(prop(api_bindings, "dependency_2"), "objectMesh"), [
              lookup(prop(replaced, "objects"), v(0)),
            ]),
            "vertices",
          ),
          "length",
        ),
        v(8),
      ])
      |> ignore
      let reset : V = invoke(
        prop(prop(api_bindings, "dependency_2"), "reconstructModel"),
        [
          sequence([
            invoke(create.val, []),
            invoke(cylinder.val, []),
            invoke(create.val, [v("m")]),
            invoke(cylinder.val, [v(9), obj([("objectId", v("new-cylinder"))])]),
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(prop(reset, "objects"), "length"),
        v(1),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(lookup(prop(reset, "objects"), v(0)), "object_id"),
        v("new-cylinder"),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "invalid cylinder parameters fail closed without defaults, coercion or scripts",
    ),
    v(fn() -> V {
      for
        sides in entries(
          sequence([
            undef(),
            absent,
            v("32"),
            v(0),
            v(7),
            v(257),
            v(8.5),
            global_value("NaN"),
            global_value("Infinity"),
          ]),
        ) {
        call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
          v(fn() -> V {
            return invoke(
              prop(prop(api_bindings, "dependency_2"), "reconstructModel"),
              [
                sequence([
                  invoke(create.val, []),
                  invoke(cylinder.val, [
                    if truthy(v(same(sides, undef()))) {
                      v(32)
                    } else {
                      sides
                    },
                    obj([("sides", sides)]),
                  ]),
                ]),
              ],
            )
          }),
          obj([("code", v("invalid-geometry"))]),
        ])
        |> ignore
      }
      for key in entries(sequence([v("radiusMm"), v("heightMm")])) {
        for
          value in entries(
            sequence([
              v(0),
              v(-1.0),
              v(0.5),
              v("300"),
              absent,
              undef(),
              global_value("NaN"),
              global_value("Infinity"),
              v(2147483648.0),
            ]),
          ) {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_2"), "reconstructModel"),
                [
                  sequence([
                    invoke(create.val, []),
                    invoke(cylinder.val, [v(32), obj([(string(key), value)])]),
                  ]),
                ],
              )
            }),
            obj([("code", v("invalid-geometry"))]),
          ])
          |> ignore
        }
      }
      call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_2"), "reconstructModel"),
            [
              sequence([
                invoke(create.val, []),
                invoke(cylinder.val, [
                  v(32),
                  obj([("expression", v("anything"))]),
                ]),
              ]),
            ],
          )
        }),
        obj([("code", v("unexpected-parameter"))]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_2"), "reconstructModel"),
            [
              sequence([
                invoke(create.val, []),
                invoke(cylinder.val, [
                  v(32),
                  obj([("objectId", v("x\nv 0 0 0"))]),
                ]),
              ]),
            ],
          )
        }),
        obj([("code", v("invalid-identity"))]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_2"), "reconstructModel"),
            [sequence([invoke(cylinder.val, [])])],
          )
        }),
        obj([("code", v("missing-editable-source"))]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_2"), "reconstructModel"),
            [
              sequence([
                invoke(create.val, []),
                invoke(cylinder.val, []),
                invoke(op.val, [
                  v("scene.set-transform"),
                  merge([
                    obj([]),
                    prop(translate.val, "params"),
                    obj([("zMm", global_value("Infinity"))]),
                  ]),
                ]),
              ]),
            ],
          )
        }),
        obj([("code", v("invalid-transform"))]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_2"), "reconstructModel"),
            [
              sequence([
                invoke(create.val, []),
                invoke(cylinder.val, []),
                invoke(op.val, [
                  v("scene.set-transform"),
                  merge([
                    obj([]),
                    prop(translate.val, "params"),
                    obj([("zMm", v(0.5))]),
                  ]),
                ]),
              ]),
            ],
          )
        }),
        obj([("code", v("invalid-geometry"))]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_2"), "reconstructModel"),
            [
              sequence([
                invoke(op.val, [
                  v("scene.create-model"),
                  merge([
                    obj([]),
                    prop(invoke(create.val, []), "params"),
                    obj([("units", v("inch"))]),
                  ]),
                ]),
                invoke(cylinder.val, []),
              ]),
            ],
          )
        }),
        obj([("code", v("missing-scale"))]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_2"), "reconstructModel"),
            [
              sequence([
                invoke(op.val, [
                  v("scene.create-model"),
                  merge([
                    obj([]),
                    prop(invoke(create.val, []), "params"),
                    obj([("coordinateFrame", v("y-up-right-handed"))]),
                  ]),
                ]),
                invoke(cylinder.val, []),
              ]),
            ],
          )
        }),
        obj([("code", v("unsupported-delivery-frame"))]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  obj([])
}
