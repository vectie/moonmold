///|
using @host {
  type V,
  v,
  call,
  call_void,
  create,
  put,
  invoke,
  prop,
  global_value,
  undef,
  get,
  scalar,
  text,
  truthy,
  exists,
  merge,
  obj,
  sequence,
  string,
}

///|
let api : V = obj([])

///|
fn l(en : String, zh : String) -> String {
  if text(global_value("navigator"), "language").has_prefix("zh") {
    zh
  } else {
    en
  }
}

///|
fn native(j : Json) -> V {
  call(global_value("JSON"), "parse", [v(j.stringify())])
}

///|
fn parsed(item : V) -> Json raise {
  @json.parse(string(call(global_value("JSON"), "stringify", [item])))
}

///|
fn rebuild(tree : V) -> V {
  native(build(verified(decode(parsed(tree))))) catch {
    e => @host.throw_value(create("Error", [v(message(e))]))
  }
}

///|
fn message(e : Error) -> String {
  let value = match e.to_string().split_once(" FAILED: ") {
    Some((_, reason)) => reason.to_owned()
    None => e.to_string()
  }
  let s = match value.strip_prefix("Failure: ") {
    Some(m) => m.to_owned()
    None => value
  }
  if s.strip_prefix("Constraint · ") is Some(rest) {
    return rest.to_owned()
  }
  let zh = match s {
    "Place mounts before wall slots and lid vents" =>
      "请按支柱、侧孔和盖板通风孔的顺序添加装配特征。"
    "Part width conflicts with its width link" =>
      "请核对零件宽度与联动比例、余量。"
    "Choose an earlier parent part" => "请选择前面已创建的父零件。"
    "Check the connection and gap" => "请核对连接和间距。"
    "Link width once after a connection" =>
      "请在连接之后设置一次宽度联动。"
    "Use one connection per child part" =>
      "每个子零件只能有一个连接。"
    "Connect each additional part to an earlier part" =>
      "请将后续零件连接到前面的零件。"
    "Check the design steps and dimensions" =>
      "请检查设计步骤和尺寸。"
    "Check assembly dimensions and gap" =>
      "请检查尺寸和盖板间隙，间隙不能为负。"
    "Check assembly origin" => "装配原点超出范围，请调整位置。"
    "Reduce the wall or increase the case size" =>
      "请减小壁厚或增大外壳。"
    "Bore must be smaller than post diameter" =>
      "孔径必须为正且小于柱外径。"
    "Posts overlap or cross the wall. Adjust inset or diameter" =>
      "支柱相互重叠或超出边界，请调整边距或外径。"
    "Specify four posts with diameter, bore and edge inset" =>
      "请指定四根支柱的外径、孔径和中心到边缘的距离。"
    "Specify assembly dimensions in mm" =>
      "请补充装配尺寸（毫米）。"
    "Check assembly changes" => "请修改共享尺寸后再预览。"
    "Pattern copies coincide" =>
      "阵列位置重合，请调整间距或定位。"
    "Use 2–32 copies" => "阵列数量应为 2 至 32。"
    "Slot length must exceed diameter" => "槽长应大于槽宽。"
    "Check wall or corner size" | "Check cylinder wall" | "Chamfer too large" =>
      "请缩小壁厚或角部尺寸。"
    "Place one corner treatment before shell and sketches" =>
      "圆角或倒角只能选一项，且要放在抽壳和草图之前。"
    "Place one shell before sketches" =>
      "抽壳只能使用一次，且要放在草图之前。"
    "Use Through for a full-depth cut" =>
      "切除深度超出基体，请改用贯穿。"
    "Profile outside the stock face" | "Profile outside the cylinder" =>
      "轮廓超出基准面，请调整位置或尺寸。"
    "Check stock dimensions" => "请检查基体尺寸。"
    "Check sketch dimensions" => "请检查草图尺寸。"
    "Check extrusion depth" => "请检查拉伸深度。"
    "Check the selected face, operation and dimensions" =>
      "请核对基准面、操作与尺寸。"
    "Check the selected target and dimensions" =>
      "请核对编辑对象和尺寸。"
    "Start with a box or cylinder" =>
      "请指定长方体、圆柱或支架的完整尺寸。"
    "No dimension changed" => "参数没有变化，请调整描述。"
    "Specify the part and its dimensions in mm" =>
      "请补充零件类型和尺寸（毫米）。"
    _ => "无法重建特征，请检查参数与顺序。"
  }
  l(
    if s == "Pattern copies coincide" {
      "Copies coincide. Move the sketch off the mirror axis or change the pitch."
    } else {
      s
    },
    zh,
  )
}

///|
fn dom(name : String, args : FixedArray[V]) -> V {
  invoke(get(api, "dependency_0." + name), args)
}

///|
fn el(parent : V, tag : String, label : String, cls : String) -> V {
  dom("element", [parent, v(tag), v(label), v(cls)])
}

///|
fn button(parent : V, label : String, click : () -> Unit) -> V {
  dom("button", [parent, v(label), v(click)])
}

///|
fn set(node : V, key : String, value : V) -> Unit {
  put(node, key, value) |> ignore
}

///|
fn mount(rail : V, def : V, id : V, allowed : V, submit : V, hit : V) -> Unit {
  if !exists(def) {
    let plan = button(rail, l("AI design", "AI 设计"), fn() {
      if truthy(invoke(allowed, [])) {
        design_editor(string(id), None, fn(a) {
          if truthy(invoke(allowed, [])) {
            invoke(submit, [a]) |> ignore
          }
        })
      }
    })
    call_void(plan, "setAttribute", [v("data-design-plan"), v("")])
    mount_assembly(rail, undef(), id, allowed, submit)
    mount_intent(rail, None, "", id, allowed, submit, hit)
    let fit = button(rail, l("Fit box", "容纳盒"), fn() {
      if !truthy(invoke(allowed, [])) {
        return
      }
      let tree = fit_box(80, 50, 30, 1, 2) catch { _ => return }
      panel(
        tree,
        l("Fit box", "容纳盒"),
        "",
        fn(updated) {
          if truthy(invoke(allowed, [])) {
            invoke(submit, [feature_actions(id, updated, None, true)]) |> ignore
          }
        },
        fresh=true,
      )
    })
    call_void(fit, "setAttribute", [v("data-fit"), v("")])
    return
  }
  let context = context_for(prop(def, "assemblyLink"), id)
  if exists(prop(def, "assemblyLink")) {
    mount_assembly(rail, prop(def, "assemblyLink"), id, allowed, submit)
    if context is None {
      return
    }
  }
  let tree = if exists(prop(def, "featureTree")) {
    decode(parsed(prop(def, "featureTree"))) catch {
      _ => return
    }
  } else {
    let base : Stock = @json.from_json(parsed(prop(def, "shape"))) catch {
      _ => return
    }
    ignore(plane(base, "+Z")) catch {
      _ => return
    }
    Tree::{ base, steps: [], next_id: 1, rules: [], }
  }
  mount_intent(
    rail,
    Some(tree),
    text(def, "part"),
    id,
    allowed,
    submit,
    hit,
    context~,
  )
  let label = l("Features", "特征")
  let b = button(rail, label, fn() {
    if truthy(invoke(allowed, [])) {
      panel(
        { ..tree, steps: tree.steps.copy(), },
        text(def, "part"),
        picked_face(tree.base, invoke(hit, [])),
        fn(updated) {
          invoke(submit, [feature_actions(id, updated, None, false, context~)])
          |> ignore
        },
        context~,
      )
    }
  })
  set(b, "ariaLabel", v(label))
  if !tree.steps.is_empty() {
    set(b, "textContent", v(label + " · " + tree.steps.length().to_string()))
  }
  call_void(rail, "insertBefore", [
    b,
    call(rail, "querySelector", [v("[data-force], [data-tool=duplicate]")]),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  @host.set_thrower(prop(bindings, "throwValue"))
  ignore(merge([api, bindings]))
  obj([
    ("expandDesign", v(expand_design)),
    ("describeDesign", v(describe_design)),
    ("reviseDesign", v(revise_design)),
    ("mountMate", v(mount_mate)),
    ("describeMate", v(describe_mate)),
    ("applyMate", v(apply_mate)),
    ("regenerateMates", v(regenerate_mates)),
    ("checkMateEdit", v(check_mate_edit)),
    ("mount", v(mount)),
    ("contextChanges", v(context_changes)),
    ("describeAssembly", v(describe_assembly)),
    ("gripChange", v(grip_change)),
    ("applyAssembly", v(apply_assembly)),
    ("validateIntent", v(validate_intent)),
    ("rebuild", v(rebuild)),
    ("propagate", v(propagate)),
    ("reviseFeatures", v(revise_features)),
    ("describeFeatures", v(describe_features)),
  ])
}
