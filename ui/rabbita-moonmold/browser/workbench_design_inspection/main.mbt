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
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  fallback,
  coalesce,
  then_value,
  optional_method,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
#export_name("method__Search__reset__0")
pub fn search_reset(receiver : V) -> V {
  optional_method(receiver, "reject", [
    make(global_value("DOMException"), [v("Cancelled"), v("AbortError")]),
  ])
  |> ignore
  put(receiver, "reject", absent) |> ignore
  optional_method(prop(receiver, "worker"), "terminate", []) |> ignore
  put(receiver, "worker", absent) |> ignore
  put(receiver, "last", make(global_value("Map"), [])) |> ignore
  undef()
}

///|
#export_name("method__Search__run__2")
pub fn search_run(receiver : V, view : V, check : V) -> V {
  if truthy(v(!truthy(prop(receiver, "worker")))) {
    call(receiver, "reset", []) |> ignore
    put(
      receiver,
      "worker",
      make(global_value("Worker"), [
        v("/workbench/design/search-worker.mjs"),
        obj([("type", v("module"))]),
      ]),
    )
    |> ignore
  }
  let next : V = make(global_value("Map"), [])
  let updates : V = sequence([])
  for id in entries(sequence([prop(check, "id"), prop(check, "other")])) {
    let part : V = call(prop(view, "world"), "get", [id])
    if truthy(prop(prop(part, "local"), "overview")) {
      return throw_value(
        invoke(global_value("Error"), [
          v("Original mesh required for inspection."),
        ]),
      )
    }
    call(next, "set", [id, part]) |> ignore
    if truthy(v(!same(call(prop(receiver, "last"), "get", [id]), part))) {
      call(updates, "push", [
        obj([
          ("id", id),
          ("vertices", prop(part, "vertices")),
          ("triangles", prop(part, "triangles")),
        ]),
      ])
      |> ignore
    }
  }
  return make(global_value("Promise"), [
    v(fn(resolve : V, reject : V) -> V {
      put(receiver, "reject", reject) |> ignore
      let fail : V = v(fn(message : V) -> V {
        put(receiver, "reject", absent) |> ignore
        call(receiver, "reset", []) |> ignore
        invoke(reject, [invoke(global_value("Error"), [message])]) |> ignore
        undef()
      })
      put(
        prop(receiver, "worker"),
        "onerror",
        v(fn(e : V) -> V { return invoke(fail, [prop(e, "message")]) }),
      )
      |> ignore
      put(
        prop(receiver, "worker"),
        "onmessage",
        v(fn(arg_0 : V) -> V {
          let group_1629 : V = arg_0
          let data : V = prop(group_1629, "data")
          if truthy(prop(data, "error")) {
            return invoke(fail, [prop(data, "error")])
          }
          put(receiver, "reject", absent) |> ignore
          put(receiver, "last", next) |> ignore
          invoke(resolve, [prop(data, "result")]) |> ignore
          undef()
        }),
      )
      |> ignore
      call(prop(receiver, "worker"), "postMessage", [
        obj([("check", check), ("updates", updates)]),
      ])
      |> ignore
      undef()
    }),
  ])
}

///|
#export_name("ctor__Search__Object__0")
pub fn search_init(_receiver : V) -> V {
  undef()
}

///|
let zh : Ref[V] = Ref(undef())

///|
fn inspect_panel(
  panel : V,
  doc : V,
  id : V,
  report : V,
  measure : V,
  view : V,
  compare : V,
) -> V {
  let group_2471 : V = doc
  let state : V = prop(group_2471, "state")
  let part : V = invoke(prop(prop(api_bindings, "dependency_5"), "section"), [
    panel,
  ])
  let options : V = call(prop(state, "ids"), "flatMap", [
    v(fn(key : V, i : V) -> V {
      return if truthy(v(same(id, key))) {
        sequence([])
      } else {
        sequence([
          sequence([
            key,
            combine(
              combine(
                prop(
                  lookup(
                    prop(prop(prop(state, "request"), "assembly"), "instances"),
                    i,
                  ),
                  "part",
                ),
                v(" · "),
              ),
              key,
            ),
          ]),
        ])
      }
    }),
  ])
  invoke(prop(prop(api_bindings, "dependency_5"), "element"), [
    part,
    v("h3"),
    invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
      v("Check a relationship"),
      v("检查零件关系"),
    ]),
  ])
  |> ignore
  if truthy(v(!truthy(prop(options, "length")))) {
    invoke(prop(prop(api_bindings, "dependency_5"), "element"), [
      part,
      v("p"),
      invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
        v("Open an assembly with at least two instances."),
        v("请打开至少包含两个实例的装配。"),
      ]),
    ])
    |> ignore
    return undef()
  }
  let other : V = invoke(prop(prop(api_bindings, "dependency_5"), "select"), [
    part,
    invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
      v("Second instance"),
      v("第二个实例"),
    ]),
    options,
  ])
  let intent : V = invoke(prop(prop(api_bindings, "dependency_5"), "select"), [
    part,
    invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
      v("Purpose"),
      v("目标"),
    ]),
    sequence([
      sequence([
        v("observe"),
        invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
          v("Observe distance"),
          v("观察距离"),
        ]),
      ]),
      sequence([
        v("clearance"),
        invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
          v("Minimum gap"),
          v("最小间距"),
        ]),
      ]),
      sequence([
        v("range"),
        invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
          v("Allowed range"),
          v("允许区间"),
        ]),
      ]),
      sequence([
        v("contact"),
        invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
          v("Intended contact"),
          v("预期接触"),
        ]),
      ]),
      sequence([
        v("axisGap"),
        invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
          v("Directional gap"),
          v("定向间距"),
        ]),
      ]),
    ]),
  ])
  let minimum : V = invoke(prop(prop(api_bindings, "dependency_5"), "field"), [
    part,
    invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
      v("Minimum · mm"),
      v("最小值 · mm"),
    ]),
    v(0),
  ])
  put(minimum, "min", v(0)) |> ignore
  let range_fields : V = invoke(
    prop(prop(api_bindings, "dependency_5"), "element"),
    [part, v("div")],
  )
  let maximum : V = invoke(prop(prop(api_bindings, "dependency_5"), "field"), [
    range_fields,
    invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
      v("Maximum · mm"),
      v("最大值 · mm"),
    ]),
    v(0),
  ])
  let preferred : V = invoke(
    prop(prop(api_bindings, "dependency_5"), "field"),
    [
      range_fields,
      invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
        v("Preferred · mm (optional)"),
        v("偏好值 · mm（可选）"),
      ]),
      v(""),
    ],
  )
  put(preferred, "required", v(false)) |> ignore
  invoke(prop(prop(api_bindings, "dependency_5"), "element"), [
    range_fields,
    v("p"),
    invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
      v(
        "Inclusive limits. Equal limits specify an exact nominal. A preference is optional.",
      ),
      v(
        "含上下限。两端相等表示指定名义值。偏好值仅供比较。",
      ),
    ]),
  ])
  |> ignore
  let axis_fields : V = invoke(
    prop(prop(api_bindings, "dependency_5"), "element"),
    [part, v("div")],
  )
  let name : V = invoke(prop(prop(api_bindings, "dependency_5"), "field"), [
    axis_fields,
    invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
      v("Goal name"),
      v("目标名称"),
    ]),
    v(""),
    v("text"),
  ])
  let basis : V = invoke(prop(prop(api_bindings, "dependency_5"), "select"), [
    axis_fields,
    invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
      v("Reference surfaces"),
      v("参考面"),
    ]),
    sequence([
      sequence([
        v("boxes"),
        invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
          v("Full box faces"),
          v("完整长方体表面"),
        ]),
      ]),
      sequence([
        v("nominal"),
        invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
          v("Declared nominal planes"),
          v("已定义的名义基准面"),
        ]),
      ]),
    ]),
  ])
  let axis : V = invoke(prop(prop(api_bindings, "dependency_5"), "select"), [
    axis_fields,
    invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
      v("Gap axis"),
      v("间距方向"),
    ]),
    prop(prop(api_bindings, "dependency_3"), "axes"),
  ])
  let rect : V = invoke(prop(prop(api_bindings, "dependency_3"), "extent"), [
    axis_fields,
    axis,
    invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
      v("Required footprint"),
      v("要求覆盖的矩形"),
    ]),
  ])
  invoke(prop(prop(api_bindings, "dependency_5"), "element"), [
    axis_fields,
    v("p"),
    invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
      v(
        "B minus A along the world axis. Both faces must span the rectangle. Define nominal planes in Edit.",
      ),
      v(
        "沿世界坐标轴从 A 到 B。两面均需覆盖指定矩形。名义基准面可在编辑中定义。",
      ),
    ]),
  ])
  |> ignore
  let note : V = invoke(prop(prop(api_bindings, "dependency_5"), "element"), [
    part,
    v("p"),
  ])
  let previous : V = call(prop(state, "checks"), "filter", [
    v(fn(c : V) -> V { return v(same(prop(c, "id"), id)) }),
  ])
  let current_value : V = coalesce(opt(report, "check"), () => {
    call(previous, "at", [v(-1.0)])
  })
  if truthy(current_value) {
    put(other, "value", prop(current_value, "other")) |> ignore
  }
  let changes : V = invoke(
    prop(prop(api_bindings, "dependency_5"), "element"),
    [part, v("p")],
  )
  fn update() -> V {
    let saved : V = call(previous, "find", [
      v(fn(c : V) -> V {
        return then_value(
          then_value(
            invoke(prop(prop(api_bindings, "dependency_1"), "surface"), [c]),
            () => v(same(prop(c, "other"), prop(other, "value"))),
          ),
          () => v(!same(prop(c, "purpose"), v("observe"))),
        )
      }),
    ])
    put(
      changes,
      "hidden",
      fallback(v(!truthy(saved)), () => {
        v(!same(prop(intent, "value"), v("observe")))
      }),
    )
    |> ignore
    put(
      changes,
      "textContent",
      invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
        v("Measuring again keeps the saved requirement."),
        v("再次测量会保留已存要求。"),
      ]),
    )
    |> ignore
    let directional : V = v(same(prop(intent, "value"), v("axisGap")))
    put(range_fields, "hidden", v(!same(prop(intent, "value"), v("range"))))
    |> ignore
    put(
      prop(minimum, "parentElement"),
      "hidden",
      then_value(
        then_value(v(!truthy(directional)), () => prop(range_fields, "hidden")),
        () => v(!same(prop(intent, "value"), v("clearance"))),
      ),
    )
    |> ignore
    put(axis_fields, "hidden", v(!truthy(directional))) |> ignore
    put(
      note,
      "textContent",
      call(
        call(sequence([id, prop(other, "value")]), "map", [
          v(fn(k : V) -> V {
            return combine(
              combine(k, v(" · ")),
              invoke(prop(prop(api_bindings, "dependency_5"), "fieldName"), [
                invoke(prop(prop(api_bindings, "dependency_4"), "role"), [
                  state, k,
                ]),
              ]),
            )
          }),
        ]),
        "join",
        [v(" → ")],
      ),
    )
    |> ignore
    undef()
  }
  fn populate(value : V) -> V {
    put(
      intent,
      "value",
      if truthy(v(same(opt(value, "kind"), v("range")))) {
        v("range")
      } else if truthy(v(same(opt(value, "kind"), v("axisGap")))) {
        v("axisGap")
      } else {
        coalesce(opt(value, "purpose"), () => v("observe"))
      },
    )
    |> ignore
    put(
      maximum,
      "value",
      coalesce(coalesce(opt(value, "maximum"), () => opt(value, "minimum")), () => {
        v(0)
      }),
    )
    |> ignore
    put(preferred, "value", coalesce(opt(value, "preferred"), () => v("")))
    |> ignore
    put(minimum, "value", coalesce(opt(value, "minimum"), () => v(0))) |> ignore
    put(name, "value", coalesce(opt(value, "name"), () => v(""))) |> ignore
    put(basis, "value", coalesce(opt(value, "basis"), () => v("boxes")))
    |> ignore
    put(axis, "value", coalesce(opt(value, "axis"), () => v("z"))) |> ignore
    call(axis, "dispatchEvent", [make(global_value("Event"), [v("change")])])
    |> ignore
    put(
      rect,
      "value",
      coalesce(optional_method(opt(value, "footprint"), "join", [v(", ")]), () => {
        v("")
      }),
    )
    |> ignore
    update() |> ignore
    undef()
  }
  populate(current_value) |> ignore
  let output : V = invoke(prop(prop(api_bindings, "dependency_5"), "section"), [
    panel,
  ])
  let clear : V = v(fn() -> V {
    if truthy(v(!truthy(prop(output, "hidden")))) {
      put(output, "hidden", v(true)) |> ignore
      invoke(measure, [absent]) |> ignore
    }
    undef()
  })
  put(
    other,
    "onchange",
    v(fn() -> V {
      populate(
        call(previous, "findLast", [
          v(fn(c : V) -> V {
            return v(same(prop(c, "other"), prop(other, "value")))
          }),
        ]),
      )
      |> ignore
      invoke(clear, []) |> ignore
      undef()
    }),
  )
  |> ignore
  put(
    intent,
    "onchange",
    v(fn() -> V {
      update() |> ignore
      invoke(clear, []) |> ignore
      undef()
    }),
  )
  |> ignore
  put(minimum, "oninput", clear) |> ignore
  put(range_fields, "oninput", clear) |> ignore
  put(axis_fields, "oninput", clear) |> ignore
  invoke(prop(prop(api_bindings, "dependency_5"), "button"), [
    part,
    invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
      v("Measure & remember"),
      v("测量并记录"),
    ]),
    v(fn() -> V {
      if truthy(
          then_value(
            v(!truthy(prop(prop(minimum, "parentElement"), "hidden"))),
            () => v(!truthy(call(minimum, "reportValidity", []))),
          ),
        ) {
        return undef()
      }
      let directional : V = v(same(prop(intent, "value"), v("axisGap")))
      let range : V = v(same(prop(intent, "value"), v("range")))
      if truthy(range) {
        put(maximum, "min", prop(minimum, "value")) |> ignore
        put(preferred, "min", prop(minimum, "value")) |> ignore
        put(preferred, "max", prop(maximum, "value")) |> ignore
        if truthy(
            fallback(v(!truthy(call(maximum, "reportValidity", []))), () => {
              v(!truthy(call(preferred, "reportValidity", [])))
            }),
          ) {
          return undef()
        }
      }
      let check : V = if truthy(range) {
        obj([
          ("kind", v("range")),
          ("id", id),
          ("other", prop(other, "value")),
          ("purpose", v("clearance")),
          ("minimum", prop(minimum, "valueAsNumber")),
          ("maximum", prop(maximum, "valueAsNumber")),
          (
            "preferred",
            if truthy(v(same(prop(preferred, "value"), v("")))) {
              absent
            } else {
              prop(preferred, "valueAsNumber")
            },
          ),
        ])
      } else if truthy(directional) {
        obj([
          ("kind", v("axisGap")),
          ("id", id),
          ("other", prop(other, "value")),
          ("name", call(prop(name, "value"), "trim", [])),
          ("axis", prop(axis, "value")),
          ("basis", prop(basis, "value")),
          (
            "footprint",
            invoke(prop(prop(api_bindings, "dependency_3"), "readRect"), [rect]),
          ),
          ("purpose", v("clearance")),
          ("minimum", prop(minimum, "valueAsNumber")),
        ])
      } else {
        obj([
          ("kind", v("measure")),
          ("id", id),
          ("other", prop(other, "value")),
          ("purpose", prop(intent, "value")),
          (
            "minimum",
            if truthy(v(same(prop(intent, "value"), v("clearance")))) {
              prop(minimum, "valueAsNumber")
            } else {
              v(0)
            },
          ),
        ])
      }
      let saved : V = call(prop(state, "checks"), "find", [
        v(fn(c : V) -> V {
          return v(
            same(
              invoke(prop(prop(api_bindings, "dependency_1"), "checkKey"), [c]),
              invoke(prop(prop(api_bindings, "dependency_1"), "checkKey"), [
                check,
              ]),
            ),
          )
        }),
      ])
      if truthy(
          then_value(
            then_value(
              then_value(
                then_value(v(!same(prop(check, "purpose"), v("observe"))), () =>
                  saved),
                () => v(!same(prop(saved, "purpose"), v("observe"))),
              ),
              () => {
                v(
                  !same(
                    call(global_value("JSON"), "stringify", [saved]),
                    call(global_value("JSON"), "stringify", [check]),
                  ),
                )
              },
            ),
            () => {
              v(
                !truthy(
                  invoke(global_value("confirm"), [
                    combine(
                      combine(
                        combine(
                          invoke(
                            prop(prop(api_bindings, "dependency_5"), "local"),
                            [v("Change requirement? "), v("更改要求？ ")],
                          ),
                          invoke(
                            prop(prop(api_bindings, "dependency_7"), "goalText"),
                            [saved],
                          ),
                        ),
                        v(" → "),
                      ),
                      invoke(
                        prop(prop(api_bindings, "dependency_7"), "goalText"),
                        [check],
                      ),
                    ),
                  ]),
                ),
              )
            },
          ),
        ) {
        return undef()
      }
      let reverse : V = then_value(
        v(!same(prop(check, "purpose"), v("observe"))),
        () => {
          invoke(prop(prop(api_bindings, "dependency_6"), "reverseGoal"), [
            state, check,
          ])
        },
      )
      if truthy(
          then_value(reverse, () => {
            v(
              !truthy(
                invoke(global_value("confirm"), [
                  combine(
                    combine(
                      combine(
                        combine(
                          combine(
                            combine(
                              invoke(
                                prop(
                                  prop(api_bindings, "dependency_5"),
                                  "local",
                                ),
                                [
                                  v("Replace the reversed goal? "),
                                  v("替换反向目标？ "),
                                ],
                              ),
                              invoke(
                                prop(prop(api_bindings, "dependency_7"), "pair"),
                                [reverse],
                              ),
                            ),
                            v(" · "),
                          ),
                          invoke(
                            prop(
                              prop(api_bindings, "dependency_5"),
                              "fieldName",
                            ),
                            [prop(reverse, "purpose")],
                          ),
                        ),
                        v(" "),
                      ),
                      prop(reverse, "minimum"),
                    ),
                    v(" mm"),
                  ),
                ]),
              ),
            )
          }),
        ) {
        return undef()
      }
      invoke(measure, [check, v(!truthy(v(!truthy(reverse))))]) |> ignore
      undef()
    }),
    v(true),
  ])
  |> ignore
  if truthy(v(same(opt(opt(report, "check"), "id"), id))) {
    let group_8654 : V = report
    let r : V = prop(group_8654, "result")
    invoke(prop(prop(api_bindings, "dependency_5"), "element"), [
      output,
      v("h3"),
      combine(
        combine(
          combine(
            if truthy(prop(r, "planes")) {
              combine(
                call(prop(r, "axis"), "toUpperCase", []),
                invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
                  v(" gap"),
                  v(" 向间距"),
                ]),
              )
            } else {
              invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
                v("Surface distance"),
                v("表面距离"),
              ])
            },
            v(" · "),
          ),
          invoke(prop(prop(api_bindings, "dependency_5"), "number"), [
            prop(r, "distance_mm"),
          ]),
        ),
        v(" mm"),
      ),
    ])
    |> ignore
    if truthy(prop(r, "planes")) {
      invoke(prop(prop(api_bindings, "dependency_5"), "element"), [
        output,
        v("p"),
        if truthy(v(same(prop(r, "basis"), v("nominal")))) {
          invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
            v("Declared planes only"),
            v("仅依据声明的名义平面"),
          ])
        } else {
          invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
            v("Verified box faces"),
            v("已验证的长方体表面"),
          ])
        },
      ])
      |> ignore
      invoke(prop(prop(api_bindings, "dependency_5"), "element"), [
        output,
        v("p"),
        call(
          call(prop(r, "planes"), "map", [
            v(fn(p : V) -> V {
              return combine(
                combine(
                  combine(prop(p, "name"), v(" · ")),
                  invoke(prop(prop(api_bindings, "dependency_5"), "number"), [
                    prop(p, "level"),
                  ]),
                ),
                v(" mm"),
              )
            }),
          ]),
          "join",
          [v(" → ")],
        ),
      ])
      |> ignore
    } else {
      invoke(prop(prop(api_bindings, "dependency_5"), "element"), [
        output,
        v("p"),
        combine(
          combine(
            invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
              v("Solid relation"),
              v("实体关系"),
            ]),
            v(" · "),
          ),
          invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
            prop(r, "relation"),
            lookup(zh.val, prop(r, "relation")),
          ]),
        ),
        v("d-legend"),
      ])
      |> ignore
      for k in entries(sequence([v("a"), v("b")])) {
        invoke(prop(prop(api_bindings, "dependency_5"), "element"), [
          output,
          v("p"),
          combine(
            combine(
              combine(
                combine(
                  combine(
                    combine(call(k, "toUpperCase", []), v(" · ")),
                    invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
                      v("triangle "),
                      v("三角形 "),
                    ]),
                  ),
                  prop(lookup(r, k), "triangle"),
                ),
                v(" · "),
              ),
              call(
                call(prop(lookup(r, k), "point"), "map", [
                  prop(prop(api_bindings, "dependency_5"), "number"),
                ]),
                "join",
                [v(", ")],
              ),
            ),
            v(" mm"),
          ),
        ])
        |> ignore
      }
      invoke(prop(prop(api_bindings, "dependency_5"), "element"), [
        output,
        v("p"),
        if truthy(
            invoke(prop(prop(api_bindings, "dependency_6"), "detailMissing"), [
              view,
              prop(report, "check"),
            ]),
          ) {
          invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
            v("Measure to load the detailed witness meshes."),
            v("请重新测量以载入详细见证网格。"),
          ])
        } else {
          invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
            v(
              "Cyan and pink mark the measured surfaces. A mesh gap cannot establish clearance over a footprint.",
            ),
            v(
              "青色和粉色标记测量表面。网格最近距离无法证明整个区域的净空。",
            ),
          ])
        },
      ])
      |> ignore
    }
    invoke(prop(prop(api_bindings, "dependency_5"), "element"), [
      output,
      v("p"),
      invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
        prop(r, "finding"),
        lookup(zh.val, prop(r, "finding")),
      ]),
    ])
    |> ignore
    if truthy(v(same(opt(prop(r, "assessment"), "status"), v("uncertain")))) {
      invoke(prop(prop(api_bindings, "dependency_5"), "element"), [
        output,
        v("p"),
        combine(
          combine(
            invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
              v("Roundoff estimate · "),
              v("舍入误差估计 · "),
            ]),
            invoke(prop(prop(api_bindings, "dependency_5"), "number"), [
              prop(prop(r, "assessment"), "uncertainty_mm"),
            ]),
          ),
          v(" mm"),
        ),
      ])
      |> ignore
    }
    if truthy(prop(report, "reinterpreted_from")) {
      invoke(prop(prop(api_bindings, "dependency_5"), "element"), [
        output,
        v("p"),
        invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
          v("Current policy reapplied to earlier measurement"),
          v("已按当前规则重新判读旧测量"),
        ]),
      ])
      |> ignore
    }
    if truthy(prop(report, "reused_from")) {
      invoke(prop(prop(api_bindings, "dependency_5"), "element"), [
        output,
        v("p"),
        combine(
          invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
            v("Reused measurement · "),
            v("复用测量 · "),
          ]),
          call(prop(prop(report, "reused_from"), "revision"), "slice", [
            v(0),
            v(10),
          ]),
        ),
      ])
      |> ignore
    }
    invoke(prop(prop(api_bindings, "dependency_7"), "trialPanel"), [
      output,
      sequence([
        obj([
          ("check", prop(report, "check")),
          ("report", report),
          (
            "span",
            invoke(prop(prop(api_bindings, "dependency_2"), "boxSpan"), [
              doc,
              view,
              prop(report, "check"),
            ]),
          ),
        ]),
      ]),
    ])
    |> ignore
    let options : V = invoke(
      prop(prop(api_bindings, "dependency_2"), "gapOptions"),
      [
        doc,
        view,
        prop(report, "check"),
        invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
          sequence([v("Move A"), v("Move B"), v("Split equally")]),
          sequence([v("移动 A"), v("移动 B"), v("两侧平分")]),
        ]),
      ],
    )
    if truthy(
        then_value(
          then_value(options, () => {
            v(same(prop(prop(report, "check"), "kind"), v("measure")))
          }),
          () => v(same(opt(prop(r, "assessment"), "status"), v("within"))),
        ),
      ) {
      invoke(prop(prop(api_bindings, "dependency_5"), "element"), [
        output,
        v("p"),
        invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
          v("Minimum already met. Compare moves only to reach the boundary."),
          v(
            "已满足下限。如需恰好达到下限，可比较位移方案。",
          ),
        ]),
      ])
      |> ignore
    }
    if truthy(options) {
      invoke(prop(prop(api_bindings, "dependency_5"), "button"), [
        output,
        invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
          v("Compare moves to target"),
          v("比较达到目标的位移"),
        ]),
        v(fn() -> V { return invoke(compare, [options]) }),
        v(false),
      ])
      |> ignore
    }
    invoke(prop(prop(api_bindings, "dependency_0"), "offerBalance"), [
      output,
      doc,
      prop(report, "check"),
      invoke(prop(prop(api_bindings, "dependency_2"), "boxSpan"), [
        doc,
        view,
        prop(report, "check"),
      ]),
      measure,
    ])
    |> ignore
    invoke(prop(prop(api_bindings, "dependency_5"), "button"), [
      output,
      invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
        v("Download observation"),
        v("下载观察报告"),
      ]),
      v(fn() -> V {
        return invoke(prop(prop(api_bindings, "dependency_5"), "download"), [
          combine(
            combine(
              v("observation-"),
              call(prop(report, "revision"), "slice", [v(0), v(10)]),
            ),
            v(".json"),
          ),
          report,
        ])
      }),
    ])
    |> ignore
  } else {
    put(output, "hidden", v(true)) |> ignore
  }
  invoke(prop(prop(api_bindings, "dependency_0"), "savedBalances"), [
    panel, doc, measure, compare,
  ])
  |> ignore
  if truthy(prop(prop(state, "checks"), "length")) {
    let info : V = invoke(prop(prop(api_bindings, "dependency_5"), "section"), [
      panel,
    ])
    invoke(prop(prop(api_bindings, "dependency_5"), "element"), [
      info,
      v("h3"),
      invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
        v("Saved checks"),
        v("已保存检查"),
      ]),
    ])
    |> ignore
    for c in entries(prop(state, "checks")) {
      let reverse : V = invoke(
        prop(prop(api_bindings, "dependency_6"), "reverseGoal"),
        [state, c],
      )
      put(
        invoke(prop(prop(api_bindings, "dependency_5"), "button"), [
          info,
          combine(
            combine(
              invoke(prop(prop(api_bindings, "dependency_7"), "goalText"), [c]),
              v(" · "),
            ),
            invoke(prop(prop(api_bindings, "dependency_7"), "summary"), [
              invoke(prop(prop(api_bindings, "dependency_6"), "entryFor"), [
                doc, c,
              ]),
            ]),
          ),
          v(fn() -> V {
            if truthy(
                then_value(reverse, () => {
                  v(
                    !truthy(
                      invoke(global_value("confirm"), [
                        invoke(
                          prop(prop(api_bindings, "dependency_5"), "local"),
                          [
                            v("Keep this goal and retire the reverse?"),
                            v("保留此目标并移除反向目标？"),
                          ],
                        ),
                      ]),
                    ),
                  )
                }),
              ) {
              return undef()
            }
            invoke(measure, [c, v(!truthy(v(!truthy(reverse))))]) |> ignore
            undef()
          }),
        ]),
        "className",
        v("d-source"),
      )
      |> ignore
      if truthy(
          then_value(
            invoke(prop(prop(api_bindings, "dependency_1"), "surface"), [c]),
            () => v(!same(prop(c, "purpose"), v("observe"))),
          ),
        ) {
        let remove : V = invoke(
          prop(prop(api_bindings, "dependency_5"), "button"),
          [
            info,
            invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
              v("Retire requirement"),
              v("移除要求"),
            ]),
            v(fn() -> V {
              if truthy(
                  invoke(global_value("confirm"), [
                    combine(
                      invoke(
                        prop(prop(api_bindings, "dependency_5"), "local"),
                        [v("Retire requirement? "), v("移除要求？ ")],
                      ),
                      invoke(
                        prop(prop(api_bindings, "dependency_7"), "goalText"),
                        [c],
                      ),
                    ),
                  ]),
                ) {
                invoke(measure, [
                  obj([
                    ("kind", v("retire")),
                    ("id", prop(c, "id")),
                    ("other", prop(c, "other")),
                  ]),
                ])
                |> ignore
              }
              undef()
            }),
          ],
        )
        call(remove, "setAttribute", [
          v("aria-label"),
          combine(
            combine(prop(remove, "textContent"), v(" · ")),
            invoke(prop(prop(api_bindings, "dependency_7"), "pair"), [c]),
          ),
        ])
        |> ignore
      }
      if truthy(reverse) {
        invoke(prop(prop(api_bindings, "dependency_5"), "element"), [
          info,
          v("p"),
          invoke(prop(prop(api_bindings, "dependency_5"), "local"), [
            v("Conflicting pair. Choose the goal to keep."),
            v("配对目标重复，选择要保留的目标。"),
          ]),
        ])
        |> ignore
      }
    }
  }
  undef()
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  zh.val = obj([
    ("separated", v("分离")),
    ("unknown", v("未判定")),
    ("contact", v("接触")),
    ("a-contains-b", v("A 包含 B")),
    ("b-contains-a", v("B 包含 A")),
    ("overlap", v("重叠")),
    ("coincident", v("重合")),
    (
      "numeric boundary unresolved",
      v("数值精度不足，临界值未判定"),
    ),
    ("above maximum", v("高于最大值")),
    ("below minimum", v("低于最小值")),
    (
      "surface minimum met · solid relation unknown",
      v("表面间距达标，实体关系未判定"),
    ),
    ("meets minimum", v("满足最小值")),
    ("check solid overlap or contact", v("检查实体重叠或接触")),
    ("surfaces apart", v("两表面分离")),
    ("touching", v("接触")),
    ("contact or crossing unresolved", v("接触或相交未判定")),
    ("observed", v("观察值")),
  ])
  obj([("inspectPanel", v(inspect_panel))])
}
