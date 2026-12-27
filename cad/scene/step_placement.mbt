///|
// Expand child representations along their parent paths. Several assembly
// slots may share the same definition. Only the occurrence carries a pose.
fn Exchange::placements(db : Exchange) -> Map[Int32, Array[@solid.Frame]] raise {
  let parents : Map[Int32, Array[(Int32, @solid.Frame)]] = Map([])
  let definitions : Map[Int32, Int32] = Map([])
  for id, parts in db.rows {
    for (kind, fields) in parts {
      match kind {
        "ADVANCED_BREP_SHAPE_REPRESENTATION"
        | "FACETED_BREP_SHAPE_REPRESENTATION"
        | "SHAPE_REPRESENTATION" => {
          guard fields is [_, Group(items), _] else {
            fail("Invalid STEP shape representation")
          }
          for item in items {
            let index = item.id()
            if db.rows.get(index) is Some([(name, _)]) &&
              name
              is ("MANIFOLD_SOLID_BREP" | "FACETED_BREP" | "BREP_WITH_VOIDS") {
              guard !definitions.contains(index) else {
                fail("Ambiguous STEP placement")
              }
              definitions[index] = id
            }
          }
        }
        "REPRESENTATION_RELATIONSHIP_WITH_TRANSFORMATION" => {
          guard fields is [t] &&
            parts.search_by(row => row.0 == "REPRESENTATION_RELATIONSHIP")
            is Some(i) &&
            parts[i].1 is [_, _, Ref(child), Ref(parent)] &&
            db.args(t, "ITEM_DEFINED_TRANSFORMATION") is [_, _, from, to] &&
            db.rows.contains(child) &&
            db.rows.contains(parent) else {
            fail("Unsupported STEP placement")
          }
          let pose = db.frame(to).then(db.frame(from).inverse())
          let links = parents.get(child).unwrap_or([])
          links.push((parent, pose))
          parents[child] = links
        }
        _ => ()
      }
    }
  }
  let placed = Map([])
  if parents.is_empty() {
    return placed
  }
  let used = Map([])
  let mut count = 0
  for solid, rep in definitions {
    let frames = []
    fn expand(
      node : Int32,
      placement : @solid.Frame,
      depth : Int32,
    ) -> Unit raise {
      guard depth <= 48 else { fail("Cyclic or excessive STEP assembly") }
      if parents.get(node) is Some(links) {
        used[node] = true
        for (parent, pose) in links {
          expand(parent, pose.then(placement), depth + 1)
        }
      } else {
        count += 1
        guard count <= 128 else { fail("Too many STEP occurrences") }
        frames.push(placement)
      }
    }
    expand(rep, @solid.identity(), 0)
    placed[solid] = frames
  }
  guard used.length() == parents.length() else {
    fail("Unresolved STEP assembly placement")
  }
  placed
}
