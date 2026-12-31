///|
test "reopen an imported shared assembly, keep poses on save and compare dimensions by occurrence" {
  let s = open_design("fixtures/geometry/plate-pair.stp", 800, 600)
  let saved = Studio::new(@json.parse(s.journal().stringify()), 800, 600)
  let again = from_step(saved.design.exchange_step(), 800, 600)
  let (same, result, _) = s.design.compare_exchange(again.design)
  assert_true(
    same && result is { "matched": 2, "same_product_paths_and_poses": true, .. },
  )
  let renamed = s.design.exchange_step().replace_all(old="slot", new="instance")
  let changed = from_step(renamed, 800, 600)
  let (strict, _, mapped) = s.design.compare_exchange(changed.design)
  assert_true(!strict && mapped is Some(_))
  let flat = from_step(@scene.step_text(s.design.source.stringify()), 800, 600)
  let check = s.design.compare_exchange(flat.design)
  assert_true(
    !check.0 &&
    check.1
    is {
      "measurements_and_euler": true,
      "same_product_paths_and_poses": false,
      ..
    },
  )
}

///|
test "solved studio assembly exchanges relative poses and rejects a translated occurrence" {
  let s = paired()
  ignore(couple(s))
  let d = s.design
  let text = d.exchange_step()
  assert_true(text.contains("NEXT_ASSEMBLY_USAGE_OCCURRENCE"))
  let returned = from_step(text, 800, 600)
  assert_true(d.compare_exchange(returned.design).0)
  let moved = rebuild(d.timeline.drive(0, 0, Drive(1)), Some(d))
  let delta = d.compare_exchange(moved)
  assert_true(
    !delta.0 &&
    delta.1 is { "matched": 1, "same_product_paths_and_poses": false, .. },
  )
}

///|
test "periodic wall, periodic pair and incompatible exchange remain independent from the journal" {
  let current = paired()
  let original = current.journal()
  for name in ["occt-periodic", "occt-periodic-pair"] {
    let s = open_design("fixtures/kernel/" + name + ".step", 800, 600)
    let again = from_step(s.design.exchange_step(), 800, 600)
    assert_true(s.design.compare_exchange(again.design).0)
  }
  let rejected = try {
    current.drop_step("fixtures/studio/bracket.mold.json")
    false
  } catch {
    _ => true
  }
  assert_true(rejected && current.journal() == original)
  current.drop_step("fixtures/geometry/plate-pair.stp")
  assert_true(current.design.timeline.exchange is Some(_))
  current.action(Undo)
  assert_eq(current.design.source, paired().design.source)
  let incompatible = try {
    ignore(
      from_step(
        "ISO-10303-21; HEADER; ENDSEC; DATA; #1=OPEN_SHELL('',()); ENDSEC; END-ISO-10303-21;",
        800, 600,
      ),
    )
    false
  } catch {
    _ => true
  }
  assert_true(incompatible)
}

///|
test "release two drawing sheets and independent manufacturing candidates for the mounted bracket" {
  let s = open_design("fixtures/studio/issued.mold.json", 800, 600)
  let before = s.design
  let t = before.timeline
  let change = t
    .change(3, Redefine(t.steps[3].op.replace(1, 46)))
    .change(0, Redefine(t.steps[0].op.replace(0, 14)))
  let checks = t.gauges.unwrap() +
    [Clearance(before.parts[0].id, before.parts[1].id)]
  let book = t.book.unwrap()
  let updated = rebuild(
    {
      ..change,
      gauges: Some(checks),
      book: Some({ ..book, revision: book.revision + 1, }),
    },
    Some(before),
  )
  assert_true(updated.findings[0].evidence != before.findings[0].evidence)
  assert_eq(updated.findings.last().unwrap().disposition, "contact")
  assert_true(updated.findings[1].rows[3].2 == "24 mm")
  s.accept(updated)
  if @env.get_env_var("MOONMOLD_STUDIO_EVIDENCE") is Some(dir) {
    @fs.write_string_to_file(
      dir + "/revised.mold.json",
      s.journal().stringify(indent=2) + "\n",
    )
    let out = fresh_file(dir + "/mounted", ".delivery")
    s.deliver(out)
    let manifest = @json.parse(@fs.read_file_to_string(out + "/delivery.json"))
    assert_true(
      manifest
      is {
        "drawings": { "sheet_count": 2, "pdf_and_dxf": true, .. },
        "manufacturing_authority": false,
        ..
      },
    )
    for
      name in [
        "model.step", "product-tree.json", "derived/model.3mf", "derived/model.stl",
        "derived/model.glb", "sheets/set.pdf", "sheets/sheet-1.dxf", "sheets/sheet-2.svg",
      ] {
      assert_true(@fs.path_exists(out + "/" + name))
    }
    let review = @json.parse(@fs.read_file_to_string(out + "/comparison.json"))
    assert_true(review is { "passed": true, "matched": 2, .. })
    let blocked = try {
      s.deliver(out)
      false
    } catch {
      _ => true
    }
    assert_true(blocked)
  }
}

///|
test "desktop exchange controls and workshop fit the smallest window in both languages" {
  let p = Paint::open(900, 600)
  defer p.close()
  let s = paired()
  s.resize(900, 600)
  for zh in [true, false] {
    s.zh = zh
    for
      op in [
        None,
        Some(Command::Drawings),
        Some(Flange),
        Some(Plastic),
        Some(Attach),
        Some(Tolerances),
      ] {
      if op is Some(tool) {
        s.action(OpenTool(tool))
      }
      let controls = s.panel(p)
      if op is None {
        assert_true(controls.any(b => b.action == Deliver))
      }
      for i, b in controls {
        assert_true(
          b.x >= 0 && b.y >= 0 && b.x + b.width <= 900 && b.y + b.height <= 600,
        )
        for j in 0..<i {
          let a = controls[j]
          if a.x < b.x + b.width &&
            a.y < b.y + b.height &&
            b.x < a.x + a.width &&
            b.y < a.y + a.height {
            fail(
              "Overlapping controls at " +
              b.x.to_string() +
              "," +
              b.y.to_string(),
            )
          }
        }
      }
      if zh &&
        op == Some(Flange) &&
        @env.get_env_var("MOONMOLD_STUDIO_EVIDENCE") is Some(dir) {
        @fs.write_bytes_to_file(dir + "/workshop-zh.png", p.canvas.png())
      }
      if op is Some(_) {
        s.action(CommandAction(0))
      }
    }
  }
}
