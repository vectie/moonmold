///|
#derive(FromJson, ToJson)
priv enum Detail {
  Rib
  Boss
  Clip
  Lip
  Groove
}

///|
#derive(FromJson, ToJson)
priv struct Molding {
  kind : Detail
  span : Double
  rise : Double
  wall : Double
  u : Double
  w : Double
}

///|
fn Molding::lower(
  r : Molding,
  k : @brep.Reference,
  id : String,
  body : Json,
  d : Design,
) -> Json raise {
  let f = Support::Attached(k).frame(d)
  let frame = { ..f, origin: f.point(v(r.u, r.w, 0)), }
  let a = r.span / 2
  let h = r.rise
  let t = r.wall
  guard a > 0 && h > 0 && t > 0 && t < a else {
    fail("Check detail span, height and wall")
  }
  let eps = t.min(h) * 0.05
  let form : Json = match r.kind {
    Rib | Clip => {
      let points = if r.kind is Rib {
        [v(-a, -eps, 0), v(a, -eps, 0), v(a, 0, 0), v(-a, h, 0)]
      } else {
        guard h > 3 * t else { fail("Clip is too short for hook") }
        [
          v(-t / 2, -eps, 0),
          v(t / 2, -eps, 0),
          v(t / 2, h - 2 * t, 0),
          v(1.5 * t, h - 2 * t, 0),
          v(t / 2, h, 0),
          v(-t / 2, h, 0),
        ]
      }
      let width = if r.kind is Rib { t } else { 2 * a }
      [
        "Move",
        Json(v(0, width / 2, 0)),
        ["Transform", Json(@solid.rx(90)), profile_prism(points, width)],
      ]
    }
    Lip => {
      guard a > 2 * t else { fail("Check lip opening") }
      fn rim(x : Double, y : Double, e : Double) -> Json {
        [
          "Move",
          Json(v(-x, -y, -eps - e)),
          ["Box", Json(2.0 * x), Json(2.0 * y), Json(h + eps + 2 * e)],
        ]
      }
      ["Cut", rim(a, a / 2, 0), [rim(a - t, a / 2 - t, eps)]]
    }
    Boss | Groove => {
      let start = if r.kind is Groove { -h } else { -eps }
      fn ring(radius : Double, offset : Double) -> Json {
        [
          "Move",
          Json(v(0, 0, start - offset)),
          [
            "Cylinder",
            Json(2.0 * radius),
            Json(2.0 * radius),
            Json(h + eps + 2 * offset),
            64,
          ],
        ]
      }
      ["Cut", ring(a, 0), [ring(a - t, eps)]]
    }
  }
  let tool : Json = ["Transform", Json(frame), ["Feature", Json(id), form]]
  if r.kind is Groove {
    ["Cut", body, [tool]]
  } else {
    ["Join", [body, tool]]
  }
}
