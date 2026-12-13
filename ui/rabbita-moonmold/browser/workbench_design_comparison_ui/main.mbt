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
  absent,
}

///|
let api_bindings : V = obj([])

///|
fn comparison_table(
  root : V,
  doc : V,
  comparison : V,
  preview : V,
  cancel : V,
  arg_5 : V,
) -> V {
  let index : V = default_value(arg_5, () => v(-1.0))
  put(root, "hidden", v(false)) |> ignore
  let group_717 : V = comparison
  let input : V = prop(group_717, "input")
  let rows : V = prop(group_717, "rows")
  let scope : V = prop(input, "scope")
  let table : V = invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
    root,
    v("table"),
  ])
  let head : V = invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
    invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
      table,
      v("thead"),
    ]),
    v("tr"),
  ])
  let cols : V = if truthy(scope) {
    sequence([
      invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
        v("Span"),
        v("跨度"),
      ]),
      invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
        v("Side gaps"),
        v("两侧间距"),
      ]),
      invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
        v("Worst margin"),
        v("最小余量"),
      ]),
      invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
        v("Max difference"),
        v("最大差值"),
      ]),
    ])
  } else {
    call(
      call(prop(prop(doc, "state"), "checks"), "slice", [v(0), v(3)]),
      "map",
      [prop(prop(api_bindings, "dependency_5"), "pair")],
    )
  }
  for
    text in entries(
      sequence(
        spread([
          sequence([
            invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
              v("Option · mm"),
              v("方案 · mm"),
            ]),
          ]),
          v(
            call(global_value("Array"), "from", [
              if truthy(prop(cols, "length")) {
                cols
              } else {
                sequence([
                  invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
                    v("Edits"),
                    v("修改数"),
                  ]),
                ])
              },
            ]),
          ),
        ]).cast(),
      ),
    ) {
    invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
      head,
      v("th"),
      text,
    ])
    |> ignore
  }
  let body : V = invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
    table,
    v("tbody"),
  ])
  let current_value : V = obj([
    (
      "name",
      invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
        v("Current design"),
        v("当前设计"),
      ]),
    ),
    ("reviews", prop(doc, "reviews")),
    ("balances", prop(doc, "balances")),
  ])
  if truthy(scope) {
    put(
      current_value,
      "trial",
      obj([
        (
          "outcome",
          invoke(prop(prop(api_bindings, "dependency_1"), "evaluate"), [
            invoke(prop(prop(api_bindings, "dependency_0"), "activeBalance"), [
              doc, scope,
            ]),
            scope,
          ]),
        ),
      ]),
    )
    |> ignore
  }
  let opts : V = sequence([])
  for
    element_1502 in entries(
      call(
        sequence(
          spread([
            sequence([current_value]),
            v(call(global_value("Array"), "from", [rows])),
          ]).cast(),
        ),
        "entries",
        [],
      ),
    ) {
    let group_1502 : V = element_1502
    let i : V = opt(group_1502, "0")
    let option : V = opt(group_1502, "1")
    let tr : V = invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
      body,
      v("tr"),
    ])
    put(
      prop(tr, "dataset"),
      "current",
      invoke(global_value("String"), [v(same(index, v(number(i) - 1.0)))]),
    )
    |> ignore
    let cell : V = invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
      tr,
      v("th"),
    ])
    put(cell, "scope", v("row")) |> ignore
    let pick : V = invoke(prop(prop(api_bindings, "dependency_4"), "button"), [
      cell,
      if truthy(scope) {
        call(prop(option, "name"), "replace", [
          make(global_value("RegExp"), [v(" · [\\d.]+ mm$"), v("")]),
          v(""),
        ])
      } else {
        prop(option, "name")
      },
      v(fn() -> V {
        return if truthy(v(same(i, v(0)))) {
          invoke(cancel, [])
        } else {
          invoke(preview, [
            invoke(
              prop(prop(api_bindings, "dependency_6"), "selectionActions"),
              [option, prop(comparison, "reason")],
            ),
          ])
        }
      }),
    ])
    put(pick, "title", prop(option, "name")) |> ignore
    call(pick, "setAttribute", [
      v("aria-label"),
      if truthy(v(same(i, v(0)))) {
        invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
          v("Keep current design"),
          v("保留当前设计"),
        ])
      } else {
        combine(
          invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
            v("Preview · "),
            v("预览 · "),
          ]),
          prop(option, "name"),
        )
      },
    ])
    |> ignore
    call(pick, "setAttribute", [
      v("aria-pressed"),
      invoke(global_value("String"), [v(same(index, v(number(i) - 1.0)))]),
    ])
    |> ignore
    put(pick, "disabled", v(!truthy(v(!truthy(prop(option, "error"))))))
    |> ignore
    call(opts, "push", [pick]) |> ignore
    if truthy(prop(option, "error")) {
      put(
        invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
          tr,
          v("td"),
          invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
            v("Unavailable"),
            v("不可用"),
          ]),
        ]),
        "colSpan",
        fallback(prop(cols, "length"), () => v(1)),
      )
      |> ignore
      continue
    }
    if truthy(scope) {
      let b : V = invoke(
        prop(prop(api_bindings, "dependency_0"), "activeBalance"),
        [option, scope],
      )
      let group_2428 : V = prop(prop(option, "trial"), "outcome")
      let span : V = prop(group_2428, "span")
      let balance : V = prop(group_2428, "balance")
      let passes : V = prop(group_2428, "passes")
      for
        value in entries(
          sequence([
            prop(b, "gap"),
            combine(combine(prop(b, "left"), v(" / ")), prop(b, "right")),
            prop(span, "margin"),
            prop(balance, "difference"),
          ]),
        ) {
        invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
          tr,
          v("td"),
          value,
        ])
        |> ignore
      }
      if truthy(v(!truthy(passes))) {
        put(tr, "className", v("d-warning")) |> ignore
      }
    } else if truthy(prop(cols, "length")) {
      for
        r in entries(
          call(prop(option, "reviews"), "slice", [v(0), prop(cols, "length")]),
        ) {
        let result_value : V = opt(prop(r, "report"), "result")
        let cell : V = invoke(
          prop(prop(api_bindings, "dependency_4"), "element"),
          [
            tr,
            v("td"),
            if truthy(result_value) {
              invoke(prop(prop(api_bindings, "dependency_4"), "number"), [
                prop(result_value, "distance_mm"),
              ])
            } else {
              v("—")
            },
          ],
        )
        if truthy(
            then_value(opt(result_value, "assessment"), () => {
              fallback(
                v(
                  number(prop(prop(result_value, "assessment"), "margin")) < 0.0,
                ),
                () => {
                  v(
                    same(
                      prop(prop(result_value, "assessment"), "status"),
                      v("uncertain"),
                    ),
                  )
                },
              )
            }),
          ) {
          put(cell, "className", v("d-warning")) |> ignore
          call(cell, "append", [
            if truthy(
                v(
                  same(
                    prop(prop(result_value, "assessment"), "status"),
                    v("uncertain"),
                  ),
                ),
              ) {
              v(" ?")
            } else {
              v(" !")
            },
          ])
          |> ignore
        }
      }
    } else {
      invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
        tr,
        v("td"),
        coalesce(opt(prop(option, "edits"), "length"), () => v(0)),
      ])
      |> ignore
    }
    put(
      tr,
      "onclick",
      v(fn(e : V) -> V {
        if truthy(v(!truthy(call(pick, "contains", [prop(e, "target")])))) {
          call(pick, "click", []) |> ignore
        }
        undef()
      }),
    )
    |> ignore
  }
  put(
    table,
    "onkeydown",
    v(fn(e : V) -> V {
      let i : V = call(opts, "indexOf", [prop(e, "target")])
      if truthy(
          fallback(v(number(i) < 0.0), () => {
            v(
              !truthy(
                call(sequence([v("ArrowUp"), v("ArrowDown")]), "includes", [
                  prop(e, "key"),
                ]),
              ),
            )
          }),
        ) {
        return undef()
      }
      call(e, "preventDefault", []) |> ignore
      let delta : V = if truthy(v(same(prop(e, "key"), v("ArrowUp")))) {
        v(-1.0)
      } else {
        v(1)
      }
      for j = combine(i, delta); truthy(lookup(opts, j)); j = combine(j, delta) {
        if truthy(v(!truthy(prop(lookup(opts, j), "disabled")))) {
          call(lookup(opts, j), "focus", []) |> ignore
          break
        }
      }
      undef()
    }),
  )
  |> ignore
  if truthy(v(number(index) >= 0.0)) {
    optional_method(lookup(opts, combine(index, v(1))), "focus", [
      obj([("preventScroll", v(true))]),
    ])
    |> ignore
  }
  undef()
}

///|
fn comparison_panel(panel : V, doc : V, comparison : V, cancel : V) -> V {
  let head : V = invoke(prop(prop(api_bindings, "dependency_4"), "section"), [
    panel,
  ])
  invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
    head,
    v("h2"),
    invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
      v("Compare alternatives"),
      v("比较方案"),
    ]),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
    head,
    v("p"),
    invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
      v(
        "Compare saved checks with the current design. Keeping it creates no revision.",
      ),
      v(
        "以当前设计为基准比较已保存检查。保留原设计不会创建修订。",
      ),
    ]),
  ])
  |> ignore
  let why : V = invoke(prop(prop(api_bindings, "dependency_4"), "field"), [
    head,
    invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
      v("Reason for choice (optional)"),
      v("选择理由（可选）"),
    ]),
    coalesce(prop(comparison, "reason"), () => v("")),
    v("text"),
  ])
  put(why, "maxLength", v(220)) |> ignore
  put(
    why,
    "oninput",
    v(fn() -> V { return put(comparison, "reason", prop(why, "value")) }),
  )
  |> ignore
  let actions : V = invoke(prop(prop(api_bindings, "dependency_4"), "row"), [
    head,
  ])
  invoke(prop(prop(api_bindings, "dependency_4"), "button"), [
    actions,
    invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
      v("Download alternatives"),
      v("下载方案"),
    ]),
    v(fn() -> V {
      return invoke(prop(prop(api_bindings, "dependency_4"), "download"), [
        v("alternatives.json"),
        prop(comparison, "input"),
      ])
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_4"), "button"), [
    actions,
    invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
      v("Cancel"),
      v("取消"),
    ]),
    cancel,
  ])
  |> ignore
  let current_value : V = obj([
    ("balances", prop(doc, "balances")),
    (
      "reviews",
      coalesce(prop(doc, "reviews"), () => {
        call(prop(prop(doc, "state"), "checks"), "map", [
          v(fn(check : V) -> V { return obj([("check", check)]) }),
        ])
      }),
    ),
  ])
  let scope : V = prop(prop(comparison, "input"), "scope")
  if truthy(scope) {
    put(
      current_value,
      "trial",
      obj([
        (
          "outcome",
          invoke(prop(prop(api_bindings, "dependency_2"), "currentTrial"), [
            head, doc, scope,
          ]),
        ),
      ]),
    )
    |> ignore
  } else {
    invoke(prop(prop(api_bindings, "dependency_5"), "trialPanel"), [
      head,
      sequence(
        spread([
          v(
            call(global_value("Array"), "from", [
              call(prop(current_value, "reviews"), "map", [
                v(fn(r : V) -> V {
                  return merge([
                    obj([]),
                    r,
                    obj([
                      (
                        "title",
                        invoke(
                          prop(prop(api_bindings, "dependency_4"), "local"),
                          [v("Current"), v("当前")],
                        ),
                      ),
                      (
                        "span",
                        then_value(prop(r, "report"), () => {
                          invoke(
                            prop(prop(api_bindings, "dependency_6"), "boxSpan"),
                            [doc, prop(comparison, "view"), prop(r, "check")],
                          )
                        }),
                      ),
                    ]),
                  ])
                }),
              ]),
            ]),
          ),
          v(
            call(global_value("Array"), "from", [
              call(prop(comparison, "rows"), "flatMap", [
                v(fn(choice : V) -> V {
                  return call(
                    coalesce(prop(choice, "reviews"), () => sequence([])),
                    "map",
                    [
                      v(fn(r : V) -> V {
                        return merge([
                          obj([]),
                          r,
                          obj([("title", prop(choice, "name"))]),
                        ])
                      }),
                    ],
                  )
                }),
              ]),
            ]),
          ),
        ]).cast(),
      ),
    ])
    |> ignore
  }
  for
    choice in entries(
      sequence(
        spread([
          sequence([current_value]),
          v(call(global_value("Array"), "from", [prop(comparison, "rows")])),
        ]).cast(),
      ),
    ) {
    let block : V = invoke(
      prop(prop(api_bindings, "dependency_4"), "section"),
      [panel],
    )
    call(prop(block, "classList"), "add", [v("d-option")]) |> ignore
    if truthy(v(same(choice, current_value))) {
      invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
        block,
        v("h3"),
        invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
          v("Current design"),
          v("当前设计"),
        ]),
      ])
      |> ignore
    } else {
      let source : V = call(
        prop(prop(comparison, "input"), "alternatives"),
        "find",
        [
          v(fn(a : V) -> V {
            return v(same(prop(a, "name"), prop(choice, "name")))
          }),
        ],
      )
      let edits : V = invoke(
        prop(prop(api_bindings, "dependency_4"), "element"),
        [block, v("details")],
      )
      invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
        edits,
        v("summary"),
        combine(
          combine(
            combine(prop(choice, "name"), v(" · ")),
            prop(prop(choice, "edits"), "length"),
          ),
          invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
            if truthy(v(same(prop(prop(choice, "edits"), "length"), v(1)))) {
              v(" edit")
            } else {
              v(" edits")
            },
            v(" 项修改"),
          ]),
        ),
      ])
      |> ignore
      for a in entries(prop(source, "actions")) {
        invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
          edits,
          v("p"),
          combine(
            combine(
              combine(
                combine(
                  combine(
                    combine(
                      combine(
                        combine(prop(a, "id"), v(" · ")),
                        invoke(
                          prop(prop(api_bindings, "dependency_4"), "fieldName"),
                          [prop(a, "kind")],
                        ),
                      ),
                      v(" "),
                    ),
                    prop(a, "field"),
                  ),
                  v(" · "),
                ),
                prop(a, "from"),
              ),
              v(" → "),
            ),
            prop(a, "value"),
          ),
        ])
        |> ignore
      }
    }
    if truthy(prop(choice, "error")) {
      invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
        block,
        v("p"),
        prop(choice, "error"),
      ])
      |> ignore
      continue
    }
    if truthy(prop(choice, "trial")) {
      invoke(prop(prop(api_bindings, "dependency_2"), "outcomeText"), [
        block,
        prop(prop(choice, "trial"), "outcome"),
      ])
      |> ignore
    }
    for b in entries(coalesce(prop(choice, "balances"), () => sequence([]))) {
      invoke(prop(prop(api_bindings, "dependency_3"), "balanceSummary"), [
        block, b,
      ])
      |> ignore
    }
    for row in entries(prop(choice, "reviews")) {
      let r : V = opt(prop(row, "report"), "result")
      let miss : V = then_value(
        then_value(r, () => {
          v(same(prop(prop(row, "check"), "purpose"), v("clearance")))
        }),
        () => v(!same(prop(prop(r, "assessment"), "status"), v("within"))),
      )
      let label : V = combine(
        invoke(prop(prop(api_bindings, "dependency_5"), "pair"), [
          prop(row, "check"),
        ]),
        if truthy(v(same(prop(prop(row, "check"), "purpose"), v("clearance")))) {
          combine(
            combine(
              v(" "),
              invoke(prop(prop(api_bindings, "dependency_5"), "boundary"), [
                prop(row, "check"),
              ]),
            ),
            invoke(prop(prop(api_bindings, "dependency_5"), "preference"), [
              prop(row, "check"),
            ]),
          )
        } else {
          v("")
        },
      )
      let line : V = invoke(
        prop(prop(api_bindings, "dependency_4"), "element"),
        [block, v("div"), undef(), v("d-comparison")],
      )
      invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
        line,
        v("span"),
        label,
      ])
      |> ignore
      invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
        line,
        v("strong"),
        if truthy(r) {
          combine(
            invoke(prop(prop(api_bindings, "dependency_4"), "number"), [
              prop(r, "distance_mm"),
            ]),
            v(" mm"),
          )
        } else {
          invoke(prop(prop(api_bindings, "dependency_5"), "summary"), [row])
        },
      ])
      |> ignore
      if truthy(
          fallback(fallback(miss, () => v(!truthy(r))), () => {
            then_value(
              v(same(prop(prop(row, "check"), "purpose"), v("contact"))),
              () => v(!same(prop(r, "finding"), v("touching"))),
            )
          }),
        ) {
        call(prop(line, "classList"), "add", [v("d-warning")]) |> ignore
      }
      if truthy(v(same(opt(opt(r, "assessment"), "status"), v("uncertain")))) {
        invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
          block,
          v("small"),
          invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
            v("Numeric boundary unresolved"),
            v("数值精度不足，临界值未判定"),
          ]),
        ])
        |> ignore
      } else if truthy(
          then_value(r, () => {
            v(same(prop(prop(row, "check"), "purpose"), v("clearance")))
          }),
        ) {
        let group_7149 : V = prop(r, "assessment")
        let margin : V = prop(group_7149, "margin")
        let offset : V = prop(group_7149, "offset")
        invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
          block,
          v("small"),
          combine(
            combine(
              combine(
                invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
                  v("Margin "),
                  v("余量 "),
                ]),
                invoke(prop(prop(api_bindings, "dependency_4"), "number"), [
                  margin,
                ]),
              ),
              v(" mm"),
            ),
            if truthy(v(same(offset, absent))) {
              v("")
            } else {
              combine(
                combine(
                  invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
                    v(" · deviation "),
                    v(" · 偏差 "),
                  ]),
                  invoke(prop(prop(api_bindings, "dependency_4"), "number"), [
                    offset,
                  ]),
                ),
                v(" mm"),
              )
            },
          ),
        ])
        |> ignore
      }
      if truthy(opt(r, "planes")) {
        invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
          block,
          v("small"),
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
        ])
        |> ignore
      } else if truthy(r) {
        if truthy(v(same(prop(prop(row, "check"), "purpose"), v("contact")))) {
          invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
            block,
            v("small"),
            invoke(prop(prop(api_bindings, "dependency_4"), "fieldName"), [
              prop(r, "finding"),
            ]),
          ])
          |> ignore
        }
        if truthy(
            v(
              !truthy(
                call(sequence([v("contact"), v("separated")]), "includes", [
                  prop(r, "relation"),
                ]),
              ),
            ),
          ) {
          invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
            block,
            v("small"),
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
        } else if truthy(
            call(prop(prop(row, "report"), "roles"), "some", [
              v(fn(x : V) -> V { return v(!same(x, v("model"))) }),
            ]),
          ) {
          invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
            block,
            v("small"),
            invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
              v("Surface only"),
              v("仅限表面"),
            ]),
          ])
          |> ignore
        }
      }
    }
    if truthy(v(same(choice, current_value))) {
      if truthy(v(!truthy(prop(prop(choice, "reviews"), "length")))) {
        invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
          block,
          v("p"),
          invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
            v("No saved checks."),
            v("尚未保存检查。"),
          ]),
        ])
        |> ignore
      }
      continue
    }
    if truthy(v(!truthy(prop(prop(choice, "targets"), "length")))) {
      invoke(prop(prop(api_bindings, "dependency_4"), "element"), [
        block,
        v("p"),
        invoke(prop(prop(api_bindings, "dependency_4"), "local"), [
          v("No saved spatial checks affected."),
          v("未影响已保存的空间检查。"),
        ]),
      ])
      |> ignore
    }
  }
  undef()
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([
    ("comparisonTable", v(comparison_table)),
    ("comparisonPanel", v(comparison_panel)),
  ])
}
