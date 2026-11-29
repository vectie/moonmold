///|
test "CRC32 standard check vector and deterministic raw DEFLATE" {
  assert_eq(@format.crc32(b"123456789"), 0xcbf43926U)
  assert_eq(@format.crc32(b""), 0U)
  assert_eq(@format.deflate(b""), b"\x03\x00")
  assert_eq(@format.deflate(b"A"), b"\x73\x04\x00")
  assert_true(
    @format.deflate(b"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa").length() < 12,
  )
}
