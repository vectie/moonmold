///|
#derive(FromJson, ToJson)
priv struct GuideLink {
  target : String
  feature : String
  guide : Int32
  edge : @brep.Reference
  start : @brep.Reference
}

///|
#derive(FromJson, ToJson)
priv struct GuidedAssembly {
  schema : String
  source : Scene
  links : Array[GuideLink]
}

///|
// Resolve world-space edges into the local coordinates of the named
// construction. Keep feature order, transforms and downstream finishes.
fn Form::link_guides(
  form : Form,
  drivers : Map[String, Array[(Int32, @nurbs.Curve)]],
) -> Form raise {
  let used = Map([])
  fn visit(f : Form, frame : @solid.Frame) -> Form raise {
    match f {
      Feature(id, child) =>
        if drivers.get(id) is Some(links) {
          guard !used.contains(id) else {
            fail("Ambiguous guide producer " + id)
          }
          used[id] = true
          guard child is Freeform(loft) else {
            fail("Expected a loft at " + id)
          }
          let inverse = frame.inverse()
          let paths = links.map(pair => (pair.0, pair.1.placed(inverse)))
          Feature(id, Freeform(loft.follow_rails(paths)))
        } else {
          Feature(id, visit(child, frame))
        }
      Move(d, child) => Move(d, visit(child, frame.then(@solid.translation(d))))
      Transform(m, child) => Transform(m, visit(child, frame.then(m)))
      Dimensioned(d, child) => Dimensioned(d, visit(child, frame))
      Finish(k, r, op, child) => Finish(k, r, op, visit(child, frame))
      Direct(k, r, op, child) => Direct(k, r, op, visit(child, frame))
      Cut(base, tools) =>
        Cut(visit(base, frame), tools.map(tool => visit(tool, frame)))
      Join(items) => Join(items.map(item => visit(item, frame)))
      Common(a, b) => Common(visit(a, frame), visit(b, frame))
      MutualTrim(a, b, picks) =>
        MutualTrim(visit(a, frame), visit(b, frame), picks)
      FollowTrim(a, b, picks) =>
        FollowTrim(visit(a, frame), visit(b, frame), picks)
      TrimMaterial(a, b, picks) =>
        TrimMaterial(visit(a, frame), visit(b, frame), picks)
      _ => f
    }
  }
  let out = visit(form, @solid.identity())
  for id, _ in drivers {
    guard used.contains(id) else { fail("Missing guide producer " + id) }
  }
  out
}

///|
// Lower once in dependency order. A failed link never substitutes the
// original guide or an edge from a previous build. The document kept
// alongside exchange and drawings is the unresolved source.
fn resolve_guides(raw : Json, size : Int32) -> Scene raise {
  let plan : GuidedAssembly = @json.from_json(raw)
  guard plan.schema == "vectie.moonmold.guided-assembly.v1" &&
    plan.source.schema == "vectie.moonmold.native-scene.v3" &&
    !plan.links.is_empty() &&
    Json(plan) == raw else {
    fail("Invalid guided assembly")
  }
  let scene = plan.source.checked_scene(size)
  let objects = scene.objects.copy()
  let ids = Map([])
  for i, o in objects {
    if !o.presentation_only {
      ids[o.id] = i
    }
  }
  let links = Array::makei(objects.length(), _ => [])
  for link in plan.links {
    guard ids.get(link.target) is Some(i) &&
      valid_id(link.feature) &&
      ids.contains(link.edge.occurrence) else {
      fail(
        "Missing engineering occurrence for guide " +
        link.target +
        "/" +
        link.feature,
      )
    }
    links[i].push(link)
  }
  let bodies : Map[Int32, @brep.Body] = Map([])
  let active = Array::make(objects.length(), false)
  let done = Array::make(objects.length(), false)
  fn resolve(i : Int32) -> Unit raise {
    if done[i] {
      return
    }
    let component = objects[i]
    guard !active[i] else { fail("Cyclic guide dependency at " + component.id) }
    active[i] = true
    if !links[i].is_empty() {
      let drivers = Map([])
      for link in links[i] {
        let j = ids[link.edge.occurrence]
        resolve(j)
        let body = if bodies.get(j) is Some(b) {
          b
        } else {
          let program = Program::new()
          let root = program.lower(objects[j].shape, objects[j].id, 0)
          let b = program.boundaries([root])[0]
          b.validate()
          bodies[j] = b
          b
        }
        let rail = body.guide_edge(link.edge, link.start) catch {
          err =>
            fail(
              component.id +
              "/" +
              link.feature +
              " guide " +
              link.guide.to_string() +
              " from " +
              objects[j].id +
              ": " +
              detail(err),
            )
        }
        let paths = drivers.get(link.feature).unwrap_or([])
        paths.push((link.guide, rail))
        drivers[link.feature] = paths
      }
      let shape = component.shape.link_guides(drivers) catch {
        err => fail(component.id + ": " + detail(err))
      }
      objects[i] = { ..component, shape, }
    }
    active[i] = false
    done[i] = true
  }
  for i in 0..<objects.length() {
    resolve(i)
  }
  let resolved = { ..scene, objects, }
  guard resolved.within_budget(Json(resolved).stringify().length()) else {
    fail("oversize scene")
  }
  resolved
}
