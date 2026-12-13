///|
using @host {
  type V,
  v,
  prop,
  global_value,
  opt,
  call,
  invoke,
  lookup,
  truthy,
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  fallback,
  then_value,
  default_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
fn evaluate(arg_0 : V, scope : V) -> V {
  let group_409 : V = arg_0
  let left : V = prop(group_409, "left")
  let right : V = prop(group_409, "right")
  let width : V = prop(group_409, "width")
  let goal : V = prop(group_409, "goal")
  let rule : V = prop(group_409, "rule")
  let group_462 : V = call(
    sequence([
      left,
      right,
      width,
      prop(goal, "minimum"),
      prop(goal, "maximum"),
      prop(scope, "shift"),
    ]),
    "map",
    [
      v(fn(x : V) -> V {
        return invoke(prop(prop(api_bindings, "dependency_3"), "ticks"), [x])
      }),
    ],
  )
  let lightness : V = opt(group_462, "0")
  let right_ticks : V = opt(group_462, "1")
  let w : V = opt(group_462, "2")
  let lo : V = opt(group_462, "3")
  let hi : V = opt(group_462, "4")
  let e : V = opt(group_462, "5")
  let pairs : V = if truthy(v(same(prop(scope, "mode"), v("linked")))) {
    sequence([sequence([v(-number(e)), v(-number(e))]), sequence([e, e])])
  } else {
    sequence([
      sequence([v(-number(e)), v(-number(e))]),
      sequence([v(-number(e)), e]),
      sequence([e, v(-number(e))]),
      sequence([e, e]),
    ])
  }
  let corners : V = call(pairs, "map", [
    v(fn(arg_0 : V) -> V {
      let group_826 : V = arg_0
      let a : V = opt(group_826, "0")
      let z : V = opt(group_826, "1")
      let l : V = v(number(lightness) - number(a))
      let r : V = combine(right_ticks, z)
      let s : V = combine(combine(w, l), r)
      let d : V = call(global_value("Math"), "abs", [v(number(l) - number(r))])
      return obj([
        (
          "shifts",
          sequence([
            invoke(prop(prop(api_bindings, "dependency_3"), "mm"), [a]),
            invoke(prop(prop(api_bindings, "dependency_3"), "mm"), [z]),
          ]),
        ),
        ("span", invoke(prop(prop(api_bindings, "dependency_3"), "mm"), [s])),
        (
          "margin",
          invoke(prop(prop(api_bindings, "dependency_3"), "mm"), [
            call(global_value("Math"), "min", [
              v(number(s) - number(lo)),
              v(number(hi) - number(s)),
            ]),
          ]),
        ),
        (
          "difference",
          invoke(prop(prop(api_bindings, "dependency_3"), "mm"), [d]),
        ),
        (
          "clearance",
          invoke(prop(prop(api_bindings, "dependency_3"), "mm"), [
            call(global_value("Math"), "min", [l, r]),
          ]),
        ),
      ])
    }),
  ])
  let worst : V = v(fn(key : V, arg_1 : V) -> V {
    let sign : V = default_value(arg_1, () => v(1))
    return call(corners, "reduce", [
      v(fn(best : V, x : V) -> V {
        return if truthy(
            v(
              number(sign) * number(lookup(x, key)) <
              number(sign) * number(lookup(best, key)),
            ),
          ) {
          x
        } else {
          best
        }
      }),
    ])
  })
  let span : V = invoke(worst, [v("margin")])
  let balance : V = invoke(worst, [v("difference"), v(-1.0)])
  let side : V = invoke(worst, [v("clearance")])
  return obj([
    ("span", span),
    ("balance", balance),
    ("side", side),
    (
      "passes",
      then_value(
        then_value(v(number(prop(span, "margin")) >= 0.0), () => {
          v(number(prop(side, "clearance")) >= 0.0)
        }),
        () => {
          fallback(v(same(prop(rule, "tolerance"), absent)), () => {
            v(
              number(prop(balance, "difference")) <=
              number(prop(rule, "tolerance")),
            )
          })
        },
      ),
    ),
  ])
}

///|
fn plan(doc : V, scope : V, arg_2 : V) -> V {
  let names : V = default_value(arg_2, () => {
    sequence([v("Nearest preference"), v("Largest span margin")])
  })
  let rule : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "validateScope"),
    [prop(doc, "state"), scope],
  )
  let b : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "activeBalance"),
    [doc, scope],
  )
  let group_1850 : V = b
  let goal : V = prop(group_1850, "goal")
  let group_1872 : V = call(
    sequence([
      prop(b, "left"),
      prop(b, "right"),
      prop(b, "width"),
      prop(goal, "minimum"),
      prop(goal, "maximum"),
      prop(scope, "shift"),
    ]),
    "map",
    [
      v(fn(x : V) -> V {
        return invoke(prop(prop(api_bindings, "dependency_3"), "ticks"), [x])
      }),
    ],
  )
  let lightness : V = opt(group_1872, "0")
  let right_ticks : V = opt(group_1872, "1")
  let w : V = opt(group_1872, "2")
  let lo : V = opt(group_1872, "3")
  let hi : V = opt(group_1872, "4")
  let e : V = opt(group_1872, "5")
  let result_value : V = obj([("current", evaluate(b, scope))])
  let change : V = if truthy(v(same(prop(scope, "mode"), v("linked")))) {
    v(0)
  } else {
    v(2.0 * number(e))
  }
  let allowance : V = if truthy(v(same(prop(rule, "tolerance"), absent))) {
    global_value("Infinity")
  } else {
    v(
      number(
        invoke(prop(prop(api_bindings, "dependency_3"), "ticks"), [
          prop(rule, "tolerance"),
        ]),
      ) -
      2.0 * number(e),
    )
  }
  if truthy(v(number(allowance) < 0.0)) {
    return merge([
      obj([]),
      result_value,
      obj([
        ("conflict", v("difference")),
        (
          "required",
          invoke(prop(prop(api_bindings, "dependency_3"), "mm"), [
            v(2.0 * number(e)),
          ]),
        ),
      ]),
    ])
  }
  let mut low : V = call(global_value("Math"), "max", [
    combine(lo, change),
    combine(w, v(2.0 * number(e))),
  ])
  let mut high : V = v(number(hi) - number(change))
  if truthy(v(number(low) > number(high))) {
    return merge([
      obj([]),
      result_value,
      obj([
        ("conflict", v("span")),
        (
          "limits",
          sequence([
            invoke(prop(prop(api_bindings, "dependency_3"), "mm"), [low]),
            invoke(prop(prop(api_bindings, "dependency_3"), "mm"), [high]),
          ]),
        ),
      ]),
    ])
  }
  let middle : V = call(prop(scope, "movable"), "includes", [
    prop(rule, "middle"),
  ])
  let single : V = then_value(v(!truthy(middle)), () => {
    v(same(prop(prop(scope, "movable"), "length"), v(1)))
  })
  let left_free : V = call(prop(scope, "movable"), "includes", [
    prop(rule, "id"),
  ])
  if truthy(middle) {
    ({
      low = call(global_value("Math"), "max", [
        low,
        combine(combine(w, lightness), right_ticks),
      ])
      low
    })
    |> ignore
    ({
      high = call(global_value("Math"), "min", [
        high,
        combine(combine(w, lightness), right_ticks),
      ])
      high
    })
    |> ignore
  } else if truthy(single) {
    let fixed : V = if truthy(left_free) { right_ticks } else { lightness }
    if truthy(v(number(fixed) < number(e))) {
      return merge([obj([]), result_value, obj([("conflict", v("side"))])])
    }
    ({
      low = call(global_value("Math"), "max", [
        low,
        combine(combine(w, fixed), e),
        v(number(combine(w, v(2.0 * number(fixed)))) - number(allowance)),
      ])
      low
    })
    |> ignore
    ({
      high = call(global_value("Math"), "min", [
        high,
        combine(combine(w, v(2.0 * number(fixed))), allowance),
      ])
      high
    })
    |> ignore
  }
  if truthy(v(number(low) > number(high))) {
    return merge([obj([]), result_value, obj([("conflict", v("fixed"))])])
  }
  let even : V = then_value(v(!truthy(single)), () => v(same(allowance, v(0))))
  if truthy(even) {
    ({
      low = combine(low, v((number(low) - number(w)).mod(2.0)))
      low
    })
    |> ignore
    ({
      high = v(number(high) - number(v((number(high) - number(w)).mod(2.0))))
      high
    })
    |> ignore
    if truthy(v(number(low) > number(high))) {
      return merge([obj([]), result_value, obj([("conflict", v("grid"))])])
    }
  }
  let interval : V = sequence([
    invoke(prop(prop(api_bindings, "dependency_3"), "mm"), [low]),
    invoke(prop(prop(api_bindings, "dependency_3"), "mm"), [high]),
  ])
  let alternatives : V = sequence([])
  let targets : V = sequence([
    if truthy(v(same(prop(goal, "preferred"), absent))) {
      absent
    } else {
      invoke(prop(prop(api_bindings, "dependency_3"), "ticks"), [
        prop(goal, "preferred"),
      ])
    },
    combine(
      lo,
      call(global_value("Math"), "floor", [v((number(hi) - number(lo)) / 2.0)]),
    ),
  ])
  for element_3454 in entries(call(targets, "entries", [])) {
    let group_3454 : V = element_3454
    let i : V = opt(group_3454, "0")
    let target : V = opt(group_3454, "1")
    if truthy(v(same(target, absent))) {
      continue
    }
    let mut gap : V = call(global_value("Math"), "max", [
      low,
      call(global_value("Math"), "min", [high, target]),
    ])
    if truthy(then_value(even, () => v((number(gap) - number(w)).mod(2.0)))) {
      ({
        gap = v(number(gap) - number(v(1)))
        gap
      })
      |> ignore
    }
    let free : V = v(number(gap) - number(w))
    let l : V = if truthy(single) {
      if truthy(left_free) {
        v(number(free) - number(right_ticks))
      } else {
        lightness
      }
    } else {
      call(global_value("Math"), "floor", [v(number(free) / 2.0)])
    }
    let r : V = v(number(free) - number(l))
    let delta : V = if truthy(middle) {
      sequence([v(0), v(number(l) - number(lightness)), v(0)])
    } else {
      sequence([
        v(number(lightness) - number(l)),
        v(0),
        v(number(r) - number(right_ticks)),
      ])
    }
    let actions : V = call(
      invoke(prop(prop(api_bindings, "dependency_2"), "participants"), [rule]),
      "flatMap",
      [
        v(fn(id : V, j : V) -> V {
          if truthy(v(!truthy(lookup(delta, j)))) {
            return sequence([])
          }
          let field : V = prop(rule, "axis")
          let from_value : V = lookup(
            prop(
              prop(
                invoke(prop(prop(api_bindings, "dependency_0"), "occurrence"), [
                  prop(doc, "state"),
                  id,
                ]),
                "frame",
              ),
              "origin",
            ),
            field,
          )
          return sequence([
            obj([
              ("kind", v("move")),
              ("id", id),
              ("field", field),
              ("from", from_value),
              (
                "value",
                invoke(prop(prop(api_bindings, "dependency_3"), "mm"), [
                  combine(
                    invoke(prop(prop(api_bindings, "dependency_2"), "grid"), [
                      from_value,
                    ]),
                    lookup(delta, j),
                  ),
                ]),
              ),
            ]),
          ])
        }),
      ],
    )
    if truthy(
        fallback(v(!truthy(prop(actions, "length"))), () => {
          call(alternatives, "some", [
            v(fn(a : V) -> V {
              return v(
                same(
                  call(global_value("JSON"), "stringify", [prop(a, "actions")]),
                  call(global_value("JSON"), "stringify", [actions]),
                ),
              )
            }),
          ])
        }),
      ) {
      continue
    }
    let trial : V = evaluate(
      merge([
        obj([]),
        b,
        obj([
          ("left", invoke(prop(prop(api_bindings, "dependency_3"), "mm"), [l])),
          ("right", invoke(prop(prop(api_bindings, "dependency_3"), "mm"), [r])),
        ]),
      ]),
      scope,
    )
    invoke(prop(prop(api_bindings, "dependency_0"), "expect"), [
      prop(trial, "passes"),
      v("Cannot represent a feasible edit"),
    ])
    |> ignore
    call(alternatives, "push", [
      obj([
        (
          "name",
          combine(
            combine(
              combine(lookup(names, i), v(" · ")),
              invoke(prop(prop(api_bindings, "dependency_3"), "mm"), [gap]),
            ),
            v(" mm"),
          ),
        ),
        ("actions", actions),
      ]),
    ])
    |> ignore
  }
  return merge([
    obj([]),
    result_value,
    obj([
      ("interval", interval),
      (
        "proposal",
        if truthy(prop(alternatives, "length")) {
          obj([
            ("schema", prop(prop(api_bindings, "dependency_1"), "SCOPED")),
            ("parent", prop(prop(doc, "log"), "head")),
            ("scope", scope),
            ("alternatives", alternatives),
          ])
        } else {
          absent
        },
      ),
    ]),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([("evaluate", v(evaluate)), ("plan", v(plan))])
}
