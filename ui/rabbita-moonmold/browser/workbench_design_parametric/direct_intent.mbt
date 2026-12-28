///|
#derive(Eq, FromJson, ToJson)
priv struct FaceNote {
  request : String
  model : String
  step : Instruction
}

///|
fn face_request(input : String) -> String {
  input.trim(chars=" \t\r\n").to_owned()
}

///|
fn face_instruction(
  step : Instruction,
  role : @brep.Role,
  current : @brep.Edit,
) -> @brep.Edit raise {
  let plane = role is Planar
  fn valid(k : Double, r : Double) -> Bool {
    ((k == 0 && r == 1) || k == 1 || k == 2) && r > 0 && r.is_finite()
  }
  let axis = if step.op.has_suffix("_v") {
    @solid.v(0, 1, 0)
  } else {
    @solid.v(1, 0, 0)
  }
  match (step.op, step.args) {
    ("match_band", [k, r, h, t]) if role is Swept &&
      current is MatchBand(a, _, _, b, _, _) &&
      valid(k, r) &&
      valid(h, t) => MatchBand(a, k.to_int(), r, b, h.to_int(), t)
    ("match_surface", [k, r]) if role is Swept &&
      current is MatchFace(other, _, _) &&
      valid(k, r) => MatchFace(other, k.to_int(), r)
    (_, _) if current is (MatchFace(_, _, _) | MatchBand(_, _, _, _, _, _)) =>
      fail("Invalid face suggestion")
    ("vary_radius", [a, m, b]) if current
      is (VaryRadius(_, _, _) | Fillet(_, []) | Chamfer(_, [])) =>
      VaryRadius(a, m, b)
    ("fillet", [d]) if current is VaryRadius(_, _, _) => Fillet(d, [])
    ("chamfer", [d]) if current is VaryRadius(_, _, _) => Chamfer(d, [])
    ("fillet", [d]) if current is (Fillet(_, keys) | Chamfer(_, keys)) =>
      Fillet(d, keys)
    ("chamfer", [d]) if current is (Fillet(_, keys) | Chamfer(_, keys)) =>
      Chamfer(d, keys)
    (_, _) if current.target_kind() is Edge => fail("Invalid face suggestion")
    ("offset", [d]) => Offset(d)
    ("shell", [d]) if plane && current is Hollow(_, other) => Hollow(d, other)
    ("shell", [d]) if plane => Hollow(d, None)
    (
      "drill"
      | "counterbore"
      | "countersink"
      | "round_thread",
      [u, w, diameter, depth, .. extras],
    ) if plane && depth >= 0 && diameter > 0 => {
      let entry : @brep.HoleEntry = match (step.op, extras.to_owned()) {
        ("drill", []) => Plain
        ("counterbore", [d, h]) => Counterbore(d, h)
        ("countersink", [d, a]) => Countersink(d, a)
        ("round_thread", [p, g, hand]) if hand == 1 || hand == -1 =>
          RoundThread(p, g, hand < 0)
        _ => fail("Invalid hole dimensions")
      }
      Drill({
        u,
        v: w,
        diameter,
        depth: if depth == 0 {
          None
        } else {
          Some(depth)
        },
        entry,
      })
    }
    ("move", [x, y]) => Move(@solid.v(x, y, 0))
    ("diameter", [d]) if role is Cylindrical => Diameter(d)
    ("rotate_u" | "rotate_v", [a]) => Rotate(axis, a)
    ("draft_u" | "draft_v", [a, h]) if plane => Draft(axis, a, h)
    ("split_u" | "split_v", [n]) if plane => Divide(axis, n)
    ("heal", []) => Heal
    ("keep_positive" | "keep_negative", [h]) if plane =>
      Slice(h, step.op == "keep_positive")
    ("replace", [gap]) if plane &&
      current is (Replace(target, _) | Merge(target)) => Replace(target, gap)
    ("merge", []) if plane && current is (Replace(target, _) | Merge(target)) =>
      Merge(target)
    _ => fail("Invalid face suggestion")
  }
}

///|
fn face_suggestion(s : Section, request : String, raw : Json) -> Section raise {
  guard s.form is Direct(current) &&
    raw
    is {
      "schema": String("moonmold.face-plan.v1"),
      "model": String("qwen3:4b-instruct"),
      "plan": plan,
      ..
    } &&
    raw ==
    (
      {
        "schema": "moonmold.face-plan.v1",
        "model": "qwen3:4b-instruct",
        "plan": plan,
      } : Json) else {
    fail("Invalid face suggestion")
  }
  let p = proposal(plan)
  if p.steps.is_empty() && !p.question.is_empty() {
    fail(p.question)
  }
  guard p.question.is_empty() && p.steps is [step] else {
    fail("Invalid face suggestion")
  }
  let op = face_instruction(step, support(s.anchor).role, current)
  {
    ..s,
    form: Direct(op),
    suggestion: Some({ request, model: "qwen3:4b-instruct", step, }),
  }
}

///|
fn SectionEditor::face_assistant(
  e : SectionEditor,
  key : Support,
  edit : @brep.Edit,
) -> Unit {
  let edge = key.reference.kind is Edge
  let surface = if edge {
    "edge"
  } else if edit is MatchBand(_, _, _, _, _, _) {
    "band"
  } else if edit is MatchFace(_, _, _) {
    "seam"
  } else if key.role is Cylindrical {
    "cylinder"
  } else if edit is (Merge(_) | Replace(_, _)) {
    "planes"
  } else {
    "plane"
  }
  e.edit_assistant(
    surface,
    if edge {
      l("Ask AI to finish edges", "让 AI 处理边")
    } else {
      l("Ask AI to edit this face", "让 AI 修改此面")
    },
    if edge {
      l("Fillet with a 2 mm radius", "添加半径 2 mm 的圆角")
    } else if edit is MatchBand(_, _, _, _, _, _) {
      l(
        "Blend G2 to G2 with scales 0.8 and 1", "两端 G2 过渡，切向比例分别为 0.8 和 1",
      )
    } else if edit is MatchFace(_, _, _) {
      l(
        "Match G2 with tangent scale 0.8", "匹配 G2 曲率，切向比例 0.8",
      )
    } else if key.role is Cylindrical {
      l("Set diameter to 8 mm", "把直径改为 8 mm")
    } else {
      l("Push this face out by 5 mm", "将这个面向外推 5 mm")
    },
    "/api/design/face",
    "moonmold.face-plan.v1",
    face_suggestion,
  )
}

///|
fn SectionEditor::edit_assistant(
  e : SectionEditor,
  surface : String,
  title : String,
  example : String,
  route : String,
  schema : String,
  apply : (Section, String, Json) -> Section raise,
) -> Unit {
  edit_assistant_form(
    e.fields,
    surface,
    title,
    example,
    route,
    schema,
    e.current().suggestion,
    fn() {
      (surface != "regions" && surface != "material") ||
      !truthy(prop(e.submit, "disabled"))
    },
    fn() { e.current().freeze() },
    fn(s, request, reply) raise {
      let next = apply(s, request, reply)
      e.g.layers[e.index] = next
      if next.form.loft_data() is Some(_) && next.suggestion is Some(note) {
        match (note.step.op, note.step.args) {
          ("guide", [vertex, span, _, _]) => {
            e.guide = vertex.to_int()
            e.span = span.to_int()
          }
          ("station_height", [i, _]) | ("position", [i, _]) => {
            e.station = i.to_int() - 1
            e.active = 0
          }
          _ => ()
        }
      }
      e.render()
    },
  )
}

///|
fn[T : Eq] edit_assistant_form(
  fields : V,
  surface : String,
  title : String,
  example : String,
  route : String,
  schema : String,
  previous : FaceNote?,
  ready : () -> Bool,
  snapshot : () -> T,
  apply : (T, String, Json) -> Unit raise,
) -> Unit {
  let box = el(fields, "details", "", "geo-datum")
  el(box, "summary", title, "") |> ignore
  let panel = el(box, "div", "", "geo-stack direct-panel")
  let label = l("Describe one change", "描述一项修改")
  let prompt = el(panel, "textarea", "", "")
  set(prompt, "ariaLabel", v(label))
  set(prompt, "placeholder", v(example))
  set(prompt, "maxLength", v(1500))
  set(prompt, "rows", v(2))
  let ask = button(panel, l("Suggest edit", "生成修改建议"), fn() {  })
  let status = el(
    panel,
    "small",
    l(
      "Local Ollama · Only the description and target type are sent.", "本机 Ollama · 仅发送描述和目标类型。",
    ),
    "",
  )
  set(status, "role", v("status"))
  if previous is Some(r) {
    el(fields, "small", r.model + " · " + r.request, "direct-note") |> ignore
    set(prompt, "value", v(r.request))
  }
  set(
    ask,
    "onclick",
    v(fn() {
      let request = face_request(value(prompt))
      if !ready() {
        set(
          status,
          "textContent",
          v(
            l(
              "Resolve the region selection first.", "请先确认区域选择。",
            ),
          ),
        )
        return
      }
      if request.is_empty() {
        set(status, "textContent", v(label))
        return
      }
      let s = snapshot()
      let controller = create("AbortController", [])
      let input = obj([("request", v(request)), ("surface", v(surface))])
      set(ask, "disabled", v(true))
      set(
        status,
        "textContent",
        v(l("Waiting for local model…", "正在等待本机模型…")),
      )
      @host.promise(() => {
        let result = request_plan(route, input, controller)
        if !truthy(prop(ask, "isConnected")) {
          return undef()
        }
        set(ask, "disabled", v(false))
        let error = if s != snapshot() || request != face_request(value(prompt)) {
          l(
            "The edit changed. Try again.", "编辑已改变，请重新生成。",
          )
        } else if result is Ok(reply) && text(reply, "schema") == schema {
          apply(s, request, parsed(reply)) catch {
            err => {
              set(status, "textContent", v(message(err)))
              return undef()
            }
          }
          set(
            status,
            "textContent",
            v(
              l(
                "Review the selection before previewing.", "预览前请确认选择。",
              ),
            ),
          )
          return undef()
        } else {
          l(
            "Start Ollama with qwen3:4b-instruct and try again.", "启动 Ollama 和 qwen3:4b-instruct 后重试。",
          )
        }
        set(status, "textContent", v(error))
        undef()
      })
      |> ignore
    }),
  )
}
