///|
// Capture only the independent dimensions. All sizes share links and formulas.
#derive(ToJson, FromJson)
priv struct Variant {
  name : String
  inputs : Array[Parameter]
}

///|
fn Parameters::capture(t : Parameters, name : String) -> Variant raise {
  ignore(t.values())
  let inputs = t.rows.filter(p => p.source is Fixed(_))
  guard !name.trim().is_empty() && !inputs.is_empty() else {
    fail("Name a size and define its inputs")
  }
  { name, inputs, }
}

///|
fn Variant::apply(v : Variant, table : Parameters) -> Parameters raise {
  let seen = Map([])
  let mut result = table
  for p in v.inputs {
    guard p.source is Fixed(n) &&
      n.is_finite() &&
      !seen.contains(p.name) &&
      table.rows.any(row => {
        row.name == p.name && row.unit == p.unit && row.source is Fixed(_)
      }) else {
      fail(v.name + " / " + p.name + " · incompatible input")
    }
    seen[p.name] = true
    result = result.assign(p)
  }
  result
}

///|
fn check_family(family : Array[Variant], table : Parameters) -> Unit raise {
  let names = Map([])
  for size in family {
    guard !size.name.trim().is_empty() &&
      !names.contains(size.name) &&
      !size.inputs.is_empty() else {
      fail("Name each size once")
    }
    names[size.name] = true
    ignore(size.apply(table))
  }
}

///|
fn Studio::family(s : Studio, dir : String) -> Unit raise {
  let d = s.design
  let t = d.timeline
  guard t.family is Some(sizes) && !sizes.is_empty() else {
    fail("Save at least one size")
  }
  check_family(sizes, t.table())
  guard !@fs.path_exists(dir) else { fail("Choose a new folder") }
  if t.requirements is Some(_) ||
    t.table().rows.any(p => p.source is (AtLeast(_, _) | AtMost(_, _))) {
    for size in sizes {
      try {
        let parameters = size.apply(t.table())
        ignore(rebuild({ ..t, parameters: Some(parameters), }, Some(d)))
      } catch {
        err => fail(size.name + " · " + err.to_string())
      }
    }
  }
  @fs.create_dir(dir)
  let reports : Array[Json] = []
  fn write(file : String, value : Json) -> Unit raise {
    @fs.write_file(
      dir + "/" + file,
      @utf8.encode(value.stringify(indent=2) + "\n")[:],
      create_mode=CreateNew,
    )
  }
  for i, size in sizes {
    let folder = "size-" + (i + 1).to_string()
    try {
      let parameters = size.apply(t.table())
      let model = rebuild({ ..t, parameters: Some(parameters), }, Some(d))
      let book = Board::new(model).book(model, true)
      let issued = {
        ..model,
        timeline: { ..model.timeline, book: Some(book), },
      }
      let instance : Studio = {
        ..s,
        design: issued,
        undo: [],
        redo: [],
        recovery: None,
      }
      instance.deliver(dir + "/" + folder)
      write(folder + "/checks.json", Json(model.findings))
      let travel = model.slider_review()
      if travel is Some(report) {
        write(folder + "/travel.json", report)
      }
      let delta = model.changes(d)
      write(folder + "/changes.json", delta)
      reports.push({
        "name": size.name,
        "directory": folder,
        "parameters": Json(model.timeline.table().values()),
        "checks": Json(model.findings.map(f => f.disposition)),
        "travel": match travel {
          None => Json::null()
          Some({ "unresolved": 0, "overlaps": 0, "interval_reviews": 0, .. }) =>
            "sample"
          Some({ "unresolved": 0, .. }) => "review"
          _ => "unresolved"
        },
        "revision": book.revision,
      })
    } catch {
      err => fail(size.name + " · " + err.to_string())
    }
  }
  write("family.json", {
    "schema": "vectie.moonmold.family.v1",
    "sizes": Json(reports),
    "manufacturing_authority": false,
  })
}
