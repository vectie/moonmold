///|
// The wire tree belongs to the author. The compiler owns these dense,
// single-assignment values. Ids never escape a compilation.
#derive(Eq, Hash)
priv enum Instruction {
  Sew(Array[@brep.InputFace])
  Roof(@nurbs.Surface)
  Construct(
    @brep.Construction,
    Array[(String, @brep.Construction)],
    Bool,
    Array[@brep.PassageStop?],
  )
  Skins(Array[(@nurbs.Surface, @nurbs.Surface)])
  Thickness(@nurbs.Surface, Double)
  Producer(String, Int32)
  Inspect(Array[Dimension], Int32)
  SheetVolume(Double, Int32)
  EditFace(String, @brep.Reference, @brep.Edit, Int32)
  FinishPart(String, @brep.Reference, @brep.Finish, Int32)
  Lathe(Array[(String, @brep.Curve)], Double, Int32)
  Profile(Array[(String, @brep.Curve)], Double)
  Block(Double, Double, Double)
  Frustum(Double, Double, Double, Int32)
  RoundBox(Double, Double, Double, Double, Int32)
  Ruled(Array[@solid.Vec], Array[@solid.Vec])
  BlendRings(Array[@solid.Vec], Array[@solid.Vec])
  Turn(Array[@solid.Vec], Double, Int32)
  Rail(Array[@solid.Vec], Array[@solid.Vec])
  Place(@solid.Frame, Int32)
  Difference(Int32, Int32)
  Intersection(Int32, Int32)
  TrimRegions(Int32, Int32, Array[@brep.RegionPick])
  FollowRegions(Int32, Int32, Array[@brep.RegionChoice])
  TrimMaterial(Int32, Int32, Array[@brep.MaterialChoice])
  Union(Array[Int32])
}

///|
// Remap operands without changing the operation, tolerance or operand order.
fn Instruction::map_inputs(
  op : Instruction,
  f : (Int32) -> Int32,
) -> Instruction {
  match op {
    Producer(k, a) => Producer(k, f(a))
    Inspect(d, a) => Inspect(d, f(a))
    SheetVolume(v, a) => SheetVolume(v, f(a))
    EditFace(k, face, op, a) => EditFace(k, face, op, f(a))
    FinishPart(k, ref_, op, a) => FinishPart(k, ref_, op, f(a))
    Place(frame, a) => Place(frame, f(a))
    Difference(a, b) => Difference(f(a), f(b))
    Intersection(a, b) => Intersection(f(a), f(b))
    TrimRegions(a, b, picks) => TrimRegions(f(a), f(b), picks)
    FollowRegions(a, b, choices) => FollowRegions(f(a), f(b), choices)
    TrimMaterial(a, b, choices) => TrimMaterial(f(a), f(b), choices)
    Union(items) => Union(items.map(f))
    _ => op
  }
}

///|
priv struct Program {
  index : Map[Instruction, Int32]
  ops : Array[Instruction]
  sites : Array[String]
  names : Map[String, Bool]
  mut visits : Int32
  mut folded : Int32
  mut shared : Int32
}

///|
fn Program::new() -> Program {
  {
    index: Map([]),
    names: Map([]),
    ops: [],
    sites: [],
    visits: 0,
    folded: 0,
    shared: 0,
  }
}

///|
fn Program::emit(p : Program, op : Instruction, site : String) -> Int32 {
  if p.index.get(op) is Some(id) {
    p.shared += 1
    return id
  }
  let id = p.ops.length()
  p.index[op] = id
  p.ops.push(op)
  p.sites.push(site)
  id
}

///|
fn Program::place(
  p : Program,
  frame : @solid.Frame,
  child : Int32,
  site : String,
) -> Int32 {
  if frame == @solid.identity() {
    p.folded += 1
    return child
  }
  p.emit(Place(frame, child), site)
}

///|
// Only primitives with a known, validated envelope can be eliminated here.
// No approximation of a curved or unchecked operation enters this proof.
fn Program::block_bounds(p : Program, id : Int32) -> (@solid.Vec, @solid.Vec)? {
  match p.ops[id] {
    Block(x, y, z) => Some((@solid.v(0, 0, 0), @solid.v(x, y, z)))
    Place(f, a) if f == @solid.translation(f.origin) => {
      guard p.block_bounds(a) is Some((lo, hi)) else { return None }
      Some((lo.add(f.origin), hi.add(f.origin)))
    }
    _ => None
  }
}

///|
fn Program::separate_boxes(p : Program, a : Int32, b : Int32) -> Bool {
  guard p.block_bounds(a) is Some((lo, hi)) &&
    p.block_bounds(b) is Some((other, end)) else {
    return false
  }
  let gap = @solid.WELD_TOLERANCE_MM
  hi.x + gap < other.x ||
  hi.y + gap < other.y ||
  hi.z + gap < other.z ||
  end.x + gap < lo.x ||
  end.y + gap < lo.y ||
  end.z + gap < lo.z
}

///|
fn Program::lower(
  p : Program,
  form : Form,
  site : String,
  depth : Int32,
) -> Int32 raise {
  if depth == 0 {
    p.names.clear()
  }
  p.visits += 1
  guard p.visits <= 6000 && depth <= 48 else {
    fail(site + ": excessive scene complexity")
  }
  match form {
    Imported(faces) => p.emit(Sew(faces), site)
    Dimensioned(d, child) => {
      guard depth == 0 && !d.is_empty() && d.length() <= 64 else {
        fail("Dimensions belong to the occurrence root")
      }
      p.emit(Inspect(d, p.lower(child, site, depth + 1)), site)
    }
    BentSheet(sheet, flat) =>
      p.lower(sheet.lower(flat), site + "/bend", depth + 1)
    FoldedSheet(run, flat) => {
      let id = p.lower(run.lower(flat), site + "/folds", depth + 1)
      p.emit(SheetVolume(run.volume(flat), id), site)
    }
    FrameMember(member_) => p.lower(member_.lower(), site + "/stock", depth + 1)
    ArcMember(m) => p.lower(m.lower(), site + "/curve", depth + 1)
    JointPlate(g) => p.lower(g.lower(), site + "/joint", depth + 1)
    SplinePad(s) => p.emit(Roof(s), site)
    Stations(samples, child) => {
      // Sampling is a source edit. Preserve the exact instruction number
      // and analytical cache key for the original solid and its consumers.
      guard child
        is (Passages(_, _)
        | IndependentPassages(_, _)
        | Sectioned(_, _)
        | Coupled(_, _, _)
        | Freeform(_)
        | SpatialSweep(_, _, _, _, _, _)) else {
        fail("Select a loft or sweep for reference sections")
      }
      let id = p.lower(child, site, depth + 1)
      guard p.ops[id] is Construct(input, holes, _, _) else {
        fail("Select a loft or sweep")
      }
      input.check_samples(samples)
      for (_, hole) in holes {
        hole.check_samples(samples)
      }
      id
    }
    Passages(outer, holes) | IndependentPassages(outer, holes) => {
      let stops = []
      let inner = holes.map(h => {
        guard valid_id(h.0) else { fail("Invalid passage name") }
        let source = match h.1 {
          Blind(stop, child) => {
            stops.push(Some(stop))
            child
          }
          child => {
            stops.push(None)
            child
          }
        }
        (h.0, source.section_source(site + "/passage/" + h.0))
      })
      guard !inner.is_empty() else { fail("Supply an inner profile") }
      p.emit(
        Construct(
          outer.section_source(site),
          inner,
          form is Passages(_, _),
          stops,
        ),
        site,
      )
    }
    Blind(_, _) => fail("Choose an independent passage for a floor")
    Sectioned(_, _)
    | Coupled(_, _, _)
    | Freeform(_)
    | SpatialSweep(_, _, _, _, _, _) =>
      p.emit(Construct(form.section_source(site), [], false, []), site)
    Sheets(pairs) => p.emit(Skins(pairs), site)
    Thicken(s, h) => p.emit(Thickness(s, h), site)
    Finish(key, target, op, child) => {
      guard valid_id(key) &&
        !p.names.contains(key) &&
        target.occurrence == "part" else {
        fail(site + ": invalid finish")
      }
      p.names[key] = true
      let k = p.lower(child, site + "/" + key, depth + 1)
      p.emit(FinishPart(key, target, op, k), site + "/" + key)
    }
    Direct(key, face, op, child) => {
      guard valid_id(key) &&
        !p.names.contains(key) &&
        face.kind == op.target_kind() else {
        fail(site + ": invalid face edit")
      }
      p.names[key] = true
      let k = p.lower(child, site + "/" + key, depth + 1)
      p.emit(EditFace(key, face, op, k), site + "/" + key)
    }
    Feature(key, child) => {
      guard valid_id(key) && !p.names.contains(key) else {
        fail(site + ": duplicate or invalid producer")
      }
      p.names[key] = true
      let k = p.lower(child, site + "/" + key, depth + 1)
      p.emit(Producer(key, k), site)
    }
    Revolved(profile, deg, n) => {
      guard deg >= 0.01 &&
        deg <= 360 &&
        n >= 1 &&
        n <= 256 &&
        deg <= 90 * n.to_double() &&
        profile.length() <= 256 &&
        profile.all(e => {
          valid_id(e.0) && !(e.1 is (Trace(_) | Rational(_, _, _)))
        }) else {
        fail(site + ": invalid revolution")
      }
      p.emit(Lathe(profile, deg, n), site)
    }
    Extrude(profile, h) => {
      guard size(h) &&
        profile.length() <= 512 &&
        profile.all(e => {
          valid_id(e.0) && !(e.1 is (Trace(_) | Rational(_, _, _)))
        }) else {
        fail(site + ": invalid profile")
      }
      p.emit(Profile(profile, h), site)
    }
    Box(w, d, h) => {
      guard size(w) && size(d) && size(h) else { fail(site + ": invalid box") }
      p.emit(Block(w, d, h), site)
    }
    Cylinder(a, b, h, n) => {
      guard size(a) && size(b) && size(h) && n >= 3 && n <= 256 else {
        fail(site + ": invalid cylinder")
      }
      p.emit(Frustum(a, b, h, n), site)
    }
    Rounded(w, d, h, r, n) => {
      guard size(w) &&
        size(d) &&
        size(h) &&
        size(r) &&
        2.0 * r < w &&
        2.0 * r < d &&
        n >= 4 &&
        n <= 256 &&
        n % 4 == 0 else {
        fail(site + ": invalid rounded prism")
      }
      p.emit(RoundBox(w, d, h, r, n), site)
    }
    Loft(a, b) => p.emit(Ruled(a, b), site)
    Blend(a, b) => p.emit(BlendRings(a, b), site)
    Revolve(ring, deg, n) => {
      @solid.check_turn(ring, deg, n) catch {
        err => fail(diagnostic(site, err))
      }
      p.emit(Turn(ring, deg, n), site)
    }
    Sweep(ring, rail) => p.emit(Rail(ring, rail), site)
    TrimMaterial(a, b, choices) => {
      guard !choices.is_empty() else {
        fail(site + ": Choose material regions")
      }
      let left = p.lower(a, site + "/stock", depth + 1)
      let right = p.lower(b, site + "/tool", depth + 1)
      p.emit(TrimMaterial(left, right, choices), site)
    }
    FollowTrim(a, b, choices) => {
      guard !choices.is_empty() else { fail(site + ": Select sheet regions") }
      let left = p.lower(a, site + "/left", depth + 1)
      let right = p.lower(b, site + "/right", depth + 1)
      p.emit(FollowRegions(left, right, choices), site)
    }
    MutualTrim(a, b, picks) => {
      guard !picks.is_empty() else { fail(site + ": Select sheet regions") }
      let left = p.lower(a, site + "/left", depth + 1)
      let right = p.lower(b, site + "/right", depth + 1)
      p.emit(TrimRegions(left, right, picks), site)
    }
    Common(a, b) => {
      let left = p.lower(a, site + "/left", depth + 1)
      let right = p.lower(b, site + "/right", depth + 1)
      p.emit(Intersection(left, right), site)
    }
    Move(delta, child) => {
      guard bounded(delta) else { fail(site + ": invalid offset") }
      p.place(
        @solid.translation(delta),
        p.lower(child, site + "/move", depth + 1),
        site,
      )
    }
    Transform(f, child) => {
      guard @recipe.Shape::Transform(f, Box(1, 1, 1)).valid() else {
        fail(site + ": nonrigid frame")
      }
      p.place(f, p.lower(child, site + "/transform", depth + 1), site)
    }
    Cut(base, tools) => {
      guard !tools.is_empty() && tools.length() <= 256 else {
        fail(site + ": invalid tool set")
      }
      let mut result = p.lower(base, site + "/base", depth + 1)
      for i, tool in tools {
        let path = site + "/cut[" + i.to_string() + "]"
        let cutter = p.lower(tool, path, depth + 1)
        if p.separate_boxes(result, cutter) {
          p.folded += 1
        } else {
          result = p.emit(Difference(result, cutter), path)
        }
      }
      result
    }
    Join(parts) => {
      guard !parts.is_empty() && parts.length() <= 512 else {
        fail(site + ": invalid union")
      }
      let ids = parts.mapi((i, part) => {
        p.lower(part, site + "/join[" + i.to_string() + "]", depth + 1)
      })
      p.emit(Union(ids), site)
    }
  }
}

///|
fn Form::section_source(form : Form, site : String) -> @brep.Construction raise {
  match form {
    Sectioned(plans, child) | Coupled(plans, _, child) => {
      let links = if form is Coupled(_, links, _) {
        guard !links.is_empty() else { fail("Missing section links") }
        links
      } else {
        []
      }
      let spec = @sketch.solve_sections(plans, links, child.construction(site)) catch {
        err => fail(site + "/profile: " + detail(err))
      }
      spec.construction
    }
    _ => form.construction(site)
  }
}

///|
fn Form::construction(form : Form, site : String) -> @brep.Construction raise {
  match form {
    Freeform(spec) => spec
    SpatialSweep(sketch, ts, profiles, x, twist, tolerance) => {
      let path = sketch.solve() catch {
        err => fail(site + "/path: " + detail(err))
      }
      Spine(ts, profiles, path.curve, x, twist, tolerance)
    }
    _ => fail("Select a loft or sweep")
  }
}
