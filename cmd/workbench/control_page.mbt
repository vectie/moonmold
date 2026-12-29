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
        "Choose a datum only for parallelism, perpendicularity or angularity.", "仅平行度、垂直度和倾斜度需要基准面，请核对基准选择。",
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
  let kinds : Array[@scene.SurfaceRule] = [
    Profile,
    Flatness,
    Cylindricity,
    Parallelism,
    Perpendicularity,
    Angularity(45),
  ]
  fn title(rule : @scene.SurfaceRule) -> String {
    match rule {
      Profile => l("Surface profile", "曲面轮廓度")
      Flatness => l("Flatness", "平面度")
      Cylindricity => l("Cylindricity", "圆柱度")
      Parallelism => l("Parallelism", "平行度")
      Perpendicularity => l("Perpendicularity", "垂直度")
      Angularity(_) => l("Angularity", "倾斜度")
    }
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
      if c.datum is Some(d) {
        put(
          "<p>" +
          l("Datum", "基准面") +
          " · " +
          safe(detail_label(d)) +
          "</p>",
        )
      }
    }
    if index is Some(_) {
      put("<label>" + l("Control", "项目") + "<select name=rule>")
      for k in kinds {
        put(
          "<option value='" +
          k.name() +
          "'" +
          selected(rule.name() == k.name()) +
          ">" +
          title(k) +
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
          "For parallelism, perpendicularity and angularity select a separate planar datum.",
          "平行度、垂直度和倾斜度须另选基准平面。",
        ) +
        "</p>",
      )
      choose(
        l("Datum", "基准面"),
        "datum",
        old.map(c => c.datum).unwrap_or(None),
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
