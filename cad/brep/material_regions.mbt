///|
/// A point in an original face chart. No display projection or slot
/// in the rebuilt boundary is part of the reference.
#derive(Eq, Hash, ToJson, FromJson)
pub struct ChartSeed {
  tool : Bool
  sources : Array[String]
  chart : ChartKind
  positive : Bool
  wires : Int32
  u : Double
  v : Double
}

///|
#derive(Eq, Hash, ToJson, FromJson)
pub enum ChartKind {
  Flat
  Tensor
  Ruled
  Round
  Taper
  Ball
  Ring
}

///|
/// Each seed names one connected support of a material region.
/// Include the faces of both operands, including those around voids.
#derive(Eq, Hash, ToJson, FromJson)
pub(all) struct MaterialChoice {
  faces : Array[ChartSeed]
  remove : Bool
}

///|
/// The boundary is available for independent picking and inspection.
/// A missing previous choice needs explicit confirmation after an edit.
pub struct MaterialRegion {
  body : Body
  faces : Array[ChartSeed]
  previous : MaterialChoice?
}

///|
priv struct MaterialPartition {
  stock : Body
  common : Body
  groups : Array[Array[Int32]]
  origins : Array[(Bool, Int32)]
  charts : Array[Domain]
  supports : Array[Array[MaterialSupport]]
}

///|
priv struct MaterialSupport {
  ids : Array[Int32]
  wires : Int32
}

///|
// Two halves of an unbroken drum have no physical parting line.
// Keep their precise trims and lineage on the body. Only the witness
// spans both halves, measured from the opposite operand.
fn Body::drum(body : Body) -> (Frame, Array[String])? {
  guard body.faces.length() == 4 &&
    body.faces.filter(f => f.surface is Cylinder(_, _)) is [a, b] &&
    a.surface is Cylinder(f, _) &&
    b.surface is Cylinder(g, _) &&
    near(f.origin, g.origin) &&
    a.positive == b.positive &&
    body.faces.filter(face => face.surface is Plane(_, _)) is [p, q] &&
    p.surface is Plane(_, n) &&
    q.surface is Plane(_, m) &&
    near(n, m.scale(-1)) &&
    n.cross(f.z).length() < EPS &&
    body.edges.filter(edge => body.seam(edge) is Some(_)).length() == 2 else {
    return None
  }
  Some((f, unique(a.sources + b.sources)))
}

///|
fn drum_chart(
  drum : (Frame, Array[String])?,
  other : Body,
  opposite : (Frame, Array[String])?,
) -> (Frame, Array[String])? {
  guard drum is Some((f, sources)) else { return None }
  // A seam on the second cylinder is not an angular reference.
  // For coincident axes there is no distinguished radial direction.
  let directions = match opposite {
    Some((g, _)) => [g.z, g.origin.sub(f.origin)]
    None =>
      other.edges.map(edge => {
        other.vertices[edge.end].sub(other.vertices[edge.start])
      })
  }
  for t in directions {
    let x = t.sub(f.z.scale(t.dot(f.z)))
    if x.length() > EPS {
      return Some((axis(f.origin, x.unit(), f.z), sources))
    }
  }
  None
}

///|
// Count real boundary loops after removing internal meridians. A
// complete band has two rims. A notch crossing a meridian has one.
fn Body::material_support(body : Body, ids : Array[Int32]) -> MaterialSupport {
  if ids is [i] {
    return { ids, wires: body.faces[i].loops.length(), }
  }
  let links : Map[Int32, Array[Int32]] = Map([])
  for i in ids {
    for w in body.faces[i].loops {
      for u in w {
        let edge = body.edges[u.edge]
        if edge.faces.all(j => ids.contains(j)) {
          continue
        }
        for (a, b) in [(edge.start, edge.end), (edge.end, edge.start)] {
          links.get_or_init(a, () => []).push(b)
        }
      }
    }
  }
  { ids, wires: connected(links.keys().to_array(), i => links[i]).length(), }
}

///|
// A planar chart built from a world axis would change on rotation.
// Follow the original oriented rim, before any new intersections.
fn Domain::source_chart(d : Domain, drum : (Frame, Array[String])?) -> Domain {
  if drum is Some((f, sources)) {
    match d.patch.surface {
      Cylinder(_, _) =>
        return { ..d, basis: f, patch: { ..d.patch, sources, }, }
      Plane(o, n) => {
        let center = f.origin.add(f.z.scale(o.sub(f.origin).dot(f.z)))
        return { ..d, basis: axis(center, f.x, n), }
      }
      _ => ()
    }
  }
  guard d.patch.surface is Plane(_, n) else { return d }
  let edge = d.patch.loops[0][0]
  let o = edge.at(0)
  { ..d, basis: axis(o, edge.at(1).sub(o).unit(), n), }
}

///|
fn Domain::chart_kind(d : Domain) -> ChartKind {
  match d.patch.surface {
    Plane(_, _) => Flat
    Spline(_) => Tensor
    Extrusion(_, _) => Ruled
    Cylinder(_, _) => Round
    Cone(_, _, _) => Taper
    Sphere(_, _) => Ball
    Torus(_, _, _) => Ring
  }
}

///|
// Preserve the original chart for every fragment. Several fragments
// can have identical producer names and opposite depths at the same XY.
fn material_partition(stock : Body, tool : Body) -> MaterialPartition raise {
  let a = Arrangement::new(stock)
  let b = Arrangement::new(tool)
  guard a.common_planes(b, Common).is_empty() else {
    fail("Separate coincident support planes before selecting material")
  }
  let (p, q) = stock.bounds()
  let (r, s) = tool.bounds()
  let span = 1.0 + p.sub(q).length() + r.sub(s).length() + p.sub(r).length()
  let stations = []
  a.imprint(b, Common, stations)
  let posts = []
  let left = []
  let right = []
  let patches = a.retain(b, span, Common, false, posts, origins=left) +
    b.retain(a, span, Common, true, posts, origins=right)
  guard !patches.is_empty() else { fail("No shared material to select") }
  align_sections(patches, posts, stations)
  let common = stitch(patches)
  let origins = left.map(i => (false, i)) + right.map(i => (true, i))
  let sa = stock.drum()
  let sb = tool.drum()
  let da = drum_chart(sa, tool, sb)
  let db = drum_chart(sb, stock, sa)
  let charts = left.map(i => a.domains[i].source_chart(da)) +
    right.map(i => b.domains[i].source_chart(db))
  let groups = common
    .solids()
    .map(shells => {
      let ids = []
      for k in shells {
        ids.append(common.shells[k])
      }
      ids
    })
  let adjacent = Array::makei(charts.length(), _ => [])
  if da is Some(_) || db is Some(_) {
    for edge in common.edges {
      if edge.faces is [i, j] &&
        origins[i].0 == origins[j].0 &&
        (if origins[i].0 { db is Some(_) } else { da is Some(_) }) &&
        charts[i].patch.surface is Cylinder(_, _) &&
        charts[j].patch.surface is Cylinder(_, _) {
        adjacent[i].push(j)
        adjacent[j].push(i)
      }
    }
  }
  let supports = groups.map(ids => {
    connected(ids, i => adjacent[i]).map(s => common.material_support(s))
  })
  { stock, common, groups, origins, charts, supports, }
}

///|
fn MaterialPartition::seed(
  m : MaterialPartition,
  support : MaterialSupport,
) -> ChartSeed raise {
  let i = support.ids[0]
  let face = m.common.faces[i]
  let region = m.common.patch(face).domain()
  let d = m.charts[i]
  guard region.sample(None) is Some(p) else {
    fail("Cannot locate an interior point on the shared material")
  }
  let uv = d.uv(p)
  {
    tool: m.origins[i].0,
    sources: d.patch.sources,
    chart: d.chart_kind(),
    positive: d.patch.positive,
    wires: support.wires,
    u: uv.x,
    v: uv.y,
  }
}

///|
fn MaterialPartition::matches(
  m : MaterialPartition,
  support : MaterialSupport,
  seed : ChartSeed,
) -> Bool {
  let i = support.ids[0]
  let d = m.charts[i]
  guard seed.tool == m.origins[i].0 &&
    seed.sources == d.patch.sources &&
    seed.chart == d.chart_kind() &&
    seed.positive == d.patch.positive &&
    seed.wires == support.wires &&
    seed.u.is_finite() &&
    seed.v.is_finite() else {
    return false
  }
  let uv = v(seed.u, seed.v, 0)
  if seed.chart == Tensor && (uv.x < 0 || uv.x > 1 || uv.y < 0 || uv.y > 1) {
    return false
  }
  let p = d.point(uv)
  // atan2 can return either end of the same turn on the back ray.
  if d.patch.surface is Cylinder(_, r) {
    guard uv.x.abs() <= @math.PI * r + EPS else { return false }
  } else if !near(uv, d.uv(p)) {
    return false
  }
  let mut on_seam = false
  for j in support.ids {
    let face = m.common.faces[j]
    if m.common.patch(face).domain().interior(p) {
      return true
    }
    if support.ids.length() > 1 {
      for w in face.loops {
        for u in w {
          let edge = m.common.edges[u.edge]
          if edge.curve.parameter(p) is Some(_) {
            guard edge.faces.all(k => support.ids.contains(k)) else {
              return false
            }
            on_seam = true
          }
        }
      }
    }
  }
  on_seam
}

///|
// Require a bijection both within a solid and across the partition.
// A split, merge or duplicate must not silently remove more material.
fn MaterialPartition::review(
  m : MaterialPartition,
  saved : Array[MaterialChoice],
) -> Array[MaterialChoice?] {
  let votes = Array::makei(m.groups.length(), _ => [])
  for choice in saved {
    let candidates = []
    for j, surfaces in m.supports {
      if surfaces.length() != choice.faces.length() {
        continue
      }
      let used = []
      for seed in choice.faces {
        let found = surfaces.filter(s => m.matches(s, seed))
        guard found is [s] && !used.contains(s.ids[0]) else { break }
        used.push(s.ids[0])
      }
      if used.length() == surfaces.length() {
        candidates.push(j)
      }
    }
    if candidates is [j] {
      votes[j].push(choice)
    }
  }
  votes.map(items => if items is [choice] { Some(choice) } else { None })
}

///|
/// Enumerate the actual volumes shared with the tool, with parametric
/// witnesses on their parent supports. The order is for display only.
pub fn Body::material_regions(
  stock : Body,
  tool : Body,
  previous~ : Array[MaterialChoice] = [],
) -> Array[MaterialRegion] raise {
  let m = material_partition(stock, tool)
  let matches = m.review(previous)
  m.groups.mapi((k, ids) => {
    let body = stitch(ids.map(i => m.common.patch(m.common.faces[i])))
    let faces = m.supports[k].map(s => m.seed(s))
    { body, faces, previous: matches[k], }
  })
}

///|
// Subtract the selected part of the common boundary from the stock.
// Stock rims cancel against the same directed uses of shared material.
// Internal cuts leave reversed traces on the original stock chart.
fn MaterialPartition::subtract(
  m : MaterialPartition,
  choices : Array[MaterialChoice],
) -> Body raise {
  let matched = m.review(choices)
  guard !choices.is_empty() &&
    choices.length() == m.groups.length() &&
    matched.all(x => x is Some(_)) else {
    fail("Material regions changed. Review the selected branches")
  }
  if !choices.any(c => c.remove) {
    return m.stock
  }
  let removed = Array::makei(m.stock.faces.length(), _ => [])
  let caps = []
  let events = []
  for k, ids in m.groups {
    guard matched[k] is Some({ remove: true, .. }) else { continue }
    for i in ids {
      let (tool, parent) = m.origins[i]
      let patch = m.common.patch(m.common.faces[i])
      if tool {
        caps.push({
          ..patch,
          positive: !patch.positive,
          loops: patch.loops.map(w => w.rev().map(c => c.reverse())),
        })
      } else {
        for wire in patch.loops {
          for c in wire {
            removed[parent].push(c)
            events.push(c.at(0))
          }
        }
      }
    }
  }
  let result = []
  let posts = []
  for i, original in m.stock.patches() {
    let loops = original.loops.map(w => {
      let edges = []
      for c in w {
        edges.append(split_curve_at(c, events))
      }
      edges
    })
    if removed[i].is_empty() {
      result.push({ ..original, loops, })
      continue
    }
    let edges = []
    for w in loops {
      edges.append(w)
    }
    for c in removed[i] {
      if edges.search_by(e => e.same(c)) is Some(j) {
        ignore(edges.remove(j))
      } else {
        edges.push(c.reverse())
      }
    }
    if !edges.is_empty() {
      result.append(
        original.domain().spatial_islands(edges, original.positive, posts),
      )
    }
  }
  result.append(caps)
  align_sections(result, posts, [])
  let body = stitch(result)
  ignore(body.solids())
  body
}

///|
/// Cut only the confirmed connected volumes of intersection. Retain
/// the original parametric supports across a folded return.
pub fn Body::trim_material(
  stock : Body,
  tool : Body,
  choices : Array[MaterialChoice],
) -> Body raise {
  material_partition(stock, tool).subtract(choices)
}

///|
pub fn Part::trim_material(
  stock : Part,
  tool : Part,
  choices : Array[MaterialChoice],
) -> Part raise {
  { form: Boundary(stock.body().trim_material(tool.body(), choices)), }
}
