///|
fn DrawingDesk::edit_control(
  book : DrawingDesk,
  fields : Map[String, String],
  remove : Bool,
) -> Unit raise {
  let review = book.view()
  guard review.source is Object(values) else { fail("Missing drawing plan") }
  let next = values.copy()
  let entries = review.controls.copy()
  let row = fields.get("row").unwrap_or("new")
  let i = if row == "new" {
    entries.length()
  } else {
    let n = @string.parse_int(row)
    guard n >= 0 && entries.get(n) is Some(c) && c.object == book.part else {
      fail("Select a surface control")
    }
    n
  }
  if remove {
    guard i < entries.length() else { fail("Select a surface control") }
    ignore(entries.remove(i))
    next["controls"] = Json(entries)
    book.preview(Json::object(next))
    return
  }
  guard review.objects.search_by(k => k == book.part) is Some(p) else {
    fail("Control part")
  }
  let body = review.bodies[p]
  fn pick(name : String) -> @brep.Reference raise {
    let n = @string.parse_int(fields.get(name).unwrap_or("")) catch {
      _ => fail("Choose a face reference")
    }
    guard n >= 0 && body.catalog("part").faces.get(n) is Some(key) else {
      fail("Choose a face reference")
    }
    if (try body.locate("part", key) == n catch {
        _ => false
      }) {
      key
    } else {
      body.bind("part", Face, n) catch {
        _ => fail("Control anonymous")
      }
    }
  }
  let datum = if fields.get("datum").unwrap_or("") == "" {
    None
  } else {
    Some(pick("datum"))
  }
  let face = pick("face")
  let rule : @scene.SurfaceRule = match fields.get("rule") {
    Some("Profile") => Profile
    Some("Flatness") => Flatness
    Some("Cylindricity") => Cylindricity
    Some("Position") => {
      guard datum is Some(primary) else { fail("Control frame") }
      let secondary = pick("secondary") catch { _ => fail("Control frame") }
      let tertiary = pick("tertiary") catch { _ => fail("Control frame") }
      let x = fields.get("basic_x").unwrap_or("")
      let y = fields.get("basic_y").unwrap_or("")
      let (x_mm, y_mm) = if x == "" && y == "" {
        review.basic_position(book.part, face, primary, secondary, tertiary)
      } else {
        (@string.parse_double(x), @string.parse_double(y)) catch {
          _ => fail("Invalid basic position")
        }
      }
      Position({ secondary, tertiary, x_mm, y_mm, })
    }
    Some("CircularRunout") => CircularRunout
    Some("TotalRunout") => TotalRunout
    Some("Parallelism") => Parallelism
    Some("Perpendicularity") => Perpendicularity
    Some("Angularity") if fields.get("angle").unwrap_or("") == "" => {
      guard datum is Some(base) else { fail("Check control datum") }
      let degrees = review.basic_angle(book.part, face, base)
      guard degrees > 1.0e-7 && degrees < 90 - 1.0e-7 else {
        fail("Invalid basic angle")
      }
      Angularity(degrees)
    }
    Some("Angularity") =>
      Angularity(
        @string.parse_double(fields.get("angle").unwrap_or("")) catch {
          _ => fail("Invalid basic angle")
        },
      )
    _ => fail("Select a surface control")
  }
  let width = @string.parse_double(fields.get("zone").unwrap_or("")) catch {
    _ => fail("Invalid tolerance zone")
  }
  let control : @scene.SurfaceControl = {
    object: book.part,
    face,
    rule,
    zone_mm: width,
    datum,
  }
  if i == entries.length() {
    entries.push(control)
  } else {
    entries[i] = control
  }
  next["controls"] = Json(entries)
  next["schema"] = if rule is (Position(_) | CircularRunout | TotalRunout) ||
    next.get("schema") == Some(Json("vectie.moonmold.drawing-plan.v8")) {
    "vectie.moonmold.drawing-plan.v8"
  } else {
    "vectie.moonmold.drawing-plan.v7"
  }
  // Upgrade by preserving all prior view policies, including explicit mesh.
  for
    (key, value) in [
      ("section_method", ("mesh" : Json)),
      ("visibility", "mesh"),
      ("section_normal", Json(@solid.v(0, 1, 0))),
      ("tolerances", []),
    ] {
    if !next.contains(key) {
      next[key] = value
    }
  }
  book.preview(Json::object(next), control=i)
}
