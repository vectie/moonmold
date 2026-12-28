///|
/// A region is named by its runs on the oriented rectangle, followed
/// by the position of each enclosed loop within its parent. Each rim
/// triple is (side, interval from the start, interval from the end).
#derive(Eq, Hash, ToJson, FromJson)
pub struct RegionKey {
  first_above : Bool
  rim : Array[(Int32, Int32, Int32)]
  path : Array[LoopPosition]
}

///|
/// Counts refer to siblings inside the same parent. Only disjoint
/// projection intervals contribute to the directional counts.
#derive(Eq, Hash, ToJson, FromJson)
pub struct LoopPosition {
  count : Int32
  left : Int32
  right : Int32
  below : Int32
  above : Int32
}

///|
#derive(Eq, Hash, ToJson, FromJson)
pub(all) struct RegionChoice {
  key : RegionKey
  use_second : Bool
}

///|
priv struct RegionBox {
  x0 : Double
  x1 : Double
  y0 : Double
  y1 : Double
}

///|
fn region_box(wire : Array[Curve]) -> RegionBox {
  fn span(axis : Vec) {
    let mut lo = 1.0e60
    let mut hi = -1.0e60
    for edge in wire {
      for t in edge.extrema(axis) {
        let d = edge.at(t).dot(axis)
        lo = lo.min(d)
        hi = hi.max(d)
      }
    }
    (lo, hi)
  }
  let (x0, x1) = span(v(1, 0, 0))
  let (y0, y1) = span(v(0, 1, 0))
  { x0, x1, y0, y1, }
}

///|
// Use the directed incidence of real trim edges. A hole and its
// enclosed region see opposite uses of the same curve. Parameter
// speeds, trace subdivisions and the start of a loop are immaterial.
fn TrimMap::keys(m : TrimMap) -> Array[RegionKey] raise {
  let n = m.cells.length()
  let owners : Map[Curve, Int32] = Map([])
  let holes : Map[Curve, Int32] = Map([])
  let rims : Array[Array[(Int32, Int32, Int32)]] = Array::makei(n, _ => [])
  for i, c in m.cells {
    for edge in c.first[0] {
      owners[edge] = i
    }
    for hole in c.first[1:] {
      for edge in hole {
        holes[edge.reverse()] = i
      }
    }
  }
  let totals = Array::make(4, 0)
  let seen = Array::make(4, 0)
  for (_, _, side) in m.rim {
    totals[side] += 1
  }
  for (edge, _, side) in m.rim {
    guard owners.get(edge) is Some(i) else { fail("Invalid sheet rim") }
    let k = seen[side]
    rims[i].push((side, k, totals[side] - 1 - k))
    seen[side] += 1
  }
  let children = Array::makei(n, _ => [])
  let parent = Array::make(n, -1)
  let boxes : Map[Int32, RegionBox] = Map([])
  let why = "Ambiguous sheet boundaries. Select fixed points"
  for i, cell in m.cells {
    if !rims[i].is_empty() {
      continue
    }
    let wire = cell.first[0]
    guard holes.get(wire[0]) is Some(p) &&
      p != i &&
      wire.all(c => holes.get(c) == Some(p)) else {
      fail(why)
    }
    parent[i] = p
    children[p].push(i)
    boxes[i] = region_box(wire)
  }
  let paths = loop_paths(parent, children, boxes)
  let unique : Map[RegionKey, Bool] = Map([])
  m.cells.mapi((i, c) => {
    let (root, path) = paths[i]
    let key = RegionKey::{
      first_above: c.pick.first_above,
      rim: rims[root],
      path,
    }
    guard !unique.contains(key) else { fail(why) }
    unique[key] = true
    key
  })
}

///|
/// Attach a boundary reference to each region of the current pair.
/// The generated point remains available for drawing and inspection.
///
/// ```mbt check
/// test {
///   let f : (@nurbs.Surface, @nurbs.Surface) -> Array[
///     (@brep.RegionKey, @brep.SheetRegion),
///   ] raise = @brep.sheet_tracks
///   ignore(f)
/// }
/// ```
pub fn sheet_tracks(
  first : @nurbs.Surface,
  second : @nurbs.Surface,
) -> Array[(RegionKey, SheetRegion)] raise {
  let m = trim_map(first, second)
  m.keys().mapi((i, k) => (k, m.cells[i]))
}

///|
fn TrimMap::follow(
  m : TrimMap,
  choices : Array[RegionChoice],
) -> Array[SheetRegion] raise {
  let why = "Sheet regions changed. Select the regions again"
  guard choices.length() == m.cells.length() else { fail(why) }
  let by_key : Map[RegionKey, Bool] = Map([])
  for choice in choices {
    guard !by_key.contains(choice.key) else { fail(why) }
    by_key[choice.key] = choice.use_second
  }
  m
  .keys()
  .mapi((i, k) => {
    guard by_key.get(k) is Some(use_second) else { fail(why) }
    let cell = m.cells[i]
    { ..cell, pick: { ..cell.pick, use_second, }, }
  })
}

///|
// Both graph roofs and independent sheet charts identify enclosed
// siblings by relative order, never by the order in a tracing pass.
fn loop_paths(
  parent : Array[Int32],
  children : Array[Array[Int32]],
  boxes : Map[Int32, RegionBox],
) -> Array[(Int32, Array[LoopPosition])] raise {
  let n = parent.length()
  let steps : Map[Int32, LoopPosition] = Map([])
  for siblings in children {
    for i in siblings {
      let b = boxes[i]
      let mut left = 0
      let mut right = 0
      let mut below = 0
      let mut above = 0
      for j in siblings {
        if i == j {
          continue
        }
        let q = boxes[j]
        if q.x1 <= b.x0 + EPS {
          left += 1
        }
        if q.x0 >= b.x1 - EPS {
          right += 1
        }
        if q.y1 <= b.y0 + EPS {
          below += 1
        }
        if q.y0 >= b.y1 - EPS {
          above += 1
        }
      }
      steps[i] = { count: siblings.length(), left, right, below, above, }
    }
  }
  Array::makei(n, i => {
    let path = []
    let mut root = i
    while parent[root] >= 0 {
      guard path.length() < n else { fail("Cycle in trim ownership") }
      path.push(steps[root])
      root = parent[root]
    }
    (root, path.rev())
  })
}
