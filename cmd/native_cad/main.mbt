///|
async fn main {
  let args = @env.args()
  if args is [_, "scene-worker"] {
    let compiler = @scene.Compiler::new()
    while @stdio.stdin.text.read_line() is Some(job) {
      let answer : Json = try {
        guard job.strip_prefix(".moonmold-design-") is Some(suffix) &&
          suffix.length() == 6 &&
          suffix.iter().all(c => c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9')) else {
          fail("invalid job id")
        }
        let stats = compiler.build(
          @fs.read_file_to_string(job + "/scene.json"),
          job + "/delivery",
        )
        { "ok": true, "stats": stats }
      } catch {
        err => {
          let message = match err.to_string().split_once(" FAILED: ") {
            Some((_, detail)) => detail.to_owned()
            None => err.to_string()
          }
          { "ok": false, "error": message }
        }
      }
      @stdio.stdout.text.write(answer.stringify() + "\n")
      @async.pause()
    }
    return
  }
  if args is [_, "factory-version"] {
    println(@scene.FACTORY_PROTOCOL)
    return
  }
  if args is [_, "scene-version"] {
    println(@scene.PROTOCOL)
    return
  }
  if args is [_, "version"] {
    println(@batch.PROTOCOL)
    return
  }
  if args is [_, "history", before, after, output] {
    @scene.export_history(before, after, output)
    return
  }
  if args is [_, "recover-sheet", _, _, _] ||
    args is [_, "restore-sheet", _, _, _, _] {
    let (source, step, output) = (args[2], args[3], args[args.length() - 1])
    guard !@fs.path_exists(output) else { fail("Output already exists") }
    let name = if args.length() == 6 { Some(args[4]) } else { None }
    let result = @scene.recover_sheet(
      @fs.read_file_to_string(source),
      @fs.read_file_to_string(step),
      name,
    )
    @fs.write_string_to_file(output, result.stringify())
    return
  }
  guard args is [_, command, input, output] else {
    fail(
      "usage: moonmold-native-cad version | factory-version | factory JOB OUTPUT_DIR | scene-version | scene REQUEST OUTPUT_DIR | sheet-step SCENE OUTPUT_DIR | recover-sheet SCENE INPUT.step REPORT.json | restore-sheet SCENE INPUT.step LOOP OUTPUT.scene.json | sheet-charts RECIPE OUTPUT.json | sheet-joins RECIPE OUTPUT.json | sheet-divide PAIR OUTPUT.json | sheet-face RECIPE OUTPUT.json | material-regions FORM OUTPUT.json | drawings PLAN OUTPUT_DIR | motion PLAN OUTPUT.json | configure TABLE OUTPUT.json | history BEFORE AFTER OUTPUT.json | import-step INPUT.step OUTPUT_DIR | exchange-assembly TREE OUTPUT_DIR | exchange REQUEST OUTPUT_DIR | batch REQUEST OUTPUT_DIR | verify REQUEST OUTPUT_DIR | verify-editable REQUEST OUTPUT_DIR | preview INPUT OUTPUT.json | recipe INPUT OUTPUT.3mf",
    )
  }
  match command {
    "configure"
    | "motion"
    | "material-regions"
    | "sheet-face"
    | "sheet-divide"
    | "sheet-joins"
    | "sheet-charts" => {
      guard !@fs.path_exists(output) else { fail("Report already exists") }
      let source = @fs.read_file_to_string(input)
      let report = match command {
        "motion" => @scene.motion(source)
        "material-regions" => @scene.inspect_material(source)
        "sheet-face" => @scene.inspect_sheet(source)
        "sheet-divide" => @scene.inspect_division(source)
        "sheet-joins" => @scene.inspect_joins(source)
        "sheet-charts" => @scene.inspect_charts(source)
        _ => @scene.configure(source)
      }
      @fs.write_string_to_file(output, report.stringify())
    }
    "sheet-step" => @scene.export_sheet_step(input, output)
    "factory" => @scene.export_factory(input, output)
    "exchange" => @scene.export_exchange(input, output)
    "drawings" => @scene.export_drawings(input, output)
    "exchange-assembly" => @scene.export_assembly(input, output)
    "import-step" => @scene.import_step_file(input, output)
    "scene" => @scene.export_scene(input, output)
    "batch" => @batch.build(input, output)
    "verify" => @batch.verify(input, output)
    "verify-editable" => @batch.verify_editable(input, output)
    "preview" => {
      guard @json.parse(@fs.read_file_to_string(input))
        is { "request": request, "names": names, .. } else {
        fail("expected a batch request and definition names")
      }
      let data = @batch.preview(request.stringify(), @json.from_json(names))
      @fs.write_string_to_file(output, data.stringify())
    }
    "recipe" => @batch.render_recipe(input, output)
    _ => fail("unsupported native CAD operation")
  }
}
