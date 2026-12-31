///|
// Explore the two directions one evaluation per event-loop iteration.
// The CLI also scans for disconnected valid components outside this one.
priv struct Scan {
  d : Design
  name : String
  start : Double
  pass : Array[Double]
  reject : Array[Double?]
  reason : Array[String]
  mut direction : Int32
  mut step : Int32
}

///|
fn Design::probe_value(d : Design, name : String, x : Double) -> String? {
  try {
    ignore(d.revise([Set(name, x)]))
    None
  } catch {
    err => Some(err.to_string())
  }
}

///|
fn Scan::advance(scan : Scan) -> Unit {
  let i = scan.direction
  if i >= 2 {
    return
  }
  let edge = scan.pass[i]
  let x = if scan.reject[i] is Some(b) {
    (edge + b) * 0.5
  } else {
    edge + (if i == 0 { -1.0 } else { 1.0 }) * scan.start.abs().max(1) / 8
  }
  if scan.d.probe_value(scan.name, x) is Some(reason) {
    scan.reject[i] = Some(x)
    scan.reason[i] = reason
  } else {
    scan.pass[i] = x
  }
  scan.step += 1
  if (scan.step >= 8 && scan.reject[i] is None) ||
    (scan.reject[i] is Some(b) && (b - scan.pass[i]).abs() < 1.0e-5) ||
    scan.step >= 36 {
    scan.direction += 1
    scan.step = 0
  }
}

///|
fn Scan::paint(scan : Scan, p : Paint, s : Studio, x : Int32) -> Unit {
  let a = scan.pass[0]
  let b = scan.pass[1]
  p.text(
    x,
    440,
    distance_text(a) + " … " + distance_text(b),
    INK,
    strong=true,
    limit=206,
  )
  p.rect(x, 454, 206, 4, WASH)
  if b > a {
    p.rect(x + ((scan.start - a) / (b - a) * 200).to_int(), 450, 6, 12, ACCENT)
  }
  p.text(
    x,
    484,
    s.l("Sampled · local limits", "采样结果 · 局部范围"),
    SUB,
    limit=206,
  )
}
