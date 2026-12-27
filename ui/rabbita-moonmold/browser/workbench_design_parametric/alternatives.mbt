///|
// Each option is solved from an isolated tree. Ranking never relaxes a rule
// and never promotes a local shape check into native evidence.
priv struct Alternative {
  value : Double
  tree : Tree?
  score : Double
  reason : String
}

///|
fn alternatives(t : Tree, index : Int32) -> Array[Alternative] raise {
  guard t.rules[index] is Range(key, low, high, want) else {
    fail("Expected a range")
  }
  guard !driven(t, key) else {
    fail(
      l("Compare the driving dimension instead.", "请比较驱动尺寸。"),
    )
  }
  let values : Map[String, Double] = Map([])
  for d in dimensions(t) {
    values[d.key] = d.value
  }
  guard values.get(key) is Some(current) else { fail("Missing dimension") }
  let rows : Array[Alternative] = []
  for x in [want, current, low, high] {
    if rows.any(a => a.value == x) {
      continue
    }
    values[key] = x
    let next = try {
      let proposal = solve(materialize(t, values))
      ignore(build(proposal))
      proposal
    } catch {
      e => {
        rows.push({ value: x, tree: None, score: 0, reason: message(e), })
        continue
      }
    }
    let resolved : Map[String, Double] = Map([])
    for d in dimensions(next) {
      resolved[d.key] = d.value
    }
    let mut score = 0.0
    for r in next.rules {
      if r is Range(k, a, b, target) && b > a {
        score += (resolved[k] - target).abs() / (b - a)
      }
    }
    rows.push({ value: x, tree: Some(next), score, reason: "", })
  }
  rows.sort_by((a, b) => {
    match (a.tree, b.tree) {
      (None, None) => 0
      (Some(_), None) => -1
      (None, Some(_)) => 1
      _ => a.score.compare(b.score)
    }
  })
  rows
}

///|
fn Editor::comparison(e : Editor, block : V, i : Int32) -> Unit {
  let results = el(block, "div", "", "ft-comparison")
  set(results, "ariaLive", v("polite"))
  let compare = button(block, l("Compare sizes", "比较尺寸"), fn() {
    call_void(results, "replaceChildren", [])
    if exists(call(e.form, "querySelector", [v("input:invalid")])) {
      set(
        results,
        "textContent",
        v(l("Enter the missing dimension.", "请补全尺寸。")),
      )
      return
    }
    let rows = alternatives(e.tree, i) catch {
      err => {
        set(results, "textContent", v(message(err)))
        return
      }
    }
    el(
      results,
      "small",
      l(
        "Closest to range preferences first. Choose a draft to preview.", "按与各范围偏好值的接近程度排序，选择草稿后可预览。",
      ),
      "",
    )
    |> ignore
    for r in rows {
      let value = r.value.to_string() + " mm"
      match r.tree {
        Some(tree) => {
          let same = Json(tree) == Json(e.tree)
          let title = (if same {
              l("Current ", "当前 ")
            } else {
              l("Try ", "试用 ")
            }) +
            value
          let pick = button(results, title, fn() {
            e.tree = tree
            e.render()
          })
          set(pick, "disabled", v(same))
          el(
            results,
            "small",
            l("Stock ", "基体 ") + dims(tree.base) + " mm",
            "",
          )
          |> ignore
        }
        None => el(results, "small", value + " · " + r.reason, "") |> ignore
      }
    }
    call_void(results, "scrollIntoView", [obj([("block", v("nearest"))])])
  })
  call_void(block, "insertBefore", [compare, results])
}
