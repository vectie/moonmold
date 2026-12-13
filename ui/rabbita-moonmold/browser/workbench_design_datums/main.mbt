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
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  spread,
  coalesce,
  then_value,
  optional_lookup,
  throw_value,
}

///|
let api_bindings : V = obj([])

///|
let verified_boxes : Ref[V] = Ref(undef())

///|
fn verified_box(p : V) -> V {
  if truthy(prop(prop(p, "local"), "overview")) {
    return undef()
  }
  if truthy(v(!truthy(call(verified_boxes.val, "has", [p])))) {
    call(verified_boxes.val, "set", [
      p,
      invoke(prop(prop(api_bindings, "dependency_1"), "closedBox"), [
        call(prop(p, "triangles"), "map", [
          v(fn(t : V) -> V {
            return call(t, "map", [
              v(fn(k : V) -> V { return lookup(prop(p, "vertices"), k) }),
            ])
          }),
        ]),
      ]),
    ])
    |> ignore
  }
  return call(verified_boxes.val, "get", [p])
}

///|
let axes : Ref[V] = Ref(undef())

///|
let plane_axes : Ref[V] = Ref(undef())

///|
fn rectangle(bounds : V) -> V {
  return then_value(
    then_value(
      then_value(
        then_value(call(global_value("Array"), "isArray", [bounds]), () => {
          v(same(prop(bounds, "length"), v(4)))
        }),
        () => call(bounds, "every", [prop(global_value("Number"), "isFinite")]),
      ),
      () => v(number(lookup(bounds, v(2))) > number(lookup(bounds, v(0)))),
    ),
    () => v(number(lookup(bounds, v(3))) > number(lookup(bounds, v(1)))),
  )
}

///|
fn role(state : V, id : V) -> V {
  let part : V = prop(
    lookup(
      prop(prop(prop(state, "request"), "assembly"), "instances"),
      call(prop(state, "ids"), "indexOf", [id]),
    ),
    "part",
  )
  return coalesce(lookup(prop(state, "roles"), id), () => {
    if truthy(v(same(prop(state, "type"), v("reference")))) {
      v("unspecified")
    } else if truthy(
        call(prop(prop(state, "request"), "envelopes"), "some", [
          v(fn(e : V) -> V { return v(same(prop(e, "part"), part)) }),
        ]),
      ) {
      v("envelope")
    } else {
      v("model")
    }
  })
}

///|
fn placed_datum(datum : V, origin : V, axis : V) -> V {
  let uv : V = invoke(plane_axes.val, [axis])
  let coordinate : V = v(fn(v_value : V, k : V) -> V {
    return invoke(prop(prop(api_bindings, "dependency_0"), "mm"), [
      combine(
        invoke(prop(prop(api_bindings, "dependency_0"), "ticks"), [v_value]),
        invoke(prop(prop(api_bindings, "dependency_0"), "ticks"), [
          v(
            number(lookup(origin, k)) - number(lookup(prop(datum, "origin"), k)),
          ),
          v(true),
        ]),
      ),
    ])
  })
  return obj([
    ("name", prop(datum, "name")),
    ("level", invoke(coordinate, [prop(datum, "level"), axis])),
    (
      "extent",
      call(prop(datum, "extent"), "map", [
        v(fn(v_value : V, i : V) -> V {
          return invoke(coordinate, [v_value, lookup(uv, v(number(i).mod(2.0)))])
        }),
      ]),
    ),
  ])
}

///|
fn plane(state : V, view : V, c : V, id : V, side : V) -> V {
  let uv : V = invoke(plane_axes.val, [prop(c, "axis")])
  if truthy(v(same(prop(c, "basis"), v("nominal")))) {
    let datum : V = optional_lookup(
      lookup(prop(state, "datums"), id),
      prop(c, "axis"),
    )
    if truthy(v(!truthy(datum))) {
      return throw_value(
        invoke(global_value("Error"), [
          combine(v("Missing nominal datum · "), id),
        ]),
      )
    }
    let group_1578 : V = prop(
      lookup(
        prop(prop(prop(state, "request"), "assembly"), "instances"),
        call(prop(state, "ids"), "indexOf", [id]),
      ),
      "frame",
    )
    let origin : V = prop(group_1578, "origin")
    return placed_datum(datum, origin, prop(c, "axis"))
  }
  if truthy(v(!same(role(state, id), v("model")))) {
    return throw_value(
      invoke(global_value("Error"), [combine(v("Full model required · "), id)]),
    )
  }
  let p : V = call(prop(view, "world"), "get", [id])
  if truthy(prop(prop(p, "local"), "overview")) {
    return throw_value(
      invoke(global_value("Error"), [v("Detailed geometry required")]),
    )
  }
  let box : V = verified_box(p)
  if truthy(v(!truthy(box))) {
    return throw_value(
      invoke(global_value("Error"), [
        combine(v("Verified axis-aligned box required · "), id),
      ]),
    )
  }
  let limits : V = v(fn(key : V) -> V {
    return call(uv, "map", [
      v(fn(k : V) -> V {
        return lookup(lookup(box, key), call(axes.val, "indexOf", [k]))
      }),
    ])
  })
  return obj([
    ("name", side),
    (
      "level",
      lookup(lookup(box, side), call(axes.val, "indexOf", [prop(c, "axis")])),
    ),
    (
      "extent",
      sequence(
        spread([
          v(call(global_value("Array"), "from", [invoke(limits, [v("lo")])])),
          v(call(global_value("Array"), "from", [invoke(limits, [v("hi")])])),
        ]).cast(),
      ),
    ),
  ])
}

///|
fn directional(state : V, view : V, c : V) -> V {
  let a : V = plane(state, view, c, prop(c, "id"), v("hi"))
  let b : V = plane(state, view, c, prop(c, "other"), v("lo"))
  for p in entries(sequence([a, b])) {
    if truthy(
        v(
          !truthy(
            call(prop(c, "footprint"), "every", [
              v(fn(v_value : V, i : V) -> V {
                return if truthy(v(number(i) < 2.0)) {
                  v(number(v_value) >= number(lookup(prop(p, "extent"), i)))
                } else {
                  v(number(v_value) <= number(lookup(prop(p, "extent"), i)))
                }
              }),
            ]),
          ),
        ),
      ) {
      return throw_value(
        invoke(global_value("Error"), [
          combine(v("Footprint exceeds datum coverage · "), prop(p, "name")),
        ]),
      )
    }
  }
  let nominal : V = v(same(prop(c, "basis"), v("nominal")))
  let distance_mm : V = if truthy(nominal) {
    invoke(prop(prop(api_bindings, "dependency_0"), "mm"), [
      v(
        number(
          invoke(prop(prop(api_bindings, "dependency_0"), "ticks"), [
            prop(b, "level"),
          ]),
        ) -
        number(
          invoke(prop(prop(api_bindings, "dependency_0"), "ticks"), [
            prop(a, "level"),
          ]),
        ),
      ),
    ])
  } else {
    v(number(prop(b, "level")) - number(prop(a, "level")))
  }
  let error_value : V = if truthy(nominal) {
    v(0)
  } else {
    invoke(prop(prop(api_bindings, "dependency_0"), "meshPrecision"), [
      call(global_value("Math"), "abs", [distance_mm]),
      sequence([prop(a, "level")]),
      sequence([prop(b, "level")]),
      v(true),
    ])
  }
  if truthy(v(!truthy(call(global_value("Number"), "isFinite", [distance_mm])))) {
    return throw_value(
      invoke(global_value("Error"), [v("Invalid datum separation")]),
    )
  }
  return merge([
    obj([
      ("distance_mm", distance_mm),
      ("planes", sequence([a, b])),
      ("axis", prop(c, "axis")),
      ("footprint", prop(c, "footprint")),
      ("basis", prop(c, "basis")),
    ]),
    invoke(prop(prop(api_bindings, "dependency_0"), "verdict"), [
      c, distance_mm, error_value,
    ]),
    obj([]),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  verified_boxes.val = make(global_value("WeakMap"), [])
  axes.val = sequence([v("x"), v("y"), v("z")])
  plane_axes.val = v(fn(axis : V) -> V {
    return call(axes.val, "filter", [
      v(fn(k : V) -> V { return v(!same(k, axis)) }),
    ])
  })
  obj([
    ("verifiedBox", v(verified_box)),
    ("planeAxes", plane_axes.val),
    ("rectangle", v(rectangle)),
    ("role", v(role)),
    ("placedDatum", v(placed_datum)),
    ("directional", v(directional)),
  ])
}
