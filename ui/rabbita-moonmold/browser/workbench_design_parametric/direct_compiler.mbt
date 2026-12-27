///|
fn direct_layer(id : Int32, anchor : String, op : @brep.Edit) -> Section {
  { ..new_section(id, Modify), anchor, nodes: [], cursor: 1, form: Direct(op), }
}

///|
// A face edit consumes the whole earlier boundary, including cuts. Its
// frame belongs to that prefix. The output is already in part coordinates.
fn SectionCompiler::edit_face(
  session : SectionCompiler,
  id : String,
  s : Section,
  op : @brep.Edit,
  prefix : Json?,
  r : Resolved,
) -> SectionValue raise {
  guard prefix is Some(base) &&
    { ..s, suggestion: None, } == direct_layer(s.id, s.anchor, op) else {
    fail("Invalid face edit")
  }
  let key = support(s.anchor)
  if s.suggestion is Some(note) {
    guard note.model == "qwen3:4b-instruct" &&
      !face_request(note.request).is_empty() &&
      note.request.length() <= 1500 &&
      face_instruction(note.step, key.role, op) == op else {
      fail("Invalid face suggestion")
    }
  }
  guard key.reference.kind == op.target_kind() && key.reference.occurrence == id else {
    fail("Choose a local face")
  }
  let inputs = [Peer::{ shape: base, pose: r.pose, }]
  if session.values.get(s.id) is Some(hit) &&
    hit.source == s &&
    hit.inputs == inputs {
    return hit
  }
  let tag = "g" + s.id.to_string()
  let (local_face, change) = op.for_part(key.reference)
  let shape : Json = ["Direct", tag, Json(local_face), Json(change), base]
  let body = @scene.boundary(shape)
  let datums = []
  if !(op is (Heal | Merge(_) | Divide(_, _) | Slice(_, _))) &&
    key.reference.kind is Face &&
    (try {
      ignore(body.locate(id, key.reference))
      true
    } catch {
      _ => false
    }) {
    let d = body.datum(id, key.reference)
    let f = d.frame
    datums.push(MountPoint::{
      key: tag,
      label: tag + l(" · edited face", " · 已编辑面"),
      frame: {
        origin: local_vec(f.origin),
        x: local_vec(f.x),
        y: local_vec(f.y),
        z: local_vec(f.z),
      },
    })
  }
  session.lowered += 1
  {
    inputs,
    handles: [],
    edited: Some(body),
    sketch: None,
    source: s.freeze(),
    shape,
    frame: r.pose,
    datums,
    voids: [],
    ring: [],
    upper: [],
    extent: None,
    dimensions: [],
    solution: { points: [], freedom: 0, redundant: [], },
    trims: [],
  }
}
