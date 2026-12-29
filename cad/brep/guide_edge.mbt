///|
/// Resolve an edge and its directed start in occurrence coordinates.
/// Require a unique producer for both. Reordering topological slots
/// must not reverse the direction in which a loft follows the edge.
///
/// ```mbt check
/// test {
///   let rail : (@brep.Body, @brep.Reference, @brep.Reference) -> @nurbs.Curve raise = @brep.Body::guide_edge
///   ignore(rail)
/// }
/// ```
pub fn Body::guide_edge(
  body : Body,
  edge : Reference,
  start : Reference,
) -> @nurbs.Curve raise {
  guard edge.kind == Edge &&
    start.kind == Vertex &&
    edge.occurrence == start.occurrence else {
    fail("Choose an edge and its start vertex on one occurrence")
  }
  let names = body.catalog(edge.occurrence)
  let k = names.resolve(edge)
  let i = names.resolve(start)
  let e = body.edges[k]
  guard i == e.start || i == e.end else {
    fail("Start vertex no longer belongs to the guide edge")
  }
  let path = if e.start == i { e.curve } else { e.curve.reverse() }
  planar_edge(path)
}

///|
/// Rebuild a through loft from its authored guides. Numbers refer
/// to one-based inputs in the design, never slots on a generated body.
/// All bindings must specify the same translation field so profiles
/// retain their dimensions and orientation at every station.
///
/// ```mbt check
/// test {
///   let follow : (@brep.Construction, Array[(Int32, @nurbs.Curve)]) -> @brep.Construction raise = @brep.Construction::follow_rails
///   ignore(follow)
/// }
/// ```
pub fn Construction::follow_rails(
  loft : Construction,
  links : Array[(Int32, @nurbs.Curve)],
) -> Construction raise {
  guard loft is Through(ts, rows, guides) &&
    ts.length() == rows.length() &&
    !links.is_empty() &&
    !guides.is_empty() else {
    fail("Choose a guided through loft")
  }
  let seen = Array::make(guides.length(), false)
  let mut anchor = 0
  for i, (k, rail) in links {
    guard k >= 1 && k <= guides.length() && !seen[k - 1] else {
      fail("Missing or duplicate guide " + k.to_string())
    }
    rail.validate()
    seen[k - 1] = true
    if k < links[anchor].0 {
      anchor = i
    }
  }
  let (k, after) = links[anchor]
  let before = guides[k - 1]
  let moved = guides.map(c => c.follow(before, after))
  let shifted = rows.mapi((i, row) => {
    let delta = after.at(ts[i]).point.sub(before.at(ts[i]).point)
    let frame = @solid.translation(delta)
    row.map(c => c.placed(frame))
  })
  let result = Through(ts, shifted, moved)
  result.check_drivers(links)
  result
}

///|
/// Verify that a section solve retained the complete driving curves.
pub fn Construction::check_drivers(
  loft : Construction,
  links : Array[(Int32, @nurbs.Curve)],
) -> Unit raise {
  guard loft is Through(_, _, moved) else {
    fail("Choose a guided through loft")
  }
  for (index, edge) in links {
    guard index > 0 &&
      moved.get(index - 1) is Some(rail) &&
      same_rail(rail, edge) else {
      fail("Conflicting position for guide " + index.to_string())
    }
  }
}
