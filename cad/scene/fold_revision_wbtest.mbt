///|
// Along (1,4,0), X=0.4(u-v/4-a) is fixed. With Y=v-1/2, the
// height 3+6(Y³-3X³Y) turns on the two arms of Y²=X³.
// Convert the powers of u and v to tensor Bernstein coefficients.
fn oblique_roof(a : Double) -> @nurbs.Surface raise {
  fn power(i : Int32, n : Int32, k : Int32) {
    let mut r = 1.0
    for j in 0..<k {
      r *= (i - j).to_double() / (n - j).to_double()
    }
    r
  }
  let net = Array::makei(4, i => {
    let u = power(i, 3, 1)
    let b = u - a
    let c = power(i, 3, 2) - 2 * a * u + a * a
    let d = power(i, 3, 3) - 3 * a * power(i, 3, 2) + 3 * a * a * u - a * a * a
    Array::makei(5, j => {
      let t = power(j, 4, 1)
      fn y(k : Int32) {
        power(j, 4, k + 1) - 0.5 * power(j, 4, k)
      }
      let cube = y(2) - y(1) + 0.25 * y(0)
      let mixed = 0.064 *
        (d * y(0) - 0.75 * c * y(1) + 0.1875 * b * y(2) - y(3) / 64)
      @nurbs.Pole::{
        point: v(10 * u, 10 * t, 3 + 6 * (cube - 3 * mixed)),
        weight: 1,
      }
    })
  })
  @nurbs.surface(@nurbs.bezier(3), @nurbs.bezier(4), net)
}

///|
test "the visible and hidden arms of an oblique cusp meet at the revised tip after STEP" {
  for a in [0.375, 0.325] {
    let shape = Form::Feature("crest", SplinePad(oblique_roof(a)))
    let part : Component = {
      shape,
      id: "roof",
      material: "alloy",
      rgb: 1,
      presentation_only: false,
    }
    let original = boundary_for(shape)
    let step = encode_step([part], [original])
    guard read_exchange(step).components() is [restored] else {
      fail("Expected one roof")
    }
    for body in [original, boundary_for(restored.shape)] {
      let folds = @brep.visibility([body], v(-1, -4, 0)).filter(s => {
        s.face is Some(_)
      })
      assert_eq(folds.length(), 2)
      assert_eq(folds.filter(s => s.hidden).length(), 1)
      for s in folds {
        let p = s.curve.at(s.start)
        let q = s.curve.at(s.end)
        let tip = if p.x < q.x { p } else { q }
        assert_true(tip.sub(v(10 * (a + 0.125), 5, 3)).length() < 1.0e-7)
        assert_true((p.x.max(q.x) - 10).abs() < 1.0e-7)
        for j in 1..<20 {
          let point = s.curve.at(
            s.start + (s.end - s.start) * j.to_double() / 20,
          )
          let x = 0.4 * ((point.x - 0.25 * point.y) / 10 - a)
          let y = point.y / 10 - 0.5
          assert_true((y * y - x * x * x).abs() < 1.0e-8)
          assert_eq(s.hidden, y > 0)
        }
      }
    }
  }
}
