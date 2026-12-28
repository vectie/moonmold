///|
let planner_model = "qwen3:4b-instruct"

///|
let instructions =
  #|Translate the user's CAD request into a minimal ordered list of operations in millimetres. Respect the locked target. Use absolute dimensions. Do not invent sizes, extra features, or replace unsupported operations. If unclear, unsupported or missing dimensions return empty steps and a short question in the user's language. For valid steps question is empty.
  #|CREATE (base null) starts with box[width,depth,height] or cylinder[diameter,height] or bracket[width,depth,total_height,thickness] (L bracket, rear upright). An open top enclosure is box then shell. Never create stock in ADD mode.
  #|CREATE or ADD (focus -1): append round[radius] or chamfer[setback] for vertical corners, shell[wall] opens +Z, then face operations. corner_holes[diameter,inset] means four through holes with centres inset from both edges. hole_ring[diameter,ring_radius,count]. hole[diameter,u,v], slot[length,width,u,v], pocket[width,depth,cut_depth,u,v], pad[width,depth,height,u,v]. u,v are centre offsets, 0,0 for centred. Use only the selected face.
  #|EDIT (focus 0 stock or positive selected feature id): change just the requested property with width[n], depth[n], height[n], diameter[n], inset[n], radius[n], thickness[n] or suppress[], resume[], remove[]. Never repeat unchanged operations.
  #|Example CREATE 100 x 60 x 6 plate, four 5 mm holes 8 from edges => {"steps":[{"op":"box","args":[100,60,6]},{"op":"corner_holes","args":[5,8]}],"question":""}
  #|Example CREATE 80×50×30 开口盒，壁厚 2 => {"steps":[{"op":"box","args":[80,50,30]},{"op":"shell","args":[2]}],"question":""}
  #|Example EDIT 将孔径改为 4 => {"steps":[{"op":"diameter","args":[4]}],"question":""}

///|
let fit_instructions =
  #|When a box is to FIT an object, the object size is NOT stock size. Use only fit_box[item_width,item_depth,item_height,clearance_per_side,wall]. Copy the raw item dimensions, never calculate the resulting size. Open at top, item top flush, wall equals floor. Ask if clearance or wall is missing. Use box then shell only for explicit external box dimensions.
  #|Example CREATE 给 60×40×20 mm 物品做开口盒，四周各留 0.5 mm，壁厚底厚都是 3 mm => {"steps":[{"op":"fit_box","args":[60,40,20,0.5,3]}],"question":""}

///|
let item_instructions =
  #|Translate a requested change to an item into operations. Target is [Fit, shell ID, item width, item depth, item height, gap per side] in mm. Only return requested absolute changes to width[n], depth[n], height[n] or clearance[n] of the ITEM. Never compute outer dimensions. For unsupported or unclear requests ask a short question with empty steps.
  #|Example: Set item width to 45 mm. => {"steps":[{"op":"width","args":[45]}],"question":""}
  #|Example: 每侧间隙改为 2 mm => {"steps":[{"op":"clearance","args":[2]}],"question":""}

///|
fn plan_format(create : Bool, focus : Double) -> V {
  let names = if focus == -3 || focus == -4 {
    [
      if focus == -3 {
        "wall_slot"
      } else {
        "vent_row"
      },
      "hole",
      "slot",
      "pocket",
      "pad",
      "corner_holes",
      "hole_ring",
    ]
  } else if focus == -2 {
    ["width", "depth", "height", "clearance"]
  } else if focus < 0 {
    let a = if create { ["box", "cylinder", "bracket", "fit_box"] } else { [] }
    a.append([
      "round", "chamfer", "shell", "corner_holes", "hole_ring", "hole", "slot", "pocket",
      "pad",
    ])
    a
  } else if focus == 0 {
    ["width", "depth", "height", "diameter"]
  } else {
    [
      "width", "depth", "height", "diameter", "radius", "inset", "thickness", "suppress",
      "resume", "remove",
    ]
  }
  operation_format(names, 5)
}

///|
fn operation_format(names : Array[String], limit : Int32) -> V {
  let format =
    #|{"type":"object","required":["steps"],"additionalProperties":false,"properties":{
    #|"steps":{"type":"array","maxItems":12,"items":{"type":"object","required":["op","args"],"additionalProperties":false,"properties":{
    #|"op":{"type":"string"},"args":{"type":"array","maxItems":5,"items":{"type":"number"}}}}},
    #|"question":{"type":"string"}}}
  let schema = call(global_value("JSON"), "parse", [v(format)])
  put(
    @host.get(schema, "properties.steps.items.properties.args"),
    "maxItems",
    v(limit),
  )
  |> ignore
  put(
    @host.get(schema, "properties.steps.items.properties.op"),
    "enum",
    sequence(FixedArray::makei(names.length(), i => v(names[i]))),
  )
  |> ignore
  schema
}

///|
async fn plan_intent(input : V, signal : V) -> V {
  @host.checked(() => {
    exact_keys(
      input,
      sequence([v("request"), v("base"), v("feature"), v("face"), v("focus")]),
      v("modeling intent"),
    )
  })
  |> ignore
  guard type_name(prop(input, "request")) == "string" &&
    scalar(prop(input, "request"), "length") <= 1500 &&
    truthy(call(global_value("Number"), "isInteger", [prop(input, "focus")])) &&
    type_name(prop(input, "face")) == "string" &&
    type_name(prop(input, "base")) == "object" &&
    type_name(prop(input, "feature")) == "object" else {
    fail("Invalid modeling intent")
  }
  let focus = scalar(input, "focus")
  let face = @host.text(input, "face")
  let base = prop(input, "base")
  let feature = prop(input, "feature")
  guard string(call(prop(input, "request"), "trim", [])).length() > 0 &&
    focus >= -4 &&
    face is ("+X" | "-X" | "+Y" | "-Y" | "+Z" | "-Z") &&
    (if same(base, absent) {
      focus == -1 && face == "+Z"
    } else {
      truthy(call(global_value("Array"), "isArray", [base])) &&
      (
        (same(prop(base, "0"), v("Box")) && scalar(base, "length") == 4) ||
        (same(prop(base, "0"), v("Cylinder")) && scalar(base, "length") == 5)
      ) &&
      truthy(
        call(call(base, "slice", [v(1)]), "every", [
          prop(global_value("Number"), "isFinite"),
        ]),
      )
    }) else {
    fail("Invalid stock or datum")
  }
  if focus == -3 || focus == -4 {
    guard same(prop(base, "0"), v("Box")) &&
      same(feature, absent) &&
      (if focus == -3 { face is ("+X" | "-X") } else { face is ("+Z" | "-Z") }) else {
      fail("Invalid member datum")
    }
  } else if focus == -2 {
    guard face == "+Z" &&
      same(prop(base, "0"), v("Box")) &&
      truthy(call(global_value("Array"), "isArray", [feature])) &&
      same(prop(feature, "0"), v("Fit")) &&
      scalar(feature, "length") == 6 &&
      truthy(
        call(call(feature, "slice", [v(1)]), "every", [
          prop(global_value("Number"), "isFinite"),
        ]),
      ) else {
      fail("Invalid fit target")
    }
  } else if focus > 0 {
    @host.checked(() => {
      exact_keys(
        feature,
        sequence([v("id"), v("enabled"), v("operation")]),
        v("feature"),
      )
    })
    |> ignore
    guard same(prop(input, "focus"), prop(feature, "id")) &&
      type_name(prop(feature, "enabled")) == "boolean" &&
      truthy(
        call(global_value("Array"), "isArray", [prop(feature, "operation")]),
      ) else {
      fail("Invalid selected feature")
    }
  } else if !same(feature, absent) {
    fail("Unexpected feature")
  }
  let mode = if same(base, absent) {
    "CREATE"
  } else if focus == -3 {
    "SIDE WALL"
  } else if focus == -4 {
    "COVER"
  } else if focus == -2 {
    "EDIT ITEM"
  } else if focus < 0 {
    "ADD"
  } else {
    "EDIT"
  }
  let context = mode +
    " on " +
    face +
    " stock " +
    string(call(global_value("JSON"), "stringify", [base])) +
    " target " +
    string(call(global_value("JSON"), "stringify", [feature])) +
    "\nRequest: " +
    string(prop(input, "request"))
  let system = match mode {
    "CREATE" => instructions + "\n" + fit_instructions
    "EDIT ITEM" => item_instructions
    "SIDE WALL" => member_instructions + "\n" + wall_instructions
    "COVER" => member_instructions + "\n" + vent_instructions
    _ => instructions
  }
  infer_plan(
    system,
    context,
    plan_format(same(base, absent), focus),
    "moonmold.model-plan.v1",
    signal,
  )
}

///|
async fn infer_plan(
  system : String,
  context : String,
  format : V,
  schema : String,
  signal : V,
) -> V {
  let payload = obj([
    ("model", v(planner_model)),
    ("stream", v(false)),
    (
      "messages",
      sequence([
        obj([("role", v("system")), ("content", v(system))]),
        obj([("role", v("user")), ("content", v(context))]),
      ]),
    ),
    ("format", format),
    (
      "options",
      obj([("temperature", v(0)), ("num_predict", v(512)), ("num_ctx", v(4096))]),
    ),
  ])
  let attempt = wrap_async(() => {
    let abort = global_value("AbortSignal")
    let res = wait(() => {
      invoke(global_value("fetch"), [
        v("http://127.0.0.1:11434/api/chat"),
        obj([
          ("method", v("POST")),
          ("redirect", v("error")),
          (
            "signal",
            call(abort, "any", [
              sequence([signal, call(abort, "timeout", [v(60000)])]),
            ]),
          ),
          ("headers", obj([("Content-Type", v("application/json"))])),
          ("body", call(global_value("JSON"), "stringify", [payload])),
        ]),
      ])
    })
    guard truthy(prop(res, "ok")) else { fail("Local model unavailable") }
    let reply = wait(() => call(res, "json", []))
    guard truthy(prop(reply, "done")) &&
      !same(prop(reply, "done_reason"), v("length")) else {
      return obj([("error", v("incomplete"))])
    }
    let plan = @host.checked(() => {
      call(global_value("JSON"), "parse", [@host.get(reply, "message.content")])
    })
    obj([("schema", v(schema)), ("model", v(planner_model)), ("plan", plan)])
  })
  match attempt {
    Ok(reply) => reply
    Err(_) => obj([("error", v("unavailable"))])
  }
}

///|
let member_instructions =
  #|Extract additions to the selected part on the fixed face in mm. Use only explicit dimensions. Centre offsets u,v are 0,0 for centred. For unclear, unsupported or incomplete requests return empty steps with a question. General operations: hole[diameter,u,v], slot[length,width,u,v] through the entire part, pocket[width,height,depth,u,v], pad[width,height,depth,u,v], corner_holes[diameter,inset], hole_ring[diameter,radius,count].

///|
let wall_instructions =
  #|For a rounded port through only this side wall use wall_slot[length,width,u,v]. Wall depth is automatic. Never calculate offsets from stock or infer connector sizes.
  #|Example: centred 12 × 5 connector opening through this wall only => {"steps":[{"op":"wall_slot","args":[12,5,0,0]}],"question":""}

///|
let vent_instructions =
  #|For a row of round vents along X with equal end margins use vent_row[hole_diameter,count,end_margin,y_offset]. End margin is centre to edge. Do not compute pitch.
  #|Example: seven centred vents diameter 4, first and last centres 15 from edges => {"steps":[{"op":"vent_row","args":[4,7,15,0]}],"question":""}

///|
// Only the request and the class of the locked support leave the editor.
// The local model has no authority to choose an occurrence or face.
async fn plan_face(input : V, signal : V) -> V {
  @host.checked(() => {
    exact_keys(input, sequence([v("request"), v("surface")]), v("face request"))
  })
  |> ignore
  let surface = prop(input, "surface")
  let request = prop(input, "request")
  guard type_name(request) == "string" &&
    scalar(request, "length") <= 1500 &&
    string(call(request, "trim", [])).length() > 0 &&
    (
      same(surface, v("plane")) ||
      same(surface, v("cylinder")) ||
      same(surface, v("planes")) ||
      same(surface, v("seam")) ||
      same(surface, v("band")) ||
      same(surface, v("edge"))
    ) else {
    fail("Invalid face request")
  }
  let names = ["offset", "move", "rotate_u", "rotate_v", "heal"]
  if same(surface, v("band")) {
    names.clear()
    names.push("match_band")
  } else if same(surface, v("seam")) {
    names.clear()
    names.push("match_surface")
  } else if same(surface, v("edge")) {
    names.clear()
    names.append(["fillet", "chamfer", "vary_radius"])
  } else if same(surface, v("cylinder")) {
    names.push("diameter")
  } else {
    names.append([
      "draft_u", "draft_v", "split_u", "split_v", "keep_positive", "keep_negative",
      "shell", "drill", "counterbore", "countersink", "round_thread",
    ])
    if same(surface, v("planes")) {
      names.append(["replace", "merge"])
    }
  }
  let format = operation_format(
    names,
    if same(surface, v("band")) {
      4
    } else if same(surface, v("edge")) {
      3
    } else if same(surface, v("cylinder")) || same(surface, v("seam")) {
      2
    } else {
      7
    },
  )
  put(@host.get(format, "properties.steps"), "maxItems", v(1)) |> ignore
  let instructions =
    #|Translate a single requested change to the selected CAD face. Emit exactly one step with numbers in mm and degrees. Never invent a dimension, substitute a different operation, or choose another target. If ambiguous or unsupported return empty steps and a short question in the user's language.
    #|offset[signed distance] along outward material normal, positive out. diameter[absolute mm] resizes a cylinder. move[U,V] translates a hole or boss in plane, unchanged axis 0. rotate_u[degrees] or rotate_v[degrees]. draft_u[degrees,pivot offset] or draft_v. split_u[offset] or split_v divides the face at that local coordinate. keep_positive[offset] or keep_negative splits the solid parallel to the selected face and keeps one side. heal[] deletes the feature and heals the opening. Only with two selected planes use replace[gap] or merge[].
    #|For selected edges use fillet[radius] or chamfer[equal setback]. Use only the edges already selected.
    #|For a selected band use match_band[start order,start scale,end order,end scale]. Keep the selected faces. Use numeric order 0 for position, 1 for tangency, 2 for curvature. Scale must be positive, default 1, always 1 for G0. Require both orders. Example: Blend G2 to G2 with scales 0.8 and 1 => {"steps":[{"op":"match_band","args":[2,0.8,2,1]}],"question":""}
    #|Only for a selected seam use match_surface[continuity order, tangent scale] on the current face pair. G0 position = 0, G1 tangency = 1, G2 curvature = 2. Scale must be positive, default 1, always 1 for G0. Example: Match G2 with tangent scale 0.8 => {"steps":[{"op":"match_surface","args":[2,0.8]}],"question":""}
    #|For a single straight edge use vary_radius[start radius,midpoint radius,end radius] only when all three are explicit.
    #|shell[signed thickness] removes the selected face or selected ends to make an open shell. Positive thickness grows inward. Negative grows outward.
    #|For a planar face use drill[U,V,diameter,depth], counterbore[U,V,diameter,depth,entry diameter,seat depth], countersink[U,V,diameter,depth,entry diameter,included angle] or custom sinusoidal round_thread[U,V,minor diameter,depth,pitch,radial depth,hand]. Use U=V=0 for centered. Use depth 0 for through. Hand is 1 right or -1 left. Require explicit dimensions. Never substitute a custom thread for a specified standard.
    #|Example: Push this face out by 5 mm => {"steps":[{"op":"offset","args":[5]}],"question":""}
    #|Example: 将孔沿 U 轴移动 3 mm => {"steps":[{"op":"move","args":[3,0]}],"question":""}
  infer_plan(
    instructions,
    string(surface) + "\n" + string(request),
    format,
    "moonmold.face-plan.v1",
    signal,
  )
}

///|
async fn plan_freeform(input : V, signal : V) -> V {
  @host.checked(() => {
    exact_keys(
      input,
      sequence([v("request"), v("surface")]),
      v("freeform request"),
    )
  })
  |> ignore
  let surface = prop(input, "surface")
  let request = prop(input, "request")
  guard type_name(request) == "string" &&
    scalar(request, "length") <= 1500 &&
    string(call(request, "trim", [])).length() > 0 &&
    (
      same(surface, v("sweep")) ||
      same(surface, v("loft")) ||
      same(surface, v("guided")) ||
      same(surface, v("guide_edge")) ||
      same(surface, v("path_loft")) ||
      same(surface, v("network")) ||
      same(surface, v("trim_bridge")) ||
      same(surface, v("panel")) ||
      same(surface, v("sleeve")) ||
      same(surface, v("regions")) ||
      same(surface, v("material"))
    ) else {
    fail("Invalid freeform request")
  }
  let sweep = same(surface, v("sweep"))
  let format = operation_format(
    if sweep {
      ["twist", "end_scale", "point"]
    } else if same(surface, v("network")) {
      ["height"]
    } else if same(surface, v("trim_bridge")) {
      ["trim_join", "trim_interval", "trim_bow", "sheet_rise", "thickness"]
    } else if same(surface, v("sleeve")) {
      ["bulge", "restore_loop", "trim_loop", "thickness"]
    } else if same(surface, v("panel")) {
      ["height", "restore_loop", "trim_loop", "thickness"]
    } else if same(surface, v("regions")) {
      ["height", "region"]
    } else if same(surface, v("material")) {
      ["keep_region", "cut_region"]
    } else if same(surface, v("guided")) {
      ["station_height", "guide"]
    } else if same(surface, v("guide_edge")) {
      ["guide_edge"]
    } else if same(surface, v("path_loft")) {
      ["position", "point", "twist", "guide"]
    } else {
      ["section"]
    },
    if same(surface, v("guide_edge")) {
      6
    } else {
      4
    },
  )
  put(@host.get(format, "properties.steps"), "maxItems", v(1)) |> ignore
  let instructions =
    #|Translate one explicit numeric edit for the active CAD operation. Use one step. If a value is missing or the change is unsupported, give empty steps and ask a short question in the user's language. Never invent dimensions. Use one-based indices, millimetres, absolute degrees and absolute scale ratios.
    #|For sweep use twist[degrees], end_scale[ratio] or point[index,x,y,z]. For loft use section[index,x_scale,y_scale,height]. Supply all four values for a point or section.
    #|For guided loft use station_height[section_number,height_mm] or guide[vertex_id,span_number,delta_x_mm,delta_y_mm]. Span 1 connects sections 1 and 2. Use the number after P as vertex_id. Both offsets must be explicit.
    #|For path_loft use position[section_number,percent] for section position, point[path_point_number,x,y,z] for centreline coordinates, twist[degrees] for total twist or guide[vertex_id,span_number,delta_x_mm,delta_y_mm]. Example: set section 2 to 45% => {"steps":[{"op":"position","args":[2,45]}],"question":""}
    #|Guide P2, span 1, ΔX 3 mm, ΔY 0 mm => {"steps":[{"op":"guide","args":[2,1,3,0]}],"question":""}
    #|For network use height[x_index,y_index,height_mm]. X and Y are each 1, 2 or 3. Example X2 Y3 to 17 mm => {"steps":[{"op":"height","args":[2,3,17]}],"question":""}
    #|Example: Set twist to 20 degrees => {"steps":[{"op":"twist","args":[20]}],"question":""}
    #|Example: 第2层改为 X 比例 1.3，Y 比例 1.2，高度 25 mm => {"steps":[{"op":"section","args":[2,1.3,1.2,25]}],"question":""}
  let regions =
    #|Translate one explicit edit. To choose a surface use region[region_number,source_feature_number]. Copy the number after region or 区域 as the FIRST argument. Copy the number after g as the SECOND argument. Never reverse the arguments. For a grid height use height[x_index,y_index,height_mm]. All indices are one-based. If anything is missing or ambiguous, return empty steps and ask a short question in the user's language.
    #|Keep region 3 on g2 => {"steps":[{"op":"region","args":[3,2]}],"question":""}
    #|区域 4 保留 g1 => {"steps":[{"op":"region","args":[4,1]}],"question":""}
    #|Set X2 Y3 to 17 mm => {"steps":[{"op":"height","args":[2,3,17]}],"question":""}
  let panel =
    #|Translate one explicit edit on a trimmed sheet. Restore, fill or untrim a loop using restore_loop[id]. Use trim_loop[id] to trim it again. Copy the integer after L. Set signed thickness in mm using thickness[d]. For one grid crossing use height[x_index,y_index,height_mm]. Never guess a missing loop id or dimension. If ambiguous, return empty steps with a short question in the user's language.
    #|Restore L2 => {"steps":[{"op":"restore_loop","args":[2]}],"question":""}
    #|重新裁剪 L3 => {"steps":[{"op":"trim_loop","args":[3]}],"question":""}
    #|厚度改为 2.5 mm => {"steps":[{"op":"thickness","args":[2.5]}],"question":""}
  let material =
    #|Translate one explicit selection for a selective cut. Use cut_region[region_number] to remove the indicated volume and keep_region[region_number] to preserve it. Require one explicit one-based integer. If missing or ambiguous, return empty steps and ask a short question in the user's language.
    #|Example 切除区域 2 => {"steps":[{"op":"cut_region","args":[2]}],"question":""}
    #|Example Keep region 3 => {"steps":[{"op":"keep_region","args":[3]}],"question":""}
  infer_plan(
    if same(surface, v("guide_edge")) {
      let guide =
        #|Copy two explicit XYZ triples in mm in the requested order. Use guide_edge[start_x,start_y,start_z,end_x,end_y,end_z]. Preserve signs. If either point is incomplete or the request is ambiguous, return empty steps and ask for both endpoints in the user's language. Never infer coordinates.
        #|From (3,-1,0) to (3,-1,24) => {"steps":[{"op":"guide_edge","args":[3,-1,0,3,-1,24]}],"question":""}
      guide
    } else if same(surface, v("trim_bridge")) {
      let instructions =
        #|Translate one explicit numeric change to a trim blend. End number is 1 for start or 2 for finish. For continuity AND tangent scale use trim_join[end,order,scale] with G0=0, G1=1, G2=2. Other operations are trim_interval[end,from_percent,to_percent], trim_bow[end,percent], sheet_rise[end,z_mm], thickness[mm]. If any needed number is missing ask a question in the user's language with empty steps.
        #|Set end 2 to G2 with scale 0.8 => {"steps":[{"op":"trim_join","args":[2,2,0.8]}],"question":""}
        #|第 1 端裁剪弯度改为 12% => {"steps":[{"op":"trim_bow","args":[1,12]}],"question":""}
      instructions
    } else if same(surface, v("sleeve")) {
      let sleeve =
        #|Translate one explicit sleeve edit. Restore L1 means restore_loop[1]. Trim again L2 means trim_loop[2]. Copy the loop number exactly. Signed thickness in mm uses thickness[d]. The change of middle radius from the end radius in mm is bulge[d], positive outward and negative inward. Never invent values. Ask a short question with empty steps when ambiguous.
        #|Set the middle radius change to 2 mm => {"steps":[{"op":"bulge","args":[2]}],"question":""}
        #|恢复 L2 => {"steps":[{"op":"restore_loop","args":[2]}],"question":""}
      sleeve
    } else if same(surface, v("panel")) {
      panel
    } else if same(surface, v("material")) {
      material
    } else if same(surface, v("regions")) {
      regions
    } else {
      instructions
    },
    string(surface) + "\n" + string(request),
    format,
    "moonmold.freeform-plan.v1",
    signal,
  )
}
