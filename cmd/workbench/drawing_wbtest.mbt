///|
test "a deleted wall blocks delivery until a named replacement is previewed and applied" {
  let raw = read_source(
    @fs.read_file_to_string("fixtures/kernel/missing-detail.drawings.json"),
  )
  let d = Desk::open(raw)
  guard d.book is Some(book) else { fail("Missing drawing desk") }
  assert_eq(book.current.unresolved, ["part0"])
  assert_eq(book.current.pages(), 0)
  for
    path in [
      "/review.pdf", "/sheet-1.svg", "/drawings.json", "/drawing-plan.json",
    ] {
    assert_eq(book.file(path, 0), None)
  }
  assert_true(d.page(None).contains("panel/loop/drain/0"))
  revision(d, "action=language")
  let page = d.page(None)
  assert_true(page.contains("修复详图") && !page.contains("drawings.zip"))
  let body = book.current.bodies[0]
  let target = body.catalog("part").faces
    .search_by(k => k.owners == [["panel/loop/vent/0"]])
    .unwrap()
  revision(
    d,
    "action=preview&number=MM-CHART&revision=D&section=0.5&detail=f-\{target}",
  )
  assert_eq(book.view().pages(), 2)
  assert_eq(book.current.source, raw)
  assert_eq(book.file("/review.pdf", d.version), None)
  assert_true(
    book.file("/proof.svg?v=\{d.version}", d.version) is Some((_, svg)) &&
    svg.contains("REFERENCE"),
  )
  revision(d, "action=apply")
  let fixed = book.current.source
  assert_true(
    fixed
    is {
      "details": [
        { "reference": { "owners": [["panel/loop/vent/0"]], .. }, .. },
      ],
      ..
    },
  )
  let pdf = book.file("/review.pdf", d.version)
  assert_true(pdf is Some(("application/pdf", data)) && data.has_prefix("%PDF"))
  assert_true(book.bundle().length() > 1024)
  revision(
    d, "action=preview&number=MM-CHART&revision=E&section=0.3&detail=auto",
  )
  assert_true(book.view().source is { "details": [], .. })
  assert_eq(book.file("/review.pdf", d.version), pdf)
  revision(d, "action=discard")
  assert_eq(book.current.source, fixed)
  revision(d, "action=undo")
  assert_eq(book.current.source, raw)
  revision(d, "action=redo")
  assert_eq(book.current.source, fixed)
  let version = d.version
  assert_true(
    try {
      revision(d, "action=preview&number=MM&revision=NO&section=0&detail=auto")
      false
    } catch {
      _ => true
    },
  )
  assert_eq(d.version, version)
  assert_eq(book.view().source, fixed)
}

///|
test "size revisions keep both live guide links and the previous sheets until accepted" {
  let d = sizes_demo("linked-handle")
  revision(d, "action=drawings")
  guard d.book is Some(book) else { fail("Missing linked drawing") }
  let before = book.current.source
  assert_true(
    before
    is {
      "schema": "vectie.moonmold.drawing-plan.v6",
      "section_method": "auto",
      "visibility": "auto",
      "scene": { "links": [_, _], .. },
      ..
    },
  )
  assert_true(book.current.pages() >= 3)
  revision(d, "action=close")
  revision(d, "action=sizes&show=2&n1=95")
  revision(d, "action=drawings")
  assert_true(
    book.draft is Some(next) &&
    next.source != before &&
    next.source is { "scene": { "links": [_, _], .. }, .. },
  )
  assert_eq(book.current.source, before)
  revision(d, "action=apply")
  revision(d, "action=paper&page=2")
  assert_true(
    book.file("/sheet-3.dxf", d.version) is Some(("application/dxf", _)),
  )
  revision(d, "action=close")
  revision(d, "action=sizes&n1=0")
  assert_true(
    try {
      revision(d, "action=drawings")
      false
    } catch {
      _ => true
    },
  )
  assert_false(book.active)
}

///|
test "a custom section follows linked sizes and can return to the original Y plan" {
  let d = sizes_demo("linked-handle")
  revision(d, "action=drawings")
  guard d.book is Some(book) else { fail("Missing drawing") }
  let before = book.current.source
  let base = "action=preview&number=MM-001&revision=A&section=0.5&detail=keep"
  let zero = try {
    revision(d, base + "&nx=0&ny=0&nz=0")
    false
  } catch {
    _ => true
  }
  assert_true(zero && book.draft is None)
  revision(d, base + "&nx=1&ny=0&nz=1")
  let proof = book.view()
  assert_true(
    proof.source
    is {
      "schema": "vectie.moonmold.drawing-plan.v6",
      "section_method": "auto",
      "visibility": "auto",
      "section_normal": { "x": 1, "y": 0, "z": 1, .. },
      "scene": { "links": [_, _], .. },
      ..
    },
  )
  assert_true(d.page(None).contains("Plane offset"))
  revision(d, "action=apply")
  revision(d, base + "&nx=0&ny=1&nz=0")
  assert_eq(book.view().source, before)
  revision(d, "action=discard")
  revision(d, "action=close")
  revision(d, "action=sizes&show=2&n1=95")
  revision(d, "action=drawings")
  assert_true(
    book.view().source
    is {
      "section_normal": { "x": 1, "y": 0, "z": 1, .. },
      "scene": { "links": [_, _], .. },
      ..
    },
  )
  assert_true(book.view().report != proof.report)
}

///|
test "shared sections and signed limits rebase on a guided size with independent undo" {
  let d = sizes_demo("linked-handle")
  revision(d, "action=drawings")
  guard d.book is Some(book) else { fail("Missing drawings") }
  revision(d, "action=part&object=plate")
  let options = "action=preview&number=MM-PLATE&revision=R&detail=keep&nx=0&ny=0&nz=1&position=fixed&offset=97"
  revision(d, options + "&lower2=-0.2&upper2=0.1")
  assert_eq(book.page, 1)
  assert_true(
    book.view().report
    is Some(
      {
        "assembly_section": { "cut": ["grip", "plate"], .. },
        "parts": [
          _,
          {
            "tolerances": [{ "minimum_mm": 99.8, "maximum_mm": 100.1, .. }],
            ..
          },
        ],
        ..
      },
    ),
  )
  revision(d, "action=apply")
  revision(d, "action=close")
  revision(d, "action=sizes&show=2&n1=95")
  revision(d, "action=drawings")
  assert_true(
    book.view().source
    is { "section_offset_mm": 97, "scene": { "links": [_, _], .. }, .. },
  )
  assert_true(
    book.view().report
    is Some(
      {
        "assembly_section": { "missed": ["grip", "plate"], .. },
        "parts": [
          _,
          { "tolerances": [{ "minimum_mm": 94.8, "maximum_mm": 95.1, .. }], .. },
        ],
        ..
      },
    ),
  )
  revision(d, "action=apply")
  let saved = book.current.source
  revision(d, options + "&lower2=&upper2=")
  assert_true(book.view().source is { "tolerances": [], .. })
  assert_eq(book.current.source, saved)
  revision(d, "action=apply")
  revision(d, "action=undo")
  assert_eq(book.current.source, saved)
}

///|
test "removing a stale tolerance only clears the absent measurement" {
  let raw = read_source(
    @fs.read_file_to_string("fixtures/kernel/limits.drawings.json"),
  )
  guard raw is { "tolerances": [Object(t), ..], .. } else {
    fail("Expected limits")
  }
  t["dimension"] = "Length:removed"
  let d = Desk::open(raw)
  guard d.book is Some(book) else { fail("No limit repair") }
  assert_true(d.page(None).contains("Length:removed"))
  assert_eq(book.file("/review.pdf", 0), None)
  revision(d, "action=clear-missing")
  assert_true(
    book.view().source
    is {
      "tolerances": [{ "object": "left", .. }, { "object": "right", .. }],
      ..
    },
  )
  assert_eq(book.current.source, raw)
  revision(d, "action=apply")
  assert_true(book.current.pages() == 10)
  revision(d, "action=undo")
  assert_true(book.current.report is None)
}

///|
test "a linked handle resolves every boundary view before switching to mesh and undoing" {
  let d = sizes_demo("linked-handle")
  revision(d, "action=drawings")
  guard d.book is Some(book) else { fail("Missing drawing") }
  let original = book.current.source
  assert_true(d.page(None).contains("Assembly views"))
  let args = "action=preview&number=MM-001&revision=A&detail=keep&section=0.5&nx=0&ny=1&nz=0&visibility="
  revision(d, args + "boundary")
  guard book.draft is Some(next) &&
    next.report
    is Some(
      {
        "visibility": {
          "policy": "boundary",
          "sampled_views": 0,
          "views": Array(views),
          ..
        },
        ..
      },
    ) else {
    fail("Missing boundary-only handle projection")
  }
  assert_eq(views.length(), 10)
  assert_eq(book.current.source, original)
  revision(d, args + "mesh&section_method=mesh")
  assert_true(
    book.view().source
    is {
      "schema": "vectie.moonmold.drawing-plan.v2",
      "scene": { "links": [_, _], .. },
      ..
    },
  )
  revision(d, "action=apply")
  revision(d, "action=undo")
  assert_eq(book.current.source, original)
}

///|
test "a legacy drawing can preview boundary sections independently of its views" {
  let raw = read_source(
    @fs.read_file_to_string("fixtures/kernel/boundary.drawings.json"),
  )
  let d = Desk::open(raw)
  guard d.book is Some(book) else { fail("Expected a drawing") }
  let args = "action=preview&number=MM-SIGHT&revision=B&position=fixed&detail=keep&nx=0&ny=0&nz=1&visibility=mesh"
  assert_true(d.page(None).contains("Sampled sections"))
  revision(d, args + "&offset=1&section_method=boundary")
  assert_eq(book.current.source, raw)
  assert_true(
    book.view().source
    is {
      "schema": "vectie.moonmold.drawing-plan.v6",
      "visibility": "mesh",
      "section_method": "boundary",
      ..
    },
  )
  let page = d.page(None)
  assert_true(
    page.contains("Boundary sections 2/2") && page.contains("Section area"),
  )
  revision(d, "action=apply")
  let accepted = book.current.source
  revision(d, args + "&offset=0&section_method=boundary")
  assert_true(d.page(None).contains("Boundary sections 2/2"))
  revision(d, "action=discard")
  assert_eq(book.current.source, accepted)
  revision(d, "action=undo")
  assert_eq(book.current.source, raw)
}

///|
test "quartic contacts reopen but an unresolved nearby cut requires automatic mode" {
  let raw = read_source(
    @fs.read_file_to_string("fixtures/kernel/spur-cut.drawings.json"),
  )
  let d = Desk::open(raw)
  guard d.book is Some(book) else { fail("Expected a drawing") }
  let cut = "action=preview&number=MM-SPUR&revision=B&position=fixed&detail=keep&nx=0&ny=0&nz=1&visibility=mesh&offset="
  revision(d, cut + "1.948559670781893&section_method=boundary")
  let view = d.page(None)
  assert_true(view.contains("Boundary sections 2/2"))
  assert_true(
    view.contains("XYZ ≈ 2.5, 6.222") && view.contains("XYZ ≈ 7.5, 6.222"),
  )
  revision(d, "action=apply")
  guard Desk::open(book.current.source).book is Some(copy) else {
    fail("Missing contacts")
  }
  assert_eq(copy.current.report, book.current.report)
  revision(d, "action=undo")
  let args = cut + "1.948559670782093&section_method="
  let refused = try {
    revision(d, args + "boundary")
    false
  } catch {
    _ => true
  }
  assert_true(refused && book.draft is None)
  revision(d, args + "auto")
  assert_true(d.page(None).contains("Sampled sections · panel"))
  revision(d, "action=language")
  assert_true(d.page(None).contains("采样剖面 · panel"))
  revision(d, "action=discard")
  assert_eq(book.current.source, raw)
}

///|
test "a fourth degree gap at the cusp previews and reopens without sampling" {
  check_cusp_revision("quartic", "MM-QUARTIC", 11.609187668756874)
}

///|
test "the coupled cusp previews and reopens without sampling" {
  check_cusp_revision("coupled", "MM-COUPLED", 11.615256030654828)
}

///|
test "a returning cusp keeps both material intervals in the section" {
  check_cusp_revision("third", "MM-THIRD", 28.4311872522324)
}

///|
test "two tangent lobes survive preview, apply, reopen and undo" {
  check_cusp_revision("touch", "MM-TOUCH", 16.65657761291309)
}

///|
test "equal curvature lobes survive preview, apply, reopen and undo" {
  check_cusp_revision("osculating", "MM-OSCULATING", 14.259482619432475)
}

///|
test "two tangent junctions preserve all three lobes on reopening" {
  check_cusp_revision("double", "MM-DOUBLE", 7.69939575404)
}

///|
test "a curved ridge has three lobes with different tangents" {
  check_cusp_revision("bent", "MM-BENT", 7.69939575404)
}

///|
test "a vanishing island reports one isolated contact and two material loops" {
  let raw = read_source(
    @fs.read_file_to_string("fixtures/kernel/bent-cut.drawings.json"),
  )
  let d = Desk::open(raw)
  guard d.book is Some(book) else { fail("Expected a drawing") }
  let args = "action=preview&number=MM-BENT&revision=B&position=fixed&detail=keep&nx=0&ny=0&nz=1&offset=2.001953125&visibility=mesh&section_method=boundary"
  revision(d, args)
  guard book.view().report
    is Some(
      {
        "sections": { "sampled_parts": 0, .. },
        "parts": [
          {
            "section": {
              "loops": [_, _],
              "contacts": [
                {
                  "point": {
                    "x": Number(x, ..),
                    "y": Number(y, ..),
                    "z": Number(z, ..),
                    ..
                  },
                  "sources": ["double/top"],
                  ..
                },
              ],
              "area_mm2": Number(area, ..),
              ..
            },
            ..
          },
          _,
        ],
        ..
      },
    ) else {
    fail("Missing isolated contact")
  }
  assert_true((area - 5.753771012489).abs() < 1.0e-7)
  assert_true(
    (x - 5).abs() + (y - 3.875).abs() + (z - 2.001953125).abs() < 1.0e-11,
  )
  assert_true(d.page(None).contains("Isolated contact"))
  revision(d, "action=language")
  assert_true(d.page(None).contains("孤立接触点"))
  revision(d, "action=apply")
  guard Desk::open(book.current.source).book is Some(copy) else {
    fail("Missing applied cut")
  }
  assert_eq(copy.current.report, book.current.report)
  revision(d, "action=undo")
  assert_eq(book.current.source, raw)
  assert_false(d.page(None).contains("孤立接触点"))
}

///|
fn check_cusp_revision(
  file : String,
  number : String,
  expected : Double,
) -> Unit raise {
  let raw = read_source(
    @fs.read_file_to_string("fixtures/kernel/" + file + "-cut.drawings.json"),
  )
  let d = Desk::open(raw)
  guard d.book is Some(book) else { fail("Expected a drawing") }
  let args = "action=preview&number=" +
    number +
    "&revision=B&position=fixed&detail=keep&nx=0&ny=0&nz=1&offset=2&visibility=mesh&section_method="
  for policy in ["boundary", "auto"] {
    revision(d, args + policy)
    guard book.view().report
      is Some(
        {
          "sections": { "sampled_parts": 0, .. },
          "parts": [
            {
              "section": {
                "area_mm2": Number(area, ..),
                "method": "boundary",
                ..
              },
              ..
            },
            _,
          ],
          ..
        },
      ) else {
      fail("Expected a boundary section")
    }
    assert_true((area - expected).abs() < 1.0e-7)
    assert_eq(book.current.source, raw)
    revision(d, "action=apply")
    guard Desk::open(book.current.source).book is Some(copy) else {
      fail("Missing drawing")
    }
    assert_eq(copy.current.report, book.current.report)
    revision(d, "action=undo")
    assert_eq(book.current.source, raw)
  }
}

///|
test "a varying transverse scale retains the middle lobe after applying a cut" {
  check_cusp_revision("splay", "MM-SPLAY", 7.33027525747)
}

///|
test "the returning branch and the island survive preview and reopening" {
  check_cusp_revision("spur", "MM-SPUR", 16.24560575007548)
}
