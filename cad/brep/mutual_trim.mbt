///|
// Opposite uses of the same cut disappear when neighbouring regions
// choose the same support. The two surfaces then have no join there.
fn region_wires(cells : Array[SheetRegion], second : Bool) -> Array[Curve] {
  let edges = []
  for region in cells {
    if region.pick.use_second != second {
      continue
    }
    let loops = if second { region.second } else { region.first }
    for wire in loops {
      for c in wire {
        let other = c.reverse()
        if edges.search_by(d => d == other) is Some(i) {
          ignore(edges.remove(i))
        } else {
          edges.push(c)
        }
      }
    }
  }
  edges
}

///|
/// Trim two pads to their common footprint and sew the selected pieces
/// back to the datum. Every region must have one verified material choice.
///
/// ```mbt check
/// test {
///   let f : (@brep.Part, @brep.Part, Array[@brep.RegionPick]) -> @brep.Part raise = @brep.Part::mutual_trim
///   ignore(f)
/// }
/// ```
pub fn Part::mutual_trim(
  first : Part,
  second : Part,
  picks : Array[RegionPick],
) -> Part raise {
  sew_regions(first, second, m => m.resolve(picks, geometric_order=true))
}

///|
/// Retain the chosen material by boundary identity after an edit.
/// Every current key must occur exactly once.
///
/// ```mbt check
/// test {
///   let f : (@brep.Part, @brep.Part, Array[@brep.RegionChoice]) -> @brep.Part raise = @brep.Part::follow_trim
///   ignore(f)
/// }
/// ```
pub fn Part::follow_trim(
  first : Part,
  second : Part,
  choices : Array[RegionChoice],
) -> Part raise {
  sew_regions(first, second, m => m.follow(choices))
}

///|
fn Body::trim_roofs(left : Body, right : Body) -> (Roof, Roof) raise {
  let faces = left.faces + right.faces
  guard faces.search_by(f => f.surface is Spline(_)) is Some(k) &&
    faces[k].surface is Spline(net) else {
    fail("Select two graph pads")
  }
  (left.roof(net), right.roof(net))
}

///|
/// Preview the exact same supports and region identities as follow_trim,
/// before a replacement choice has been made for every cell.
pub fn Body::trim_tracks(
  left : Body,
  right : Body,
) -> Array[(RegionKey, SheetRegion)] raise {
  let (a, b) = left.trim_roofs(right)
  sheet_tracks(a.net, b.net)
}

///|
fn sew_regions(
  first : Part,
  second : Part,
  choose : (TrimMap) -> Array[SheetRegion] raise,
) -> Part raise {
  let (a, b) = first.body().trim_roofs(second.body())
  let m = trim_map(a.net, b.net)
  let chosen = choose(m)
  let x = region_wires(chosen, false)
  let y = region_wires(chosen, true)
  let patches = []
  let base = []
  let aw = spline_wire(a.net)
  let bw = spline_wire(b.net)
  for (c, d, i) in m.rim {
    let first_used = x.contains(c)
    guard first_used != y.contains(d) else { fail("Invalid sheet rim") }
    let e = if first_used { c } else { d }
    let floor = floor_edge(e)
    base.push(floor.reverse())
    let p = e.at(0.5)
    let owners = if !aw[i].same_projection(p) {
      b.sides[i]
    } else if !bw[i].same_projection(p) {
      a.sides[i]
    } else {
      a.sides[i] + b.sides[i]
    }
    patches.push(curtain(floor, e, owners))
  }
  patches.push({
    surface: Plane(base[0].at(0), v(0, 0, -1)),
    positive: true,
    sources: a.base + b.base,
    loops: [base.rev()],
  })
  sew_roof_caps(
    patches,
    a.cap(aw, true).domain(),
    b.cap(bw, true).domain(),
    a.net,
    b.net,
    x,
    y,
    true,
    m.contacts,
  )
}

///|
fn Curve::same_projection(edge : Curve, p : Vec) -> Bool {
  floor_edge(edge).parameter({ ..p, z: 0, }) is Some(_)
}
