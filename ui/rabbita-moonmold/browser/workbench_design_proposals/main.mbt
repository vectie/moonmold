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
  entries,
  spread,
  fallback,
  then_value,
  default_value,
  type_name,
  wait,
  promise,
  scalar,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let is_choice : Ref[V] = Ref(undef())

///|
let k_group : Ref[V] = Ref(undef())

///|
let axes : Ref[V] = Ref(undef())

///|
fn require_value(ok : V, arg_1 : V) -> V {
  let msg : V = default_value(arg_1, () => v("Invalid group proposal"))
  if truthy(v(!truthy(ok))) {
    return throw_value(invoke(global_value("Error"), [msg]))
  }
  undef()
}

///|
fn old_value(state : V, a : V) -> V {
  let instance : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "occurrence"),
    [state, prop(a, "id")],
  )
  let def : V = call(
    invoke(prop(prop(api_bindings, "dependency_2"), "definitions"), [state]),
    "get",
    [prop(instance, "part")],
  )
  let variant_code = prop(a, "kind")
  if same(variant_code, v("move")) {
    require_value(call(axes.val, "includes", [prop(a, "field")]), undef())
    |> ignore
    return lookup(prop(prop(instance, "frame"), "origin"), prop(a, "field"))
  } else if same(variant_code, v("parameter")) {
    require_value(
      call(global_value("Number"), "isInteger", [prop(a, "field")]),
      undef(),
    )
    |> ignore
    return opt(
      lookup(
        invoke(prop(prop(api_bindings, "dependency_2"), "parameters"), [
          state, def,
        ]),
        prop(a, "field"),
      ),
      "value",
    )
  } else if same(variant_code, v("inventory")) {
    require_value(
      then_value(
        then_value(v(same(prop(state, "type"), v("batch"))), () => {
          call(prop(prop(state, "request"), "parts"), "includes", [def])
        }),
        () => {
          call(sequence([v("density_kg_per_mm3"), v("quantity")]), "includes", [
            prop(a, "field"),
          ])
        },
      ),
      undef(),
    )
    |> ignore
    return lookup(def, prop(a, "field"))
  } else {
    return throw_value(
      invoke(global_value("Error"), [v("Only numeric edits are supported")]),
    )
  }
  undef()
}

///|
fn alternatives(input : V, doc : V) -> V {
  let scoped : V = v(
    same(
      prop(input, "schema"),
      prop(prop(api_bindings, "dependency_1"), "SCOPED"),
    ),
  )
  invoke(prop(prop(api_bindings, "dependency_2"), "keys"), [
    input,
    sequence(
      spread([
        sequence([v("schema")]),
        sequence([v("parent")]),
        sequence([v("alternatives")]),
        v(
          call(global_value("Array"), "from", [
            if truthy(scoped) {
              sequence([v("scope")])
            } else {
              sequence([])
            },
          ]),
        ),
      ]).cast(),
    ),
  ])
  |> ignore
  require_value(
    then_value(
      fallback(scoped, () => v(same(prop(input, "schema"), k_group.val))),
      () => v(same(prop(input, "parent"), prop(prop(doc, "log"), "head"))),
    ),
    v("Stale or unsupported comparison"),
  )
  |> ignore
  require_value(
    then_value(
      then_value(
        call(global_value("Array"), "isArray", [prop(input, "alternatives")]),
        () => v(scalar(prop(input, "alternatives"), "length") > 0.0),
      ),
      () => v(scalar(prop(input, "alternatives"), "length") <= 4.0),
    ),
    v("Choose 1–4 alternatives"),
  )
  |> ignore
  if truthy(scoped) {
    invoke(prop(prop(api_bindings, "dependency_1"), "validateScope"), [
      prop(doc, "state"),
      prop(input, "scope"),
    ])
    |> ignore
  }
  let names : V = make(global_value("Set"), [])
  return call(prop(input, "alternatives"), "map", [
    v(fn(option : V) -> V {
      invoke(prop(prop(api_bindings, "dependency_2"), "keys"), [
        option,
        sequence([v("name"), v("actions")]),
      ])
      |> ignore
      let group_1794 : V = option
      let name : V = prop(group_1794, "name")
      let actions : V = prop(group_1794, "actions")
      require_value(
        then_value(
          then_value(
            then_value(v(same(v(type_name(name)), v("string"))), () => {
              call(name, "trim", [])
            }),
            () => v(scalar(name, "length") <= 80.0),
          ),
          () => v(!truthy(call(names, "has", [name]))),
        ),
        v("Name each alternative uniquely"),
      )
      |> ignore
      call(names, "add", [name]) |> ignore
      require_value(
        then_value(
          then_value(call(global_value("Array"), "isArray", [actions]), () => {
            v(scalar(actions, "length") > 0.0)
          }),
          () => v(scalar(actions, "length") <= 23.0),
        ),
        v("Use 1–23 edits per option"),
      )
      |> ignore
      let seen : V = make(global_value("Set"), [])
      let edits : V = call(actions, "map", [
        v(fn(a : V) -> V {
          invoke(prop(prop(api_bindings, "dependency_2"), "keys"), [
            a,
            sequence([v("id"), v("kind"), v("field"), v("from"), v("value")]),
          ])
          |> ignore
          let group_2292 : V = a
          let id : V = prop(group_2292, "id")
          let kind : V = prop(group_2292, "kind")
          let field : V = prop(group_2292, "field")
          let from_value : V = prop(group_2292, "from")
          let value : V = prop(group_2292, "value")
          if truthy(scoped) {
            require_value(
              invoke(prop(prop(api_bindings, "dependency_1"), "permitted"), [
                prop(input, "scope"),
                a,
              ]),
              v("Fixed occurrence or axis outside the comparison"),
            )
            |> ignore
          }
          let prior : V = old_value(prop(doc, "state"), a)
          require_value(
            then_value(
              then_value(call(global_value("Number"), "isFinite", [value]), () => {
                call(global_value("Number"), "isFinite", [from_value])
              }),
              () => v(same(from_value, prior)),
            ),
            v("Mismatch in expected starting value"),
          )
          |> ignore
          let target : V = call(global_value("JSON"), "stringify", [
            sequence([
              kind,
              if truthy(v(same(kind, v("move")))) {
                id
              } else {
                prop(
                  invoke(
                    prop(prop(api_bindings, "dependency_2"), "occurrence"),
                    [prop(doc, "state"), id],
                  ),
                  "part",
                )
              },
              field,
            ]),
          ])
          require_value(
            v(!truthy(call(seen, "has", [target]))),
            v("Duplicate target, possibly a shared definition"),
          )
          |> ignore
          call(seen, "add", [target]) |> ignore
          return obj([
            ("kind", kind),
            ("id", id),
            ("field", field),
            ("value", value),
          ])
        }),
      ])
      return obj([("name", name), ("edits", edits)])
    }),
  ])
}

///|
fn restrict_group(doc : V, input : V, scope : V) -> V {
  require_value(
    v(same(prop(input, "schema"), k_group.val)),
    v("Expected a grouped proposal"),
  )
  |> ignore
  alternatives(input, doc) |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "validateScope"), [
    prop(doc, "state"),
    scope,
  ])
  |> ignore
  let allowed : V = sequence([])
  let excluded : V = sequence([])
  for option in entries(prop(input, "alternatives")) {
    if truthy(
        call(prop(option, "actions"), "every", [
          v(fn(a : V) -> V {
            return invoke(
              prop(prop(api_bindings, "dependency_1"), "permitted"),
              [scope, a],
            )
          }),
        ]),
      ) {
      call(allowed, "push", [option]) |> ignore
    } else {
      call(excluded, "push", [prop(option, "name")]) |> ignore
    }
  }
  return obj([
    ("excluded", excluded),
    (
      "proposal",
      if truthy(prop(allowed, "length")) {
        obj([
          ("schema", prop(prop(api_bindings, "dependency_1"), "SCOPED")),
          ("parent", prop(input, "parent")),
          ("scope", scope),
          ("alternatives", allowed),
        ])
      } else {
        absent
      },
    ),
  ])
}

///|
fn choice_label(action : V) -> V {
  return combine(
    prop(
      lookup(
        prop(prop(action, "proposal"), "alternatives"),
        prop(action, "index"),
      ),
      "name",
    ),
    if truthy(prop(action, "reason")) {
      combine(v(" · "), prop(action, "reason"))
    } else {
      v("")
    },
  )
}

///|
fn validate_choice(state : V, parent : V, actions : V) -> V {
  promise(() => {
    let pos : V = @host.checked(() => {
      call(actions, "findIndex", [is_choice.val])
    })
    if truthy(v(number(pos) < 0.0)) {
      return undef()
    }
    let choice : V = lookup(actions, pos)
    let scoped : V = v(same(prop(choice, "kind"), v("trialChoice")))
    @host.checked(() => {
      require_value(
        v(
          same(
            scoped,
            v(
              same(
                opt(prop(choice, "proposal"), "schema"),
                prop(prop(api_bindings, "dependency_1"), "SCOPED"),
              ),
            ),
          ),
        ),
        v("Trial record required for scoped edits"),
      )
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "keys"), [
        choice,
        sequence(
          spread([
            sequence([v("kind")]),
            sequence([v("id")]),
            sequence([v("proposal")]),
            sequence([v("index")]),
            sequence([v("reason")]),
            sequence([v("checks")]),
            sequence([v("values")]),
            sequence([v("sha256")]),
            v(
              call(global_value("Array"), "from", [
                if truthy(scoped) {
                  sequence([v("trial")])
                } else {
                  sequence([])
                },
              ]),
            ),
          ]).cast(),
        ),
      ])
    })
    |> ignore
    let group_4456 : V = choice
    let proposal : V = prop(group_4456, "proposal")
    let index : V = prop(group_4456, "index")
    let reason : V = prop(group_4456, "reason")
    let values : V = prop(group_4456, "values")
    @host.checked(() => {
      require_value(
        v(
          same(
            call(global_value("JSON"), "stringify", [prop(choice, "checks")]),
            call(global_value("JSON"), "stringify", [prop(state, "checks")]),
          ),
        ),
        v("Comparison scope mismatch"),
      )
    })
    |> ignore
    let rows : V = @host.checked(() => {
      alternatives(
        proposal,
        obj([("state", state), ("log", obj([("head", parent)]))]),
      )
    })
    @host.checked(() => {
      require_value(
        then_value(
          then_value(
            then_value(call(global_value("Number"), "isInteger", [index]), () => {
              v(!truthy(v(!truthy(lookup(rows, index)))))
            }),
            () => v(same(v(type_name(reason)), v("string"))),
          ),
          () => v(scalar(reason, "length") <= 220.0),
        ),
        undef(),
      )
    })
    |> ignore
    let proposal_digest = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "digest"), [
        call(global_value("JSON"), "stringify", [proposal]),
      ])
    })
    @host.checked(() => {
      require_value(
        v(same(proposal_digest, prop(choice, "sha256"))),
        v("Proposal digest mismatch"),
      )
    })
    |> ignore
    let expected : V = prop(lookup(rows, index), "edits")
    @host.checked(() => {
      require_value(
        then_value(
          then_value(
            then_value(v(same(pos, prop(expected, "length"))), () => {
              v(same(prop(lookup(expected, v(0)), "id"), prop(choice, "id")))
            }),
            () => {
              call(expected, "every", [
                v(fn(edit : V, i : V) -> V {
                  return call(
                    call(global_value("Object"), "entries", [edit]),
                    "every",
                    [
                      v(fn(arg_0 : V) -> V {
                        let group_5146 : V = arg_0
                        let k : V = opt(group_5146, "0")
                        let v_value : V = opt(group_5146, "1")
                        return v(same(lookup(lookup(actions, i), k), v_value))
                      }),
                    ],
                  )
                }),
              ])
            },
          ),
          () => {
            call(call(actions, "slice", [combine(pos, v(1))]), "every", [
              v(fn(a : V) -> V {
                return then_value(
                  then_value(v(same(prop(a, "kind"), v("measure"))), () => {
                    v(same(prop(a, "purpose"), v("contact")))
                  }),
                  () => {
                    v(
                      !truthy(
                        call(prop(state, "checks"), "some", [
                          v(fn(c : V) -> V {
                            return then_value(
                              v(same(prop(c, "id"), prop(a, "id"))),
                              () => v(same(prop(c, "other"), prop(a, "other"))),
                            )
                          }),
                        ]),
                      ),
                    )
                  },
                )
              }),
            ])
          },
        ),
        v("Choice does not match the applied edit"),
      )
    })
    |> ignore
    @host.checked(() => {
      require_value(
        then_value(
          then_value(call(global_value("Array"), "isArray", [values]), () => {
            v(same(prop(values, "length"), combine(prop(rows, "length"), v(1))))
          }),
          () => {
            call(values, "every", [
              v(fn(row : V) -> V {
                return then_value(
                  then_value(call(global_value("Array"), "isArray", [row]), () => {
                    v(
                      same(
                        prop(row, "length"),
                        prop(prop(state, "checks"), "length"),
                      ),
                    )
                  }),
                  () => {
                    call(row, "every", [
                      v(fn(v_value : V) -> V {
                        return fallback(v(same(v_value, absent)), () => {
                          call(global_value("Number"), "isFinite", [v_value])
                        })
                      }),
                    ])
                  },
                )
              }),
            ])
          },
        ),
        v("Invalid comparison history"),
      )
    })
    |> ignore
    if truthy(scoped) {
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_0"), "validateRecord"), [
          state, choice,
        ])
      })
      |> ignore
    }
    undef()
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  is_choice.val = v(fn(a : V) -> V {
    return fallback(v(same(prop(a, "kind"), v("choice"))), () => {
      v(same(prop(a, "kind"), v("trialChoice")))
    })
  })
  k_group.val = v("moonmold.design-proposal.v2")
  axes.val = sequence([v("x"), v("y"), v("z")])
  obj([
    ("isChoice", is_choice.val),
    ("GROUP", k_group.val),
    ("alternatives", v(alternatives)),
    ("restrictGroup", v(restrict_group)),
    ("choiceLabel", v(choice_label)),
    ("validateChoice", v(validate_choice)),
  ])
}
