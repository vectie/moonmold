///|
fn validate_intent(raw : V) -> Unit {
  ignore(receipt(parsed(raw))) catch {
    _ =>
      @host.throw_value(create("Error", [v("Invalid modeling intent")]))
      |> ignore
  }
}

///|
fn assisted(
  id : V,
  tree : Tree,
  r : Intent,
  creating : Bool,
  context~ : Context? = None,
) -> V {
  feature_actions(id, tree, Some(r), creating, context~)
}

///|
fn feature_actions(
  id : V,
  tree : Tree,
  intent : Intent?,
  creating : Bool,
  context~ : Context? = None,
) -> V {
  let edit = obj([
    (
      "kind",
      v(if intent is Some(_) { "assistedFeatures" } else { "featureTree" }),
    ),
    ("id", id),
    ("tree", native(Json(tree))),
  ])
  if context is Some(c) {
    set(edit, "kind", v("memberFeatures"))
    set(edit, "root", v(c.id(0)))
  }
  if intent is Some(r) {
    set(edit, "intent", native(Json(r)))
  }
  if !creating {
    return sequence([edit])
  }
  let stock = match tree.base {
    Box(w, d, h) =>
      obj([
        ("kind", v("addBox")),
        ("width", v(w)),
        ("depth", v(d)),
        ("height", v(h)),
      ])
    Cylinder(d, _, h, _) =>
      obj([("kind", v("addCylinder")), ("diameter", v(d)), ("height", v(h))])
  }
  set(stock, "id", id)
  set(stock, "origin", native({ "x": 0, "y": 0, "z": 0 }))
  sequence([stock, edit])
}

///|
fn mount_intent(
  rail : V,
  source : Tree?,
  part : String,
  id : V,
  allowed : V,
  submit : V,
  hit : V,
  context~ : Context? = None,
) -> Unit {
  let label = if source is None {
    l("AI model", "AI 建模")
  } else {
    l("AI edit", "AI 编辑")
  }
  let b = button(rail, label, fn() {
    if !truthy(invoke(allowed, [])) {
      return
    }
    let picked = match source {
      Some(t) => picked_face(t.base, invoke(hit, []))
      None => ""
    }
    intent_dialog(
      label,
      source,
      part,
      if picked == "" {
        "+Z"
      } else {
        picked
      },
      None,
      fn(tree, r) {
        if truthy(invoke(allowed, [])) {
          invoke(submit, [assisted(id, tree, r, source is None, context~)])
          |> ignore
        }
      },
      assembly=context,
    )
  })
  call_void(b, "setAttribute", [v("data-ai"), v("")])
  call_void(rail, "insertBefore", [b, prop(rail, "firstChild")])
}

///|
fn intent_dialog(
  label : String,
  source : Tree?,
  part : String,
  picked : String,
  prior : Intent?,
  submit : (Tree, Intent) -> Unit,
  assembly~ : Context? = None,
) -> Unit {
  let dlg = el(
    prop(global_value("document"), "body"),
    "dialog",
    "",
    "design ai-model",
  )
  set(dlg, "ariaLabel", v(label))
  el(dlg, "h2", label + (if part == "" { "" } else { " · " + part }), "")
  |> ignore
  if source is Some(t) {
    el(dlg, "small", dims(t.base) + " mm", "") |> ignore
  }
  let context = el(dlg, "div", "", "ai-context")
  let targets = [
    ("-1", l("Add a feature", "添加特征")),
    ("0", l("Stock dimensions", "基体尺寸")),
  ]
  if assembly is Some(_) {
    targets.pop() |> ignore
    el(
      dlg,
      "small",
      l(
        "Local features only. Edit shared dimensions in Assembly.", "编辑局部特征。共享尺寸请在装配中修改。",
      ),
      "",
    )
    |> ignore
  }
  let faces = ["+Z", "-Z"]
  if source is Some(t) {
    if t.rules.any(r => r is Fit(_, _, _, _, _)) {
      targets.clear()
      targets.push(
        ("-2", l("Item size and clearance", "物品尺寸与间隙")),
      )
    }
    if t.base is Box(_, _, _) {
      faces.append(["+X", "-X", "+Y", "-Y"])
    }
    for f in t.steps {
      if assembly is Some(c) && c.owned(f.id) {
        continue
      }
      targets.push((f.id.to_string(), describe(f)))
    }
  }
  let target = choice(
    context,
    l("Target", "编辑对象"),
    targets,
    targets[0].0,
  )
  let datum = choice(
    context,
    l("Base face", "基准面"),
    faces.map(f => (f, f)),
    picked,
  )
  set(prop(datum, "parentElement"), "hidden", v(targets[0].0 != "-1"))
  set(context, "hidden", v(source is None))
  let prompt = el(
    el(
      dlg,
      "label",
      l("Describe the part or change · mm", "描述零件或修改 · mm"),
      "",
    ),
    "textarea",
    "",
    "",
  )
  set(prompt, "maxLength", v(1500))
  set(prompt, "rows", v(4))
  set(
    prompt,
    "placeholder",
    v(
      if source is None {
        l(
          "Include width, depth, height and feature sizes.", "写明长、宽、高和特征尺寸。",
        )
      } else {
        l(
          "Describe the change to the selected target.", "说明要对所选对象做的修改。",
        )
      },
    ),
  )
  if prior is Some(r) {
    set(prompt, "value", v(r.request))
    set(target, "value", v(r.focus.to_string()))
    set(prop(datum, "parentElement"), "hidden", v(r.focus != -1))
    el(
      dlg,
      "p",
      l(
        "Regenerate from the last applied design. This replaces the preview, including manual edits.",
        "将从上次应用的设计重新生成，替换当前预览及手动修改。",
      ),
      "",
    )
    |> ignore
  }
  let examples = el(dlg, "div", "", "ai-examples")
  if assembly is Some(c) && c.index <= 1 {
    let wall = c.index == 0 &&
      c.members[0].tree.steps.any(f => f.operation is Shell(_))
    if wall || c.index == 1 {
      button(
        examples,
        if wall {
          l("Side port", "侧壁接口")
        } else {
          l("Vent row", "散热孔阵列")
        },
        fn() {
          set(target, "value", v("-1"))
          set(prop(datum, "parentElement"), "hidden", v(false))
          set(datum, "value", v(if wall { "-X" } else { "+Z" }))
          set(
            prompt,
            "value",
            v(
              if wall {
                l(
                  "Add a centred 10 × 4 mm USB-C slot through this side wall only.",
                  "仅在这一侧壁居中开一个 10 × 4 mm 的 USB-C 长圆孔。",
                )
              } else {
                l(
                  "Add five centred vents along X, diameter 3 mm, first and last centres 20 mm from the edges.",
                  "沿 X 轴居中排列 5 个直径 3 mm 的散热孔，首尾孔心距两端各 20 mm。",
                )
              },
            ),
          )
          call_void(prompt, "focus", [])
        },
      )
      |> ignore
    }
  }
  if source is None {
    for
      (title, brief) in [
        (
          l("Fit an item", "容纳物品"),
          l(
            "Make an open box to fit an 80 × 50 × 30 mm item with 1 mm clearance on each side and 2 mm walls and floor. The item top is flush with the rim.",
            "给 80 × 50 × 30 mm 的物品设计一个开口盒，四周各留 1 mm 间隙，壁厚和底厚均为 2 mm，物品顶面与盒口齐平。",
          ),
        ),
        (
          l("Mounting plate", "安装板"),
          l(
            "Make a 100 × 60 × 6 mm plate with four Ø5 mm corner holes, centres 8 mm from each edge.",
            "做一块 100 × 60 × 6 mm 的安装板，四角各有一个直径 5 mm 的孔，孔心距两边各 8 mm。",
          ),
        ),
        (
          l("Open box", "开口盒"),
          l(
            "Make an open top box 80 × 50 × 30 mm with 2 mm walls.", "做一个 80 × 50 × 30 mm 的开口盒，壁厚 2 mm。",
          ),
        ),
        (
          l("L bracket", "L 形支架"),
          l(
            "Create an L bracket 60 mm wide, 35 mm deep, 45 mm high and 4 mm thick.",
            "做一个宽 60、深 35、总高 45、厚 4 mm 的 L 形支架。",
          ),
        ),
      ] {
      button(examples, title, fn() {
        set(prompt, "value", v(brief))
        call_void(prompt, "focus", [])
      })
      |> ignore
    }
  }
  el(
    dlg,
    "p",
    l(
      "Local model · qwen3:4b-instruct. Review before applying. The design saves accepted requests.",
      "本机模型 · qwen3:4b-instruct。先预览再应用，设计文件会保存已采纳的描述。",
    ),
    "",
  )
  |> ignore
  let status = el(dlg, "output", "", "")
  set(status, "role", v("status"))
  set(
    target,
    "onchange",
    v(fn() {
      set(prop(datum, "parentElement"), "hidden", v(value(target) != "-1"))
      set(status, "textContent", v(""))
    }),
  )
  let foot = el(dlg, "footer", "", "")
  let controller = create("AbortController", [])
  button(foot, l("Cancel", "取消"), fn() { call_void(dlg, "close", []) })
  |> ignore
  set(
    dlg,
    "onclose",
    v(fn() {
      call_void(controller, "abort", [])
      call_void(dlg, "remove", [])
    }),
  )
  let title = l("Generate preview", "生成预览")
  let go = button(foot, title, fn() {  })
  set(go, "className", v("primary"))
  fn pending(busy : Bool) {
    for node in [prompt, go, target, datum] {
      set(node, "disabled", v(busy))
    }
    set(examples, "inert", v(busy))
    set(
      go,
      "textContent",
      v(if busy { l("Generating…", "生成中…") } else { title }),
    )
  }
  set(
    go,
    "onclick",
    v(fn() -> V {
      let request = string(call(prop(prompt, "value"), "trim", []))
      if request == "" {
        set(
          status,
          "textContent",
          v(l("Enter a description.", "请输入描述。")),
        )
        call_void(prompt, "focus", [])
        return undef()
      }
      let focus = @host.number(prop(target, "value")).to_int()
      let mut feature : Json = Json::null()
      let mut base : Json = Json::null()
      let mut face = if focus == -1 { value(datum) } else { "+Z" }
      if source is Some(t) {
        base = Json(t.base)
        if focus == -2 {
          for rule in t.rules {
            if rule is Fit(_, _, _, _, _) {
              feature = Json(rule)
            }
          }
        }
        for f in t.steps {
          if f.id == focus {
            feature = Json(f)
            if sketch(f.operation) is Some(s) {
              face = s.face
            }
          }
        }
      }
      let mode = if focus == -1 && assembly is Some(c) {
        if c.index == 0 &&
          c.members[0].tree.steps.any(f => f.operation is Shell(_)) &&
          face is ("+X" | "-X") {
          -3
        } else if c.index == 1 && face is ("+Z" | "-Z") {
          -4
        } else {
          focus
        }
      } else {
        focus
      }
      let input = obj([
        ("request", v(request)),
        ("base", native(base)),
        ("feature", native(feature)),
        ("focus", v(mode)),
        ("face", v(face)),
      ])
      pending(true)
      set(status, "textContent", v(""))
      @host.promise(() => {
        let result = request_plan("/api/design/intent", input, controller)
        if !truthy(prop(dlg, "open")) {
          return undef()
        }
        pending(false)
        let reply = match result {
          Ok(j) => j
          Err(_) => obj([])
        }
        let error = if text(reply, "error") == "incomplete" {
          l(
            "Incomplete answer. Try one change at a time.", "回答未完成，请尝试一次只改一项。",
          )
        } else if text(reply, "schema") != "moonmold.model-plan.v1" ||
          text(reply, "model") != "qwen3:4b-instruct" {
          l(
            "Start Ollama with qwen3:4b-instruct locally and retry, or cancel to model by hand.",
            "请在本机启动 Ollama 并准备好 qwen3:4b-instruct 后重试，或取消后手动建模。",
          )
        } else {
          let p = proposal(parsed(prop(reply, "plan"))) catch {
            _ => {
              set(
                status,
                "textContent",
                v(
                  l(
                    "Invalid answer. Try a more specific request.", "无法读取回答，请补充描述后重试。",
                  ),
                ),
              )
              return undef()
            }
          }
          if p.question != "" {
            p.question
          } else {
            try compile_plan(source, face, focus, p, context=assembly) catch {
              e => message(e)
            } noraise {
              tree => {
                call_void(dlg, "close", [])
                let r : Intent = {
                  request,
                  model: text(reply, "model"),
                  face,
                  focus,
                  manual: false,
                }
                if source is None &&
                  tree.rules.any(x => x is Fit(_, _, _, _, _)) {
                  let original = Json(tree)
                  panel(
                    tree,
                    l(
                      "Check item size and clearance", "核对物品尺寸与间隙",
                    ),
                    "",
                    fn(updated) {
                      submit(updated, {
                        ..r,
                        manual: Json(updated) != original,
                      })
                    },
                    fresh=true,
                    brief=request,
                  )
                } else {
                  submit(tree, r)
                }
                return undef()
              }
            }
          }
        }
        set(status, "textContent", v(error))
        undef()
      })
    }),
  )
  call_void(dlg, "showModal", [])
  call_void(prompt, "focus", [])
}

///|
async fn request_plan(
  endpoint : String,
  input : V,
  controller : V,
) -> Result[V, V] {
  @host.wrap_async(() => {
    let response = @host.wait(() => {
      invoke(global_value("fetch"), [
        v(endpoint),
        obj([
          ("method", v("POST")),
          ("headers", obj([("Content-Type", v("application/json"))])),
          ("body", call(global_value("JSON"), "stringify", [input])),
          ("signal", prop(controller, "signal")),
        ]),
      ])
    })
    @host.wait(() => call(response, "json", []))
  })
}
