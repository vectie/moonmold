///|
fn guide_view(doc : V, selected : V, operation : V) -> V {
  native(@scene.edit_guides(parsed(doc), string(selected), parsed(operation))) catch {
    e => {
      let msg = match e.to_string().split_once(" FAILED: ") {
        Some((_, reason)) => reason.to_owned()
        None => e.to_string()
      }
      let reason = if msg.split_once(": Conflicting position for guide ")
        is Some((part, n)) {
        part.to_owned() +
        l(
          " · Conflicting position for guide ", " · 导轨位置冲突，导轨 ",
        ) +
        n.to_owned() +
        l(
          ". Check the size or rebind the edge under Loft guides.", "。请检查尺寸，或在“放样导轨”中重新选择边。",
        )
      } else if msg.contains("Invalid or duplicate variant") {
        l(
          "Use a unique ID starting with a letter or digit.", "请用英文字母或数字开头的唯一标识。",
        )
      } else if msg.contains("Cyclic guide") {
        l(
          "The parts would drive each other. Pick an independent part.", "零件之间存在循环依赖，请选择独立零件。",
        )
      } else {
        l(
          "Check the guide, direction and dimensions. ", "请检查导轨、方向和尺寸。",
        ) +
        message(e)
      }
      @host.throw_value(create("Error", [v(reason)]))
    }
  }
}

///|
fn guide_label(op : V) -> String {
  let r = prop(op, "1")
  match text(op, "0") {
    "Select" =>
      l("Configuration · ", "配置 · ") +
      (if string(r) == "" { l("Original", "原始") } else { string(r) })
    "CopyTo" => l("New configuration · ", "新配置 · ") + string(r)
    "Bind" =>
      text(r, "target") +
      " / " +
      text(r, "feature") +
      l(" · Guide ", " · 导轨 ") +
      text(r, "guide") +
      " ← " +
      text(r, "edge.occurrence")
    "Release" =>
      l("Release guide ", "解除导轨 ") + text(op, "3") + " · " + string(r)
    "Set" =>
      text(r, "object") +
      " / " +
      text(r, "feature") +
      " · " +
      size_title(text(r, "setting.0")) +
      " " +
      text(r, "setting.1") +
      " mm"
    _ => l("Guide change", "导轨修改")
  }
}

///|
fn size_title(name : String) -> String {
  match name {
    "Width" => l("Width", "宽度")
    "Depth" => l("Depth", "深度")
    "Height" => l("Height", "高度")
    "Thickness" => l("Thickness", "厚度")
    "Diameter" => l("Diameter", "直径")
    _ => name
  }
}

///|
priv struct RailSlot {
  target : String
  feature : String
  guide : Int32
}

///|
priv struct RailFields {
  components : Array[(String, Json)]
  slots : Array[RailSlot]
  sizes : Array[(String, String, String, Double)]
}

///|
fn rail_fields(scene : Json) -> RailFields raise {
  let fields : RailFields = { components: [], slots: [], sizes: [], }
  guard scene is { "objects": Array(objects), .. } else {
    fail("Expected a scene")
  }
  for obj in objects {
    guard obj
      is { "id": String(part), "presentation_only": false, "shape": shape, .. } else {
      continue
    }
    fields.components.push((part, shape))
    fn dimension(id : String, kind : String, n : Double) {
      fields.sizes.push((part, id, kind, n))
    }
    fn visit(f : Json) {
      match f {
        ["Feature", String(id), child] =>
          match child {
            ["Freeform", ["Through", _, _, Array(curves)]] =>
              for i in 0..<curves.length() {
                fields.slots.push({ target: part, feature: id, guide: i + 1, })
              }
            ["Box" | "Rounded", Number(x, ..), Number(y, ..), Number(z, ..), ..] => {
              dimension(id, "Width", x)
              dimension(id, "Depth", y)
              dimension(id, "Height", z)
            }
            ["Cylinder", Number(a, ..), Number(b, ..), Number(h, ..), _] => {
              if a == b {
                dimension(id, "Diameter", a)
              }
              dimension(id, "Height", h)
            }
            ["Extrude", _, Number(h, ..)] => dimension(id, "Height", h)
            _ => visit(child)
          }
        ["Finish", String(id), _, op, child] => {
          match op {
            ["ThroughShell", _, Number(d, ..), _]
            | ["Shell", Number(d, ..)]
            | ["Openings", _, Number(d, ..)] => dimension(id, "Thickness", d)
            _ => ()
          }
          visit(child)
        }
        ["Direct", _, _, _, child]
        | ["Move" | "Transform" | "Dimensioned", _, child] => visit(child)
        ["Cut", base, Array(tools)] => {
          visit(base)
          tools.each(visit)
        }
        ["Join", Array(items)] => items.each(visit)
        ["Common", a, b]
        | ["MutualTrim" | "FollowTrim" | "TrimMaterial", a, b, _] => {
          visit(a)
          visit(b)
        }
        _ => ()
      }
    }
    visit(shape)
  }
  fields
}

///|
// Reject ordinary scenes without serializing mesh or STEP payloads
// whenever the user selects a different part in the inspector.
fn has_guide_input(form : V) -> Bool {
  match text(form, "0") {
    "Feature" => {
      let child = prop(form, "2")
      (
        text(child, "0") == "Freeform" &&
        text(child, "1.0") == "Through" &&
        truthy(get(child, "1.3.length"))
      ) ||
      has_guide_input(child)
    }
    "Move" | "Transform" | "Dimensioned" => has_guide_input(prop(form, "2"))
    "Finish" | "Direct" => has_guide_input(prop(form, "4"))
    "Cut" =>
      has_guide_input(prop(form, "1")) ||
      @host.entries(prop(form, "2")).iter().any(has_guide_input)
    "Join" => @host.entries(prop(form, "1")).iter().any(has_guide_input)
    "Common" | "FollowTrim" | "MutualTrim" | "TrimMaterial" =>
      has_guide_input(prop(form, "1")) || has_guide_input(prop(form, "2"))
    _ => false
  }
}

///|
// An unlinked v3 document can enter the guide editor only while its
// native source still describes the current definitions and placements.
fn can_guide(state : V) -> Bool {
  if text(state, "nativeSource.schema") != "vectie.moonmold.native-scene.v3" ||
    scalar(get(state, "request.parts"), "length") < 2 ||
    !@host.entries(get(state, "request.parts"))
    .iter()
    .any(d => has_guide_input(prop(d, "shape"))) {
    return false
  }
  try {
    let records = rail_fields(parsed(prop(state, "nativeSource")))
    if records.slots.is_empty() {
      return false
    }
    let parts = @host.entries(get(state, "request.parts"))
    let poses = @host.entries(get(state, "request.assembly.instances"))
    if records.components.length() != parts.length() ||
      poses.length() != parts.length() {
      return false
    }
    for i, (part, shape) in records.components {
      if text(parts[i], "part") != part ||
        text(poses[i], "part") != part ||
        ["featureTree", "geometry", "assemblyLink"].any(k => {
          truthy(prop(parts[i], k))
        }) {
        return false
      }
      let (base, origin) = match shape {
        ["Move", offset, child] => (child, offset)
        _ => (shape, Json(identity().origin))
      }
      let frame : Pose = @json.from_json(parsed(prop(poses[i], "frame")))
      if parsed(prop(parts[i], "shape")) != base ||
        Json(frame.origin) != origin ||
        { ..frame, origin: identity().origin, } != identity() {
        return false
      }
    }
    true
  } catch {
    _ => false
  }
}

///|
// A suggestion can select only an existing directed edge. The owner and
// vertex references are resolved by the same picker as a manual click.
fn guide_endpoints(
  body : @brep.Body,
  step : Instruction,
) -> (Int32, Bool) raise {
  guard step.op == "guide_edge" && step.args is [x, y, z, u, w, h] else {
    fail("Specify both guide endpoints in millimetres")
  }
  let a = @solid.v(x, y, z)
  let b = @solid.v(u, w, h)
  let mut found = None
  for i, e in body.edges {
    for reverse in [false, true] {
      let (start, end) = if reverse {
        (e.end, e.start)
      } else {
        (e.start, e.end)
      }
      if body.vertices[start].sub(a).length() <= 1.0e-7 &&
        body.vertices[end].sub(b).length() <= 1.0e-7 {
        guard found is None else {
          fail("Several edges match. Pick an edge in the view")
        }
        found = Some((i, reverse))
      }
    }
  }
  guard found is Some(edge) else {
    fail("No matching edge. Check the two XYZ points")
  }
  edge
}
