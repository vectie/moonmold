///|
// Lift the actual directed sketch edges. Keep circular segments rational
// when a nonuniform station scale turns them into elliptical arcs.
fn section_curves(
  trims : Array[(String, Trim)],
  scale : V3,
) -> Array[@nurbs.Curve] raise {
  guard scale.x > 0 && scale.y > 0 && scale.valid() else {
    fail("Check section scale and height")
  }
  let curves = []
  fn pole(p : V3, w : Double) -> @nurbs.Pole {
    { point: @solid.v(p.x * scale.x, p.y * scale.y, scale.z), weight: w, }
  }
  for (_, trim) in trims {
    match trim {
      Line(a, b) =>
        curves.push(@nurbs.curve(@nurbs.bezier(1), [pole(a, 1), pole(b, 1)]))
      Bezier(a, b, c, d) =>
        curves.push(
          @nurbs.curve(@nurbs.bezier(3), [a, b, c, d].map(p => pole(p, 1))),
        )
      Arc(o, x, y, angle) => {
        let n = (angle * 2 / @math.PI).ceil().to_int().max(1)
        let step = angle / n.to_double()
        let w = @math.cos(step / 2)
        fn point(t : Double, weight : Double) -> @nurbs.Pole {
          pole(
            o
            .plus(x.times(@math.cos(t) / weight))
            .plus(y.times(@math.sin(t) / weight)),
            weight,
          )
        }
        for i in 0..<n {
          let t = i.to_double() * step
          curves.push(
            @nurbs.curve(@nurbs.bezier(2), [
              point(t, 1),
              point(t + step / 2, w),
              point(t + step, 1),
            ]),
          )
        }
      }
    }
  }
  curves
}

///|
fn ShapeOp::freeform(
  op : ShapeOp,
  trims : Array[(String, Trim)],
) -> @brep.Construction raise {
  match op {
    HeightGrid(h, u, w) => network_pad(trims, h, u, w)
    Panel(h, u, w, spec) => spec.construct(network_pad(trims, h, u, w))
    Transition(spec) => {
      let recipe = spec.recipe(trims)
      ignore(recipe.build())
      SheetSkin(recipe, spec.thickness, PANEL_FIT_MM)
    }
    Sleeve(rise, spec) => spec.sleeve(trims, rise)
    SmoothSweep(path, twist, scale) => {
      guard path.length() >= 2 &&
        path.length() <= 64 &&
        path.all(p => p.valid()) &&
        twist.abs() <= 360 &&
        scale > 0 else {
        fail("Use 2–64 path points, positive scale and at most one turn")
      }
      let rail = spline_path(path)
      let x = if rail.at(0).tangent.unit().x.abs() < 0.95 {
        @solid.v(1, 0, 0)
      } else {
        @solid.v(0, 1, 0)
      }
      Spine(
        [0, 1],
        [
          section_curves(trims, vec(1, 1, 0)),
          section_curves(trims, vec(scale, scale, 0)),
        ],
        rail,
        x,
        twist,
        0.01,
      )
    }
    SmoothLoft(stations) => {
      guard stations.length() >= 2 &&
        stations.length() <= 64 &&
        stations[0].z == 0 else {
        fail("Start the loft at height zero")
      }
      for i in 1..<stations.length() {
        guard stations[i].z > stations[i - 1].z else {
          fail("Increase the height at each section")
        }
      }
      let height = stations[stations.length() - 1].z
      Through(
        stations.map(p => p.z / height),
        stations.map(p => section_curves(trims, p)),
        [],
      )
    }
    _ => fail("Choose a spline feature")
  }
}

///|
fn ShapeOp::revise_freeform(op : ShapeOp, step : Instruction) -> ShapeOp raise {
  fn update(
    points : Array[V3],
    i : Double,
    x : Double,
    y : Double,
    z : Double,
  ) -> Array[V3] raise {
    guard i >= 1 &&
      i <= points.length().to_double() &&
      i.floor() == i &&
      vec(x, y, z).valid() else {
      fail("Invalid freeform suggestion")
    }
    let result = points.copy()
    result[i.to_int() - 1] = vec(x, y, z)
    result
  }
  match (op, step.op, step.args) {
    (GuidedLoft(rows, bends), _, _) | (PathLoft(rows, bends, _), "guide", _) =>
      revise_loft(op, rows, bends, step)
    (PathLoft(rows, bends, route), "point", [i, x, y, z]) =>
      PathLoft(rows, bends, {
        ..route,
        points: update(route.points, i, x, y, z),
      })
    (PathLoft(rows, bends, route), "twist", [angle]) if angle.abs() <= 360 =>
      PathLoft(rows, bends, { ..route, twist: angle, })
    (PathLoft(rows, bends, route), "position", [i, percent]) if i.floor() == i &&
      i >= 2 &&
      i <= rows.length().to_double() &&
      percent > 0 &&
      percent < 100 => {
      let copy = rows.copy()
      let j = i.to_int() - 2
      copy[j] = { ..rows[j], z: rows[rows.length() - 1].z * percent / 100, }
      PathLoft(copy, bends, route)
    }
    (HeightGrid(h, u, w) | Panel(h, u, w, _), "height", [i, j, z]) if h.length() ==
      9 &&
      i >= 1 &&
      i <= 3 &&
      i.floor() == i &&
      j >= 1 &&
      j <= 3 &&
      j.floor() == j &&
      z > 0 &&
      z <= 10000 => {
      let heights = h.copy()
      heights[(j.to_int() - 1) * 3 + i.to_int() - 1] = z
      op.grid_edit(heights, u, w)
    }
    (Panel(h, u, w, p), _, _) => Panel(h, u, w, p.revise(step))
    (Transition(spec), _, _) => Transition(spec.revise(step))
    (Sleeve(_, p), "bulge", [rise]) if rise.is_finite() => Sleeve(rise, p)
    (Sleeve(rise, p), _, _) => Sleeve(rise, p.revise(step))
    (SmoothSweep(p, _, s), "twist", [a]) if a.abs() <= 360 =>
      SmoothSweep(p, a, s)
    (SmoothSweep(p, a, _), "end_scale", [k]) if k > 0 && k.is_finite() =>
      SmoothSweep(p, a, k)
    (SmoothSweep(p, a, s), "point", [i, x, y, z]) =>
      SmoothSweep(update(p, i, x, y, z), a, s)
    (SmoothLoft(p), "section", [i, x, y, z]) if x > 0 && y > 0 =>
      SmoothLoft(update(p, i, x, y, z))
    _ => fail("Invalid freeform suggestion")
  }
}

///|
fn Section::with_freeform_step(
  s : Section,
  step : Instruction,
) -> Section raise {
  if step.op == "cut_region" || step.op == "keep_region" {
    guard s.combine is Selective(choices) &&
      step.args is [n] &&
      n >= 1 &&
      n <= choices.length().to_double() &&
      n.floor() == n else {
      fail("Invalid freeform suggestion")
    }
    return s.material_choice(n.to_int() - 1, step.op == "cut_region")
  }
  if step.op == "region" {
    let (parent, count) = match s.combine {
      Regions(id, picks) => (id, picks.length())
      Follow(id, choices) => (id, choices.length())
      _ => fail("Invalid freeform suggestion")
    }
    guard s.form is HeightGrid(_, _, _) &&
      step.args is [n, id] &&
      n >= 1 &&
      n <= count.to_double() &&
      n.floor() == n &&
      (id == parent.to_double() || id == s.id.to_double()) else {
      fail("Invalid freeform suggestion")
    }
    return s.change_region(n.to_int() - 1, id == s.id.to_double())
  }
  { ..s, form: s.form.revise_freeform(step), }
}

///|
fn freeform_suggestion(
  s : Section,
  request : String,
  raw : Json,
) -> Section raise {
  let step = freeform_instruction(raw)
  {
    ..s.with_freeform_step(step),
    suggestion: Some({ request, model: "qwen3:4b-instruct", step, }),
  }
}

///|
fn freeform_instruction(raw : Json) -> Instruction raise {
  guard raw is { "plan": plan, .. } &&
    raw ==
    (
      {
        "schema": "moonmold.freeform-plan.v1",
        "model": "qwen3:4b-instruct",
        "plan": plan,
      } : Json) else {
    fail("Invalid freeform suggestion")
  }
  let p = proposal(plan)
  if p.steps.is_empty() && !p.question.is_empty() {
    fail(p.question)
  }
  guard p.question.is_empty() && p.steps is [step] else {
    fail("Invalid freeform suggestion")
  }
  step
}
