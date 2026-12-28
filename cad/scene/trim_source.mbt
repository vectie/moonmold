///|
// Only the current boundary can authorize a pick. Sheet recipes can
// supply p-curves even when refinement changed the original pole count.
fn Form::trim_hints(f : Form, out : Array[@brep.Sheet]) -> Unit {
  match f {
    Freeform(SheetSkin(sheet, _, _)) => out.push(sheet)
    Move(_, inner)
    | Transform(_, inner)
    | Feature(_, inner)
    | Dimensioned(_, inner)
    | Direct(_, _, _, inner)
    | Finish(_, _, _, inner) => inner.trim_hints(out)
    Cut(base, tools) => {
      base.trim_hints(out)
      for tool in tools {
        tool.trim_hints(out)
      }
    }
    Join(parts) =>
      for part in parts {
        part.trim_hints(out)
      }
    Common(a, b)
    | MutualTrim(a, b, _)
    | FollowTrim(a, b, _)
    | TrimMaterial(a, b, _) => {
      a.trim_hints(out)
      b.trim_hints(out)
    }
    _ => ()
  }
}

///|
/// Rebuild a solid and resolve its oriented trim edges in the target frame.
///
/// ```mbt check
/// test {
///   let face : (Json, @brep.Reference, @solid.Frame) -> (
///     @brep.Body,
///     @brep.TrimSource,
///   ) raise = @scene.trim_source
///   ignore(face)
/// }
/// ```
pub fn trim_source(
  shape : Json,
  face : @brep.Reference,
  place : @solid.Frame,
) -> (@brep.Body, @brep.TrimSource) raise {
  let f : Form = @json.from_json(shape)
  guard Json(f) == shape else { fail("Invalid shape fields") }
  let program = Program::new()
  let root = program.lower(f, "support", 0)
  let b = program.boundaries([root])[0]
  let hints = []
  f.trim_hints(hints)
  for hint in hints {
    if (Some(b.trim_source(face.occurrence, face, hint~, place~)) catch {
        _ => None
      })
      is Some(s) {
      return (b, s)
    }
  }
  (b, b.trim_source(face.occurrence, face, place~))
}
