///|
// An edge is the meeting of two producers. A vertex is the meeting of
// the faces in its link. A face can inherit several names after a merge.
// Numeric slots are valid only inside one evaluated Body.
#derive(Eq, Hash, ToJson, FromJson)
pub(all) enum Kind {
  Face
  Edge
  Vertex
}

///|
#derive(Eq, Hash, ToJson, FromJson)
pub struct Reference {
  occurrence : String
  kind : Kind
  owners : Array[Array[String]]
  seams : Array[String]
  witness : Witness?
}

///|
#derive(ToJson)
pub struct Catalog {
  faces : Array[Reference]
  edges : Array[Reference]
  vertices : Array[Reference]
}

///|
// Opposite periodic trims share a face pair. Use the generating axis
// and the positive use of the first named face. Rotation, edge storage
// order and sampling density cannot change the resulting signature.
fn Body::seam(b : Body, edge : Edge) -> String? {
  guard edge.faces is [i, j] else { return None }
  let a = b.faces[i]
  let c = b.faces[j]
  let left = a.sources.join("|")
  let right = c.sources.join("|")
  guard left != right else { return None }
  let first = left.compare(right) < 0
  let key = if first { left } else { right }
  let (f, g) = match (a.surface, c.surface) {
    (Cylinder(f, r), Cylinder(g, s)) if (r - s).abs() <= EPS => (f, g)
    (Cone(f, r, k), Cone(g, s, l)) if (r - s).abs() <= EPS && k == l => (f, g)
    (Sphere(f, _), Sphere(g, _)) | (Torus(f, _, _), Torus(g, _, _)) => (f, g)
    _ => return None
  }
  guard near(f.z, g.z) && f.origin.sub(g.origin).cross(f.z).length() <= EPS else {
    return None
  }
  let (role, positive) = match edge.curve {
    Line(p, q) => {
      let dz = q.sub(p).dot(f.z)
      guard dz.abs() > EPS else { return None }
      ("axial", first == (dz > 0))
    }
    Arc(_, x, y, _) if a.surface is (Sphere(_, _) | Torus(_, _, _)) => {
      let n = x.cross(y).unit()
      if n.dot(f.z).abs() > 0.5 {
        ("parallel", first == (n.dot(f.z) > 0))
      } else {
        // Adjacent half turns meet at the zero and pi meridians.
        let frame = if first { f } else { g }
        ("meridian", edge.curve.at(0.5).sub(frame.origin).dot(frame.x) > 0)
      }
    }
    _ => return None
  }
  Some(key + ":" + role + (if positive { "+" } else { "-" }))
}

///|
pub fn Body::catalog(b : Body, occurrence : String) -> Catalog {
  fn reference(
    kind : Kind,
    indices : Array[Int32],
    seams : Array[String],
  ) -> Reference {
    let owners = indices.map(i => b.faces[i].sources)
    owners.sort_by((a, b) => a.join("|").compare(b.join("|")))
    { kind, occurrence, owners, seams, witness: None, }
  }
  let faces = b.faces.mapi((i, _) => reference(Face, [i], []))
  let joined = Array::makei(b.vertices.length(), _ => [])
  let seams = Array::makei(b.vertices.length(), _ => [])
  let edges = b.edges.map(e => {
    let forward = b.seam(e)
    for v in [e.start, e.end] {
      if forward is Some(direction) {
        seams[v].push(direction)
      }
      for f in e.faces {
        if !joined[v].contains(f) {
          joined[v].push(f)
        }
      }
    }
    reference(
      Edge,
      e.faces,
      match forward {
        Some(k) => [k]
        None => []
      },
    )
  })
  let vertices = joined.mapi((i, ids) => {
    seams[i].sort()
    reference(Vertex, ids, seams[i])
  })
  // A later cut can leave several pieces of the same oriented seam.
  // End the name at the two incident producer sets, in either traversal
  // direction. Equal endpoints still require an explicit rebind.
  let groups : Map[String, Array[Int32]] = Map([])
  for i, key in edges {
    if key.seams.is_empty() {
      continue
    }
    let name = key.seams[0]
    if groups.get(name) is Some(row) {
      row.push(i)
    } else {
      groups[name] = [i]
    }
  }
  for _, row in groups {
    if row.length() < 2 {
      continue
    }
    for i in row {
      let edge = b.edges[i]
      let labels = [edge.start, edge.end].map(j => {
        Json(vertices[j].owners).stringify()
      })
      labels.sort()
      edges[i] = { ..edges[i], seams: edges[i].seams + labels, }
    }
  }
  { faces, edges, vertices, }
}

///|
fn Reference::related(a : Reference, b : Reference) -> Bool {
  if a.kind != b.kind ||
    a.occurrence != b.occurrence ||
    a.seams != b.seams ||
    a.owners.is_empty() ||
    a.owners.length() != b.owners.length() {
    return false
  }
  fn covered(x : Reference, y : Reference) -> Bool {
    x.owners.all(row => {
      y.owners.any(other => {
        row.any(k => {
          other.any(t => {
            k == t || k.has_prefix(t + "#") || t.has_prefix(k + "#")
          })
        })
      })
    })
  }
  covered(a, b) && covered(b, a)
}

///|
fn Catalog::entries(c : Catalog, kind : Kind) -> Array[Reference] {
  match kind {
    Face => c.faces
    Edge => c.edges
    Vertex => c.vertices
  }
}

///|
fn Catalog::matches(c : Catalog, key : Reference) -> Array[Int32] {
  let matches = []
  for i, r in c.entries(key.kind) {
    if key.related(r) {
      matches.push(i)
    }
  }
  matches
}

///|
/// Resolve only an unambiguous persistent name. A merged support may
/// require a different engineering choice, even with one spatial match.
pub fn Catalog::resolve(c : Catalog, key : Reference) -> Int32 raise {
  guard key.stable() else {
    fail("Anonymous operand. Assign a producer before binding")
  }
  match c.matches(key) {
    [] => fail("Deleted or missing topology reference")
    [i] if key.witness is None && key == c.entries(key.kind)[i] => i
    [_] => fail("Changed or merged topology reference. Rebind explicitly")
    _ => fail("Split or ambiguous topology reference. Rebind explicitly")
  }
}

///|
fn Reference::stable(key : Reference) -> Bool {
  key.owners.all(row => {
    row.all(k => !k.has_prefix("~tool/") && !k.has_prefix("~member/"))
  })
}

///|
#derive(Eq, ToJson, Debug)
pub(all) enum Change {
  Preserved
  Modified
  Generated
  Deleted
  Split
  Merged
  Ambiguous
}

///|
#derive(ToJson)
pub struct Evolution {
  change : Change
  reference : Reference
  before : Array[Int32]
  after : Array[Int32]
}

///|
fn Body::same_entity(
  a : Body,
  b : Body,
  kind : Kind,
  i : Int32,
  j : Int32,
) -> Bool {
  fn equivalent(x : Curve, y : Curve) -> Bool {
    x.same(y) || x.same(y.reverse())
  }
  match kind {
    Vertex => near(a.vertices[i], b.vertices[j])
    Edge => equivalent(a.edges[i].curve, b.edges[j].curve)
    Face => {
      let f = a.faces[i]
      let g = b.faces[j]
      f.surface == g.surface &&
      f.positive == g.positive &&
      f.loops.length() == g.loops.length() &&
      f.loops.all(w => {
        g.loops.any(t => {
          w.length() == t.length() &&
          w.all(e => t.any(h => a.trim(e).same(b.trim(h))))
        })
      })
    }
  }
}

///|
/// Compare independent cold evaluations, without a pointer to the old SSA
/// graph. Preserve all descendants for split and merge diagnostics.
pub fn Body::history(
  a : Body,
  b : Body,
  occurrence : String,
) -> Array[Evolution] {
  let old = a.catalog(occurrence)
  let next = b.catalog(occurrence)
  let events = []
  for kind in [Face, Edge, Vertex] {
    let seen : Map[Int32, Bool] = Map([])
    let previous = old.entries(kind)
    let current = next.entries(kind)
    for i, key in previous {
      if seen.contains(i) {
        continue
      }
      // Group the connected component in the bipartite provenance graph.
      // A merge followed by a split may involve several old and new faces.
      let before = [i]
      let after = []
      seen[i] = true
      let mut at = 0
      while at < before.length() {
        for j in next.matches(previous[before[at]]) {
          if after.contains(j) {
            continue
          }
          after.push(j)
          for k in old.matches(current[j]) {
            if !seen.contains(k) {
              seen[k] = true
              before.push(k)
            }
          }
        }
        at += 1
      }
      let change = match (before, after) {
        _ if !key.stable() => Ambiguous
        (_, []) => Deleted
        ([p], [q]) if key == current[q] =>
          if a.same_entity(b, kind, p, q) {
            Preserved
          } else {
            Modified
          }
        ([_], [_]) =>
          if key.owners.flatten().length() <
            current[after[0]].owners.flatten().length() {
            Merged
          } else if key.owners.flatten().length() >
            current[after[0]].owners.flatten().length() {
            Split
          } else {
            Ambiguous
          }
        ([_], _) => Split
        (_, [_]) => Merged
        _ => Ambiguous
      }
      events.push(Evolution::{ reference: key, change, before, after, })
    }
    for j, key in current {
      if old.matches(key).is_empty() {
        events.push({
          reference: key,
          change: Generated,
          before: [],
          after: [j],
        })
      }
    }
  }
  events
}

///|
/// Apply the producer scope after common subexpression elimination.
/// Repeated instances share geometry, never occurrence identity.
pub fn Part::scope(part : Part, id : String) -> Part {
  fn names(keys : Array[String]) -> Array[String] {
    keys.map(k => {
      if k.has_prefix("~/") {
        id + k[1:].to_owned()
      } else if k.has_prefix("step/") && !id.has_prefix("~") {
        // An explicitly named imported solid has a local STEP entity table.
        // Anonymous Boolean operands must keep their original import names.
        id + "/" + k
      } else {
        k
      }
    })
  }
  fn rename(s : Side) -> Side {
    { ..s, sources: names(s.sources), }
  }
  match part.form {
    Layers(stack) => {
      let levels = stack.levels.map(l => {
        let caps = l.caps.map(c => {
          ..c,
          sides: c.sides.map(rename),
          sources: names(c.sources),
        })
        { ..l, above: l.above.map(rename), caps, }
      })
      { form: Layers({ ..stack, levels, }), }
    }
    Boundary(b) | Finished(b, _, _) | Applied(b, _, _, _, _) => {
      let faces = b.faces.map(f => { ..f, sources: names(f.sources), })
      { form: Boundary({ ..b, faces, }), }
    }
  }
}
