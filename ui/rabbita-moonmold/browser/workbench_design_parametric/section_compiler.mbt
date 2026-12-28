///|
// Query inputs are snapshots. Pointer edits mutate arrays in place, so
// retaining the editor's arrays would make an edit compare equal to itself.
priv struct SectionValue {
  handles : Array[@nurbs.Curve]
  edited : @brep.Body?
  sketch : SketchView?
  inputs : Array[Peer]
  voids : Array[Array[V3]]
  extent : (Double, Double)?
  dimensions : Array[(Destination, Double)]
  source : Section
  solution : Solution
  trims : Array[(String, Trim)]
  ring : Array[V3]
  upper : Array[V3]
  shape : Json
  frame : Pose
  datums : Array[MountPoint]
}

///|
priv struct SectionCompiler {
  trim_faces : Map[@brep.Reference, LiveFace]
  materials : Map[Int32, MaterialReview]
  sketches : Map[Int32, SketchView]
  peers : Map[String, Peer]
  mut supports : Map[Int32, Resolved]
  mut values : Map[Int32, SectionValue]
  mut sampled : Int32
  mut lowered : Int32
  mut placed : Int32
}

///|
fn SectionCompiler::new(
  peers~ : Map[String, Peer] = Map([]),
) -> SectionCompiler {
  {
    peers,
    trim_faces: Map([]),
    sketches: Map([]),
    materials: Map([]),
    values: Map([]),
    supports: Map([]),
    sampled: 0,
    lowered: 0,
    placed: 0,
  }
}

///|
fn Section::freeze(s : Section) -> Section {
  let form = match s.form {
    Direct(Chamfer(d, more)) => Direct(Chamfer(d, more.copy()))
    Direct(Fillet(d, more)) => Direct(Fillet(d, more.copy()))
    Loft(h, top) => Loft(h, top.copy())
    Rail(path) => Rail(path.copy())
    SmoothSweep(path, a, k) => SmoothSweep(path.copy(), a, k)
    SmoothLoft(stations) => SmoothLoft(stations.copy())
    GuidedLoft(rows, bends) =>
      GuidedLoft(rows.map(r => { ..r, nodes: r.nodes.copy(), }), bends.copy())
    PathLoft(rows, bends, route) =>
      PathLoft(rows.map(r => { ..r, nodes: r.nodes.copy(), }), bends.copy(), {
        ..route,
        points: route.points.copy(),
      })
    HeightGrid(h, u, w) => HeightGrid(h.copy(), u, w)
    Panel(h, u, w, p) => Panel(h.copy(), u, w, p.freeze())
    Sleeve(rise, p) => Sleeve(rise, p.freeze())
    other => other
  }
  {
    ..s,
    combine: match s.combine {
      Regions(id, picks) => Regions(id, picks.copy())
      Follow(id, choices) => Follow(id, choices.copy())
      Selective(choices) => Selective(choices.copy())
      mode => mode
    },
    nodes: s.nodes.copy(),
    system: s.system.map(sys => sys.copy()),
    drawing: s.drawing.map(d => d.copy()),
    reuse: s.reuse.map(r => { ..r, selected: r.selected.copy(), }),
    links: s.links.map(r => { ..r, drives: r.drives.copy(), }),
    form,
  }
}

///|
fn Section::rib_width(s : Section) -> Double? {
  match s.form {
    Rib(_, w) => Some(w)
    _ => None
  }
}

///|
fn SectionCompiler::query(
  self : SectionCompiler,
  s : Section,
  frame : Pose,
  earlier : Map[Int32, SectionValue],
) -> SectionValue raise {
  let inputs = s.form
    .trim_links()
    .map(link => self.trim_input(link.face, frame))
  let changed = (
      !inputs.is_empty() &&
      self.values.get(s.id).map(old => old.inputs) != Some(inputs)
    ) ||
    (
      s.form.loft_data() is Some((rows, _)) &&
      rows.any(r => {
        if r.sketch is Some(id) {
          guard earlier.get(id) is Some(a) && self.values.get(id) is Some(b) else {
            return true
          }
          a.trims != b.trims || a.source.loft_source() != b.source.loft_source()
        } else {
          false
        }
      })
    )
  let prior = match self.values.get(s.id) {
    Some(old) if old.source.links is None && old.source.drawing is None =>
      Some(old)
    _ => None
  }
  if !changed && prior is Some(old) && s == old.source && frame == old.frame {
    return old
  }
  let (solution, ring, trims) = match prior {
    Some(old) if s.system == old.source.system &&
      s.nodes == old.source.nodes &&
      s.offset == old.source.offset &&
      s.rib_width() == old.source.rib_width() =>
      (old.solution, old.ring, old.trims)
    _ => {
      let sol = s.solve_profile()
      self.sampled += 1
      let trims = []
      (sol, s.samples(resolved=sol.points, trims~), trims)
    }
  }
  let raw = solution.points
  let upper = match s.form {
    Loft(_, nodes) => {
      guard nodes.iter().all(p => p.id < s.cursor) else {
        fail("Check upper section points")
      }
      if prior is Some(old) &&
        old.source.form is Loft(_, top) &&
        top == nodes &&
        s.offset == old.source.offset {
        old.upper
      } else {
        self.sampled += 1
        parallel_curve(contour(nodes), s.offset)
      }
    }
    _ => []
  }
  // Frame changes never affect shape geometry. Reference changes with the
  // same resolved coordinates do not invalidate downstream placements.
  let (shape, edited, handles) = match prior {
    Some(old) if !changed &&
      s.form == old.source.form &&
      s.offset == old.source.offset &&
      s.nodes == old.source.nodes &&
      old.solution.points == raw => (old.shape, old.edited, old.handles)
    _ => {
      self.lowered += 1
      if s.form.loft_data() is Some((rows, bends)) {
        let (form, body, handles) = s.guided_solid(rows, bends, trims, earlier)
        (form, Some(body), handles)
      } else {
        let resolved = { ..s, form: self.resolve_trims(s.form, frame), }
        (resolved.solid(ring, upper, raw, trims), None, [])
      }
    }
  }
  let datums = match prior {
    Some(old) if old.frame == frame &&
      s.form == old.source.form &&
      s.nodes == old.source.nodes &&
      old.solution.points == raw => old.datums
    _ => {
      self.placed += 1
      s.datums(frame, resolved=raw)
    }
  }
  {
    source: s.freeze(),
    sketch: None,
    edited,
    handles,
    solution,
    trims,
    ring,
    upper,
    shape,
    frame,
    datums,
    inputs,
    voids: [],
    extent: None,
    dimensions: [],
  }
}

///|
fn compile_geometry(
  g : Geometry,
  source : Json?,
  base : Tree?,
  session~ : SectionCompiler = SectionCompiler::new(),
  review? : (Section, Json?) -> Unit raise,
  review_pair? : (SectionValue, SectionValue) -> Unit raise,
  review_material? : (SectionValue, Json) -> Unit raise,
) -> (Json, Array[MountPoint]) raise {
  guard g.kind == "geometry" &&
    g.layers.length() > 0 &&
    g.layers.length() <= 24 &&
    g.next > 0 else {
    fail("Check section history")
  }
  let points = seed_points(base)
  let next : Map[Int32, SectionValue] = Map([])
  let supports = Map([])
  let mut body = source
  session.sampled = 0
  session.lowered = 0
  session.placed = 0
  for s in g.layers {
    guard s.id > 0 &&
      s.id < g.next &&
      s.cursor > 0 &&
      s.nodes.iter().all(p => p.id < s.cursor) &&
      !next.contains(s.id) else {
      fail("Duplicate section identity")
    }
    let value = try {
      if s.suggestion is Some(note) && !(s.form is Direct(_)) {
        guard note.model == "qwen3:4b-instruct" &&
          !face_request(note.request).is_empty() &&
          note.request.length() <= 1500 &&
          s.with_freeform_step(note.step) == s else {
          fail("Invalid freeform suggestion")
        }
      }
      if review is Some(check) {
        check(s, body)
      }
      let frame = if s.anchor.has_prefix("topo:") {
        let r = session.resolve(g.id, s, body)
        supports[s.id] = r
        s.placed_on(r.pose)
      } else {
        section_frame(s, points)
      }
      if s.reuse is Some(refs) {
        guard next.get(refs.sketch) is Some(owner) &&
          owner.source.drawing is Some(_) &&
          owner.sketch is Some(view) else {
          fail("Choose an earlier region sketch")
        }
        guard s.drawing is None &&
          s.nodes.is_empty() &&
          s.system is None &&
          s.form is Prism(_, 0) &&
          s.offset == 0 &&
          s.suggestion is None &&
          (s.links is None || (s.links is Some(r) && r.profile is Sketch)) else {
          fail("A shared profile can only select regions")
        }
        session.associate(
          g.id,
          s,
          s.links.unwrap_or(Links::new()),
          frame,
          body,
          shared=view,
        )
      } else if s.form is Direct(op) {
        guard supports.get(s.id) is Some(r) else { fail("Choose a local face") }
        session.edit_face(g.id, s, op, body, r)
      } else {
        match s.links {
          Some(links) => session.associate(g.id, s, links, frame, body)
          None if s.drawing is Some(_) =>
            session.associate(g.id, s, Links::new(), frame, body)
          None => session.query(s, frame, next)
        }
      }
    } catch {
      err => fail("Constraint · g" + s.id.to_string() + " · " + message(err))
    }
    let tool : Json = ["Transform", Json(value.frame), value.shape]
    body = Some(
      match (body, s.combine) {
        (Some(_), Modify) if s.form is Direct(_) => value.shape
        (None, New) => tool
        (Some(a), Add) => ["Join", [a, tool]]
        (Some(a), Remove) => ["Cut", a, [tool]]
        (Some(a), Common) => ["Common", a, tool]
        (Some(a), Selective(choices)) => {
          let draft : Json = ["TrimMaterial", a, tool, Json(choices)]
          if review_material is Some(check) {
            check(value, draft)
          }
          guard !choices.is_empty() else { fail("Choose material regions") }
          draft
        }
        (Some(a), Regions(parent, _)) | (Some(a), Follow(parent, _)) => {
          guard next.length() == 1 &&
            g.layers[0].combine is New &&
            next.get(parent) is Some(start) &&
            start.source.form is HeightGrid(_, _, _) &&
            s.form is HeightGrid(_, _, _) else {
            fail("Select two network pads")
          }
          // Check region identity before a later face feature queries
          // the result. Otherwise that failure hides the repair UI.
          if review_pair is Some(check) {
            check(start, value)
          }
          match s.combine {
            Regions(_, picks) if !picks.is_empty() =>
              ["MutualTrim", a, tool, Json(picks)]
            Follow(_, choices) if !choices.is_empty() =>
              ["FollowTrim", a, tool, Json(choices)]
            _ => fail("Select sheet regions")
          }
        }
        _ => fail("Create one body before combining sections")
      },
    )
    points.append(value.datums)
    next[s.id] = value
  }
  guard body is Some(solid) else { fail("Missing solid") }
  session.values = next
  session.supports = supports
  (solid, points)
}
