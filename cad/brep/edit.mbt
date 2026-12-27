///|
/// A local edit in part coordinates. Directions are relative to the
/// selected datum's U, V and normal (axis on a cylinder). Angles use degrees.
/// Divide splits a planar face. Slice retains the chosen side of the solid.
#derive(Eq, Hash, FromJson, ToJson)
pub(all) enum Edit {
  Offset(Double)
  Move(Vec)
  Diameter(Double)
  Rotate(Vec, Double)
  Draft(Vec, Double, Double)
  Replace(Reference, Double)
  Heal
  Divide(Vec, Double)
  Merge(Reference)
  Slice(Double, Bool)
}

///|
/// Convert occurrence-scoped operands into one part-local instruction.
/// A copied occurrence shares its shape while retaining its own journal.
pub fn Edit::for_part(op : Edit, key : Reference) -> (Reference, Edit) raise {
  fn local_face(k : Reference) -> Reference raise {
    guard k.occurrence == key.occurrence && k.kind is Face else {
      fail("Choose a local face")
    }
    { ..k, occurrence: "part", }
  }
  (
    local_face(key),
    match op {
      Merge(other) => Merge(local_face(other))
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
  b.catalog(key.occurrence).resolve(target)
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
  guard key.kind is Face && !key.occurrence.is_empty() && !tag.is_empty() else {
    fail("Choose a named face")
  }
  let b = p.body()
  let i = b.catalog(key.occurrence).resolve(key)
  let d = b.datum(key.occurrence, key)
  // Both periodic halves must expose the same U and V to the author.
  let f = if d.role is Cylindrical {
    normal_frame(d.frame.origin, d.frame.z)
  } else {
    d.frame
  }
  let out : Body = match op {
    Heal => b.remove_island(i, None)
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
