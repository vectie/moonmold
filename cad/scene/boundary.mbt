///|
// The analytical cache has its own value numbering. Segment counts affect
// display only. Distinct producer wrappers retain their identity even if
// the nested geometry is one shared instruction.
fn Instruction::geometry_key(op : Instruction) -> Instruction {
  match op {
    Frustum(a, b, h, _) => Frustum(a, b, h, 0)
    RoundBox(a, b, h, r, _) => RoundBox(a, b, h, r, 0)
    Lathe(p, a, _) => Lathe(p, a, 0)
    Turn(p, a, _) => Turn(p, a, 0)
    _ => op
  }
}

///|
fn Instruction::exact(
  op : Instruction,
  get : (Int32) -> @brep.Part raise,
) -> @brep.Part raise {
  match op {
    Sew(faces) => @brep.sew(faces)
    Producer(key, k) => get(k).scope(key)
    EditFace(key, face, op, k) => get(k).edit(key, face, op)
    Block(x, y, z) => @brep.block("~", x, y, z)
    Frustum(a, b, h, _) => @brep.frustum("~", a / 2, b / 2, h)
    RoundBox(x, y, z, r, _) =>
      @brep.rounded("~", x, y, z, r).transform(
        @solid.translation(@solid.v(-x / 2, -y / 2, 0)),
      )
    Lathe(profile, deg, _) => @brep.revolve("~", profile, deg)
    Profile(profile, h) => @brep.prism("~", profile, h)
    Ruled(a, b) => {
      // A polygon supplied as a polygon stays polygonal. A sampled source
      // cannot safely recover a curve merely by matching its vertices.
      guard a.length() >= 3 && a.length() == b.length() else {
        fail("Invalid loft")
      }
      let base = a[0].z
      let h = b[0].z - base
      guard a.length() == 4 &&
        a.all(p => p.z == base) &&
        b == a.map(p => @solid.v(p.x, p.y, b[0].z)) else {
        fail("Profile requires analytic trims")
      }
      let points = a.map(p => @solid.v(p.x, p.y, 0))
      let sides = points.mapi((i, p) => {
        (i.to_string(), @brep.Curve::Line(p, points[(i + 1) % points.length()]))
      })
      @brep.prism("~", sides, h).transform(
        @solid.translation(@solid.v(0, 0, base)),
      )
    }
    Place(f, a) => get(a).transform(f)
    Difference(a, b) => get(a).combine(get(b).scope("~tool"), Cut)
    Intersection(a, b) => get(a).combine(get(b).scope("~tool"), Common)
    Union(ids) => {
      let mut part = get(ids[0])
      for i in 1..<ids.length() {
        part = part.combine(get(ids[i]).scope("~member"), Join)
      }
      part
    }
    _ => fail("No analytic support for this operation")
  }
}

///|
priv struct Exact {
  index : Map[Instruction, Int32]
  values : Array[Result[@brep.Part, String]]
  roots : Array[Int32]
  executed : Int32
  reused : Int32
}

///|
fn Program::evaluate(
  p : Program,
  roots : Array[Int32],
  previous : Exact?,
) -> Exact {
  let index : Map[Instruction, Int32] = Map([])
  let values : Array[Result[@brep.Part, String]] = []
  let prior = []
  let mut executed = 0
  let mut reused = 0
  let live = p.use_counts(roots)
  let slots = Array::make(p.ops.length(), -1)
  fn get(k : Int32) -> @brep.Part raise {
    match values[k] {
      Ok(part) => part
      Err(why) => fail(why)
    }
  }
  for i, op in p.ops {
    if live[i] == 0 {
      continue
    }
    let key = op.geometry_key().map_inputs(k => slots[k])
    if index.get(key) is Some(k) {
      slots[i] = k
      continue
    }
    slots[i] = values.length()
    index[key] = slots[i]
    if previous is Some(old) &&
      old.index.get(key.map_inputs(k => prior[k])) is Some(slot) &&
      old.values[slot] is Ok(part) {
      prior.push(slot)
      values.push(Ok(part))
      reused += 1
      continue
    }
    prior.push(-1)
    let result = Ok(key.exact(get)) catch {
      err => Err(diagnostic(p.sites[i], err))
    }
    values.push(result)
    executed += 1
  }
  { index, values, executed, reused, roots: roots.map(i => slots[i]), }
}

///|
fn detail(err : Error) -> String {
  match err.to_string().split_once(" FAILED: ") {
    Some((_, s)) => s.to_owned()
    None => err.to_string()
  }
}

///|
// A dependency can already identify the failing child. Preserve that
// path while adding a site to unscoped kernel diagnostics.
fn diagnostic(site : String, err : Error) -> String {
  let reason = detail(err)
  if reason.has_prefix(site + ": ") || reason.has_prefix(site + "/") {
    reason
  } else {
    site + ": " + reason
  }
}

///|
fn Exact::boundary(self : Exact, i : Int32) -> @brep.Body raise {
  match self.values[self.roots[i]] {
    Ok(part) => part.body()
    Err(why) => fail(why)
  }
}

///|
fn Program::boundaries(
  p : Program,
  roots : Array[Int32],
) -> Array[@brep.Body] raise {
  let exact = p.evaluate(roots, None)
  roots.mapi((i, k) => {
    exact.boundary(i) catch {
      err => fail(diagnostic(p.sites[k], err))
    }
  })
}

///|
/// Compile an editable shape in part coordinates through the same exact
/// instructions as the scene writer. No display fallback is allowed here.
pub fn boundary(shape : Json) -> @brep.Body raise {
  let form : Form = @json.from_json(shape)
  guard Json(form) == shape else { fail("Invalid shape fields") }
  let program = Program::new()
  let root = program.lower(form, "support", 0)
  program.boundaries([root])[0]
}
