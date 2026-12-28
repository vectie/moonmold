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
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  spread,
}

///|
let api_bindings : V = obj([])

///|
fn preview_panel(arg_0 : V) -> V {
  let group_449 : V = arg_0
  let panel : V = prop(group_449, "panel")
  let get_value : V = prop(group_449, "get")
  let doc : V = prop(group_449, "doc")
  let draft : V = prop(group_449, "draft")
  let projection : V = prop(group_449, "projection")
  let comparison : V = prop(group_449, "comparison")
  let preview : V = prop(group_449, "preview")
  let locate : V = prop(group_449, "locate")
  let display : V = prop(group_449, "display")
  let apply_value : V = prop(group_449, "apply")
  let back : V = prop(group_449, "back")
  let dismiss_options : V = prop(group_449, "dismissOptions")
  let block : V = invoke(prop(prop(api_bindings, "dependency_7"), "section"), [
    panel,
  ])
  invoke(prop(prop(api_bindings, "dependency_7"), "element"), [
    block,
    v("h2"),
    invoke(prop(prop(api_bindings, "dependency_7"), "local"), [
      v("Preview changes"),
      v("预览修改"),
    ]),
  ])
  |> ignore
  let choice : V = call(
    prop(
      call(prop(prop(prop(draft, "next"), "log"), "changes"), "at", [v(-1.0)]),
      "actions",
    ),
    "find",
    [v(fn(a : V) -> V { return v(same(prop(a, "kind"), v("trialChoice"))) })],
  )
  if truthy(choice) {
    let scope : V = prop(prop(choice, "proposal"), "scope")
    let balance : V = invoke(
      prop(prop(api_bindings, "dependency_0"), "activeBalance"),
      [prop(draft, "next"), scope],
    )
    let nominal : V = prop(
      invoke(prop(prop(api_bindings, "dependency_1"), "evaluate"), [
        balance,
        merge([obj([]), scope, obj([("shift", v(0))])]),
      ]),
      "span",
    )
    let worst : V = prop(prop(prop(choice, "trial"), "outcome"), "span")
    let label : V = combine(
      combine(
        combine(
          combine(
            combine(
              invoke(prop(prop(api_bindings, "dependency_7"), "local"), [
                v("Nominal margin "),
                v("名义余量 "),
              ]),
              prop(nominal, "margin"),
            ),
            v(" mm · "),
          ),
          invoke(prop(prop(api_bindings, "dependency_7"), "local"), [
            v("Worst trial "),
            v("试验最小余量 "),
          ]),
        ),
        prop(worst, "margin"),
      ),
      v(" mm"),
    )
    let pair : V = invoke(
      prop(prop(api_bindings, "dependency_2"), "entryFor"),
      [prop(draft, "next"), prop(balance, "goal")],
    )
    let mut control : V = undef()
    control = invoke(prop(prop(api_bindings, "dependency_7"), "button"), [
      block,
      label,
      v(fn() -> V { return invoke(locate, [pair, control]) }),
    ])
    put(control, "className", v("d-locate")) |> ignore
    call(control, "setAttribute", [v("aria-pressed"), v("false")]) |> ignore
    invoke(prop(prop(api_bindings, "dependency_7"), "element"), [
      block,
      v("p"),
      combine(
        combine(
          combine(
            combine(
              combine(
                combine(
                  combine(
                    combine(
                      invoke(
                        prop(prop(api_bindings, "dependency_7"), "local"),
                        [v("Worst shifts · "), v("最坏偏移 · ")],
                      ),
                      prop(scope, "id"),
                    ),
                    v(" "),
                  ),
                  lookup(prop(worst, "shifts"), v(0)),
                ),
                v(" / "),
              ),
              prop(scope, "other"),
            ),
            v(" "),
          ),
          lookup(prop(worst, "shifts"), v(1)),
        ),
        v(" mm"),
      ),
    ])
    |> ignore
  }
  invoke(prop(prop(api_bindings, "dependency_6"), "actionList"), [
    block,
    doc,
    prop(draft, "next"),
    preview,
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_6"), "reviewList"), [
    block,
    prop(draft, "next"),
    obj([
      (
        "reviews",
        sequence(
          spread([
            v(call(global_value("Array"), "from", [prop(doc, "reviews")])),
            v(call(global_value("Array"), "from", [prop(draft, "before")])),
          ]).cast(),
        ),
      ),
    ]),
    prop(draft, "targets"),
    locate,
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_6"), "coveragePanel"), [
    block, draft, preview,
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_5"), "changes"), [
    block,
    prop(doc, "state"),
    prop(prop(draft, "next"), "state"),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_7"), "element"), [
    block,
    v("p"),
    if truthy(prop(prop(draft, "p"), "files")) {
      invoke(prop(prop(api_bindings, "dependency_7"), "local"), [
        v("Native assembly and views rebuilt"),
        v("已重建原生装配与视图"),
      ])
    } else if truthy(prop(prop(prop(draft, "p"), "requested"), "length")) {
      combine(
        invoke(prop(prop(api_bindings, "dependency_7"), "local"), [
          v("Rebuilt · "),
          v("重新计算 · "),
        ]),
        call(prop(prop(draft, "p"), "requested"), "join", [v(", ")]),
      )
    } else {
      invoke(prop(prop(api_bindings, "dependency_7"), "local"), [
        v("Local meshes reused"),
        v("沿用局部网格"),
      ])
    },
  ])
  |> ignore
  let buttons : V = invoke(get_value, [v("actions")])
  if truthy(prop(prop(prop(draft, "coverage"), "hints"), "length")) {
    let alert : V = invoke(
      prop(prop(api_bindings, "dependency_7"), "element"),
      [
        buttons,
        v("span"),
        combine(
          combine(
            invoke(prop(prop(api_bindings, "dependency_7"), "local"), [
              v("Unchecked neighbours"),
              v("未检查的邻近关系"),
            ]),
            v(" · "),
          ),
          prop(prop(prop(draft, "coverage"), "hints"), "length"),
        ),
      ],
    )
    put(prop(alert, "dataset"), "alert", v("")) |> ignore
  }
  let modes : V = invoke(get_value, [v("tools")])
  put(modes, "hidden", v(false)) |> ignore
  let change = @host.get(
    call(@host.get(draft, "next.log.changes"), "at", [v(-1)]),
    "actions.0",
  )
  let contextual = same(opt(change, "kind"), v("memberFeatures"))
  let assembly = contextual ||
    (
      same(opt(change, "kind"), v("designPlan")) &&
      @host.text(change, "steps.0.op") is ("plates" | "enclosure")
    ) ||
    (
      same(opt(change, "kind"), v("assembly")) &&
      !same(opt(change, "mode"), v("unlink"))
    )
  fn layer(key : V) -> V {
    for el in entries(prop(modes, "children")) {
      call(el, "setAttribute", [
        v("aria-pressed"),
        invoke(global_value("String"), [
          v(same(prop(prop(el, "dataset"), "layer"), key)),
        ]),
      ])
      |> ignore
    }
    let ghost : V = sequence([])
    if truthy(v(same(key, v("overlay")))) {
      if same(opt(change, "kind"), v("guideEdit")) {
        let drawing = prop(api_bindings, "dependency_4")
        for id in entries(@host.get(doc, "state.ids")) {
          let prior = call(prop(projection, "world"), "get", [id])
          let bounds = invoke(prop(drawing, "boundsShape"), [prior])
          call(ghost, "push", [invoke(prop(drawing, "outline"), [bounds])])
          |> ignore
        }
      }
      for
        a in entries(
          prop(
            call(prop(prop(prop(draft, "next"), "log"), "changes"), "at", [
              v(-1.0),
            ]),
            "actions",
          ),
        ) {
        if truthy(
            v(
              !truthy(
                call(prop(prop(doc, "state"), "ids"), "includes", [
                  prop(a, "id"),
                ]),
              ),
            ),
          ) {
          continue
        }
        let part : V = invoke(
          prop(prop(api_bindings, "dependency_3"), "body"),
          [prop(doc, "state"), prop(a, "id")],
        )
        if truthy(
            prop(
              invoke(prop(prop(api_bindings, "dependency_3"), "dimensions"), [
                prop(part, "kind"),
              ]),
              "length",
            ),
          ) {
          call(ghost, "push", [
            invoke(prop(prop(api_bindings, "dependency_4"), "outline"), [part]),
          ])
          |> ignore
        } else {
          call(ghost, "push", [
            invoke(prop(prop(api_bindings, "dependency_4"), "outline"), [
              invoke(prop(prop(api_bindings, "dependency_4"), "boundsShape"), [
                call(prop(projection, "world"), "get", [prop(a, "id")]),
              ]),
            ]),
          ])
          |> ignore
        }
      }
    }
    invoke(display, [
      if truthy(v(same(key, v("original")))) {
        projection
      } else {
        prop(draft, "p")
      },
      ghost,
      if same(key, v("inside")) {
        let root = @host.number(
          call(prop(change, if contextual { "root" } else { "id" }), "slice", [
            v(1),
          ]),
        )
        combine(v("i"), v(root + 1))
      } else {
        undef()
      },
    ])
    |> ignore
    undef()
  }
  for
    element_3045 in entries(
      sequence([
        sequence([
          v("original"),
          invoke(prop(prop(api_bindings, "dependency_7"), "local"), [
            v("Before"),
            v("原版"),
          ]),
        ]),
        sequence([
          v("candidate"),
          invoke(prop(prop(api_bindings, "dependency_7"), "local"), [
            v("Candidate"),
            v("候选"),
          ]),
        ]),
        sequence([
          v("inside"),
          invoke(prop(prop(api_bindings, "dependency_7"), "local"), [
            v("Inside"),
            v("查看内部"),
          ]),
        ]),
        sequence([
          v("overlay"),
          invoke(prop(prop(api_bindings, "dependency_7"), "local"), [
            v("Original bounds"),
            v("原位轮廓"),
          ]),
        ]),
      ]),
    ) {
    let group_3045 : V = element_3045
    let key : V = opt(group_3045, "0")
    let name : V = opt(group_3045, "1")
    if same(key, v("inside")) && !assembly {
      continue
    }
    if assembly &&
      same(prop(change, "mode"), v("create")) &&
      same(key, v("overlay")) {
      continue
    }
    let control : V = invoke(
      prop(prop(api_bindings, "dependency_7"), "button"),
      [modes, name, v(fn() -> V { return layer(key) })],
    )
    put(prop(control, "dataset"), "layer", key) |> ignore
    if truthy(v(same(key, v("original")))) {
      put(
        control,
        "title",
        invoke(prop(prop(api_bindings, "dependency_7"), "local"), [
          v("Hold B for the original"),
          v("按住 B 查看原版"),
        ]),
      )
      |> ignore
    }
    call(control, "setAttribute", [
      v("aria-pressed"),
      invoke(global_value("String"), [v(same(key, v("candidate")))]),
    ])
    |> ignore
  }
  invoke(prop(prop(api_bindings, "dependency_7"), "button"), [
    buttons,
    invoke(prop(prop(api_bindings, "dependency_7"), "local"), [
      v("Apply revision"),
      v("应用修订"),
    ]),
    apply_value,
    v(true),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_7"), "button"), [
    buttons,
    if truthy(comparison) {
      invoke(prop(prop(api_bindings, "dependency_7"), "local"), [
        v("Back to options"),
        v("返回方案"),
      ])
    } else {
      invoke(prop(prop(api_bindings, "dependency_7"), "local"), [
        v("Cancel"),
        v("取消"),
      ])
    },
    back,
  ])
  |> ignore
  if truthy(comparison) {
    invoke(prop(prop(api_bindings, "dependency_7"), "button"), [
      buttons,
      invoke(prop(prop(api_bindings, "dependency_7"), "local"), [
        v("Keep original"),
        v("保留原版"),
      ]),
      dismiss_options,
    ])
    |> ignore
  }
  undef()
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([("previewPanel", v(preview_panel))])
}
