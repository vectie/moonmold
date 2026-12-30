///|
fn control_message(message : String, zh : Bool) -> String {
  fn l(en : String, cn : String) {
    if zh {
      cn
    } else {
      en
    }
  }
  match message {
    "Control anonymous" =>
      l(
        "Choose an unambiguous named face. Give each cutter its own feature name.",
        "请选择可唯一识别的命名面。请为每个切削特征单独命名。",
      )
    "Control plane" => l("Select a planar face.", "请选择平面。")
    "Control frame" =>
      l(
        "Choose three mutually perpendicular datum planes in order.", "请依次选择三个互相垂直的基准平面。",
      )
    "Control alignment" =>
      l(
        "The cylinder axis must be normal to the primary plane.", "圆柱轴线须垂直于第一基准面。",
      )
    "Control position" =>
      l(
        "The bore or datum moved. Check X and Y, or clear both to preview the new coordinates.",
        "轴线或基准已移动。请核对 X、Y，或同时清空两项以预览新坐标。",
      )
    "Invalid basic position" =>
      l(
        "Enter both X and Y or leave both blank.", "请填写 X 和 Y，或将两项同时留空。",
      )
    "Control axis" =>
      l(
        "Choose a separate cylindrical datum feature.", "请另选一个圆柱作为基准轴。",
      )
    "Control coaxial" =>
      l(
        "The cylinders must share one axis.", "受控圆柱须与基准轴同轴。",
      )
    "Control runout" =>
      l(
        "Choose a coaxial cylinder or a face perpendicular to the datum axis.", "请选择同轴圆柱或垂直于基准轴的平面。",
      )
    "Control cylinder" =>
      l("Select a cylindrical face.", "请选择圆柱面。")
    "Control angle" =>
      l(
        "The model angle differs from this direction. Check the faces and basic angle.",
        "模型夹角与方向要求不符，请核对两个面和基本角度。",
      )
    "Control datum" =>
      l(
        "Choose another planar datum face.", "请另选一个平面作为基准。",
      )
    "Control target" | "Choose a face reference" =>
      l(
        "Choose a face on the current part.", "请在当前零件上重新选择面。",
      )
    "Control part" =>
      l(
        "Part removed. Restore it or remove this control.", "零件已删除。请恢复零件或移除本项。",
      )
    "Invalid tolerance zone" =>
      l(
        "Enter a positive total zone width.", "公差带总宽必须大于零。",
      )
    "Invalid basic angle" =>
      l(
        "Enter an angle between 0° and 90°.", "请输入大于 0° 且小于 90° 的角度。",
      )
    "Check control datum" =>
      l(
        "Select a datum for orientation, position or runout. Leave it empty for form controls.",
        "方向、位置和跳动公差需要基准。形状公差请留空。",
      )
    "Duplicate surface control" =>
      l(
        "Edit the existing control for this face and datum.", "此面和基准已有同类要求，请修改原有项。",
      )
    "Select a surface control" =>
      l("Choose a control.", "请选择几何公差。")
    _ => message
  }
}

///|
fn DrawingDesk::control_panel(
  book : DrawingDesk,
  zh : Bool,
  put : (String) -> Unit,
  form : () -> Unit,
  selected : (Bool) -> String,
  needs_repair : Bool,
) -> Unit {
  fn l(en : String, cn : String) {
    if zh {
      cn
    } else {
      en
    }
  }
  let r = book.view()
  let index = r.objects.search_by(id => id == book.part)
  let faces = if index is Some(p) {
    r.bodies[p].catalog("part").faces
  } else {
    []
  }
  fn locate(pick : @brep.Reference?) -> Int32? {
    guard pick is Some(f) && index is Some(p) else { return None }
    Some(r.bodies[p].locate("part", f)) catch {
      _ => None
    }
  }
  fn choose(title : String, key : String, old : @brep.Reference?) {
    let pick = locate(old)
    let state = if key == "face" { " required" } else { "" }
    let empty = if key == "face" {
      l("Choose face", "选择面")
    } else {
      l("None", "无")
    }
    put(
      "<label>\{title}<select name=\{key}\{state}><option value=''>\{empty}</option>",
    )
    for j, f in faces {
      let label = safe(detail_label(f))
      put(
        "<option value='\{j}'" +
        selected(pick == Some(j)) +
        ">\{j+1} · \{label}</option>",
      )
    }
    put("</select></label>")
  }
  let kinds = [
    ("Profile", l("Surface profile", "曲面轮廓度")),
    ("Flatness", l("Flatness", "平面度")),
    ("Cylindricity", l("Cylindricity", "圆柱度")),
    ("Parallelism", l("Parallelism", "平行度")),
    ("Perpendicularity", l("Perpendicularity", "垂直度")),
    ("Angularity", l("Angularity", "倾斜度")),
    ("Position", l("Axis position", "轴线位置度")),
    ("CircularRunout", l("Circular runout", "圆跳动")),
    ("TotalRunout", l("Total runout", "全跳动")),
  ]
  fn title(rule : @scene.SurfaceRule) -> String {
    kinds[kinds.search_by(k => k.0 == rule.name()).unwrap()].1
  }
  let count = r.controls.filter(c => c.object == book.part).length()
  let open_state = if needs_repair || count > 0 { " open" } else { "" }
  put(
    "<details\{open_state}><summary>" +
    l("Geometric tolerances", "几何公差") +
    " · \{count}</summary>",
  )
  fn editor(row : String, old : @scene.SurfaceControl?, issue : String?) {
    let rule = old.map(c => c.rule).unwrap_or(Profile)
    let width = old.map(c => c.zone_mm.to_string()).unwrap_or("")
    let angle = if rule is Angularity(a) { a.to_string() } else { "" }
    form()
    put("<input type=hidden name=row value='\{row}'>")
    if issue is Some(reason) {
      put("<p>" + control_message("Control " + reason, zh) + "</p>")
    }
    if old is Some(c) {
      put("<div class=target>" + safe(detail_label(c.face)) + "</div>")
      if issue == Some("position") && rule is Position(p) && c.datum is Some(a) {
        let pair = Some(
          r.basic_position(c.object, c.face, a, p.secondary, p.tertiary),
        ) catch {
          _ => None
        }
        if pair is Some((x, y)) {
          put(
            "<p>" +
            l("Required", "原要求") +
            " · X " +
            @scene.limit_text(p.x_mm) +
            " / Y " +
            @scene.limit_text(p.y_mm) +
            " mm<br>" +
            l("Model", "当前模型") +
            " · X " +
            @scene.limit_text(x) +
            " / Y " +
            @scene.limit_text(y) +
            " mm</p>",
          )
        }
      }
      if c.datum is Some(d) {
        put(
          "<p>" + l("Datum", "基准") + " · " + safe(detail_label(d)) + "</p>",
        )
      }
    }
    if index is Some(_) {
      put("<label>" + l("Control", "项目") + "<select name=rule>")
      for (key, label) in kinds {
        put(
          "<option value='" +
          key +
          "'" +
          selected(rule.name() == key) +
          ">" +
          label +
          "</option>",
        )
      }
      put("</select></label>")
      put(
        "<p>" +
        l(
          "Cylindricity includes adjoining faces on the same cylinder.", "圆柱度包含同一圆柱上相连的各面。",
        ) +
        "</p>",
      )
      choose(l("Controlled face", "受控面"), "face", old.map(c => c.face))
      put(
        "<label>" +
        l("Zone width · mm", "公差带总宽 · mm") +
        "<input required name=zone type=number min=0 step=any value='\{width}'></label>",
      )
      put(
        "<p>" +
        l(
          "Orientation and position use a plane. For runout select a separate datum cylinder.",
          "方向公差和位置度使用基准平面。跳动公差请另选圆柱作为基准轴。",
        ) +
        "</p>",
      )
      choose(
        l("Datum or primary plane", "基准或第一基准面"),
        "datum",
        old.map(c => c.datum).unwrap_or(None),
      )
      let basic = match rule {
        Position(p) => Some(p)
        _ => None
      }
      let show = if basic is Some(_) { " open" } else { "" }
      put(
        "<details" +
        show +
        "><summary>" +
        l("Position · datum frame", "位置度 · 基准体系") +
        "</summary>",
      )
      choose(
        l("Secondary plane", "第二基准面"),
        "secondary",
        basic.map(p => p.secondary),
      )
      choose(
        l("Tertiary plane", "第三基准面"),
        "tertiary",
        basic.map(p => p.tertiary),
      )
      for
        (axis, coord) in [
          ("x", basic.map(p => p.x_mm)),
          ("y", basic.map(p => p.y_mm)),
        ] {
        let value = coord.map(n => n.to_string()).unwrap_or("")
        let caption = if axis == "x" { "X" } else { "Y" }
        put(
          "<label>" +
          l("Basic ", "基本尺寸 ") +
          caption +
          " · mm<input name=basic_" +
          axis +
          " type=number step=any value='" +
          value +
          "'></label>",
        )
      }
      put(
        "<p>" +
        l(
          "Use three perpendicular planes. X points inward from the second. Y follows Z cross X. Leave both coordinates blank to preview the model position. The zone width is its diameter.",
          "选择三个互相垂直的平面。X 从第二基准面指向零件内部，Y 按右手定则确定。两项留空可预览模型坐标。公差带宽度为直径。",
        ) +
        "</p></details>",
      )
      put(
        "<label>" +
        l("Angle · °", "基本角度 °") +
        "<input name=angle type=number step=any value='\{angle}'></label>",
      )
      put(
        "<p>" +
        l(
          "Angularity only. Leave blank to preview the model angle as a new requirement.",
          "仅用于倾斜度。留空可将当前模型角度作为新要求预览。",
        ) +
        "</p>" +
        "<button class=primary name=action value=control>" +
        l("Preview control", "预览几何公差") +
        "</button>",
      )
    }
    if old is Some(_) {
      put(
        "<button formnovalidate name=action value=drop-control>" +
        l("Remove control", "移除此项") +
        "</button>",
      )
    }
    put("</form>")
  }
  let mut n = 0
  for i, c in r.controls {
    if c.object != book.part {
      continue
    }
    n += 1
    let issue = r.control_issues.get(i)
    if needs_repair && issue is None {
      continue
    }
    let state = if issue is Some(_) { " open" } else { "" }
    put(
      "<details\{state}><summary>G\{n} · " +
      title(c.rule) +
      " · " +
      @scene.limit_text(c.zone_mm) +
      " mm</summary>",
    )
    editor(i.to_string(), Some(c), issue)
    put("</details>")
  }
  if !needs_repair {
    if count > 0 {
      put(
        "<details><summary>" +
        l("Add control", "添加几何公差") +
        "</summary>",
      )
    }
    editor("new", None, None)
    if count > 0 {
      put("</details>")
    }
  }
  put("</details>")
}
