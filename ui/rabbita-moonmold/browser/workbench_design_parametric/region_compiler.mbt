///|
#derive(Eq, FromJson, ToJson)
priv struct Drawing {
  plan : @sketch.Plan
  selected : Array[String]
}

///|
fn Drawing::copy(d : Drawing) -> Drawing {
  let plan = d.plan
  {
    plan: {
      ..plan,
      entities: plan.entities.copy(),
      free: plan.free.copy(),
      rules: plan.rules.copy(),
    },
    selected: d.selected.copy(),
  }
}

///|
priv struct SketchView {
  input : Array[Knot]
  plan : @sketch.Plan
  layout : @sketch.Layout
  cells : Array[@brep.Cell]
}

///|
fn sketch_input(nodes : Array[Knot]) -> Array[(Int32, @solid.Vec)] {
  nodes.map(p => (p.id, @solid.v(p.u, p.v, 0)))
}

///|
fn plot_curve(c : @brep.Curve) -> Array[V3] {
  let n = if c is Line(_, _) { 1 } else { 48 }
  Array::makei(n, i => local_vec(c.at(i.to_double() / n.to_double())))
}

///|
fn plot_wire(w : Array[(String, @brep.Curve)]) -> Array[V3] {
  let ring = []
  for (_, curve) in w {
    ring.append(plot_curve(curve))
  }
  ring
}

///|
fn extrude_cell(cell : @brep.Cell, tag : String, h : Double) -> Json {
  let outer : Json = ["Feature", tag, ["Extrude", Json(cell.loops[0]), Json(h)]]
  if cell.loops.length() == 1 {
    return outer
  }
  let holes : Array[Json] = []
  for i in 1..<cell.loops.length() {
    let w = cell.loops[i]
    let ids = w.map(item => item.0)
    ids.sort()
    holes.push(["Feature", tag + "." + ids[0], ["Extrude", Json(w), Json(h)]])
  }
  ["Cut", outer, Json(holes)]
}

///|
fn SectionCompiler::region_profile(
  self : SectionCompiler,
  s : Section,
  d : Drawing,
) -> LinkedSection raise {
  guard s.form is Prism(_, 0) &&
    s.system is None &&
    s.offset == 0 &&
    s.nodes.all(p => p == knot(p.id, p.u, p.v)) else {
    fail("Region sketches require absolute points and straight extrusion")
  }
  let view = match self.sketches.get(s.id) {
    Some(old) if old.input == s.nodes && old.plan == d.plan => old
    _ => {
      self.sketches.remove(s.id)
      let layout = d.plan.solve(sketch_input(s.nodes))
      let cells = layout.cells()
      let view : SketchView = {
        input: s.nodes.copy(),
        plan: d.copy().plan,
        layout,
        cells,
      }
      self.sketches[s.id] = view
      view
    }
  }
  view.profile(s.id, d.selected)
}

///|
fn SketchView::profile(
  view : SketchView,
  id : Int32,
  selected : Array[String],
) -> LinkedSection raise {
  let pieces = @brep.material(view.cells, selected)
  let tag = "g" + id.to_string()
  let layout = view.layout
  {
    ring: plot_wire(pieces[0].loops[0]),
    voids: pieces[0].loops[1:].to_owned().map(plot_wire),
    solution: {
      points: layout.points.map(local_vec),
      freedom: layout.freedom,
      redundant: layout.redundant,
    },
    trims: [],
    solid: h => {
      if pieces.length() == 1 {
        extrude_cell(pieces[0], tag, h)
      } else {
        let solids = pieces.map(c => {
          let ids = c.loops[0].map(item => item.0)
          ids.sort()
          extrude_cell(c, tag + "." + ids[0], h)
        })
        ["Join", Json(solids)]
      }
    },
  }
}
