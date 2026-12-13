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
  number,
  same,
  combine,
  obj,
  without,
  merge,
  sequence,
  entries,
  spread,
  coalesce,
  then_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
fn unavailable(code : V) -> V {
  return lookup(
    obj([
      (
        "ambiguous",
        invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
          v("Resolve duplicate pair goals in Saved checks."),
          v("请在已保存检查中解决重复的配对目标。"),
        ]),
      ),
      (
        "missing",
        invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
          v("Restore the span requirement and both side checks."),
          v("请恢复跨度要求和两侧检查。"),
        ]),
      ),
      (
        "detail",
        invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
          v("Recheck with detailed geometry."),
          v("请载入详细几何并复查。"),
        ]),
      ),
      (
        "coverage",
        invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
          v("The three faces need a common overlap."),
          v("三个端面需要有共同的重叠区域。"),
        ]),
      ),
      (
        "order",
        invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
          v("The middle must fit between the supports in axis order."),
          v("中间件须沿轴向位于两支撑之间。"),
        ]),
      ),
      (
        "roles",
        invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
          v("Use two models and a model or envelope between them."),
          v("请使用两件完整模型，中间可选模型或占位体。"),
        ]),
      ),
      (
        "boxes",
        invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
          v("Requires three verified axis-aligned boxes."),
          v("需要三个已验证的轴对齐长方体。"),
        ]),
      ),
      (
        "precision",
        invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
          v("Coordinates exceed the supported precision."),
          v("坐标超出支持的精度。"),
        ]),
      ),
      (
        "evidence",
        invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
          v("Recheck all three surface measurements."),
          v("请复查三组表面距离。"),
        ]),
      ),
    ]),
    code,
  )
}

///|
fn target(rule : V) -> V {
  return if truthy(v(same(prop(rule, "tolerance"), absent))) {
    invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
      v("Prefer equal gaps"),
      v("优先等距"),
    ])
  } else {
    combine(
      combine(
        invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
          v("Difference ≤ "),
          v("两侧差值 ≤ "),
        ]),
        prop(rule, "tolerance"),
      ),
      v(" mm"),
    )
  }
}

///|
fn balance_summary(parent : V, b : V) -> V {
  let group_1457 : V = b
  let rule : V = prop(group_1457, "rule")
  invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
    parent,
    v("h3"),
    combine(
      combine(
        combine(
          combine(
            invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
              v("Balance"),
              v("居中关系"),
            ]),
            v(" · "),
          ),
          call(prop(rule, "axis"), "toUpperCase", []),
        ),
        v(" · "),
      ),
      call(
        invoke(prop(prop(api_bindings, "dependency_1"), "participants"), [rule]),
        "join",
        [v(" → ")],
      ),
    ),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
    parent,
    v("p"),
    target(rule),
  ])
  |> ignore
  if truthy(prop(b, "problem")) {
    invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
      parent,
      v("p"),
      combine(
        invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
          v("Unresolved · "),
          v("未判定 · "),
        ]),
        unavailable(prop(b, "problem")),
      ),
    ])
    |> ignore
    return undef()
  }
  let status : V = obj([
    (
      "within",
      invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
        v("Met"),
        v("满足"),
      ]),
    ),
    (
      "outside",
      invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
        v("Outside limit"),
        v("超出限制"),
      ]),
    ),
    (
      "preference",
      invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
        v("Preference"),
        v("偏好"),
      ]),
    ),
  ])
  invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
    parent,
    v("p"),
    combine(
      combine(
        combine(
          combine(
            combine(
              combine(
                combine(
                  combine(lookup(status, prop(b, "status")), v(" · ")),
                  prop(b, "left"),
                ),
                v(" / "),
              ),
              prop(b, "right"),
            ),
            v(" mm · "),
          ),
          invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
            v("difference "),
            v("差值 "),
          ]),
        ),
        prop(b, "difference"),
      ),
      v(" mm"),
    ),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
    parent,
    v("p"),
    combine(
      combine(
        combine(
          combine(
            combine(
              invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
                v("Center offset"),
                v("中心偏移"),
              ]),
              v(" · "),
            ),
            if truthy(v(number(prop(b, "offset")) > 0.0)) {
              v("+")
            } else {
              v("")
            },
          ),
          prop(b, "offset"),
        ),
        v(" mm · "),
      ),
      invoke(prop(prop(api_bindings, "dependency_4"), "fieldName"), [
        prop(lookup(prop(b, "bindings"), v(1)), "role"),
      ]),
    ),
  ])
  |> ignore
  let more : V = invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
    parent,
    v("details"),
  ])
  invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
    more,
    v("summary"),
    invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
      v("Opposing faces & overlap"),
      v("相对端面与重叠范围"),
    ]),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
    more,
    v("p"),
    call(
      call(prop(b, "bindings"), "map", [
        v(fn(arg_0 : V, i : V) -> V {
          let group_2517 : V = arg_0
          let part : V = prop(group_2517, "part")
          let id : V = prop(group_2517, "id")
          let role : V = prop(group_2517, "role")
          return combine(
            combine(
              combine(
                combine(
                  combine(combine(combine(part, v(" · ")), id), v(" (")),
                  invoke(
                    prop(prop(api_bindings, "dependency_4"), "fieldName"),
                    [role],
                  ),
                ),
                v(") "),
              ),
              lookup(sequence([v("+"), v("−/+"), v("−")]), i),
            ),
            call(prop(rule, "axis"), "toUpperCase", []),
          )
        }),
      ]),
      "join",
      [v(" → ")],
    ),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
    more,
    v("p"),
    combine(
      call(
        call(
          invoke(prop(prop(api_bindings, "dependency_3"), "planeAxes"), [
            prop(rule, "axis"),
          ]),
          "map",
          [
            v(fn(a : V, i : V) -> V {
              return combine(
                combine(
                  combine(
                    combine(call(a, "toUpperCase", []), v(" ")),
                    lookup(prop(b, "footprint"), i),
                  ),
                  v(" … "),
                ),
                lookup(prop(b, "footprint"), combine(i, v(2))),
              )
            }),
          ],
        ),
        "join",
        [v(" · ")],
      ),
      v(" mm"),
    ),
  ])
  |> ignore
  undef()
}

///|
fn goal_control(parent : V, rule : V, apply_value : V, label : V) -> V {
  let mode : V = invoke(prop(prop(api_bindings, "dependency_4"), "select"), [
    parent,
    invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
      v("Balance goal"),
      v("居中目标"),
    ]),
    sequence([
      sequence([
        v("prefer"),
        invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
          v("Prefer equal gaps"),
          v("优先等距"),
        ]),
      ]),
      sequence([
        v("exact"),
        invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
          v("Require equal gaps"),
          v("要求等距"),
        ]),
      ]),
      sequence([
        v("bound"),
        invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
          v("Limit difference"),
          v("限制差值"),
        ]),
      ]),
    ]),
  ])
  let amount : V = invoke(prop(prop(api_bindings, "dependency_4"), "field"), [
    parent,
    invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
      v("Maximum difference · mm"),
      v("最大差值 · mm"),
    ]),
    coalesce(prop(rule, "tolerance"), () => v(0)),
  ])
  put(amount, "min", v(0)) |> ignore
  put(
    mode,
    "value",
    if truthy(v(same(prop(rule, "tolerance"), absent))) {
      v("prefer")
    } else if truthy(prop(rule, "tolerance")) {
      v("bound")
    } else {
      v("exact")
    },
  )
  |> ignore
  put(
    mode,
    "onchange",
    v(fn() -> V {
      return put(
        prop(amount, "parentElement"),
        "hidden",
        v(!same(prop(mode, "value"), v("bound"))),
      )
    }),
  )
  |> ignore
  call(mode, "onchange", []) |> ignore
  return invoke(prop(prop(api_bindings, "dependency_4"), "button"), [
    parent,
    label,
    v(fn() -> V {
      if truthy(
          then_value(v(same(prop(mode, "value"), v("bound"))), () => {
            v(!truthy(call(amount, "reportValidity", [])))
          }),
        ) {
        return undef()
      }
      invoke(apply_value, [
        merge([
          obj([]),
          rule,
          obj([
            (
              "tolerance",
              if truthy(v(same(prop(mode, "value"), v("prefer")))) {
                absent
              } else if truthy(v(same(prop(mode, "value"), v("exact")))) {
                v(0)
              } else {
                prop(amount, "valueAsNumber")
              },
            ),
          ]),
        ]),
      ])
      |> ignore
      undef()
    }),
  ])
}

///|
fn offer_balance(parent : V, doc : V, c : V, span : V, measure : V) -> V {
  if truthy(v(!truthy(span))) {
    return undef()
  }
  let group_3937 : V = if truthy(v(number(prop(span, "sign")) > 0.0)) {
    sequence([prop(c, "id"), prop(c, "other")])
  } else {
    sequence([prop(c, "other"), prop(c, "id")])
  }
  let id : V = opt(group_3937, "0")
  let other : V = opt(group_3937, "1")
  let available : V = call(prop(prop(doc, "state"), "ids"), "filter", [
    v(fn(key : V) -> V {
      return then_value(
        then_value(then_value(v(!same(key, id)), () => v(!same(key, other))), () => {
          call(sequence([v("model"), v("envelope")]), "includes", [
            invoke(prop(prop(api_bindings, "dependency_3"), "role"), [
              prop(doc, "state"),
              key,
            ]),
          ])
        }),
        () => {
          v(
            !truthy(
              call(prop(prop(doc, "state"), "balances"), "some", [
                v(fn(b : V) -> V {
                  return then_value(
                    then_value(
                      then_value(v(same(prop(b, "id"), id)), () => {
                        v(same(prop(b, "other"), other))
                      }),
                      () => v(same(prop(b, "middle"), key)),
                    ),
                    () => v(same(prop(b, "axis"), prop(span, "axis"))),
                  )
                }),
              ]),
            ),
          )
        },
      )
    }),
  ])
  if truthy(v(!truthy(prop(available, "length")))) {
    return undef()
  }
  let box : V = invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
    parent,
    v("details"),
  ])
  invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
    box,
    v("summary"),
    combine(
      combine(
        invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
          v("Compare side gaps"),
          v("比较两侧间距"),
        ]),
        v(" · "),
      ),
      call(prop(span, "axis"), "toUpperCase", []),
    ),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
    box,
    v("p"),
    invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
      v(
        "Choose a box between these supports. Missing side checks will be saved as observations.",
      ),
      v(
        "选择两支撑之间的长方体。缺少的侧面检查将保存为观察值。",
      ),
    ]),
  ])
  |> ignore
  let middle : V = invoke(prop(prop(api_bindings, "dependency_4"), "select"), [
    box,
    invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
      v("Middle instance"),
      v("中间实例"),
    ]),
    sequence(
      spread([
        sequence([
          sequence([
            v(""),
            invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
              v("Choose…"),
              v("请选择…"),
            ]),
          ]),
        ]),
        v(
          call(global_value("Array"), "from", [
            call(available, "map", [
              v(fn(key : V) -> V {
                return sequence([
                  key,
                  combine(
                    combine(
                      combine(
                        combine(
                          prop(
                            invoke(
                              prop(
                                prop(api_bindings, "dependency_2"),
                                "occurrence",
                              ),
                              [prop(doc, "state"), key],
                            ),
                            "part",
                          ),
                          v(" · "),
                        ),
                        key,
                      ),
                      v(" · "),
                    ),
                    invoke(
                      prop(prop(api_bindings, "dependency_4"), "fieldName"),
                      [
                        invoke(
                          prop(prop(api_bindings, "dependency_3"), "role"),
                          [prop(doc, "state"), key],
                        ),
                      ],
                    ),
                  ),
                ])
              }),
            ]),
          ]),
        ),
      ]).cast(),
    ),
  ])
  let add : V = goal_control(
    box,
    obj([
      ("kind", v("balance")),
      ("id", id),
      ("other", other),
      ("axis", prop(span, "axis")),
      ("tolerance", absent),
    ]),
    v(fn(r : V) -> V {
      return invoke(measure, [
        merge([obj([]), r, obj([("middle", prop(middle, "value"))])]),
      ])
    }),
    invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
      v("Track balance"),
      v("保存居中关系"),
    ]),
  )
  put(add, "disabled", v(true)) |> ignore
  put(
    middle,
    "onchange",
    v(fn() -> V {
      return put(add, "disabled", v(!truthy(prop(middle, "value"))))
    }),
  )
  |> ignore
  undef()
}

///|
fn saved_balances(panel : V, doc : V, measure : V, compare : V) -> V {
  for b in entries(coalesce(prop(doc, "balances"), () => sequence([]))) {
    let box : V = invoke(prop(prop(api_bindings, "dependency_4"), "section"), [
      panel,
    ])
    balance_summary(box, b) |> ignore
    invoke(prop(prop(api_bindings, "dependency_0"), "planningControls"), [
      box, doc, b, compare,
    ])
    |> ignore
    let edit : V = invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
      box,
      v("details"),
    ])
    invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
      edit,
      v("summary"),
      invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
        v("Edit or recheck balance"),
        v("编辑或复查居中关系"),
      ]),
    ])
    |> ignore
    goal_control(
      edit,
      prop(b, "rule"),
      v(fn(r : V) -> V { return invoke(measure, [r]) }),
      invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
        v("Save & check all three pairs"),
        v("保存并检查三组距离"),
      ]),
    )
    |> ignore
    let group_5752 : V = prop(b, "rule")
    let _tolerance : V = prop(group_5752, "tolerance")
    let identity : V = without(group_5752, ["tolerance"])
    invoke(prop(prop(api_bindings, "dependency_4"), "button"), [
      edit,
      invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
        v("Remove balance only"),
        v("仅移除居中关系"),
      ]),
      v(fn() -> V {
        return invoke(measure, [
          merge([obj([]), identity, obj([("kind", v("removeBalance"))])]),
        ])
      }),
    ])
    |> ignore
  }
  undef()
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([
    ("balanceSummary", v(balance_summary)),
    ("offerBalance", v(offer_balance)),
    ("savedBalances", v(saved_balances)),
  ])
}
