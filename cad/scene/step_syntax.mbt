///|
// Part 21 values. Keep references symbolic until all records are read.
// A complex instance has several named records under the same number.
priv enum Field {
  Ref(Int32)
  Text(String)
  Atom(String)
  Group(Array[Field])
  Typed(String, Array[Field])
}

///|
priv struct Reader {
  text : String
  mut pos : Int32
}

///|
priv struct Exchange {
  rows : Map[Int32, Array[(String, Array[Field])]]
  mut scale : Double
  mut radians : Double
}

///|
fn Reader::peek(r : Reader, n~ : Int32 = 0) -> Int32 {
  if r.pos + n >= r.text.length() {
    -1
  } else {
    r.text[r.pos + n].to_int()
  }
}

///|
fn Reader::skip(r : Reader) -> Unit raise {
  while true {
    match r.peek() {
      9 | 10 | 13 | 32 => r.pos += 1
      47 if r.peek(n=1) == 42 => {
        r.pos += 2
        while r.peek() != 42 || r.peek(n=1) != 47 {
          guard r.peek() >= 0 else { fail("Unclosed STEP comment") }
          r.pos += 1
        }
        r.pos += 2
      }
      _ => break
    }
  }
}

///|
fn Reader::take(r : Reader, code : Int32) -> Bool raise {
  r.skip()
  if r.peek() != code {
    return false
  }
  r.pos += 1
  true
}

///|
fn Reader::expect(r : Reader, code : Int32) -> Unit raise {
  guard r.take(code) else {
    fail("Invalid STEP syntax at " + r.pos.to_string())
  }
}

///|
fn Reader::word(r : Reader) -> String raise {
  r.skip()
  let start = r.pos
  while r.peek()
        is (48..<=57 | 65..<=90 | 97..<=122 | 43 | 45 | 46 | 95 | 36 | 42) {
    r.pos += 1
  }
  guard r.pos > start else {
    fail("Expected STEP token at " + start.to_string())
  }
  r.text[start:r.pos].to_owned().to_upper()
}

///|
fn Reader::id(r : Reader) -> Int32 raise {
  let n = @string.parse_int(r.word()[:])
  guard n > 0 else { fail("Invalid STEP reference") }
  n
}

///|
fn Reader::fields(r : Reader, depth : Int32) -> Array[Field] raise {
  guard depth < 32 else { fail("STEP nesting exceeds supported depth") }
  r.expect(40)
  let out : Array[Field] = []
  if r.take(41) {
    return out
  }
  while true {
    r.skip()
    if r.take(35) {
      out.push(Ref(r.id()))
    } else if r.take(39) {
      let start = r.pos
      while true {
        guard r.peek() >= 0 else { fail("Unclosed STEP string") }
        if r.peek() == 39 {
          if r.peek(n=1) != 39 {
            break
          }
          r.pos += 1
        }
        r.pos += 1
      }
      out.push(
        Text(r.text[start:r.pos].to_owned().replace_all(old="''", new="'")),
      )
      r.pos += 1
    } else if r.peek() == 40 {
      out.push(Group(r.fields(depth + 1)))
    } else {
      let name = r.word()
      r.skip()
      out.push(
        if r.peek() == 40 {
          Typed(name, r.fields(depth + 1))
        } else {
          Atom(name)
        },
      )
    }
    if r.take(41) {
      break
    }
    r.expect(44)
  }
  out
}

///|
fn read_exchange(text : String) -> Exchange raise {
  guard text.length() <= EXCHANGE_LIMIT else { fail("STEP file too large") }
  let r : Reader = { text, pos: 0, }
  ignore(r.take(65279))
  guard r.word() == "ISO-10303-21" &&
    r.take(59) &&
    r.word() == "HEADER" &&
    r.take(59) else {
    fail("Expected STEP Part 21 header")
  }
  while r.word() != "ENDSEC" {
    ignore(r.fields(0))
    r.expect(59)
  }
  guard r.take(59) && r.word() == "DATA" && r.take(59) else {
    fail("Missing STEP data")
  }
  let db : Exchange = { rows: Map([]), scale: 1, radians: 1, }
  while r.take(35) {
    let id = r.id()
    guard !db.rows.contains(id) && db.rows.length() < 200000 else {
      fail("Duplicate or excessive STEP records")
    }
    r.expect(61)
    let complex = r.take(40)
    let records = []
    while true {
      records.push((r.word(), r.fields(0)))
      if !complex || r.take(41) {
        break
      }
    }
    r.expect(59)
    db.rows[id] = records
  }
  guard r.word() == "ENDSEC" &&
    r.take(59) &&
    r.word() == "END-ISO-10303-21" &&
    r.take(59) else {
    fail("Incomplete STEP data")
  }
  r.skip()
  guard r.peek() == -1 else { fail("Unexpected STEP data") }
  db
}

///|
fn Field::id(f : Field) -> Int32 raise {
  guard f is Ref(i) else { fail("Expected STEP reference") }
  i
}

///|
fn Field::real(f : Field) -> Double raise {
  guard f is Atom(s) else { fail("Expected STEP number") }
  @string.parse_double(s[:])
}

///|
fn Field::yes(f : Field) -> Bool raise {
  match f {
    Atom(".T.") => true
    Atom(".F.") => false
    _ => fail("Invalid STEP orientation")
  }
}

///|
fn Exchange::record(db : Exchange, f : Field) -> (String, Array[Field]) raise {
  let i = f.id()
  guard db.rows.get(i) is Some([row]) else {
    fail("Missing or unsupported STEP record #" + i.to_string())
  }
  row
}

///|
fn Exchange::args(
  db : Exchange,
  f : Field,
  kind : String,
) -> Array[Field] raise {
  let (name, fields) = db.record(f)
  guard name == kind else {
    fail("Expected " + kind + " at #" + f.id().to_string() + ", found " + name)
  }
  fields
}
