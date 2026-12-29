///|
/// A local edit in part coordinates. Directions are relative to the
/// selected datum's U, V and normal (axis on a cylinder). Angles use degrees.
/// Divide splits a planar face. Slice retains the chosen side of the solid.
#derive(Eq, Hash, FromJson, ToJson)
pub(all) enum Edit {
  Drill(Hole)
  Hollow(Double, Reference?)
  Offset(Double)
  Move(Vec)
  Diameter(Double)
  Rotate(Vec, Double)
  Draft(Vec, Double, Double)
  Replace(Reference, Double)
  MatchFace(Reference, Int32, Double)
  MatchBand(Reference, Int32, Double, Reference, Int32, Double)
  Heal
  Divide(Vec, Double)
  Merge(Reference)
  Slice(Double, Bool)
  Chamfer(Double, Array[Reference])
  Fillet(Double, Array[Reference])
  VaryRadius(Double, Double, Double)
}

///|
pub fn Edit::target_kind(op : Edit) -> Kind {
  if op is (Chamfer(_, _) | Fillet(_, _) | VaryRadius(_, _, _)) {
    Edge
  } else {
    Face
  }
}

///|
/// Keep the witness when a round moves from a selected occurrence
/// into the part's finish history.
pub fn Reference::part_edge(key : Reference) -> Reference raise {
  guard key.kind is Edge && !key.occurrence.is_empty() else {
    fail("Select an edge")
  }
  { ..key, occurrence: "part", }
}

///|
/// Convert occurrence-scoped operands into one part-local instruction.
/// A copied occurrence shares its shape while retaining its own journal.
pub fn Edit::for_part(op : Edit, key : Reference) -> (Reference, Edit) raise {
  if op is VaryRadius(_, _, _) {
    return (key.part_edge(), op)
  }
  if op is (Chamfer(d, more) | Fillet(d, more)) {
    guard key.kind is Edge &&
      more.all(k => k.kind is Edge && k.occurrence == key.occurrence) else {
      fail("Choose edges on the same part")
    }
    let others = more.map(k => { ..k, occurrence: "part", })
    return (
      { ..key, occurrence: "part", },
      if op is Chamfer(_, _) {
        Chamfer(d, others)
      } else {
        Fillet(d, others)
      },
    )
  }
  fn local_face(k : Reference) -> Reference raise {
    guard k.occurrence == key.occurrence && k.kind is Face else {
      fail("Choose a local face")
    }
    { ..k, occurrence: "part", }
  }
  (
    local_face(key),
    match op {
      Hollow(d, Some(other)) => Hollow(d, Some(local_face(other)))
      Merge(other) => Merge(local_face(other))
      MatchFace(other, order, ratio) =>
        MatchFace(local_face(other), order, ratio)
      MatchBand(a, k, r, b, l, t) =>
        MatchBand(local_face(a), k, r, local_face(b), l, t)
      Replace(other, h) => Replace(local_face(other), h)
      _ => op
    },
  )
}

///|
fn edit_distance(d : Double) -> Double raise {
  guard d.abs() <= 10000 else { fail("Check face distance") }
  d
}

///|
fn in_plane(f : Frame, axis : Vec) -> Vec raise {
  guard axis.z == 0 && axis.length() > EPS && axis.length() <= 10000 else {
    fail("Choose an in-plane axis")
  }
  f.direction(axis.unit())
}

///|
fn edit_turn(
  f : Frame,
  direction : Vec,
  deg : Double,
  pivot : Double,
) -> Frame raise {
  let x = in_plane(f, direction)
  guard deg.abs() < 90 && deg.abs() > EPS else { fail("Check face angle") }
  let t = deg * @math.PI / 180
  let y = f.z.cross(x)
  let z = f.z.scale(@math.cos(t)).sub(y.scale(@math.sin(t)))
  axis(f.origin.add(y.scale(edit_distance(pivot))), x, z)
}

///|
fn Body::target(b : Body, key : Reference, target : Reference) -> Int32 raise {
  guard target.kind is Face &&
    target.occurrence == key.occurrence &&
    target != key else {
    fail("Choose another face on this part")
  }
  let i = b.locate(key.occurrence, target)
  guard i != b.locate(key.occurrence, key) else {
    fail("Choose another face on this part")
  }
  i
}

///|
/// Resolve at the current prefix. Never reuse face slots across rebuilds.
/// Geometry and persistent names survive transport independently of display quality.
///
/// ```mbt check
/// test {
///   let p = @brep.block("base", 10, 20, 5)
///   let key = p.body().catalog("p").faces.filter(k => k.owners == [["base/top"]])[0]
///   let result = p.edit("edit", key, Offset(2)).body()
///   assert_true((result.properties().volume_mm3 - 1400).abs() < 1.0e-6)
/// }
/// ```
pub fn Part::edit(
  p : Part,
  tag : String,
  key : Reference,
  op : Edit,
) -> Part raise {
  if op is VaryRadius(a, m, c) {
    guard !tag.is_empty() && !key.occurrence.is_empty() else {
      fail("Choose a named edge")
    }
    let (edge, _) = op.for_part(key)
    return p.finish(tag, edge, RadiusLaw([(0, a), (0.5, m), (1, c)]))
  }
  if op is (Chamfer(size, more) | Fillet(size, more)) {
    guard !tag.is_empty() &&
      key.kind is Edge &&
      !key.occurrence.is_empty() &&
      size > EPS &&
      size <= 10000 else {
      fail("Check edge selection and size")
    }
    let b = p.body()
    let indices = []
    for target in [key] + more {
      guard target.kind is Edge && target.occurrence == key.occurrence else {
        fail("Choose edges on the same part")
      }
      let i = b.locate(key.occurrence, target) catch {
        err => {
          guard op is Fillet(_, _) &&
            target.witness is Some({ restricted: true, role: Tangent, .. }) else {
            raise err
          }
          b.rolling_station(target).0
        }
      }
      guard !indices.contains(i) else { fail("Edge already selected") }
      indices.push(i)
    }
    let round = op is Fillet(_, _)
    let step : EdgeSet = { tag, round, size, refs: [key] + more, }
    if round &&
      p.has_profile() &&
      indices.all(i => b.edges[i].curve is Line(_, _)) {
      let result = p.round_chain(step.rounds())
      result.validate()
      return { form: Finished(result, p, [step]), }
    }
    if p.form is Finished(_, base, jobs) &&
      jobs.all(j => (round || j.size == size) && j.round == round) &&
      indices.all(i => b.edges[i].curve is Line(_, _)) {
      let merged = jobs + [step]
      if base.group_blends(merged) is Some(result) {
        result.validate()
        return { form: Finished(result, base, merged), }
      }
    }
    let result = b.finish_edges(indices, tag, size, round)
    result.validate()
    return { form: Finished(result, p, [step]), }
  }
  guard key.kind is Face && !key.occurrence.is_empty() && !tag.is_empty() else {
    fail("Choose a named face")
  }
  let b = p.body()
  let i = b.locate(key.occurrence, key)
  let d = b.datum(key.occurrence, key)
  if p.form is Applied(_, base, id, target, finish) &&
    (
      op is (Offset(_) | Move(_)) ||
      (op is Diameter(_) && finish is (VariableRound(_, _) | RadiusLaw(_)))
    ) &&
    base.body().catalog(key.occurrence).faces.contains(key.plain()) {
    return base.edit(tag, key, op).finish(id, target, finish)
  }
  if p.form is Finished(_, base, jobs) &&
    (try {
      ignore(base.body().locate(key.occurrence, key))
      true
    } catch {
      _ => false
    }) {
    let change = match op {
      Offset(_)
      | Diameter(_)
      | Move(_)
      | Replace(_, _)
      | MatchFace(_, _, _)
      | MatchBand(_, _, _, _, _, _) => Some(op)
      Rotate(dir, a) | Draft(dir, a, _) if d.role is Planar => {
        let origin = base.body().datum(key.occurrence, key).frame.origin
        let axis = in_plane(d.frame, dir)
        let distance = d.frame.origin.sub(origin).dot(d.frame.z.cross(axis))
        let pivot = if op is Draft(_, _, h) { h } else { 0.0 }
        Some(Draft(dir, a, pivot + distance))
      }
      _ => None
    }
    if change is Some(edit) {
      let mut next = base.edit(tag, key, edit)
      for step in jobs {
        let more = step.refs[1:].to_owned()
        next = next.edit(
          step.tag,
          step.refs[0],
          if step.round {
            Fillet(step.size, more)
          } else {
            Chamfer(step.size, more)
          },
        )
      }
      return next
    }
  }
  // Both periodic halves must expose the same U and V to the author.
  let f = if d.role is Cylindrical {
    normal_frame(d.frame.origin, d.frame.z)
  } else {
    d.frame
  }
  let out : Body = match op {
    Drill(spec) => {
      guard d.role is Planar else { fail("Choose a planar hole entry") }
      return p.drill(tag, i, d.frame, spec)
    }
    Hollow(amount, _) => {
      let (opening, action) = op.for_part(key)
      let h = edit_distance(amount)
      guard d.role is Planar else { fail("Choose a planar shell opening") }
      if action is Hollow(_, Some(other)) {
        return p.finish(
          tag,
          opening,
          ThroughShell(other, h, h.abs().min(1) * 0.005),
        )
      }
      return p.finish(tag, opening, Shell(h))
    }
    Chamfer(_, _) | Fillet(_, _) | VaryRadius(_, _, _) => fail("Choose an edge")
    Heal => b.remove_island(i, None)
    MatchFace(other, order, ratio) =>
      b.match_face(i, b.target(key, other), order, ratio)
    MatchBand(a, k, r, c, l, t) =>
      b.match_face(i, b.target(key, a), k, r, opposite=(b.target(key, c), l, t))
    Move(v) => {
      guard v.length() > EPS && v.length() <= 10000 else {
        fail("Check face displacement")
      }
      if d.role is Cylindrical {
        guard v.z == 0 else { fail("Move the cylinder across its axis") }
        b.change_barrel(
          i,
          f,
          { ..f, origin: f.point(v), },
          d.radius_mm.unwrap(),
        )
      } else if d.role is Planar && v.x == 0 && v.y == 0 {
        p.push_plane(b, i, f, v.z, tag)
      } else {
        guard d.role is Planar && v.z == 0 else {
          fail("Move the feature in its plane")
        }
        b.remove_island(i, Some(f.direction(v)))
      }
    }
    Diameter(size) => {
      guard d.role is Cylindrical && size > EPS && size <= 20000 else {
        fail("Choose a cylinder and a positive diameter")
      }
      b.change_barrel(i, f, f, size / 2)
    }
    Offset(n) => {
      let h = edit_distance(n)
      guard h.abs() > EPS else { fail("Enter a nonzero face offset") }
      if d.role is Cylindrical {
        b.change_barrel(
          i,
          f,
          f,
          d.radius_mm.unwrap() + (if b.faces[i].positive { h } else { -h }),
        )
      } else {
        guard d.role is Planar else { fail("Choose a plane or cylinder") }
        p.push_plane(b, i, f, h, tag)
      }
    }
    Rotate(u, a) => {
      let turn = edit_turn(f, u, a, 0)
      if d.role is Cylindrical {
        let next = turn.then(axis(f.origin, turn.x, f.z).inverse()).then(f)
        b.change_barrel(i, f, next, d.radius_mm.unwrap())
      } else {
        guard d.role is Planar else { fail("Choose a plane or cylinder") }
        b.change_plane(i, turn)
      }
    }
    Draft(u, a, h) => {
      guard d.role is Planar else { fail("Choose a plane") }
      b.change_plane(i, edit_turn(f, u, a, h))
    }
    Replace(target, gap) => {
      ignore(b.target(key, target))
      let to = b.datum(key.occurrence, target)
      guard d.role is Planar && to.role is Planar else {
        fail("Choose two planes")
      }
      let n = if f.z.dot(to.frame.z) < 0 {
        to.frame.z.scale(-1)
      } else {
        to.frame.z
      }
      guard f.z.dot(n) > EPS else { fail("Replacement plane is perpendicular") }
      b.change_plane(
        i,
        normal_frame(to.frame.origin.add(n.scale(edit_distance(gap))), n),
      )
    }
    Divide(u, h) => {
      guard d.role is Planar else { fail("Choose a plane") }
      b.divide_face(i, f, in_plane(f, u), edit_distance(h), tag)
    }
    Merge(target) => b.merge_face(i, b.target(key, target), f)
    Slice(h, above) => {
      guard d.role is Planar else { fail("Choose a plane") }
      let (a, c) = b.bounds()
      let r = c.sub(a).length() * 2 + 1
      let lo = edit_distance(h) - (if above { 0.0 } else { r })
      let tool = block(tag, 2 * r, 2 * r, r).transform({
        ..f,
        origin: f.point(v(-r, -r, lo)),
      })
      let clipped = p.combine(tool, Common).body()
      guard clipped.properties().volume_mm3 < b.properties().volume_mm3 - EPS else {
        fail("Plane misses the solid")
      }
      clipped
    }
  }
  out.validate()
  { form: Boundary(out), }
}
