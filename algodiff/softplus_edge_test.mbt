///|
/// Softplus negative saturation (0.3.12): for `x < -20`, `log(1 + exp(x))`
/// loses precision, so the implementation switches to `exp(x)`.

///|
test "softplus saturates to exp(x) for very negative inputs" {
  let v = @algodiff.unpack_flt(@algodiff.softplus(@algodiff.pack_flt(-25.0)))
  @test.assert_eq(true, (v - @math.exp(-25.0)).abs() < 1.0e-18)
  @test.assert_eq(true, v > 0.0)
}

///|
test "softplus stays exact in the middle range" {
  let v = @algodiff.unpack_flt(@algodiff.softplus(@algodiff.pack_flt(0.0)))
  @test.assert_eq(true, (v - @math.ln(2.0)).abs() < 1.0e-12)
}
