///|
/// Apply a guide's displacement at every parameter without resampling.
/// The three curves can have unrelated breakpoints and weight functions.
///
/// ```mbt check
/// test {
///   let shift : (@nurbs.Curve, @nurbs.Curve, @nurbs.Curve) -> @nurbs.Curve raise = @nurbs.Curve::follow
///   ignore(shift)
/// }
/// ```
pub fn Curve::follow(
  self : Curve,
  before : Curve,
  after : Curve,
) -> Curve raise {
  self.validate()
  before.validate()
  after.validate()
  if self == before {
    return after
  }
  if before == after {
    return self
  }
  if before.basis == after.basis {
    let delta = after.poles[0].point.sub(before.poles[0].point)
    let mut translation = true
    for i, p in before.poles {
      let q = after.poles[i]
      if p.weight != q.weight || q.point.sub(p.point) != delta {
        translation = false
        break
      }
    }
    if translation {
      return self.placed(@solid.translation(delta))
    }
  }
  // The Gordon basis puts all three homogeneous numerators over
  // the same positive denominator. No cardinal functions are needed.
  let rows = gordon_basis([self, before, after], [])
  curve(
    rows[0].basis,
    rows[0].poles.mapi((i, p) => {
      let shift = rows[2].poles[i].point.sub(rows[1].poles[i].point)
      { ..p, point: p.point.add(shift), }
    }),
  )
}
