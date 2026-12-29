///|
// Form fields address the submitted revision. Only one structural
// action is submitted, alongside pending changes to numeric radii.
fn station_action(
  command : String,
  fields : Map[String, String],
) -> (Int32, @scene.RadiusEdit) raise {
  fn number(key : String) -> Double raise {
    let n = @string.parse_double(fields.get(key).unwrap_or("")) catch {
      _ => fail("Enter station and radius")
    }
    guard n.is_finite() else { fail("Enter station and radius") }
    n
  }
  match command.split("-").to_array() {
    ["add", k] =>
      (@string.parse_int(k), InsertRadius(number("at\{k}"), number("newr\{k}")))
    ["move", k, i] =>
      (
        @string.parse_int(k),
        MoveRadius(@string.parse_int(i), number("pos\{k}-\{i}")),
      )
    ["drop", k, i] => (@string.parse_int(k), RemoveRadius(@string.parse_int(i)))
    _ => fail("Select an interior station")
  }
}

///|
fn RimStep::stations(step : RimStep) -> Array[(Double, Double)] {
  if step.law is Some(rows) {
    return rows
  }
  let r = step.radius
  match step.profile {
    Some((m, b)) => [(0, r), (0.5, m), (1, b)]
    None => [(0, r), (1, r)]
  }
}

///|
fn RimStep::revised(step : RimStep, fields : Map[String, String]) -> Json raise {
  let rows = step
    .stations()
    .mapi((i, p) => {
      guard step.law is Some(_) && fields.get("rad\{i}") is Some(raw) else {
        return p
      }
      let n = @string.parse_double(raw)
      guard n.is_finite() && n > 0 else { fail("Enter a positive radius") }
      (p.0, n)
    })
  let next = if fields.get("station") is Some(command) {
    let (k, edit) = station_action(command, fields)
    guard k == 0 else { fail("Select a radius profile") }
    edit.apply(rows)
  } else {
    rows
  }
  let edge : @brep.Reference = @json.from_json(step.key)
  let updated = { ..step, law: Some(next), }
  updated.replace(Some(Json(edge.part_edge())))
}

///|
fn station_message(msg : String, l : (String, String) -> String) -> String {
  match msg {
    "Enter station and radius" =>
      l("Enter a position and radius.", "请填写位置和半径。")
    "Enter a positive radius" => l(msg, "请输入正半径。")
    "Choose a free station between 0 and 1" =>
      l(msg, "请选择 0 到 1 之间未占用的位置。")
    "Keep the station between its neighbours" =>
      l(msg, "位置须在相邻两点之间。")
    "Select an interior station" => l(msg, "请选择一个中间位置。")
    "Select a radius profile" => l(msg, "请选择半径序列。")
    "Match the start and end radii on a closed path" =>
      l(msg, "闭合路径的起点和终点半径必须相同。")
    "Use increasing stations and positive radii" =>
      l(msg, "请按递增顺序设置位置，半径须为正数。")
    _ => msg
  }
}

///|
fn station_controls(
  k : Int32,
  rows : Array[(Double, Double)],
  l : (String, String) -> String,
  put : (String) -> Unit,
  expanded~ : Bool,
) -> Unit {
  let state = if expanded { " open" } else { "" }
  put(
    "<details class=stationedit\{state}><summary>" +
    l("Radius stations", "半径控制点") +
    " · \{rows.length()}</summary>",
  )
  // A size table may address a planar cubic or a spatial rolling
  // law. Plot the authored samples without assuming either fit.
  let peak = rows.fold(init=0.0, (m, p) => m.max(p.1))
  if peak > 0 && rows.all(p => p.0 >= 0 && p.0 <= 1 && p.1 > 0) {
    let legend = l("Radius by edge position", "沿边位置与半径")
    put(
      "<div class=peak>" +
      l("Peak sample", "控制点最大半径") +
      " · \{peak} mm</div>",
    )
    put(
      "<svg role=img aria-label='\{legend}' viewBox='0 0 240 68'><path fill='none' stroke='var(--line)' d='M7 7H233M7 29H233M7 51H233'/>",
    )
    for (t, r) in rows {
      let x = diagram_number(7 + 226 * t)
      let y = diagram_number(51 - 44 * (r / peak))
      put(
        "<path stroke='var(--a)' d='M\{x} 51V\{y}'/><circle cx='\{x}' cy='\{y}' r='3.4' fill='var(--a)'><title>t \{t} · R \{r} mm</title></circle>",
      )
    }
    put(
      "<g font-size='11' fill='var(--sub)'><text x='4' y='65'>0</text><text x='120' y='65' text-anchor='middle'>t</text><text x='236' y='65' text-anchor='end'>1</text></g></svg>",
    )
  }
  put(
    "<p>" +
    l(
      "Move t along the edge to refit the round.", "沿边移动位置 t 可重新拟合圆角。",
    ) +
    "</p>",
  )
  for i in 1..<(rows.length() - 1) {
    let (t, r) = rows[i]
    let caption = "R \{r} · t \{t}"
    put(
      "<div><label>R \{r}<input name=pos\{k}-\{i} value='\{t}' type=number step=any aria-label='\{caption}'></label>",
    )
    put(
      "<button name=station value='move-\{k}-\{i}' aria-label='" +
      l("Move", "移动") +
      " \{caption}'>" +
      l("Move", "移动") +
      "</button>",
    )
    put(
      "<button name=station value='drop-\{k}-\{i}' aria-label='" +
      l("Remove", "删除") +
      " \{caption}'>" +
      l("Remove", "删除") +
      "</button></div>",
    )
  }
  put(
    "<div><label>t<input name=at\{k} type=number step=any placeholder='0–1' aria-label='" +
    l("New position", "新位置") +
    "'></label><label>R<input name=newr\{k} type=number step=any placeholder='mm' aria-label='" +
    l("New radius in mm", "新半径（毫米）") +
    "'></label><button name=station value='add-\{k}'>" +
    l("Insert", "插入") +
    "</button></div></details>",
  )
}
