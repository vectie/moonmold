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
  absent,
}

///|
let api_bindings : V = obj([])

///|
fn comparison_panel(
  panel : V,
  doc : V,
  comparison : V,
  preview : V,
  cancel : V,
) -> V {
  let head : V = invoke(prop(prop(api_bindings, "dependency_0"), "section"), [
    panel,
  ])
  invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
    head,
    v("h2"),
    invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
      v("Compare alternatives"),
      v("比较方案"),
    ]),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
    head,
    v("p"),
    invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
      v(
        "Compare saved checks with the current design. Keeping it creates no revision.",
      ),
      v(
        "以当前设计为基准比较已保存检查。保留原设计不会创建修订。",
      ),
    ]),
  ])
  |> ignore
  let why : V = invoke(prop(prop(api_bindings, "dependency_0"), "field"), [
    head,
    invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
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
  let actions : V = invoke(prop(prop(api_bindings, "dependency_0"), "row"), [
    head,
  ])
  invoke(prop(prop(api_bindings, "dependency_0"), "button"), [
    actions,
    invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
      v("Download alternatives"),
      v("下载方案"),
    ]),
    v(fn() -> V {
      return invoke(prop(prop(api_bindings, "dependency_0"), "download"), [
        v("alternatives.json"),
        prop(comparison, "input"),
      ])
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "button"), [
    actions,
    invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
      v("Cancel"),
      v("取消"),
    ]),
    cancel,
  ])
  |> ignore
  let current_value : V = obj([
    (
      "reviews",
      coalesce(prop(doc, "reviews"), () => {
        call(prop(prop(doc, "state"), "checks"), "map", [
          v(fn(check : V) -> V { return obj([("check", check)]) }),
        ])
      }),
    ),
  ])
  invoke(prop(prop(api_bindings, "dependency_2"), "trialPanel"), [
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
                        prop(prop(api_bindings, "dependency_0"), "local"),
                        [v("Current"), v("当前")],
                      ),
                    ),
                    (
                      "span",
                      then_value(prop(r, "report"), () => {
                        invoke(
                          prop(prop(api_bindings, "dependency_3"), "boxSpan"),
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
      prop(prop(api_bindings, "dependency_0"), "section"),
      [panel],
    )
    call(prop(block, "classList"), "add", [v("d-option")]) |> ignore
    if truthy(v(same(choice, current_value))) {
      invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
        block,
        v("h3"),
        invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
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
        prop(prop(api_bindings, "dependency_0"), "element"),
        [block, v("details")],
      )
      invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
        edits,
        v("summary"),
        combine(
          combine(
            combine(prop(choice, "name"), v(" · ")),
            prop(prop(choice, "edits"), "length"),
          ),
          invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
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
        invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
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
                          prop(prop(api_bindings, "dependency_0"), "fieldName"),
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
      invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
        block,
        v("p"),
        prop(choice, "error"),
      ])
      |> ignore
      continue
    }
    for row in entries(prop(choice, "reviews")) {
      let r : V = opt(prop(row, "report"), "result")
      let miss : V = then_value(
        then_value(r, () => {
          v(same(prop(prop(row, "check"), "purpose"), v("clearance")))
        }),
        () => {
          v(
            number(
              prop(
                invoke(prop(prop(api_bindings, "dependency_1"), "limits"), [
                  prop(row, "check"),
                  prop(r, "distance_mm"),
                ]),
                "margin",
              ),
            ) <
            0.0,
          )
        },
      )
      let label : V = combine(
        invoke(prop(prop(api_bindings, "dependency_2"), "pair"), [
          prop(row, "check"),
        ]),
        if truthy(v(same(prop(prop(row, "check"), "purpose"), v("clearance")))) {
          combine(
            combine(
              v(" "),
              invoke(prop(prop(api_bindings, "dependency_2"), "boundary"), [
                prop(row, "check"),
              ]),
            ),
            invoke(prop(prop(api_bindings, "dependency_2"), "preference"), [
              prop(row, "check"),
            ]),
          )
        } else {
          v("")
        },
      )
      let line : V = invoke(
        prop(prop(api_bindings, "dependency_0"), "element"),
        [block, v("div"), undef(), v("d-comparison")],
      )
      invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
        line,
        v("span"),
        label,
      ])
      |> ignore
      invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
        line,
        v("strong"),
        if truthy(r) {
          combine(
            invoke(prop(prop(api_bindings, "dependency_0"), "number"), [
              prop(r, "distance_mm"),
            ]),
            v(" mm"),
          )
        } else {
          invoke(prop(prop(api_bindings, "dependency_2"), "summary"), [row])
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
      if truthy(
          then_value(r, () => {
            v(same(prop(prop(row, "check"), "purpose"), v("clearance")))
          }),
        ) {
        let group_3232 : V = invoke(
          prop(prop(api_bindings, "dependency_1"), "limits"),
          [prop(row, "check"), prop(r, "distance_mm")],
        )
        let margin : V = prop(group_3232, "margin")
        let offset : V = prop(group_3232, "offset")
        invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
          block,
          v("small"),
          combine(
            combine(
              combine(
                invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
                  v("Margin "),
                  v("余量 "),
                ]),
                invoke(prop(prop(api_bindings, "dependency_0"), "number"), [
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
                  invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
                    v(" · deviation "),
                    v(" · 偏差 "),
                  ]),
                  invoke(prop(prop(api_bindings, "dependency_0"), "number"), [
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
        invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
          block,
          v("small"),
          if truthy(v(same(prop(r, "basis"), v("nominal")))) {
            invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
              v("Declared planes"),
              v("名义平面"),
            ])
          } else {
            invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
              v("Box faces"),
              v("长方体表面"),
            ])
          },
        ])
        |> ignore
      } else if truthy(r) {
        if truthy(v(same(prop(prop(row, "check"), "purpose"), v("contact")))) {
          invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
            block,
            v("small"),
            invoke(prop(prop(api_bindings, "dependency_0"), "fieldName"), [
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
          invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
            block,
            v("small"),
            combine(
              invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
                v("Solid relation · "),
                v("实体关系 · "),
              ]),
              invoke(prop(prop(api_bindings, "dependency_0"), "fieldName"), [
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
          invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
            block,
            v("small"),
            invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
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
        invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
          block,
          v("p"),
          invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
            v("No saved checks."),
            v("尚未保存检查。"),
          ]),
        ])
        |> ignore
      }
      invoke(prop(prop(api_bindings, "dependency_0"), "button"), [
        block,
        invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
          v("Keep current design"),
          v("保留当前设计"),
        ]),
        cancel,
      ])
      |> ignore
      continue
    }
    if truthy(v(!truthy(prop(prop(choice, "targets"), "length")))) {
      invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
        block,
        v("p"),
        invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
          v("No saved spatial checks affected."),
          v("未影响已保存的空间检查。"),
        ]),
      ])
      |> ignore
    }
    invoke(prop(prop(api_bindings, "dependency_0"), "button"), [
      block,
      combine(
        invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
          v("Preview · "),
          v("预览 · "),
        ]),
        prop(choice, "name"),
      ),
      v(fn() -> V {
        return invoke(preview, [
          invoke(prop(prop(api_bindings, "dependency_3"), "selectionActions"), [
            choice,
            prop(why, "value"),
          ]),
        ])
      }),
      v(false),
    ])
    |> ignore
  }
  undef()
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([("comparisonPanel", v(comparison_panel))])
}
