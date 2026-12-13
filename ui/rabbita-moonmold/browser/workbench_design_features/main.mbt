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
  scalar,
  absent,
}

///|
let api_bindings : V = obj([])

///|
fn feature_editor(group_value : V, state : V, def : V, id : V, values : V) -> V {
  let mut choose : V = undef()
  let mut sync : V = undef()
  let mut filter : V = undef()
  let params : V = invoke(
    prop(prop(api_bindings, "dependency_0"), "parameters"),
    [state, def],
  )
  if truthy(v(!truthy(prop(params, "length")))) {
    return undef()
  }
  let ids : V = call(prop(state, "ids"), "filter", [
    v(fn(_key : V, i : V) -> V {
      return v(
        same(
          prop(
            lookup(
              prop(prop(prop(state, "request"), "assembly"), "instances"),
              i,
            ),
            "part",
          ),
          prop(def, "part"),
        ),
      )
    }),
  ])
  if truthy(v(scalar(ids, "length") > 1.0)) {
    invoke(prop(prop(api_bindings, "dependency_1"), "element"), [
      group_value,
      v("p"),
      combine(
        invoke(prop(prop(api_bindings, "dependency_1"), "local"), [
          v("Shared by "),
          v("共享实例 "),
        ]),
        call(ids, "join", [v(", ")]),
      ),
    ])
    |> ignore
    if truthy(
        then_value(
          then_value(v(same(prop(state, "type"), v("batch"))), () => {
            call(prop(prop(state, "request"), "parts"), "includes", [def])
          }),
          () => v(number(prop(def, "quantity")) > 1.0),
        ),
      ) {
      let variant : V = invoke(
        prop(prop(api_bindings, "dependency_1"), "element"),
        [group_value, v("details")],
      )
      invoke(prop(prop(api_bindings, "dependency_1"), "element"), [
        variant,
        v("summary"),
        invoke(prop(prop(api_bindings, "dependency_1"), "local"), [
          v("Make a local variant"),
          v("创建单件变体"),
        ]),
      ])
      |> ignore
      invoke(prop(prop(api_bindings, "dependency_1"), "element"), [
        variant,
        v("p"),
        invoke(prop(prop(api_bindings, "dependency_1"), "local"), [
          v(
            "Assign one unit to a new definition before editing its shape. Total quantity stays the same.",
          ),
          v(
            "从原清单分配一件给新定义，再修改其形状。总数量不变。",
          ),
        ]),
      ])
      |> ignore
      let name : V = invoke(prop(prop(api_bindings, "dependency_1"), "field"), [
        variant,
        invoke(prop(prop(api_bindings, "dependency_1"), "local"), [
          v("New part identifier"),
          v("新零件标识"),
        ]),
        v(""),
        v("text"),
      ])
      call(values, "push", [
        v(fn() -> V {
          return if truthy(call(prop(name, "value"), "trim", [])) {
            obj([
              ("kind", v("variant")),
              ("id", id),
              ("value", call(prop(name, "value"), "trim", [])),
            ])
          } else {
            absent
          }
        }),
      ])
      |> ignore
    }
  }
  let bindings_value : V = call(prop(state, "features"), "filter", [
    v(fn(f : V) -> V { return v(same(prop(f, "part"), prop(def, "part"))) }),
  ])
  let aliases : V = make(global_value("Map"), [
    call(bindings_value, "map", [
      v(fn(f : V) -> V { return sequence([prop(f, "field"), prop(f, "name")]) }),
    ]),
  ])
  let changes : V = make(global_value("Map"), [])
  let names : V = make(global_value("Map"), [])
  let opts : V = call(params, "map", [
    v(fn(p : V, i : V) -> V {
      return sequence([
        i,
        combine(
          combine(combine(i, v(1)), v(" · ")),
          invoke(prop(prop(api_bindings, "dependency_1"), "fieldName"), [
            prop(p, "label"),
          ]),
        ),
      ])
    }),
  ])
  let search : V = if truthy(v(scalar(params, "length") > 12.0)) {
    invoke(prop(prop(api_bindings, "dependency_1"), "field"), [
      group_value,
      invoke(prop(prop(api_bindings, "dependency_1"), "local"), [
        v("Find a parameter"),
        v("搜索参数"),
      ]),
      v(""),
      v("search"),
    ])
  } else {
    absent
  }
  if truthy(prop(bindings_value, "length")) {
    let pins : V = invoke(prop(prop(api_bindings, "dependency_1"), "element"), [
      group_value,
      v("div"),
      undef(),
      v("d-row"),
    ])
    for f in entries(bindings_value) {
      invoke(prop(prop(api_bindings, "dependency_1"), "button"), [
        pins,
        combine(combine(prop(f, "name"), v(" · ")), prop(f, "unit")),
        v(fn() -> V {
          if truthy(search) {
            put(search, "value", v("")) |> ignore
            invoke(filter, []) |> ignore
          }
          put(
            choose,
            "value",
            invoke(global_value("String"), [prop(f, "field")]),
          )
          |> ignore
          invoke(sync, []) |> ignore
          undef()
        }),
      ])
      |> ignore
    }
  } else if truthy(search) {
    invoke(prop(prop(api_bindings, "dependency_1"), "element"), [
      group_value,
      v("p"),
      invoke(prop(prop(api_bindings, "dependency_1"), "local"), [
        v("No named dimensions yet. Select a source parameter to name it."),
        v("尚无命名尺寸。选择源参数后可为其命名。"),
      ]),
    ])
    |> ignore
  }
  choose = invoke(prop(prop(api_bindings, "dependency_1"), "select"), [
    group_value,
    invoke(prop(prop(api_bindings, "dependency_1"), "local"), [
      v("Parameter"),
      v("参数"),
    ]),
    opts,
  ])
  let value : V = invoke(prop(prop(api_bindings, "dependency_1"), "field"), [
    group_value,
    invoke(prop(prop(api_bindings, "dependency_1"), "local"), [
      v("New value"),
      v("新数值"),
    ]),
    prop(lookup(params, v(0)), "value"),
  ])
  let label : V = invoke(prop(prop(api_bindings, "dependency_1"), "element"), [
    group_value,
    v("details"),
  ])
  invoke(prop(prop(api_bindings, "dependency_1"), "element"), [
    label,
    v("summary"),
    invoke(prop(prop(api_bindings, "dependency_1"), "local"), [
      v("Name this dimension"),
      v("为此尺寸命名"),
    ]),
  ])
  |> ignore
  let name : V = invoke(prop(prop(api_bindings, "dependency_1"), "field"), [
    label,
    invoke(prop(prop(api_bindings, "dependency_1"), "local"), [
      v("Dimension name"),
      v("尺寸名称"),
    ]),
    v(""),
    v("text"),
  ])
  let count : V = invoke(prop(prop(api_bindings, "dependency_1"), "element"), [
    group_value,
    v("small"),
  ])
  sync = v(fn() -> V {
    let missing : V = fallback(prop(choose, "disabled"), () => {
      v(number(prop(choose, "selectedIndex")) < 0.0)
    })
    put(value, "disabled", put(name, "disabled", missing)) |> ignore
    if truthy(missing) {
      put(value, "value", put(name, "value", v(""))) |> ignore
      return undef()
    }
    let i : V = invoke(global_value("Number"), [prop(choose, "value")])
    put(
      value,
      "value",
      coalesce(call(changes, "get", [i]), () => prop(lookup(params, i), "value")),
    )
    |> ignore
    put(
      name,
      "value",
      coalesce(
        coalesce(call(names, "get", [i]), () => call(aliases, "get", [i])),
        () => v(""),
      ),
    )
    |> ignore
    undef()
  })
  filter = v(fn() -> V {
    let q : V = call(call(prop(search, "value"), "trim", []), "toLowerCase", [])
    let list : V = call(opts, "filter", [
      v(fn(arg_0 : V) -> V {
        let group_2978 : V = arg_0
        let i : V = opt(group_2978, "0")
        let text : V = opt(group_2978, "1")
        return call(
          call(
            combine(
              combine(text, v(" ")),
              coalesce(call(aliases, "get", [i]), () => v("")),
            ),
            "toLowerCase",
            [],
          ),
          "includes",
          [q],
        )
      }),
    ])
    call(
      choose,
      "replaceChildren",
      spread([
        v(
          call(global_value("Array"), "from", [
            call(list, "map", [
              v(fn(arg_0 : V) -> V {
                let group_3110 : V = arg_0
                let i : V = opt(group_3110, "0")
                let text : V = opt(group_3110, "1")
                return make(@host.global_value("Option"), [text, i])
              }),
            ]),
          ]),
        ),
      ]).cast(),
    )
    |> ignore
    put(choose, "disabled", v(!truthy(prop(list, "length")))) |> ignore
    if truthy(v(!truthy(prop(list, "length")))) {
      call(choose, "add", [
        make(@host.global_value("Option"), [
          invoke(prop(prop(api_bindings, "dependency_1"), "local"), [
            v("No matching parameter"),
            v("没有匹配参数"),
          ]),
          v(""),
        ]),
      ])
      |> ignore
    }
    put(choose, "selectedIndex", v(0)) |> ignore
    invoke(sync, []) |> ignore
    undef()
  })
  if truthy(search) {
    put(search, "oninput", filter) |> ignore
  }
  if truthy(prop(bindings_value, "length")) {
    put(
      choose,
      "value",
      invoke(global_value("String"), [
        prop(lookup(bindings_value, v(0)), "field"),
      ]),
    )
    |> ignore
  }
  put(choose, "onchange", sync) |> ignore
  invoke(sync, []) |> ignore
  fn changed() -> V {
    let indexes : V = sequence(
      spread([
        v(
          call(global_value("Array"), "from", [
            make(global_value("Set"), [
              sequence(
                spread([
                  v(
                    call(global_value("Array"), "from", [
                      call(names, "keys", []),
                    ]),
                  ),
                  v(
                    call(global_value("Array"), "from", [
                      call(changes, "keys", []),
                    ]),
                  ),
                ]).cast(),
              ),
            ]),
          ]),
        ),
      ]).cast(),
    )
    put(
      count,
      "textContent",
      if truthy(prop(indexes, "length")) {
        combine(
          invoke(prop(prop(api_bindings, "dependency_1"), "local"), [
            v("Changed parameters · "),
            v("已修改参数 · "),
          ]),
          call(
            call(indexes, "map", [v(fn(i : V) -> V { return combine(i, v(1)) })]),
            "join",
            [v(", ")],
          ),
        )
      } else {
        v("")
      },
    )
    |> ignore
    undef()
  }
  put(
    name,
    "oninput",
    v(fn() -> V {
      let i : V = invoke(global_value("Number"), [prop(choose, "value")])
      let v_value : V = call(prop(name, "value"), "trim", [])
      if truthy(
          v(same(v_value, coalesce(call(aliases, "get", [i]), () => v("")))),
        ) {
        call(names, "delete", [i]) |> ignore
      } else {
        call(names, "set", [i, v_value]) |> ignore
      }
      changed() |> ignore
      undef()
    }),
  )
  |> ignore
  put(
    value,
    "oninput",
    v(fn() -> V {
      let i : V = invoke(global_value("Number"), [prop(choose, "value")])
      if truthy(
          v(
            same(prop(value, "valueAsNumber"), prop(lookup(params, i), "value")),
          ),
        ) {
        call(changes, "delete", [i]) |> ignore
      } else {
        call(changes, "set", [i, prop(value, "value")]) |> ignore
      }
      changed() |> ignore
      undef()
    }),
  )
  |> ignore
  call(values, "push", [
    v(fn() -> V {
      return sequence(
        spread([
          v(
            call(global_value("Array"), "from", [
              call(
                sequence(
                  spread([v(call(global_value("Array"), "from", [names]))]).cast(),
                ),
                "map",
                [
                  v(fn(arg_0 : V) -> V {
                    let group_4131 : V = arg_0
                    let field : V = opt(group_4131, "0")
                    let value : V = opt(group_4131, "1")
                    return obj([
                      ("kind", v("feature")),
                      ("id", id),
                      ("field", field),
                      ("value", value),
                    ])
                  }),
                ],
              ),
            ]),
          ),
          v(
            call(global_value("Array"), "from", [
              call(
                sequence(
                  spread([v(call(global_value("Array"), "from", [changes]))]).cast(),
                ),
                "map",
                [
                  v(fn(arg_0 : V) -> V {
                    let group_4246 : V = arg_0
                    let field : V = opt(group_4246, "0")
                    let v_value : V = opt(group_4246, "1")
                    return obj([
                      ("id", id),
                      ("kind", v("parameter")),
                      ("field", field),
                      (
                        "value",
                        if truthy(v(same(v_value, v("")))) {
                          global_value("NaN")
                        } else {
                          invoke(global_value("Number"), [v_value])
                        },
                      ),
                    ])
                  }),
                ],
              ),
            ]),
          ),
        ]).cast(),
      )
    }),
  ])
  |> ignore
  undef()
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([("featureEditor", v(feature_editor))])
}
