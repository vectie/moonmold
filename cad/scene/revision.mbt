///|
/// One accepted workbench revision. Retain the current exact values
/// only. Undo history stores source and never chains generations.
pub struct Revision {
  priv exact : Exact
  priv bodies : Array[@brep.Body]
  priv volumes : Array[Double]
  priv retained : Array[Bool]
  step : String
}

///|
/// Return a body, its volume and whether this position kept the
/// previous exact root. Occurrence metadata is independent of geometry.
pub fn Revision::part(
  r : Revision,
  i : Int32,
) -> (@brep.Body, Double, Bool) raise {
  guard r.bodies.get(i) is Some(body) else { fail("Unknown revision part") }
  (body, r.volumes[i], r.retained[i])
}

///|
/// Evaluate the complete scene once, using the last accepted exact
/// program for common subexpressions. STEP still checks every engineering
/// part. Presentation bodies remain available to the viewport only.
pub fn revision(text : String, previous : Revision?) -> Revision raise {
  let scene = decode_scene(text)
  let program = Program::new()
  let roots = scene.objects.map(o => program.lower(o.shape, o.id, 0))
  let retained = []
  let exact = program.evaluate(roots, previous.map(p => p.exact), retained~)
  let bodies = []
  let volumes = []
  let parts = []
  let engineering = []
  for i, o in scene.objects {
    let (body, volume) = if previous is Some(old) && retained[i] {
      (old.bodies[i], old.volumes[i])
    } else {
      let body = exact.boundary(i) catch {
        err => fail(diagnostic(program.sites[roots[i]], err))
      }
      (body, body.properties().volume_mm3)
    }
    bodies.push(body)
    volumes.push(volume)
    if !o.presentation_only {
      parts.push(o)
      engineering.push(body)
    }
  }
  { exact, bodies, volumes, retained, step: encode_step(parts, engineering), }
}
