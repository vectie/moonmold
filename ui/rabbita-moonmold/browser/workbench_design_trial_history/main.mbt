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
  spread,
  fallback,
  then_value,
  default_value,
  type_name,
}

///|
let api_bindings : V = obj([])

///|
let policy : Ref[V] = Ref(undef())

///|
let same_value : Ref[V] = Ref(undef())

///|
fn trial_record(b : V, scope : V) -> V {
  let group_508 : V = b
  let rule : V = prop(group_508, "rule")
  let goal : V = prop(group_508, "goal")
  let bindings_value : V = prop(group_508, "bindings")
  let footprint : V = prop(group_508, "footprint")
  let width : V = prop(group_508, "width")
  let left : V = prop(group_508, "left")
  let right : V = prop(group_508, "right")
  return obj([
    ("policy", policy.val),
    ("rule", rule),
    ("goal", goal),
    ("bindings", bindings_value),
    ("footprint", footprint),
    ("width", width),
    ("left", left),
    ("right", right),
    (
      "outcome",
      invoke(prop(prop(api_bindings, "dependency_3"), "evaluate"), [b, scope]),
    ),
  ])
}

///|
fn validate_record(state : V, choice : V) -> V {
  let group_914 : V = choice
  let trial : V = prop(group_914, "trial")
  let group_941 : V = prop(group_914, "proposal")
  let scope : V = prop(group_941, "scope")
  let index : V = prop(group_914, "index")
  let values : V = prop(group_914, "values")
  let rule : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "validateScope"),
    [state, scope],
  )
  let checks : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "dependencies"),
    [state, rule],
  )
  let inputs : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "participants"),
    [rule],
  )
  invoke(prop(prop(api_bindings, "dependency_0"), "expect"), [
    then_value(
      then_value(
        call(global_value("Array"), "isArray", [prop(trial, "bindings")]),
        () => v(same(prop(prop(trial, "bindings"), "length"), v(3))),
      ),
      () => {
        invoke(prop(prop(api_bindings, "dependency_4"), "rectangle"), [
          prop(trial, "footprint"),
        ])
      },
    ),
    v("Invalid trial footprint or inputs"),
  ])
  |> ignore
  call(prop(trial, "bindings"), "forEach", [
    v(fn(x : V, i : V) -> V {
      invoke(prop(prop(api_bindings, "dependency_0"), "keys"), [
        x,
        sequence([v("id"), v("role"), v("part"), v("definition"), v("mesh")]),
      ])
      |> ignore
      invoke(prop(prop(api_bindings, "dependency_0"), "expect"), [
        then_value(
          then_value(
            then_value(v(same(prop(x, "id"), lookup(inputs, i))), () => {
              v(
                same(
                  prop(x, "part"),
                  prop(
                    invoke(
                      prop(prop(api_bindings, "dependency_0"), "occurrence"),
                      [state, prop(x, "id")],
                    ),
                    "part",
                  ),
                ),
              )
            }),
            () => {
              v(
                same(
                  prop(x, "role"),
                  invoke(prop(prop(api_bindings, "dependency_4"), "role"), [
                    state,
                    prop(x, "id"),
                  ]),
                ),
              )
            },
          ),
          () => {
            call(sequence([prop(x, "definition"), prop(x, "mesh")]), "every", [
              v(fn(hash : V) -> V {
                return then_value(v(same(v(type_name(hash)), v("string"))), () => {
                  call(
                    make(global_value("RegExp"), [v("^[a-f0-9]{64}$"), v("")]),
                    "test",
                    [hash],
                  )
                })
              }),
            ])
          },
        ),
        v("Trial binding mismatch"),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  let group_1684 : V = trial
  let left : V = prop(group_1684, "left")
  let right : V = prop(group_1684, "right")
  let width : V = prop(group_1684, "width")
  let group_1724 : V = call(sequence([left, right, width]), "map", [
    v(fn(x : V) -> V {
      return invoke(prop(prop(api_bindings, "dependency_5"), "ticks"), [x])
    }),
  ])
  let lightness : V = opt(group_1724, "0")
  let right_ticks : V = opt(group_1724, "1")
  let w : V = opt(group_1724, "2")
  let group_1787 : V = call(checks, "map", [
    v(fn(c : V) -> V { return call(prop(state, "checks"), "indexOf", [c]) }),
  ])
  let span : V = opt(group_1787, "0")
  let l : V = opt(group_1787, "1")
  let r : V = opt(group_1787, "2")
  let now : V = lookup(values, combine(index, v(1)))
  let before : V = lookup(values, v(0))
  let group_1911 : V = call(inputs, "map", [
    v(fn(id : V) -> V {
      let action : V = call(
        prop(
          lookup(prop(prop(choice, "proposal"), "alternatives"), index),
          "actions",
        ),
        "find",
        [v(fn(x : V) -> V { return v(same(prop(x, "id"), id)) })],
      )
      return if truthy(action) {
        v(
          number(
            invoke(prop(prop(api_bindings, "dependency_1"), "grid"), [
              prop(action, "value"),
            ]),
          ) -
          number(
            invoke(prop(prop(api_bindings, "dependency_1"), "grid"), [
              prop(action, "from"),
            ]),
          ),
        )
      } else {
        v(0)
      }
    }),
  ])
  let a : V = opt(group_1911, "0")
  let m : V = opt(group_1911, "1")
  let z : V = opt(group_1911, "2")
  let matches : V = v(fn(value : V, expected : V) -> V {
    return then_value(call(global_value("Number"), "isFinite", [value]), () => {
      v(
        number(
          call(global_value("Math"), "abs", [
            v(
              number(value) -
              number(
                invoke(prop(prop(api_bindings, "dependency_5"), "mm"), [
                  expected,
                ]),
              ),
            ),
          ]),
        ) <=
        32.0 *
        number(prop(global_value("Number"), "EPSILON")) *
        number(
          call(
            global_value("Math"),
            "max",
            spread([
              sequence([v(1)]),
              v(
                call(global_value("Array"), "from", [
                  call(inputs, "map", [
                    v(fn(id : V) -> V {
                      return call(global_value("Math"), "abs", [
                        lookup(
                          prop(
                            prop(
                              invoke(
                                prop(
                                  prop(api_bindings, "dependency_0"),
                                  "occurrence",
                                ),
                                [state, id],
                              ),
                              "frame",
                            ),
                            "origin",
                          ),
                          prop(scope, "axis"),
                        ),
                      ])
                    }),
                  ]),
                ]),
              ),
              sequence([call(global_value("Math"), "abs", [value])]),
              sequence([width]),
            ]).cast(),
          ),
        ),
      )
    })
  })
  invoke(prop(prop(api_bindings, "dependency_0"), "expect"), [
    then_value(
      then_value(
        then_value(
          then_value(
            then_value(
              then_value(
                then_value(
                  then_value(v(number(lightness) >= 0.0), () => {
                    v(number(right_ticks) >= 0.0)
                  }),
                  () => v(number(w) > 0.0),
                ),
                () => invoke(matches, [lookup(now, l), lightness]),
              ),
              () => invoke(matches, [lookup(now, r), right_ticks]),
            ),
            () => {
              invoke(matches, [
                lookup(now, span),
                combine(combine(w, lightness), right_ticks),
              ])
            },
          ),
          () => {
            invoke(matches, [
              lookup(before, l),
              combine(v(number(lightness) - number(m)), a),
            ])
          },
        ),
        () => {
          invoke(matches, [
            lookup(before, r),
            combine(v(number(right_ticks) - number(z)), m),
          ])
        },
      ),
      () => {
        invoke(matches, [
          lookup(before, span),
          combine(
            v(number(combine(combine(w, lightness), right_ticks)) - number(z)),
            a,
          ),
        ])
      },
    ),
    v("Trial distances disagree with the selected edit"),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "expect"), [
    invoke(same_value.val, [
      trial,
      trial_record(
        merge([
          obj([]),
          trial,
          obj([("rule", rule), ("goal", lookup(checks, v(0)))]),
        ]),
        scope,
      ),
    ]),
    v("Trial result or policy mismatch"),
  ])
  |> ignore
  undef()
}

///|
fn rerun(doc : V, choice : V, arg_2 : V) -> V {
  let mode : V = default_value(arg_2, () => {
    prop(prop(prop(choice, "proposal"), "scope"), "mode")
  })
  let scope : V = merge([
    obj([]),
    prop(prop(choice, "proposal"), "scope"),
    obj([("mode", mode)]),
  ])
  invoke(prop(prop(api_bindings, "dependency_2"), "validateScope"), [
    prop(doc, "state"),
    scope,
  ])
  |> ignore
  let b : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "activeBalance"),
    [doc, scope],
  )
  let old : V = prop(choice, "trial")
  if truthy(
      call(prop(b, "bindings"), "some", [
        v(fn(arg_0 : V, i : V) -> V {
          let group_3325 : V = arg_0
          let part : V = prop(group_3325, "part")
          let role : V = prop(group_3325, "role")
          let definition : V = prop(group_3325, "definition")
          let prior : V = lookup(prop(old, "bindings"), i)
          return fallback(
            fallback(v(!same(part, prop(prior, "part"))), () => {
              v(!same(role, prop(prior, "role")))
            }),
            () => v(!same(definition, prop(prior, "definition"))),
          )
        }),
      ]),
    ) {
    return obj([("rebind", v(true))])
  }
  return obj([
    ("scope", scope),
    (
      "changed",
      fallback(
        v(!truthy(invoke(same_value.val, [prop(old, "rule"), prop(b, "rule")]))),
        () => {
          v(
            !truthy(
              invoke(same_value.val, [prop(old, "goal"), prop(b, "goal")]),
            ),
          )
        },
      ),
    ),
    ("current", trial_record(b, scope)),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  policy.val = combine(
    prop(prop(api_bindings, "dependency_5"), "POLICY"),
    v("/ordered-box-offsets-v1"),
  )
  same_value.val = v(fn(a : V, b : V) -> V {
    return v(
      same(
        call(global_value("JSON"), "stringify", [a]),
        call(global_value("JSON"), "stringify", [b]),
      ),
    )
  })
  obj([
    ("trialRecord", v(trial_record)),
    ("validateRecord", v(validate_record)),
    ("rerun", v(rerun)),
  ])
}
