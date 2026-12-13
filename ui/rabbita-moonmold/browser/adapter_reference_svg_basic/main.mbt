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
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  fallback,
  then_value,
  type_name,
  throw_value,
}

///|
let api_bindings : V = obj([])

///|
let reject : Ref[V] = Ref(undef())

///|
fn flatten_basic_ellipse(shape : V, arg_1 : V) -> V {
  let group_351 : V = arg_1
  let scale : V = prop(group_351, "scale")
  let units : V = prop(group_351, "units")
  let max_error : V = prop(group_351, "max_error")
  let factor : V = lookup(
    obj([("mm", v(1)), ("cm", v(10)), ("m", v(1000)), ("in", v(25.4))]),
    units,
  )
  if truthy(v(!same(v(type_name(factor)), v("number")))) {
    invoke(reject.val, [v("Explicit units required: mm, cm, m or in")])
    |> ignore
  }
  if truthy(
      fallback(
        fallback(
          fallback(v(!same(v(type_name(max_error)), v("number"))), () => {
            v(!truthy(call(global_value("Number"), "isFinite", [max_error])))
          }),
          () => v(number(max_error) * number(factor) < 0.000001),
        ),
        () => v(number(max_error) * number(factor) > 1000000.0),
      ),
    ) {
    invoke(reject.val, [
      v(
        "Circle/ellipse max_error must be explicit and between 0.000001 and 1000000 mm in selected units",
      ),
    ])
    |> ignore
  }
  let group_770 : V = call(
    sequence([
      prop(shape, "cx"),
      prop(shape, "cy"),
      prop(shape, "rx"),
      prop(shape, "ry"),
    ]),
    "map",
    [v(fn(n : V) -> V { return v(number(n) * number(scale)) })],
  )
  let cx : V = opt(group_770, "0")
  let cy : V = opt(group_770, "1")
  let rx : V = opt(group_770, "2")
  let ry : V = opt(group_770, "3")
  if truthy(
      fallback(
        fallback(
          fallback(
            fallback(
              v(
                !truthy(
                  call(sequence([cx, cy, rx, ry]), "every", [
                    prop(global_value("Number"), "isFinite"),
                  ]),
                ),
              ),
              () => v(number(rx) <= 0.0),
            ),
            () => v(number(ry) <= 0.0),
          ),
          () => {
            v(
              number(combine(call(global_value("Math"), "abs", [cx]), rx)) *
              number(factor) >
              1000000.0,
            )
          },
        ),
        () => {
          v(
            number(combine(call(global_value("Math"), "abs", [cy]), ry)) *
            number(factor) >
            1000000.0,
          )
        },
      ),
    ) {
    invoke(reject.val, [
      v("Scaled ellipse must have positive radii and stay within ±1000000 mm"),
    ])
    |> ignore
  }
  let radius : V = call(global_value("Math"), "max", [rx, ry])
  let guard_value : V = v(
    number(
      call(global_value("Math"), "max", [
        v(1.0 / number(factor)),
        combine(call(global_value("Math"), "abs", [cx]), rx),
        combine(call(global_value("Math"), "abs", [cy]), ry),
      ]),
    ) *
    number(prop(global_value("Number"), "EPSILON")) *
    128.0,
  )
  if truthy(v(number(guard_value) >= number(max_error) / 4.0)) {
    invoke(reject.val, [
      v(
        "Requested ellipse tolerance is too small for these coordinates in binary64",
      ),
    ])
    |> ignore
  }
  let mut count : V = v(4)
  let bound : V = v(fn(n : V) -> V {
    return combine(
      v(
        2.0 *
        number(radius) *
        number(
          call(global_value("Math"), "pow", [
            call(global_value("Math"), "sin", [
              v(number(prop(global_value("Math"), "PI")) / (2.0 * number(n))),
            ]),
            v(2),
          ]),
        ),
      ),
      guard_value,
    )
  })
  while truthy(
          then_value(v(number(count) <= 128.0), () => {
            v(number(invoke(bound, [count])) > number(max_error))
          }),
        ) {
    ({
      count = combine(count, v(4))
      count
    })
    |> ignore
  }
  if truthy(v(number(count) > 128.0)) {
    invoke(reject.val, [
      v(
        "Circle/ellipse tolerance requires more than 128 profile vertices; tolerance is never relaxed automatically",
      ),
    ])
    |> ignore
  }
  let points : V = call(global_value("Array"), "from", [
    obj([("length", count)]),
    v(fn(__value : V, i : V) -> V {
      let quadrant : V = v(number(i) * 4.0 / number(count))
      let cos : V = if truthy(
          call(global_value("Number"), "isInteger", [quadrant]),
        ) {
        lookup(sequence([v(1), v(0), v(-1.0), v(0)]), quadrant)
      } else {
        call(global_value("Math"), "cos", [
          v(
            2.0 *
            number(prop(global_value("Math"), "PI")) *
            number(i) /
            number(count),
          ),
        ])
      }
      let sin : V = if truthy(
          call(global_value("Number"), "isInteger", [quadrant]),
        ) {
        lookup(sequence([v(0), v(1), v(0), v(-1.0)]), quadrant)
      } else {
        call(global_value("Math"), "sin", [
          v(
            2.0 *
            number(prop(global_value("Math"), "PI")) *
            number(i) /
            number(count),
          ),
        ])
      }
      return sequence([
        combine(cx, v(number(rx) * number(cos))),
        combine(cy, v(number(ry) * number(sin))),
      ])
    }),
  ])
  return obj([
    ("points", points),
    ("removed_closing_endpoint", v(false)),
    (
      "approximation",
      obj([
        ("algorithm", v("equal-angle-inscribed-ellipse.v1")),
        ("units", units),
        ("max_error", max_error),
        ("numerical_guard", guard_value),
        ("maximum_accepted_bound", invoke(bound, [count])),
        ("vertex_count", count),
        ("maximum_vertices", v(128)),
        ("source_segment_count", v(1)),
        (
          "error_definition",
          v(
            "Ellipse-to-chord Euclidean distance is bounded by max(scaled radii) times circle sagitta plus binary64 guard, in selected units. Not a certified engineering tolerance.",
          ),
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
  reject.val = v(fn(message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
        v("invalid-reference-svg-profile"),
        message,
      ]),
    )
  })
  obj([("flattenBasicEllipse", v(flatten_basic_ellipse))])
}
