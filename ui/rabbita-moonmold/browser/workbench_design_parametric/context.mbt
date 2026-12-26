///|
// A transient snapshot for the editor and replay. The journal stores only
// the edited tree. Shared geometry always comes from the assembly spec.
priv struct Context {
  serial : Int32
  index : Int32
  members : Array[Member]
  trees : Array[Tree]
  names : Array[String]
}

///|
fn Context::id(c : Context, i : Int32) -> String {
  "i" + (c.serial + i).to_string()
}

///|
fn Context::owned(c : Context, id : Int32) -> Bool {
  id < c.members[c.index].tree.next_id
}

///|
fn Context::shared(c : Context, key : String) -> Bool {
  dimensions(c.members[c.index].tree).any(d => d.key == key)
}

///|
fn context_for(link : V, id : V) -> Context? {
  if !exists(link) {
    return None
  }
  let spec : Assembly = @json.from_json(parsed(prop(link, "spec"))) catch {
    _ => return None
  }
  let members = spec.members() catch { _ => return None }
  let trees : Array[Tree] = []
  for raw in @host.entries(prop(link, "trees")) {
    trees.push(decode(parsed(raw)) catch { _ => return None })
  }
  let serial = scalar(link, "serial").to_int()
  let names : Array[String] = @json.from_json(parsed(prop(link, "names"))) catch {
    _ => return None
  }
  for i in 0..<members.length() {
    if string(id) == "i" + (serial + i).to_string() {
      return Some({ serial, index: i, members, trees, names, })
    }
  }
  None
}

///|
fn independent(t : Tree) -> Tree {
  { ..t, rules: t.rules.filter(r => !(r is Reference(_, _, _, _, _))), }
}

///|
fn rebase_local(current : Tree, generated : Tree) -> Tree {
  {
    ..current,
    base: generated.base,
    steps: current.steps.map(f => {
      if f.id < generated.next_id {
        generated.steps[f.id - 1]
      } else {
        f
      }
    }),
  }
}

///|
fn check_owner(initial : Tree, t : Tree, base : Tree) -> Unit raise {
  guard Json(t.base) == Json(base.base) &&
    t.next_id >= initial.next_id &&
    t.next_id < 2147483647 &&
    !t.steps.any(f => {
      f.id < initial.next_id && !initial.steps.any(old => old.id == f.id)
    }) else {
    fail(
      "Constraint · " +
      l(
        "Edit shared stock in Assembly. Keep existing feature identities.", "请在装配中修改共享基体并保留特征编号。",
      ),
    )
  }
  if !base.steps.is_empty() {
    guard t.steps.search_by(f => f.id == 1) is Some(i) &&
      Json(t.steps[i]) == Json(base.steps[0]) &&
      (i == 0 || (i == 1 && t.steps[0].operation is (Round(_) | Chamfer(_)))) else {
      fail(
        "Constraint · " +
        l(
          "Keep the generated feature. Change it in Assembly.", "请保留装配特征，在装配中修改。",
        ),
      )
    }
  }
  let shared = dimensions(base)
  for r in t.rules {
    if drivers(r).any(k => shared.any(d => d.key == k)) {
      constraint_error(
        l(
          "Assembly drives this dimension. Choose a local feature.", "装配驱动此尺寸，请选择局部特征。",
        ),
      )
    }
  }
}

///|
priv struct Datum {
  key : String
  label : String
  axis : Int32
  value : Double
}

///|
#derive(FromJson)
priv struct Position {
  x : Double
  y : Double
  z : Double
}

///|
fn stock_frame(component : Member) -> (Array[Double], Array[Double]) raise {
  let p : Position = @json.from_json(component.origin)
  match component.tree.base {
    Box(w, d, h) => ([p.x, p.y, p.z], [w, d, h])
    Cylinder(d, _, h, _) => ([p.x - d / 2, p.y - d / 2, p.z], [d, d, h])
  }
}

///|
// Plane axes always run in cyclic world order, including the negative faces.
fn coordinates(t : Tree, target : String) -> (Int32, Double, Double)? {
  for f in t.steps {
    if sketch(f.operation) is Some(s) {
      let prefix = f.id.to_string() + "."
      for axis in ["u", "v"] {
        if prefix + axis == target {
          let p = plane(t.base, s.face) catch { _ => return None }
          let (anchor_fraction, sign) = datum_terms(s, axis)
          return Some(
            (
              (p.axis + (if axis == "u" { 1 } else { 2 })) % 3,
              anchor_fraction,
              sign,
            ),
          )
        }
      }
    }
  }
  None
}

///|
fn datums(component : Member, t : Tree) -> Array[Datum] raise {
  let (origin, extent) = stock_frame(component)
  let axes = ["X", "Y", "Z"]
  let out : Array[Datum] = []
  for d in dimensions(t) {
    if t.steps.any(f => !f.enabled && d.key.has_prefix(f.id.to_string() + ".")) {
      continue
    }
    out.push({ key: d.key, label: d.label, axis: -1, value: d.value, })
  }
  for i, axis in axes {
    let mid = origin[i] + extent[i] / 2
    out.push({
      key: axis + ".mid",
      label: axis + l(" centre plane", " 中心面"),
      axis: i,
      value: mid,
    })
    if t.base is Cylinder(_, _, _, _) && i != 2 {
      continue
    }
    for (side, x) in [("-", origin[i]), ("+", origin[i] + extent[i])] {
      out.push({
        key: side + axis,
        label: side + axis + l(" face", " 面"),
        axis: i,
        value: x,
      })
    }
  }
  for f in t.steps {
    guard f.enabled && sketch(f.operation) is Some(s) else { continue }
    let p = plane(t.base, s.face)
    for j, point in placements(p, s) {
      let (width, height) = s.footprint(point)
      for k, x in [point.u, point.v] {
        let axis = (p.axis + k + 1) % 3
        let label = f.id.to_string() +
          " · " +
          name(f.operation) +
          " #" +
          (j + 1).to_string() +
          " · " +
          axes[axis]
        let key = f.id.to_string() + ":" + j.to_string() + ":" + axes[axis]
        let value = origin[axis] + x
        let span = (if k == 0 { width } else { height }) / 2
        out.push({ key, label, axis, value, })
        out.push({
          key: key + ":min",
          label: label + l(" min edge", " 最小边界"),
          axis,
          value: value - span,
        })
        out.push({
          key: key + ":max",
          label: label + l(" max edge", " 最大边界"),
          axis,
          value: value + span,
        })
      }
    }
  }
  out
}

///|
// Scalar references use ratio and offset. A geometric reference is an
// assembly-space coordinate, converted to the target's signed sketch anchor.
fn resolve_datum(
  component : Member,
  t : Tree,
  target : String,
  d : Datum,
  ratio : Double,
  delta : Double,
) -> Double raise {
  guard ratio.abs() > 0 && ratio.abs() <= 2000000 && delta.abs() <= 2000000 else {
    fail(
      "Constraint · " +
      l("Check the ratio and offset.", "请核对比例和偏移。"),
    )
  }
  if d.axis < 0 {
    return d.value * ratio + delta
  }
  guard coordinates(t, target) is Some((axis, fraction, sign)) &&
    axis == d.axis &&
    ratio == 1 else {
    fail(
      "Constraint · " +
      l(
        "Choose a sketch offset on the same axis and a ratio of 1.", "请选择同轴的草图偏移，比例为 1。",
      ),
    )
  }
  let (origin, extent) = stock_frame(component)
  sign * (d.value - origin[axis] + delta - fraction * extent[axis])
}

///|
fn resolve_group(
  c : Context,
  candidate : Tree,
  strict~ : Bool = false,
) -> Array[Tree] raise {
  let trees = c.trees.copy()
  let original = trees[c.index]
  trees[c.index] = candidate
  let done = Array::make(trees.length(), false)
  let visiting = Array::make(trees.length(), false)
  let ids = Array::makei(trees.length(), j => c.id(j))
  let fixed_catalog : Map[Int32, Array[Datum]] = Map([])
  let catalog : Map[Int32, Array[Datum]] = Map([])
  fn visit(i : Int32) -> Tree raise {
    if done[i] {
      return trees[i]
    }
    let part = c.names[i] + " · "
    if visiting[i] {
      constraint_error(
        part +
        l(
          "Circular reference. Remove a part reference.", "循环引用，请移除一条零件引用。",
        ),
      )
    }
    visiting[i] = true
    let t = trees[i]
    let component = c.members[i]
    check_owner(if i == c.index { original } else { t }, t, component.tree)
    let rules : Array[Rule] = []
    for rule in t.rules {
      guard rule is Reference(target, id, key, ratio, delta) else {
        rules.push(rule)
        continue
      }
      let missing = "Constraint · " +
        part +
        id +
        " · " +
        key +
        l(
          " unavailable. Relink or remove the reference in Constraints.", " 不可用。请在约束中重新选择或移除引用。",
        )
      guard ids.search_by(s => s == id) is Some(j) && i != j else {
        fail(missing)
      }
      // Shared geometry is independent of the source's local rules.
      if !fixed_catalog.contains(j) {
        fixed_catalog[j] = datums(c.members[j], c.members[j].tree)
      }
      let fixed = fixed_catalog[j]
      let rows = if fixed.any(d => d.key == key) {
        fixed
      } else {
        if !catalog.contains(j) {
          catalog[j] = datums(c.members[j], visit(j))
        }
        catalog[j]
      }
      guard rows.search_by(d => d.key == key) is Some(k) else { fail(missing) }
      rules.push(
        Lock(target, resolve_datum(component, t, target, rows[k], ratio, delta)),
      )
    }
    let solved = solve({ ..t, rules, }) catch {
      e => fail("Constraint · " + part + message(e))
    }
    let result = { ..solved, rules: t.rules, }
    ignore(build(result)) catch {
      e => fail("Constraint · " + part + message(e))
    }
    if strict && i == c.index && Json(result) != Json(candidate) {
      constraint_error(
        part +
        l(
          "Stale driven values. Reopen Features.", "从动尺寸已过期，请重新打开特征。",
        ),
      )
    }
    trees[i] = result
    visiting[i] = false
    done[i] = true
    result
  }
  for i in 0..<trees.length() {
    ignore(visit(i))
  }
  trees
}

///|
fn available_datums(
  component : Member,
  source : Tree,
  t : Tree,
  target : String,
) -> Array[Datum] {
  let rows = datums(component, source) catch { _ => return [] }
  let target_axis = coordinates(t, target)
  rows.filter(d => {
    d.axis < 0 || (target_axis is Some((axis, _, _)) && d.axis == axis)
  })
}

///|
fn geometric_key(key : String) -> Bool {
  key.contains(":") ||
  key.has_suffix(".mid") ||
  key.has_prefix("+") ||
  key.has_prefix("-")
}
