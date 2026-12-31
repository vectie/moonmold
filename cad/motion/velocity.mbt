///|
/// Conservative point speed per unit of one input. A directed, grounded tree
/// is necessary here. A closed or free linkage needs a different bound.
pub fn rate_bound(
  links : Array[Link],
  name : String,
  body : @brep.Body,
  j : Int32,
  k : Int32,
) -> Double raise {
  guard links.get(j) is Some(link) &&
    link.channels.get(k) is Some({ input: Drive(_), .. }) else {
    fail("Select a driven input")
  }
  let parent : Map[String, Int32] = Map([])
  let rates : Array[Array[Double]] = []
  for i, l in links {
    guard !parent.contains(l.moving) &&
      !links.any(other => other.moving == l.base && !parent.contains(l.base)) else {
      fail("Order grounded parents before their children")
    }
    parent[l.moving] = i
    let row = l.channels.mapi((q, c) => {
      match c.input {
        Drive(_) => if i == j && q == k { 1.0 } else { 0.0 }
        Ratio(a, b, m, _) => {
          guard a >= 0 && a < i && rates[a].get(b) is Some(r) else {
            fail("Unknown source")
          }
          r * m.abs()
        }
        Cam(a, b, h, n) => {
          guard a >= 0 &&
            a < i &&
            rates[a].get(b) is Some(r) &&
            c.low <= n.min(n + h) &&
            c.high >= n.max(n + h) else {
            fail("Check full cam stroke")
          }
          r * h.abs() * @math.PI / 360
        }
        Floating(_) => fail("Free linkage has no prescribed speed")
      }
    })
    rates.push(row)
  }
  let (low, high) = body.bounds()
  let mut centre = low.add(high).scale(0.5)
  let mut radius = high.sub(low).length() / 2
  let mut speed = 0.0
  let mut node = name
  while parent.get(node) is Some(index) {
    let edge = links[index]
    let row = rates[index]
    radius += centre.sub(edge.plug.origin).length()
    let mut travel = 0.0
    for q, ch in edge.channels {
      if edge.joint == Slider || (edge.joint == Planar && q < 2) {
        speed += row[q]
        travel += ch.low.abs().max(ch.high.abs())
      } else {
        speed += radius * row[q] * @math.PI / 180
      }
    }
    centre = edge.axis.origin.add(edge.axis.z.scale(edge.gap))
    radius += travel
    node = edge.base
  }
  speed
}
