///|
test "generated cut and detail follow the bore schedule, repeated dimensions leave an uncovered axis" {
  let s = open_design("fixtures/studio/mounting-rails.mold.json", 800, 600)
  ignore(
    s.propose(read_record("fixtures/studio/rails.configuration.json"), true),
  )
  let d = s.design.revise([DrawingSet("rail")])
  for (name, n) in [("Pilot", 1), ("Mounting", 4)] {
    let a = d.revise([Activate(name)])
    let page = a.timeline.book.unwrap().sheets[1]
    assert_eq(a.schedule("rail").holes.length(), n)
    let svg = page.layout(a, 2, 2, 1).paper.svg()
    assert_true(svg.contains("BORE 1") && svg.contains("A-A"))
    let review = a.drawing_review()
    if !(review
      is {
        "sheets": [
          _,
          {
            "coverage": { "unaccounted": [], "detail_and_section": true, .. },
            "conflicts": [],
            ..
          },
        ],
        ..
      }) {
      fail(review.stringify())
    }
    let marks = page.marks.copy()
    marks[2] = { ..marks[2], view: 0, item: marks[1].item, }
    let b = Design::{
      ..a,
      timeline: {
        ..a.timeline,
        book: Some({ sheets: [{ ..page, marks, }], revision: 1, }),
      },
    }
    assert_true(
      b.drawing_review()
      is {
        "sheets": [
          { "coverage": { "unaccounted": ["Review overall Z"], .. }, .. },
        ],
        ..
      },
    )
  }
}
