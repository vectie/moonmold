///|
test "surface match all side pairs with reversed and rational boundary parameters" {
  let sides : Array[@nurbs.Side] = [U0, U1, V0, V1]
  fn sheet(
    edge : @nurbs.Side,
    fixed : Bool,
    flip : Bool,
  ) -> @nurbs.Surface raise {
    let rows = [0.0, 0.5, 1].map(u => {
      let t = if edge is (U1 | V1) { 1.0 - u } else { u }
      let x = if fixed { -t } else { t }
      let poles = [0.0, 0.5, 1].map(w => {
        let y = if flip { 1.0 - w } else { w }
        // The quadratic Bernstein coefficients for x² are 0,0,1.
        let z = x * y + (if fixed && t == 1 { 1.0 } else { 0.0 })
        @nurbs.Pole::{
          point: @solid.v(x, y, z),
          weight: if w == 0.5 {
            0.8
          } else {
            1
          },
        }
      })
      let c = @nurbs.curve(@nurbs.bezier(2), poles)
      c.insert(if fixed { 0.25 } else { 0.6 })
    })
    let net = @nurbs.surface(
      @nurbs.bezier(2),
      rows[0].basis,
      rows.map(c => c.poles),
    )
    if edge is (U0 | U1) {
      net
    } else {
      net.transpose()
    }
  }
  for edge in sides {
    let s = sheet(edge, false, false)
    for other in sides {
      for flip in [true, false] {
        let r = sheet(other, true, flip)
        let matched = s.match_boundary(edge, r, other, flip, 2, 0.75)
        let residual = matched.continuity(edge, r, other, flip)
        assert_true(
          residual.gap_mm < 1.0e-9 &&
          residual.angle_deg < 1.0e-8 &&
          residual.curvature_per_mm < 1.0e-8,
        )
        let a = matched.oriented(edge, true, false)
        let b = s.oriented(edge, true, false)
        for t in [0.0, 0.17, 0.6, 0.79, 1] {
          let p = a.at(0, t)
          assert_true((p.du.x - 0.75).abs() < 1.0e-9)
          assert_true((p.du.z - p.point.y * 0.75).abs() < 1.0e-9)
          assert_true((p.duu.z - 1.125).abs() < 1.0e-9)
          assert_true(a.at(1, t).point.sub(b.at(1, t).point).length() < 1.0e-10)
        }
      }
    }
  }
}
