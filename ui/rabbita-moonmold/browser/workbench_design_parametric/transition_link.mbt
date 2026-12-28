///|
// Only these two persistent references enter the journal. The edge is
// absent while the user is picking a new support in the editor.
#derive(Eq, FromJson, ToJson)
priv struct LiveTrim {
  face : @brep.Reference
  edge : @brep.Reference?
  edge_count : Int32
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
  { face, edge: Some(key), edge_count: src.slots[i].length(), }
}

///|
// Sheet walls can carry an ordinal inside a named opening. Splitting a
// segment reuses some ordinals. Require a re-pick on a changed wire.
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
  let (name, index) = try {
    guard link.edge is Some(edge) &&
      edge.kind is Edge &&
      edge.occurrence == link.face.occurrence else {
      fail("Pick a trim edge")
    }
    guard link.wire_size(hit.body, edge) == link.edge_count else {
      fail("The loop changed. Pick the edge again")
    }
    hit.source.select(hit.body.binding(link.face.occurrence, edge).0)
  } catch {
    err =>
      if preview {
        ("", -1)
      } else {
        fail(link.face.occurrence + " · " + message(err))
      }
  }
  {
    ..p,
    live: None,
    parent: Some(hit.source.sheet),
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
