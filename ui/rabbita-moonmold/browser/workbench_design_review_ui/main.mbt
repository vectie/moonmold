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
  merge,
  sequence,
  entries,
  spread,
  fallback,
  coalesce,
  then_value,
  default_value,
  optional_method,
  scalar,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let pair : Ref[V] = Ref(undef())

///|
fn boundary(c : V) -> V {
  return if truthy(v(same(prop(c, "kind"), v("range")))) {
    if truthy(v(same(prop(c, "minimum"), prop(c, "maximum")))) {
      combine(
        v("= "),
        invoke(prop(prop(api_bindings, "dependency_4"), "number"), [
          prop(c, "minimum"),
        ]),
      )
    } else {
      combine(
        combine(
          invoke(prop(prop(api_bindings, "dependency_4"), "number"), [
            prop(c, "minimum"),
          ]),
          v(" – "),
        ),
        invoke(prop(prop(api_bindings, "dependency_4"), "number"), [
          prop(c, "maximum"),
        ]),
      )
    }
  } else {
    combine(
      v("≥ "),
      invoke(prop(prop(api_bindings, "dependency_4"), "number"), [
        prop(c, "minimum"),
      ]),
    )
  }
}

///|
fn preference(c : V) -> V {
  return if truthy(v(!@host.exists(prop(c, "preferred")))) {
    v("")
  } else {
    combine(
      combine(
        invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
          v(" · prefer "),
          v(" · 偏好 "),
        ]),
        invoke(prop(prop(api_bindings, "dependency_4"), "number"), [
          prop(c, "preferred"),
        ]),
      ),
      v(" mm"),
    )
  }
}

///|
let goal_text : Ref[V] = Ref(undef())

///|
fn summary(row : V) -> V {
  if truthy(v(!truthy(opt(row, "report")))) {
    return if truthy(opt(row, "error")) {
      combine(
        invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
          v("Incomplete · "),
          v("未完成 · "),
        ]),
        prop(row, "error"),
      )
    } else if truthy(opt(row, "deferred")) {
      invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
        v("Load detail to verify"),
        v("加载详细几何后核验"),
      ])
    } else {
      invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
        v("Measurement needed"),
        v("需要测量"),
      ])
    }
  }
  let group_1211 : V = prop(row, "report")
  let result_value : V = prop(group_1211, "result")
  let reused_from : V = prop(group_1211, "reused_from")
  let text : V = combine(
    invoke(prop(prop(api_bindings, "dependency_4"), "number"), [
      prop(result_value, "distance_mm"),
    ]),
    v(" mm"),
  )
  return combine(
    text,
    if truthy(reused_from) {
      invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
        v(" · reused"),
        v(" · 已复用"),
      ])
    } else {
      v("")
    },
  )
}

///|
fn outcome(parent : V, row : V, before : V) -> V {
  let group_1420 : V = row
  let check : V = prop(group_1420, "check")
  let report : V = prop(group_1420, "report")
  let block : V = invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
    parent,
    v("div"),
    undef(),
    v("d-result"),
  ])
  invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
    block,
    v("strong"),
    invoke(pair.val, [check]),
  ])
  |> ignore
  let from_value : V = if truthy(opt(before, "report")) {
    combine(
      invoke(prop(prop(api_bindings, "dependency_4"), "number"), [
        prop(prop(prop(before, "report"), "result"), "distance_mm"),
      ]),
      v(" → "),
    )
  } else {
    v("")
  }
  invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
    block,
    v("div"),
    combine(from_value, summary(row)),
  ])
  |> ignore
  if truthy(v(!truthy(report))) {
    put(prop(block, "dataset"), "state", v("unknown")) |> ignore
    return undef()
  }
  let group_1768 : V = report
  let r : V = prop(group_1768, "result")
  if truthy(prop(r, "planes")) {
    invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
      block,
      v("small"),
      combine(
        combine(call(prop(r, "axis"), "toUpperCase", []), v(" · ")),
        if truthy(v(same(prop(r, "basis"), v("nominal")))) {
          invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
            v("Declared planes"),
            v("名义平面"),
          ])
        } else {
          invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
            v("Box faces"),
            v("长方体表面"),
          ])
        },
      ),
    ])
    |> ignore
  } else if truthy(
      call(prop(report, "roles"), "some", [
        v(fn(role : V) -> V { return v(!same(role, v("model"))) }),
      ]),
    ) {
    invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
      block,
      v("small"),
      combine(
        invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
          v("Represented surfaces only · "),
          v("仅限所示表面 · "),
        ]),
        call(
          call(prop(report, "roles"), "map", [
            prop(prop(api_bindings, "dependency_4"), "fieldName"),
          ]),
          "join",
          [v(" / ")],
        ),
      ),
    ])
    |> ignore
  }
  if truthy(v(same(prop(check, "purpose"), v("clearance")))) {
    let group_2270 : V = invoke(
      prop(prop(api_bindings, "dependency_1"), "limits"),
      [check, prop(r, "distance_mm")],
    )
    let delta : V = prop(group_2270, "margin")
    let above : V = prop(group_2270, "above")
    let offset : V = prop(group_2270, "offset")
    invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
      block,
      v("div"),
      combine(
        combine(
          combine(
            combine(
              combine(
                invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
                  v("Target "),
                  v("目标 "),
                ]),
                boundary(check),
              ),
              v(" mm · "),
            ),
            if truthy(above) {
              invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
                v("over by "),
                v("超出 "),
              ])
            } else if truthy(v(number(delta) < 0.0)) {
              invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
                v("short by "),
                v("不足 "),
              ])
            } else {
              invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
                v("margin "),
                v("余量 "),
              ])
            },
          ),
          invoke(prop(prop(api_bindings, "dependency_4"), "number"), [
            call(global_value("Math"), "abs", [delta]),
          ]),
        ),
        v(" mm"),
      ),
    ])
    |> ignore
    if truthy(v(!same(offset, absent))) {
      invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
        block,
        v("div"),
        combine(
          combine(
            invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
              v("Deviation from preference · "),
              v("偏离偏好值 · "),
            ]),
            invoke(prop(prop(api_bindings, "dependency_4"), "number"), [offset]),
          ),
          v(" mm"),
        ),
      ])
      |> ignore
    }
    if truthy(v(number(delta) < 0.0)) {
      put(prop(block, "dataset"), "state", v("miss")) |> ignore
    }
  }
  if truthy(
      fallback(
        fallback(
          fallback(v(same(prop(r, "relation"), v("unknown"))), () => {
            v(same(prop(r, "relation"), v("coincident")))
          }),
          () => v(same(prop(r, "relation"), v("overlap"))),
        ),
        () => optional_method(prop(r, "relation"), "includes", [v("contains")]),
      ),
    ) {
    invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
      block,
      v("div"),
      combine(
        invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
          v("Solid relation · "),
          v("实体关系 · "),
        ]),
        invoke(prop(prop(api_bindings, "dependency_4"), "fieldName"), [
          prop(r, "relation"),
        ]),
      ),
    ])
    |> ignore
    put(
      prop(block, "dataset"),
      "state",
      coalesce(prop(prop(block, "dataset"), "state"), () => v("unknown")),
    )
    |> ignore
  }
  if truthy(v(same(prop(check, "purpose"), v("contact")))) {
    invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
      block,
      v("div"),
      invoke(prop(prop(api_bindings, "dependency_4"), "fieldName"), [
        prop(r, "finding"),
      ]),
    ])
    |> ignore
    if truthy(
        fallback(v(number(prop(r, "distance_mm")) > 0.0), () => {
          v(same(prop(r, "finding"), v("overlap")))
        }),
      ) {
      put(prop(block, "dataset"), "state", v("miss")) |> ignore
    }
  }
  if truthy(prop(report, "compared_at")) {
    invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
      block,
      v("small"),
      invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
        v("Verified comparison reused"),
        v("已核验并复用方案测量"),
      ]),
    ])
    |> ignore
  }
  if truthy(prop(report, "reused_from")) {
    invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
      block,
      v("small"),
      combine(
        invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
          v("Measured at "),
          v("测量版本 "),
        ]),
        call(prop(prop(report, "reused_from"), "revision"), "slice", [
          v(0),
          v(10),
        ]),
      ),
    ])
    |> ignore
  }
  undef()
}

///|
fn review_list(parent : V, doc : V, previous : V, arg_3 : V) -> V {
  let targets : V = default_value(arg_3, () => {
    prop(prop(doc, "state"), "checks")
  })
  if truthy(v(!truthy(prop(targets, "length")))) {
    return undef()
  }
  invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
    parent,
    v("h3"),
    if truthy(previous) {
      invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
        v("Effect on checks"),
        v("对检查的影响"),
      ])
    } else {
      invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
        v("Current checks"),
        v("当前检查"),
      ])
    },
  ])
  |> ignore
  for c in entries(targets) {
    outcome(
      parent,
      coalesce(
        invoke(prop(prop(api_bindings, "dependency_3"), "entryFor"), [doc, c]),
        () => obj([("check", c)]),
      ),
      then_value(previous, () => {
        invoke(prop(prop(api_bindings, "dependency_3"), "entryFor"), [
          previous, c,
        ])
      }),
    )
    |> ignore
    if truthy(
        invoke(prop(prop(api_bindings, "dependency_3"), "reverseGoal"), [
          prop(doc, "state"),
          c,
        ]),
      ) {
      invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
        parent,
        v("p"),
        invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
          v("Two goals for this pair. Resolve them in Inspect."),
          v("此配对有两个目标，请在检查中确认保留项。"),
        ]),
      ])
      |> ignore
    }
  }
  undef()
}

///|
fn action_list(block : V, doc : V, next : V) -> V {
  for
    a in entries(
      prop(call(prop(prop(next, "log"), "changes"), "at", [v(-1.0)]), "actions"),
    ) {
    let instance : V = invoke(
      prop(prop(api_bindings, "dependency_2"), "occurrence"),
      [prop(doc, "state"), prop(a, "id")],
    )
    let def : V = call(
      invoke(prop(prop(api_bindings, "dependency_2"), "definitions"), [
        prop(doc, "state"),
      ]),
      "get",
      [prop(instance, "part")],
    )
    let prefix : V = combine(
      combine(combine(prop(instance, "part"), v(" · ")), prop(a, "id")),
      v(" · "),
    )
    let mut text : V = undef()
    let variant_code = prop(a, "kind")
    if same(variant_code, v("measure")) {
      ({
        text = invoke(goal_text.val, [a])
        text
      })
      |> ignore
    } else if same(variant_code, v("role")) {
      ({
        text = invoke(prop(prop(api_bindings, "dependency_4"), "fieldName"), [
          prop(a, "value"),
        ])
        text
      })
      |> ignore
    } else if same(variant_code, v("datum")) {
      ({
        text = combine(
          combine(
            combine(
              combine(
                combine(
                  combine(prop(a, "name"), v(" · ")),
                  call(prop(a, "axis"), "toUpperCase", []),
                ),
                v(" = "),
              ),
              prop(a, "level"),
            ),
            v(" mm · "),
          ),
          call(prop(a, "extent"), "join", [v(", ")]),
        )
        text
      })
      |> ignore
    } else if same(variant_code, v("variant")) {
      ({
        text = combine(
          invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
            v("One unit → "),
            v("分配一件至 "),
          ]),
          prop(a, "value"),
        )
        text
      })
      |> ignore
    } else if same(variant_code, v("feature")) {
      ({
        text = combine(
          combine(
            invoke(prop(prop(api_bindings, "dependency_4"), "fieldName"), [
              prop(
                lookup(
                  invoke(
                    prop(prop(api_bindings, "dependency_2"), "parameters"),
                    [prop(doc, "state"), def],
                  ),
                  prop(a, "field"),
                ),
                "label",
              ),
            ]),
            v(" → "),
          ),
          fallback(prop(a, "value"), () => {
            invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
              v("Remove name"),
              v("移除名称"),
            ])
          }),
        )
        text
      })
      |> ignore
    } else if same(variant_code, v("choice")) {
      ({
        text = invoke(prop(prop(api_bindings, "dependency_0"), "choiceLabel"), [
          a,
        ])
        text
      })
      |> ignore
    } else if same(variant_code, v("decision")) {
      ({
        text = prop(a, "value")
        text
      })
      |> ignore
    } else {
      let p : V = if truthy(v(same(prop(a, "kind"), v("parameter")))) {
        lookup(
          invoke(prop(prop(api_bindings, "dependency_2"), "parameters"), [
            prop(doc, "state"),
            def,
          ]),
          prop(a, "field"),
        )
      } else {
        absent
      }
      let alias_value : V = then_value(p, () => {
        call(prop(prop(next, "state"), "features"), "find", [
          v(fn(f : V) -> V {
            return then_value(
              v(
                same(
                  prop(f, "part"),
                  prop(
                    invoke(
                      prop(prop(api_bindings, "dependency_2"), "occurrence"),
                      [prop(next, "state"), prop(a, "id")],
                    ),
                    "part",
                  ),
                ),
              ),
              () => v(same(prop(f, "field"), prop(a, "field"))),
            )
          }),
        ])
      })
      let label : V = if truthy(alias_value) {
        combine(
          combine(
            combine(prop(alias_value, "name"), v(" (")),
            prop(alias_value, "unit"),
          ),
          v(")"),
        )
      } else {
        invoke(prop(prop(api_bindings, "dependency_4"), "fieldName"), [
          coalesce(opt(p, "label"), () => {
            if truthy(v(same(prop(a, "kind"), v("move")))) {
              combine(call(prop(a, "field"), "toUpperCase", []), v(" (mm)"))
            } else {
              prop(a, "field")
            }
          }),
        ])
      }
      let from_value : V = coalesce(opt(p, "value"), () => {
        if truthy(v(same(prop(a, "kind"), v("move")))) {
          lookup(prop(prop(instance, "frame"), "origin"), prop(a, "field"))
        } else {
          lookup(def, prop(a, "field"))
        }
      })
      ({
        text = combine(
          combine(combine(combine(label, v(" · ")), from_value), v(" → ")),
          prop(a, "value"),
        )
        text
      })
      |> ignore
    }
    invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
      block,
      v("p"),
      if truthy(v(same(prop(a, "kind"), v("measure")))) {
        text
      } else {
        combine(prefix, text)
      },
    ])
    |> ignore
  }
  undef()
}

///|
fn coverage_panel(parent : V, draft : V, preview : V) -> V {
  let group_6157 : V = prop(draft, "coverage")
  let uncovered : V = prop(group_6157, "uncovered")
  let hints : V = prop(group_6157, "hints")
  let limited : V = prop(group_6157, "limited")
  if truthy(
      then_value(
        then_value(v(!truthy(prop(uncovered, "length"))), () => {
          v(!truthy(prop(hints, "length")))
        }),
        () => v(!truthy(limited)),
      ),
    ) {
    return undef()
  }
  let box : V = invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
    parent,
    v("div"),
    undef(),
    v("d-result"),
  ])
  put(prop(box, "dataset"), "state", v("unknown")) |> ignore
  if truthy(prop(uncovered, "length")) {
    invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
      box,
      v("div"),
      combine(
        combine(
          invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
            v("No saved checks for "),
            v("以下实例没有已保存检查："),
          ]),
          call(call(uncovered, "slice", [v(0), v(6)]), "join", [v(", ")]),
        ),
        if truthy(v(scalar(uncovered, "length") > 6.0)) {
          v("…")
        } else {
          v("")
        },
      ),
    ])
    |> ignore
  }
  if truthy(limited) {
    invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
      box,
      v("p"),
      invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
        v("Partial neighbourhood scan."),
        v("仅列出部分邻近关系。"),
      ]),
    ])
    |> ignore
  }
  if truthy(v(!truthy(prop(hints, "length")))) {
    return undef()
  }
  let list : V = invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
    box,
    v("details"),
  ])
  invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
    list,
    v("summary"),
    combine(
      combine(
        invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
          v("Unchecked neighbours"),
          v("未检查的邻近关系"),
        ]),
        v(" · "),
      ),
      prop(hints, "length"),
    ),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
    list,
    v("p"),
    invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
      v(
        "Bounds only. Add a contact check to this edit to compare detailed surfaces.",
      ),
      v(
        "仅依据包围盒。将预期接触加入本次修改，可比较详细表面。",
      ),
    ]),
  ])
  |> ignore
  let actions : V = prop(
    call(prop(prop(prop(draft, "next"), "log"), "changes"), "at", [v(-1.0)]),
    "actions",
  )
  for element_7068 in entries(hints) {
    let group_7068 : V = element_7068
    let id : V = prop(group_7068, "id")
    let other : V = prop(group_7068, "other")
    let was : V = prop(group_7068, "was")
    let now : V = prop(group_7068, "now")
    let title : V = invoke(pair.val, [obj([("id", id), ("other", other)])])
    invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
      list,
      v("div"),
      combine(
        combine(title, v(" · ")),
        if truthy(then_value(was, () => now)) {
          invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
            v("before and after"),
            v("修改前后"),
          ])
        } else if truthy(was) {
          invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
            v("before only"),
            v("仅修改前"),
          ])
        } else {
          invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
            v("after only"),
            v("仅修改后"),
          ])
        },
      ),
    ])
    |> ignore
    if truthy(
        then_value(v(scalar(actions, "length") < 24.0), () => {
          v(scalar(prop(draft, "before"), "length") < 3.0)
        }),
      ) {
      let b : V = invoke(prop(prop(api_bindings, "dependency_4"), "button"), [
        list,
        invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
          v("Track intended contact"),
          v("跟踪预期接触"),
        ]),
        v(fn() -> V {
          return invoke(preview, [
            sequence(
              spread([
                v(call(global_value("Array"), "from", [actions])),
                sequence([
                  obj([
                    ("kind", v("measure")),
                    ("id", id),
                    ("other", other),
                    ("purpose", v("contact")),
                    ("minimum", v(0)),
                  ]),
                ]),
              ]).cast(),
            ),
          ])
        }),
      ])
      call(b, "setAttribute", [
        v("aria-label"),
        combine(combine(prop(b, "textContent"), v(" · ")), title),
      ])
      |> ignore
    }
  }
  if truthy(
      fallback(v(scalar(actions, "length") >= 24.0), () => {
        v(scalar(prop(draft, "before"), "length") >= 3.0)
      }),
    ) {
    invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
      list,
      v("p"),
      invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
        v("Use Inspect for more pairs."),
        v("请在检查中添加其他配对。"),
      ]),
    ])
    |> ignore
  }
  undef()
}

///|
fn trial_panel(parent : V, rows : V) -> V {
  let supported : V = call(rows, "filter", [
    v(fn(x : V) -> V {
      return then_value(prop(x, "span"), () => prop(x, "report"))
    }),
  ])
  if truthy(v(!truthy(prop(supported, "length")))) {
    return undef()
  }
  let box : V = invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
    parent,
    v("details"),
  ])
  invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
    box,
    v("summary"),
    invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
      v("Test independent offsets"),
      v("测试独立偏移"),
    ]),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
    box,
    v("p"),
    invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
      v(
        "Each box shifts both ways on its separating axis. Four digital trials per pair. No change to the model.",
      ),
      v(
        "两个长方体分别沿分离轴正负移动，每对四组数字试验。不会修改模型。",
      ),
    ]),
  ])
  |> ignore
  let shift : V = invoke(prop(prop(api_bindings, "dependency_4"), "field"), [
    box,
    invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
      v("Offset per part · ±mm"),
      v("每件偏移 · ±mm"),
    ]),
    v(""),
  ])
  put(shift, "min", v(0)) |> ignore
  put(shift, "max", v(10000)) |> ignore
  let results : V = invoke(
    prop(prop(api_bindings, "dependency_4"), "element"),
    [box, v("div")],
  )
  put(
    shift,
    "oninput",
    v(fn() -> V {
      call(results, "replaceChildren", []) |> ignore
      call(shift, "setCustomValidity", [v("")]) |> ignore
      undef()
    }),
  )
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_4"), "button"), [
    box,
    invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
      v("Run trials"),
      v("运行试验"),
    ]),
    v(fn() -> V {
      call(results, "replaceChildren", []) |> ignore
      if truthy(v(number(prop(shift, "valueAsNumber")) <= 0.0)) {
        call(shift, "setCustomValidity", [
          invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
            v("Enter a positive offset."),
            v("请输入正偏移量。"),
          ]),
        ])
        |> ignore
      }
      if truthy(v(!truthy(call(shift, "reportValidity", [])))) {
        return undef()
      }
      for element_8831 in entries(supported) {
        let group_8831 : V = element_8831
        let check : V = prop(group_8831, "check")
        let span : V = prop(group_8831, "span")
        let title : V = prop(group_8831, "title")
        let cases : V = invoke(
          prop(prop(api_bindings, "dependency_1"), "study"),
          [span, check, prop(shift, "valueAsNumber")],
        )
        invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
          results,
          v("p"),
          combine(
            combine(
              combine(
                combine(
                  combine(
                    combine(
                      if truthy(title) {
                        combine(title, v(" · "))
                      } else {
                        v("")
                      },
                      invoke(pair.val, [check]),
                    ),
                    v(" · "),
                  ),
                  call(prop(span, "axis"), "toUpperCase", []),
                ),
                v(" · "),
              ),
              boundary(check),
            ),
            v(" mm"),
          ),
        ])
        |> ignore
        for t in entries(cases) {
          let line : V = invoke(
            prop(prop(api_bindings, "dependency_4"), "element"),
            [results, v("div"), undef(), v("d-comparison")],
          )
          invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
            line,
            v("span"),
            combine(
              combine(
                invoke(prop(prop(api_bindings, "dependency_4"), "number"), [
                  prop(t, "a"),
                ]),
                v(" / "),
              ),
              invoke(prop(prop(api_bindings, "dependency_4"), "number"), [
                prop(t, "b"),
              ]),
            ),
          ])
          |> ignore
          invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
            line,
            v("strong"),
            if truthy(v(same(prop(t, "gap"), absent))) {
              invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
                v("Unresolved"),
                v("未判定"),
              ])
            } else {
              combine(
                combine(
                  invoke(prop(prop(api_bindings, "dependency_4"), "number"), [
                    prop(t, "gap"),
                  ]),
                  v(" mm"),
                ),
                if truthy(v(number(prop(t, "margin")) < 0.0)) {
                  invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
                    v(" · outside"),
                    v(" · 越界"),
                  ])
                } else {
                  v("")
                },
              )
            },
          ])
          |> ignore
          if truthy(
              fallback(v(same(prop(t, "gap"), absent)), () => {
                v(number(prop(t, "margin")) < 0.0)
              }),
            ) {
            call(prop(line, "classList"), "add", [v("d-warning")]) |> ignore
          }
        }
      }
      undef()
    }),
  ])
  |> ignore
  call(box, "append", [results]) |> ignore
  undef()
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  pair.val = v(fn(c : V) -> V {
    return if truthy(prop(c, "name")) {
      combine(
        combine(
          combine(combine(prop(c, "name"), v(" · ")), prop(c, "id")),
          v(" → "),
        ),
        prop(c, "other"),
      )
    } else {
      combine(combine(prop(c, "id"), v(" ↔ ")), prop(c, "other"))
    }
  })
  goal_text.val = v(fn(c : V) -> V {
    return combine(
      combine(
        combine(invoke(pair.val, [c]), v(" · ")),
        if truthy(v(same(prop(c, "kind"), v("range")))) {
          invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
            v("Range"),
            v("区间"),
          ])
        } else {
          invoke(prop(prop(api_bindings, "dependency_4"), "fieldName"), [
            prop(c, "purpose"),
          ])
        },
      ),
      if truthy(v(same(prop(c, "purpose"), v("clearance")))) {
        combine(combine(combine(v(" "), boundary(c)), v(" mm")), preference(c))
      } else {
        v("")
      },
    )
  })
  obj([
    ("pair", pair.val),
    ("boundary", v(boundary)),
    ("preference", v(preference)),
    ("goalText", goal_text.val),
    ("summary", v(summary)),
    ("outcome", v(outcome)),
    ("reviewList", v(review_list)),
    ("actionList", v(action_list)),
    ("coveragePanel", v(coverage_panel)),
    ("trialPanel", v(trial_panel)),
  ])
}
