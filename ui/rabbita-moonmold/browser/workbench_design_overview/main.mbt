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
  put,
  lookup,
  truthy,
  string,
  number,
  same,
  combine,
  obj,
  sequence,
  entries,
  then_value,
  throw_value,
}

///|
let axes : Ref[V] = Ref(undef())

///|
let xyz : Ref[V] = Ref(undef())

///|
let transform : Ref[V] = Ref(undef())

///|
fn corners(points : V) -> V {
  if truthy(v(!truthy(prop(points, "length")))) {
    return throw_value(
      invoke(global_value("Error"), [v("Empty definition has no bounds.")]),
    )
  }
  let lo : V = sequence([
    global_value("Infinity"),
    global_value("Infinity"),
    global_value("Infinity"),
  ])
  let hi : V = sequence([
    v(-number(global_value("Infinity"))),
    v(-number(global_value("Infinity"))),
    v(-number(global_value("Infinity"))),
  ])
  for p in entries(points) {
    for k = v(0); truthy(v(number(k) < 3.0)); k = v(number(k) + 1.0) {
      put(
        lo,
        string(k),
        call(global_value("Math"), "min", [lookup(lo, k), lookup(p, k)]),
      )
      |> ignore
      put(
        hi,
        string(k),
        call(global_value("Math"), "max", [lookup(hi, k), lookup(p, k)]),
      )
      |> ignore
    }
  }
  return call(global_value("Array"), "from", [
    obj([("length", v(8))]),
    v(fn(__value : V, i : V) -> V {
      return call(lo, "map", [
        v(fn(x : V, k : V) -> V {
          return if truthy(
              v(
                number(i).to_int() &
                number(v(number(v(1)).to_int() << number(k).to_int())).to_int(),
              ),
            ) {
            lookup(hi, k)
          } else {
            x
          }
        }),
      ])
    }),
  ])
}

///|
fn bounds(arg_0 : V) -> V {
  let group_780 : V = arg_0
  let op : V = opt(group_780, "0")
  let a : V = opt(group_780, "1")
  let b : V = opt(group_780, "2")
  let c : V = opt(group_780, "3")
  let d : V = opt(group_780, "4")
  let variant_code = op
  if same(variant_code, v("Box")) {
    return corners(
      sequence([sequence([v(0), v(0), v(0)]), sequence([a, b, c])]),
    )
  } else if same(variant_code, v("Rounded")) {
    return corners(
      sequence([
        sequence([v(-number(a) / 2.0), v(-number(b) / 2.0), v(0)]),
        sequence([v(number(a) / 2.0), v(number(b) / 2.0), c]),
      ]),
    )
  } else if same(variant_code, v("Cylinder")) {
    let r : V = v(number(call(global_value("Math"), "max", [a, b])) / 2.0)
    return corners(
      sequence([
        sequence([v(-number(r)), v(-number(r)), v(0)]),
        sequence([r, r, c]),
      ]),
    )
  } else if same(variant_code, v("Hull")) {
    return corners(
      call(a, "flatMap", [
        v(fn(v_value : V) -> V {
          return sequence([
            sequence([prop(v_value, "x"), prop(v_value, "y"), v(0)]),
            sequence([prop(v_value, "x"), prop(v_value, "y"), b]),
          ])
        }),
      ]),
    )
  } else if same(variant_code, v("Capsule")) || same(variant_code, v("Rod")) {
    return corners(
      call(sequence([a, b]), "flatMap", [
        v(fn(p : V) -> V {
          return call(sequence([v(-1.0), v(1)]), "map", [
            v(fn(sign : V) -> V {
              return call(invoke(xyz.val, [p]), "map", [
                v(fn(v_value : V, k : V) -> V {
                  return if truthy(
                      then_value(v(same(op, v("Capsule"))), () => {
                        v(same(k, v(2)))
                      }),
                    ) {
                    if truthy(v(number(sign) < 0.0)) {
                      v(0)
                    } else {
                      d
                    }
                  } else {
                    combine(v_value, v(number(sign) * number(c) / 2.0))
                  }
                }),
              ])
            }),
          ])
        }),
      ]),
    )
  } else if same(variant_code, v("Transform")) {
    return corners(
      call(bounds(b), "map", [
        v(fn(v_value : V) -> V { return invoke(transform.val, [v_value, a]) }),
      ]),
    )
  } else if same(variant_code, v("Cut")) {
    return bounds(a)
  } else if same(variant_code, v("Join")) {
    return corners(call(a, "flatMap", [v(bounds)]))
  } else {
    return throw_value(
      invoke(global_value("Error"), [v("Unsupported overview shape")]),
    )
  }
  undef()
}

///|
fn overview(shape : V) -> V {
  return obj([
    ("overview", v(true)),
    ("vertices", bounds(shape)),
    (
      "triangles",
      sequence([
        sequence([v(0), v(2), v(3)]),
        sequence([v(0), v(3), v(1)]),
        sequence([v(4), v(5), v(7)]),
        sequence([v(4), v(7), v(6)]),
        sequence([v(0), v(1), v(5)]),
        sequence([v(0), v(5), v(4)]),
        sequence([v(2), v(6), v(7)]),
        sequence([v(2), v(7), v(3)]),
        sequence([v(0), v(4), v(6)]),
        sequence([v(0), v(6), v(2)]),
        sequence([v(1), v(3), v(7)]),
        sequence([v(1), v(7), v(5)]),
      ]),
    ),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  @host.set_thrower(prop(bindings, "throwValue"))
  axes.val = sequence([v("x"), v("y"), v("z")])
  xyz.val = v(fn(p : V) -> V {
    return call(axes.val, "map", [v(fn(k : V) -> V { return lookup(p, k) })])
  })
  transform.val = v(fn(v_value : V, f : V) -> V {
    return call(axes.val, "map", [
      v(fn(k : V) -> V {
        return combine(
          combine(
            combine(
              lookup(prop(f, "origin"), k),
              v(number(lookup(prop(f, "x"), k)) * number(lookup(v_value, v(0)))),
            ),
            v(number(lookup(prop(f, "y"), k)) * number(lookup(v_value, v(1)))),
          ),
          v(number(lookup(prop(f, "z"), k)) * number(lookup(v_value, v(2)))),
        )
      }),
    ])
  })
  obj([("transform", transform.val), ("overview", v(overview))])
}
