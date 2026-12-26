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
  optional_method,
  wait,
  promise,
  scalar,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let terms : Ref[V] = Ref(undef())

///|
fn changes(parent : V, base : V, target : V) -> V {
  let affected : V = invoke(
    prop(prop(api_bindings, "dependency_5"), "impacts"),
    [base, target],
  )
  let list : V = invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
    parent,
    v("ul"),
    undef(),
    v("d-list"),
  ])
  for item in entries(affected) {
    let text : V = call(
      call(
        sequence([
          prop(item, "part"),
          call(prop(item, "ids"), "join", [v(", ")]),
          invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
            prop(item, "change"),
            lookup(terms.val, prop(item, "change")),
          ]),
        ]),
        "filter",
        [global_value("Boolean")],
      ),
      "join",
      [v(" · ")],
    )
    invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
      list,
      v("li"),
      combine(
        combine(text, v(" → ")),
        call(
          call(prop(item, "recheck"), "map", [
            v(fn(k : V) -> V {
              return invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
                k,
                lookup(terms.val, k),
              ])
            }),
          ]),
          "join",
          [v(", ")],
        ),
      ),
    ])
    |> ignore
  }
  if truthy(v(!truthy(prop(affected, "length")))) {
    invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
      parent,
      v("p"),
      invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
        v("No changes to shape, placement or inventory."),
        v("形状、位置和清单未改变。"),
      ]),
    ])
    |> ignore
  }
  undef()
}

///|
fn edit_panel(
  panel : V,
  doc : V,
  id : V,
  view : V,
  preview : V,
  load : V,
  alert : V,
  compare : V,
) -> V {
  let state : V = prop(doc, "state")
  let instance : V = invoke(
    prop(prop(api_bindings, "dependency_5"), "occurrence"),
    [state, id],
  )
  let def : V = call(
    invoke(prop(prop(api_bindings, "dependency_5"), "definitions"), [state]),
    "get",
    [prop(instance, "part")],
  )
  let reference : V = v(same(prop(state, "type"), v("reference")))
  let part : V = call(prop(prop(state, "request"), "parts"), "includes", [def])
  let placed : V = prop(
    call(
      prop(prop(prop(state, "request"), "assembly"), "instances"),
      "filter",
      [v(fn(p : V) -> V { return v(same(prop(p, "part"), prop(def, "part"))) })],
    ),
    "length",
  )
  let item : V = call(prop(view, "world"), "get", [id])
  let intro : V = invoke(prop(prop(api_bindings, "dependency_8"), "section"), [
    panel,
  ])
  invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
    intro,
    v("h2"),
    prop(instance, "part"),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
    intro,
    v("p"),
    combine(
      combine(
        combine(
          combine(
            combine(id, v(" · ")),
            if truthy(prop(state, "profile")) {
              invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
                v("Profile"),
                v("轮廓"),
              ])
            } else if truthy(part) {
              invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
                v("Part"),
                v("零件"),
              ])
            } else {
              invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
                v("Envelope"),
                v("占位体"),
              ])
            },
          ),
          v(" · "),
        ),
        placed,
      ),
      invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
        v(" placed"),
        v(" 个实例"),
      ]),
    ),
  ])
  |> ignore
  if truthy(prop(prop(item, "local"), "overview")) {
    invoke(prop(prop(api_bindings, "dependency_8"), "button"), [
      intro,
      invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
        v("Load detailed geometry"),
        v("载入详细几何"),
      ]),
      load,
    ])
    |> ignore
  } else if truthy(prop(state, "nativeSource")) {
    invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
      intro,
      v("p"),
      combine(
        combine(
          invoke(prop(prop(api_bindings, "dependency_8"), "number"), [
            prop(prop(item, "local"), "volume_mm3"),
          ]),
          v(" mm³ · "),
        ),
        if truthy(v(same(prop(state, "type"), v("building")))) {
          prop(prop(def, "record"), "materialId")
        } else {
          prop(prop(def, "record"), "material")
        },
      ),
    ])
    |> ignore
  } else if truthy(
      then_value(v(same(prop(state, "type"), v("batch"))), () => part),
    ) {
    invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
      intro,
      v("p"),
      combine(
        combine(
          combine(
            combine(
              invoke(prop(prop(api_bindings, "dependency_8"), "number"), [
                prop(prop(item, "local"), "volume_mm3"),
              ]),
              v(" mm³ · "),
            ),
            invoke(prop(prop(api_bindings, "dependency_8"), "number"), [
              v(
                number(prop(prop(item, "local"), "volume_mm3")) *
                number(prop(def, "density_kg_per_mm3")) *
                1000.0,
              ),
            ]),
          ),
          v(" g "),
        ),
        invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
          v("each"),
          v("每件"),
        ]),
      ),
    ])
    |> ignore
  }
  if truthy(prop(prop(item, "local"), "sealed_numerical_loops")) {
    invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
      intro,
      v("p"),
      combine(
        combine(
          invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
            v("Sealed numerical loops"),
            v("已封闭的数值小环"),
          ]),
          v(" · "),
        ),
        prop(prop(item, "local"), "sealed_numerical_loops"),
      ),
    ])
    |> ignore
  }
  let form : V = invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
    panel,
    v("form"),
  ])
  let values : V = sequence([])
  let collect : V = v(fn() -> V {
    return call(values, "flatMap", [
      v(fn(fn_value : V) -> V {
        return coalesce(invoke(fn_value, []), () => sequence([]))
      }),
    ])
  })
  let dirty : V = v(fn() -> V {
    return v(scalar(invoke(collect, []), "length") > 0.0)
  })
  fn numeric(parent : V, label : V, kind : V, key : V, n : V) -> V {
    let input : V = invoke(prop(prop(api_bindings, "dependency_8"), "field"), [
      parent, label, n,
    ])
    call(values, "push", [
      v(fn() -> V {
        return if truthy(v(same(prop(input, "valueAsNumber"), n))) {
          absent
        } else {
          obj([
            ("id", id),
            ("kind", kind),
            ("field", key),
            ("value", prop(input, "valueAsNumber")),
          ])
        }
      }),
    ])
    |> ignore
    return input
  }
  let pose : V = invoke(prop(prop(api_bindings, "dependency_8"), "section"), [
    form,
  ])
  invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
    pose,
    v("h3"),
    if truthy(v(same(prop(state, "type"), v("building")))) {
      invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
        v("Component centre · mm"),
        v("部件中心 · mm"),
      ])
    } else if truthy(
        fallback(reference, () => v(same(prop(state, "type"), v("scene")))),
      ) {
      invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
        v("Translation · mm"),
        v("平移 · mm"),
      ])
    } else {
      invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
        v("This instance · origin in mm"),
        v("本实例 · 原点位置 mm"),
      ])
    },
  ])
  |> ignore
  let grid : V = invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
    pose,
    v("div"),
    undef(),
    v("wb-axis-row"),
  ])
  let constrained = truthy(prop(state, "mates")) &&
    truthy(
      call(prop(state, "mates"), "some", [
        v(fn(mate : V) -> Bool { same(prop(mate, "id"), id) }),
      ]),
    )
  for k in entries(sequence([v("x"), v("y"), v("z")])) {
    let input = numeric(
      grid,
      call(k, "toUpperCase", []),
      v("move"),
      k,
      lookup(prop(prop(instance, "frame"), "origin"), k),
    )
    if constrained {
      put(input, "readOnly", v(true)) |> ignore
    }
  }
  if constrained {
    let controls = prop(api_bindings, "dependency_8")
    invoke(prop(controls, "element"), [
      pose,
      v("p"),
      invoke(prop(controls, "local"), [
        v("Edit placement in Mates."),
        v("在配合中修改位置。"),
      ]),
    ])
    |> ignore
  }
  let group_value : V = invoke(
    prop(prop(api_bindings, "dependency_8"), "section"),
    [form],
  )
  if truthy(reference) {
    invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
      group_value,
      v("p"),
      invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
        v("Placement only. To change the shape, open the original recipe."),
        v("这里只修改位置。修改形状请打开原始配方。"),
      ]),
    ])
    |> ignore
    let hash : V = optional_method(
      optional_method(
        prop(prop(prop(def, "reference"), "source"), "text"),
        "slice",
        [v(0), v(240)],
      ),
      "match",
      [make(global_value("RegExp"), [v("recipe ([a-f0-9]{64})"), v("")])],
    )
    if truthy(hash) {
      invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
        group_value,
        v("p"),
        combine(
          invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
            v("Recipe digest · "),
            v("配方摘要 · "),
          ]),
          lookup(hash, v(1)),
        ),
      ])
      |> ignore
    }
  } else {
    invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
      group_value,
      v("h3"),
      if truthy(prop(state, "nativeSource")) {
        invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
          v("Component dimensions"),
          v("部件尺寸"),
        ])
      } else {
        invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
          v("Shared definition"),
          v("共享定义"),
        ])
      },
    ])
    |> ignore
  }
  invoke(prop(prop(api_bindings, "dependency_3"), "featureEditor"), [
    group_value, state, def, id, values,
  ])
  |> ignore
  if truthy(then_value(v(same(prop(state, "type"), v("batch"))), () => part)) {
    let inv : V = invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
      group_value,
      v("details"),
    ])
    invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
      inv,
      v("summary"),
      invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
        v("Inventory and density"),
        v("清单和密度"),
      ]),
    ])
    |> ignore
    put(
      numeric(
        inv,
        invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
          v("Quantity"),
          v("数量"),
        ]),
        v("inventory"),
        v("quantity"),
        prop(def, "quantity"),
      ),
      "step",
      v("1"),
    )
    |> ignore
    numeric(
      inv,
      invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
        v("Density · kg/mm³"),
        v("密度 · kg/mm³"),
      ]),
      v("inventory"),
      v("density_kg_per_mm3"),
      prop(def, "density_kg_per_mm3"),
    )
    |> ignore
    if truthy(v(!same(placed, prop(def, "quantity")))) {
      invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
        group_value,
        v("p"),
        invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
          v(
            "Inventory differs from placed count. Check the scope of this view.",
          ),
          v("清单和放置数量不同，请核对视图范围。"),
        ]),
      ])
      |> ignore
    }
  }
  call(values, "push", [
    invoke(prop(prop(api_bindings, "dependency_4"), "scopeFields"), [
      group_value, state, id,
    ]),
  ])
  |> ignore
  let submit : V = invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
    group_value,
    v("button"),
    invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
      v("Preview change"),
      v("预览修改"),
    ]),
    v("primary"),
  ])
  put(submit, "type", v("submit")) |> ignore
  put(
    form,
    "onsubmit",
    v(fn(e : V) -> V {
      call(e, "preventDefault", []) |> ignore
      invoke(preview, [invoke(collect, [])]) |> ignore
      undef()
    }),
  )
  |> ignore
  let suggest : V = invoke(
    prop(prop(api_bindings, "dependency_8"), "element"),
    [group_value, v("details")],
  )
  invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
    suggest,
    v("summary"),
    invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
      v("Review a proposed edit"),
      v("审核修改建议"),
    ]),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
    suggest,
    v("p"),
    invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
      v(
        "Load a single-instance edit or compare grouped alternatives for this revision.",
      ),
      v(
        "可导入此版本的单实例建议或多实例组合方案。请先预览再应用。",
      ),
    ]),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_8"), "button"), [
    suggest,
    invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
      v("Download proposed changes"),
      v("下载修改建议"),
    ]),
    v(fn() -> V {
      let actions : V = invoke(collect, [])
      if truthy(
          fallback(
            fallback(v(!truthy(prop(actions, "length"))), () => {
              v(scalar(actions, "length") > 24.0)
            }),
            () => {
              call(actions, "some", [
                v(fn(a : V) -> V {
                  return fallback(
                    v(
                      !truthy(
                        call(
                          sequence([v("inventory"), v("move"), v("parameter")]),
                          "includes",
                          [prop(a, "kind")],
                        ),
                      ),
                    ),
                    () => {
                      v(
                        !truthy(
                          call(global_value("Number"), "isFinite", [
                            prop(a, "value"),
                          ]),
                        ),
                      )
                    },
                  )
                }),
              ])
            },
          ),
        ) {
        return invoke(alert, [
          invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
            v("Change 1–24 numeric values first."),
            v("请先修改 1–24 个数值。"),
          ]),
        ])
      }
      invoke(prop(prop(api_bindings, "dependency_8"), "download"), [
        combine(prop(def, "part"), v(".proposal.json")),
        obj([
          ("schema", v("moonmold.design-proposal.v1")),
          ("parent", prop(prop(doc, "log"), "head")),
          ("actions", actions),
        ]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  let input : V = invoke(prop(prop(api_bindings, "dependency_8"), "field"), [
    suggest,
    invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
      v("Proposal JSON"),
      v("建议 JSON"),
    ]),
    v(""),
    v("file"),
  ])
  put(input, "accept", v(".json")) |> ignore
  put(
    input,
    "onchange",
    v(fn() -> V {
      promise(() => {
        let file : V = lookup(prop(input, "files"), v(0))
        if truthy(v(!truthy(file))) {
          return undef()
        }
        let attempted = wrap_async(() => {
          if truthy(v(number(prop(file, "size")) > 16000.0)) {
            return @host.reject(
              invoke(global_value("Error"), [v("Proposal is too large")]),
            )
          }
          let text : V = wait(() => call(file, "text", []))
          if truthy(v(!truthy(prop(input, "isConnected")))) {
            return undef()
          }
          let input_data : V = @host.checked(() => {
            call(global_value("JSON"), "parse", [text])
          })
          let edits : V = @host.checked(() => {
            if truthy(
                call(
                  sequence([
                    prop(prop(api_bindings, "dependency_1"), "GROUP"),
                    prop(prop(api_bindings, "dependency_2"), "SCOPED"),
                  ]),
                  "includes",
                  [prop(input_data, "schema")],
                ),
              ) {
              absent
            } else {
              invoke(prop(prop(api_bindings, "dependency_5"), "proposal"), [
                text, doc, id,
              ])
            }
          })
          if truthy(
              @host.checked(() => {
                fallback(v(!truthy(invoke(dirty, []))), () => {
                  invoke(global_value("confirm"), [
                    invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
                      v("Replace pending edits with this proposal?"),
                      v("用建议替换尚未预览的修改？"),
                    ]),
                  ])
                })
              }),
            ) {
            @host.checked(() => {
              if truthy(edits) {
                invoke(preview, [edits])
              } else {
                invoke(compare, [input_data])
              }
            })
            |> ignore
          }
          fallthrough
        })
        let recovered = wrap_async(() => {
          match attempted {
            Ok(value) => if !same(value, fallthrough) { return value }
            Err(thrown) => {
              let e = thrown
              @host.checked(() => invoke(alert, [prop(e, "message")])) |> ignore
            }
          }
          @host.fallthrough
        })
        @host.checked(() => put(input, "value", v(""))) |> ignore
        match recovered {
          Ok(value) => if !@host.same(value, @host.fallthrough) { return value }
          Err(reason) => return @host.reject(reason)
        }

        undef()
      })
    }),
  )
  |> ignore
  if truthy(prop(state, "nativeSource")) {
    native_files(
      panel,
      doc,
      view,
      prop(prop(item, "local"), "file"),
      dirty,
      alert,
    )
    |> ignore
    return dirty
  }
  let files : V = invoke(prop(prop(api_bindings, "dependency_8"), "section"), [
    panel,
  ])
  invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
    files,
    v("h3"),
    invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
      v("Source files"),
      v("来源文件"),
    ]),
  ])
  |> ignore
  if truthy(v(same(prop(state, "type"), v("batch")))) {
    put(
      invoke(prop(prop(api_bindings, "dependency_8"), "button"), [
        files,
        invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
          v("Part recipe"),
          v("单件配方"),
        ]),
        v(fn() -> V {
          return invoke(prop(prop(api_bindings, "dependency_8"), "download"), [
            combine(prop(def, "part"), v(".recipe.json")),
            invoke(prop(prop(api_bindings, "dependency_7"), "recipe"), [def]),
          ])
        }),
      ]),
      "className",
      v("d-source"),
    )
    |> ignore
  }
  put(
    invoke(prop(prop(api_bindings, "dependency_8"), "button"), [
      files,
      if truthy(reference) {
        invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
          v("Current layout"),
          v("当前布局"),
        ])
      } else if truthy(v(same(prop(state, "type"), v("batch")))) {
        invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
          v("Current batch request"),
          v("当前装配请求"),
        ])
      } else {
        invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
          v("Current recipe"),
          v("当前配方"),
        ])
      },
      v(fn() -> V {
        return invoke(prop(prop(api_bindings, "dependency_8"), "download"), [
          combine(prop(def, "part"), v(".source.json")),
          invoke(prop(prop(api_bindings, "dependency_7"), "activeSource"), [
            state,
          ]),
        ])
      }),
    ]),
    "className",
    v("d-source"),
  )
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
    files,
    v("p"),
    invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
      v(
        "Save design keeps the placement, original source and history. Standalone recipes carry only the definition.",
      ),
      v(
        "保存设计会保留位置、原始来源和历史。单件配方只包含定义。",
      ),
    ]),
  ])
  |> ignore
  return dirty
}

///|
fn decision_history(parent : V, doc : V) -> V {
  let group_8101 : V = doc
  let log : V = prop(group_8101, "log")
  for
    chapter in entries(
      sequence(
        spread([
          v(
            call(global_value("Array"), "from", [
              coalesce(prop(log, "chapters"), () => sequence([])),
            ]),
          ),
          sequence([log]),
        ]).cast(),
      ),
    ) {
    for row in entries(prop(chapter, "changes")) {
      for a in entries(prop(row, "actions")) {
        if same(prop(a, "kind"), v("assistedFeatures")) {
          let detail = invoke(
            prop(prop(api_bindings, "dependency_8"), "element"),
            [parent, v("details")],
          )
          let intent = prop(a, "intent")
          invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
            detail,
            v("summary"),
            combine(prop(a, "id"), combine(v(" · "), prop(intent, "model"))),
          ])
          |> ignore
          invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
            detail,
            v("p"),
            prop(intent, "request"),
          ])
          |> ignore
        }
        if truthy(v(same(prop(a, "kind"), v("decision")))) {
          invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
            parent,
            v("p"),
            prop(a, "value"),
          ])
          |> ignore
        }
        if truthy(
            v(
              !truthy(
                invoke(prop(prop(api_bindings, "dependency_1"), "isChoice"), [a]),
              ),
            ),
          ) {
          continue
        }
        let box : V = invoke(
          prop(prop(api_bindings, "dependency_8"), "element"),
          [parent, v("details")],
        )
        invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
          box,
          v("summary"),
          invoke(prop(prop(api_bindings, "dependency_1"), "choiceLabel"), [a]),
        ])
        |> ignore
        if truthy(prop(a, "trial")) {
          invoke(prop(prop(api_bindings, "dependency_0"), "historyTrial"), [
            box, doc, a,
          ])
          |> ignore
        }
        invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
          box,
          v("p"),
          invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
            v(
              "Compared distances at the parent revision · mm. A dash means unavailable.",
            ),
            v("当时比较的距离 · mm。横线表示无法取得结果。"),
          ]),
        ])
        |> ignore
        let names : V = sequence(
          spread([
            sequence([
              invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
                v("Original"),
                v("原版"),
              ]),
            ]),
            v(
              call(global_value("Array"), "from", [
                call(prop(prop(a, "proposal"), "alternatives"), "map", [
                  v(fn(x : V) -> V { return prop(x, "name") }),
                ]),
              ]),
            ),
          ]).cast(),
        )
        call(prop(a, "checks"), "forEach", [
          v(fn(c : V, i : V) -> V {
            invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
              box,
              v("p"),
              invoke(prop(prop(api_bindings, "dependency_6"), "goalText"), [c]),
            ])
            |> ignore
            call(names, "forEach", [
              v(fn(name : V, j : V) -> V {
                let line : V = invoke(
                  prop(prop(api_bindings, "dependency_8"), "element"),
                  [box, v("div"), undef(), v("d-comparison")],
                )
                invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
                  line,
                  v("span"),
                  name,
                ])
                |> ignore
                let value : V = lookup(lookup(prop(a, "values"), j), i)
                invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
                  line,
                  v("strong"),
                  if truthy(v(same(value, absent))) {
                    v("—")
                  } else {
                    invoke(prop(prop(api_bindings, "dependency_8"), "number"), [
                      value,
                    ])
                  },
                ])
                |> ignore
                undef()
              }),
            ])
            |> ignore
            undef()
          }),
        ])
        |> ignore
        invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
          box,
          v("p"),
          combine(
            combine(
              invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
                v("Parent"),
                v("父版本"),
              ]),
              v(" · "),
            ),
            prop(row, "parent"),
          ),
        ])
        |> ignore
        invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
          box,
          v("p"),
          combine(v("SHA-256 · "), prop(a, "sha256")),
        ])
        |> ignore
        invoke(prop(prop(api_bindings, "dependency_8"), "button"), [
          box,
          invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
            v("Download compared proposals"),
            v("下载当时的方案"),
          ]),
          v(fn() -> V {
            return invoke(
              prop(prop(api_bindings, "dependency_8"), "download"),
              [
                combine(
                  combine(
                    v("compared-"),
                    call(prop(row, "parent"), "slice", [v(0), v(10)]),
                  ),
                  v(".json"),
                ),
                prop(a, "proposal"),
              ],
            )
          }),
        ])
        |> ignore
      }
    }
  }
  undef()
}

///|
fn native_files(
  panel : V,
  doc : V,
  view : V,
  part_name : V,
  dirty : V,
  alert : V,
) -> V {
  let files : V = invoke(prop(prop(api_bindings, "dependency_8"), "section"), [
    panel,
  ])
  let group_9604 : V = doc
  let state : V = prop(group_9604, "state")
  let log : V = prop(group_9604, "log")
  let rows : V = call(
    sequence(
      spread([
        sequence([
          sequence([
            v("input-plan.json"),
            invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
              v("Building plan"),
              v("建筑方案"),
            ]),
          ]),
        ]),
        sequence([
          sequence([
            v("model.scene.json"),
            invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
              v("Editable scene"),
              v("可编辑场景"),
            ]),
          ]),
        ]),
        sequence([
          sequence([
            v("model.3mf"),
            invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
              v("Assembly · 3MF"),
              v("装配 · 3MF"),
            ]),
          ]),
        ]),
        sequence([
          sequence([
            v("model.glb"),
            invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
              v("Appearance · GLB"),
              v("外观 · GLB"),
            ]),
          ]),
        ]),
        sequence([
          sequence([
            v("model.stl"),
            invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
              v("Assembly surface · STL"),
              v("装配表面 · STL"),
            ]),
          ]),
        ]),
        sequence([
          sequence([
            part_name,
            invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
              v("Selected part · STL"),
              v("选中部件 · STL"),
            ]),
          ]),
        ]),
        v(
          call(global_value("Array"), "from", [
            call(
              call(
                call(global_value("Array"), "from", [
                  call(prop(view, "files"), "keys", []),
                ]),
                "filter",
                [v(fn(n : V) -> V { return call(n, "endsWith", [v(".png")]) })],
              ),
              "map",
              [v(fn(n : V) -> V { return sequence([n, n]) })],
            ),
          ]),
        ),
        sequence([
          sequence([
            v("scene-manifest.json"),
            invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
              v("Geometry report"),
              v("几何报告"),
            ]),
          ]),
        ]),
        sequence([
          sequence([
            v("native-evidence.json"),
            invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
              v("Native build evidence"),
              v("原生构建记录"),
            ]),
          ]),
        ]),
      ]).cast(),
    ),
    "filter",
    [
      v(fn(arg_0 : V) -> V {
        let group_10220 : V = arg_0
        let name : V = opt(group_10220, "0")
        return call(prop(view, "files"), "has", [name])
      }),
    ],
  )
  call(rows, "push", [
    sequence([
      v("lineage.json"),
      invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
        v("Revision and file hashes"),
        v("修订与文件摘要"),
      ]),
    ]),
  ])
  |> ignore
  let choice : V = invoke(prop(prop(api_bindings, "dependency_8"), "select"), [
    files,
    invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
      v("Review file"),
      v("审查文件"),
    ]),
    rows,
  ])
  put(
    invoke(prop(prop(api_bindings, "dependency_8"), "button"), [
      files,
      invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
        v("Download file"),
        v("下载文件"),
      ]),
      v(fn() -> V {
        if truthy(invoke(dirty, [])) {
          return invoke(alert, [
            invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
              v("Preview and apply pending edits before downloading."),
              v("请先预览并应用未提交的修改，再下载文件。"),
            ]),
          ])
        }
        let name : V = prop(choice, "value")
        invoke(prop(prop(api_bindings, "dependency_8"), "download"), [
          name,
          if truthy(v(same(name, v("lineage.json")))) {
            merge([
              obj([]),
              prop(view, "lineage"),
              obj([
                ("revision", prop(log, "head")),
                ("source_sha256", prop(log, "source_sha256")),
              ]),
            ])
          } else {
            call(prop(view, "files"), "get", [name])
          },
        ])
        |> ignore
        undef()
      }),
    ]),
    "className",
    v("d-source"),
  )
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
    files,
    v("p"),
    invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
      v(
        "Measurements use the STL surface. Save design keeps source and history.",
      ),
      v(
        "测量使用 STL 表面。保存设计会保留原始来源与历史。",
      ),
    ]),
  ])
  |> ignore
  if truthy(v(same(prop(state, "type"), v("building")))) {
    let details : V = invoke(
      prop(prop(api_bindings, "dependency_8"), "element"),
      [files, v("details")],
    )
    invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
      details,
      v("summary"),
      invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
        v("Unverified assumptions"),
        v("待核实事项"),
      ]),
    ])
    |> ignore
    for text in entries(prop(prop(state, "nativeSource"), "unknowns")) {
      invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
        details,
        v("p"),
        text,
      ])
      |> ignore
    }
  }
  undef()
}

///|
fn history_panel(
  panel : V,
  doc : V,
  original : V,
  restore : V,
  continue_history : V,
  locate : V,
) -> V {
  let block : V = invoke(prop(prop(api_bindings, "dependency_8"), "section"), [
    panel,
  ])
  let group_11443 : V = doc
  let log : V = prop(group_11443, "log")
  let state : V = prop(group_11443, "state")
  invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
    block,
    v("h3"),
    invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
      v("Changes from original"),
      v("与原版比较"),
    ]),
  ])
  |> ignore
  changes(block, original, state) |> ignore
  if truthy(
      then_value(v(!truthy(prop(prop(log, "changes"), "length"))), () => {
        v(!truthy(opt(prop(log, "chapters"), "length")))
      }),
    ) {
    invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
      block,
      v("p"),
      invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
        v("No revision to compare yet."),
        v("尚无可比较的版本。"),
      ]),
    ])
    |> ignore
  }
  invoke(prop(prop(api_bindings, "dependency_6"), "reviewList"), [
    block,
    doc,
    undef(),
    prop(state, "checks"),
    locate,
  ])
  |> ignore
  if truthy(prop(prop(state, "decisions"), "length")) {
    invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
      block,
      v("h3"),
      invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
        v("Choices"),
        v("方案记录"),
      ]),
    ])
    |> ignore
    decision_history(block, doc) |> ignore
  }
  for x in entries(coalesce(prop(state, "detached"), () => sequence([]))) {
    invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
      block,
      v("p"),
      combine(
        combine(
          combine(
            combine(
              invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
                v("Unresolved after deletion"),
                v("移除后未判定"),
              ]),
              v(" · "),
            ),
            prop(x, "part"),
          ),
          v(" · "),
        ),
        call(
          call(
            sequence([
              prop(prop(x, "rule"), "id"),
              prop(prop(x, "rule"), "middle"),
              prop(prop(x, "rule"), "other"),
            ]),
            "filter",
            [global_value("Boolean")],
          ),
          "join",
          [v(" / ")],
        ),
      ),
    ])
    |> ignore
  }
  if truthy(prop(prop(original, "ids"), "length")) {
    invoke(prop(prop(api_bindings, "dependency_8"), "button"), [
      block,
      invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
        v("Download original"),
        v("下载原版"),
      ]),
      v(fn() -> V {
        return invoke(prop(prop(api_bindings, "dependency_8"), "download"), [
          combine(prop(prop(state, "request"), "project"), v(".original.json")),
          prop(log, "source"),
        ])
      }),
    ])
    |> ignore
  }
  let history : V = invoke(
    prop(prop(api_bindings, "dependency_8"), "section"),
    [panel],
  )
  invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
    history,
    v("h3"),
    combine(
      combine(
        combine(
          invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
            v("Local revisions"),
            v("本地修订"),
          ]),
          v(" · "),
        ),
        prop(prop(log, "changes"), "length"),
      ),
      v("/128"),
    ),
  ])
  |> ignore
  if truthy(opt(prop(log, "chapters"), "length")) {
    let past : V = invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
      history,
      v("details"),
    ])
    invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
      past,
      v("summary"),
      combine(
        combine(
          invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
            v("Previous chapters"),
            v("历史章节"),
          ]),
          v(" · "),
        ),
        prop(prop(log, "chapters"), "length"),
      ),
    ])
    |> ignore
    for element_12634 in entries(call(prop(log, "chapters"), "entries", [])) {
      let group_12634 : V = element_12634
      let i : V = opt(group_12634, "0")
      let part : V = opt(group_12634, "1")
      invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
        past,
        v("p"),
        combine(
          combine(
            combine(
              combine(
                combine(
                  invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
                    v("Chapter "),
                    v("章节 "),
                  ]),
                  combine(i, v(1)),
                ),
                v(" · "),
              ),
              prop(prop(part, "changes"), "length"),
            ),
            invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
              v(" edits · previous design SHA-256 "),
              v(" 次修订 · 上一设计 SHA-256 "),
            ]),
          ),
          prop(part, "previous"),
        ),
      ])
      |> ignore
    }
  }
  if truthy(
      then_value(prop(prop(log, "changes"), "length"), () => {
        v(
          number(coalesce(opt(prop(log, "chapters"), "length"), () => v(0))) <
          32.0,
        )
      }),
    ) {
    let start : V = invoke(
      prop(prop(api_bindings, "dependency_8"), "element"),
      [history, v("details")],
    )
    put(start, "open", v(scalar(prop(log, "changes"), "length") >= 128.0))
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
      start,
      v("summary"),
      invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
        v("Continue in a new chapter"),
        v("在新章节继续"),
      ]),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
      start,
      v("p"),
      invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
        v(
          "Keep the earlier journal, checks and choices. Undo starts here. Save a copy to keep the earlier undo history separately.",
        ),
        v(
          "保留此前的记录、检查和选择。撤销从新章节开始。如需单独回退旧版本，请先保存副本。",
        ),
      ]),
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_8"), "button"), [
      start,
      invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
        v("Start chapter"),
        v("开启新章节"),
      ]),
      continue_history,
    ])
    |> ignore
  }
  for i = prop(prop(log, "changes"), "length")
      truthy(v(number(i) >= 0.0))
      i = v(number(i) - 1.0) {
    let change : V = lookup(prop(log, "changes"), v(number(i) - 1.0))
    let b : V = invoke(prop(prop(api_bindings, "dependency_8"), "button"), [
      history,
      if truthy(change) {
        combine(
          combine(combine(v("r"), i), v(" · ")),
          call(
            call(prop(change, "actions"), "map", [
              v(fn(a : V) -> V {
                return combine(
                  combine(prop(a, "id"), v(" ")),
                  invoke(
                    prop(prop(api_bindings, "dependency_8"), "fieldName"),
                    [prop(a, "kind")],
                  ),
                )
              }),
            ]),
            "join",
            [v(", ")],
          ),
        )
      } else if truthy(opt(prop(log, "chapters"), "length")) {
        invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
          v("Chapter start"),
          v("章节起点"),
        ])
      } else {
        invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
          v("Original"),
          v("原版"),
        ])
      },
      v(fn() -> V { return invoke(restore, [i]) }),
    ])
    put(b, "disabled", v(same(i, prop(prop(log, "changes"), "length"))))
    |> ignore
    put(b, "className", v("d-source")) |> ignore
  }
  let refs : V = invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
    history,
    v("details"),
  ])
  invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
    refs,
    v("summary"),
    v("SHA-256"),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
    refs,
    v("p"),
    combine(
      combine(
        invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
          v("Source"),
          v("来源"),
        ]),
        v(" · "),
      ),
      prop(log, "source_sha256"),
    ),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
    refs,
    v("p"),
    combine(
      combine(
        invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
          v("Parent"),
          v("父版本"),
        ]),
        v(" · "),
      ),
      coalesce(
        coalesce(opt(call(prop(log, "changes"), "at", [v(-1.0)]), "parent"), () => {
          opt(
            optional_method(
              opt(
                optional_method(prop(log, "chapters"), "at", [v(-1.0)]),
                "changes",
              ),
              "at",
              [v(-1.0)],
            ),
            "digest",
          )
        }),
        () => v("—"),
      ),
    ),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_8"), "element"), [
    refs,
    v("p"),
    combine(
      combine(
        invoke(prop(prop(api_bindings, "dependency_8"), "local"), [
          v("Current"),
          v("当前"),
        ]),
        v(" · "),
      ),
      prop(log, "head"),
    ),
  ])
  |> ignore
  undef()
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  terms.val = obj([
    ("added", v("新增对象")),
    ("removed", v("移除对象")),
    ("geometry", v("几何")),
    ("sections", v("剖面")),
    ("assembly", v("装配")),
    ("surface checks", v("表面检查")),
    ("mass", v("质量")),
    ("inventory", v("清单")),
    ("placed count", v("放置数")),
    ("mass totals", v("总质量")),
    ("assembly order", v("装配顺序")),
    ("variant", v("单件变体")),
    ("scope", v("几何用途或基准")),
    ("shape", v("形状")),
    ("placement", v("位置")),
    ("density", v("密度")),
    ("quantity", v("数量")),
    ("order", v("顺序")),
  ])
  obj([
    ("changes", v(changes)),
    ("editPanel", v(edit_panel)),
    ("historyPanel", v(history_panel)),
  ])
}
