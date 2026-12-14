///|
/// Beta-二项分布 BetaBin(n, a, b) 的 pmf/logpmf/cdf/logcdf/sf/logsf/ppf/isf 回归。
/// 黄金值由 mpmath 40 位精度计算；容差 1e-13（求和误差）。

///|
fn _beta_binomial_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "beta_binomial pmf and logpmf match golden values" {
  @test.assert_eq(
    true,
    _beta_binomial_close(
      @stats.beta_binomial_pmf(0.0, 10.0, 2.5, 3.5),
      0.04723230997721354166667,
    ),
  )
  @test.assert_eq(
    true,
    _beta_binomial_close(
      @stats.beta_binomial_pmf(3.0, 10.0, 2.5, 3.5),
      0.147857666015625,
    ),
  )
  @test.assert_eq(
    true,
    _beta_binomial_close(
      @stats.beta_binomial_pmf(6.0, 10.0, 2.5, 3.5),
      0.11455535888671875,
    ),
  )
  @test.assert_eq(
    true,
    _beta_binomial_close(
      @stats.beta_binomial_pmf(10.0, 10.0, 2.5, 3.5),
      0.009446461995442708333333,
    ),
  )
  @test.assert_eq(
    true,
    _beta_binomial_close(
      @stats.beta_binomial_logpmf(3.0, 10.0, 2.5, 3.5),
      -1.911505184074313035004,
    ),
  )
  @test.assert_eq(
    true,
    _beta_binomial_close(
      @stats.beta_binomial_logpmf(6.0, 10.0, 2.5, 3.5),
      -2.166697089101639608876,
    ),
  )
  // 支撑集外与非整数点没有质量
  @test.assert_eq(
    true,
    _beta_binomial_close(@stats.beta_binomial_pmf(-1.0, 10.0, 2.5, 3.5), 0.0),
  )
  @test.assert_eq(
    true,
    _beta_binomial_close(@stats.beta_binomial_pmf(11.0, 10.0, 2.5, 3.5), 0.0),
  )
  @test.assert_eq(
    true,
    _beta_binomial_close(@stats.beta_binomial_pmf(2.5, 10.0, 2.5, 3.5), 0.0),
  )
  @test.assert_eq(
    true,
    @stats.beta_binomial_logpmf(-1.0, 10.0, 2.5, 3.5).is_inf(),
  )
  @test.assert_eq(
    true,
    @stats.beta_binomial_logpmf(11.0, 10.0, 2.5, 3.5).is_inf(),
  )
  @test.assert_eq(
    true,
    @stats.beta_binomial_logpmf(2.5, 10.0, 2.5, 3.5).is_inf(),
  )
  // a = b = 1 时每个取值的质量都是 1/(n+1)
  @test.assert_eq(
    true,
    _beta_binomial_close(@stats.beta_binomial_pmf(2.0, 4.0, 1.0, 1.0), 0.2),
  )
  @test.assert_eq(
    true,
    _beta_binomial_close(@stats.beta_binomial_pmf(0.0, 4.0, 1.0, 1.0), 0.2),
  )
  // 整数 b 时 n - k + b 与 n - k + 1 会同时落在极点上：
  // 支撑集上界守卫必须挡在前面，否则 -inf + inf 相消成 NaN
  @test.assert_eq(
    true,
    _beta_binomial_close(@stats.beta_binomial_pmf(11.0, 10.0, 1.0, 1.0), 0.0),
  )
  @test.assert_eq(
    true,
    @stats.beta_binomial_logpmf(11.0, 10.0, 1.0, 1.0).is_inf(),
  )
  @test.assert_eq(
    true,
    _beta_binomial_close(@stats.beta_binomial_pmf(-1.0, 10.0, 1.0, 1.0), 0.0),
  )
  @test.assert_eq(
    true,
    @stats.beta_binomial_logpmf(-1.0, 10.0, 1.0, 1.0).is_inf(),
  )
  // 全支撑集求和为 1
  let mut total = 0.0
  let mut k = 0.0
  while k <= 10.0 {
    total += @stats.beta_binomial_pmf(k, 10.0, 2.5, 3.5)
    k += 1.0
  }
  @test.assert_eq(true, _beta_binomial_close(total, 1.0))
}

///|
test "beta_binomial cdf logcdf sf logsf match golden values" {
  @test.assert_eq(
    true,
    _beta_binomial_close(
      @stats.beta_binomial_cdf(3.0, 10.0, 2.5, 3.5),
      0.4189300537109375,
    ),
  )
  @test.assert_eq(
    true,
    _beta_binomial_close(
      @stats.beta_binomial_cdf(6.0, 10.0, 2.5, 3.5),
      0.8207550048828125,
    ),
  )
  @test.assert_eq(
    true,
    _beta_binomial_close(
      @stats.beta_binomial_sf(3.0, 10.0, 2.5, 3.5),
      0.5810699462890625,
    ),
  )
  @test.assert_eq(
    true,
    _beta_binomial_close(
      @stats.beta_binomial_sf(6.0, 10.0, 2.5, 3.5),
      0.1792449951171875,
    ),
  )
  @test.assert_eq(
    true,
    _beta_binomial_close(
      @stats.beta_binomial_logcdf(3.0, 10.0, 2.5, 3.5),
      @math.ln(0.4189300537109375),
    ),
  )
  @test.assert_eq(
    true,
    _beta_binomial_close(
      @stats.beta_binomial_logsf(3.0, 10.0, 2.5, 3.5),
      @math.ln(0.5810699462890625),
    ),
  )
  // floor 口径：3.9 与 3.0 同值
  @test.assert_eq(
    true,
    _beta_binomial_close(
      @stats.beta_binomial_cdf(3.9, 10.0, 2.5, 3.5),
      @stats.beta_binomial_cdf(3.0, 10.0, 2.5, 3.5),
    ),
  )
  // 支撑集外的两侧
  @test.assert_eq(
    true,
    _beta_binomial_close(@stats.beta_binomial_cdf(-0.5, 10.0, 2.5, 3.5), 0.0),
  )
  @test.assert_eq(
    true,
    _beta_binomial_close(@stats.beta_binomial_sf(-0.5, 10.0, 2.5, 3.5), 1.0),
  )
  @test.assert_eq(
    true,
    @stats.beta_binomial_logcdf(-0.5, 10.0, 2.5, 3.5).is_inf(),
  )
  @test.assert_eq(
    true,
    _beta_binomial_close(@stats.beta_binomial_logsf(-0.5, 10.0, 2.5, 3.5), 0.0),
  )
  @test.assert_eq(
    true,
    _beta_binomial_close(@stats.beta_binomial_cdf(10.0, 10.0, 2.5, 3.5), 1.0),
  )
  @test.assert_eq(
    true,
    _beta_binomial_close(@stats.beta_binomial_sf(10.0, 10.0, 2.5, 3.5), 0.0),
  )
  @test.assert_eq(
    true,
    @stats.beta_binomial_logsf(10.0, 10.0, 2.5, 3.5).is_inf(),
  )
  @test.assert_eq(
    true,
    _beta_binomial_close(
      @stats.beta_binomial_cdf(3.0, 10.0, 2.5, 3.5) +
      @stats.beta_binomial_sf(3.0, 10.0, 2.5, 3.5),
      1.0,
    ),
  )
}

///|
test "beta_binomial ppf and isf return the minimal integer" {
  @test.assert_eq(
    true,
    _beta_binomial_close(@stats.beta_binomial_ppf(0.5, 10.0, 2.5, 3.5), 4.0),
  )
  @test.assert_eq(
    true,
    _beta_binomial_close(@stats.beta_binomial_ppf(0.9, 10.0, 2.5, 3.5), 7.0),
  )
  @test.assert_eq(
    true,
    _beta_binomial_close(@stats.beta_binomial_isf(0.1, 10.0, 2.5, 3.5), 7.0),
  )
  @test.assert_eq(
    true,
    _beta_binomial_close(@stats.beta_binomial_isf(0.02, 10.0, 2.5, 3.5), 9.0),
  )
  @test.assert_eq(
    true,
    _beta_binomial_close(@stats.beta_binomial_ppf(0.0, 10.0, 2.5, 3.5), 0.0),
  )
  @test.assert_eq(
    true,
    _beta_binomial_close(@stats.beta_binomial_ppf(1.0, 10.0, 2.5, 3.5), 10.0),
  )
  @test.assert_eq(
    true,
    _beta_binomial_close(@stats.beta_binomial_isf(0.0, 10.0, 2.5, 3.5), 10.0),
  )
  @test.assert_eq(
    true,
    _beta_binomial_close(@stats.beta_binomial_isf(1.0, 10.0, 2.5, 3.5), 0.0),
  )
  // 定义自检：ppf(p) 是第一个 cdf ≥ p 的整数
  let q = 0.37
  let k = @stats.beta_binomial_ppf(q, 10.0, 2.5, 3.5)
  @test.assert_eq(true, @stats.beta_binomial_cdf(k, 10.0, 2.5, 3.5) >= q)
  @test.assert_eq(true, @stats.beta_binomial_cdf(k - 1.0, 10.0, 2.5, 3.5) < q)
  let k2 = @stats.beta_binomial_isf(0.3, 10.0, 2.5, 3.5)
  @test.assert_eq(true, @stats.beta_binomial_sf(k2, 10.0, 2.5, 3.5) <= 0.3)
  @test.assert_eq(true, @stats.beta_binomial_sf(k2 - 1.0, 10.0, 2.5, 3.5) > 0.3)
  // ppf 与 isf 互补
  @test.assert_eq(
    true,
    _beta_binomial_close(
      @stats.beta_binomial_ppf(0.999, 10.0, 2.5, 3.5),
      @stats.beta_binomial_isf(0.001, 10.0, 2.5, 3.5),
    ),
  )
  // n = 0 的退化情形
  @test.assert_eq(
    true,
    _beta_binomial_close(@stats.beta_binomial_pmf(0.0, 0.0, 2.0, 3.0), 1.0),
  )
  @test.assert_eq(
    true,
    _beta_binomial_close(@stats.beta_binomial_cdf(0.0, 0.0, 2.0, 3.0), 1.0),
  )
}

///|
test "beta_binomial functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.beta_binomial_pmf(1.0, -1.0, 2.0, 3.0) |> ignore },
    fn() raise { @stats.beta_binomial_pmf(1.0, 10.5, 2.0, 3.0) |> ignore },
    fn() raise { @stats.beta_binomial_pmf(1.0, 10.0, 0.0, 3.0) |> ignore },
    fn() raise { @stats.beta_binomial_pmf(1.0, 10.0, -2.0, 3.0) |> ignore },
    fn() raise { @stats.beta_binomial_pmf(1.0, 10.0, 2.0, 0.0) |> ignore },
    fn() raise { @stats.beta_binomial_pmf(1.0, 10.0, 2.0, -3.0) |> ignore },
    fn() raise { @stats.beta_binomial_logpmf(1.0, -1.0, 2.0, 3.0) |> ignore },
    fn() raise { @stats.beta_binomial_logpmf(1.0, 10.0, 2.0, 0.0) |> ignore },
    fn() raise { @stats.beta_binomial_cdf(1.0, 10.5, 2.0, 3.0) |> ignore },
    fn() raise { @stats.beta_binomial_logcdf(1.0, 10.0, 0.0, 3.0) |> ignore },
    fn() raise { @stats.beta_binomial_sf(1.0, -1.0, 2.0, 3.0) |> ignore },
    fn() raise { @stats.beta_binomial_logsf(1.0, 10.0, 2.0, -1.0) |> ignore },
    fn() raise { @stats.beta_binomial_ppf(0.5, -1.0, 2.0, 3.0) |> ignore },
    fn() raise { @stats.beta_binomial_isf(0.5, 10.0, 0.0, 3.0) |> ignore },
    fn() raise { @stats.beta_binomial_ppf(-0.1, 10.0, 2.0, 3.0) |> ignore },
    fn() raise { @stats.beta_binomial_ppf(1.5, 10.0, 2.0, 3.0) |> ignore },
    fn() raise { @stats.beta_binomial_isf(-0.1, 10.0, 2.0, 3.0) |> ignore },
    fn() raise { @stats.beta_binomial_isf(1.5, 10.0, 2.0, 3.0) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
