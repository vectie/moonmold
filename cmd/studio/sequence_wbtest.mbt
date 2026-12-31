///|
test "mixed rail edits agree after every reopen and shrink a failing measurement" {
  let project = read_record("fixtures/studio/mounting-rails.mold.json")
  let events : Array[Trial] = @json.from_json(
    read_record("fixtures/studio/rails.sequence.json"),
  )
  let (stage, result) = sequence(project, events)
  guard stage == "pass" else { fail(stage + " " + result.stringify()) }
  let bad : Array[Trial] = [Edit(Set("Pitch", 26)), Reopen, Volume("rail", 1)]
  let (ok, report) = sequence_report(project, bad)
  assert_true(!ok && report is { "reduced": [["Volume", "rail", 1]], .. })
}

///|
test "the real vise preserves its clearances through switches, rejects and reopens" {
  let project = read_record("fixtures/studio/vise.mold.json")
  let events : Array[Trial] = @json.from_json(
    read_record("fixtures/studio/vise.sequence.json"),
  )
  let (status, log) = sequence(project, events)
  if status != "pass" {
    fail(status + " " + log.stringify())
  }
}

///|
test "configuration and mandatory bores are portable revision requests" {
  let s = open_design("fixtures/studio/mounting-rails.mold.json", 800, 600)
  let record = read_record("fixtures/studio/rails.configuration.json")
  let preview = s.propose(record, false)
  assert_true(
    preview
    is {
      "sizes": [
        { "name": "Mounting", "intent": { "effects": Array(a), .. }, .. },
        { "name": "Pilot", "intent": { "effects": Array(b), .. }, .. },
      ],
      ..
    } &&
    a.length() == 8 &&
    b.length() == 2,
  )
  let strict = read_record("fixtures/studio/rails.require.json")
  let d = Studio::new(s.propose(strict, true), 800, 600).design
  assert_true(
    try {
      ignore(rebuild(RevisionEdit::Set("Pitch", 32).plan(d), Some(d)))
      false
    } catch {
      err => err.to_string().contains("missing")
    },
  )
}
