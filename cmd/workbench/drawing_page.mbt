///|
fn detail_label(key : @brep.Reference) -> String {
  key.owners.map(a => a.join("+")).join(" × ")
}

///|
fn Desk::drawing_page(d : Desk, book : DrawingDesk, error : String?) -> String {
  let review = book.view()
  let draft = book.draft is Some(_)
  let ready = review.report is Some(_)
  let html = StringBuilder()
  fn l(en : String, zh : String) {
    if d.zh {
      zh
    } else {
      en
    }
  }
  fn put(s : String) {
    html.write_string(s)
  }
  fn form() {
    put(
      "<form method=post action=/edit><input type=hidden name=version value='\{d.version}'>",
    )
  }
  fn button(action : String, text : String, disabled : Bool) {
    let state = if disabled { " disabled" } else { "" }
    let style = if action == "apply" || action == "preview" {
      " class=primary"
    } else {
      ""
    }
    put(
      "<button name=action value='\{action}'\{state}\{style}>\{text}</button>",
    )
  }
  fn link(path : String, name : String) {
    put("<a download href='/\{path}'>\{name}</a>")
  }
  fn selected(flag : Bool) {
    if flag {
      " selected"
    } else {
      ""
    }
  }
  let title = l("Drawings", "工程图")
  let lang = l("en", "zh-CN")
  put(
    "<!doctype html><html lang='\{lang}'><head><meta charset=utf-8><meta name=viewport content='width=device-width, initial-scale=1'><title>\{review.number} · \{title} · MoonMold</title><style>" +
    style +
    paper_style +
    "</style></head><body class=paper>",
  )
  put("<header><strong>MoonMold</strong><span class=unit>\{title}</span>")
  form()
  if !book.standalone {
    button(
      "close",
      if d.sizes is Some(_) {
        l("Sizes", "配置表")
      } else {
        l("Scene", "场景")
      },
      draft,
    )
  }
  button("undo", l("Undo", "撤销"), draft || book.undo.is_empty())
  button("redo", l("Redo", "重做"), draft || book.redo.is_empty())
  button("language", l("中文", "English"), false)
  put("</form><nav>")
  if draft {
    form()
    button("discard", l("Discard draft", "放弃草稿"), false)
    button("apply", l("Apply revision", "应用修订"), !ready)
    put("</form>")
  } else if ready {
    link("drawing-plan.json", l("Save plan", "保存计划"))
    link("review.pdf", "PDF")
    put(
      "<a class=primary download href=/drawings.zip>" +
      l("Download set", "下载全套图纸") +
      "</a>",
    )
  }
  put("</nav></header>")
  if error is Some(message) {
    let note = match message {
      "Invalid drawing plan" =>
        l(
          "Check the number, revision and section position.", "请检查图号、修订号和剖切位置。",
        )
      "Invalid section offset" =>
        l(
          "Enter the signed offset in mm.", "请填写带正负号的偏移量，单位为毫米。",
        )
      "Invalid drawing tolerance" =>
        l(
          "Enter both deviations. Lower must be less than upper.", "请填写两项偏差，下偏差必须小于上偏差。",
        )
      "Invalid dimension limits" =>
        l(
          "Check the dimension limits. The minimum cannot be negative.", "请检查公差范围，最小尺寸不能为负。",
        )
      "Invalid section normal" =>
        l(
          "Enter a nonzero direction for the section.", "剖切法向量不能为零，请修改方向。",
        )
      "Stale revision" => l(message, "页面已过期，请刷新。")
      "Repair all details first" => l(message, "请先修复所有详图。")
      "Choose a drawing reference" => l(message, "请选择详图参考。")
      _ if message.has_prefix("Boundary section unavailable") =>
        l(
          message + ". Move the cut or choose Automatic.",
          "该剖切位置无法生成闭合边界。请移动剖切面或将剖面计算改为自动。",
        )
      _ if message.has_prefix("Boundary visibility unavailable") =>
        l(
          message + ". Try Automatic.",
          "该视图无法完成边界消隐。请改用自动模式。",
        )
      _ => control_message(message, d.zh)
    }
    put("<div role=alert>" + safe(note) + "</div>")
  }
  put(
    "<main><section><div class=paperbar><strong>\{review.number} · \{review.revision}</strong>",
  )
  if draft {
    put("<span class=draft>" + l("Preview", "草稿预览") + "</span>")
  }
  let object = safe(book.part)
  let index = review.objects.search_by(id => id == book.part)
  let stale = review.missing_limits.contains(book.part)
  let repair_control = review.controls
    .mapi((i, c) => c.object == book.part && review.control_issues.contains(i))
    .contains(true)
  if ready {
    form()
    put("<select name=page aria-label='" + l("Sheet", "图纸页") + "'>")
    for i in 0..<review.pages() {
      let mut name = l("Parts list", "零件清单")
      if review.report is Some({ "orthographic_page": Number(n, ..), .. }) &&
        i + 1 == n.to_int() {
        name = l("Assembly views", "装配三视图")
      }
      if review.report
        is Some(
          {
            "assembly_section": {
              "first_page": Number(first, ..),
              "last_page": Number(last, ..),
              ..
            },
            ..
          },
        ) &&
        i + 1 >= first.to_int() &&
        i + 1 <= last.to_int() {
        name = l("Assembly section", "装配剖视图")
      }
      if review.report is Some({ "parts": Array(parts), .. }) {
        for part in parts {
          if part is { "object": String(key), "page": Number(n, ..), .. } &&
            n.to_int() <= i + 1 {
            name = if part is { "controls": Array(entries), .. } &&
              entries.search_by(r => {
                r is { "page": Number(page, ..), .. } && page.to_int() == i + 1
              })
              is Some(k) {
              key +
              l(" · Control G", " · 几何公差 G") +
              (k + 1).to_string()
            } else if part is { "tolerances": Array(rows), .. } &&
              rows.any(r => {
                r is { "page": Number(page, ..), .. } && page.to_int() == i + 1
              }) {
              key + l(" · Limits", " · 公差")
            } else if n.to_int() == i + 1 {
              key
            } else {
              key + l(" · Dimensions", " · 尺寸")
            }
          }
        }
      }
      put(
        "<option value='\{i}'" +
        selected(i == book.page) +
        ">\{i+1} / \{review.pages()} · " +
        safe(name) +
        "</option>",
      )
    }
    put("</select>")
    button("paper", l("View", "查看"), false)
    put("</form>")
    put(
      "<label class=zoom><input type=checkbox>" +
      l("Enlarge", "放大") +
      "</label>",
    )
    if !draft {
      link("sheet-\{book.page+1}.svg", "SVG")
      link("sheet-\{book.page+1}.dxf", "DXF")
    }
    put(
      "</div><div class=proof tabindex=0><img src='/proof.svg?v=\{d.version}' alt='" +
      l("A3 sheet", "A3 图纸") +
      " \{book.page+1}'></div>",
    )
  } else if repair_control {
    put(
      "</div><div class=issue role=alert><strong>" +
      l("Surface control needs repair", "几何公差需要修复") +
      "</strong> · " +
      object +
      l(
        " · Check the selected face and datum before delivery.", " · 请在交付前核对受控面与基准面。",
      ) +
      "</div>",
    )
    if index is Some(_) {
      let angle = review.controls
        .mapi((i, c) => {
          c.object == book.part && review.control_issues.get(i) == Some("angle")
        })
        .contains(true)
      let position = review.controls
        .mapi((i, c) => {
          c.object == book.part &&
          review.control_issues.get(i) == Some("position")
        })
        .contains(true)
      let path = if angle {
        "angle.svg"
      } else if position {
        "position.svg"
      } else {
        "detail.png"
      }
      put(
        "<div class=proof><img src='/\{path}?v=\{d.version}' alt='" +
        l("Revised part", "修订后的零件") +
        " · \{object}'></div>",
      )
    }
  } else if stale {
    put(
      "</div><div class=issue role=alert><strong>" +
      l("Missing tolerance target", "公差目标已失效") +
      "</strong>",
    )
    for row in book.tolerance_rows() {
      if book.missing(row) && row is { "dimension": String(key), .. } {
        put("<div>" + object + " · " + safe(key) + "</div>")
      }
    }
    put(
      l(
        "Restore the source or remove these allowances before delivery.", "交付前请恢复原模型，或移除上述失效公差。",
      ) +
      "</div>",
    )
  } else {
    put(
      "</div><div class=issue role=alert><strong>" +
      l("Detail needs a new reference", "详图参考需要修复") +
      "</strong>",
    )
    if review.details.get(book.part) is Some(old) {
      put("<div>\{object} · " + safe(detail_label(old)) + "</div>")
    }
    if index is Some(_) {
      put(
        l(
          "Choose a replacement or switch to automatic framing. The model below shows the revised part.",
          "选择替代参考或改用自动取景。下方为修订后的零件。",
        ) +
        "</div>",
      )
      put(
        "<div class=proof><img src='/detail.png?v=\{d.version}' alt='" +
        l("Revised part", "修订后的零件") +
        " · \{object}'></div>",
      )
    } else {
      put(
        l(
          "This part was removed. Clear its detail before continuing.", "零件已删除。请先清除对应详图。",
        ) +
        "</div>",
      )
    }
  }
  put("<footer>" + l("A3 · Review only", "A3 · 仅供审阅"))
  if review.report
    is Some(
      {
        "visibility": {
          "views": Array(views),
          "sampled_views": Number(count, ..),
          ..
        },
        ..
      },
    ) {
    let total = views.length().to_string()
    let used = (views.length() - count.to_int()).to_string()
    put(l(" · Boundary visibility ", " · 边界消隐 ") + used + "/" + total)
    if review.report
      is Some(
        {
          "sections": { "sampled_parts": Number(n, ..), .. },
          "parts": Array(parts),
          ..
        },
      ) {
      let count = parts.length()
      let resolved = count - n.to_int()
      put(
        l(" · Boundary sections ", " · 边界剖面 ") +
        "\{resolved}/\{count}",
      )
    } else {
      put(l(" · Sampled sections", " · 剖面基于采样"))
    }
  } else {
    put(
      l(
        " · Sampled views · Dimensions from model", " · 视图基于采样 · 尺寸来自模型",
      ),
    )
  }
  put("</footer></section><article>")
  if !ready {
    put(
      "<h1>" +
      (if stale || repair_control {
        l("Repair tolerances", "修复公差")
      } else {
        l("Repair detail", "修复详图")
      }) +
      "</h1><p>" +
      l("Unresolved", "待处理") +
      "<b>\{review.unresolved.length()}</b></p>",
    )
  } else {
    put("<h1>" + l("Drawing settings", "图纸设置") + "</h1>")
  }
  if review.objects.length() > 1 && ready {
    form()
    put("<label>" + l("Part", "零件") + "<select name=object>")
    for id in review.objects {
      put("<option" + selected(id == book.part) + ">" + safe(id) + "</option>")
    }
    put("</select></label>")
    button("part", l("Inspect part", "查看零件"), false)
    put("</form>")
  }
  if ready || repair_control {
    book.control_panel(d.zh, put, form, selected, repair_control)
  }
  if stale && !repair_control {
    form()
    button(
      "clear-missing",
      l("Remove missing tolerances", "移除失效公差"),
      false,
    )
    put("</form>")
  } else if !repair_control {
    form()
    put("<h2>" + l("Detail · 3×", "详图 · 3 倍") + " · \{object}</h2>")
    if review.details.get(book.part) is Some(key) {
      put("<div class=target>" + safe(detail_label(key)) + "</div>")
    }
    put(
      "<select name=detail required aria-label='" +
      l("Detail reference", "详图参考") +
      "'>",
    )
    if ready {
      put(
        "<option value=keep>" +
        (if review.details.contains(book.part) {
          l("Keep current reference", "保留当前参考")
        } else {
          l("Automatic framing", "自动取景")
        }) +
        "</option>",
      )
    } else {
      put(
        "<option value='' disabled selected>" +
        l("Choose a replacement", "选择替代参考") +
        "</option>",
      )
    }
    if review.details.contains(book.part) {
      put(
        "<option value=auto>" +
        (if index is None {
          l("Clear deleted part", "清除已删除的零件")
        } else {
          l("Use automatic framing", "改用自动取景")
        }) +
        "</option>",
      )
    }
    if index is Some(i) {
      let names = review.bodies[i].catalog("part")
      for
        (tag, kind, keys) in [
          ("f", l("Faces", "面"), names.faces),
          ("e", l("Edges", "边"), names.edges),
          ("v", l("Vertices", "顶点"), names.vertices),
        ] {
        put("<optgroup label='\{kind}'>")
        for k, key in keys {
          let label = safe(detail_label(key))
          put("<option value='\{tag}-\{k}'>\{kind} \{k+1} · \{label}</option>")
        }
        put("</optgroup>")
      }
    }
    put("</select>")
    for
      (field, label) in [
        ("visibility", l("Visibility", "消隐方式")),
        ("section_method", l("Section method", "剖面计算")),
      ] {
      let mode = match review.source {
        Object(fields) =>
          match fields.get(field) {
            Some(String(value)) => value
            _ => "mesh"
          }
        _ => "mesh"
      }
      put("<label>" + label + "<select name=\{field}>")
      for
        (value, text) in [
          ("auto", l("Automatic", "自动")),
          ("boundary", l("Boundary only", "仅边界")),
          ("mesh", l("Display mesh", "显示网格")),
        ] {
        put(
          "<option value=" +
          value +
          selected(mode == value) +
          ">" +
          text +
          "</option>",
        )
      }
      put("</select></label>")
    }
    if review.report
      is Some({ "sections": Object(_), "parts": Array(parts), .. }) {
      let missed = []
      for row in parts {
        match row {
          { "object": String(id), "section": { "method": "display", .. }, .. } =>
            missed.push(safe(id))
          {
            "object": String(id),
            "section": { "area_mm2": Number(area, ..), .. },
            ..
          } if id == book.part =>
            put(
              "<div class=hint>" +
              l("Section area · ", "剖面面积 · ") +
              diagram_number(area) +
              " mm²</div>",
            )
          _ => ()
        }
      }
      if !missed.is_empty() {
        put(
          "<div class=hint>" +
          l("Sampled sections · ", "采样剖面 · ") +
          missed.join(" · ") +
          "</div>",
        )
      }
    }
    if review.report
      is Some({ "visibility": { "views": Array(views), .. }, .. }) {
      let sampled = []
      for row in views {
        if row
          is {
            "view": String(name),
            "method": "display",
            "objects": Array(ids),
            ..
          } &&
          (name == "assembly" || ids.contains(Json(book.part))) {
          sampled.push(
            match name {
              "assembly" => l("Isometric", "等轴测")
              "assembly-plan" => l("Assembly plan", "装配俯视")
              "assembly-front" => l("Assembly front", "装配正视")
              "assembly-right" => l("Assembly right", "装配右视")
              "plan" => l("Plan", "俯视")
              "front" => l("Front", "正视")
              _ => l("Cut location", "剖切位置")
            },
          )
        }
      }
      if !sampled.is_empty() {
        put(
          "<div class=hint>" +
          l("Display mesh · ", "显示网格 · ") +
          sampled.join(" · ") +
          "</div>",
        )
      }
    }
    put("<h2>" + l("Title block", "标题栏") + "</h2>")
    put(
      "<label>" +
      l("Number", "图号") +
      "<input name=number required maxlength=52 value='\{review.number}'></label>",
    )
    put(
      "<label>" +
      l("Revision", "修订号") +
      "<input name=revision required maxlength=25 value='\{review.revision}'></label>",
    )
    let (nx, ny, nz) = match review.source {
      {
        "section_normal": {
          "x": Number(x, ..),
          "y": Number(y, ..),
          "z": Number(z, ..),
          ..
        },
        ..
      } => (x, y, z)
      _ => (0.0, 1.0, 0.0)
    }
    put(
      "<h2>" +
      l("Section normal", "剖切法向量") +
      "</h2><div class=direction>",
    )
    for
      (axis, key, value) in [("X", "nx", nx), ("Y", "ny", ny), ("Z", "nz", nz)] {
      put(
        "<label>\{axis}<input type=number required step=any name=\{key} value='\{value}'></label>",
      )
    }
    let fixed = review.section_offset_mm is Some(_)
    put(
      "</div><label>" +
      l("Position", "剖切方式") +
      "<select name=position><option value=fraction" +
      selected(!fixed) +
      ">" +
      l("Per part", "按零件比例") +
      "</option><option value=fixed" +
      selected(fixed) +
      ">" +
      l("Shared plane", "共用平面") +
      "</option></select></label>",
    )
    put(
      "<div class=absolute><label>" +
      l("Offset · mm", "偏移 · mm") +
      "<input name=offset type=number step=any value='" +
      review.section_offset_mm.unwrap_or(0.0).to_string() +
      "'></label><div class=hint>" +
      l(
        "Signed distance from the origin along the normal. All parts use this plane.",
        "从原点沿法向量的有符号距离。所有零件共用该平面。",
      ) +
      "</div></div>",
    )
    put(
      "<div class=relative><label>" +
      l("Fraction", "剖切比例") +
      "<input name=section type=number step=any value='\{review.section_fraction}'></label>",
    )
    put(
      "<div class=hint>" +
      l(
        "Between 0 and 1 along the normal across each part’s bounding box. Use 0, 1, 0 for Y.",
        "沿法向量取各零件包围盒的比例，须大于 0 且小于 1。沿 Y 剖切时填 0、1、0。",
      ) +
      "</div></div>",
    )
    if review.report is Some({ "parts": Array(rows), .. }) {
      for row in rows {
        if row
          is {
            "object": String(name),
            "section": { "offset_mm": Number(dist, ..), "intersects": hit, .. },
            ..
          } &&
          name == book.part {
          put(
            "<p>" +
            l("Plane offset", "平面偏移") +
            "<b>" +
            diagram_number(dist) +
            " mm</b></p>",
          )
          if row is { "section": { "contacts": Array(points), .. }, .. } {
            for contact in points {
              if contact
                is {
                  "point": {
                    "x": Number(x, ..),
                    "y": Number(y, ..),
                    "z": Number(z, ..),
                    ..
                  },
                  ..
                } {
                put(
                  "<div class=hint>" +
                  l(
                    "Isolated contact · XYZ ≈ ", "孤立接触点 · XYZ ≈ ",
                  ) +
                  [x, y, z].map(diagram_number).join(", ") +
                  " mm</div>",
                )
              }
            }
          } else if hit is False {
            put(
              "<div role=alert>" +
              l(
                "This plane misses the material. Change the position.", "剖切面未穿过材料，请调整位置。",
              ) +
              "</div>",
            )
          }
        }
        if row is { "object": String(name), "section_y_mm": Number(y, ..), .. } &&
          name == book.part {
          put(
            "<p>" +
            l("Current section", "当前剖切面") +
            "<b>Y = " +
            diagram_number(y) +
            " mm</b></p>",
          )
        }
      }
    }
    if review.measures.get(book.part) is Some(measures) {
      let rows = book
        .tolerance_rows()
        .filter(r => r is { "object": String(id), .. } && id == book.part)
      let opened = if rows.is_empty() { "" } else { " open" }
      put(
        "<details class=limits" +
        opened +
        "><summary>" +
        l("Tolerances", "尺寸公差") +
        " · " +
        rows.length().to_string() +
        "</summary><div class=hint>" +
        l(
          "Signed deviations in mm. Clear both values to remove a tolerance.", "填写带正负号的偏差，单位为毫米。清空两项可移除公差。",
        ) +
        "</div>",
      )
      for i, m in measures {
        let key = match m.dimension.split_once(":") {
          Some(("Diameter", name)) =>
            l("Diameter", "直径") + " · " + safe(name.to_owned())
          Some(("Distance", name)) =>
            l("Distance", "距离") + " · " + safe(name.to_owned())
          Some(("Length", name)) =>
            l("Length", "长度") + " · " + safe(name.to_owned())
          _ => safe(m.dimension)
        }
        let mut lower = ""
        let mut upper = ""
        for row in rows {
          if row
            is {
              "dimension": String(dim),
              "lower_mm": Number(lo, ..),
              "upper_mm": Number(hi, ..),
              ..
            } &&
            dim == m.dimension {
            lower = lo.to_string()
            upper = hi.to_string()
          }
        }
        put(
          "<fieldset><legend>" +
          key +
          " · " +
          @scene.limit_text(m.nominal_mm) +
          " mm</legend><div class=pair>",
        )
        for
          (field, title, value) in [
            ("lower", l("Lower", "下偏差"), lower),
            ("upper", l("Upper", "上偏差"), upper),
          ] {
          put(
            "<label>" +
            title +
            "<input type=number step=any name=" +
            field +
            i.to_string() +
            " value='" +
            value +
            "'></label>",
          )
        }
        put("</div>")
        if review.report is Some({ "parts": Array(parts), .. }) {
          for part in parts {
            if part is { "object": String(id), "tolerances": Array(items), .. } &&
              id == book.part {
              for item in items {
                if item
                  is {
                    "dimension": String(k),
                    "minimum_mm": Number(low, ..),
                    "maximum_mm": Number(high, ..),
                    "page": Number(page, ..),
                    ..
                  } &&
                  k == m.dimension {
                  put(
                    "<div class=hint>" +
                    l("Sheet ", "图纸页 ") +
                    page.to_int().to_string() +
                    " · " +
                    @scene.limit_text(low) +
                    " – " +
                    @scene.limit_text(high) +
                    " mm</div>",
                  )
                }
              }
            }
          }
        }
        put("</fieldset>")
      }
      put("</details>")
    }
    button("preview", l("Preview changes", "预览修改"), false)
    put("</form>")
  }
  put(
    "<details><summary>" +
    l("Use a revised scene", "换用修订场景") +
    "</summary>",
  )
  form()
  put(
    "<label>" +
    l(
      "Paste a native scene or guided assembly", "粘贴原生场景或导向装配",
    ) +
    "</label><textarea name=text required aria-label='" +
    l("Revised scene", "修订场景") +
    "'></textarea>",
  )
  button("drawing-input", l("Check references", "检查参考"), false)
  put("</form></details></article></main></body></html>")
  html.to_string()
}

///|
let paper_style : String =
  #|.paper main{grid-template-columns:minmax(0,1fr) 296px;min-height:calc(100dvh - 64px)}.paper section{grid-column:1;height:calc(100dvh - 64px);background:#273440}.paper article{max-height:calc(100dvh - 64px);overflow:auto}.paper article>h1{margin-bottom:18px}.paper article form+form,.paper details{border-top:1px solid var(--line);margin-top:18px}.paper .paperbar{display:flex;align-items:center;flex-wrap:wrap;padding:12px 18px;gap:8px;background:#151e28}.paperbar form{margin-left:auto;padding:0}.paperbar strong,.paper h2,.paper .target,.paper .issue{overflow-wrap:anywhere}.paperbar select{width:auto;max-width:min(260px,35vw)}.paperbar a{padding:7px 10px}.paper .draft{color:#ffd289}.paper .proof{flex:1;min-height:0;display:grid;place-items:center;padding:18px;overflow:auto}.paper .proof img{width:100%;height:100%;min-height:0;object-fit:contain}.paper footer{color:var(--sub);padding:0 18px 14px;font-size:12px}.paper .issue{background:#40332c;color:#ffe3c3;line-height:1.7}.paper article select[name=detail]{width:100%}.paper .target,.paper .hint{color:var(--sub);font-size:13px;margin:8px 0}.paper textarea{height:18vh}.paper .paperbar form{min-width:0;flex-wrap:nowrap}.paper article input{width:55%}.paper .proof{grid-template-columns:minmax(0,1fr);grid-template-rows:minmax(0,1fr)}
  #|.paper article form:has([value=fraction]:checked) .absolute,.paper article form:has([value=fixed]:checked) .relative{display:none}.paper .limits{margin:14px 0}.paper .limits fieldset{border:0;margin:14px 0;padding:0;min-width:0}.paper .limits legend{font-size:13px;overflow-wrap:anywhere;padding:0}.paper .pair{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:9px}.paper .pair label{display:block;font-size:12px}.paper .pair input{width:100%;margin-top:4px}
  #|.paper .zoom{margin:0;padding:7px 8px;cursor:pointer}.zoom input{width:16px;height:16px;margin:0;accent-color:var(--a)}.paper section:has(.zoom input:checked) .proof{place-items:start;display:block;overflow:auto;max-height:calc(100dvh - 165px)}.paper section:has(.zoom input:checked) img{display:block;width:max(1588px,155%);height:auto}
  #|.paper .direction{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:8px}.paper .direction label{gap:4px}.paper .direction input{width:100%;min-width:0}
  #|@media(max-width:860px){.paper main{display:flex;flex-direction:column}.paper section{position:static;width:100%;height:auto;min-height:0}.paper .proof{padding:8px;display:block;max-width:100vw}.paper .proof img{display:block;height:auto}.paper .paperbar{padding:10px}.paper .paperbar select{max-width:52vw}.paper article{max-height:none}.paper footer{padding:4px 10px 12px}.paper nav{flex-wrap:wrap}}
