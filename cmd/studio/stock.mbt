///|
#derive(FromJson, ToJson)
priv enum Stock {
  Bent(Run)
  Catalog(ShopStock)
  Fold(Double, Double, Double, Double, Double, Double, Double, Bool, Bool)
  Beam(Double, Double, Double, Double, Double, Double)
}

///|
fn Stock::sizes(r : Stock) -> Array[Double] {
  match r {
    Bent(run) => [run.legs.get(0).unwrap_or(0), run.width, run.thickness]
    Catalog(q) => [q.a, q.b, q.c]
    Fold(a, b, w, _, _, _, _, _, _) => [a, b, w]
    Beam(a, w, h, _, _, _) => [a, w, h]
  }
}

///|
fn Stock::resize(r : Stock, i : Int32, value : Double) -> Stock {
  let n = r.sizes()
  n[i] = value
  match r {
    Bent(run) => {
      let legs = run.legs.copy()
      if !legs.is_empty() {
        legs[0] = n[0]
      }
      Bent({ ..run, legs, width: n[1], thickness: n[2], })
    }
    Catalog(q) => Catalog({ ..q, a: n[0], b: n[1], c: n[2], })
    Fold(_, _, _, t, angle, radius, k, relief, corner) =>
      Fold(n[0], n[1], n[2], t, angle, radius, k, relief, corner)
    Beam(_, _, _, t, a, b) => Beam(n[0], n[1], n[2], t, a, b)
  }
}

///|
fn profile_prism(points : Array[Vec], height : Double) -> Json {
  let edges = points.mapi((i, a) => {
    (
      "s" + i.to_string(),
      @brep.Curve::Line(a, points[(i + 1) % points.length()]),
    )
  })
  ["Extrude", Json(edges), Json(height)]
}

///|
fn Stock::compile(
  r : Stock,
  flat : Bool,
  timeline? : Timeline,
) -> (Json, Json) raise {
  match r {
    Bent(run) => run.form(flat)
    Catalog(q) => q.compile(flat, timeline)
    Fold(a, b, w, t, angle, radius, k, relief, corner) => {
      guard a > 0 &&
        b > 0 &&
        w > 0 &&
        t > 0 &&
        angle.abs() <= 180 &&
        angle != 0 &&
        radius > 0 &&
        k >= 0 &&
        k <= 1 else {
        fail("Check flange sizes, angle and K")
      }
      let allowance = angle.abs() * @math.PI / 180 * (radius + k * t)
      let length = a + b + allowance
      let reliefs : Array[Json] = []
      if relief {
        guard a > 4 * t && w > 6 * t else { fail("No edge relief space") }
        for far in [false, true] {
          reliefs.push({
            "leg": 1,
            "along": a - 1.5 * t,
            "width": t,
            "depth": 2.0 * t,
            "far": far,
          })
        }
      }
      let data : Json = {
        "legs": [a, b],
        "width": w,
        "thickness": t,
        "bends": [{ "degrees": angle, "radius": radius, "k": k }],
        "holes": [],
        "reliefs": Json(reliefs),
      }
      let stock : Json = ["FoldedSheet", data, Json(flat)]
      let shape : Json = if corner {
        guard a > 6 * t && w > 6 * t else { fail("Corners consume the flange") }
        let trim = profile_prism(
          [v(-t, -t, 0), v(3 * t, -t, 0), v(-t, 3 * t, 0)],
          3 * t,
        )
        let near : Json = [
          "Move",
          Json(v(0, 2.0 * t, 0)),
          ["Transform", Json(@solid.rx(90)), trim],
        ]
        let far : Json = [
          "Move",
          Json(v(0, -t, w)),
          ["Transform", Json(@solid.rx(-90)), trim],
        ]
        ["Cut", stock, [near, far]]
      } else {
        stock
      }
      (
        shape,
        {
          "kind": "sheet",
          "allowance_mm": allowance,
          "developed_mm": length,
          "width_mm": w,
          "tangent_lengths_mm": [a, b],
          "radius_mm": radius,
          "degrees": angle,
          "k": k,
          "relief_pairs": relief,
          "corner_trims": corner,
        },
      )
    }
    Beam(length, w, h, t, left, right) => {
      guard !flat &&
        w > 0 &&
        h > 0 &&
        t >= 0 &&
        2.0 * t < w.min(h) &&
        left.abs() < 85 &&
        right.abs() < 85 else {
        fail("Check member section and cut angles")
      }
      let start = @math.tan(left * @math.PI / 180)
      let stop = @math.tan(right * @math.PI / 180)
      let infeed = (start.abs() + stop.abs()) * w / 2
      guard length > infeed else { fail("Crossed end cuts") }
      fn prism(width : Double, depth : Double, extra : Double) -> Json {
        let y = width / 2
        let body = profile_prism(
          [
            v(-start * y - extra, -y, 0),
            v(length + stop * y + extra, -y, 0),
            v(length - stop * y + extra, y, 0),
            v(start * y - extra, y, 0),
          ],
          depth,
        )
        ["Move", Json(v(0, 0, (h - depth) / 2)), body]
      }
      let outer = prism(w, h, 0)
      let shape : Json = if t > 0 {
        ["Cut", outer, [prism(w - 2.0 * t, h - 2.0 * t, infeed + 1)]]
      } else {
        outer
      }
      (
        shape,
        {
          "kind": "frame",
          "center_mm": length,
          "blank_mm": length + infeed,
          "ends_degrees": [left, right],
          "width_mm": w,
          "depth_mm": h,
          "wall_mm": t,
        },
      )
    }
  }
}
