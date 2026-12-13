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
  put,
  lookup,
  truthy,
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  spread,
  fallback,
  type_name,
  throw_value,
}

///|
let api_bindings : V = obj([])

///|
let reject : Ref[V] = Ref(undef())

///|
let center : Ref[V] = Ref(undef())

///|
fn fit_reference_envelope(input : V) -> V {
  let fields : V = sequence([
    v("layout"),
    v("instance_id"),
    v("size_mm"),
    v("allow_enlarge"),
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
    invoke(reject.val, [v("Unknown envelope-fit request field")]) |> ignore
  }
  if truthy(
      fallback(
        fallback(
          v(
            !truthy(
              call(global_value("Array"), "isArray", [prop(input, "size_mm")]),
            ),
          ),
          () => v(!same(prop(prop(input, "size_mm"), "length"), v(3))),
        ),
        () => {
          call(prop(input, "size_mm"), "some", [
            v(fn(n : V) -> V {
              return fallback(
                fallback(
                  fallback(v(!same(v(type_name(n)), v("number"))), () => {
                    v(!truthy(call(global_value("Number"), "isFinite", [n])))
                  }),
                  () => v(number(n) <= 0.0),
                ),
                () => v(number(n) > 1000000000.0),
              )
            }),
          ])
        },
      ),
    ) {
    invoke(reject.val, [
      v(
        "Envelope XYZ dimensions must be finite positive millimetres, at most 1000000000",
      ),
    ])
    |> ignore
  }
  if truthy(v(!same(v(type_name(prop(input, "allow_enlarge"))), v("boolean")))) {
    invoke(reject.val, [v("allow_enlarge must be boolean")]) |> ignore
  }
  let before : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "composeReferenceLayout"),
    [prop(input, "layout")],
  )
  if truthy(
      fallback(
        v(
          !same(
            prop(input, "expected_layout_sha256"),
            prop(before, "layout_sha256"),
          ),
        ),
        () => {
          v(
            !same(
              prop(input, "expected_geometry_sha256"),
              prop(before, "geometry_sha256"),
            ),
          )
        },
      ),
    ) {
    invoke(reject.val, [
      v("Envelope fit requires the current layout and geometry identities"),
    ])
    |> ignore
  }
  let part : V = call(prop(before, "parts"), "find", [
    v(fn(item : V) -> V {
      return v(same(prop(item, "id"), prop(input, "instance_id")))
    }),
  ])
  if truthy(v(!truthy(part))) {
    invoke(reject.val, [v("Choose an existing instance")]) |> ignore
  }
  let ratios : V = call(prop(prop(part, "bounds"), "size"), "map", [
    v(fn(size : V, i : V) -> V {
      return if truthy(v(number(size) > 0.0)) {
        v(number(lookup(prop(input, "size_mm"), i)) / number(size))
      } else {
        global_value("Infinity")
      }
    }),
  ])
  let mut factor : V = call(
    global_value("Math"),
    "min",
    spread([v(call(global_value("Array"), "from", [ratios]))]).cast(),
  )
  if truthy(v(!truthy(call(global_value("Number"), "isFinite", [factor])))) {
    invoke(reject.val, [v("Selected reference has no nonzero dimension")])
    |> ignore
  }
  if truthy(v(!truthy(prop(input, "allow_enlarge")))) {
    ({
      factor = call(global_value("Math"), "min", [v(1), factor])
      factor
    })
    |> ignore
  }
  let candidate : V = invoke(global_value("structuredClone"), [
    prop(before, "layout"),
  ])
  let item : V = call(prop(candidate, "instances"), "find", [
    v(fn(item : V) -> V {
      return v(same(prop(item, "id"), prop(input, "instance_id")))
    }),
  ])
  let original_center : V = invoke(center.val, [prop(part, "bounds")])
  if truthy(v(!same(factor, v(1)))) {
    put(
      prop(item, "transform"),
      "scale",
      v(number(prop(prop(item, "transform"), "scale")) * number(factor)),
    )
    |> ignore
    let scaled : V = invoke(
      prop(prop(api_bindings, "dependency_1"), "composeReferenceLayout"),
      [candidate],
    )
    let scaled_part : V = call(prop(scaled, "parts"), "find", [
      v(fn(item : V) -> V {
        return v(same(prop(item, "id"), prop(input, "instance_id")))
      }),
    ])
    let scaled_center : V = invoke(center.val, [prop(scaled_part, "bounds")])
    put(
      prop(item, "transform"),
      "translation_mm",
      call(prop(prop(item, "transform"), "translation_mm"), "map", [
        v(fn(n : V, i : V) -> V {
          return v(
            number(combine(n, lookup(original_center, i))) -
            number(lookup(scaled_center, i)),
          )
        }),
      ]),
    )
    |> ignore
  }
  let next : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "composeReferenceLayout"),
    [candidate],
  )
  let after : V = call(prop(next, "parts"), "find", [
    v(fn(item : V) -> V {
      return v(same(prop(item, "id"), prop(input, "instance_id")))
    }),
  ])
  let tolerance : V = v(
    number(
      call(
        global_value("Math"),
        "max",
        spread([
          sequence([v(1)]),
          v(
            call(global_value("Array"), "from", [
              call(original_center, "map", [prop(global_value("Math"), "abs")]),
            ]),
          ),
          v(call(global_value("Array"), "from", [prop(input, "size_mm")])),
        ]).cast(),
      ),
    ) *
    number(prop(global_value("Number"), "EPSILON")) *
    32.0,
  )
  if truthy(
      fallback(
        call(prop(prop(after, "bounds"), "size"), "some", [
          v(fn(size : V, i : V) -> V {
            return v(
              number(size) >
              number(combine(lookup(prop(input, "size_mm"), i), tolerance)),
            )
          }),
        ]),
        () => {
          call(invoke(center.val, [prop(after, "bounds")]), "some", [
            v(fn(n : V, i : V) -> V {
              return v(
                number(
                  call(global_value("Math"), "abs", [
                    v(number(n) - number(lookup(original_center, i))),
                  ]),
                ) >
                number(tolerance),
              )
            }),
          ])
        },
      ),
    ) {
    invoke(reject.val, [
      v("Fit cannot be represented accurately at these coordinates"),
    ])
    |> ignore
  }
  put(
    next,
    "envelope_fit",
    obj([
      ("contract_id", v("moonmold.reference-envelope-fit.v1")),
      ("parent_layout_sha256", prop(before, "layout_sha256")),
      ("parent_geometry_sha256", prop(before, "geometry_sha256")),
      ("layout_sha256", prop(next, "layout_sha256")),
      ("geometry_sha256", prop(next, "geometry_sha256")),
      ("instance_id", prop(part, "id")),
      ("frame", v("world-xyz-mm")),
      (
        "size_mm",
        sequence(
          spread([
            v(call(global_value("Array"), "from", [prop(input, "size_mm")])),
          ]).cast(),
        ),
      ),
      ("center_mm", original_center),
      ("allow_enlarge", prop(input, "allow_enlarge")),
      ("scale_factor", factor),
      ("before_size_mm", prop(prop(part, "bounds"), "size")),
      ("after_size_mm", prop(prop(after, "bounds"), "size")),
      (
        "remaining_space_mm",
        call(prop(prop(after, "bounds"), "size"), "map", [
          v(fn(n : V, i : V) -> V {
            return v(number(lookup(prop(input, "size_mm"), i)) - number(n))
          }),
        ]),
      ),
      ("physical_authority", v(false)),
      (
        "qualification",
        v(
          "One-time uniform placement fit to a world-axis bounding envelope. Includes all imported vertices. No collision, tolerance, persistent constraint, engineering or fabrication qualification.",
        ),
      ),
    ]),
  )
  |> ignore
  return next
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  reject.val = v(fn(message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
        v("invalid-reference-envelope-fit"),
        message,
      ]),
    )
  })
  center.val = v(fn(bounds : V) -> V {
    return call(prop(bounds, "min"), "map", [
      v(fn(n : V, i : V) -> V {
        return v(number(combine(n, lookup(prop(bounds, "max"), i))) / 2.0)
      }),
    ])
  })
  obj([("fitReferenceEnvelope", v(fit_reference_envelope))])
}
