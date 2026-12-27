///|
// STEP Part 21. Share every edge between adjacent faces. Two semicircles
// give each cylindrical patch a pair of distinct generator edges.
priv struct Step {
  rows : Array[String]
}

///|
fn Step::add(s : Step, entity : String) -> String {
  let key = "#" + (s.rows.length() + 1).to_string()
  s.rows.push(key + "=" + entity + ";")
  key
}

///|
fn step_real(v : Double) -> String {
  let text = v.to_string().to_upper()
  let (base, exponent) = match text.split_once("E") {
    Some((a, b)) => (a.to_owned(), "E" + b.to_owned())
    None => (text, "")
  }
  (if base.contains(".") { base } else { base + "." }) + exponent
}

///|
fn coords(p : @solid.Vec) -> String {
  "(" + [p.x, p.y, p.z].map(step_real).join(",") + ")"
}

///|
fn Step::point(s : Step, p : @solid.Vec) -> String {
  s.add("CARTESIAN_POINT('',\{coords(p)})")
}

///|
fn Step::dir(s : Step, p : @solid.Vec) -> String {
  s.add("DIRECTION('',\{coords(p)})")
}

///|
fn Step::axis(
  s : Step,
  p : @solid.Vec,
  n : @solid.Vec,
  u : @solid.Vec,
) -> String {
  s.add("AXIS2_PLACEMENT_3D('',\{s.point(p)},\{s.dir(n)},\{s.dir(u)})")
}

///|
fn Step::line(s : Step, p : @solid.Vec, q : @solid.Vec) -> String {
  let vec = s.add("VECTOR('',\{s.dir(q.sub(p).unit())},1.)")
  s.add("LINE('',\{s.point(p)},\{vec})")
}

///|
fn Step::edge(s : Step, a : String, b : String, curve : String) -> String {
  s.add("EDGE_CURVE('',\{a},\{b},\{curve},.T.)")
}

///|
fn Step::loop_bound(
  s : Step,
  edges : Array[(String, Bool)],
  outer : Bool,
) -> String {
  let refs = edges.map(pair => {
    let (edge, forward) = pair
    let sense = if forward { ".T." } else { ".F." }
    s.add("ORIENTED_EDGE('',*,*,\{edge},\{sense})")
  })
  let loop_ref = s.add("EDGE_LOOP('',(\{refs.join(",")}))")
  let kind = if outer { "FACE_OUTER_BOUND" } else { "FACE_BOUND" }
  s.add("\{kind}('',\{loop_ref},.T.)")
}

///|
fn Step::solid(s : Step, id : String, b : Boundary) -> String {
  let faces = []
  let f = b.frame
  let z = f.z.scale(b.height)
  let bottom = []
  let top = []
  fn wall(rim : Rim, outer : Bool) {
    let path = match rim {
      Rectangle(w, d) =>
        [
          @solid.v(0, 0, 0),
          @solid.v(w, 0, 0),
          @solid.v(w, d, 0),
          @solid.v(0, d, 0),
        ]
      Disk(c) => [@solid.v(c.x + c.r, c.y, 0), @solid.v(c.x - c.r, c.y, 0)]
    }
    let n = path.length()
    let low = path.map(p => f.point(p))
    let high = low.map(p => p.add(z))
    fn vertex(p : @solid.Vec) -> String {
      s.add("VERTEX_POINT('',\{s.point(p)})")
    }
    let a = low.map(vertex)
    let d = high.map(vertex)
    let side = a.mapi((i, key) => s.edge(key, d[i], s.line(low[i], high[i])))
    let lower = []
    let upper = []
    for i in 0..<n {
      let j = (i + 1) % n
      let (lo, hi, support) = match rim {
        Rectangle(_, _) => {
          let u = low[j].sub(low[i]).unit()
          let at = s.axis(low[i], u.cross(f.z), u)
          (
            s.line(low[i], low[j]),
            s.line(high[i], high[j]),
            s.add("PLANE('',\{at})"),
          )
        }
        Disk(c) => {
          let o = f.point(@solid.v(c.x, c.y, 0))
          let r = step_real(c.r)
          let at = s.axis(o, f.z, f.x)
          let end = s.axis(o.add(z), f.z, f.x)
          (
            s.add("CIRCLE('',\{at},\{r})"),
            s.add("CIRCLE('',\{end},\{r})"),
            s.add("CYLINDRICAL_SURFACE('',\{at},\{r})"),
          )
        }
      }
      let x = s.edge(a[i], a[j], lo)
      let y = s.edge(d[i], d[j], hi)
      lower.push(x)
      upper.push(y)
      let edges = [(x, true), (side[j], true), (y, false), (side[i], false)]
      let bound = s.loop_bound(
        if outer {
          edges
        } else {
          edges.rev().map(e => (e.0, !e.1))
        },
        true,
      )
      let sense = if outer { ".T." } else { ".F." }
      faces.push(s.add("ADVANCED_FACE('',(\{bound}),\{support},\{sense})"))
    }
    bottom.push(
      s.loop_bound(
        (if outer { lower.rev() } else { lower }).map(e => (e, !outer)),
        outer,
      ),
    )
    top.push(
      s.loop_bound(
        (if outer { upper } else { upper.rev() }).map(e => (e, outer)),
        outer,
      ),
    )
  }
  wall(b.rim, true)
  for c in b.bores {
    wall(Disk(c), false)
  }
  fn cap(p : @solid.Vec, n : @solid.Vec, loops : Array[String]) {
    let plane = s.add("PLANE('',\{s.axis(p,n,f.x)})")
    faces.push(s.add("ADVANCED_FACE('',(\{loops.join(",")} ),\{plane},.T.)"))
  }
  cap(f.origin, f.z.scale(-1), bottom)
  cap(f.origin.add(z), f.z, top)
  let shell = s.add("CLOSED_SHELL('',(\{faces.join(",")}))")
  s.add("MANIFOLD_SOLID_BREP('\{id}',\{shell})")
}

///|
fn encode_step(parts : Array[Component], bodies : Array[Boundary]) -> String {
  let s : Step = { rows: [], }
  let app = s.add("APPLICATION_CONTEXT('automotive design')")
  ignore(
    s.add(
      "APPLICATION_PROTOCOL_DEFINITION('international standard','automotive_design',2000,\{app})",
    ),
  )
  let context = s.add("PRODUCT_CONTEXT('',\{app},'mechanical')")
  let product = s.add("PRODUCT('MoonMold','MoonMold','',(\{context}))")
  let formation = s.add("PRODUCT_DEFINITION_FORMATION('','',\{product})")
  let view = s.add(
    "PRODUCT_DEFINITION_CONTEXT('part definition',\{app},'design')",
  )
  let def = s.add("PRODUCT_DEFINITION('design','',\{formation},\{view})")
  let shape = s.add("PRODUCT_DEFINITION_SHAPE('','',\{def})")
  let mm = s.add("(LENGTH_UNIT() NAMED_UNIT(*) SI_UNIT(.MILLI.,.METRE.))")
  let rad = s.add("(NAMED_UNIT(*) PLANE_ANGLE_UNIT() SI_UNIT($,.RADIAN.))")
  let sr = s.add("(NAMED_UNIT(*) SI_UNIT($,.STERADIAN.) SOLID_ANGLE_UNIT())")
  let tol = s.add(
    "UNCERTAINTY_MEASURE_WITH_UNIT(LENGTH_MEASURE(1.E-7),\{mm},'distance_accuracy_value','')",
  )
  let geo = s.add(
    "(GEOMETRIC_REPRESENTATION_CONTEXT(3) GLOBAL_UNCERTAINTY_ASSIGNED_CONTEXT((\{tol})) GLOBAL_UNIT_ASSIGNED_CONTEXT((\{mm},\{rad},\{sr})) REPRESENTATION_CONTEXT('','3D'))",
  )
  let models = parts.mapi((i, p) => s.solid(p.id, bodies[i]))
  let rep = s.add(
    "ADVANCED_BREP_SHAPE_REPRESENTATION('',(\{models.join(",")}),\{geo})",
  )
  ignore(s.add("SHAPE_DEFINITION_REPRESENTATION(\{shape},\{rep})"))
  [
    "ISO-10303-21;",
    "HEADER;",
    "FILE_DESCRIPTION(('MoonMold analytic solids'),'2;1');",
    "FILE_NAME('model.step','1970-01-01T00:00:00',('MoonMold'),('MoonMold'),'MoonMold','MoonMold','');",
    "FILE_SCHEMA(('AUTOMOTIVE_DESIGN'));",
    "ENDSEC;",
    "DATA;",
    ..s.rows,
    "ENDSEC;",
    "END-ISO-10303-21;",
    "",
  ].join("\n")
}
