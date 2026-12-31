///|
#derive(FromJson, ToJson)
priv struct Series {
  source : String
  features : Array[String]
  mode : Combine
  kind : Int32
  frame : Int32
  columns : Int32
  rows : Int32
  pitch : Double
  spacing : Double
}

///|
fn Series::follows_path(r : Series) -> Bool {
  r.kind == 3 || r.kind == 5
}

///|
fn Series::poses(
  r : Series,
  t : Timeline,
  d : Design,
) -> Array[@solid.Frame] raise {
  let f = if r.frame < 0 || r.follows_path() {
    @solid.identity()
  } else {
    guard t.sketches().get(r.frame) is Some(p) else {
      fail("Choose the frame sketch")
    }
    p.plane.frame(d)
  }
  guard r.columns >= 1 && r.rows >= 1 && r.columns <= 128 / r.rows else {
    fail("Choose 1–128 copies")
  }
  let out = []
  match r.kind {
    5 => return path_poses(t.path_curve(r.frame), r.columns)
    0 =>
      for j in 0..<r.rows {
        for i in 0..<r.columns {
          let n = i + 1
          out.push(
            @solid.translation(
              f.direction(
                v(n.to_double() * r.pitch, j.to_double() * r.spacing, 0),
              ),
            ),
          )
        }
      }
    1 =>
      for i in 1..<=r.columns {
        out.push(f.then(@solid.rz(i.to_double() * r.pitch)).then(f.inverse()))
      }
    2 => {
      let mirror = { ..@solid.identity(), z: v(0, 0, -1), }
      out.push(f.then(mirror).then(f.inverse()))
    }
    3 => {
      let path = t.path_curve(r.frame)
      let origin = path.at(0).point
      for i in 1..<=r.columns {
        out.push(
          @solid.translation(
            path.at(i.to_double() / r.columns.to_double()).point.sub(origin),
          ),
        )
      }
    }
    4 => out.push(@solid.translation(f.direction(v(r.pitch, r.spacing, 0))))
    _ => fail("Unknown pattern")
  }
  out
}

///|
fn Series::operands(
  r : Series,
  prior : Map[(String, String), Lowering],
) -> (Json, Json)? raise {
  if r.features.is_empty() {
    return None
  }
  let group = r.features.map(id => {
    guard prior.get((r.source, id)) is Some(step) else {
      fail("Pattern needs " + id)
    }
    step
  })
  for i in 1..<group.length() {
    guard group[i - 1].output == group[i].input else {
      fail("Choose consecutive features of one part")
    }
  }
  Some((group[0].input, group.last().unwrap().output))
}

///|
fn Series::copy_key(r : Series, id : String, i : Int32) -> String {
  let row = if r.kind == 0 { i / r.columns } else { 0 }
  let col = i - row * r.columns + 1
  id +
  "-copy-" +
  col.to_string() +
  (if row == 0 { "" } else { "-row-" + (row + 1).to_string() })
}

///|
fn Series::lower(
  r : Series,
  t : Timeline,
  doc : Json,
  body : Json,
  id : String,
  prior : Map[(String, String), Lowering],
) -> Json raise {
  let d = evaluate(t, doc, None)
  let seed = if r.operands(prior) is Some((before, after)) {
    fn isolated(shape : Json) -> @brep.Part raise {
      @brep.sew(
        evaluate(t, stock(shape, r.source), None)
        .body(r.source)
        .replica(@solid.identity()),
      )
    }
    if before is Null {
      isolated(after).body()
    } else if r.mode == Subtract {
      isolated(before)
      .scope("before")
      .combine(isolated(after).scope("after"), Cut)
      .body()
    } else {
      isolated(after)
      .scope("after")
      .combine(isolated(before).scope("before"), Cut)
      .body()
    }
  } else {
    d.body(r.source)
  }
  let shapes : Array[Json] = r
    .poses(t, d)
    .mapi((i, pose) => {
      let tag = r.copy_key(id, i)
      ["Feature", Json(tag), ["Imported", Json(seed.replica(pose))]]
    })
  let group : Json = if shapes.length() == 1 {
    shapes[0]
  } else {
    ["Join", Json(shapes)]
  }
  match r.mode {
    Create => group
    Union => ["Join", [body, group]]
    Subtract => ["Cut", body, Json(shapes)]
    Intersect => ["Common", body, group]
  }
}

///|
fn Station::edit_series(a : Station, s : Studio) -> Unit {
  guard s.focus is Some(index) && s.design.timeline.steps[index].op is Repeat(r) else {
    return
  }
  let t = s.design.timeline
  a.editing = Some(index)
  a.choices[0] = r.kind
  a.choices[1] = [Combine::Create, Union, Subtract, Intersect]
    .search_by(m => m == r.mode)
    .unwrap()
  a.values[0] = (s.design.parts.search_by(p => p.id == r.source).unwrap() + 1).to_string()
  a.values[1] = (t.steps
  .search_by(f => f.part == r.source && r.features.get(0) == Some(f.id))
  .unwrap_or(-1) +
  1).to_string()
  a.values[2] = r.features.length().max(1).to_string()
  a.values[3] = r.columns.to_string()
  a.values[4] = r.rows.to_string()
  a.values[5] = r.pitch.to_string()
  a.values[6] = r.spacing.to_string()
  a.values[7] = (r.frame + 1).to_string()
}

///|
fn Station::replicate(a : Station, s : Studio) -> Design raise {
  let t = s.design.timeline
  guard s.design.parts.get(a.index(0)) is Some(src) else {
    fail("Choose a source part")
  }
  let first = @string.parse_int(a.values[1])
  let count = if first == 0 { 0 } else { a.index(2) + 1 }
  guard first >= 0 && count <= t.steps.length() && first <= t.steps.length() else {
    fail("Check step range")
  }
  let features = Array::makei(count, i => {
    guard t.steps.get(first - 1 + i) is Some(f) && f.part == src.id else {
      fail("Select a group on the source part")
    }
    f.id
  })
  let mode = [Combine::Create, Union, Subtract, Intersect][a.choices[1]]
  let series : Series = {
    source: src.id,
    features,
    mode,
    kind: a.choices[0],
    frame: @string.parse_int(a.values[7]) - 1,
    columns: a.index(3) + 1,
    rows: a.index(4) + 1,
    pitch: a.number(5),
    spacing: a.number(6),
  }
  let next = if a.editing is Some(i) {
    guard t.steps[i].op.creates() == (mode == Create) else {
      fail("Keep the output type")
    }
    t.change(i, Redefine(Repeat(series)))
  } else {
    t.add(
      if mode == Create {
        "part-" + t.next_id()
      } else {
        a.key_at(s, 0).occurrence
      },
      Repeat(series),
    )
  }
  rebuild(next, Some(s.design))
}
