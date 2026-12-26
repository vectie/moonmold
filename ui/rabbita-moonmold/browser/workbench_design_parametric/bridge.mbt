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
  mount_intent(rail, Some(tree), text(def, "part"), id, allowed, submit, hit)
  let label = l("Features", "特征")
  let b = button(rail, label, fn() {
    if truthy(invoke(allowed, [])) {
      panel(
        { ..tree, steps: tree.steps.copy(), },
        text(def, "part"),
        picked_face(tree.base, invoke(hit, [])),
        fn(updated) {
          invoke(submit, [
            obj([
              ("kind", v("featureTree")),
              ("id", id),
              ("tree", native(Json(updated))),
            ]),
          ])
          |> ignore
        },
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
    ("mount", v(mount)),
    ("validateIntent", v(validate_intent)),
    ("rebuild", v(rebuild)),
    ("propagate", v(propagate)),
    ("reviseFeatures", v(revise_features)),
    ("describeFeatures", v(describe_features)),
  ])
}
