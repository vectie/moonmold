///|
// An edge is the meeting of two producers. A vertex is the meeting of
// the faces in its link. A face can inherit several names after a merge.
// Numeric slots are valid only inside one evaluated Body.
#derive(Eq, ToJson, FromJson)
pub(all) enum Kind {
  Face
  Edge
  Vertex
}

///|
#derive(Eq, ToJson, FromJson)
pub struct Reference {
  occurrence : String
  kind : Kind
  owners : Array[Array[String]]
}

///|
#derive(ToJson)
pub struct Catalog {
  faces : Array[Reference]
  edges : Array[Reference]
  vertices : Array[Reference]
}

///|
pub fn Body::catalog(b : Body, occurrence : String) -> Catalog {
  fn reference(kind : Kind, indices : Array[Int32]) -> Reference {
    let owners = indices.map(i => b.faces[i].sources)
    owners.sort_by((a, b) => a.join("|").compare(b.join("|")))
    { kind, occurrence, owners, }
  }
  let faces = b.faces.mapi((i, _) => reference(Face, [i]))
  let joined = Array::makei(b.vertices.length(), _ => [])
  let edges = b.edges.map(e => {
    for v in [e.start, e.end] {
      for f in e.faces {
        if !joined[v].contains(f) {
          joined[v].push(f)
        }
      }
    }
    reference(Edge, e.faces)
  })
  let vertices = joined.map(ids => reference(Vertex, ids))
  { faces, edges, vertices, }
}

///|
fn Reference::related(a : Reference, b : Reference) -> Bool {
  if a.kind != b.kind ||
    a.occurrence != b.occurrence ||
    a.owners.is_empty() ||
    a.owners.length() != b.owners.length() {
    return false
  }
  fn covered(x : Reference, y : Reference) -> Bool {
    x.owners.all(row => y.owners.any(other => row.any(k => other.contains(k))))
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
    [i] if key == c.entries(key.kind)[i] => i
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
    keys.map(k => if k.has_prefix("~/") { id + k[1:].to_owned() } else { k })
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
    Boundary(b) => {
      let faces = b.faces.map(f => { ..f, sources: names(f.sources), })
      { form: Boundary({ ..b, faces, }), }
    }
  }
}
