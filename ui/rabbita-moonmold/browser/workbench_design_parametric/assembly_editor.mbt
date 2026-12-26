///|
fn assembly_title(a : Assembly) -> String {
  if a.family == "plates" {
    l("Two plates and four spacers", "双层板与四根隔柱")
  } else if a.mounts.is_empty() {
    l("Case and lid", "外壳与盖板")
  } else {
    l("Case, lid and four posts", "外壳、盖板与四根支柱")
  }
}

///|
fn assembly_summary(a : Assembly) -> String {
  let h = a.seat()
  let w = a.width
  let d = a.depth
  let top = h + a.gap + a.lid
  let mut s = dims(Box(w, d, top)) +
    " mm · " +
    l("gap ", "间隙 ") +
    a.gap.to_string() +
    " mm"
  if a.mounts is [od, bore, inset] {
    let pitch = (w - 2 * inset).to_string() +
      " × " +
      (d - 2 * inset).to_string()
    let clearance = inset -
      od / 2 -
      (if a.family == "plates" { 0 } else { a.base })
    s = s +
      l(" · pitch ", " · 孔距 ") +
      pitch +
      " mm · 4 × Ø" +
      bore.to_string() +
      l(" mm · side clearance ", " mm · 侧向净距 ") +
      clearance.to_string() +
      " mm"
  }
  s
}

///|
fn mount_assembly(rail : V, link : V, id : V, allowed : V, submit : V) -> Unit {
  let linked = exists(link)
  let label = if linked {
    l("Assembly", "装配")
  } else {
    l("AI assembly", "AI 装配")
  }
  let b = button(rail, label, fn() {
    if !truthy(invoke(allowed, [])) {
      return
    }
    let spec : Assembly = if linked {
      @json.from_json(parsed(prop(link, "spec"))) catch {
        _ => return
      }
    } else {
      {
        family: "enclosure",
        width: 100,
        depth: 60,
        height: 30,
        base: 2,
        lid: 3,
        gap: 0,
        mounts: [8, 3, 8],
        origin: [0, 0, 0],
      }
    }
    assembly_editor(
      {
        kind: "assembly",
        id: if linked {
          text(link, "id")
        } else {
          string(id)
        },
        mode: if linked {
          "edit"
        } else {
          "create"
        },
        spec,
        brief: Manual,
      },
      fn(change) {
        if truthy(invoke(allowed, [])) {
          invoke(submit, [change]) |> ignore
        }
      },
    )
  })
  call_void(b, "setAttribute", [v("data-assembly"), v("")])
  if linked {
    call_void(rail, "insertBefore", [b, prop(rail, "firstChild")])
  }
}

///|
fn describe_assembly(block : V, raw : V, preview : V) -> Unit {
  let change = assembly_change(parsed(raw)) catch { _ => return }
  let a = change.spec
  let plates = a.family == "plates"
  el(block, "strong", assembly_title(a), "") |> ignore
  if change.mode == "unlink" {
    el(
      block,
      "p",
      l(
        "Keep every part and placement. Dimensions will become independent.", "保留所有零件与位置，尺寸将不再联动。",
      ),
      "",
    )
    |> ignore
    return
  }
  if change.brief is Local(request, model, manual) {
    el(block, "p", request, "ai-request") |> ignore
    el(
      block,
      "small",
      model +
      (if manual { l(" · edited by hand", " · 已手动修改") } else { "" }),
      "",
    )
    |> ignore
  }
  el(block, "p", assembly_summary(a), "ft-evidence") |> ignore
  let base = if plates {
    l("Bottom ", "下板 ")
  } else {
    l("Wall ", "壁厚 ")
  }
  let height = if plates {
    l(" · spacer ", " · 隔柱高 ")
  } else {
    l(" · case height ", " · 壳高 ")
  }
  el(
    block,
    "p",
    base +
    a.base.to_string() +
    height +
    a.height.to_string() +
    l(" · cover ", " · 盖厚 ") +
    a.lid.to_string() +
    " mm",
    "",
  )
  |> ignore
  if a.mounts is [od, _, inset] {
    el(
      block,
      "p",
      l("Posts Ø", "支柱 Ø") +
      od.to_string() +
      l(" · edge inset ", " · 孔心边距 ") +
      inset.to_string() +
      " mm",
      "",
    )
    |> ignore
  }
  if a.origin.any(n => n != 0) {
    el(
      block,
      "p",
      l("Origin ", "原点 ") +
      a.origin.map(n => n.to_string()).join(", ") +
      " mm",
      "",
    )
    |> ignore
  }
  button(block, l("Edit assembly", "编辑装配"), fn() {
    assembly_editor(change, revising=true, fn(updated) {
      invoke(preview, [sequence([updated]), undef(), v(false)]) |> ignore
    })
  })
  |> ignore
}

///|
fn assembly_fields(parent : V, a : Assembly) -> () -> Assembly {
  let plates = a.family == "plates"
  let w = field(parent, l("Width", "宽度"), a.width)
  let d = field(parent, l("Depth", "深度"), a.depth)
  let h = field(
    parent,
    if plates {
      l("Spacer height", "隔柱高")
    } else {
      l("Case height", "壳高")
    },
    a.height,
  )
  let b = field(
    parent,
    if plates {
      l("Bottom thickness", "下板厚")
    } else {
      l("Wall", "壁厚")
    },
    a.base,
  )
  let t = field(
    parent,
    if plates {
      l("Top thickness", "上板厚")
    } else {
      l("Lid thickness", "盖厚")
    },
    a.lid,
  )
  let g = field(parent, l("Vertical gap", "垂直间隙"), a.gap)
  let mounts = []
  if a.mounts is [od, bore, inset] {
    mounts.push(field(parent, l("Post diameter", "柱外径"), od))
    mounts.push(field(parent, l("Bore", "孔径"), bore))
    mounts.push(field(parent, l("Edge inset", "孔心边距"), inset))
  }
  let detail = el(parent, "details", "", "")
  el(detail, "summary", l("Assembly origin", "装配原点"), "") |> ignore
  let coords = el(detail, "div", "", "assembly-grid")
  let origin = Array::makei(3, i => {
    field(coords, ["X", "Y", "Z"][i], a.origin[i])
  })
  fn() {
    {
      family: a.family,
      width: num(w),
      depth: num(d),
      height: num(h),
      base: num(b),
      lid: num(t),
      gap: num(g),
      mounts: mounts.map(num),
      origin: origin.map(num),
    }
  }
}

///|
fn assembly_editor(
  change : AssemblyChange,
  revising~ : Bool = false,
  submit : (V) -> Unit,
) -> Unit {
  let fresh = change.mode == "create"
  let dlg = el(
    prop(global_value("document"), "body"),
    "dialog",
    "",
    "design ai-model assembly-editor",
  )
  let title = if fresh {
    l("Create assembly", "创建装配")
  } else {
    l("Edit assembly", "编辑装配")
  }
  set(dlg, "ariaLabel", v(title))
  el(dlg, "h2", title + " · mm", "") |> ignore
  let prompt = el(
    el(
      dlg,
      "label",
      if fresh {
        l("Describe an assembly", "描述装配")
      } else {
        l("Describe a change", "描述修改")
      },
      "",
    ),
    "textarea",
    "",
    "",
  )
  set(prompt, "rows", v(2))
  set(prompt, "maxLength", v(1500))
  let example = if fresh {
    l(
      "100 × 60 × 30 case, 2 wall, 3 lid, four posts OD 8, bore 3, inset 8", "100×60×30 外壳，壁厚 2，盖厚 3，四根柱外径 8，孔径 3，距边 8",
    )
  } else {
    l("Change width to 120 mm", "宽度改为 120 mm")
  }
  set(prompt, "placeholder", v(example))
  let row = el(dlg, "div", "", "assembly-prompt")
  el(
    row,
    "small",
    l(
      "Local Qwen · Accepted requests are saved.", "本机 Qwen · 已采纳的描述会随设计保存。",
    ),
    "",
  )
  |> ignore
  let generate = l("Fill dimensions", "提取尺寸")
  let go = button(row, generate, fn() {  })
  let status = el(dlg, "output", "", "")
  set(status, "role", v("status"))
  let form = el(dlg, "div", "", "assembly-form")
  let family = choice(
    form,
    l("Layout", "结构"),
    [
      (
        "enclosure",
        l("Case, lid and four posts", "外壳、盖板与四根支柱"),
      ),
      ("plain", l("Case and lid", "外壳与盖板")),
      ("plates", l("Two plates and four spacers", "双层板与四根隔柱")),
    ],
    "enclosure",
  )
  set(family, "disabled", v(!fresh))
  let fields = el(form, "div", "", "assembly-grid")
  let evidence = el(form, "output", "", "ft-evidence")
  let footer = el(dlg, "footer", "", "")
  let controller = create("AbortController", [])
  set(
    dlg,
    "onclose",
    v(fn() {
      call_void(controller, "abort", [])
      call_void(dlg, "remove", [])
    }),
  )
  fn finish(a : AssemblyChange) {
    call_void(dlg, "close", [])
    submit(native(Json(a)))
  }
  if !fresh && !revising {
    button(footer, l("Unlink parts", "解除联动"), fn() {
      finish({ ..change, mode: "unlink", brief: Manual, })
    })
    |> ignore
  }
  button(footer, l("Cancel", "取消"), fn() { call_void(dlg, "close", []) })
  |> ignore
  let apply = button(footer, l("Preview assembly", "预览装配"), fn() {  })
  set(apply, "className", v("primary"))
  let mut read = fn() { change.spec }
  let mut prior = change
  fn request() -> String {
    string(call(prop(prompt, "value"), "trim", []))
  }
  fn refresh() {
    let a = read()
    let problem = try a.members() catch {
      e => message(e)
    } noraise {
      _ => ""
    }
    set(
      evidence,
      "textContent",
      v(if problem == "" { assembly_summary(a) } else { problem }),
    )
    let pending = request() != "" &&
      (match prior.brief {
        Manual => true
        Local(r, _, _) => r != request()
      })
    set(go, "disabled", v(request() == ""))
    set(apply, "disabled", v(pending || problem != ""))
  }
  fn show(a : Assembly) {
    set(
      family,
      "value",
      v(if a.mounts.is_empty() { "plain" } else { a.family }),
    )
    call_void(fields, "replaceChildren", [])
    read = assembly_fields(fields, a)
    refresh()
  }
  if change.brief is Local(r, _, _) {
    set(prompt, "value", v(r))
  }
  show(change.spec)
  set(
    prompt,
    "oninput",
    v(fn() {
      set(status, "textContent", v(""))
      refresh()
    }),
  )
  set(fields, "oninput", v(refresh))
  set(
    family,
    "onchange",
    v(fn() {
      let a = read()
      let mounts = if value(family) == "plain" {
        []
      } else if a.mounts.is_empty() {
        [8.0, 3, 8]
      } else {
        a.mounts
      }
      show({
        ..a,
        family: if value(family) == "plates" {
          "plates"
        } else {
          "enclosure"
        },
        mounts,
      })
    }),
  )
  set(
    apply,
    "onclick",
    v(fn() {
      let a = read()
      if !fresh && !revising && Json(a) == Json(change.spec) {
        set(
          status,
          "textContent",
          v(
            l(
              "Change a dimension to preview.", "请修改尺寸后再预览。",
            ),
          ),
        )
        return
      }
      let brief = match prior.brief {
        Local(r, m, manual) if r == request() =>
          Local(r, m, manual || Json(a) != Json(prior.spec))
        _ => Manual
      }
      finish({ ..change, spec: a, brief, })
    }),
  )
  set(
    go,
    "onclick",
    v(fn() -> V {
      let r = request()
      let source = if fresh { None } else { Some(read()) }
      let manual = source is Some(current) &&
        (revising || Json(current) != Json(change.spec))
      let input = obj([
        ("request", v(r)),
        ("target", v(if fresh { "create" } else { change.spec.family })),
      ])
      set(prompt, "disabled", v(true))
      set(go, "disabled", v(true))
      set(form, "inert", v(true))
      set(apply, "disabled", v(true))
      set(
        status,
        "textContent",
        v(l("Reading dimensions…", "正在提取尺寸…")),
      )
      @host.promise(() => {
        let result = request_plan("/api/design/assembly", input, controller)
        if !truthy(prop(dlg, "open")) {
          return undef()
        }
        set(prompt, "disabled", v(false))
        set(form, "inert", v(false))
        refresh()
        let info = match result {
          Ok(reply) if text(reply, "schema") == "moonmold.assembly-plan.v1" &&
            text(reply, "model") == "qwen3:4b-instruct" =>
            try proposal(parsed(prop(reply, "plan"))) catch {
              _ =>
                l(
                  "Check the description and retry.", "请核对描述后重试。",
                )
            } noraise {
              p if p.question != "" => p.question
              p =>
                try compile_assembly(source, p) catch {
                  e => message(e)
                } noraise {
                  a => {
                    prior = {
                      ..change,
                      spec: a,
                      brief: Local(r, text(reply, "model"), manual),
                    }
                    show(a)
                    l(
                      "Review the dimensions before preview.", "请核对尺寸后再预览。",
                    )
                  }
                }
            }
          _ =>
            l(
              "Start Ollama with qwen3:4b-instruct and retry, or clear the description to edit by hand.",
              "请启动本机 Ollama 与 qwen3:4b-instruct 后重试，或清空描述手动修改。",
            )
        }
        set(status, "textContent", v(info))
        undef()
      })
    }),
  )
  call_void(dlg, "showModal", [])
  call_void(prompt, "focus", [])
}
