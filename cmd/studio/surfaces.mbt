///|
#derive(Eq, FromJson, ToJson)
priv enum PatchTool {
  Loft
  Fill
  Bridge
  Stitch
}

///|
#derive(FromJson, ToJson)
priv struct Patch {
  tool : PatchTool
  first : Int32
  count : Int32
  wall : Double
  extension : Double
  pole : Int32
  shift : Vec
  order : Int32
}

///|
fn Patch::surfaces(
  p : Patch,
  t : Timeline,
) -> (@brep.Construction, String) raise {
  guard p.first >= 0 &&
    p.count >= 2 &&
    p.count <= t.sketches().length() - p.first &&
    p.extension >= 0 else {
    fail("Check the range of path sketches")
  }
  let rails = Array::makei(p.count, i => t.path_curve(p.first + i))
  let mut quality = ""
  let sheet = match p.tool {
    Stitch => {
      guard rails.length() % 2 == 0 else {
        fail("Use two ordered paths per face")
      }
      let faces = Array::makei(p.count / 2, i => {
        (
          "face-" + (i + 1).to_string(),
          @brep.Sheet::Rule(rails[2 * i], rails[2 * i + 1]),
          true,
        )
      })
      return (Sewn(faces), "")
    }
    Loft =>
      @nurbs.loft(
        Array::makei(p.count, i => i.to_double() / (p.count - 1).to_double()),
        rails,
      )
    Fill => {
      guard rails is [a, b, c, d] else {
        fail("Use bottom, top, left and right paths")
      }
      @nurbs.fill(a, b, c, d)
    }
    Bridge => {
      guard rails is [a, b, c, d] && p.order >= 0 && p.order <= 2 else {
        fail("Choose four paths and continuity order")
      }
      let start = @nurbs.ruled(a, b)
      let finish = @nurbs.ruled(c, d)
      let strip = start.bridge(
        { side: U1, reversed: false, order: p.order, scale: 1, },
        finish,
        { side: U0, reversed: false, order: p.order, scale: 1, },
      )
      let x = start.continuity(U1, strip, U0, false)
      let y = strip.continuity(U1, finish, U0, false)
      quality = distance_text(x.gap_mm.max(y.gap_mm)) +
        " mm  /  " +
        distance_text(x.angle_deg.max(y.angle_deg)) +
        "°  /  " +
        distance_text(x.curvature_per_mm.max(y.curvature_per_mm)) +
        " /mm"
      strip
    }
  }
  let edited = if p.shift.length() > 0 {
    guard p.tool != Bridge &&
      p.pole >= 0 &&
      p.pole < sheet.net.length() * sheet.net[0].length() else {
      fail("Choose a control point on a loft or fill")
    }
    let net = sheet.net.copy()
    let i = p.pole / net[0].length()
    let j = p.pole % net[0].length()
    net[i] = net[i].copy()
    let point = net[i][j]
    net[i][j] = { ..point, point: point.point.add(p.shift), }
    @nurbs.surface(sheet.u, sheet.v, net)
  } else {
    sheet
  }
  let result = if p.extension > 0 && p.tool != Bridge {
    edited.extended(p.extension)
  } else {
    edited
  }
  guard p.wall != 0 else { fail("Choose a signed nonzero thickness") }
  (SheetSkin(Net(result), p.wall, 0.01), quality)
}

///|
fn Station::patch_edit(a : Station, s : Studio) -> Unit {
  guard s.focus is Some(i) && s.design.timeline.steps[i].op is Skin(p) else {
    return
  }
  a.editing = Some(i)
  a.choices[0] = [PatchTool::Loft, Fill, Bridge, Stitch]
    .search_by(k => k == p.tool)
    .unwrap()
  a.choices[1] = p.order
  a.values[0] = (p.first + 1).to_string()
  a.values[1] = p.count.to_string()
  a.values[2] = p.wall.to_string()
  a.values[3] = p.extension.to_string()
  a.values[4] = (p.pole + 1).to_string()
  a.values[5] = p.shift.x.to_string()
  a.values[6] = p.shift.y.to_string()
  a.values[7] = p.shift.z.to_string()
}

///|
fn Station::patch_build(a : Station, s : Studio) -> Design raise {
  let t = s.design.timeline
  if a.choices[0] >= 4 {
    return a.sheet_build(s)
  }
  let kind = [PatchTool::Loft, Fill, Bridge, Stitch][a.choices[0]]
  let editable = kind is (Loft | Fill)
  let recipe : Patch = {
    tool: kind,
    first: a.index(0),
    count: if kind is (Fill | Bridge) {
      4
    } else {
      a.index(1) + 1
    },
    wall: if kind == Stitch {
      0
    } else {
      a.number(2)
    },
    extension: if editable {
      a.number(3)
    } else {
      0
    },
    pole: if editable {
      a.index(4)
    } else {
      0
    },
    shift: if editable {
      v(a.number(5), a.number(6), a.number(7))
    } else {
      v(0, 0, 0)
    },
    order: a.choices[1],
  }
  let next = if a.editing is Some(i) {
    t.change(i, Redefine(Skin(recipe)))
  } else {
    t.add("part-" + t.next_id(), Skin(recipe))
  }
  rebuild(next, Some(s.design))
}
