///|
fn step_labels(op : String) -> Array[String] {
  let line = match op {
    "enclosure" =>
      l(
        "Case and lid|Width|Depth|Height|Wall|Lid|Gap", "外壳与盖板|宽|深|高|壁厚|盖厚|间隙",
      )
    "plates" =>
      l(
        "Plate pair|Width|Depth|Spacing|Base|Top|Gap", "双板|宽|深|间距|底厚|顶厚|间隙",
      )
    "mounts" =>
      l(
        "Four posts|Outside Ø|Bore Ø|Inset", "四根支柱|外径|孔径|边距",
      )
    "wall_slot" =>
      l("Right wall port|Length|Width|U|V", "右壁开口|长|宽|U|V")
    "vent_row" =>
      l(
        "Lid vents|Hole Ø|Count|End margin|Y", "盖板通风孔|孔径|数量|端距|Y",
      )
    "box" => l("Box|Width|Depth|Height", "长方体|宽|深|高")
    "cylinder" => l("Cylinder|Diameter|Height", "圆柱|直径|高")
    "bracket" =>
      l("Bracket|Width|Depth|Height|Thickness", "支架|宽|深|高|厚度")
    "stack" => l("Stack above|Parent #|Gap", "叠放|父件序号|间隙")
    "hinge_x" =>
      l(
        "X hinge|Parent #|Min °|Max °|Angle °", "X 轴铰链|父件序号|下限 °|上限 °|角度 °",
      )
    "slide_z" =>
      l(
        "Z slide|Parent #|Min|Max|Position", "Z 轴滑动|父件序号|下限|上限|位置",
      )
    "follow_width" =>
      l("Driven width|Scale|Allowance", "宽度联动|比例|余量")
    "corner_holes" => l("Four holes|Diameter|Inset", "四角孔|直径|边距")
    "hole" => l("Hole|Diameter|U|V", "通孔|直径|U|V")
    "slot" => l("Slot|Length|Width|U|V", "长圆孔|长|宽|U|V")
    "hole_ring" =>
      l("Hole ring|Diameter|Radius|Count", "环形孔|直径|半径|数量")
    "round" => l("Round|Radius", "圆角|半径")
    "chamfer" => l("Chamfer|Inset", "倒角|退距")
    "shell" => l("Shell|Wall", "抽壳|壁厚")
    "pad" => l("Pad|Width|Depth|Height|U|V", "凸台|宽|深|高|U|V")
    "pocket" =>
      l("Pocket|Width|Depth|Cut depth|U|V", "凹槽|宽|深|切深|U|V")
    _ => ""
  }
  line.split("|").map(s => s.to_owned()).to_array()
}

///|
fn design_proposal(raw : V) -> Proposal raise {
  // MoonCode can add its standard discriminator to a plain JSON answer.
  if text(raw, "kind") == "mooncode-task" {
    call_void(global_value("Reflect"), "deleteProperty", [raw, v("kind")])
  }
  let p = proposal(parsed(raw))
  if p.question != "" {
    return { steps: [], question: p.question, }
  }
  guard !p.steps.is_empty() &&
    p.steps
    .iter()
    .all(s => {
      let labels = step_labels(s.op)
      labels[0] != "" && labels.length() == s.args.length() + 1
    }) else {
    fail("Invalid design proposal")
  }
  p
}

///|
fn task_label(t : TaskRef) -> String {
  "MoonProj · " + t.task_id + " · " + t.owner_id
}

///|
// Advisory only. A literal mention may be negative or refer to an existing part.
fn review_brief(brief : String, steps : Array[Instruction]) -> String {
  let lower = string(call(v(brief), "toLowerCase", []))
  let check = []
  for
    (op, terms) in [
      ("mounts", ["posts", "spacers", "支柱", "隔柱"]),
      (
        "wall_slot",
        ["wall slot", "side port", "侧孔", "侧壁开", "右壁开"],
      ),
      ("vent_row", ["vents", "通风孔", "散热孔"]),
      ("corner_holes", ["corner holes", "四角孔"]),
      (
        "follow_width",
        ["follow width", "width follows", "宽度跟随", "宽度联动"],
      ),
      ("hinge_x", ["hinge", "铰链"]),
      ("slide_z", ["slider", "滑动"]),
    ] {
    if terms.any(t => lower.contains(t)) && !steps.any(s => s.op == op) {
      check.push(step_labels(op)[0])
    }
  }
  if check.is_empty() {
    ""
  } else {
    l("Check possible omissions · ", "请核对可能遗漏的步骤 · ") +
    check.join(" / ")
  }
}

///|
fn describe_design(block : V, raw : V) -> Unit {
  let d = design_record(parsed(raw)) catch { _ => return }
  el(block, "strong", l("AI design", "AI 设计"), "") |> ignore
  el(block, "p", d.request, "ai-request") |> ignore
  if d.task is Some(t) {
    el(block, "small", task_label(t), "plan-reference") |> ignore
  }
  el(
    block,
    "small",
    "MoonClaw · " +
    d.model +
    (if d.manual { l(" · edited by hand", " · 已手动修改") } else { "" }),
    "",
  )
  |> ignore
  let notice = review_brief(d.request, d.steps)
  if notice != "" {
    el(block, "p", notice, "ft-evidence") |> ignore
  }
  for s in d.steps {
    let labels = step_labels(s.op)
    el(
      block,
      "p",
      labels[0] +
      " · " +
      s.args.mapi((i, x) => labels[i + 1] + " " + x.to_string()).join(" · "),
      "",
    )
    |> ignore
  }
}

///|
fn revise_design(rail : V, raw : V, submit : V) -> Unit {
  let d = design_record(parsed(raw)) catch { _ => return }
  button(rail, l("Revise plan", "修改计划"), fn() {
    design_editor(d.id, Some(d), fn(a) { invoke(submit, [a]) |> ignore })
  })
  |> ignore
}

///|
fn task_picker(parent : V, choose : (TaskRef?, String) -> Unit) -> Unit {
  let file = el(parent, "input", "", "")
  set(file, "type", v("file"))
  set(file, "accept", v(".json,application/json"))
  set(file, "ariaLabel", v(l("MoonProj plan", "MoonProj 计划")))
  set(file, "hidden", v(true))
  let pick = button(
    parent,
    l("Import MoonProj task", "导入 MoonProj 任务"),
    fn() { call_void(file, "click", []) },
  )
  let slot = el(parent, "div", "", "")
  set(
    file,
    "onchange",
    v(fn() -> V {
      let f = get(file, "files.0")
      if !exists(f) {
        return undef()
      }
      set(file, "value", v(""))
      set(pick, "disabled", v(true))
      call_void(slot, "replaceChildren", [])
      el(slot, "small", l("Reading plan…", "正在读取计划…"), "")
      |> ignore
      @host.promise(() => {
        let result = @host.wrap_async(() => {
          guard scalar(f, "size") <= 4000000 else { fail("Plan too large") }
          let data = @host.wait(() => call(f, "text", []))
          @host.checked(() => call(global_value("JSON"), "parse", [data]))
        })
        set(pick, "disabled", v(false))
        call_void(slot, "replaceChildren", [])
        let tasks = match result {
          Ok(raw) => project_tasks(raw) catch { _ => [] }
          Err(_) => []
        }
        if tasks.is_empty() {
          el(
            slot,
            "small",
            l(
              "Choose a MoonProj v1 plan with tasks (up to 4 MB).", "请选择包含任务的 MoonProj v1 计划（不超过 4 MB）。",
            ),
            "",
          )
          |> ignore
          return undef()
        }
        let options = [("", l("Choose a task", "选择任务"))]
        for pair in tasks {
          options.push((pair.0.task_id, pair.0.task_id + " · " + pair.1))
        }
        let list = choice(
          slot,
          l("Use task as brief", "用任务替换描述"),
          options,
          "",
        )
        set(
          list,
          "onchange",
          v(fn() {
            for (t, name) in tasks {
              if t.task_id == value(list) {
                choose(Some(t), name)
                call_void(slot, "replaceChildren", [])
                return
              }
            }
          }),
        )
        undef()
      })
    }),
  )
}

///|
fn design_editor(
  id : String,
  initial : DesignPlan?,
  submit : (V) -> Unit,
) -> Unit {
  let dlg = el(
    prop(global_value("document"), "body"),
    "dialog",
    "",
    "design ai-model assembly-editor design-plan",
  )
  let title = l("AI design", "AI 设计")
  set(dlg, "ariaLabel", v(title))
  let intake = el(dlg, "div", "", "plan-intake")
  el(intake, "h2", title + " · mm", "") |> ignore
  let prompt = el(
    el(
      intake,
      "label",
      l(
        "Describe the parts and how they connect", "描述零件与连接方式",
      ),
      "",
    ),
    "textarea",
    "",
    "",
  )
  set(prompt, "maxLength", v(1500))
  set(prompt, "rows", v(3))
  set(
    prompt,
    "placeholder",
    v(
      l(
        "100 × 60 × 30 case, 2 wall, 3 lid, centred 12 × 5 right wall slot", "100×60×30 外壳，壁厚 2，盖厚 3，右壁居中开 12×5 长圆孔",
      ),
    ),
  )
  let source = el(intake, "div", "", "plan-source")
  let origin = el(intake, "div", "", "plan-source")
  let row = el(intake, "div", "", "assembly-prompt")
  el(
    row,
    "small",
    l(
      "Local MoonClaw · Applied briefs are saved.", "本机 MoonClaw · 应用后保存描述。",
    ),
    "",
  )
  |> ignore
  let generate = l("Plan design", "生成计划")
  let go = button(row, generate, fn() {  })
  let status = el(dlg, "output", "", "")
  set(status, "role", v("status"))
  let outline = el(dlg, "div", "", "plan-outline")
  let form = el(dlg, "div", "", "assembly-form")
  let evidence = el(dlg, "output", "", "ft-evidence")
  let footer = el(dlg, "footer", "", "")
  button(footer, l("Cancel", "取消"), fn() { call_void(dlg, "close", []) })
  |> ignore
  let apply = button(footer, l("Preview design", "预览设计"), fn() {  })
  set(apply, "className", v("primary"))
  let controller = create("AbortController", [])
  set(
    dlg,
    "onclose",
    v(fn() {
      call_void(controller, "abort", [])
      call_void(dlg, "remove", [])
    }),
  )
  let mut task : TaskRef? = None
  let mut prior : DesignPlan? = None
  let mut readers : Array[() -> Instruction] = []
  let mut diagnosis = ""
  fn request() -> String {
    string(call(prop(prompt, "value"), "trim", []))
  }
  fn read() -> Array[Instruction] {
    readers.map(f => f())
  }
  fn refresh() {
    let r = request()
    set(go, "disabled", v(r == ""))
    set(go, "textContent", v(generate))
    set(apply, "disabled", v(true))
    set(evidence, "textContent", v(""))
    diagnosis = ""
    guard prior is Some(d) && r == d.request else { return }
    let steps = read()
    let product = construct(steps, 1) catch {
      e => {
        diagnosis = message(e)
        set(evidence, "textContent", v(diagnosis))
        set(go, "textContent", v(l("Repair plan", "修正计划")))
        return
      }
    }
    let info = product.count.to_string() +
      (if product.count == 1 {
        l(" part · ", " 个零件 · ")
      } else {
        l(" parts · ", " 个零件 · ")
      }) +
      steps.length().to_string() +
      (if steps.length() == 1 {
        l(" step", " 个步骤")
      } else {
        l(" steps", " 个步骤")
      })
    let note = if product.overlaps > 0 {
      l(" · Review stock overlaps · ", " · 检查毛坯重叠 · ") +
      product.overlaps.to_string()
    } else {
      l(
        " · Check against your brief. Clearance unverified.", " · 请核对需求，间隙尚未验证。",
      )
    }
    diagnosis = review_brief(r, steps)
    if diagnosis != "" {
      set(go, "textContent", v(l("Repair plan", "修正计划")))
    }
    set(
      evidence,
      "textContent",
      v(info + note + (if diagnosis == "" { "" } else { " " + diagnosis })),
    )
    set(apply, "disabled", v(false))
  }
  fn reset() {
    prior = None
    readers = []
    call_void(outline, "replaceChildren", [])
    call_void(form, "replaceChildren", [])
    set(status, "textContent", v(""))
    refresh()
  }
  fn use_task(reference : TaskRef?, name : String) {
    task = reference
    call_void(origin, "replaceChildren", [])
    if reference is Some(t) {
      el(origin, "small", task_label(t), "") |> ignore
      button(origin, l("Detach", "移除关联"), fn() { use_task(None, "") })
      |> ignore
      set(prompt, "value", v(name))
    }
    reset()
  }
  task_picker(source, use_task)
  fn show(d : DesignPlan) {
    prior = Some(d)
    call_void(outline, "replaceChildren", [])
    call_void(form, "replaceChildren", [])
    set(form, "scrollTop", v(0))
    readers = []
    let mut part = 0
    for s in d.steps {
      let labels = step_labels(s.op)
      let group = el(form, "section", "", "plan-step")
      let prefix = if s.op is ("box" | "cylinder" | "bracket") {
        part += 1
        "#" + part.to_string() + " · "
      } else {
        ""
      }
      el(group, "strong", prefix + labels[0], "") |> ignore
      let grid = el(group, "div", "", "assembly-grid")
      let fields = s.args.mapi((i, n) => field(grid, labels[i + 1], n))
      if d.steps.length() > 3 {
        button(outline, prefix + labels[0], fn() {
          call_void(group, "scrollIntoView", [obj([("block", v("nearest"))])])
          call_void(fields[0], "focus", [])
        })
        |> ignore
      }
      readers.push(fn() { { op: s.op, args: fields.map(num), } })
    }
    refresh()
  }
  set(prompt, "oninput", v(reset))
  set(form, "oninput", v(refresh))
  set(
    apply,
    "onclick",
    v(fn() {
      guard prior is Some(d) &&
        d.request == request() &&
        !truthy(prop(apply, "disabled")) else {
        return
      }
      let steps = read()
      let result = {
        ..d,
        manual: d.manual || Json(d.steps) != Json(steps),
        steps,
      }
      call_void(dlg, "close", [])
      submit(native(Json(result)))
    }),
  )
  set(
    go,
    "onclick",
    v(fn() -> V {
      let r = request()
      let feedback = if diagnosis == "" {
        ""
      } else {
        "\nThe original brief above is authoritative. Correct the following plan to match it. Resolve the problem using the given dimensions. Return the entire corrected plan with an empty question if resolved.\nPlan: " +
        Json(read()).stringify() +
        "\nProblem: " +
        diagnosis
      }
      set(intake, "inert", v(true))
      set(form, "inert", v(true))
      set(apply, "disabled", v(true))
      set(
        status,
        "textContent",
        v(l("MoonClaw is planning…", "MoonClaw 正在规划…")),
      )
      @host.promise(() => {
        let result = request_plan(
          "/api/design/orchestrate",
          obj([("request", v(r + feedback))]),
          controller,
        )
        if !truthy(prop(dlg, "open")) {
          return undef()
        }
        set(intake, "inert", v(false))
        set(form, "inert", v(false))
        refresh()
        let info = match result {
          Ok(reply) if text(reply, "schema") == "moonmold.design-plan.v1" &&
            text(reply, "model") == "qwen3:4b-instruct" =>
            try design_proposal(prop(reply, "plan")) catch {
              _ =>
                l(
                  "Incomplete plan. Clarify the parts and dimensions.", "计划不完整，请补充零件与尺寸。",
                )
            } noraise {
              p if p.question != "" => p.question
              p => {
                show({
                  kind: "designPlan",
                  id,
                  request: r,
                  session: text(reply, "session"),
                  model: text(reply, "model"),
                  manual: false,
                  task,
                  steps: p.steps,
                })
                ""
              }
            }
          Ok(reply) if text(reply, "error") == "incomplete" =>
            l(
              "Incomplete answer. Simplify the brief and retry.", "回答不完整，请简化描述后重试。",
            )
          _ =>
            l(
              "Check MoonClaw 0.1.7+2913 on PATH and local Ollama with qwen3:4b-instruct. Retry or use Assembly.",
              "请检查 PATH 中的 MoonClaw 0.1.7+2913 和本机 Ollama 的 qwen3:4b-instruct 模型。可重试或使用装配工具。",
            )
        }
        set(status, "textContent", v(info))
        undef()
      })
    }),
  )
  if initial is Some(d) {
    set(prompt, "value", v(d.request))
    use_task(d.task, d.request)
    show(d)
  } else {
    refresh()
  }
  call_void(dlg, "showModal", [])
  call_void(prompt, "focus", [])
}
