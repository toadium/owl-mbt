///|
/// Yule–Simon(alpha) 的八个入口：mpmath 黄金值（α = 1.5 / 3）、望远镜恒等式
/// `pmf(k) = sf(k-1) - sf(k)`、`cdf(k) + sf(k) = 1`、非整数点的零质量口径、
/// 分位的台阶判据与端点。黄金值由 mpmath（50–60 位十进制）算得；
/// 容差 `1e-13 * (1 + |黄金值|)`。

///|
fn _yule_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13 * (1.0 + b.abs())
}

///|
test "yule_simon pmf and logpmf match golden values" {
  @test.assert_eq(true, _yule_close(@stats.yule_simon_pmf(1.0, 1.5), 0.6))
  @test.assert_eq(
    true,
    _yule_close(@stats.yule_simon_logpmf(1.0, 1.5), -0.510825623765990683),
  )
  @test.assert_eq(
    true,
    _yule_close(@stats.yule_simon_pmf(2.0, 1.5), 0.171428571428571429),
  )
  @test.assert_eq(
    true,
    _yule_close(@stats.yule_simon_logpmf(2.0, 1.5), -1.76358859226135868),
  )
  @test.assert_eq(
    true,
    _yule_close(@stats.yule_simon_pmf(3.0, 1.5), 0.0761904761904761905),
  )
  @test.assert_eq(
    true,
    _yule_close(@stats.yule_simon_logpmf(3.0, 1.5), -2.57451880847768744),
  )
  @test.assert_eq(
    true,
    _yule_close(@stats.yule_simon_pmf(5.0, 1.5), 0.0255744255744255744),
  )
  @test.assert_eq(
    true,
    _yule_close(@stats.yule_simon_logpmf(5.0, 1.5), -3.66616242782970379),
  )
  @test.assert_eq(
    true,
    _yule_close(@stats.yule_simon_pmf(10.0, 1.5), 0.00528769924381716009),
  )
  @test.assert_eq(
    true,
    _yule_close(@stats.yule_simon_logpmf(10.0, 1.5), -5.24237205327389255),
  )
  @test.assert_eq(true, _yule_close(@stats.yule_simon_pmf(1.0, 3.0), 0.75))
  @test.assert_eq(true, _yule_close(@stats.yule_simon_pmf(2.0, 3.0), 0.15))
  @test.assert_eq(
    true,
    _yule_close(@stats.yule_simon_pmf(4.0, 3.0), 0.0214285714285714286),
  )
  @test.assert_eq(
    true,
    _yule_close(@stats.yule_simon_pmf(8.0, 3.0), 0.00227272727272727273),
  )
}

///|
test "yule_simon pmf is zero off the support and on non-integers" {
  @test.assert_eq(@stats.yule_simon_pmf(0.0, 1.5), 0.0)
  @test.assert_eq(@stats.yule_simon_pmf(0.5, 1.5), 0.0)
  @test.assert_eq(@stats.yule_simon_pmf(2.5, 1.5), 0.0)
  @test.assert_eq(@stats.yule_simon_pmf(-3.0, 3.0), 0.0)
  @test.assert_eq(@stats.yule_simon_logpmf(0.0, 1.5), -1.0 / 0.0)
  @test.assert_eq(@stats.yule_simon_logpmf(3.25, 1.5), -1.0 / 0.0)
}

///|
test "yule_simon cdf, logcdf, sf and logsf match golden values" {
  @test.assert_eq(true, _yule_close(@stats.yule_simon_cdf(1.0, 1.5), 0.6))
  @test.assert_eq(
    true,
    _yule_close(@stats.yule_simon_cdf(2.0, 1.5), 0.771428571428571429),
  )
  @test.assert_eq(
    true,
    _yule_close(@stats.yule_simon_cdf(3.0, 1.5), 0.847619047619047619),
  )
  @test.assert_eq(
    true,
    _yule_close(@stats.yule_simon_cdf(5.0, 1.5), 0.914751914751914752),
  )
  @test.assert_eq(
    true,
    _yule_close(@stats.yule_simon_cdf(10.0, 1.5), 0.964748671707885599),
  )
  @test.assert_eq(
    true,
    _yule_close(@stats.yule_simon_logcdf(1.0, 1.5), -0.510825623765990683),
  )
  @test.assert_eq(
    true,
    _yule_close(@stats.yule_simon_logcdf(2.0, 1.5), -0.259511195485084606),
  )
  @test.assert_eq(
    true,
    _yule_close(@stats.yule_simon_logcdf(5.0, 1.5), -0.0891023818880564131),
  )
  @test.assert_eq(
    true,
    _yule_close(@stats.yule_simon_logcdf(10.0, 1.5), -0.0358876553905595396),
  )
  @test.assert_eq(true, _yule_close(@stats.yule_simon_sf(1.0, 1.5), 0.4))
  @test.assert_eq(
    true,
    _yule_close(@stats.yule_simon_sf(2.0, 1.5), 0.228571428571428571),
  )
  @test.assert_eq(
    true,
    _yule_close(@stats.yule_simon_sf(3.0, 1.5), 0.152380952380952381),
  )
  @test.assert_eq(
    true,
    _yule_close(@stats.yule_simon_sf(5.0, 1.5), 0.0852480852480852481),
  )
  @test.assert_eq(
    true,
    _yule_close(@stats.yule_simon_sf(10.0, 1.5), 0.0352513282921144006),
  )
  @test.assert_eq(
    true,
    _yule_close(@stats.yule_simon_logsf(1.0, 1.5), -0.916290731874155065),
  )
  @test.assert_eq(
    true,
    _yule_close(@stats.yule_simon_logsf(2.0, 1.5), -1.47590651980957775),
  )
  @test.assert_eq(
    true,
    _yule_close(@stats.yule_simon_logsf(3.0, 1.5), -1.88137162791774213),
  )
  @test.assert_eq(
    true,
    _yule_close(@stats.yule_simon_logsf(5.0, 1.5), -2.4621896235037678),
  )
  @test.assert_eq(
    true,
    _yule_close(@stats.yule_simon_logsf(10.0, 1.5), -3.34525206838801125),
  )
  @test.assert_eq(true, _yule_close(@stats.yule_simon_cdf(1.0, 3.0), 0.75))
  @test.assert_eq(true, _yule_close(@stats.yule_simon_cdf(2.0, 3.0), 0.9))
  @test.assert_eq(
    true,
    _yule_close(@stats.yule_simon_cdf(4.0, 3.0), 0.971428571428571429),
  )
  @test.assert_eq(true, _yule_close(@stats.yule_simon_sf(1.0, 3.0), 0.25))
  @test.assert_eq(true, _yule_close(@stats.yule_simon_sf(2.0, 3.0), 0.1))
  @test.assert_eq(
    true,
    _yule_close(@stats.yule_simon_sf(4.0, 3.0), 0.0285714285714285714),
  )
  @test.assert_eq(
    true,
    _yule_close(@stats.yule_simon_logsf(8.0, 3.0), -5.10594547390058061),
  )
}

///|
test "yule_simon cdf floors non-integers and the left tail is empty" {
  @test.assert_eq(
    true,
    _yule_close(@stats.yule_simon_cdf(2.7, 1.5), 0.771428571428571429),
  )
  @test.assert_eq(
    true,
    _yule_close(@stats.yule_simon_sf(2.7, 1.5), 0.228571428571428571),
  )
  @test.assert_eq(@stats.yule_simon_cdf(0.0, 1.5), 0.0)
  @test.assert_eq(@stats.yule_simon_cdf(0.999, 1.5), 0.0)
  @test.assert_eq(@stats.yule_simon_logcdf(0.0, 1.5), -1.0 / 0.0)
  @test.assert_eq(@stats.yule_simon_sf(0.0, 1.5), 1.0)
  @test.assert_eq(@stats.yule_simon_sf(-4.0, 3.0), 1.0)
  @test.assert_eq(@stats.yule_simon_logsf(0.5, 1.5), 0.0)
}

///|
test "yule_simon tail identity and unit mass hold" {
  let alpha = 1.5
  let mut k = 1.0
  while k <= 6.0 {
    let gap = @stats.yule_simon_sf(k - 1.0, alpha) -
      @stats.yule_simon_sf(k, alpha)
    @test.assert_eq(true, _yule_close(gap, @stats.yule_simon_pmf(k, alpha)))
    let total = @stats.yule_simon_cdf(k, alpha) + @stats.yule_simon_sf(k, alpha)
    @test.assert_eq(true, _yule_close(total, 1.0))
    k = k + 1.0
  }
}

///|
test "yule_simon quantiles follow the step criterion" {
  @test.assert_eq(@stats.yule_simon_ppf(0.1, 1.5), 1.0)
  @test.assert_eq(@stats.yule_simon_ppf(0.5, 1.5), 1.0)
  @test.assert_eq(@stats.yule_simon_ppf(0.9, 1.5), 5.0)
  @test.assert_eq(@stats.yule_simon_ppf(0.99, 1.5), 25.0)
  @test.assert_eq(@stats.yule_simon_isf(0.1, 1.5), 5.0)
  @test.assert_eq(@stats.yule_simon_isf(0.5, 1.5), 1.0)
  @test.assert_eq(@stats.yule_simon_isf(0.9, 1.5), 1.0)
  @test.assert_eq(@stats.yule_simon_ppf(0.5, 3.0), 1.0)
  @test.assert_eq(@stats.yule_simon_ppf(0.85, 3.0), 2.0)
  @test.assert_eq(@stats.yule_simon_ppf(0.07, 3.0), 1.0)
  @test.assert_eq(@stats.yule_simon_isf(0.5, 3.0), 1.0)
  @test.assert_eq(@stats.yule_simon_isf(0.9, 3.0), 1.0)
  @test.assert_eq(@stats.yule_simon_isf(0.07, 3.0), 3.0)
}

///|
test "yule_simon quantile endpoints are the support bounds" {
  @test.assert_eq(@stats.yule_simon_ppf(0.0, 1.5), 1.0)
  @test.assert_eq(@stats.yule_simon_ppf(1.0, 1.5), 1.0 / 0.0)
  @test.assert_eq(@stats.yule_simon_isf(0.0, 1.5), 1.0 / 0.0)
  @test.assert_eq(@stats.yule_simon_isf(1.0, 1.5), 1.0)
}

///|
test "yule_simon rejects non-positive alpha and out-of-range q" {
  let mut raised = false
  try @stats.yule_simon_pmf(1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.yule_simon_logpmf(1.0, -1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.yule_simon_cdf(1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.yule_simon_logcdf(1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.yule_simon_sf(1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.yule_simon_logsf(1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.yule_simon_ppf(0.5, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.yule_simon_isf(0.5, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.yule_simon_ppf(1.5, 1.5) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.yule_simon_isf(-0.5, 1.5) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
}
