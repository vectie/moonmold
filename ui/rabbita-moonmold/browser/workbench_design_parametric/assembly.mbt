///|
// Height is measured to the rim on a case, and between plates on a stack.
// The optional mounting pattern belongs to the assembly, never to one part.
#derive(FromJson, ToJson)
priv struct Assembly {
  family : String
  width : Double
  depth : Double
  height : Double
  base : Double
  lid : Double
  gap : Double
  mounts : Array[Double]
  origin : Array[Double]
}

///|
priv struct Member {
  tree : Tree
  origin : Json
}

///|
fn Assembly::seat(a : Assembly) -> Double {
  if a.family == "plates" {
    a.base + a.height
  } else {
    a.height
  }
}

///|
fn Assembly::members(a : Assembly) -> Array[Member] raise {
  let plates = a.family == "plates"
  guard (plates || a.family == "enclosure") &&
    [a.width, a.depth, a.height, a.base, a.lid].iter().all(size_ok) &&
    a.gap >= 0 &&
    a.gap <= 2000000 &&
    a.origin is [x, y, z] else {
    fail("Check assembly dimensions and gap")
  }
  let w = a.width
  let d = a.depth
  let b = a.base
  let h = a.seat()
  guard plates || (size_ok(h - b) && size_ok(w - 2 * b) && size_ok(d - 2 * b)) else {
    fail("Reduce the wall or increase the case size")
  }
  let parts : Array[Member] = []
  fn part(
    stock : Stock,
    op : Operation?,
    u : Double,
    t : Double,
    elevation : Double,
  ) -> Unit raise {
    guard [x + u, y + t, z + elevation].iter().all(n => n.abs() <= 2000000) else {
      fail("Check assembly origin")
    }
    let steps : Array[Feature] = match op {
      Some(operation) => [{ id: 1, operation, enabled: true, }]
      None => []
    }
    let tree : Tree = {
      base: stock,
      steps,
      next_id: steps.length() + 1,
      rules: [],
    }
    parts.push({ tree, origin: xyz(x + u, y + t, z + elevation), })
  }
  let axes : Array[Centre] = []
  let cover = Box(w, d, a.lid)
  let drill = match a.mounts {
    [] if !plates => None
    [od, bore, inset] => {
      guard size_ok(od) && size_ok(bore) && bore < od else {
        fail("Bore must be smaller than post diameter")
      }
      let wall = if plates { 0.0 } else { b }
      guard inset >= wall + od / 2 && w - 2 * inset >= od && d - 2 * inset >= od else {
        fail("Posts overlap or cross the wall. Adjust inset or diameter")
      }
      let holes = {
        ..centred("+Z", Circle(bore), inset, inset),
        anchor_u: "min",
        anchor_v: "min",
        pattern: Four,
      }
      // Use the actual sketch placements as the only source of support axes.
      axes.append(placements(plane(cover, "+Z"), holes))
      Some(Through(holes))
    }
    _ => fail("Specify four posts with diameter, bore and edge inset")
  }
  if plates {
    part(Box(w, d, b), drill, 0, 0, 0)
  } else {
    part(Box(w, d, h), Some(Shell(b)), 0, 0, 0)
  }
  part(cover, drill, 0, 0, h + a.gap)
  if a.mounts is [od, bore, _] {
    for p in axes {
      part(
        Cylinder(od, od, h - b, 48),
        Some(Through(centred("+Z", Circle(bore), 0, 0))),
        p.u,
        p.v,
        b,
      )
    }
  }
  parts
}

///|
fn compile_assembly(source : Assembly?, p : Proposal) -> Assembly raise {
  guard p.question == "" && !p.steps.is_empty() else {
    fail("Specify assembly dimensions in mm")
  }
  let result = match source {
    None => {
      let first = p.steps[0]
      guard first.args is [width, depth, height, base, lid, gap] &&
        first.op is ("enclosure" | "plates") else {
        fail("Specify assembly dimensions in mm")
      }
      let mounts = match p.steps {
        [_] => []
        [_, { op: "mounts", args: [od, bore, inset], }] => [od, bore, inset]
        _ => fail("Specify four posts with diameter, bore and edge inset")
      }
      Assembly::{
        family: first.op,
        width,
        depth,
        height,
        base,
        lid,
        gap,
        mounts,
        origin: [0, 0, 0],
      }
    }
    Some(old) => {
      let mut a = { ..old, mounts: old.mounts.copy(), }
      let seen : Map[String, Bool] = Map([])
      for step in p.steps {
        guard step.args is [n] && !seen.contains(step.op) else {
          fail("Check the selected target and dimensions")
        }
        seen[step.op] = true
        a = match step.op {
          "width" => { ..a, width: n, }
          "depth" => { ..a, depth: n, }
          "height" => { ..a, height: n, }
          "base" => { ..a, base: n, }
          "lid" => { ..a, lid: n, }
          "gap" => { ..a, gap: n, }
          "diameter" | "bore" | "inset" if a.mounts.length() == 3 => {
            let i = match step.op {
              "diameter" => 0
              "bore" => 1
              _ => 2
            }
            a.mounts[i] = n
            a
          }
          _ => fail("Check the selected target and dimensions")
        }
      }
      guard Json(a) != Json(old) else { fail("No dimension changed") }
      a
    }
  }
  ignore(result.members())
  result
}
