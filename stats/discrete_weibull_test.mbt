///|
/// 离散 Weibull 分布的黄金值（mpmath dps=60，闭式）。

///|
fn _dw_close(got : Double, gold : Double) -> Bool {
  (got - gold).abs() <= 1.0e-12 * (1.0 + gold.abs())
}

///|
test "discrete weibull with beta one is geometric" {
  @test.assert_eq(
    true,
    _dw_close(@stats.discrete_weibull_pmf(1.0, 0.5, 1.0), 0.25),
  )
  @test.assert_eq(
    true,
    _dw_close(@stats.discrete_weibull_pmf(2.0, 0.5, 1.0), 0.125),
  )
  @test.assert_eq(
    true,
    _dw_close(@stats.discrete_weibull_pmf(3.0, 0.5, 1.0), 0.0625),
  )
  @test.assert_eq(
    true,
    _dw_close(@stats.discrete_weibull_pmf(5.0, 0.5, 1.0), 0.015625),
  )
  @test.assert_eq(
    true,
    _dw_close(@stats.discrete_weibull_sf(1.0, 0.5, 1.0), 0.25),
  )
  @test.assert_eq(
    true,
    _dw_close(@stats.discrete_weibull_sf(2.0, 0.5, 1.0), 0.125),
  )
  @test.assert_eq(
    true,
    _dw_close(@stats.discrete_weibull_sf(3.0, 0.5, 1.0), 0.0625),
  )
  @test.assert_eq(
    true,
    _dw_close(@stats.discrete_weibull_sf(5.0, 0.5, 1.0), 0.015625),
  )
}

///|
test "discrete weibull with beta two matches the closed form" {
  @test.assert_eq(
    true,
    _dw_close(@stats.discrete_weibull_pmf(1.0, 0.5, 2.0), 0.4375),
  )
  @test.assert_eq(
    true,
    _dw_close(@stats.discrete_weibull_pmf(2.0, 0.5, 2.0), 0.060546875),
  )
  @test.assert_eq(
    true,
    _dw_close(@stats.discrete_weibull_pmf(3.0, 0.5, 2.0), 0.0019378662109375),
  )
  @test.assert_eq(
    true,
    _dw_close(@stats.discrete_weibull_sf(1.0, 0.5, 2.0), 0.0625),
  )
  @test.assert_eq(
    true,
    _dw_close(@stats.discrete_weibull_sf(2.0, 0.5, 2.0), 0.001953125),
  )
  @test.assert_eq(
    true,
    _dw_close(@stats.discrete_weibull_sf(3.0, 0.5, 2.0), 0.0000152587890625),
  )
  @test.assert_eq(
    true,
    _dw_close(@stats.discrete_weibull_cdf(2.0, 0.5, 2.0), 0.998046875),
  )
}

///|
test "discrete weibull with beta below one matches the closed form" {
  @test.assert_eq(
    true,
    _dw_close(@stats.discrete_weibull_pmf(1.0, 0.3, 0.5), 0.11780444097063536),
  )
  @test.assert_eq(
    true,
    _dw_close(@stats.discrete_weibull_pmf(2.0, 0.3, 0.5), 0.05793095308272061),
  )
  @test.assert_eq(
    true,
    _dw_close(@stats.discrete_weibull_pmf(3.0, 0.3, 0.5), 0.03426460594664403),
  )
  @test.assert_eq(
    true,
    _dw_close(@stats.discrete_weibull_sf(1.0, 0.3, 0.5), 0.18219555902936464),
  )
  @test.assert_eq(
    true,
    _dw_close(@stats.discrete_weibull_sf(2.0, 0.3, 0.5), 0.12426460594664403),
  )
  @test.assert_eq(
    true,
    _dw_close(@stats.discrete_weibull_sf(3.0, 0.3, 0.5), 0.09),
  )
  @test.assert_eq(
    true,
    _dw_close(@stats.discrete_weibull_cdf(3.0, 0.3, 0.5), 0.91),
  )
}

///|
test "discrete weibull mass and tails are consistent" {
  for (q, beta) in [(0.5, 1.0), (0.5, 2.0), (0.3, 0.5), (0.8, 1.7)] {
    let mut k = 0.0
    let mut total = 0.0
    while k <= 40.0 {
      let pmf = @stats.discrete_weibull_pmf(k, q, beta)
      let cdf = @stats.discrete_weibull_cdf(k, q, beta)
      let sf = @stats.discrete_weibull_sf(k, q, beta)
      @test.assert_eq(true, _dw_close(cdf + sf, 1.0))
      if k > 0.0 {
        @test.assert_eq(
          true,
          _dw_close(
            pmf,
            @stats.discrete_weibull_cdf(k, q, beta) -
            @stats.discrete_weibull_cdf(k - 1.0, q, beta),
          ),
        )
      }
      total = total + pmf
      k = k + 1.0
    }
    // 望远镜求和：Σ_{k=0}^{40} pmf(k) 必须等于 cdf(40)
    @test.assert_eq(
      true,
      _dw_close(total, @stats.discrete_weibull_cdf(40.0, q, beta)),
    )
  }
}

///|
test "discrete weibull log entries are logs of the levels" {
  for (k, q, beta) in [(1.0, 0.5, 1.0), (3.0, 0.5, 2.0), (2.0, 0.3, 0.5)] {
    @test.assert_eq(
      true,
      _dw_close(
        @stats.discrete_weibull_logpmf(k, q, beta),
        @math.ln(@stats.discrete_weibull_pmf(k, q, beta)),
      ),
    )
    @test.assert_eq(
      true,
      _dw_close(
        @stats.discrete_weibull_logcdf(k, q, beta),
        @math.ln(@stats.discrete_weibull_cdf(k, q, beta)),
      ),
    )
    @test.assert_eq(
      true,
      _dw_close(
        @stats.discrete_weibull_logsf(k, q, beta),
        @math.ln(@stats.discrete_weibull_sf(k, q, beta)),
      ),
    )
  }
}

///|
test "discrete weibull quantiles are the smallest crossing integers" {
  // t = ln(1-p)/ln q 恰好落在整数上，闭式候选可能差一格，需靠整数校正收回
  @test.assert_eq(@stats.discrete_weibull_ppf(0.875, 0.5, 1.0), 2.0)
  @test.assert_eq(@stats.discrete_weibull_isf(0.125, 0.5, 1.0), 2.0)
  @test.assert_eq(@stats.discrete_weibull_ppf(0.9375, 0.5, 1.0), 3.0)
  @test.assert_eq(@stats.discrete_weibull_isf(0.0625, 0.5, 1.0), 3.0)
  @test.assert_eq(@stats.discrete_weibull_ppf(0.7, 0.5, 1.0), 1.0)
  @test.assert_eq(@stats.discrete_weibull_ppf(0.9, 0.5, 1.0), 3.0)
  @test.assert_eq(@stats.discrete_weibull_ppf(0.99, 0.5, 1.0), 6.0)
  @test.assert_eq(@stats.discrete_weibull_ppf(0.9, 0.5, 2.0), 1.0)
  @test.assert_eq(@stats.discrete_weibull_ppf(0.99, 0.5, 2.0), 2.0)
  @test.assert_eq(@stats.discrete_weibull_isf(0.2, 0.5, 1.0), 2.0)
  @test.assert_eq(@stats.discrete_weibull_isf(0.05, 0.5, 1.0), 4.0)
  @test.assert_eq(@stats.discrete_weibull_isf(0.01, 0.5, 2.0), 2.0)
  for (q, beta) in [(0.5, 1.0), (0.5, 2.0), (0.3, 0.5)] {
    let mut p = 0.05
    while p < 1.0 {
      let k = @stats.discrete_weibull_ppf(p, q, beta)
      @test.assert_eq(true, @stats.discrete_weibull_cdf(k, q, beta) >= p)
      if k > 0.0 {
        @test.assert_eq(true, @stats.discrete_weibull_cdf(k - 1.0, q, beta) < p)
      }
      let j = @stats.discrete_weibull_isf(p, q, beta)
      @test.assert_eq(true, @stats.discrete_weibull_sf(j, q, beta) <= p)
      if j > 1.0 {
        @test.assert_eq(true, @stats.discrete_weibull_sf(j - 1.0, q, beta) > p)
      }
      p = p + 0.15
    }
  }
}

///|
test "discrete weibull support edges and endpoints" {
  // k = 0 是支撑内的点，质量等于 1 - q
  @test.assert_eq(@stats.discrete_weibull_pmf(0.0, 0.5, 1.0), 0.5)
  @test.assert_eq(@stats.discrete_weibull_cdf(0.0, 0.5, 1.0), 0.5)
  @test.assert_eq(@stats.discrete_weibull_sf(0.0, 0.5, 1.0), 0.5)
  // 支撑外与非整数点
  @test.assert_eq(@stats.discrete_weibull_pmf(-1.0, 0.5, 1.0), 0.0)
  @test.assert_eq(@stats.discrete_weibull_pmf(1.5, 0.5, 1.0), 0.0)
  @test.assert_eq(@stats.discrete_weibull_logpmf(1.5, 0.5, 1.0), -1.0 / 0.0)
  @test.assert_eq(@stats.discrete_weibull_logpmf(-1.0, 0.5, 1.0), -1.0 / 0.0)
  @test.assert_eq(@stats.discrete_weibull_cdf(-0.5, 0.5, 1.0), 0.0)
  @test.assert_eq(@stats.discrete_weibull_logcdf(-0.5, 0.5, 1.0), -1.0 / 0.0)
  @test.assert_eq(@stats.discrete_weibull_sf(-0.5, 0.5, 1.0), 1.0)
  @test.assert_eq(@stats.discrete_weibull_logsf(-0.5, 0.5, 1.0), 0.0)
  // 分位端点
  @test.assert_eq(@stats.discrete_weibull_ppf(0.0, 0.5, 1.0), 0.0)
  @test.assert_eq(@stats.discrete_weibull_ppf(1.0, 0.5, 1.0), 1.0 / 0.0)
  @test.assert_eq(@stats.discrete_weibull_isf(0.0, 0.5, 1.0), 1.0 / 0.0)
  @test.assert_eq(@stats.discrete_weibull_isf(1.0, 0.5, 1.0), 0.0)
}

///|
test "discrete weibull rejects invalid parameters" {
  let mut raised = false
  try @stats.discrete_weibull_pmf(1.0, 0.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.discrete_weibull_pmf(1.0, 1.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.discrete_weibull_cdf(1.0, 0.5, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.discrete_weibull_ppf(1.2, 0.5, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.discrete_weibull_isf(-0.2, 0.5, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
}
