///|
fn inspected_mesh(
  p : Part,
) -> (@solid.Mesh, Int32, Double, Double, @solid.Topology) raise {
  let solid = p.shape.mesh()
  let (mesh, repaired, span) = solid.mesh().seal_numerical_gaps()
  let volume = solid.volume()
  let topology = mesh.topology()
  assert_true(
    volume > 0 && (volume - mesh.volume()).abs() < volume * 0.0001,
    msg="mesh volume diverged from solid",
  )
  assert_eq(topology.boundary_edges, 0, msg="open mesh: " + p.part)
  assert_eq(topology.nonmanifold_edges, 0, msg="nonmanifold mesh: " + p.part)
  assert_eq(
    topology.orientation_errors,
    0,
    msg="inconsistent mesh orientation: " + p.part,
  )
  (mesh, repaired, span, volume, topology)
}

///|
/// Validate the whole request, tessellating only requested local definitions.
/// The caller owns placement and the cache for the remaining definitions.
///
/// ```mbt check
/// test {
///   let inspect : (String, Array[String]) -> Json raise = @batch.preview
///   ignore(inspect)
/// }
/// ```
pub fn preview(request : String, names : Array[String]) -> Json raise {
  let (_, parts, envelopes, _, _) = decode(request)
  let pending : Map[String, Bool] = Map([])
  for name in names {
    assert_true(!pending.contains(name), msg="duplicate preview definition")
    pending[name] = true
  }
  let rows : Map[String, Json] = Map([])
  let mut count = 0
  for part in parts {
    if pending.contains(part.part) {
      let (mesh, repairs, span, volume, _) = inspected_mesh(part)
      count += mesh.triangles.length()
      assert_true(count <= 500000, msg="select fewer definitions for preview")
      rows[part.part] = {
        "mesh": @json.ToJson::to_json(mesh),
        "volume_mm3": Json::number(volume),
        "sealed_numerical_loops": Json::number(repairs.to_double()),
        "maximum_sealed_loop_span_mm": Json::number(span),
      }
    }
  }
  for item in envelopes {
    if pending.contains(item.part) {
      let mesh = item.shape.mesh().mesh()
      count += mesh.triangles.length()
      assert_true(count <= 500000, msg="select fewer definitions for preview")
      rows[item.part] = { "mesh": @json.ToJson::to_json(mesh) }
    }
  }
  assert_eq(rows.length(), names.length(), msg="unknown preview definition")
  Json::object(rows)
}
