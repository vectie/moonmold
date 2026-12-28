///|
fn cutter_pair() -> Json raise {
  read_source(@fs.read_file_to_string("fixtures/kernel/cutter-pair.scene.json"))
}

///|
fn cutter_shapes(source : Json) -> Array[Json] raise {
  guard source
    is {
      "objects": [
        {
          "shape": [
            "Move",
            { "x": 12, "y": 7, "z": 2, .. },
            ["Cut", _, Array(tools)],
          ],
          ..
        },
      ],
      ..
    } else {
    fail("Lost the placed blank")
  }
  tools
}

///|
test "review a flipped cutter locally, inspect the part and keep the neighbouring pocket" {
  let source = cutter_pair()
  let tools = cutter_shapes(source)
  let d = Desk::open(source)
  let page = d.page(None)
  assert_true(page.contains("Cutter 1") && page.contains("Cutter 2"))
  revision(d, "action=branch&branch=2")
  revision(d, "action=point&px=2&py=2&pz=1.7&weight=1&track=u")
  guard d.pending is Some(Rims(r)) &&
    r.tools == [2] &&
    r.name == "fillet-b" &&
    r.candidates.length() == 2 else {
    fail("Missing second tool")
  }
  assert_eq(r.frame.point(@solid.v(2, 2, 1.7)), @solid.v(21, 10, 5.3))
  let version = d.version
  assert_true(
    try {
      revision(d, "action=show-result")
      false
    } catch {
      _ => true
    },
  )
  assert_eq(d.version, version)
  assert_true(!d.page(None).contains("show-result"))
  revision(d, "action=preview-rim&rim=1")
  guard r.preview is Some((_, next)) && r.detail is Some(_) else {
    fail("Missing pocket preview")
  }
  let local_view = r.view(0).png()
  assert_true(d.page(None).contains("class=marker"))
  revision(d, "action=show-result")
  let result = d.page(None)
  assert_true(result.contains("Cut result") && !result.contains("class=marker"))
  assert_false(r.view(0).png() == local_view)
  revision(d, "action=language")
  revision(d, "action=show-cutter")
  assert_true(d.page(None).contains("切割工具 2"))
  assert_eq(r.view(0).png(), local_view)
  assert_eq(d.model.source, source)
  let revised = cutter_shapes(next.source)
  assert_eq(revised[0], tools[0])
  guard revised[1] is ["Transform", frame, ["Direct", "fillet-b", pick, _, _]] &&
    tools[1] is ["Transform", original, _] else {
    fail("Lost placement")
  }
  assert_eq(frame, original)
  assert_eq(pick, Json(r.candidates[1].key))
  revision(d, "action=accept-rim")
  let applied = d.model.source
  assert_eq(applied, next.source)
  // The 12 by 6 blank is 4.5 high. Each tool starts 0.5 above
  // the entry face, exposing a straight 4 by 4 collar.
  let kept = 12.0 * 6 * 4.5 -
    (61.866470001683 - 4 * 4 * 0.5) -
    (61.425697307849 - 4 * 4 * 0.5)
  assert_true((d.model.parts[0].volume - kept).abs() < 1.0e-8)
  round_trip_volume(d, kept)
  revision(d, "action=undo")
  assert_eq(d.model.source, source)
  revision(d, "action=redo")
  assert_eq(d.model.source, applied)
}

///|
test "repair two distinct cutters in one draft and backtrack without showing the sibling as stock" {
  let source = cutter_pair()
  let d = Desk::open(source)
  let both = read_source(
    source.stringify().replace_all(old="2.633333333333333", new="1.7"),
  )
  d.edit({ "action": "source", "version": "0", "text": both.stringify() })
  guard d.pending is Some(Rims(a)) && a.tools == [1] else {
    fail("Missing first cutter")
  }
  revision(d, "action=preview-rim&rim=0")
  guard a.next is Some((_, next)) && next.tools == [2] && a.detail is Some(mesh) else {
    fail("Missing independent tool")
  }
  assert_true(mesh.vertices.all(p => p.x >= -1.0e-7 && p.x <= 4.0000001))
  assert_true(a.preview is None && !d.page(None).contains("show-result"))
  revision(d, "action=next-rim")
  revision(d, "action=back-rim")
  revision(d, "action=preview-sharp")
  revision(d, "action=next-rim")
  revision(d, "action=preview-rim&rim=1")
  revision(d, "action=show-result")
  assert_true(d.undo.is_empty())
  assert_eq(d.model.source, source)
  revision(d, "action=accept-rim")
  let tools = cutter_shapes(d.model.source)
  assert_true(tools[0] is ["Transform", _, ["Common", _, _]])
  assert_true(tools[1] is ["Transform", _, ["Direct", "fillet-b", ..]])
  assert_eq(d.undo.length(), 1)
  revision(d, "action=undo")
  assert_eq(d.model.source, source)
}
