///|
/// 离散均匀分布 Dunif(a, b) 的 pmf/logpmf/cdf/logcdf/sf/logsf/ppf/isf 回归。
/// 黄金值由 mpmath 40 位精度计算；容差 1e-15（该分布是闭式有理数）。

///|
fn _dunif_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-15
}

///|
test "discrete_uniform pmf and logpmf match golden values" {
  @test.assert_eq(
    true,
    _dunif_close(@stats.discrete_uniform_pmf(5.0, 2.0, 9.0), 0.125),
  )
  @test.assert_eq(
    true,
    _dunif_close(
      @stats.discrete_uniform_logpmf(5.0, 2.0, 9.0),
      -2.0794415416798359283,
    ),
  )
  // 支撑集外与非整数点没有质量
  @test.assert_eq(
    true,
    _dunif_close(@stats.discrete_uniform_pmf(1.0, 2.0, 9.0), 0.0),
  )
  @test.assert_eq(
    true,
    _dunif_close(@stats.discrete_uniform_pmf(10.0, 2.0, 9.0), 0.0),
  )
  @test.assert_eq(
    true,
    _dunif_close(@stats.discrete_uniform_pmf(5.5, 2.0, 9.0), 0.0),
  )
  @test.assert_eq(true, @stats.discrete_uniform_logpmf(1.0, 2.0, 9.0).is_inf())
  @test.assert_eq(true, @stats.discrete_uniform_logpmf(5.5, 2.0, 9.0).is_inf())
  // 退化到单点
  @test.assert_eq(
    true,
    _dunif_close(@stats.discrete_uniform_pmf(4.0, 4.0, 4.0), 1.0),
  )
}

///|
test "discrete_uniform cdf logcdf sf logsf match golden values" {
  @test.assert_eq(
    true,
    _dunif_close(@stats.discrete_uniform_cdf(5.0, 2.0, 9.0), 0.5),
  )
  @test.assert_eq(
    true,
    _dunif_close(@stats.discrete_uniform_sf(5.0, 2.0, 9.0), 0.5),
  )
  @test.assert_eq(
    true,
    _dunif_close(@stats.discrete_uniform_cdf(6.0, 2.0, 9.0), 0.625),
  )
  @test.assert_eq(
    true,
    _dunif_close(@stats.discrete_uniform_logcdf(5.0, 2.0, 9.0), @math.ln(0.5)),
  )
  @test.assert_eq(
    true,
    _dunif_close(@stats.discrete_uniform_logsf(5.0, 2.0, 9.0), @math.ln(0.5)),
  )
  // floor 口径：5.9 与 5.0 同值
  @test.assert_eq(
    true,
    _dunif_close(
      @stats.discrete_uniform_cdf(5.9, 2.0, 9.0),
      @stats.discrete_uniform_cdf(5.0, 2.0, 9.0),
    ),
  )
  @test.assert_eq(
    true,
    _dunif_close(@stats.discrete_uniform_cdf(1.5, 2.0, 9.0), 0.0),
  )
  @test.assert_eq(
    true,
    _dunif_close(@stats.discrete_uniform_sf(1.5, 2.0, 9.0), 1.0),
  )
  @test.assert_eq(true, @stats.discrete_uniform_logcdf(1.5, 2.0, 9.0).is_inf())
  @test.assert_eq(
    true,
    _dunif_close(@stats.discrete_uniform_logsf(1.5, 2.0, 9.0), 0.0),
  )
  // 上界封顶
  @test.assert_eq(
    true,
    _dunif_close(@stats.discrete_uniform_cdf(9.0, 2.0, 9.0), 1.0),
  )
  @test.assert_eq(
    true,
    _dunif_close(@stats.discrete_uniform_sf(9.0, 2.0, 9.0), 0.0),
  )
  @test.assert_eq(true, @stats.discrete_uniform_logsf(9.0, 2.0, 9.0).is_inf())
  @test.assert_eq(
    true,
    _dunif_close(
      @stats.discrete_uniform_cdf(4.0, 2.0, 9.0) +
      @stats.discrete_uniform_sf(4.0, 2.0, 9.0),
      1.0,
    ),
  )
}

///|
test "discrete_uniform ppf and isf are closed form" {
  @test.assert_eq(
    true,
    _dunif_close(@stats.discrete_uniform_ppf(0.6, 2.0, 9.0), 6.0),
  )
  @test.assert_eq(
    true,
    _dunif_close(@stats.discrete_uniform_isf(0.2, 2.0, 9.0), 8.0),
  )
  @test.assert_eq(
    true,
    _dunif_close(@stats.discrete_uniform_ppf(0.0, 2.0, 9.0), 2.0),
  )
  @test.assert_eq(
    true,
    _dunif_close(@stats.discrete_uniform_ppf(1.0, 2.0, 9.0), 9.0),
  )
  @test.assert_eq(
    true,
    _dunif_close(@stats.discrete_uniform_isf(0.0, 2.0, 9.0), 9.0),
  )
  @test.assert_eq(
    true,
    _dunif_close(@stats.discrete_uniform_isf(1.0, 2.0, 9.0), 2.0),
  )
  // 退化到单点：任何分位数都是该点
  @test.assert_eq(
    true,
    _dunif_close(@stats.discrete_uniform_ppf(0.3, 4.0, 4.0), 4.0),
  )
  @test.assert_eq(
    true,
    _dunif_close(@stats.discrete_uniform_isf(0.7, 4.0, 4.0), 4.0),
  )
  // ppf 与 isf 互补：ppf(p) == isf(1 - p)
  @test.assert_eq(
    true,
    _dunif_close(
      @stats.discrete_uniform_ppf(0.37, 2.0, 9.0),
      @stats.discrete_uniform_isf(0.63, 2.0, 9.0),
    ),
  )
  // 定义自检：ppf(p) 是第一个 cdf ≥ p 的整数
  let q = 0.37
  let k = @stats.discrete_uniform_ppf(q, 2.0, 9.0)
  @test.assert_eq(true, @stats.discrete_uniform_cdf(k, 2.0, 9.0) >= q)
  @test.assert_eq(true, @stats.discrete_uniform_cdf(k - 1.0, 2.0, 9.0) < q)
}

///|
test "discrete_uniform functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.discrete_uniform_pmf(1.0, 2.5, 9.0) |> ignore },
    fn() raise { @stats.discrete_uniform_pmf(1.0, 2.0, 9.5) |> ignore },
    fn() raise { @stats.discrete_uniform_pmf(1.0, 9.0, 2.0) |> ignore },
    fn() raise { @stats.discrete_uniform_logpmf(1.0, 9.0, 2.0) |> ignore },
    fn() raise { @stats.discrete_uniform_cdf(1.0, 9.0, 2.0) |> ignore },
    fn() raise { @stats.discrete_uniform_logcdf(1.0, 9.0, 2.0) |> ignore },
    fn() raise { @stats.discrete_uniform_sf(1.0, 2.5, 9.0) |> ignore },
    fn() raise { @stats.discrete_uniform_logsf(1.0, 2.0, 9.5) |> ignore },
    fn() raise { @stats.discrete_uniform_ppf(0.5, 9.0, 2.0) |> ignore },
    fn() raise { @stats.discrete_uniform_isf(0.5, 2.5, 9.0) |> ignore },
    fn() raise { @stats.discrete_uniform_ppf(-0.1, 2.0, 9.0) |> ignore },
    fn() raise { @stats.discrete_uniform_ppf(1.5, 2.0, 9.0) |> ignore },
    fn() raise { @stats.discrete_uniform_isf(-0.1, 2.0, 9.0) |> ignore },
    fn() raise { @stats.discrete_uniform_isf(1.5, 2.0, 9.0) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
