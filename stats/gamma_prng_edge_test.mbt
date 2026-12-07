///|
/// Gamma sampler branch coverage and PRNG reseeding (0.3.12): the
/// Marsaglia-Tsang rejection sampler has separate acceptance paths for
/// `shape < 1` and `shape >= 1`, and both must be exercised.

///|
test "gamma sampler covers the shape < 1 branch" {
  @stats.prng_init(7)
  let mut all_positive = true
  let mut sum = 0.0
  for i = 0; i < 200; i = i + 1 {
    let v = @stats.std_gamma_rvs(0.5)
    if v <= 0.0 {
      all_positive = false
    }
    sum = sum + v
  }
  @test.assert_eq(true, all_positive)
  // E[Gamma(0.5, 1)] = 0.5, so 200 draws average near 0.5.
  @test.assert_eq(true, (sum / 200.0 - 0.5).abs() < 0.2)
}

///|
test "gamma sampler covers the shape >= 1 log acceptance branch" {
  @stats.prng_init(42)
  let mut all_positive = true
  let mut sum = 0.0
  for i = 0; i < 400; i = i + 1 {
    let v = @stats.std_gamma_rvs(2.0)
    if v <= 0.0 {
      all_positive = false
    }
    sum = sum + v
  }
  @test.assert_eq(true, all_positive)
  @test.assert_eq(true, (sum / 400.0 - 2.0).abs() < 0.3)
}

///|
test "prng_self_init reseeds and stays in range" {
  @stats.prng_self_init()
  let a = @stats.std_uniform_rvs()
  let b = @stats.std_uniform_rvs()
  @test.assert_eq(true, a >= 0.0 && a < 1.0)
  @test.assert_eq(true, b >= 0.0 && b < 1.0)
  // Restore the deterministic stream used by the rest of the suite.
  @stats.prng_init(42)
}
