///|
/// Special-function edge branches (0.3.13): NaN passthrough in `log_gamma`,
/// and the two numerically-stable regimes of `log1mexp` / `log1pexp`.

///|
test "log_gamma passes NaN through" {
  let v = @maths.log_gamma(0.0 / 0.0)
  @test.assert_eq(true, v.is_nan())
}

///|
test "log1mexp covers both regimes" {
  // -x > ln 2: direct ln(1 - e^x).
  let a = @maths.log1mexp(-1.0)
  @test.assert_eq(true, (a - @math.ln(1.0 - @math.exp(-1.0))).abs() < 1.0e-12)
  // -x < ln 2: ln(-expm1(x)) avoids cancellation.
  let b = @maths.log1mexp(-0.1)
  @test.assert_eq(true, (b - @math.ln(1.0 - @math.exp(-0.1))).abs() < 1.0e-12)
  // Very close to zero stays finite and accurate.
  let c = @maths.log1mexp(-1.0e-9)
  @test.assert_eq(true, (c - @math.ln(1.0e-9)).abs() < 1.0e-6)
}

///|
test "log1pexp covers the x + exp(-x) regime" {
  // 18 < x <= 33.3 uses x + e^(-x).
  let v = @maths.log1pexp(25.0)
  @test.assert_eq(true, (v - (25.0 + @math.exp(-25.0))).abs() < 1.0e-12)
  // Above 33.3 the correction is dropped entirely.
  let w = @maths.log1pexp(40.0)
  @test.assert_eq(40.0, w)
  // Small x still uses log1p(exp(x)).
  let s = @maths.log1pexp(0.0)
  @test.assert_eq(true, (s - @math.ln(2.0)).abs() < 1.0e-12)
}
