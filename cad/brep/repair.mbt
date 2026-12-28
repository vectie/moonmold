///|
/// Part-space evidence for choosing between descendants of the same
/// producer. A pick made among siblings must keep proving membership
/// even when all but one disappear.
#derive(Eq, Hash, ToJson, FromJson)
pub struct Witness {
  point : Vec
  direction : Vec
  role : Role
  restricted : Bool
}

///|
pub fn Reference::plain(key : Reference) -> Reference {
  { ..key, witness: None, }
}

///|
fn Domain::interior(d : Domain, p : Vec) -> Bool {
  d.patch.surface.on(p) && !d.border(p) && d.contains(p)
}

///|
// A list pick has no cursor. Try the middle of the chart, then move
// from a boundary into material. In particular the centre of a bored
// plate is often outside its trims.
fn Domain::sample(d : Domain, hint : Vec?) -> Vec? {
  if hint is Some(q) {
    let p = d.point(d.uv(q))
    if d.interior(p) {
      return Some(p)
    }
  }
  let wire = d.patch.loops[0]
  let mut sum = v(0, 0, 0)
  for c in wire {
    sum = sum.add(d.uv(c.at(0.5)))
  }
  let mean = sum.scale(1.0 / wire.length().to_double())
  let p = d.point(mean)
  if d.interior(p) {
    return Some(p)
  }
  for c in wire {
    let a = d.uv(c.at(0.5))
    let t = d.uv(c.at(0.75)).sub(d.uv(c.at(0.25)))
    let n = v(-t.y, t.x, 0)
    for scale in [0.25, 0.025, 0.0025, 0.000025] {
      for sign in [1.0, -1.0] {
        let q = d.point(a.add(n.scale(sign * scale)))
        if d.interior(q) {
          return Some(q)
        }
      }
    }
  }
  None
}

///|
fn Body::orientation(
  b : Body,
  key : Reference,
  i : Int32,
  p : Vec,
) -> Vec raise {
  match key.kind {
    Face => b.patch(b.faces[i]).outward(p)
    Edge => b.datum_at(Edge, i, source=key, pick=p).frame.z
    Vertex => v(0, 0, 1)
  }
}

///|
/// Bind a temporary picker slot to named geometry. The optional cursor
/// only seeds a point on that geometry and cannot select another entity.
pub fn Body::bind(
  b : Body,
  occurrence : String,
  kind : Kind,
  i : Int32,
  hint? : Vec,
) -> Reference raise {
  let names = b.catalog(occurrence)
  let keys = names.entries(kind)
  guard i >= 0 && i < keys.length() else { fail("Choose an entity") }
  let key = keys[i]
  let point = match kind {
    Face => b.patch(b.faces[i]).domain().sample(hint)
    Edge => {
      let c = b.edges[i].curve
      let t = if hint is Some(q) { c.foot(q) } else { 0.5 }
      Some(c.at(if t > EPS && t < 1 - EPS { t } else { 0.5 }))
    }
    Vertex => Some(b.vertices[i])
  }
  guard point is Some(p) else {
    ignore(names.resolve(key))
    return key
  }
  let w : Witness = {
    point: p,
    direction: b.orientation(key, i, p),
    role: b.datum_at(kind, i).role,
    restricted: names.family(key).length() != 1,
  }
  let result = { ..key, witness: Some(w), }
  guard b.binding(occurrence, result).0 == i else { fail("Ambiguous pick") }
  result
}

///|
// A merged patch with a new, independent author cannot be substituted
// for a fragment, even when the point is inside. Require coverage in
// both directions within each incident face.
fn Reference::compatible(a : Reference, b : Reference) -> Bool {
  fn covered(x : Array[String], y : Array[String]) {
    x.all(k => {
      y.any(t => k == t || k.has_prefix(t + "#") || t.has_prefix(k + "#"))
    })
  }
  fn rows(x : Reference, y : Reference) {
    x.owners.all(row => {
      y.owners.any(other => covered(row, other) && covered(other, row))
    })
  }
  b.stable() && rows(a, b) && rows(b, a)
}

///|
/// Candidate filter for explicit repair. Require the same occurrence,
/// seam sense and both producer families, including named fragments.
/// A match alone does not establish membership at the saved point.
pub fn Reference::same_supports(a : Reference, b : Reference) -> Bool {
  a.related(b) && a.compatible(b)
}

///|
// Cutting across a periodic seam adds the two endpoint signatures.
// Keep the generating face and sense. Only a verified pick can use
// this wider candidate set. Legacy names still need the complete key.
fn Catalog::family(c : Catalog, key : Reference) -> Array[Int32] {
  if key.kind is Edge && key.seams is [sense, ..] {
    let out = []
    for i, r in c.edges {
      if r.seams is [other, ..] &&
        other == sense &&
        key.related({ ..r, seams: key.seams, }) {
        out.push(i)
      }
    }
    return out
  }
  c.matches(key)
}

///|
fn Body::retains(
  b : Body,
  key : Reference,
  i : Int32,
  w : Witness,
) -> Bool raise {
  let p = w.point
  let inside = match key.kind {
    Face => b.patch(b.faces[i]).domain().interior(p)
    Edge => {
      let c = b.edges[i].curve
      !near(p, c.at(0)) && !near(p, c.at(1)) && c.parameter(p) is Some(_)
    }
    Vertex => near(b.vertices[i], p)
  }
  guard inside else { return false }
  let datum = b.datum_at(key.kind, i, source=key)
  guard datum.role == w.role else { return false }
  // Earlier trace picks saved the oriented midpoint tangent even
  // for off-centre clicks. Recognize that exact stored direction on
  // reopen, after checking the producer, point and support role.
  (
    key.kind is Edge &&
    b.edges[i].curve is Trace(_) &&
    datum.frame.z == w.direction
  ) ||
  near(b.orientation(key, i, p), w.direction)
}

///|
/// The second result reports a recovery. An ordinary unambiguous name
/// follows dimension changes even when the old point has moved.
pub fn Body::binding(
  b : Body,
  occurrence : String,
  key : Reference,
) -> (Int32, Bool) raise {
  let names = b.catalog(occurrence)
  guard key.witness is Some(w) else { return (names.resolve(key), false) }
  guard key.stable() &&
    key.occurrence == occurrence &&
    (w.direction.length() - 1).abs() <= EPS else {
    fail("Invalid topology witness")
  }
  let candidates = names.family(key)
  let entries = names.entries(key.kind)
  let plain = key.plain()
  if !w.restricted && candidates is [i] && entries[i] == plain {
    guard b.datum_at(key.kind, i).role == w.role else {
      fail("Support type changed")
    }
    return (i, false)
  }
  let kept = candidates.filter(i => {
    key.compatible(entries[i]) && b.retains(key, i, w)
  })
  guard kept is [i] else {
    fail("Pick lost or ambiguous. Select a replacement")
  }
  (i, entries[i] != plain || !w.restricted || candidates.length() == 1)
}

///|
pub fn Body::locate(
  b : Body,
  occurrence : String,
  key : Reference,
) -> Int32 raise {
  b.binding(occurrence, key).0
}

///|
/// Suggest a new pick at the old XY coordinates on a revised height
/// field. A height edit can change both Z and the tangent plane. Only
/// the user can accept this change. Ordinary binding stays unchanged.
///
/// ```mbt check
/// test {
///   let b = @brep.block("plate", 10, 8, 6).body()
///   let key = b.bind("part", Face, 0)
///   assert_true(b.face_at_xy("part", key) is None)
/// }
/// ```
pub fn Body::face_at_xy(
  b : Body,
  occurrence : String,
  key : Reference,
) -> (Int32, Vec)? {
  guard key.kind is Face &&
    key.stable() &&
    key.occurrence == occurrence &&
    key.witness is Some(w) &&
    w.role is Swept &&
    (w.direction.length() - 1).abs() <= EPS else {
    return None
  }
  let names = b.catalog(occurrence)
  let mut found = None
  for i in names.family(key) {
    guard key.compatible(names.faces[i]) && b.faces[i].surface is Spline(s) else {
      continue
    }
    let z = v(0, 0, 1)
    let h = try {
      graph_grid(s)
      transverse(s, z, w.point).0
    } catch {
      _ => return None
    }
    let p = w.point.sub(z.scale(h))
    let patch = b.patch(b.faces[i])
    if !patch.domain().interior(p) {
      continue
    }
    guard found is None && patch.outward(p).z * w.direction.z > 0 else {
      return None
    }
    found = Some((i, p))
  }
  found
}
