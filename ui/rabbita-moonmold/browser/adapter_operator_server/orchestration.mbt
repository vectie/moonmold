///|
// One private text-only turn. The user's normal agent, tools, books and
// provider configuration never enter this process or the design file.
let design_prompt =
  #|Return exactly one compact JSON object with keys "steps" and "question". Each step is {"op":"operation_name","args":[numbers]}. Set question to "" for a complete plan. No explanation. An enclosure with a lid MUST start with "enclosure", never "box".
  #|Use up to 12 ordered steps. Numbers only in args, millimetres, degrees. Choose one route.
  #|A. Linked assembly: enclosure[outerWidth,depth,caseHeight,wall,lidThickness,lidGap] OR plates[width,depth,spaceBetween,baseThickness,topThickness,gap]. Default lid gap 0. Optional mounts[postOuterDiameter,bore,inset] creates four hollow posts and corresponding lid holes. Then optional wall_slot[length,width,u,v] on right wall only, vent_row[diameter,count,endMargin,y] on lid.
  #|B. Independent parts: start each part with box[width,depth,height], bracket[width,depth,height,thickness] or cylinder[diameter,height]. Append top features on that part: hole[diameter,u,v], corner_holes[diameter,inset], hole_ring[diameter,radius,count], shell[wall], slot[length,width,u,v], pad[width,depth,height,u,v], pocket[width,depth,height,u,v], round[radius], chamfer[inset]. First part is fixed. Each later part MUST include one connection to an earlier part by number (first=1): stack[parent,gap] centred above it, hinge_x[parent,min,max,angle] or slide_z[parent,min,max,position] through centres. Optional follow_width[scale,extra] after connection drives current width from parent width.
  #|u,v and y are offsets from centre, default 0. Include every requested detail. For unsupported or missing dimensions return {"steps":[],"question":"one concise question in user's language"}.

///|
fn planning_instructions(brief : String) -> String {
  let lower = string(call(v(brief), "toLowerCase", []))
  if ["enclosure", "case", "外壳", "盒盖"].any(word => lower.contains(word)) &&
    ["lid", "盖"].any(word => lower.contains(word)) {
    let case_prompt =
      #|Extract dimensions from the design brief. Return JUST the JSON object. Use this format, replacing capital letters by numbers in mm. Omit any step whose feature was not requested.
      #|{"steps":[{"op":"enclosure","args":[W,D,H,T,L,G]},{"op":"mounts","args":[OD,B,I]},{"op":"wall_slot","args":[A,F,U,V]},{"op":"vent_row","args":[DIAM,N,M,Y]}],"question":""}
      #|enclosure = outside width, depth, height, wall thickness, lid thickness, gap (default 0).
      #|mounts = four posts: outside diameter, bore diameter, edge inset.
      #|wall_slot = right side slot length, width, horizontal offset, vertical offset.
      #|vent_row = lid vent diameter, number, end margin, Y offset.
      #|Centred offsets are 0. Include every requested step. For missing sizes or unsupported features return empty steps with a short question. Never return a question together with steps.
    return case_prompt
  }
  if ["plate", "corner holes", "四角孔", "上板", "底板"].any(word => {
      lower.contains(word)
    }) {
    return design_prompt +
      "\n" +
      (
        #|A plate with four corner holes uses box then ONE corner_holes step, never repeated hole steps. For multiple plates of different sizes use box for each, not plates. For a child stacked above its parent with proportional width, use box then stack then follow_width. Extra width defaults to 0.
        #|四角孔只用一个 corner_holes，禁止拆成多个 hole。不同尺寸的上下板分别用 box。上板在底板上方用 stack，父件序号为 1。宽度跟随用 follow_width 放在 stack 之后。
      )
  }
  design_prompt
}

///|
fn encode_json(value : V) -> V {
  call(global_value("JSON"), "stringify", [value])
}

///|
async fn claw_ready(root : String, child : V, signal : V) -> Int32 {
  let file = v(root + "/runtime/.moonsuite/products/moonclaw/daemon.json")
  for _ in 0..<100 {
    guard !truthy(prop(signal, "aborted")) &&
      same(prop(child, "exitCode"), absent) &&
      truthy(prop(child, "pid")) else {
      fail("MoonClaw stopped")
    }
    if wrap_async(() => {
        let data = wait(() => {
          call(prop(api_bindings, "dependency_24"), "readFile", [
            file,
            v("utf8"),
          ])
        })
        @host.checked(() => call(global_value("JSON"), "parse", [data]))
      })
      is Ok(info) &&
      same(prop(info, "pid"), prop(child, "pid")) {
      let port = scalar(info, "port").to_int()
      // Earlier builds predate the text-only catalog flag.
      let version = call(prop(info, "version"), "split", [v("+")])
      let build = prop(
        call(v(@host.text(version, "1")), "split", [v(".")]),
        "0",
      )
      guard port > 0 &&
        port < 65536 &&
        @host.text(version, "0") == "0.1.7" &&
        number(build) >= 2869 else {
        fail("Unsupported MoonClaw runtime")
      }
      return port
    }
    wait(() => {
      make(global_value("Promise"), [
        v(fn(resolve : V, _reject : V) -> V {
          invoke(global_value("setTimeout"), [resolve, v(50)])
        }),
      ])
    })
    |> ignore
  }
  fail("MoonClaw startup timed out")
}

///|
async fn claw_turn(root : String, signal : V, brief : String) -> V {
  let fs = prop(api_bindings, "dependency_24")
  let book = root + "/book"
  let runtime = root + "/runtime"
  let models = runtime + "/.moonsuite/products/moonclaw/models"
  let sandbox = root + "/control/execution-sandbox"
  let config = sandbox + "/design.json"
  for dir in [book, models, sandbox] {
    wait(() => {
      call(fs, "mkdir", [
        v(dir),
        obj([("recursive", v(true)), ("mode", v(448))]),
      ])
    })
    |> ignore
  }
  fn nonce(n : Int32) -> V {
    call(
      call(prop(api_bindings, "dependency_21"), "randomBytes", [v(n)]),
      "toString",
      [v("hex")],
    )
  }
  let token = nonce(32)
  let instance = nonce(16)
  let data = obj([
    ("protocol_version", v(1)),
    ("workspace_root", v(book)),
    ("workspace_id", v("moonmold")),
    ("trusted_book_roots", sequence([])),
    ("auth_token", token),
    ("instance_id", instance),
  ])
  wait(() => {
    call(fs, "writeFile", [
      v(config),
      encode_json(data),
      obj([("mode", v(384))]),
    ])
  })
  |> ignore
  let model = obj([
    ("name", v("moonmold-local")),
    ("model_name", v(planner_model)),
    ("model_type", v("saas/openai")),
    ("api_key", v("local")),
    ("text_only", v(true)),
    ("safe_zone_tokens", v(8192)),
    ("base_url", v("http://127.0.0.1:11434/v1")),
  ])
  wait(() => {
    call(fs, "writeFile", [
      v(models + "/models.json"),
      encode_json(sequence([model])),
    ])
  })
  |> ignore
  let env = obj([
    ("HOME", v(root)),
    ("TMPDIR", v(root)),
    ("LEPUSA_APP_DATA_DIR", v(root)),
    ("MOONDESK_EXECUTION_SANDBOX_CONFIG", v(config)),
    ("PATH", @host.get(global_value("process"), "env.PATH")),
  ])
  let child = @host.checked(() => {
    call(prop(api_bindings, "dependency_22"), "spawn", [
      v("moonclaw"),
      sequence([v("daemon"), v("--serve"), v(runtime), v("--port"), v("0")]),
      obj([("cwd", v(root)), ("stdio", v("ignore")), ("env", env)]),
    ])
  })
  let closed = make(global_value("Promise"), [
    v(fn(resolve : V, _reject : V) -> V {
      call(child, "once", [v("error"), resolve]) |> ignore
      call(child, "once", [v("close"), resolve])
    }),
  ])
  let attempt = wrap_async(() => {
    let port = claw_ready(root, child, signal)
    let id = call(prop(api_bindings, "dependency_21"), "randomUUID", [])
    let base = "http://127.0.0.1:" +
      port.to_string() +
      "/v1/code/sessions/" +
      string(id)
    let headers = obj([
      ("content-type", v("application/json")),
      ("x-moonclaw-execution-token", token),
      ("x-moonclaw-instance-id", instance),
    ])
    async fn post(path : String, body : V) -> V {
      let res = wait(() => {
        invoke(global_value("fetch"), [
          v(base + path),
          obj([
            ("method", v("POST")),
            ("headers", headers),
            ("redirect", v("error")),
            ("signal", signal),
            ("body", encode_json(body)),
          ]),
        ])
      })
      guard truthy(prop(res, "ok")) else { fail("MoonClaw unavailable") }
      wait(() => call(res, "json", []))
    }
    let queue = post(
      "/commands",
      obj([
        ("protocol", v("mooncode.v1")),
        ("session_id", id),
        ("book_root", v(book)),
        ("command", v("prompt")),
        ("model", prop(model, "name")),
        ("text", v(planning_instructions(brief) + "\nDesign: " + brief)),
        ("web_search", v(false)),
        ("packet", obj([("command_id", id)])),
        (
          "payload",
          obj([
            ("planner_max_steps", v(1)),
            ("planner_timeout_ms", v(60000)),
            ("task_intent", v("read_only")),
          ]),
        ),
      ]),
    )
    guard truthy(prop(queue, "accepted")) && same(prop(queue, "command_id"), id) else {
      fail("MoonClaw rejected prompt")
    }
    let turn = post("/runtime-turn", obj([("book_root", v(book))]))
    guard @host.text(turn, "protocol") == "mooncode.v1" &&
      @host.text(turn, "owner") == "moonclaw" &&
      same(prop(turn, "session_id"), id) &&
      same(prop(turn, "command_id"), id) &&
      @host.text(turn, "turn_receipt.status") == "runtime-completed" &&
      truthy(@host.get(turn, "execution.completed")) &&
      same(@host.get(turn, "execution.planner.model"), prop(model, "name")) &&
      same(@host.get(turn, "execution.tool_results.length"), v(1)) &&
      @host.text(turn, "execution.tool_results.0.tool") == "finish" &&
      truthy(@host.get(turn, "execution.tool_results.0.result.ok")) else {
      fail("Incomplete MoonClaw turn")
    }
    let answer = @host.text(
      turn, "execution.tool_results.0.result.metadata.answer",
    )
    let raw = call(v(answer), "trim", [])
    let contents = if string(raw).has_prefix("```json") &&
      string(raw).has_suffix("```") {
      call(raw, "slice", [v(7), v(-3)])
    } else {
      raw
    }
    guard answer.length() <= 8192 &&
      wrap_exception(() => call(global_value("JSON"), "parse", [contents]))
      is Ok(plan) else {
      return obj([("error", v("incomplete"))])
    }
    obj([
      ("schema", v("moonmold.design-plan.v1")),
      ("model", v(planner_model)),
      ("session", id),
      ("plan", plan),
    ])
  })
  if truthy(prop(child, "pid")) && same(prop(child, "exitCode"), absent) {
    call(child, "kill", [v("SIGKILL")]) |> ignore
  }
  wait(() => closed) |> ignore
  match attempt {
    Ok(result) => result
    Err(_) => obj([("error", v("unavailable"))])
  }
}

///|
async fn orchestrate(workspace : V, input : V, client : V) -> V {
  @host.checked(() => {
    exact_keys(input, sequence([v("request")]), v("design brief"))
  })
  |> ignore
  guard type_name(prop(input, "request")) == "string" &&
    @host.text(input, "request").length() <= 4000 &&
    string(call(prop(input, "request"), "trim", [])) != "" else {
    fail("Invalid design brief")
  }
  let abort = global_value("AbortSignal")
  let signal = call(abort, "any", [
    sequence([client, call(abort, "timeout", [v(70000)])]),
  ])
  let fs = prop(api_bindings, "dependency_24")
  let canonical = wait(() => call(fs, "realpath", [workspace]))
  let root = wait(() => {
    call(fs, "mkdtemp", [v(string(canonical) + "/.design-")])
  })
  let result = wrap_async(() => {
    claw_turn(string(root), signal, @host.text(input, "request"))
  })
  wait(() => {
    call(fs, "rm", [root, obj([("recursive", v(true)), ("force", v(true))])])
  })
  |> ignore
  match result {
    Ok(reply) => reply
    Err(_) => obj([("error", v("unavailable"))])
  }
}
