///|
test "a proposed guide needs one existing edge in the requested direction" {
  let body = @scene.boundary(["Box", 24, 15, 8])
  let step : Instruction = { op: "guide_edge", args: [24, 15, 0, 24, 15, 8], }
  let (edge, reverse) = guide_endpoints(body, step)
  let line = body.edges[edge]
  let first = if reverse { line.end } else { line.start }
  assert_true(body.vertices[first] == @solid.v(24, 15, 0))
  let back = guide_endpoints(body, { ..step, args: [24, 15, 8, 24, 15, 0], })
  assert_eq(back, (edge, !reverse))
  for
    invalid in [
      { ..step, op: "guide", },
      { ..step, args: [24, 15, 0], },
      { ..step, args: [24, 15, 0, 24, 15, 8.01], },
      { ..step, args: [24, 15, 0, 0, 0, 8], },
    ] {
    let accepted = try {
      ignore(guide_endpoints(body, invalid))
      true
    } catch {
      _ => false
    }
    assert_false(accepted)
  }
  // Two circular arcs have the same endpoints. No implicit tie breaker.
  let cylinder = @scene.boundary(["Cylinder", 20, 20, 12, 32])
  let arc = cylinder.edges.filter(e => {
      cylinder.vertices[e.start].z == cylinder.vertices[e.end].z
    })[0]
  let a = cylinder.vertices[arc.start]
  let b = cylinder.vertices[arc.end]
  let ambiguous = try {
    ignore(
      guide_endpoints(cylinder, {
        ..step,
        args: [a.x, a.y, a.z, b.x, b.y, b.z],
      }),
    )
    false
  } catch {
    e => e.to_string().contains("Several edges")
  }
  assert_true(ambiguous)
}
