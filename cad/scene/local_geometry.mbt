///|
/// Lower a single definition for spatial indexing. No tessellation or STEP
/// encoding occurs until a consumer requests an actual view or export.
pub fn local_geometry(source : String) -> @brep.Body raise {
  let scene = decode_scene(source)
  guard scene.objects is [part] && !part.presentation_only else {
    fail("Choose one engineering definition")
  }
  let program = Program::new()
  let root = program.lower(part.shape, part.id, 0)
  let exact = program.evaluate([root], None, retained=[])
  exact.boundary(0)
}
