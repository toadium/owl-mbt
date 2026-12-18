///|
/// Benford 分布的八个入口回归：概率质量与两条尾在整个支撑 `{1, ..., 9}` 上逐点比对，
/// 分位是闭式取整，故按整数断言。
/// 黄金值由 mpmath（60 位十进制）算得；浮点量用容差 `1e-13 * (1 + |黄金值|)`。

///|
fn _benford_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13 * (1.0 + b.abs())
}

///|
test "benford pmf and logpmf match golden values" {
  @test.assert_eq(
    true,
    _benford_close(@stats.benford_pmf(1), 0.30102999566398120),
  )
  @test.assert_eq(
    true,
    _benford_close(@stats.benford_logpmf(1), -1.2005453658296201),
  )
  @test.assert_eq(
    true,
    _benford_close(@stats.benford_pmf(2), 0.17609125905568124),
  )
  @test.assert_eq(
    true,
    _benford_close(@stats.benford_logpmf(2), -1.7367529009658358),
  )
  @test.assert_eq(
    true,
    _benford_close(@stats.benford_pmf(3), 0.12493873660829995),
  )
  @test.assert_eq(
    true,
    _benford_close(@stats.benford_logpmf(3), -2.0799317689551940),
  )
  @test.assert_eq(
    true,
    _benford_close(@stats.benford_pmf(4), 0.096910013008056414),
  )
  @test.assert_eq(
    true,
    _benford_close(@stats.benford_logpmf(4), -2.3339724320074714),
  )
  @test.assert_eq(
    true,
    _benford_close(@stats.benford_pmf(5), 0.079181246047624828),
  )
  @test.assert_eq(
    true,
    _benford_close(@stats.benford_logpmf(5), -2.5360158005294560),
  )
  @test.assert_eq(
    true,
    _benford_close(@stats.benford_pmf(6), 0.066946789630613198),
  )
  @test.assert_eq(
    true,
    _benford_close(@stats.benford_logpmf(6), -2.7038571597405593),
  )
  @test.assert_eq(
    true,
    _benford_close(@stats.benford_pmf(7), 0.057991946977686755),
  )
  @test.assert_eq(
    true,
    _benford_close(@stats.benford_logpmf(7), -2.8474511232879038),
  )
  @test.assert_eq(
    true,
    _benford_close(@stats.benford_pmf(8), 0.051152522447381289),
  )
  @test.assert_eq(
    true,
    _benford_close(@stats.benford_logpmf(8), -2.9729434730911203),
  )
  @test.assert_eq(
    true,
    _benford_close(@stats.benford_pmf(9), 0.045757490560675125),
  )
  @test.assert_eq(
    true,
    _benford_close(@stats.benford_logpmf(9), -3.0843997725604011),
  )
}

///|
test "benford probabilities sum to one" {
  let mut total = 0.0
  let mut k = 1.0
  while k <= 9.0 {
    total = total + @stats.benford_pmf(k)
    k = k + 1.0
  }
  @test.assert_eq(true, _benford_close(total, 1.0))
}

///|
test "benford tail functions match golden values" {
  @test.assert_eq(
    true,
    _benford_close(@stats.benford_cdf(1), 0.30102999566398120),
  )
  @test.assert_eq(
    true,
    _benford_close(@stats.benford_logcdf(1), -1.2005453658296201),
  )
  @test.assert_eq(
    true,
    _benford_close(@stats.benford_sf(1), 0.69897000433601881),
  )
  @test.assert_eq(
    true,
    _benford_close(@stats.benford_logsf(1), -0.35814744992084518),
  )
  @test.assert_eq(
    true,
    _benford_close(@stats.benford_cdf(3), 0.60205999132796239),
  )
  @test.assert_eq(
    true,
    _benford_close(@stats.benford_sf(3), 0.39794000867203761),
  )
  @test.assert_eq(
    true,
    _benford_close(@stats.benford_cdf(5), 0.77815125038364363),
  )
  @test.assert_eq(
    true,
    _benford_close(@stats.benford_sf(5), 0.22184874961635637),
  )
  @test.assert_eq(
    true,
    _benford_close(@stats.benford_cdf(8), 0.95424250943932488),
  )
  @test.assert_eq(
    true,
    _benford_close(@stats.benford_sf(8), 0.045757490560675125),
  )
  @test.assert_eq(true, @stats.benford_cdf(9) == 1.0)
  @test.assert_eq(true, @stats.benford_logcdf(9) == 0.0)
  @test.assert_eq(true, @stats.benford_sf(9) == 0.0)
  @test.assert_eq(true, @stats.benford_logsf(9) < 0.0)
}

///|
test "benford cdf is a floor step function" {
  @test.assert_eq(
    true,
    _benford_close(@stats.benford_cdf(2.5), @stats.benford_cdf(2)),
  )
  @test.assert_eq(
    true,
    _benford_close(@stats.benford_sf(4.9), @stats.benford_sf(4)),
  )
  @test.assert_eq(true, @stats.benford_pmf(2.5) == 0.0)
  @test.assert_eq(true, @stats.benford_logpmf(2.5) < 0.0)
  @test.assert_eq(true, @stats.benford_pmf(0.5) == 0.0)
  @test.assert_eq(true, @stats.benford_pmf(9.5) == 0.0)
  @test.assert_eq(true, @stats.benford_logpmf(10.0) < 0.0)
}

///|
test "benford clamps the support boundary" {
  @test.assert_eq(true, @stats.benford_cdf(0.5) == 0.0)
  @test.assert_eq(true, @stats.benford_logcdf(0.5) < 0.0)
  @test.assert_eq(true, @stats.benford_sf(0.5) == 1.0)
  @test.assert_eq(true, @stats.benford_logsf(0.5) == 0.0)
  @test.assert_eq(true, @stats.benford_cdf(12.0) == 1.0)
  @test.assert_eq(true, @stats.benford_cdf(9.0) == 1.0)
}

///|
test "benford quantiles are integers on the support" {
  // ppf(p) 是最小的 k 使 cdf(k) >= p；isf(p) 是最小的 k 使 sf(k) <= p。
  @test.assert_eq(true, @stats.benford_ppf(0.0) == 1.0)
  @test.assert_eq(true, @stats.benford_ppf(1.0) == 9.0)
  @test.assert_eq(true, @stats.benford_ppf(0.2) == 1.0)
  @test.assert_eq(true, @stats.benford_ppf(0.5) == 3.0)
  @test.assert_eq(true, @stats.benford_ppf(0.9) == 7.0)
  @test.assert_eq(true, @stats.benford_isf(0.0) == 9.0)
  @test.assert_eq(true, @stats.benford_isf(1.0) == 1.0)
  @test.assert_eq(true, @stats.benford_isf(0.1) == 7.0)
  @test.assert_eq(true, @stats.benford_isf(0.5) == 3.0)
  @test.assert_eq(true, @stats.benford_isf(0.9) == 1.0)
  // 分位与分布函数的对偶：ppf(p) 落在 cdf(k-1) < p <= cdf(k) 的台阶上。
  let ps = [0.05, 0.4, 0.75, 0.99]
  for p in ps {
    let k = @stats.benford_ppf(p)
    @test.assert_eq(true, @stats.benford_cdf(k) >= p)
    @test.assert_eq(true, k == 1.0 || @stats.benford_cdf(k - 1.0) < p)
  }
}

///|
test "benford rejects invalid probabilities" {
  let mut raised = false
  try @stats.benford_ppf(-0.1) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.benford_ppf(1.1) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.benford_isf(-0.1) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.benford_isf(1.1) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
}
