///|
priv struct Board {
  mut tool : Int32
  mut entity : Int32
  mut tab : Int32
  mut relation : Int32
  pending : Array[V3]
  undo : Array[Section]
}

///|
fn Board::new() -> Board {
  { tool: 0, entity: 0, tab: 0, relation: 0, pending: [], undo: [], }
}

///|
fn SectionEditor::change_drawing(e : SectionEditor, s : Section) -> Unit {
  e.board.undo.push(e.current().freeze())
  e.g.layers[e.index] = s
  e.active = e.active.min(s.nodes.length() - 1).max(0)
  e.board.pending.clear()
  e.render()
}

///|
fn SectionEditor::revise_plan(
  e : SectionEditor,
  p : @sketch.Plan,
  redraw~ : Bool = true,
) -> Unit {
  let s = e.current()
  guard s.drawing is Some(d) else { return }
  let next = { ..s, drawing: Some({ ..d, plan: p, }), }
  if redraw {
    e.change_drawing(next)
  } else {
    e.update(next)
  }
}

///|
fn entity(id : Int32, shape : @sketch.Shape) -> @sketch.Entity {
  { id, shape, construction: false, }
}

///|
// The example is ordinary editable geometry. No dedicated link operation
// or precomputed tangency coordinates enter the journal.
fn link_sketch(s : Section) -> Section raise {
  let k = s.cursor
  let nodes = [
    knot(k, 0, 0),
    knot(k + 1, 80, 0),
    knot(k + 2, -20, 15),
    knot(k + 3, 140, 10),
    knot(k + 4, -20, -15),
    knot(k + 5, 140, -10),
  ]
  let rules : Array[@sketch.Rule] = [
    { kind: Distance, a: k, b: k + 1, axis: 0, value: 80, },
  ]
  for (a, kind) in [(3, @sketch.Kind::TangentRight), (4, TangentLeft)] {
    for b in [1, 2] {
      rules.push({ kind, a, b, axis: 0, value: 0, })
    }
  }
  let plan : @sketch.Plan = {
    next: 8,
    entities: [
      entity(1, Circle(k, 15)),
      entity(2, Circle(k + 1, 10)),
      entity(3, Line(k + 2, k + 3)),
      entity(4, Line(k + 4, k + 5)),
      entity(5, Circle(k, 5)),
      entity(6, Circle(k + 1, 4)),
      { ..entity(7, Line(k, k + 1)), construction: true, },
    ],
    free: [X(k + 1), Y(k + 2), Y(k + 3), Y(k + 4), Y(k + 5)],
    rules,
  }
  let cells = plan.solve(sketch_input(nodes)).cells()
  let selected = cells
    .filter(c => {
      !c.contains(@solid.v(0, 0, 0)) && !c.contains(@solid.v(80, 0, 0))
    })
    .map(c => c.key)
  {
    ..s,
    nodes,
    cursor: k + 6,
    drawing: Some({ plan, selected, }),
    form: Prism(6, 0),
  }
}

///|
fn blank_sketch(s : Section) -> Section {
  {
    ..s,
    nodes: [],
    drawing: Some({
      plan: { next: 1, entities: [], rules: [], free: [], },
      selected: [],
    }),
  }
}

///|
fn convert_path(s : Section) -> Section raise {
  let q = resolve_knots(s.nodes)
  let nodes = q.mapi((i, p) => knot(s.nodes[i].id, p.x, p.y))
  let mut cursor = s.cursor
  let entities = s.nodes.mapi((i, p) => {
    let j = (i + 1) % s.nodes.length()
    let end = s.nodes[j].id
    let shape : @sketch.Shape = match p.edge {
      Line => Line(p.id, end)
      Arc(n) => Arc(p.id, end, n)
      Cubic(a, b, c, d) => {
        nodes.push(knot(cursor, q[i].x + a, q[i].y + b))
        nodes.push(knot(cursor + 1, q[j].x + c, q[j].y + d))
        cursor += 2
        Cubic(p.id, cursor - 2, cursor - 1, end)
      }
    }
    entity(i + 1, shape)
  })
  let plan : @sketch.Plan = {
    entities,
    next: entities.length() + 1,
    free: [],
    rules: [],
  }
  let cells = plan.solve(sketch_input(nodes)).cells()
  {
    ..s,
    nodes,
    cursor,
    drawing: Some({ plan, selected: if cells is [c] { [c.key] } else { [] }, }),
  }
}

///|
fn SectionEditor::start_sketch(e : SectionEditor, mode : Int32) -> Unit {
  let s = e.current()
  let next = try {
    match mode {
      0 => blank_sketch(s)
      1 => convert_path(s)
      _ => link_sketch(s)
    }
  } catch {
    err => {
      set(e.status, "textContent", v(message(err)))
      return
    }
  }
  e.board.tool = if mode == 0 { 2 } else { 0 }
  e.board.tab = if mode == 2 { 2 } else { 0 }
  e.board.entity = 0
  e.active = 0
  set(e.fields, "scrollTop", v(0))
  e.change_drawing(next)
}

///|
fn SectionEditor::view_sketch(e : SectionEditor) -> SketchView? {
  let s = e.current()
  if s.drawing is Some(d) &&
    e.compiler.sketches.get(s.id) is Some(view) &&
    view.plan == d.plan {
    Some(view)
  } else {
    None
  }
}

///|
fn SectionEditor::select_cell(e : SectionEditor, cell : @brep.Cell) -> Unit {
  let s = e.current()
  guard s.drawing is Some(d) else { return }
  let selected = if d.selected.contains(cell.key) {
    d.selected.filter(k => k != cell.key)
  } else {
    d.selected + [cell.key]
  }
  e.change_drawing({ ..s, drawing: Some({ ..d, selected, }), })
}

///|
fn SectionEditor::plot_click(e : SectionEditor, x : Double, y : Double) -> Unit {
  let s = e.current()
  guard s.drawing is Some(d) else { return }
  let q = vec((x - e.view.x) / e.view.z, (e.view.y - y) / e.view.z, 0)
  let tool = e.board.tool
  if tool == 0 {
    if e.view_sketch() is Some(view) {
      for c in view.cells {
        if c.contains(q.native_vec()) {
          e.select_cell(c)
          return
        }
      }
    }
    return
  }
  let pending = e.board.pending
  let mut at = vec(
    (q.x * 10 + 0.5).floor() / 10,
    (q.y * 10 + 0.5).floor() / 10,
    0,
  )
  let points = match e.view_sketch() {
    Some(view) => view.layout.points.map(local_vec)
    _ => s.nodes.map(n => vec(n.u, n.v, 0))
  }
  for p in points {
    if q.minus(p).norm() * e.view.z < 10 {
      at = p
      break
    }
  }
  pending.push(at)
  let count = match tool {
    5 => 4
    7 => 1
    _ => 2
  }
  if pending.length() < count {
    e.render()
    return
  }
  let nodes = s.nodes.copy()
  fn add(p : V3) -> Int32 {
    if points.search_by(t => t.minus(p).norm() < 0.000001) is Some(i) {
      return nodes[i].id
    }
    let id = s.cursor + nodes.length() - s.nodes.length()
    nodes.push(knot(id, p.x, p.y))
    id
  }
  let entities = d.plan.entities.copy()
  let a = add(pending[0])
  if tool != 7 {
    let delta = pending[1].minus(pending[0])
    if delta.norm() < 0.001 {
      pending.clear()
      e.render()
      return
    }
    let shape : @sketch.Shape = match tool {
      3 => Circle(a, snap(delta.norm()))
      4 => Arc(a, add(pending[1]), snap(delta.norm() / 4))
      5 => Cubic(a, add(pending[1]), add(pending[2]), add(pending[3]))
      6 => Oval(a, delta.x.abs().max(0.1), delta.y.abs().max(0.1))
      _ => Line(a, add(pending[1]))
    }
    e.board.entity = entities.length()
    entities.push(entity(d.plan.next, shape))
  }
  let plan = {
    ..d.plan,
    entities,
    next: d.plan.next + (if tool == 7 { 0 } else { 1 }),
  }
  e.active = (nodes.length() - 1).max(0)
  e.change_drawing({
    ..s,
    nodes,
    cursor: s.cursor + nodes.length() - s.nodes.length(),
    drawing: Some({ ..d, plan, }),
  })
}
