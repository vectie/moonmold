///|
extern "c" fn sdl_version() -> Int32 = "SDL_GetVersion"

///|
fn main {
  let args = @env.args()
  if args is [_, "version"] {
    println("vectie.moonmold.studio.v1")
    return
  }
  guard sdl_version() >= 3002000 else { fail("SDL 3.2 or newer is required") }
  let w = 1200 - LEFT - RIGHT
  let h = 760 - TOP - FOOT
  let s = match args {
    [_, "search", path, request, dir] => {
      let input = read_record(request)
      guard input is Object(fields) &&
        fields
        .keys()
        .all(k => {
          ["schema", "inputs", "requirements", "objective", "motion"].contains(
            k,
          )
        }) else {
        fail("Choose a design brief")
      }
      let brief : Brief = @json.from_json(input)
      brief.search(open_design(path, w, h), dir)
      return
    }
    [_, "layout", path, request, dir] => {
      let input = read_record(request)
      guard input
        is { "schema": "vectie.moonmold.layout.v1", "operations": ops, .. } &&
        input is Object(fields) &&
        fields.length() == 2 else {
        fail("Choose a layout request")
      }
      layout_session(
        @json.from_json(read_record(path)),
        @json.from_json(ops),
        dir,
      )
      return
    }
    [_, "page", path, x, y, z, u, r, q, index, out] => {
      let cache : LayoutCache = @json.from_json(read_record(path))
      fn n(s : String) -> Double raise {
        @string.parse_double(s)
      }
      let (scene, count) = cache.page(
        v(n(x), n(y), n(z)),
        v(n(u), n(r), n(q)),
        @string.parse_int(index),
      )
      save_record(out, scene)
      println(count)
      return
    }
    [_, "campaign", first, count, dir] => {
      campaign(@string.parse_int(first), @string.parse_int(count), dir)
      return
    }
    [_, "replay-trial", path, out] => {
      guard read_record(path)
        is { "family": Number(family, ..), "input": row, "exchange": check, .. } &&
        [0.0, 1.0, 2.0, 3.0].contains(family) &&
        check is (True | False) else {
        fail("Choose a campaign case")
      }
      let c : Experiment = @json.from_json(row)
      let (status, detail) = c.trial(family.to_int(), check is True)
      save_record(out, { "outcome": status, "detail": detail })
      guard status == "agree" else { fail(detail) }
      return
    }
    [_, "dependencies", path, out] => {
      save_record(
        out,
        open_design(path, w, h).design.timeline.dependency_report(),
      )
      return
    }
    [_, "stacks", path, tolerance, out] => {
      save_record(
        out,
        open_design(path, w, h).design.hole_stacks(
          @string.parse_double(tolerance),
        ),
      )
      return
    }
    [_, "fastener", path, request, out] => {
      let (ok, report) = open_design(path, w, h).design.fastening(
        @json.from_json(read_record(request)),
      )
      save_record(out, report)
      guard ok else { fail("Review engagement and tool access") }
      return
    }
    [_, "quality", path, out] => {
      save_record(out, open_design(path, w, h).design.timeline.quality())
      return
    }
    [_, "fit", path, request, out] => {
      let p : Passage = @json.from_json(read_record(request))
      let report = open_design(path, w, h).design.passage(p)
      save_record(out, Json(report))
      report.check()
      return
    }
    [_, "motion", path, request, out] => {
      let plan : MotionPlan = @json.from_json(read_record(request))
      save_record(out, plan.compare(open_design(path, w, h).design))
      return
    }
    [_, "recover", path, part, key, out] => {
      let j : Journal = @json.from_json(read_record(path))
      save_record(out, Json(j.recover(part, key)))
      return
    }
    [_, "diagnose", path, out] => {
      let j : Journal = @json.from_json(read_record(path))
      save_record(out, j.isolate())
      return
    }
    [_, "domain", path, name, low, high, count, out] => {
      save_record(
        out,
        open_design(path, w, h).design.domain(
          name,
          @string.parse_double(low),
          @string.parse_double(high),
          @string.parse_int(count),
        ),
      )
      return
    }
    [_, "envelope", path, x, y, z, u, r, q, radius, out] => {
      fn n(s : String) -> Double raise {
        @string.parse_double(s)
      }
      save_record(
        out,
        open_design(path, w, h).design.envelope(
          v(n(x), n(y), n(z)),
          v(n(u), n(r), n(q)),
          n(radius),
        ),
      )
      return
    }
    [_, "walls", path, x, y, z, out] => {
      save_record(
        out,
        open_design(path, w, h).design.survey_walls(
          v(
            @string.parse_double(x),
            @string.parse_double(y),
            @string.parse_double(z),
          ),
        ),
      )
      return
    }
    [_, "reference", path, request, out] => {
      let baseline : Benchmark = @json.from_json(read_record(request))
      let (ok, report) = baseline.verify(open_design(path, w, h).design)
      save_record(out, report)
      guard ok else { fail("Reference discrepancy") }
      return
    }
    [_, "sequence", path, events, out] => {
      let (ok, result) = sequence_report(
        read_record(path),
        @json.from_json(read_record(events)),
      )
      save_record(out, result)
      guard ok else { fail("Sequence differs. See " + out) }
      return
    }
    [_, "merge-window", path, original, edited, dir, .. ids] => {
      apply_window(path, original, edited, dir, ids.to_owned())
      return
    }
    [_, "drawings", path, out] => {
      save_record(out, open_design(path, w, h).design.drawing_review())
      return
    }
    [_, "reach", path, file, out] => {
      let r : Reach = @json.from_json(read_record(file))
      save_record(out, r.study(open_design(path, w, h).design))
      return
    }
    [_, "divide", path, first, second, out] => {
      let patches = open_design(path, w, h).design.timeline.patches()
      guard patches.get(@string.parse_int(first)) is Some(a) &&
        patches.get(@string.parse_int(second)) is Some(b) else {
        fail("Select two sheet indices")
      }
      save_record(out, Json(a.divide(b)))
      return
    }
    [_, "preview", path, file, out] | [_, "revise", path, file, out] => {
      save_record(
        out,
        open_design(path, w, h).propose(read_record(file), args[1] == "revise"),
      )
      return
    }
    [_, "flat", path, part, k, dir] => {
      open_design(path, w, h).design.flat_files(
        part,
        @string.parse_double(k),
        dir,
      )
      return
    }
    [_, "window", path, x, y, z, u, r, w, dir] => {
      fn n(s : String) -> Double raise {
        @string.parse_double(s)
      }
      window_report(path, v(n(x), n(y), n(z)), v(n(u), n(r), n(w)), dir)
      return
    }
    [_, "replay-case", path, report] => {
      let input : Experiment = @json.from_json(
        @json.parse(@fs.read_file_to_string(path), reject_duplicate_keys=true),
      )
      let (phase, evidence) = input.compare()
      let result : Json = {
        "input": Json(input),
        "outcome": phase,
        "evidence": evidence,
      }
      @fs.write_file(
        report,
        @utf8.encode(result.stringify(indent=2))[:],
        create_mode=CreateNew,
      )
      guard phase == "pass" else { fail("Case failed at " + phase) }
      return
    }
    [_, "lab", seed, count, dir] => {
      lab(@string.parse_int(seed), @string.parse_int(count), dir)
      return
    }
    [_, "lineage", path, report] => {
      let j : Journal = @json.from_json(
        @json.parse(@fs.read_file_to_string(path), reject_duplicate_keys=true),
      )
      guard j.schema == BOOK else { fail("Choose a Studio journal") }
      @fs.write_file(
        report,
        @utf8.encode(j.design.trace_references().stringify(indent=2) + "\n")[:],
        create_mode=CreateNew,
      )
      return
    }
    [_, "repair", path, feature, slot, entity, output] => {
      let j : Journal = @json.from_json(
        @json.parse(@fs.read_file_to_string(path), reject_duplicate_keys=true),
      )
      guard j.schema == BOOK else { fail("Choose a Studio journal") }
      let fixed = j.design.repair_pick(
        @string.parse_int(feature) - 1,
        @string.parse_int(slot) - 1,
        @string.parse_int(entity) - 1,
      )
      let ready = rebuild({ ..fixed, cursor: fixed.steps.length(), }, None)
      let result = Journal::{
        ..j,
        design: ready.timeline,
        redo: [],
        undo: j.undo + [j.design],
      }
      @fs.write_file(
        output,
        @utf8.encode(Json(result).stringify(indent=2) + "\n")[:],
        create_mode=CreateNew,
      )
      return
    }
    [_, "open", path] | [_, "snapshot", path, _] => open_design(path, w, h)
    [_, "audit", path, output] => {
      let d = open_design(path, w, h).design
      let t = d.timeline
      let results : Array[Json] = []
      for size in t.family.unwrap_or([]) {
        let row : Json = try {
          let candidate = rebuild(size.configure(t), Some(d))
          { "name": size.name, "intent": candidate.intent_report() }
        } catch {
          err => { "name": size.name, "error": err.to_string() }
        }
        results.push(row)
      }
      let report : Json = {
        "active": d.intent_report(),
        "sizes": Json(results),
      }
      @fs.write_file(
        output,
        @utf8.encode(report.stringify(indent=2) + "\n")[:],
        create_mode=CreateNew,
      )
      return
    }
    [_, "impact", path, name, value, output] => {
      let d = open_design(path, w, h).design
      let next = d.revise([Set(name, @string.parse_double(value))])
      @fs.write_file(
        output,
        @utf8.encode(next.changes(d).stringify(indent=2) + "\n")[:],
        create_mode=CreateNew,
      )
      return
    }
    [_, "link", path, external, part, index, output] => {
      let project = open_design(path, w, h)
      project.linked(
        open_design(external, w, h).design,
        part,
        @string.parse_int(index),
      )
      @fs.write_file(
        output,
        @utf8.encode(project.journal().stringify(indent=2) + "\n")[:],
        create_mode=CreateNew,
      )
      return
    }
    [_, "family", path, dir] => {
      open_design(path, w, h).family(dir)
      return
    }
    [_, "deliver", path, dir] => {
      open_design(path, w, h).deliver(dir)
      return
    }
    [_, "restore-names", original, returned, output] => {
      open_design(original, w, h).restore_names(
        open_design(returned, w, h),
        output,
      )
      return
    }
    [_, "compare", path, other, report] => {
      let original = open_design(path, w, h)
      let incoming = open_design(other, w, h)
      let (ok, result, _) = original.design.compare_exchange(incoming.design)
      @fs.write_file(
        report,
        @utf8.encode(result.stringify(indent=2) + "\n")[:],
        create_mode=CreateNew,
      )
      guard ok else { fail("Exchange changed. See " + report) }
      return
    }
    [_] | [_, "smoke"] | [_, "snapshot", _] => Studio::new(plate(), w, h)
    [_, "new"] => Studio::new(blank(), w, h)
    _ =>
      fail(
        "moonmold-studio [new | search PROJECT REQUEST DIR | reference PROJECT_OR_STEP REQUEST REPORT | dependencies PROJECT REPORT | quality PROJECT REPORT | fit PROJECT REQUEST REPORT | stacks PROJECT TOLERANCE REPORT | fastener PROJECT REQUEST REPORT | diagnose PROJECT REPORT | recover PROJECT PART KEY NEW_PROJECT | domain PROJECT INPUT LO HI DIVISIONS REPORT | walls PROJECT X Y Z REPORT | envelope PROJECT X0 Y0 Z0 X1 Y1 Z1 RADIUS REPORT | motion PROJECT REQUEST REPORT | layout PROJECT REQUEST DIR | page INDEX X0 Y0 Z0 X1 Y1 Z1 PAGE OUT | campaign FIRST COUNT DIR | replay-trial CASE OUT | preview PROJECT REQUEST REPORT | revise PROJECT REQUEST NEW_PROJECT | sequence PROJECT CASE REPORT | reach PROJECT REQUEST REPORT | drawings PROJECT REPORT | divide PROJECT FIRST SECOND REPORT | merge-window PROJECT ORIGINAL EDITED DIR INSTANCE... | open PROJECT_OR_STEP | snapshot [PROJECT_OR_STEP] PNG | replay-case CASE REPORT | lab SEED COUNT DIR | window PROJECT X0 Y0 Z0 X1 Y1 Z1 DIR | flat PROJECT_OR_STEP PART K DIR | lineage PROJECT REPORT | repair PROJECT FEATURE SLOT ENTITY OUTPUT | audit PROJECT REPORT | impact PROJECT NAME VALUE REPORT | link PROJECT EXTERNAL PART INDEX NEW_PROJECT | family PROJECT DIR | deliver PROJECT_OR_STEP DIR | compare PROJECT_OR_STEP RETURNED_STEP REPORT | restore-names SOURCE RETURNED_STEP NEW_STEP | smoke | version]",
      )
  }
  if args is ([_, "snapshot", path] | [_, "snapshot", _, path]) {
    let pixels = Paint::open(1200, 760)
    defer pixels.close()
    ignore(s.panel(pixels))
    @fs.write_bytes_to_file(path, pixels.canvas.png())
    return
  }
  s.start = args is [_, "new"]
  if !(args is [_, "smoke"]) {
    s.recovery = Some(
      fresh_file("MoonMold-Recovery-" + process_id().to_string(), ".mold.json"),
    )
  }
  if args is [_, "smoke"] {
    s.smoke()
  }
  run(s, args is [_, "smoke"])
}
