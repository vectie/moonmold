///|
test "configure keeps independent rows, compiler reuse and isolated errors" {
  let source : Json = {
    "schema": "vectie.moonmold.native-scene.v3",
    "units": "mm",
    "coordinate_frame": "z-up-right-handed",
    "objects": [
      {
        "id": "a",
        "material": "steel",
        "rgb": 7,
        "shape": ["Feature", "stock", ["Box", 12, 8, 2]],
        "presentation_only": false,
      },
      {
        "id": "b",
        "material": "steel",
        "rgb": 8,
        "shape": [
          "Move",
          { "x": 20, "y": 0, "z": 0 },
          ["Feature", "stock", ["Box", 8, 8, 2]],
        ],
        "presentation_only": false,
      },
    ],
    "views": [
      {
        "name": "view",
        "width": 200,
        "height": 200,
        "eye": { "x": 0, "y": 1, "z": 1 },
        "up": { "x": 0, "y": 0, "z": 1 },
        "hide": [],
      },
    ],
  }
  fn change(field : String, n : Double) -> Json {
    { "object": "a", "feature": "stock", "setting": [field, n] }
  }
  let cases : Array[Array[Json]] = [
    [],
    [change("Width", 15), change("Depth", 6)],
    [change("Height", 0)],
    [change("Width", 15), change("Depth", 6)],
    [change("Width", 20), change("Width", 30)],
    [change("Diameter", 10)],
    [{ "object": "a", "feature": "missing", "setting": "Suppress" }],
    [],
  ]
  let rows = cases.mapi((i, r) => {
    ({ "id": "variant" + i.to_string(), "changes": r } : Json)
  })
  let req : Json = {
    "schema": "vectie.moonmold.configurations.v1",
    "source": source,
    "variants": rows,
  }
  guard @scene.configure(req.stringify()) is { "rows": Array(results), .. } else {
    fail("No report")
  }
  assert_eq(results.length(), 8)
  for i, expected in [192.0, 180, 0, 180, 0, 0, 0, 192] {
    if expected == 0 {
      assert_true(results[i] is { "ok": false, "error": String(_), .. })
      assert_false(results[i] is { "scene": _, .. })
      continue
    }
    guard results[i]
      is {
        "ok": true,
        "scene": scene,
        "parts": [
          { "properties": { "volume_mm3": Number(vol, ..), .. }, .. },
          { "properties": { "volume_mm3": Number(other, ..), .. }, .. },
        ],
        "stats": { "analytic_reused": Number(k, ..), .. },
        ..
      } else {
      fail(results[i].stringify())
    }
    assert_true(
      (vol - expected).abs() < 1.0e-8 && (other - 128).abs() < 1.0e-8 && k > 0,
    )
    if i == 0 || i == 7 {
      assert_eq(source, scene)
    }
    if i == 3 {
      assert_true(results[i] is { "stats": { "analytic_executed": 0, .. }, .. })
    }
    let copy = @scene.import_step(@scene.step_text(scene.stringify()))
    guard copy is { "objects": [{ "shape": shape, .. }, _], .. } else {
      fail("Missing occurrence")
    }
    assert_true(
      (@scene.boundary(shape).properties().volume_mm3 - expected).abs() < 1.0e-7,
    )
  }
}
