///|
/// 覆盖率补强 — Bessel J0/J1（级数分支 / 渐近分支 / 奇偶性 / NaN）
/// Coverage-gap tests for Bessel J0/J1.

///|
test "j0 and j1 at origin" {
  assert_true((j0(0.0) - 1.0).abs() < 1.0e-12)
  assert_true(j1(0.0).abs() < 1.0e-12)
}

///|
test "j0/j1 series branch (|x| <= 25)" {
  let v = j0(2.0)
  assert_true(v > 0.0 && v < 1.0)
  assert_true(j1(2.0) > 0.0)
}

///|
test "j0/j1 asymptotic branch (|x| > 25)" {
  let v = j0(30.0)
  assert_true(!v.is_nan())
  assert_true(v.abs() < 0.5)
  let w = j1(30.0)
  assert_true(!w.is_nan())
  assert_true(w.abs() < 0.5)
}

///|
test "j0 even / j1 odd / NaN passthrough" {
  assert_true((j0(-2.0) - j0(2.0)).abs() < 1.0e-12)
  assert_true((j1(-2.0) + j1(2.0)).abs() < 1.0e-12)
  assert_true(j0(0.0 / 0.0).is_nan())
  assert_true(j1(0.0 / 0.0).is_nan())
}

///|
test "j0/j1 asymptotic accuracy (mpmath refs, x >= 10)" {
  // 0.3.38 把渐近段从一阶修正换成 P/Q 递推级数：x = 25 处误差由 9.7e-8 降到 8e-15
  assert_true((j0(12.0) - 0.047689310796833535).abs() < 1.0e-12)
  assert_true((j1(12.0) + 0.2234471044906276).abs() < 1.0e-12)
  assert_true((j0(25.0) - 0.096266783275958112).abs() < 1.0e-12)
  assert_true((j1(25.0) + 0.1253502495802899).abs() < 1.0e-12)
  assert_true((j0(30.0) + 0.086367983581040211).abs() < 1.0e-12)
  assert_true((j1(30.0) + 0.11875106261662294).abs() < 1.0e-12)
}
