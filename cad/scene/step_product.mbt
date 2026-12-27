///|
fn Step::structure(
  s : Step,
  tree : ProductTree,
  context : String,
  view : String,
  root : String,
  root_shape : String,
  geo : String,
) -> Unit raise {
  let defs = Map([])
  let reps = Map([])
  let axes = Map([])
  let origin = @solid.identity()
  let base = s.axis(origin.origin, origin.z, origin.x)
  for p in tree.definitions {
    let (def, shape) = if p.id == tree.root {
      (root, root_shape)
    } else {
      let product = s.add("PRODUCT('\{p.id}','\{p.id}','',(\{context}))")
      let formation = s.add("PRODUCT_DEFINITION_FORMATION('','',\{product})")
      let def = s.add("PRODUCT_DEFINITION('design','',\{formation},\{view})")
      (def, s.add("PRODUCT_DEFINITION_SHAPE('','',\{def})"))
    }
    defs[p.id] = def
    let items = [base]
    if !p.parts.is_empty() {
      let (_, bodies) = exchange_geometry(step_scene(p.parts))
      for i, part in p.parts {
        ignore(bodies[i].properties())
        items.append(s.solids(part.id, bodies[i]))
      }
    }
    for slot in p.slots {
      let pose = slot.pose
      let axis = s.axis(pose.origin, pose.z, pose.x)
      axes[(p.id, slot.id)] = axis
      items.push(axis)
    }
    let kind = if p.parts.is_empty() {
      "SHAPE_REPRESENTATION"
    } else {
      "ADVANCED_BREP_SHAPE_REPRESENTATION"
    }
    let rep = s.add("\{kind}('\{p.id}',(\{items.join(",")}),\{geo})")
    reps[p.id] = rep
    ignore(s.add("SHAPE_DEFINITION_REPRESENTATION(\{shape},\{rep})"))
  }
  for p in tree.definitions {
    for slot in p.slots {
      let to = axes[(p.id, slot.id)]
      let transform = s.add("ITEM_DEFINED_TRANSFORMATION('','',\{base},\{to})")
      let rel = s.add(
        "(REPRESENTATION_RELATIONSHIP('\{slot.id}','',\{reps[slot.child]},\{reps[p.id]}) REPRESENTATION_RELATIONSHIP_WITH_TRANSFORMATION(\{transform}) SHAPE_REPRESENTATION_RELATIONSHIP())",
      )
      let usage = s.add(
        "NEXT_ASSEMBLY_USAGE_OCCURRENCE('\{slot.id}','','',\{defs[p.id]},\{defs[slot.child]},$)",
      )
      let link = s.add("PRODUCT_DEFINITION_SHAPE('Placement','',\{usage})")
      ignore(s.add("CONTEXT_DEPENDENT_SHAPE_REPRESENTATION(\{rel},\{link})"))
    }
  }
}

///|
/// Export shared part definitions and relative placement relationships.
/// The expanded v3 scene remains available alongside the STEP file.
///
/// ```mbt check
/// test {
///   let run : (String, String) -> Unit raise = @scene.export_assembly
///   ignore(run)
/// }
/// ```
pub fn export_assembly(input : String, output : String) -> Unit raise {
  let text = @fs.read_file_to_string(input)
  let tree = decode_tree(text)
  let scene = tree.expand()
  let step = encode_step(scene.objects, [], tree~)
  prepare_directory(output)
  @fs.write_string_to_file(output + "/model.step", step)
  @fs.write_string_to_file(output + "/assembly.json", text)
  @fs.write_string_to_file(
    output + "/model.scene.json",
    Json(scene).stringify(),
  )
}
