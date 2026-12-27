///|
// Keep product definitions local and reusable. An occurrence has a
// placement in its parent, never a copy of the global coordinates.
#derive(ToJson, FromJson)
priv struct ProductSlot {
  id : String
  child : String
  pose : @solid.Frame
}

///|
#derive(ToJson, FromJson)
priv struct Product {
  id : String
  parts : Array[Component]
  slots : Array[ProductSlot]
}

///|
#derive(ToJson, FromJson)
priv struct ProductTree {
  schema : String
  units : String
  root : String
  definitions : Array[Product]
}

///|
priv struct StepGraph {
  products : Map[Int32, Product]
  names : Map[Int32, String]
  owners : Map[Int32, Int32]
  children : Map[Int32, Bool]
}

///|
fn StepGraph::new() -> StepGraph {
  { products: Map([]), names: Map([]), owners: Map([]), children: Map([]), }
}

///|
fn StepGraph::product(g : StepGraph, id : Int32) -> Product {
  if g.products.get(id) is Some(p) {
    return p
  }
  let node : Product = {
    id: g.names.get(id).unwrap_or("rep" + id.to_string()),
    parts: [],
    slots: [],
  }
  g.products[id] = node
  node
}

///|
fn StepGraph::tree(g : StepGraph) -> ProductTree raise {
  let definitions = []
  let roots = []
  for id, p in g.products {
    definitions.push(p)
    if !g.children.contains(id) {
      roots.push(p.id)
    }
  }
  guard !roots.is_empty() else { fail("Missing STEP assembly root") }
  let root = if roots.length() == 1 {
    roots[0]
  } else {
    let slots = roots.map(k => ProductSlot::{
      id: k,
      child: k,
      pose: @solid.identity(),
    })
    definitions.push({ id: "roots", parts: [], slots, })
    "roots"
  }
  { schema: "vectie.moonmold.product-tree.v1", units: "mm", root, definitions, }
}

///|
fn ProductTree::expand(tree : ProductTree) -> Scene raise {
  guard tree.schema == "vectie.moonmold.product-tree.v1" && tree.units == "mm" else {
    fail("Invalid assembly schema or units")
  }
  let products = Map([])
  for p in tree.definitions {
    guard valid_id(p.id) &&
      !products.contains(p.id) &&
      (!p.parts.is_empty() || !p.slots.is_empty()) else {
      fail("Invalid assembly definition")
    }
    let names = Map([])
    for slot in p.slots {
      guard valid_id(slot.id) &&
        !names.contains(slot.id) &&
        @recipe.Shape::Transform(slot.pose, Box(1, 1, 1)).valid() else {
        fail("Invalid assembly slot")
      }
      names[slot.id] = true
    }
    for item in p.parts {
      guard valid_id(item.id) &&
        !names.contains(item.id) &&
        !item.presentation_only else {
        fail("Invalid local assembly part")
      }
      names[item.id] = true
    }
    products[p.id] = p
  }
  let seen = Map([])
  let objects = []
  fn visit(
    key : String,
    pose : @solid.Frame,
    ancestors : Array[String],
    path : String,
  ) -> Unit raise {
    guard products.get(key) is Some(p) &&
      ancestors.length() < 48 &&
      !ancestors.contains(key) else {
      fail("Missing or cyclic assembly definition " + key)
    }
    seen[key] = true
    for item in p.parts {
      guard objects.length() < 128 else {
        fail("Too many assembly occurrences")
      }
      let shape = if pose == @solid.identity() {
        item.shape
      } else {
        Transform(pose, item.shape)
      }
      objects.push({ ..item, id: path + item.id, shape, })
    }
    for slot in p.slots {
      visit(
        slot.child,
        pose.then(slot.pose),
        ancestors + [key],
        path + slot.id + ".",
      )
    }
  }
  visit(tree.root, @solid.identity(), [], "")
  guard products.length() == seen.length() else {
    fail("Unreachable assembly definition")
  }
  decode_scene(Json(step_scene(objects)).stringify())
}

///|
fn decode_tree(text : String) -> ProductTree raise {
  let raw = @json.parse(text, reject_duplicate_keys=true)
  let tree : ProductTree = @json.from_json(raw)
  guard raw == Json(tree) else { fail("Invalid product tree") }
  tree
}

///|
/// Compile an editable tree of shared local parts and placed subassemblies
/// into the same native scene used by the workbench.
///
/// ```mbt check
/// test {
///   let run : (String) -> Json raise = @scene.assembly_scene
///   ignore(run)
/// }
/// ```
pub fn assembly_scene(text : String) -> Json raise {
  Json(decode_tree(text).expand())
}
