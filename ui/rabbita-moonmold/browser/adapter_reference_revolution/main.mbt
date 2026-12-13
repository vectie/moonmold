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
  absent,
}

///|
let api_bindings : V = obj([])

///|
let k_revolution_contract : Ref[V] = Ref(undef())

///|
let k_revolution_max_bytes : Ref[V] = Ref(undef())

///|
let reject : Ref[V] = Ref(undef())

///|
fn revolve_reference_profile(input : V) -> V {
  if truthy(
      fallback(
        fallback(
          fallback(v(!truthy(input)), () => {
            v(!same(v(type_name(input)), v("object")))
          }),
          () => call(global_value("Array"), "isArray", [input]),
        ),
        () => v(!same(prop(input, "contract_id"), k_revolution_contract.val)),
      ),
    ) {
    invoke(reject.val, [v("Expected a reference-revolution.v1 recipe")])
    |> ignore
  }
  if truthy(
      call(call(global_value("Object"), "keys", [input]), "some", [
        v(fn(k : V) -> V {
          return v(
            !truthy(
              call(
                sequence([
                  v("contract_id"),
                  v("name"),
                  v("units"),
                  v("coordinate_frame"),
                  v("vertices"),
                  v("segments"),
                ]),
                "includes",
                [k],
              ),
            ),
          )
        }),
      ]),
    ) {
    invoke(reject.val, [v("Unexpected revolution recipe field")]) |> ignore
  }
  if truthy(
      fallback(v(!same(v(type_name(prop(input, "name"))), v("string"))), () => {
        v(
          !truthy(
            call(
              make(global_value("RegExp"), [
                v("^[a-zA-Z0-9][a-zA-Z0-9._-]{0,79}$"),
                v(""),
              ]),
              "test",
              [prop(input, "name")],
            ),
          ),
        )
      }),
    ) {
    invoke(reject.val, [v("Use a bounded reference name")]) |> ignore
  }
  let factor : V = lookup(
    obj([("mm", v(1)), ("cm", v(10)), ("m", v(1000)), ("in", v(25.4))]),
    prop(input, "units"),
  )
  if truthy(
      fallback(v(!same(v(type_name(factor)), v("number"))), () => {
        v(!same(prop(input, "coordinate_frame"), v("radius-z")))
      }),
    ) {
    invoke(reject.val, [
      v("Declare units mm, cm, m or in and radius-z coordinates"),
    ])
    |> ignore
  }
  if truthy(
      fallback(
        fallback(
          v(
            !truthy(
              call(global_value("Number"), "isInteger", [
                prop(input, "segments"),
              ]),
            ),
          ),
          () => v(number(prop(input, "segments")) < 8.0),
        ),
        () => v(number(prop(input, "segments")) > 64.0),
      ),
    ) {
    invoke(reject.val, [
      v("Full revolution requires 8–64 explicit angular segments"),
    ])
    |> ignore
  }
  if truthy(
      fallback(
        fallback(
          v(
            !truthy(
              call(global_value("Array"), "isArray", [prop(input, "vertices")]),
            ),
          ),
          () => v(scalar(prop(input, "vertices"), "length") < 3.0),
        ),
        () => v(scalar(prop(input, "vertices"), "length") > 32.0),
      ),
    ) {
    invoke(reject.val, [v("Use 3–32 radius,height boundary points")])
    |> ignore
  }
  let points : V = call(prop(input, "vertices"), "map", [
    v(fn(p : V) -> V {
      if truthy(
          fallback(
            fallback(v(!truthy(call(global_value("Array"), "isArray", [p]))), () => {
              v(!same(prop(p, "length"), v(2)))
            }),
            () => {
              call(p, "some", [
                v(fn(v_value : V) -> V {
                  return fallback(
                    fallback(v(!same(v(type_name(v_value)), v("number"))), () => {
                      v(
                        !truthy(
                          call(global_value("Number"), "isFinite", [v_value]),
                        ),
                      )
                    }),
                    () => {
                      v(
                        number(
                          call(global_value("Math"), "abs", [
                            v(number(v_value) * number(factor)),
                          ]),
                        ) >
                        100000.0,
                      )
                    },
                  )
                }),
              ])
            },
          ),
        ) {
        invoke(reject.val, [
          v("Finite radius,height pairs within 100000 mm are required"),
        ])
        |> ignore
      }
      if truthy(v(number(lookup(p, v(0))) * number(factor) < 0.001)) {
        invoke(reject.val, [
          v(
            "Every radius must be at least 0.001 mm; axis-touching and axis-crossing profiles are unsupported",
          ),
        ])
        |> ignore
      }
      return call(p, "map", [
        v(fn(v_value : V) -> V { return v(number(v_value) * number(factor)) }),
      ])
    }),
  ])
  let group_2008 : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "triangulateReferenceProfile"),
    [points],
  )
  let group_2017 : V = prop(group_2008, "rings")
  let ring : V = opt(group_2017, "0")
  let count : V = prop(points, "length")
  let sectors : V = prop(input, "segments")
  let vertices : V = sequence([])
  let triangles : V = sequence([])
  for s = v(0); truthy(v(number(s) < number(sectors))); s = v(number(s) + 1.0) {
    let angle : V = v(
      2.0 *
      number(prop(global_value("Math"), "PI")) *
      number(s) /
      number(sectors),
    )
    for element_2251 in entries(points) {
      let group_2251 : V = element_2251
      let r : V = opt(group_2251, "0")
      let z : V = opt(group_2251, "1")
      call(vertices, "push", [
        sequence([
          v(number(r) * number(call(global_value("Math"), "cos", [angle]))),
          v(number(r) * number(call(global_value("Math"), "sin", [angle]))),
          z,
        ]),
      ])
      |> ignore
    }
  }
  for s = v(0); truthy(v(number(s) < number(sectors))); s = v(number(s) + 1.0) {
    for e = v(0); truthy(v(number(e) < number(count))); e = v(number(e) + 1.0) {
      let i : V = lookup(ring, e)
      let j : V = lookup(ring, v(number(combine(e, v(1))).mod(number(count))))
      let next : V = v(number(combine(s, v(1))).mod(number(sectors)))
      let a : V = combine(v(number(s) * number(count)), i)
      let b : V = combine(v(number(s) * number(count)), j)
      let c : V = combine(v(number(next) * number(count)), i)
      let d : V = combine(v(number(next) * number(count)), j)
      call(triangles, "push", [sequence([a, c, b]), sequence([b, c, d])])
      |> ignore
    }
  }
  let recipe : V = obj([
    ("contract_id", k_revolution_contract.val),
    ("name", prop(input, "name")),
    ("units", prop(input, "units")),
    ("coordinate_frame", v("radius-z")),
    (
      "vertices",
      call(prop(input, "vertices"), "map", [
        v(fn(p : V) -> V {
          return sequence(
            spread([v(call(global_value("Array"), "from", [p]))]).cast(),
          )
        }),
      ]),
    ),
    ("segments", sectors),
  ])
  let digest : V = call(
    call(
      invoke(prop(prop(api_bindings, "dependency_0"), "createHash"), [
        v("sha256"),
      ]),
      "update",
      [
        invoke(prop(prop(api_bindings, "dependency_1"), "canonicalJson"), [
          recipe,
        ]),
      ],
    ),
    "digest",
    [v("hex")],
  )
  let text : V = combine(
    combine(
      combine(
        combine(
          combine(
            combine(
              v("# Faceted full revolution in millimetres; editable recipe "),
              digest,
            ),
            v("\n"),
          ),
          call(
            call(vertices, "map", [
              v(fn(p : V) -> V {
                return v("v " + string(call(p, "join", [v(" ")])))
              }),
            ]),
            "join",
            [v("\n")],
          ),
        ),
        v("\n"),
      ),
      call(
        call(triangles, "map", [
          v(fn(t : V) -> V {
            return v(
              "f " +
              string(
                call(
                  call(t, "map", [v(fn(i : V) -> V { return combine(i, v(1)) })]),
                  "join",
                  [v(" ")],
                ),
              ),
            )
          }),
        ]),
        "join",
        [v("\n")],
      ),
    ),
    v("\n"),
  )
  let result_value : V = invoke(
    prop(prop(api_bindings, "dependency_3"), "composeReferenceLayout"),
    [
      obj([
        ("contract_id", v("moonmold.reference-layout.v1")),
        ("name", prop(recipe, "name")),
        (
          "instances",
          sequence([
            obj([
              ("id", prop(recipe, "name")),
              (
                "source",
                obj([
                  ("input_format", v("obj")),
                  ("units", v("mm")),
                  ("name", prop(recipe, "name")),
                  ("text", text),
                ]),
              ),
            ]),
          ]),
        ),
      ]),
    ],
  )
  let qualification : V = v(
    "Faceted digital reference only; no engineering CAD, certified tolerance, Blender qualification, manufacturing or physical authority.",
  )
  put(
    result_value,
    "revolution",
    obj([
      ("contract_id", v("moonmold.reference-revolution-report.v1")),
      ("recipe", recipe),
      ("recipe_sha256", digest),
      ("geometry_sha256", prop(result_value, "geometry_sha256")),
      ("layout_sha256", prop(result_value, "layout_sha256")),
      ("angle_degrees", v(360)),
      ("segments", sectors),
      (
        "coordinate_frame",
        v("XYZ millimetres; radius about +Z, zero angle at +X"),
      ),
      (
        "maximum_radial_chord_deviation_mm",
        v(
          number(
            call(
              global_value("Math"),
              "max",
              spread([
                v(
                  call(global_value("Array"), "from", [
                    call(points, "map", [
                      v(fn(p : V) -> V { return lookup(p, v(0)) }),
                    ]),
                  ]),
                ),
              ]).cast(),
            ),
          ) *
          (
            1.0 -
            number(
              call(global_value("Math"), "cos", [
                v(number(prop(global_value("Math"), "PI")) / number(sectors)),
              ]),
            )
          ),
        ),
      ),
      (
        "losses",
        sequence([
          v(
            "Circular sweeps are replaced by explicit planar angular facets; reported chord deviation is geometric approximation, not certified tolerance.",
          ),
          v(
            "Only one simple straight-edged radial boundary away from the axis; no partial sweeps, holes in the radial profile, curved profiles or parametric constraints.",
          ),
          v(
            "OBJ/STL/layout retain triangulated reference geometry; keep the recipe for radius/height editing. Binary64 arithmetic applies.",
          ),
        ]),
      ),
      ("qualification", qualification),
      ("physical_authority", v(false)),
    ]),
  )
  |> ignore
  put(
    prop(result_value, "exports"),
    "recipe",
    combine(
      call(global_value("JSON"), "stringify", [recipe, absent, v(2)]),
      v("\n"),
    ),
  )
  |> ignore
  put(result_value, "qualification", qualification) |> ignore
  return result_value
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  k_revolution_contract.val = v("moonmold.reference-revolution.v1")
  k_revolution_max_bytes.val = v(16000)
  reject.val = v(fn(message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_1"), "AdapterRejection"), [
        v("invalid-reference-revolution"),
        message,
      ]),
    )
  })
  obj([
    ("REVOLUTION_CONTRACT", k_revolution_contract.val),
    ("REVOLUTION_MAX_BYTES", k_revolution_max_bytes.val),
    ("revolveReferenceProfile", v(revolve_reference_profile)),
  ])
}
