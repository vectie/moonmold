///|
// Evaluate each requirement on its participating occurrences. Tool access
// also needs every possible obstacle along the bolt and both approaches.
fn SpatialIndex::verify_requirement(
  idx : SpatialIndex,
  t : Timeline,
  req : Requirement,
) -> Unit raise {
  let ids = match req {
    PinFit(p) => {
      p.measure(id => idx.world(id)).check()
      return
    }
    Fasten(j) => {
      let path = j.path.measure(id => idx.world(id))
      let reach = j.length.max(path.grip_mm) +
        j.tool_length +
        j.tool_radius.max(j.path.diameter / 2) +
        1
      let extent = v(reach, reach, reach)
      idx
      .window(path.start.sub(extent), path.start.add(extent))
      .map(e => e.name)
    }
    Linked(_, _) | VolumeChange(_, _, _, _) => {
      guard idx.order.get(0) is Some(first) else {
        fail("No engineering occurrences")
      }
      [first.name]
    }
    Gap(a, b, _) => [a, b]
    PlanarWall(a, _, _)
    | PatternBoundary(a, _, _)
    | RoundRadius(a, _, _)
    | EndMargin(a, _)
    | BoreSpacing(a, _)
    | InBox(a, _, _)
    | CompleteBores(a, _, _) => [a]
  }
  let scene = idx.load(
    ids.map(id => {
      guard idx.entries.get(id) is Some(e) else {
        fail("Missing occurrence " + id)
      }
      e
    }),
  )
  let lowered = Map([])
  if req is VolumeChange(_, _, _, _) {
    ignore(Timeline::{ ..t, instances: None, }.source(lowered~))
  }
  Design::{ ..scene, timeline: { ..t, requirements: Some([req]), }, lowered, }.validate_fit()
}

///|
priv struct PairMemo {
  a : Entry
  b : Entry
  result : Json
  valid : Bool
}

///|
fn SpatialIndex::verify_layout(
  idx : SpatialIndex,
  t : Timeline,
  memo : Map[(String, String), PairMemo],
) -> (Bool, Json) raise {
  let entries = idx.entries
  let pairs = idx.candidates()
  let issues : Array[Json] = []
  let contacts : Array[Json] = []
  let mut reused = 0
  for (a, b) in pairs {
    let x = entries[a]
    let y = entries[b]
    let row = if memo.get((a, b)) is Some(old) &&
      old.a.pose == x.pose &&
      old.b.pose == y.pose &&
      old.a.root == x.root &&
      old.b.root == y.root {
      reused += 1
      old
    } else {
      let (valid, result) = try {
        let r = idx.world(a).clearance(idx.world(b))
        (
          r.contact != Interference,
          if r.contact == Separated {
            Json::null()
          } else {
            Json(r)
          },
        )
      } catch {
        e => (false, Json::object({ "unknown": Json(e.to_string()) }))
      }
      let record = PairMemo::{ a: x, b: y, valid, result, }
      memo[(a, b)] = record
      record
    }
    if !(row.result is Null) {
      (if row.valid { contacts } else { issues }).push({
        "pair": [a, b],
        "contact": row.result,
      })
    }
  }
  let measured = t.measured(None)
  let requirements = t.requirements.unwrap_or([])
  for r in requirements {
    idx.verify_requirement(measured, r) catch {
      err => issues.push({ "requirement": Json(r), "issue": err.to_string() })
    }
  }
  let ok = issues.is_empty()
  (
    ok,
    {
      "passed": ok,
      "candidates": pairs.length(),
      "reused": reused,
      "checked": pairs.length() - reused,
      "touch": Json(contacts),
      "requirements": requirements.length(),
      "issues": Json(issues),
    },
  )
}
