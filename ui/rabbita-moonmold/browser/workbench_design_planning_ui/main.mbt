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
  wait,
  promise,
  wrap_exception,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let modes : Ref[V] = Ref(undef())

///|
fn assumptions(box : V, s : V) -> V {
  let fixed : V = call(
    invoke(prop(prop(api_bindings, "dependency_1"), "participants"), [s]),
    "filter",
    [
      v(fn(id : V) -> V {
        return v(!truthy(call(prop(s, "movable"), "includes", [id])))
      }),
    ],
  )
  invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
    box,
    v("p"),
    combine(
      combine(
        combine(
          combine(
            combine(
              combine(call(prop(s, "axis"), "toUpperCase", []), v(" · ")),
              invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
                v("Movable "),
                v("可移动 "),
              ]),
            ),
            call(prop(s, "movable"), "join", [v(", ")]),
          ),
          v(" · "),
        ),
        invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
          v("Fixed "),
          v("固定 "),
        ]),
      ),
      call(fixed, "join", [v(", ")]),
    ),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
    box,
    v("p"),
    combine(
      combine(
        combine(
          combine(
            combine(
              combine(
                combine(
                  combine(
                    combine(
                      combine(
                        combine(
                          invoke(
                            prop(prop(api_bindings, "dependency_0"), "local"),
                            [v("Digital trial"), v("数字试验")],
                          ),
                          v(" · "),
                        ),
                        prop(s, "id"),
                      ),
                      v(" / "),
                    ),
                    prop(s, "other"),
                  ),
                  v(" ±"),
                ),
                prop(s, "shift"),
              ),
              v(" mm · "),
            ),
            lookup(
              call(invoke(modes.val, []), "find", [
                v(fn(arg_0 : V) -> V {
                  let group_925 : V = arg_0
                  let v_value : V = opt(group_925, "0")
                  return v(same(v_value, prop(s, "mode")))
                }),
              ]),
              v(1),
            ),
          ),
          v(" · "),
        ),
        prop(s, "middle"),
      ),
      invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
        v(" held still"),
        v(" 保持静止"),
      ]),
    ),
  ])
  |> ignore
  undef()
}

///|
let shifts : Ref[V] = Ref(undef())

///|
fn outcome_text(parent : V, arg_1 : V) -> V {
  let group_1162 : V = arg_1
  let span : V = prop(group_1162, "span")
  let balance : V = prop(group_1162, "balance")
  let side : V = prop(group_1162, "side")
  let passes : V = prop(group_1162, "passes")
  invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
    parent,
    v("strong"),
    if truthy(passes) {
      invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
        v("Trial limits met"),
        v("满足试验条件"),
      ])
    } else {
      invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
        v("Trial outside limits"),
        v("超出试验条件"),
      ])
    },
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
    parent,
    v("p"),
    combine(
      combine(
        combine(
          invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
            v("Worst span margin "),
            v("最小跨度余量 "),
          ]),
          prop(span, "margin"),
        ),
        v(" mm"),
      ),
      invoke(shifts.val, [span]),
    ),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
    parent,
    v("p"),
    combine(
      combine(
        combine(
          invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
            v("Largest difference "),
            v("最大差值 "),
          ]),
          prop(balance, "difference"),
        ),
        v(" mm"),
      ),
      invoke(shifts.val, [balance]),
    ),
  ])
  |> ignore
  if truthy(v(number(prop(side, "clearance")) < 0.0)) {
    invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
      parent,
      v("p"),
      combine(
        combine(
          combine(
            invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
              v("Side overlap "),
              v("侧面侵入 "),
            ]),
            v(-number(prop(side, "clearance"))),
          ),
          v(" mm"),
        ),
        invoke(shifts.val, [side]),
      ),
    ])
    |> ignore
  }
  undef()
}

///|
fn current_trial(parent : V, doc : V, scope : V) -> V {
  assumptions(parent, scope) |> ignore
  return invoke(prop(prop(api_bindings, "dependency_3"), "evaluate"), [
    invoke(prop(prop(api_bindings, "dependency_2"), "activeBalance"), [
      doc, scope,
    ]),
    scope,
  ])
}

///|
fn conflict(res : V, scope : V) -> V {
  let variant_code = prop(res, "conflict")
  if same(variant_code, v("difference")) {
    return combine(
      combine(
        combine(
          combine(
            invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
              v("Even if centered, shifting both supports by +"),
              v("即使居中，两支撑同向平移 +"),
            ]),
            prop(scope, "shift"),
          ),
          invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
            v(" mm gives a difference of "),
            v(" mm，差值仍达 "),
          ]),
        ),
        prop(res, "required"),
      ),
      v(" mm."),
    )
  } else if same(variant_code, v("span")) {
    return combine(
      combine(
        combine(
          invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
            v("The required lower span exceeds the upper span"),
            v("跨度下限超过上限"),
          ]),
          v(" · "),
        ),
        call(prop(res, "limits"), "join", [v(" > ")]),
      ),
      v(" mm"),
    )
  } else if same(variant_code, v("side")) {
    return invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
      v("A fixed side has too little room for that shift."),
      v("固定侧的间距不足以容纳该偏移。"),
    ])
  } else if same(variant_code, v("fixed")) {
    return invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
      v("No span fits these fixed positions and limits."),
      v("固定位置与限制条件下没有可行跨度。"),
    ])
  } else if same(variant_code, v("grid")) {
    return invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
      v("Exact balance needs a finer grid."),
      v("当前精度无法表示严格等距。"),
    ])
  }
  undef()
}

///|
fn planning_controls(parent : V, doc : V, b : V, compare : V) -> V {
  if truthy(prop(b, "problem")) {
    return undef()
  }
  if truthy(v(!same(prop(prop(b, "goal"), "kind"), v("range")))) {
    invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
      parent,
      v("p"),
      invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
        v("Set an allowed span range to compare placements."),
        v("设置跨度允许区间后即可比较位置。"),
      ]),
    ])
    |> ignore
    return undef()
  }
  let box : V = invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
    parent,
    v("details"),
  ])
  invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
    box,
    v("summary"),
    invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
      v("Find feasible spans"),
      v("查找可行跨度"),
    ]),
  ])
  |> ignore
  let group_3207 : V = prop(b, "rule")
  let id : V = prop(group_3207, "id")
  let other : V = prop(group_3207, "other")
  let middle : V = prop(group_3207, "middle")
  let movable : V = invoke(prop(prop(api_bindings, "dependency_0"), "select"), [
    box,
    combine(
      invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
        v("Movable along "),
        v("可移动轴 "),
      ]),
      call(prop(prop(b, "rule"), "axis"), "toUpperCase", []),
    ),
    sequence(
      spread([
        sequence([
          sequence([
            combine(combine(id, v(",")), other),
            combine(combine(id, v(" + ")), other),
          ]),
        ]),
        v(
          call(global_value("Array"), "from", [
            call(sequence([id, other, middle]), "map", [
              v(fn(k : V) -> V { return sequence([k, k]) }),
            ]),
          ]),
        ),
      ]).cast(),
    ),
  ])
  let shift : V = invoke(prop(prop(api_bindings, "dependency_0"), "field"), [
    box,
    invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
      v("Support shift ± mm"),
      v("支撑偏移 ± mm"),
    ]),
    v(0),
  ])
  put(shift, "min", v(0)) |> ignore
  let mode : V = invoke(prop(prop(api_bindings, "dependency_0"), "select"), [
    box,
    invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
      v("Support motion"),
      v("支撑联动方式"),
    ]),
    invoke(modes.val, []),
  ])
  let note : V = invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
    box,
    v("p"),
  ])
  let output : V = invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
    box,
    v("div"),
  ])
  call(output, "setAttribute", [v("aria-live"), v("polite")]) |> ignore
  fn scope() -> V {
    return invoke(prop(prop(api_bindings, "dependency_2"), "movement"), [
      prop(b, "rule"),
      call(prop(movable, "value"), "split", [v(",")]),
      prop(shift, "valueAsNumber"),
      prop(mode, "value"),
    ])
  }
  let reset : V = v(fn() -> V {
    call(output, "replaceChildren", []) |> ignore
    let s : V = scope()
    put(
      note,
      "textContent",
      combine(
        combine(
          invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
            v("Fixed during editing · "),
            v("编辑时固定 · "),
          ]),
          call(
            call(
              invoke(prop(prop(api_bindings, "dependency_1"), "participants"), [
                s,
              ]),
              "filter",
              [
                v(fn(k : V) -> V {
                  return v(!truthy(call(prop(s, "movable"), "includes", [k])))
                }),
              ],
            ),
            "join",
            [v(", ")],
          ),
        ),
        invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
          v(" and all other parts. Trial shifts affect both supports only."),
          v(" 及其他未选零件。试验仅偏移两支撑。"),
        ]),
      ),
    )
    |> ignore
    undef()
  })
  for el in entries(sequence([movable, shift, mode])) {
    put(el, "oninput", reset) |> ignore
  }
  invoke(reset, []) |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "button"), [
    box,
    invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
      v("Calculate spans"),
      v("计算跨度"),
    ]),
    v(fn() -> V {
      if truthy(v(!truthy(call(shift, "reportValidity", [])))) {
        return undef()
      }
      invoke(reset, []) |> ignore
      let attempted = wrap_exception(() => {
        let s : V = scope()
        let res : V = invoke(prop(prop(api_bindings, "dependency_3"), "plan"), [
          doc,
          s,
          invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
            sequence([v("Nearest preference"), v("Largest span margin")]),
            sequence([v("最接近偏好"), v("最大跨度余量")]),
          ]),
        ])
        if truthy(prop(res, "conflict")) {
          invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
            output,
            v("p"),
            conflict(res, s),
          ])
          |> ignore
        } else {
          invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
            output,
            v("strong"),
            combine(
              combine(
                invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
                  v("Feasible span · "),
                  v("可行跨度 · "),
                ]),
                call(prop(res, "interval"), "join", [v(" – ")]),
              ),
              v(" mm"),
            ),
          ])
          |> ignore
          if truthy(prop(res, "proposal")) {
            invoke(prop(prop(api_bindings, "dependency_0"), "button"), [
              output,
              invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
                v("Compare feasible moves"),
                v("比较可行位移"),
              ]),
              v(fn() -> V { return invoke(compare, [prop(res, "proposal")]) }),
              v(true),
            ])
            |> ignore
          } else {
            invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
              output,
              v("p"),
              invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
                v("The current design already matches the distinct targets."),
                v("当前设计已符合所选目标。"),
              ]),
            ])
            |> ignore
          }
        }
        invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
          output,
          v("p"),
          invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
            v("Current design · span, side fit and balance only"),
            v(
              "当前设计 · 仅检验跨度、两侧容纳空间与居中关系",
            ),
          ]),
        ])
        |> ignore
        outcome_text(output, prop(res, "current")) |> ignore
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          ignore(thrown)
          invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
            output,
            v("p"),
            invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
              v(
                "Check the dimensions and shift precision (up to 9 decimal places).",
              ),
              v("请核对尺寸和偏移精度，最多 9 位小数。"),
            ]),
          ])
          |> ignore
        }
      }
      call(output, "scrollIntoView", [obj([("block", v("nearest"))])]) |> ignore
      undef()
    }),
  ])
  |> ignore
  call(box, "append", [output]) |> ignore
  let file : V = invoke(prop(prop(api_bindings, "dependency_0"), "field"), [
    box,
    invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
      v("Filter grouped proposals · v2 JSON"),
      v("筛选组合方案 · v2 JSON"),
    ]),
    v(""),
    v("file"),
  ])
  put(file, "accept", v(".json")) |> ignore
  put(
    file,
    "onchange",
    v(fn() -> V {
      promise(() => {
        let input : V = lookup(prop(file, "files"), v(0))
        if truthy(
            @host.checked(() => {
              fallback(v(!truthy(input)), () => {
                v(!truthy(call(shift, "reportValidity", [])))
              })
            }),
          ) {
          return undef()
        }
        @host.checked(() => put(file, "value", v(""))) |> ignore
        let attempted = wrap_async(() => {
          if truthy(v(number(prop(input, "size")) > 16000.0)) {
            return @host.reject(invoke(global_value("Error"), []))
          }
          let raw_value : V = call(global_value("JSON"), "parse", [
            wait(() => call(input, "text", [])),
          ])
          if truthy(v(!truthy(prop(file, "isConnected")))) {
            return undef()
          }
          @host.checked(() => invoke(reset, [])) |> ignore
          let group_6223 : V = @host.checked(() => {
            invoke(prop(prop(api_bindings, "dependency_4"), "restrictGroup"), [
              doc,
              raw_value,
              scope(),
            ])
          })
          let proposal : V = prop(group_6223, "proposal")
          let excluded : V = prop(group_6223, "excluded")
          if truthy(prop(excluded, "length")) {
            @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
                output,
                v("p"),
                combine(
                  invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
                    v("Excluded by fixed parts or axis · "),
                    v("因固定零件或轴向排除 · "),
                  ]),
                  call(excluded, "join", [v(", ")]),
                ),
              ])
            })
            |> ignore
          }
          if truthy(proposal) {
            @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_0"), "button"), [
                output,
                invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
                  v("Compare permitted moves"),
                  v("比较允许的位移"),
                ]),
                v(fn() -> V { return invoke(compare, [proposal]) }),
              ])
            })
            |> ignore
          }
          fallthrough
        })
        match attempted {
          Ok(value) => if !same(value, fallthrough) { return value }
          Err(thrown) => {
            ignore(thrown)
            @host.checked(() => invoke(reset, [])) |> ignore
            @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
                output,
                v("p"),
                invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
                  v(
                    "Choose a v2 group for this revision with matching starting values.",
                  ),
                  v(
                    "请选择起始值与当前版本一致的 v2 组合方案。",
                  ),
                ]),
              ])
            })
            |> ignore
          }
        }
        @host.checked(() => {
          call(output, "scrollIntoView", [obj([("block", v("nearest"))])])
        })
        |> ignore
        undef()
      })
    }),
  )
  |> ignore
  undef()
}

///|
fn trial_details(parent : V, trial : V) -> V {
  let group_6932 : V = trial
  let goal : V = prop(group_6932, "goal")
  invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
    parent,
    v("p"),
    combine(
      combine(
        combine(
          combine(
            combine(
              invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
                v("Span range"),
                v("跨度区间"),
              ]),
              v(" · "),
            ),
            prop(goal, "minimum"),
          ),
          v(" – "),
        ),
        prop(goal, "maximum"),
      ),
      v(" mm"),
    ),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
    parent,
    v("p"),
    combine(
      combine(
        combine(
          combine(
            combine(
              combine(
                invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
                  v("Side gaps"),
                  v("两侧间距"),
                ]),
                v(" · "),
              ),
              prop(trial, "left"),
            ),
            v(" / "),
          ),
          prop(trial, "right"),
        ),
        v(" mm · "),
      ),
      if truthy(v(same(prop(prop(trial, "rule"), "tolerance"), absent))) {
        invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
          v("Prefer equal gaps"),
          v("优先等距"),
        ])
      } else {
        combine(
          combine(
            invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
              v("Difference ≤ "),
              v("差值 ≤ "),
            ]),
            prop(prop(trial, "rule"), "tolerance"),
          ),
          v(" mm"),
        )
      },
    ),
  ])
  |> ignore
  outcome_text(parent, prop(trial, "outcome")) |> ignore
  undef()
}

///|
fn history_trial(parent : V, doc : V, choice : V) -> V {
  let scope : V = prop(prop(choice, "proposal"), "scope")
  invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
    parent,
    v("h3"),
    invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
      v("Recorded trial"),
      v("历史试验"),
    ]),
  ])
  |> ignore
  assumptions(parent, scope) |> ignore
  trial_details(parent, prop(choice, "trial")) |> ignore
  let policy : V = invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
    parent,
    v("details"),
  ])
  invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
    policy,
    v("summary"),
    invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
      v("Calculation policy"),
      v("计算规则"),
    ]),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
    policy,
    v("small"),
    prop(prop(choice, "trial"), "policy"),
  ])
  |> ignore
  let mode : V = invoke(prop(prop(api_bindings, "dependency_0"), "select"), [
    parent,
    invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
      v("Rerun motion"),
      v("重试联动方式"),
    ]),
    invoke(modes.val, []),
  ])
  put(mode, "value", prop(scope, "mode")) |> ignore
  let output : V = invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
    parent,
    v("div"),
  ])
  call(output, "setAttribute", [v("aria-live"), v("polite")]) |> ignore
  put(
    mode,
    "onchange",
    v(fn() -> V { return call(output, "replaceChildren", []) }),
  )
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "button"), [
    parent,
    invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
      v("Rerun on current design"),
      v("在当前设计重试"),
    ]),
    v(fn() -> V {
      call(output, "replaceChildren", []) |> ignore
      let attempted = wrap_exception(() => {
        let res : V = invoke(
          prop(prop(api_bindings, "dependency_5"), "rerun"),
          [doc, choice, prop(mode, "value")],
        )
        if truthy(prop(res, "rebind")) {
          invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
            output,
            v("p"),
            invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
              v("Part or role changed. Check the new reference in Inspect."),
              v(
                "零件或用途已变化。请在检查中重新确认参照。",
              ),
            ]),
          ])
          |> ignore
          return undef()
        }
        invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
          output,
          v("h3"),
          invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
            v("Current trial"),
            v("当前试验"),
          ]),
        ])
        |> ignore
        if truthy(prop(res, "changed")) {
          invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
            output,
            v("p"),
            invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
              v("Using changed goals."),
              v("使用已更改的目标。"),
            ]),
          ])
          |> ignore
        }
        assumptions(output, prop(res, "scope")) |> ignore
        trial_details(output, prop(res, "current")) |> ignore
        fallthrough
      })
      defer call(output, "scrollIntoView", [obj([("block", v("nearest"))])])
        |> ignore
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          ignore(thrown)
          invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
            output,
            v("p"),
            invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
              v(
                "Binding unavailable. Restore and check the three pairs in Inspect.",
              ),
              v(
                "缺少有效参照。请在检查中恢复并复查三组距离。",
              ),
            ]),
          ])
          |> ignore
        }
      }
      undef()
    }),
  ])
  |> ignore
  call(parent, "append", [output]) |> ignore
  undef()
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  modes.val = v(fn() -> V {
    return sequence([
      sequence([
        v("independent"),
        invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
          v("Independent"),
          v("独立偏移"),
        ]),
      ]),
      sequence([
        v("linked"),
        invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
          v("Move together"),
          v("同向联动"),
        ]),
      ]),
    ])
  })
  shifts.val = v(fn(corner : V) -> V {
    return combine(
      combine(
        v(" ("),
        call(
          call(prop(corner, "shifts"), "map", [
            v(fn(n : V) -> V {
              return combine(
                if truthy(v(number(n) > 0.0)) {
                  v("+")
                } else {
                  v("")
                },
                n,
              )
            }),
          ]),
          "join",
          [v(", ")],
        ),
      ),
      v(")"),
    )
  })
  obj([
    ("outcomeText", v(outcome_text)),
    ("currentTrial", v(current_trial)),
    ("planningControls", v(planning_controls)),
    ("historyTrial", v(history_trial)),
  ])
}
