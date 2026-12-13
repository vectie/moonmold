///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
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
  type_name,
  throw_value,
}

///|
let api_bindings : V = obj([])

///|
let k_angle_contract : Ref[V] = Ref(undef())

///|
let reject : Ref[V] = Ref(undef())

///|
fn measure_reference_angle(input : V) -> V {
  let fields : V = sequence([
    v("layout"),
    v("endpoint_a"),
    v("vertex_b"),
    v("endpoint_c"),
    v("expected_layout_sha256"),
    v("expected_geometry_sha256"),
  ])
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
              return v(!truthy(call(fields, "includes", [key])))
            }),
          ])
        },
      ),
    ) {
    invoke(reject.val, [v("angle measurement has invalid or unknown fields")])
    |> ignore
  }
  for
    key in entries(
      sequence([v("expected_layout_sha256"), v("expected_geometry_sha256")]),
    ) {
    if truthy(
        fallback(v(!same(v(type_name(lookup(input, key))), v("string"))), () => {
          v(
            !truthy(
              call(
                make(global_value("RegExp"), [v("^[a-f0-9]{64}$"), v("")]),
                "test",
                [lookup(input, key)],
              ),
            ),
          )
        }),
      ) {
      invoke(reject.val, [
        v(
          string(key) +
          " must bind the three choices to the current composition",
        ),
      ])
      |> ignore
    }
  }
  let composed : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "composeReferenceLayout"),
    [prop(input, "layout")],
  )
  if truthy(
      fallback(
        v(
          !same(
            prop(input, "expected_layout_sha256"),
            prop(composed, "layout_sha256"),
          ),
        ),
        () => {
          v(
            !same(
              prop(input, "expected_geometry_sha256"),
              prop(composed, "geometry_sha256"),
            ),
          )
        },
      ),
    ) {
    invoke(reject.val, [
      v(
        "Stale angle selection: layout or geometry changed; select all three vertices again",
      ),
    ])
    |> ignore
  }
  let a : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "resolveReferenceEndpoint"),
    [composed, prop(input, "endpoint_a"), v("endpoint_a")],
  )
  let b : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "resolveReferenceEndpoint"),
    [composed, prop(input, "vertex_b"), v("vertex_b")],
  )
  let c : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "resolveReferenceEndpoint"),
    [composed, prop(input, "endpoint_c"), v("endpoint_c")],
  )
  let ba : V = call(prop(a, "coordinates_mm"), "map", [
    v(fn(n : V, i : V) -> V {
      return v(number(n) - number(lookup(prop(b, "coordinates_mm"), i)))
    }),
  ])
  let bc : V = call(prop(c, "coordinates_mm"), "map", [
    v(fn(n : V, i : V) -> V {
      return v(number(n) - number(lookup(prop(b, "coordinates_mm"), i)))
    }),
  ])
  let ba_length : V = call(
    global_value("Math"),
    "hypot",
    spread([v(call(global_value("Array"), "from", [ba]))]).cast(),
  )
  let bc_length : V = call(
    global_value("Math"),
    "hypot",
    spread([v(call(global_value("Array"), "from", [bc]))]).cast(),
  )
  if truthy(
      fallback(v(!truthy(v(number(ba_length) > 0.0))), () => {
        v(!truthy(v(number(bc_length) > 0.0)))
      }),
    ) {
    invoke(reject.val, [
      v(
        "Both arms must have nonzero represented length; B cannot coincide with A or C",
      ),
    ])
    |> ignore
  }
  let u : V = call(ba, "map", [
    v(fn(n : V) -> V { return v(number(n) / number(ba_length)) }),
  ])
  let v_value : V = call(bc, "map", [
    v(fn(n : V) -> V { return v(number(n) / number(bc_length)) }),
  ])
  let cross : V = sequence([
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
  let radians : V = call(global_value("Math"), "atan2", [
    call(
      global_value("Math"),
      "hypot",
      spread([v(call(global_value("Array"), "from", [cross]))]).cast(),
    ),
    call(u, "reduce", [
      v(fn(sum : V, n : V, i : V) -> V {
        return combine(sum, v(number(n) * number(lookup(v_value, i))))
      }),
      v(0),
    ]),
  ])
  return obj([
    ("contract_id", k_angle_contract.val),
    ("layout_name", prop(prop(composed, "layout"), "name")),
    ("layout_sha256", prop(composed, "layout_sha256")),
    ("geometry_sha256", prop(composed, "geometry_sha256")),
    ("units", v("degrees")),
    ("coordinate_units", v("mm")),
    ("frame", v("placed layout XYZ; Z is the grounding axis")),
    ("endpoint_a", a),
    ("vertex_b", b),
    ("endpoint_c", c),
    ("arm_b_to_a_mm", ba),
    ("arm_b_to_c_mm", bc),
    ("arm_ba_length_mm", ba_length),
    ("arm_bc_length_mm", bc_length),
    (
      "angle_abc_degrees",
      v(number(radians) * 180.0 / number(prop(global_value("Math"), "PI"))),
    ),
    ("transform_order", prop(composed, "transform_order")),
    ("physical_authority", v(false)),
    (
      "qualification",
      v(
        "Unsigned smaller 3D angle ABC at B, between two selected placed reference-vertex arms (0–180 degrees). Descriptive digital observation only; not a dihedral, surface normal, tolerance, engineering or physical-suitability assessment, or a human review.",
      ),
    ),
    (
      "limitations",
      sequence([
        v(
          "Local zero-based indices use the current imported/part-selected order, including retained unreferenced vertices. STL vertices may repeat per triangle.",
        ),
        v(
          "IEEE double precision and represented source precision apply. Coincident arm endpoints are rejected; nonzero collinear arms yield 0 or 180 degrees.",
        ),
        v(
          "This separate report binds exact layout, geometry, source identities and placement. Source or placement changes require a fresh selection and observation.",
        ),
      ]),
    ),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  k_angle_contract.val = v("moonmold.reference-vertex-angle.v1")
  reject.val = v(fn(message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
        v("invalid-reference-angle"),
        message,
      ]),
    )
  })
  obj([
    ("ANGLE_CONTRACT", k_angle_contract.val),
    ("measureReferenceAngle", v(measure_reference_angle)),
  ])
}
