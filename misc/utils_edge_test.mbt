///|
/// Relative-tolerance helper (0.3.12): both branches of `max(|a|, |b|)` and the
/// behaviour at very different magnitudes.

///|
test "approx_equal_rel scales with magnitude" {
  // |a| > |b| branch.
  @test.assert_eq(true, @misc.approx_equal_rel(1.05, 1.0, 0.1))
  // |b| >= |a| branch.
  @test.assert_eq(true, @misc.approx_equal_rel(1.0, 1.05, 0.1))
  // Near zero the 1 + term keeps the ratio bounded.
  @test.assert_eq(true, @misc.approx_equal_rel(0.0, 1.0e-12, 0.1))
  // Large magnitudes: absolute gap is absorbed by the relative scale.
  @test.assert_eq(true, @misc.approx_equal_rel(1.0e9, 1.0e9 + 1.0, 1.0e-6))
  // Genuinely different values still fail.
  @test.assert_eq(false, @misc.approx_equal_rel(2.0, 1.0, 0.1))
}
