///|
// The imported file is evidence for the active part only. Never insert
// it into the journal or replace the authored sheet with an import.
fn SectionEditor::check_sheet_copy(e : SectionEditor, spec : PanelSpec) -> Unit {
  if e.g.layers.length() != 1 || e.seed is Some(_) {
    return
  }
  let box = el(e.fields, "details", "", "geo-datum")
  el(box, "summary", l("Check STEP copy", "核对 STEP 副本"), "") |> ignore
  let body = el(box, "div", "", "geo-stack")
  el(
    body,
    "small",
    l(
      "Choose this part in its original position. Check the openings before editing the design.",
      "选择原始位置的单个部件，核对开口后继续编辑设计。",
    ),
    "",
  )
  |> ignore
  let file = el(body, "input", "", "sheet-copy")
  set(file, "type", v("file"))
  set(file, "accept", v(".step,.stp"))
  set(file, "ariaLabel", v(l("STEP copy", "STEP 副本")))
  set(file, "hidden", v(true))
  let pick = button(body, l("Choose STEP copy", "选择 STEP 副本"), fn() {
    call_void(file, "click", [])
  })
  let output = el(body, "div", "", "geo-stack sheet-result")
  set(output, "role", v("status"))
  set(
    file,
    "onchange",
    v(fn() -> V {
      let f = get(file, "files.0")
      if !exists(f) {
        return undef()
      }
      set(file, "value", v(""))
      set(pick, "disabled", v(true))
      let current = e.current().freeze()
      call_void(output, "replaceChildren", [])
      el(output, "small", l("Checking faces…", "正在核对面…"), "")
      |> ignore
      @host.promise(() => {
        let input = @host.wrap_async(() => {
          if scalar(f, "size") > 48000000 {
            return undef()
          }
          @host.wait(() => call(f, "text", []))
        })
        let result = try {
          guard input is Ok(raw) && exists(raw) else {
            fail("Choose a STEP file up to 48 MB")
          }
          guard current == e.current() &&
            e.compiler.values.get(current.id) is Some(value) &&
            current == value.source else {
            fail("Check this revision again")
          }
          let shape : Json = ["Transform", Json(value.frame), value.shape]
          let report = @scene.match_sheet(shape, string(raw))
          guard report is { "faces": Array(faces), .. } else {
            fail("Missing STEP faces")
          }
          let counts = if report
            is {
              "schema": "moonmold.sheet-recovery.v2",
              "source_count": Number(a, ..),
              "step_count": Number(b, ..),
              ..
            } {
            a.to_int().to_string() + " → " + b.to_int().to_string()
          } else {
            faces.length().to_string()
          }
          Ok((counts, faces))
        } catch {
          err => Err(err)
        }
        set(pick, "disabled", v(false))
        call_void(output, "replaceChildren", [])
        if current != e.current() {
          return undef()
        }
        match result {
          Err(err) => {
            el(
              output,
              "small",
              l(
                "No match. Check the part and revision.", "无法匹配，请检查部件与修订版本。",
              ),
              "sheet-mismatch",
            )
            |> ignore
            el(output, "small", message(err), "") |> ignore
          }
          Ok((counts, faces)) => {
            el(
              output,
              "strong",
              l("Matched faces · ", "已匹配面 · ") + counts,
              "sheet-matched",
            )
            |> ignore
            el(output, "small", text(f, "name"), "") |> ignore
            for w in spec.loops {
              if w.restored {
                continue
              }
              let ids = []
              for face in faces {
                if face
                  is {
                    "sources": [String(key)],
                    "step_face": Number(index, ..),
                    ..
                  } &&
                  key.contains("/loop/" + w.name() + "/") &&
                  !ids.contains(index.to_int().to_string()) {
                  ids.push(index.to_int().to_string())
                }
              }
              el(
                output,
                "small",
                w.name() +
                l(" · STEP face slots ", " · STEP 面序号 ") +
                ids.join(", "),
                "",
              )
              |> ignore
            }
          }
        }
        undef()
      })
    }),
  )
}
