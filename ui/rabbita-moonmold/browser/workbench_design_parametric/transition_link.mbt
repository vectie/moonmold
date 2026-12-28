///|
// A named sheet wall also records the oriented interval. Older picks and
// faces without a persistent UV chart keep the original incidence check.
#derive(Eq, FromJson, ToJson)
priv struct LiveTrim {
  face : @brep.Reference
  edge : @brep.Reference?
  edge_count : Int32
  path : @brep.TrimPath?
}

///|
priv struct LiveFace {
  input : Peer
  body : @brep.Body
  source : @brep.TrimSource
}

///|
fn ShapeOp::trim_links(op : ShapeOp) -> Array[LiveTrim] {
  guard op is Transition(spec) else { return [] }
  let links = []
  for p in [spec.first, spec.last] {
    if p.live is Some(link) {
      links.push(link)
    }
  }
  links
}

///|
fn SectionCompiler::trim_input(
  self : SectionCompiler,
  face : @brep.Reference,
  frame : Pose,
) -> Peer raise {
  let id = face.occurrence
  guard face.kind is Face && self.peers.get(id) is Some(peer) else {
    fail(l("Missing parent face · ", "缺少父曲面 · ") + id)
  }
  { ..peer, pose: frame.inverse().compose(peer.pose), }
}

///|
fn SectionCompiler::trim_face(
  self : SectionCompiler,
  face : @brep.Reference,
  frame : Pose,
) -> LiveFace raise {
  let input = self.trim_input(face, frame)
  if self.trim_faces.get(face) is Some(old) && old.input == input {
    return old
  }
  let (body, source) = @scene.trim_source(
    input.shape,
    face,
    input.pose.native_frame(),
  )
  let hit = LiveFace::{ input, body, source, }
  self.trim_faces[face] = hit
  hit
}

///|
fn LiveFace::edge_key(
  hit : LiveFace,
  face : @brep.Reference,
  name : String,
  index : Int32,
) -> LiveTrim raise {
  let src = hit.source
  guard src.loops.search_by(w => w.name == name) is Some(i) &&
    src.slots[i].get(index) is Some(slot) else {
    fail("Choose an edge of this face")
  }
  let key = hit.body.bind(face.occurrence, Edge, slot)
  guard src.select(slot) == (name, index) else { fail("Ambiguous edge") }
  let path = if named_wall(face, key, name, index) {
    Some(src.track(name, index))
  } else {
    None
  }
  { face, edge: Some(key), edge_count: src.slots[i].length(), path, }
}

///|
// A planar face's square chart can move as its bounds change. Only
// sheet skins provide persistent, producer-owned loop coordinates.
fn named_wall(
  face : @brep.Reference,
  key : @brep.Reference,
  name : String,
  index : Int32,
) -> Bool {
  guard !name.is_empty() &&
    face.owners is [[f]] &&
    (f.has_suffix("/source") || f.has_suffix("/offset")) else {
    return false
  }
  let wall = f[:f.length() - 7].to_owned() +
    "/loop/" +
    name +
    "/" +
    index.to_string()
  key.owners.length() == 2 &&
  key.owners.contains([f]) &&
  key.owners.contains([wall])
}

///|
priv struct LinkedInterval {
  sheet : @brep.Sheet
  name : String
  edge : Int32
  first : Int32
  recovered : Bool
}

///|
fn LiveFace::follow(hit : LiveFace, link : LiveTrim) -> LinkedInterval raise {
  guard link.edge is Some(key) &&
    key.kind is Edge &&
    key.occurrence == link.face.occurrence else {
    fail("Pick a trim edge")
  }
  if link.path is Some(path) {
    guard named_wall(link.face, key, path.name, path.edge) &&
      link.edge_count == path.corners.length() else {
      fail("Check the trim owner")
    }
    let route = hit.source.follow(path)
    guard hit.source.loops.search_by(w => w.name == path.name) is Some(i) else {
      fail("Missing trim")
    }
    let row = hit.source.slots[i]
    let catalog = hit.body.catalog(key.occurrence)
    for j in route.physical {
      let edge = catalog.edges[row[j]]
      guard named_wall(link.face, edge, path.name, j) &&
        hit.source.select(row[j]) == (path.name, j) else {
        fail("The trim changed owner")
      }
    }
    return {
      sheet: route.sheet,
      name: path.name,
      edge: route.edge,
      first: row[route.physical[0]],
      recovered: route.repartitioned ||
      route.edge != path.edge ||
      row.length() != link.edge_count,
    }
  }
  guard link.wire_size(hit.body, key) == link.edge_count else {
    fail("The loop changed. Pick the edge again")
  }
  let (first, recovered) = hit.body.binding(key.occurrence, key)
  let (name, edge) = hit.source.select(first)
  { sheet: hit.source.sheet, name, edge, first, recovered, }
}

///|
fn LiveTrim::wire_size(
  link : LiveTrim,
  b : @brep.Body,
  edge : @brep.Reference,
) -> Int32 raise {
  let id = link.face.occurrence
  guard edge.occurrence == id && edge.kind is Edge && link.face.kind is Face else {
    fail("Choose an edge on the supporting face")
  }
  let face = b.faces[b.binding(id, link.face).0]
  let slot = b.binding(id, edge).0
  guard face.loops.filter(w => w.any(u => u.edge == slot)) is [wire] else {
    fail("The edge left the selected face")
  }
  wire.length()
}

///|
// Materialize an ordinary open sheet only during lowering. The editor
// can show an unresolved face for re-picking, but it never invents an edge.
fn SectionCompiler::resolve_port(
  self : SectionCompiler,
  p : BridgeEnd,
  frame : Pose,
  preview~ : Bool = false,
) -> BridgeEnd raise {
  guard p.live is Some(link) else { return p }
  guard p.parent is None &&
    p.shift == vec(0, 0, 0) &&
    p.join.edge == -1 &&
    p.join.loop_name.is_empty() else {
    fail("A linked end uses the source placement and edge")
  }
  let hit = self.trim_face(link.face, frame)
  let (sheet, name, index) = try {
    let pick = hit.follow(link)
    (pick.sheet, pick.name, pick.edge)
  } catch {
    err =>
      if preview {
        (hit.source.sheet, "", -1)
      } else {
        fail(link.face.occurrence + " · " + message(err))
      }
  }
  {
    ..p,
    live: None,
    parent: Some(sheet),
    join: { ..p.join, loop_name: name, edge: index, },
  }
}

///|
fn SectionCompiler::resolve_trims(
  self : SectionCompiler,
  op : ShapeOp,
  frame : Pose,
) -> ShapeOp raise {
  guard op is Transition(s) else { return op }
  Transition({
    ..s,
    first: self.resolve_port(s.first, frame),
    last: self.resolve_port(s.last, frame),
  })
}

///|
fn SectionEditor::transition_frame(e : SectionEditor) -> Pose raise {
  let s = e.current()
  let (prefix, points) = e.prefix()
  if s.anchor.has_prefix("topo:") {
    s.placed_on(e.compiler.resolve(e.g.id, s, prefix).pose)
  } else {
    section_frame(s, points)
  }
}

///|
fn SectionEditor::display_port(e : SectionEditor, p : BridgeEnd) -> BridgeEnd {
  if p.live is None {
    return p
  }
  e.compiler.resolve_port(p, e.transition_frame(), preview=true) catch {
    _ => p
  }
}

///|
// The preview may carry an equivalent, resegmented chart for a join.
// Picking and edge numbers always belong to the real current face.
fn SectionEditor::pick_port(
  e : SectionEditor,
  p : BridgeEnd,
  display : BridgeEnd,
) -> BridgeEnd {
  guard p.live is Some(link) else { return display }
  let hit = e.compiler.trim_face(link.face, e.transition_frame()) catch {
    _ => return display
  }
  { ..display, parent: Some(hit.source.sheet), }
}
