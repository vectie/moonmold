///|
priv struct Bits {
  out : @buffer.Buffer
  mut bits : UInt32
  mut count : Int32
}

///|
fn Bits::write(b : Bits, value : Int32, count : Int32) -> Unit {
  b.bits = b.bits.lor(value.reinterpret_as_uint() << b.count)
  b.count += count
  while b.count >= 8 {
    b.out.write_byte(b.bits.land(255U).to_byte())
    b.bits = b.bits >> 8
    b.count -= 8
  }
}

///|
fn Bits::huffman(b : Bits, value : Int32, count : Int32) -> Unit {
  let mut reversed = 0
  let mut n = value
  for _ in 0..<count {
    reversed = (reversed << 1).lor(n.land(1))
    n = n >> 1
  }
  b.write(reversed, count)
}

///|
fn Bits::symbol(b : Bits, s : Int32) -> Unit {
  if s <= 143 {
    b.huffman(s + 48, 8)
  } else if s <= 255 {
    b.huffman(s - 144 + 400, 9)
  } else if s <= 279 {
    b.huffman(s - 256, 7)
  } else {
    b.huffman(s - 280 + 192, 8)
  }
}

///|
pub fn deflate(input : Bytes) -> Bytes {
  let b = { out: Buffer(), bits: 0U, count: 0, }
  b.write(1, 1)
  b.write(1, 2) // final fixed-Huffman block, RFC 1951
  let heads : Map[Int32, Int32] = Map([])
  let previous = Array::make(input.length(), -1)
  fn hash(i : Int32) -> Int32 {
    (input[i].to_int() * 251 + input[i + 1].to_int()) * 251 +
    input[i + 2].to_int()
  }
  fn insert(i : Int32) -> Unit {
    if i + 2 < input.length() {
      let key = hash(i)
      previous[i] = heads.get(key).unwrap_or(-1)
      heads[key] = i
    }
  }
  let length_base = [
    3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17, 19, 23, 27, 31, 35, 43, 51, 59, 67,
    83, 99, 115, 131, 163, 195, 227, 258,
  ]
  let length_extra = [
    0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5,
    5, 5, 0,
  ]
  let distance_base = [
    1, 2, 3, 4, 5, 7, 9, 13, 17, 25, 33, 49, 65, 97, 129, 193, 257, 385, 513, 769,
    1025, 1537, 2049, 3073, 4097, 6145, 8193, 12289, 16385, 24577,
  ]
  let distance_extra = [
    0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 9, 9, 10, 10, 11,
    11, 12, 12, 13, 13,
  ]
  let mut i = 0
  while i < input.length() {
    let mut best = 0
    let mut distance = 0
    if i + 2 < input.length() {
      let mut j = heads.get(hash(i)).unwrap_or(-1)
      let mut attempts = 0
      while j >= 0 && i - j <= 32768 && attempts < 24 {
        let mut n = 0
        while n < 258 && i + n < input.length() && input[j + n] == input[i + n] {
          n += 1
        }
        if n > best {
          best = n
          distance = i - j
        }
        if best == 258 {
          break
        }
        j = previous[j]
        attempts += 1
      }
    }
    if best >= 3 {
      let mut code = 0
      while code + 1 < length_base.length() && length_base[code + 1] <= best {
        code += 1
      }
      b.symbol(257 + code)
      b.write(best - length_base[code], length_extra[code])
      let mut dc = 0
      while dc + 1 < distance_base.length() && distance_base[dc + 1] <= distance {
        dc += 1
      }
      b.huffman(dc, 5)
      b.write(distance - distance_base[dc], distance_extra[dc])
      for k in i..<(i + best) {
        insert(k)
      }
      i += best
    } else {
      b.symbol(input[i].to_int())
      insert(i)
      i += 1
    }
  }
  b.symbol(256)
  if b.count > 0 {
    b.out.write_byte(b.bits.to_byte())
  }
  b.out.to_bytes()
}

///|
pub fn crc32(input : Bytes) -> UInt32 {
  let table = Array::makei(256, i => {
    let mut value = i.reinterpret_as_uint()
    for _ in 0..<8 {
      value = if value.land(1U) == 1U {
        (value >> 1).lxor(0xedb88320U)
      } else {
        value >> 1
      }
    }
    value
  })
  let mut crc = 0xffffffffU
  for byte in input {
    crc = (crc >> 8).lxor(
      table[crc.lxor(byte.to_uint()).land(255U).reinterpret_as_int()],
    )
  }
  crc.lxor(0xffffffffU)
}

///|
pub fn zip(entries : Array[(String, Bytes)]) -> Bytes {
  let out = @buffer.Buffer()
  let directory = @buffer.Buffer()
  for (name, data) in entries {
    let name = @utf8.encode(name)
    let compressed = deflate(data)
    let crc = crc32(data)
    let offset = out.length()
    out.write_uint_le(0x04034b50U)
    out.write_int16_le(20)
    out.write_int16_le(0)
    out.write_int16_le(8)
    out.write_int16_le(0)
    out.write_int16_le(33) // 1980-01-01
    out.write_uint_le(crc)
    out.write_int_le(compressed.length())
    out.write_int_le(data.length())
    out.write_int16_le(Int16::from_int(name.length()))
    out.write_int16_le(0)
    out.write_bytesview(name[:])
    out.write_bytesview(compressed[:])
    directory.write_uint_le(0x02014b50U)
    directory.write_int16_le(20)
    directory.write_int16_le(20)
    directory.write_int16_le(0)
    directory.write_int16_le(8)
    directory.write_int16_le(0)
    directory.write_int16_le(33)
    directory.write_uint_le(crc)
    directory.write_int_le(compressed.length())
    directory.write_int_le(data.length())
    directory.write_int16_le(Int16::from_int(name.length()))
    directory.write_int16_le(0)
    directory.write_int16_le(0)
    directory.write_int16_le(0)
    directory.write_int16_le(0)
    directory.write_int_le(0)
    directory.write_int_le(offset)
    directory.write_bytesview(name[:])
  }
  let start = out.length()
  let bytes = directory.to_bytes()
  out.write_bytesview(bytes[:])
  out.write_uint_le(0x06054b50U)
  out.write_int16_le(0)
  out.write_int16_le(0)
  out.write_int16_le(Int16::from_int(entries.length()))
  out.write_int16_le(Int16::from_int(entries.length()))
  out.write_int_le(bytes.length())
  out.write_int_le(start)
  out.write_int16_le(0)
  out.to_bytes()
}
