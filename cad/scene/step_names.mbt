///|
priv struct Trail {
  key : String
  part : String
  steps : Array[(String, ProductSlot)]
}

///|
fn ProductTree::trails(tree : ProductTree) -> Array[Trail] raise {
  ignore(tree.expand())
  let defs = Map([])
  for p in tree.definitions {
    defs[p.id] = p
  }
  let result = []
  fn visit(id : String, path : Array[(String, ProductSlot)]) -> Unit {
    let p = defs[id]
    for o in p.parts {
      result.push(Trail::{ key: id, part: o.id, steps: path, })
    }
    for slot in p.slots {
      visit(slot.child, path + [(id, slot)])
    }
  }
  visit(tree.root, [])
  result
}

///|
/// Reattach a source naming table after foreign STEP translation. Match
/// the sharing graph and relative transforms along each measured path.
/// The recovered geometry and all placements come from the return file.
pub fn recover_names(
  source : Json,
  returned : Json,
  indices : Array[Int32],
) -> Json raise {
  let original = decode_tree(source.stringify())
  let edited = decode_tree(returned.stringify())
  let left = original.trails()
  let right = edited.trails()
  guard left.length() == right.length() && indices.length() == right.length() else {
    fail("Occurrence count changed")
  }
  let definitions = Map([])
  let items = Map([])
  let inverse = Map([])
  let reverse_items = Map([])
  let used = Map([])
  fn bind(a : String, b : String, x : String, y : String) -> Unit raise {
    guard definitions.get(a).unwrap_or(b) == b &&
      inverse.get(b).unwrap_or(a) == a &&
      items.get((a, x)).unwrap_or(y) == y &&
      reverse_items.get((b, y)).unwrap_or(x) == x else {
      fail("Changed sharing or membership")
    }
    definitions[a] = b
    inverse[b] = a
    items[(a, x)] = y
    reverse_items[(b, y)] = x
  }
  for i, path in right {
    let j = indices[i]
    guard !used.contains(j) &&
      left.get(j) is Some(prior) &&
      prior.steps.length() == path.steps.length() else {
      fail("Changed product path")
    }
    used[j] = true
    bind(path.key, prior.key, path.part, prior.part)
    for k, (id, slot) in path.steps {
      let (name, target) = prior.steps[k]
      let a = slot.pose
      let b = target.pose
      guard a.origin.sub(b.origin).length() <= 1.0e-6 &&
        a.x.sub(b.x).length() <= 1.0e-8 &&
        a.z.sub(b.z).length() <= 1.0e-8 else {
        fail("Changed relative transform")
      }
      bind(id, name, slot.id, target.id)
    }
  }
  let tree : ProductTree = {
    ..edited,
    root: definitions[edited.root],
    definitions: edited.definitions.map(p => {
      let slots = p.slots.map(a => {
        ..a,
        id: items[(p.id, a.id)],
        child: definitions[a.child],
      })
      let parts = p.parts.map(a => { ..a, id: items[(p.id, a.id)], })
      { id: definitions[p.id], slots, parts, }
    }),
  }
  ignore(tree.expand())
  Json(tree)
}
