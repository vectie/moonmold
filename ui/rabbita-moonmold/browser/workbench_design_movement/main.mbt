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
  lookup,
  truthy,
  number,
  same,
  obj,
  merge,
  sequence,
  then_value,
  optional_method,
}

///|
let api_bindings : V = obj([])

///|
let k_scoped : Ref[V] = Ref(undef())

///|
fn movement(arg_0 : V, movable : V, shift : V, mode : V) -> V {
  let group_250 : V = arg_0
  let id : V = prop(group_250, "id")
  let middle : V = prop(group_250, "middle")
  let other : V = prop(group_250, "other")
  let axis : V = prop(group_250, "axis")
  return obj([
    ("id", id),
    ("middle", middle),
    ("other", other),
    ("axis", axis),
    ("movable", movable),
    ("shift", shift),
    ("mode", mode),
  ])
}

///|
fn validate_scope(state : V, scope : V) -> V {
  invoke(prop(prop(api_bindings, "dependency_0"), "keys"), [
    scope,
    sequence([
      v("id"),
      v("middle"),
      v("other"),
      v("axis"),
      v("movable"),
      v("shift"),
      v("mode"),
    ]),
  ])
  |> ignore
  let group_497 : V = scope
  let id : V = prop(group_497, "id")
  let other : V = prop(group_497, "other")
  let middle : V = prop(group_497, "middle")
  let movable : V = prop(group_497, "movable")
  let mode : V = prop(group_497, "mode")
  let shift : V = prop(group_497, "shift")
  let rule : V = call(prop(state, "balances"), "find", [
    v(fn(r : V) -> V {
      return v(
        same(
          invoke(prop(prop(api_bindings, "dependency_0"), "balanceKey"), [r]),
          invoke(prop(prop(api_bindings, "dependency_0"), "balanceKey"), [scope]),
        ),
      )
    }),
  ])
  invoke(prop(prop(api_bindings, "dependency_0"), "expect"), [
    then_value(
      then_value(rule, () => {
        call(
          invoke(prop(prop(api_bindings, "dependency_1"), "participants"), [
            rule,
          ]),
          "every",
          [
            v(fn(k : V, i : V) -> V {
              return v(
                same(
                  k,
                  lookup(
                    invoke(
                      prop(prop(api_bindings, "dependency_1"), "participants"),
                      [scope],
                    ),
                    i,
                  ),
                ),
              )
            }),
          ],
        )
      }),
      () => v(same(prop(scope, "axis"), prop(rule, "axis"))),
    ),
    v("Missing relationship"),
  ])
  |> ignore
  let group_799 : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "dependencies"),
    [state, rule],
  )
  let span : V = opt(group_799, "0")
  let left : V = opt(group_799, "1")
  let right : V = opt(group_799, "2")
  invoke(prop(prop(api_bindings, "dependency_0"), "expect"), [
    then_value(then_value(v(same(opt(span, "kind"), v("range"))), () => left), () =>
      right),
    v("Restore the range and both side checks"),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "expect"), [
    call(
      sequence([
        sequence([id, other]),
        sequence([id]),
        sequence([other]),
        sequence([middle]),
      ]),
      "some",
      [
        v(fn(list : V) -> V {
          return v(
            same(
              call(global_value("JSON"), "stringify", [list]),
              call(global_value("JSON"), "stringify", [movable]),
            ),
          )
        }),
      ],
    ),
    v("Invalid movable occurrences"),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "expect"), [
    then_value(
      call(sequence([v("linked"), v("independent")]), "includes", [mode]),
      () => {
        v(
          number(
            invoke(prop(prop(api_bindings, "dependency_2"), "ticks"), [shift]),
          ) >=
          0.0,
        )
      },
    ),
    v("Invalid digital trial"),
  ])
  |> ignore
  return rule
}

///|
fn permitted(scope : V, a : V) -> V {
  return then_value(
    then_value(v(same(prop(a, "kind"), v("move"))), () => {
      call(prop(scope, "movable"), "includes", [prop(a, "id")])
    }),
    () => v(same(prop(a, "field"), prop(scope, "axis"))),
  )
}

///|
fn active_balance(doc : V, scope : V) -> V {
  let row : V = optional_method(prop(doc, "balances"), "find", [
    v(fn(b : V) -> V {
      return v(
        same(
          invoke(prop(prop(api_bindings, "dependency_0"), "balanceKey"), [
            prop(b, "rule"),
          ]),
          invoke(prop(prop(api_bindings, "dependency_0"), "balanceKey"), [scope]),
        ),
      )
    }),
  ])
  invoke(prop(prop(api_bindings, "dependency_0"), "expect"), [
    then_value(row, () => v(!truthy(prop(row, "problem")))),
    v("Recheck the three measured faces first"),
  ])
  |> ignore
  return row
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  k_scoped.val = v("moonmold.design-proposal.v3")
  obj([
    ("SCOPED", k_scoped.val),
    ("movement", v(movement)),
    ("validateScope", v(validate_scope)),
    ("permitted", v(permitted)),
    ("activeBalance", v(active_balance)),
  ])
}
