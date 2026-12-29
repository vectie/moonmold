///|
fn cutter_title(tools : Array[Int32], zh : Bool) -> String {
  (if zh { "切割工具 " } else { "Cutter " }) +
  tools.map(i => i.to_string()).join(" / ")
}

///|
fn Desk::rim_page(d : Desk, r : RimReview, error : String?) -> String {
  fn l(en : String, zh : String) {
    if d.zh {
      zh
    } else {
      en
    }
  }
  let html = StringBuilder()
  fn put(s : String) {
    html.write_string(s)
  }
  fn form() {
    put(
      "<form method=post action=/edit><input type=hidden name=version value='\{d.version}'>",
    )
  }
  fn pick() {
    form()
    put("<input type=hidden name=action value=preview-rim>")
  }
  let part = d.model.parts[d.selected]
  let n = r.candidates.length()
  let cutter = !r.tools.is_empty()
  let result = l("Cut result", "切割结果")
  let tool = cutter_title(r.tools, d.zh)
  let selected = match r.next {
    Some((i, _)) => Some(i)
    None => r.preview.map(t => t.0)
  }
  fn title(i : Int32) -> String {
    l("Path \{i+1}", "路径 \{i+1}")
  }
  put(
    "<body class=repair><header><strong>MoonMold</strong>" +
    l("Round · draft", "圆角 · 草稿") +
    "<nav>",
  )
  form()
  put(
    "<button name=action value=language>" +
    l("中文", "English") +
    "</button><button name=action value=cancel>" +
    l("Discard draft", "放弃草稿") +
    "</button></form></nav></header>",
  )
  if error is Some(msg) {
    put(
      "<div role=alert>" +
      l("Change rejected. ", "修改未应用。 ") +
      safe(msg) +
      "</div>",
    )
  }
  put("<main><section>")
  form()
  for
    (key, name) in [
      ("iso", l("Isometric", "轴测")),
      ("top", l("Top", "俯视")),
      ("front", l("Front", "前视")),
      ("right", l("Right", "右视")),
    ] {
    put(
      "<button name=action value='\{key}' aria-pressed='\{r.angle==key}'>\{name}</button>",
    )
  }
  put("</form><div class=view>")
  if (Some(r.view(d.selected)) catch { _ => None }) is Some(view) {
    put(
      "<div class=board><img src='/rim.png?v=\{d.version}' alt='" +
      (if r.result {
        result
      } else if cutter {
        tool
      } else {
        l("Proposed edit", "修改预览")
      }) +
      "'>",
    )
    if !r.result {
      pick()
      put("<svg viewBox='0 0 896 672' fill=none aria-hidden=true>")
      let buttons = StringBuilder()
      let labels = RimLabels::{ centers: [], pitch: 88, }
      fn outline(paths : Array[@brep.Curve], i : Int32) {
        let (path, cx, cy) = project_rim(view, paths)
        let active = selected == Some(i)
        let dash = if i < 0 { "stroke-dasharray='10 7'" } else { "" }
        let tint = if i < 0 {
          "#ffce85"
        } else if active {
          "#a3ffdf"
        } else {
          "#e9f4ff"
        }
        let width = if active { 5 } else { 3 }
        put(
          "<g \{dash}><path d='\{path}' stroke='#112d38' stroke-width='\{width+3}'/><path d='\{path}' stroke='\{tint}' stroke-width='\{width}'/></g>",
        )
        if i >= 0 {
          let (marks, cx, cy) = labels.markers(view, paths, tint, true, cx, cy)
          put(marks)
          let x = cx * 100 / 896
          let y = cy * 100 / 672
          buttons.write_string(
            "<button class=marker name=rim value='\{i}' aria-pressed='\{active}' aria-label='\{title(i)}' style='left:\{x}%;top:\{y}%'>\{i+1}</button>",
          )
        }
      }
      outline(r.previous, -2)
      for i, c in r.candidates {
        outline(c.paths, i)
      }
      put("</svg>" + buttons.to_string() + "</form>")
    }
    put("</div>")
  } else {
    put(l("Preview unavailable", "无法生成预览"))
  }
  if r.result {
    put("</div><p class=legend>" + result)
  } else {
    put(
      "</div><p class=legend><span>" +
      l("Original path", "原路径") +
      "</span>",
    )
    if n > 0 {
      put("<span>" + l("Replacement paths", "候选路径") + "</span>")
    }
  }
  put(
    "</p></section><article><h1>" +
    l("Review the round", "检查圆角路径") +
    "</h1><p>" +
    safe(part.id) +
    (if cutter { " / " + tool } else { "" }) +
    " / " +
    safe(r.name) +
    (match r.profile {
      _ if r.law is Some(points) =>
        "<b>" +
        points.map(p => "R \{p.1} @ \{p.0}").join(" · ") +
        " mm</b></p>"
      Some((mid, end)) => "<b>R \{r.radius} → \{mid} → \{end} mm</b></p>"
      None => "<b>R \{r.radius} mm</b></p>"
    }),
  )
  put(
    "<p>" +
    (if r.was_closed && r.candidates.all(c => c.closed) {
      l("Closed paths", "闭合路径")
    } else {
      l("Intersection paths", "交线路径")
    }) +
    "<b>\{r.previous_count} → \{n}</b></p>",
  )
  put(
    "<p class=hint>" +
    (if n == 0 {
      l(
        "No selectable path remains between these surfaces. Preview the edit without the round or discard it.",
        "这两张曲面间已无可选路径。可预览移除圆角后的结果，或放弃修改。",
      )
    } else {
      l(
        "Choose a path to preview. The saved model stays unchanged until you apply.",
        "点选路径预览。应用前保留原模型。",
      )
    }) +
    "</p>",
  )
  fn decision(i : Int32) {
    if i < 0 {
      l("Remove round", "移除圆角")
    } else {
      title(i)
    }
  }
  if r.back is Some(prev) {
    fn earlier(p : RimReview) -> Unit {
      if p.back is Some(prior) {
        earlier(prior)
      }
      if p.next is Some((i, _)) {
        put("<p>" + safe(p.name) + "<b>" + decision(i) + "</b></p>")
      }
    }
    earlier(prev)
    form()
    put(
      "<button name=action value=back-rim>" +
      l("Back to ", "返回 ") +
      safe(prev.name) +
      "</button></form>",
    )
  }
  if cutter {
    if r.preview is Some(_) {
      form()
      put(
        "<button name=action value=show-cutter aria-pressed='\{!r.result}'>" +
        tool +
        "</button><button name=action value=show-result aria-pressed='\{r.result}'>" +
        result +
        "</button></form>",
      )
    }
    put(
      "<p class=hint>" +
      l(
        "Path coordinates are local to the cutter. Volumes refer to the finished part.",
        "路径坐标以切割工具为准。体积为切割后的零件体积。",
      ) +
      "</p>",
    )
  } else if r.cuts > 0 && r.next is None {
    put(
      "<p class=hint>" +
      l(
        "Paths are shown before cutting. Previews include all later cuts.", "轮廓显示切割前的完整路径。预览会重建后续切割。",
      ) +
      "</p>",
    )
  }
  pick()
  for i, c in r.candidates {
    put(
      "<button class=option name=rim value='\{i}' aria-pressed='\{selected==Some(i)}'>" +
      title(i) +
      (if c.closed { "" } else { l(" · Open", " · 开放") }) +
      "<span>" +
      rim_position(c.key) +
      "</span></button>",
    )
  }
  put("</form>")
  form()
  put(
    "<button name=action value=preview-sharp aria-pressed='\{selected==Some(-1)}'>" +
    l("Preview without round", "预览移除圆角") +
    "</button></form>",
  )
  put(
    "<div class=decision><p>" +
    l("Applied volume", "原实体体积") +
    "<b>" +
    diagram_number(part.volume) +
    " mm³</b></p>",
  )
  if r.next is Some((i, step)) {
    let choice = decision(i)
    put("<p>" + l("Draft", "草稿") + "<b>" + choice + "</b></p>")
    put(
      "<p class=hint>" +
      l(
        "The preview stops before the next round. Review its path before applying the changes.",
        "预览停在下一道圆角之前。请检查其路径后再一起应用。",
      ) +
      "</p>",
    )
    form()
    put(
      "<button class=primary name=action value=next-rim>" +
      l("Review ", "检查 ") +
      safe(step.name) +
      "</button></form>",
    )
  } else if r.preview is Some((i, next)) {
    let candidate = next.parts[d.selected]
    let label = decision(i)
    put(
      "<p>" +
      l("Preview", "预览") +
      " · " +
      label +
      "<b>" +
      diagram_number(candidate.volume) +
      " mm³</b></p>",
    )
    form()
    put(
      "<button class=primary name=action value=accept-rim>" +
      (if r.back is Some(_) {
        l("Apply all changes", "应用全部修改")
      } else {
        l("Apply", "应用") + " · " + label
      }) +
      "</button></form>",
    )
  }
  put("</div></article></main></body></html>")
  html.to_string()
}

///|
let rim_style : String =
  #|.repair main{grid-template-columns:minmax(0,1fr) 342px;min-height:calc(100dvh - 62px)}.repair section{height:calc(100dvh - 62px)}.repair article{max-height:calc(100dvh - 62px)}.repair .board form,.repair .board svg{position:absolute;inset:0;width:100%;height:100%;padding:0}.repair .marker{position:absolute;transform:translate(-50%,-50%);background:#192f40;border:2px solid #e9f4ff;color:white;padding:0;border-radius:50%;width:34px;height:34px;font-weight:600}.repair .marker[aria-pressed=true]{background:#a3ffdf;color:#092831;border-color:#12382f}.repair .hint{line-height:1.6;margin:16px 0}.repair .option{text-align:left;display:flex;justify-content:space-between;align-items:center;gap:10px;flex-wrap:wrap}.repair .option span{font-size:12px;font-variant-numeric:tabular-nums}.decision{border-top:1px solid var(--line);margin-top:22px;padding-top:10px}.repair .legend{justify-content:start;flex-wrap:wrap;gap:14px;padding:8px 16px}.legend span:before{display:inline-block;content:"";width:22px;border-top:3px solid #e9f4ff;margin-right:8px;vertical-align:middle}.legend span:first-child:before{border-top:3px dashed #ffce85}
  #|@media(max-width:860px){.repair main{display:flex;flex-direction:column}.repair section,.repair article{height:auto;max-height:none;position:static}.repair .board{max-width:min(100%,48vh)}.repair header{gap:8px;flex-wrap:wrap}.repair .legend{padding:4px 12px}.repair article{padding:14px}.repair .hint{margin:8px 0}.decision{margin-top:14px}}
