///|
/// 覆盖率补强 — erf / erfc / erfcx
/// Coverage-gap tests for the error functions.

///|
test "erf and erfc basic values" {
  assert_true(erf(0.0).abs() < 1.0e-12)
  assert_true((erf(1.0) - 0.8427007929).abs() < 1.0e-6)
  assert_true((erfc(1.0) - 0.1572992071).abs() < 1.0e-6)
  assert_true((erf(-1.0) + 0.8427007929).abs() < 1.0e-6)
}

///|
test "erfcx scaled complementary error function" {
  assert_true((erfcx(0.0) - 1.0).abs() < 1.0e-9)
  assert_true(erfcx(1.0) > 0.0)
}

///|
/// 0.5.0 升级到 msun/Cephes 有理逼近后的精度回归：与 libm 真值逐点比对。
test "erf and erfc high-precision golden values" {
  // |x| < 2^-28 的线性分支
  assert_true((erf(1.0e-9) - 1.1283791670955126e-9).abs() < 1.0e-24)
  // 多项式分支
  assert_true((erf(0.5) - 0.5204998778130465).abs() < 1.0e-15)
  assert_true((erfc(0.5) - 0.4795001221869535).abs() < 1.0e-15)
  // 0.25 ≤ x < 0.84375 的 0.5 偏移分支
  assert_true((erfc(0.5) - 0.4795001221869535).abs() < 1.0e-15)
  assert_true((erfc(0.1) - 0.8875370839817151).abs() < 1.0e-15)
  // erfc1 区间 [0.84375, 1.25)
  assert_true((erf(1.0) - 0.8427007929497149).abs() < 1.0e-15)
  assert_true((erfc(1.0) - 0.15729920705028513).abs() < 1.0e-15)
  // ra 区间 [1.25, 1/0.35)
  assert_true((erf(2.0) - 0.9953222650189527).abs() < 1.0e-15)
  assert_true((erfc(2.0) - 0.004677734981047266).abs() < 1.0e-17)
  // rb 区间 [1/0.35, 6)
  assert_true((erf(3.0) - 0.9999779095030014).abs() < 1.0e-15)
  assert_true((erfc(5.0) - 1.5374597944280349e-12).abs() < 1.0e-25)
  // 远尾：erfc(10) 不再被 1-erf 抵消吞掉
  assert_true((erfc(10.0) - 2.088487583762545e-45).abs() < 1.0e-57)
  // |x| ≥ 6：erf 饱和到 1；|x| ≥ 28：erfc 下溢到 0
  assert_true(erf(6.0) == 1.0)
  assert_true(erf(40.0) == 1.0)
  assert_true(erfc(28.0) == 0.0)
  assert_true(erfc(-28.0) == 2.0)
  // 负半边：erfc(-x) = 2 - erfc(x)
  assert_true((erfc(-1.0) - 1.8427007929497148).abs() < 1.0e-15)
  assert_true((erfc(-5.0) - (2.0 - 1.5374597944280349e-12)).abs() < 1.0e-25)
  // 特殊值
  assert_true(erf(0.0) == 0.0)
  assert_true(erfc(0.0) == 1.0)
  assert_true(erf(1.0 / 0.0) == 1.0)
  assert_true(erf(-1.0 / 0.0) == -1.0)
  assert_true(erfc(1.0 / 0.0) == 0.0)
  assert_true(erfc(-1.0 / 0.0) == 2.0)
  assert_true(erf(0.0 / 0.0).is_nan())
  assert_true(erfc(0.0 / 0.0).is_nan())
}
