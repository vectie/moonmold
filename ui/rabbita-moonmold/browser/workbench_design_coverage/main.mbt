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
  string,
  number,
  same,
  combine,
  obj,
  sequence,
  entries,
  spread,
  fallback,
  then_value,
  scalar,
}

///|
let boxes : Ref[V] = Ref(undef())

///|
fn bounds(part : V) -> V {
  if truthy(call(boxes.val, "has", [part])) {
    return call(boxes.val, "get", [part])
  }
  let lo : V = sequence([
    global_value("Infinity"),
    global_value("Infinity"),
    global_value("Infinity"),
  ])
  let hi : V = call(lo, "map", [v(fn(x : V) -> V { return v(-number(x)) })])
  for v_value in entries(prop(part, "vertices")) {
    for i = v(0); truthy(v(number(i) < 3.0)); i = v(number(i) + 1.0) {
      put(
        lo,
        string(i),
        call(global_value("Math"), "min", [lookup(lo, i), lookup(v_value, i)]),
      )
      |> ignore
      put(
        hi,
        string(i),
        call(global_value("Math"), "max", [lookup(hi, i), lookup(v_value, i)]),
      )
      |> ignore
    }
  }
  let box : V = obj([("lo", lo), ("hi", hi)])
  call(boxes.val, "set", [part, box]) |> ignore
  return box
}

///|
fn nearby(view : V, id : V, other : V) -> V {
  if truthy(
      fallback(v(!truthy(call(prop(view, "world"), "has", [id]))), () => {
        v(!truthy(call(prop(view, "world"), "has", [other])))
      }),
    ) {
    return v(false)
  }
  let a : V = bounds(call(prop(view, "world"), "get", [id]))
  let b : V = bounds(call(prop(view, "world"), "get", [other]))
  return call(prop(a, "lo"), "every", [
    v(fn(x : V, i : V) -> V {
      return then_value(v(number(x) <= number(lookup(prop(b, "hi"), i))), () => {
        v(number(lookup(prop(a, "hi"), i)) >= number(lookup(prop(b, "lo"), i)))
      })
    }),
  ])
}

///|
let pair : Ref[V] = Ref(undef())

///|
fn coverage(state : V, changes : V, before : V, after : V) -> V {
  let changed : V = make(global_value("Set"), [
    call(
      call(changes, "filter", [
        v(fn(c : V) -> V {
          return call(
            sequence([v("placement"), v("shape"), v("variant"), v("added")]),
            "includes",
            [prop(c, "change")],
          )
        }),
      ]),
      "flatMap",
      [v(fn(c : V) -> V { return prop(c, "ids") })],
    ),
  ])
  let known : V = make(global_value("Set"), [
    call(prop(state, "checks"), "map", [
      v(fn(c : V) -> V {
        return invoke(pair.val, [prop(c, "id"), prop(c, "other")])
      }),
    ]),
  ])
  let checked_value : V = make(global_value("Set"), [
    call(prop(state, "checks"), "flatMap", [
      v(fn(c : V) -> V { return sequence([prop(c, "id"), prop(c, "other")]) }),
    ]),
  ])
  let uncovered : V = call(
    sequence(spread([v(call(global_value("Array"), "from", [changed]))]).cast()),
    "filter",
    [v(fn(id : V) -> V { return v(!truthy(call(checked_value, "has", [id]))) })],
  )
  let hints : V = sequence([])
  let mut budget : V = v(8192)
  for id in entries(changed) {
    for other in entries(prop(state, "ids")) {
      if truthy(
          fallback(v(same(id, other)), () => {
            call(known, "has", [invoke(pair.val, [id, other])])
          }),
        ) {
        continue
      }
      if truthy(
          fallback(
            v(
              number(
                {
                  budget = v(number(budget) - number(v(1)))
                  budget
                },
              ) <
              0.0,
            ),
            () => v(scalar(hints, "length") >= 6.0),
          ),
        ) {
        return obj([
          ("uncovered", uncovered),
          ("hints", hints),
          ("limited", v(true)),
        ])
      }
      call(known, "add", [invoke(pair.val, [id, other])]) |> ignore
      let was : V = nearby(before, id, other)
      let now : V = nearby(after, id, other)
      if truthy(fallback(was, () => now)) {
        call(hints, "push", [
          obj([("id", id), ("other", other), ("was", was), ("now", now)]),
        ])
        |> ignore
      }
    }
  }
  return obj([("uncovered", uncovered), ("hints", hints), ("limited", v(false))])
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  boxes.val = make(global_value("WeakMap"), [])
  pair.val = v(fn(a : V, b : V) -> V {
    return if truthy(v(number(a) < number(b))) {
      combine(combine(a, v("|")), b)
    } else {
      combine(combine(b, v("|")), a)
    }
  })
  obj([("bounds", v(bounds)), ("coverage", v(coverage))])
}
