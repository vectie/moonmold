///|
// Read the actual two walls from the validated body. The loft runs
// along u. A selected profile vertex lies at v=0 of the outgoing wall
// and v=1 of its neighbour, even when profiles were subdivided.
fn SectionValue::seam_reading(
  hit : SectionValue,
  vertex : Int32,
  span : Int32,
) -> (Array[V3], Double, Double) raise {
  guard hit.edited is Some(body) &&
    hit.source.form.loft_data() is Some((rows, _)) &&
    span >= 1 &&
    span <= rows.length() else {
    fail("No loft")
  }
  let k = seam_edge(hit.trims, vertex)
  let p = section_curves([hit.trims[k]], vec(1, 1, 0))[0].poles[0].point
  let rails = hit.handles
  guard rails.search_by(c => c.poles[0].point.sub(p).length() < 1.0e-8)
    is Some(j) else {
    fail("No seam")
  }
  let prefix = "g" + hit.source.id.to_string() + "/wall/"
  let outgoing = prefix + j.to_string()
  let incoming = prefix +
    ((j + rails.length() - 1) % rails.length()).to_string()
  let mut a = None
  let mut b = None
  for f in body.faces {
    if f.surface is Spline(net) {
      if f.sources.contains(outgoing) {
        a = Some(net)
      }
      if f.sources.contains(incoming) {
        b = Some(net)
      }
    }
  }
  guard a is Some(right) && b is Some(left) else { fail("No seam") }
  let last = rows[rows.length() - 1].z
  let lo = if span == 1 { 0.0 } else { rows[span - 2].z / last }
  let hi = rows[span - 1].z / last
  let mut gap = 0.0
  let mut angle = 0.0
  let points = Array::makei(17, i => {
    let t = lo + (hi - lo) * i.to_double() / 16
    let x = right.at(t, 0)
    let y = left.at(t, 1)
    gap = gap.max(x.point.sub(y.point).length())
    let dot = x.normal().dot(y.normal())
    angle = angle.max(@math.acos(dot.max(-1).min(1)) * 180 / @math.PI)
    local_vec(rails[j].at(t).point)
  })
  (points, gap, angle)
}

///|
fn SectionEditor::show_guide(e : SectionEditor, valid : Bool) -> Unit {
  let readout = call(e.fields, "querySelector", [v(".loft-reading")])
  guard exists(readout) else { return }
  set(readout, "textContent", v(""))
  guard valid && e.compiler.values.get(e.current().id) is Some(hit) else {
    return
  }
  let (path, gap, angle) = hit.seam_reading(e.guide, e.span) catch {
    _ => {
      set(
        readout,
        "textContent",
        v(l("Seam unavailable", "无法测量接缝")),
      )
      return
    }
  }
  e.guide_path = path
  let distance = if gap < 0.000001 { "< 0.000001" } else { gap.to_string() }
  set(
    readout,
    "textContent",
    v(
      l("Max gap ", "最大间隙 ") +
      distance +
      l(" mm · Normal angle ", " mm · 法线夹角 ") +
      snap(angle).to_string() +
      l("° · 17 samples", "° · 17 个采样点"),
    ),
  )
}
