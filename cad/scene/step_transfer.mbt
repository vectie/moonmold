///|
/// Resolve a placed product graph before giving the editor its occurrence keys.
/// All operands use mm and radians. Keep source scales separately for reissue.
pub fn read_transfer(text : String) -> (Json, Json?, Double, Double) raise {
  let graph = StepGraph::new()
  let db = read_exchange(text)
  let parts = db.components(graph~)
  let tree = if graph.products.is_empty() { None } else { Some(graph.tree()) }
  let scene = if tree is Some(t) { t.expand() } else { step_scene(parts) }
  let raw = Json(scene)
  ignore(decode_scene(raw.stringify()))
  (raw, tree.map(t => Json(t)), db.scale, db.radians)
}

///|
/// Put world-space edits back in definition coordinates. Shared occurrences
/// must still agree. A conflicting edit must never change its siblings.
fn ProductTree::revise(tree : ProductTree, scene : Scene) -> ProductTree raise {
  let previous = tree.expand()
  let current = Map([])
  for item in scene.objects {
    if !item.presentation_only {
      current[item.id] = item
    }
  }
  guard current.length() == previous.objects.length() else {
    fail(
      "Assembly membership changed. Rebuild the product tree before reissue.",
    )
  }
  let defs = Map([])
  for p in tree.definitions {
    defs[p.id] = p
  }
  let shapes = Map([])
  let mut visited = 0
  fn place(key : String, path : String, pose : @solid.Frame) -> Unit raise {
    let p = defs[key]
    for item in p.parts {
      let id = path + item.id
      guard current.get(id) is Some(edited) else {
        fail("Missing occurrence " + id)
      }
      let old = previous.objects[visited]
      visited += 1
      let next = if Json(old.shape) == Json(edited.shape) {
        item.shape
      } else if pose == @solid.identity() {
        edited.shape
      } else {
        Transform(pose.inverse(), edited.shape)
      }
      let k = (key, item.id)
      if shapes.get(k) is Some(other) && Json(other) != Json(next) {
        fail("Shared definition " + key + " has divergent occurrences")
      }
      shapes[k] = next
    }
    for slot in p.slots {
      place(slot.child, path + slot.id + ".", pose.then(slot.pose))
    }
  }
  place(tree.root, "", @solid.identity())
  let definitions = tree.definitions.map(p => {
    let parts = p.parts.map(item => { ..item, shape: shapes[(p.id, item.id)], })
    { ..p, parts, }
  })
  { ..tree, definitions, }
}

///|
/// Export either a native scene or a solved set of relative occurrences.
/// The caller supplies poses for unplaced engineering operands only.
pub fn transfer_tree(
  source : Json,
  placements : Map[String, @solid.Frame],
) -> Json raise {
  let scene = decode_scene(source.stringify())
  let slots = []
  let definitions = []
  for i, item in scene.objects {
    if item.presentation_only {
      continue
    }
    let id = "component-" + (i + 1).to_string()
    let pose = placements.get(item.id).unwrap_or(@solid.identity())
    slots.push(ProductSlot::{ id: item.id, child: id, pose, })
    definitions.push(Product::{
      id,
      parts: [{ ..item, id: "body", }],
      slots: [],
    })
  }
  definitions.push({ id: "assembly", slots, parts: [], })
  let tree : ProductTree = {
    schema: "vectie.moonmold.product-tree.v1",
    units: "mm",
    root: "assembly",
    definitions,
  }
  ignore(tree.expand())
  Json(tree)
}

///|
/// The caller may supply the current occurrence scene to reissue a tree.
pub fn write_transfer(
  source : Json,
  structure : Json?,
  length_unit : Double,
  angle_unit : Double,
) -> String raise {
  let scene = decode_scene(source.stringify())
  if structure is Some(input) {
    let tree = decode_tree(input.stringify())
    let result = tree.revise(scene)
    let operands = result.expand()
    encode_step(operands.objects, [], tree=result, length_unit~, angle_unit~)
  } else {
    let (items, solids) = exchange_geometry(scene)
    for body in solids {
      ignore(body.properties())
    }
    encode_step(items, solids, length_unit~, angle_unit~)
  }
}
