///|
// A transient index over the monotone fragments of a single UV loop.
// Keep wire order, including the two sides of a stationary knot. A leaf
// identifies the original fragment, never a chord or flattened proxy.
priv struct TrimIndex {
  parts : Array[Side]
  boxes : Array[RegionBox]
  tree : TrimTree
}

///|
priv enum TrimTree {
  Leaf(RegionBox, Int32)
  Branch(RegionBox, TrimTree, TrimTree)
}

///|
fn TrimTree::bounds(tree : TrimTree) -> RegionBox {
  match tree {
    Leaf(box, _) | Branch(box, _, _) => box
  }
}

///|
// Both coordinates are monotone between the extrema isolated by
// checked_parts, so endpoints bound the whole rational image.
fn TrimIndex::monotone(parts : Array[Side]) -> TrimIndex {
  let boxes = parts.map(e => {
    let a = e.curve.at(0)
    let b = e.curve.at(1)
    RegionBox::{
      x0: a.x.min(b.x),
      x1: a.x.max(b.x),
      y0: a.y.min(b.y),
      y1: a.y.max(b.y),
    }
  })
  fn build(lo : Int32, hi : Int32) -> TrimTree {
    if hi - lo == 1 {
      return Leaf(boxes[lo], lo)
    }
    let mid = (lo + hi) / 2
    let left = build(lo, mid)
    let right = build(mid, hi)
    let a = left.bounds()
    let b = right.bounds()
    Branch(
      {
        x0: a.x0.min(b.x0),
        x1: a.x1.max(b.x1),
        y0: a.y0.min(b.y0),
        y1: a.y1.max(b.y1),
      },
      left,
      right,
    )
  }
  { parts, boxes, tree: build(0, parts.length()), }
}

///|
// Translate only the query bounds until a candidate survives. Touching
// endpoints and gaps within modelling tolerance require the exact test.
fn TrimTree::candidates(
  tree : TrimTree,
  box : RegionBox,
  dx : Double,
  out : Array[Int32],
) -> Unit {
  let b = tree.bounds()
  if box.x0 + dx > b.x1 + EPS ||
    box.x1 + dx + EPS < b.x0 ||
    box.y0 > b.y1 + EPS ||
    box.y1 + EPS < b.y0 {
    return
  }
  match tree {
    Leaf(_, i) => out.push(i)
    Branch(_, l, r) => {
      l.candidates(box, dx, out)
      r.candidates(box, dx, out)
    }
  }
}

///|
fn TrimIndex::touches(
  wire : TrimIndex,
  other : TrimIndex,
  dx : Double,
  dy~ : Double = 0,
) -> Bool raise {
  let transform = @solid.translation(v(dx, dy, 0))
  let hits = []
  for i, box in wire.boxes {
    hits.clear()
    other.tree.candidates(
      { ..box, y0: box.y0 + dy, y1: box.y1 + dy, },
      dx,
      hits,
    )
    if hits.is_empty() {
      continue
    }
    let path = wire.parts[i].curve
    let c = if dx == 0 && dy == 0 { path } else { path.placed(transform) }
    for j in hits {
      let mut touch = false
      crossings(c, other.parts[j].curve, _ => touch = true)
      if touch {
        return true
      }
    }
  }
  false
}
