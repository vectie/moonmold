///|
fn xyz(x : Double, y : Double, z : Double) -> Json {
  { "x": Json(x), "y": Json(y), "z": Json(z) }
}

///|
fn moved(x : Double, y : Double, z : Double, body : Json) -> Json {
  ["Move", xyz(x, y, z), body]
}

///|
fn prism(points : Array[(Double, Double)], height : Double) -> Json {
  let trims = points.mapi((i, p) => {
    let q = points[(i + 1) % points.length()]
    ("edge" + i.to_string(), Trim::Line(vec(p.0, p.1, 0), vec(q.0, q.1, 0)))
  })
  ["Extrude", Json(trims), height]
}

///|
fn stock_form(base : Stock, corner : Double, wall : Double) -> Json raise {
  let inner = wall > 0
  match base {
    Cylinder(d, _, h, n) => {
      guard corner == 0 && wall < h && size_ok(d - 2 * wall) else {
        fail("Check cylinder wall")
      }
      if !inner {
        return Json(base)
      }
      moved(0, 0, wall, [
        "Cylinder",
        Json(d - 2 * wall),
        Json(d - 2 * wall),
        Json(h),
        Json(n),
      ])
    }
    Box(width, depth, h) => {
      let w = width - 2 * wall
      let d = depth - 2 * wall
      guard size_ok(w) &&
        size_ok(d) &&
        wall < h &&
        corner.abs() * 2 < width.min(depth) else {
        fail("Check wall or corner size")
      }
      let r = corner - wall
      let c = -corner - (2.0 - 2.0.sqrt()) * wall
      if r >= 0.001 {
        moved(width / 2, depth / 2, wall, [
          "Rounded",
          Json(w),
          Json(d),
          Json(h),
          Json(r),
          32,
        ])
      } else if c >= 0.001 {
        guard 2.0 * c < w.min(d) else { fail("Chamfer too large") }
        moved(
          wall,
          wall,
          wall,
          prism(
            [
              (c, 0),
              (w - c, 0),
              (w, c),
              (w, d - c),
              (w - c, d),
              (c, d),
              (0, d - c),
              (0, c),
            ],
            h,
          ),
        )
      } else if inner {
        moved(wall, wall, wall, ["Box", Json(w), Json(d), Json(h)])
      } else {
        Json(base)
      }
    }
  }
}

///|
fn profile_solid(profile : Profile, h : Double) -> Json {
  match profile {
    Circle(d) => ["Cylinder", Json(d), Json(d), Json(h), 32]
    Rectangle(w, d) =>
      moved(-w / 2, -d / 2, 0, ["Box", Json(w), Json(d), Json(h)])
    Slot(w, d) => {
      let x = (w - d) / 2
      let r = d / 2
      let trims : Array[(String, Trim)] = [
        ("lower", Line(vec(-x, -r, 0), vec(x, -r, 0))),
        ("right", Arc(vec(x, 0, 0), vec(0, -r, 0), vec(r, 0, 0), @math.PI)),
        ("upper", Line(vec(x, r, 0), vec(-x, r, 0))),
        ("left", Arc(vec(-x, 0, 0), vec(0, r, 0), vec(-r, 0, 0), @math.PI)),
      ]
      ["Extrude", Json(trims), h]
    }
  }
}

///|
// Local U,V are the next two world axes in cyclic order. On a negative
// face reverse the depth interval instead of reflecting a right-handed frame.
fn tool(
  key : String,
  p : Plane,
  pos : Centre,
  profile : Profile,
  amount : Double,
  pad : Bool,
) -> Json {
  let e = 0.001.min(p.span / 4)
  let start = if pad {
    if p.positive {
      p.span - e
    } else {
      -amount
    }
  } else if p.positive && amount < p.span {
    p.span - amount
  } else {
    -e
  }
  let height = amount + e
  let u = pos.u - (if p.circular { p.width / 2 } else { 0 })
  let v = pos.v - (if p.circular { p.height / 2 } else { 0 })
  let solid : Json = ["Feature", key, profile_solid(profile, height)]
  if p.axis == 2 && (pos.angle == 0 || profile is Circle(_)) {
    return moved(u, v, start, solid)
  }
  fn coords(x : Double, y : Double, z : Double) -> Json {
    match p.axis {
      0 => xyz(z, x, y)
      1 => xyz(y, z, x)
      _ => xyz(x, y, z)
    }
  }
  let cs = @math.cos(pos.angle)
  let sn = @math.sin(pos.angle)
  [
    "Transform",
    {
      "origin": coords(u, v, start),
      "x": coords(cs, sn, 0),
      "y": coords(-sn, cs, 0),
      "z": coords(0, 0, 1),
    },
    solid,
  ]
}

///|
fn build(tree : Tree) -> Json raise {
  let base = tree.base
  ignore(plane(base, "+Z"))
  let mut solid = Json(base)
  let mut corner = 0.0
  let mut shelled = false
  let mut shaped = false
  let mut count = 0
  for step in tree.steps {
    if !step.enabled {
      continue
    }
    let key = "f" + step.id.to_string()
    match step.operation {
      Round(r) | Chamfer(r) => {
        guard size_ok(r) &&
          corner == 0 &&
          !shelled &&
          !shaped &&
          base is Box(_, _, _) else {
          fail("Place one corner treatment before shell and sketches")
        }
        corner = if step.operation is Round(_) { r } else { -r }
        solid = stock_form(base, corner, 0)
      }
      Shell(wall) => {
        guard size_ok(wall) && !shelled && !shaped else {
          fail("Place one shell before sketches")
        }
        shelled = true
        solid = [
          "Cut",
          solid,
          [["Feature", key, stock_form(base, corner, wall)]],
        ]
      }
      Through(s) | Extrude(s, _) | Pocket(s, _) => {
        shaped = true
        let p = plane(base, s.face)
        let pad = step.operation is Extrude(_, _)
        let amount = match step.operation {
          Pocket(_, h) => {
            guard h < p.span else { fail("Use Through for a full-depth cut") }
            h
          }
          Extrude(_, h) => h
          _ => p.span + 0.001.min(p.span / 4)
        }
        guard size_ok(amount) else { fail("Check extrusion depth") }
        let points = placements(p, s)
        count += points.length()
        guard count <= 128 else { fail("Too many patterned features") }
        let tools = points.mapi((i, pos) => {
          tool(key + "." + i.to_string(), p, pos, s.profile, amount, pad)
        })
        if pad {
          let parts = [solid]
          parts.append(tools)
          solid = ["Join", Json(parts)]
        } else {
          solid = ["Cut", solid, Json(tools)]
        }
      }
    }
  }
  solid
}
