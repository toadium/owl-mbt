///|
/// `matmul` dual-input paths (0.3.12): the `ff_aa` scalar product and the
/// forward-over-forward `df_dab` branch (same tag on both operands).

///|
test "matmul of two scalars multiplies" {
  let a = @algodiff.pack_flt(2.0)
  let b = @algodiff.pack_flt(3.0)
  @test.assert_eq(6.0, @algodiff.unpack_flt(@algodiff.matmul(a, b)))
}

///|
test "matmul of the same forward node uses the bilinear rule" {
  let x = @algodiff.pack_flt(3.0)
  let (p, t) = @algodiff.diff_prime(v => @algodiff.matmul(v, v), x)
  @test.assert_eq(9.0, @algodiff.unpack_flt(p))
  // d(x*x)/dx = 2x = 6 with unit tangent.
  @test.assert_eq(6.0, @algodiff.unpack_flt(t))
}

///|
test "matmul of a scalar and a forward node keeps the tangent" {
  let x = @algodiff.pack_flt(4.0)
  let two = @algodiff.pack_flt(2.0)
  let (p, t) = @algodiff.diff_prime(v => @algodiff.matmul(v, two), x)
  @test.assert_eq(8.0, @algodiff.unpack_flt(p))
  @test.assert_eq(2.0, @algodiff.unpack_flt(t))
}
