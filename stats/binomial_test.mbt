///|
/// 二项分布 Binomial(n, p) 的 pmf/logpmf/cdf/logcdf/ppf/sf/logsf/isf 回归。
/// 黄金值由 mpmath 40 位精度计算；容差 1e-13（绝对值）。

///|
fn _binomial_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "binomial pmf and logpmf match golden values" {
  @test.assert_eq(
    true,
    _binomial_close(@stats.binomial_pmf(6.0, 20.0, 0.3), 0.19163898275344258),
  )
  @test.assert_eq(
    true,
    _binomial_close(@stats.binomial_pmf(0.0, 20.0, 0.3), 0.00079792266297612001),
  )
  @test.assert_eq(
    true,
    _binomial_close(
      @stats.binomial_logpmf(6.0, 20.0, 0.3),
      -1.65214197509316673,
    ),
  )
  // 越界与非整数点没有质量
  @test.assert_eq(
    true,
    _binomial_close(@stats.binomial_pmf(-1.0, 20.0, 0.3), 0.0),
  )
  @test.assert_eq(
    true,
    _binomial_close(@stats.binomial_pmf(21.0, 20.0, 0.3), 0.0),
  )
  @test.assert_eq(
    true,
    _binomial_close(@stats.binomial_pmf(2.5, 20.0, 0.3), 0.0),
  )
  @test.assert_eq(true, @stats.binomial_logpmf(2.5, 20.0, 0.3).is_inf())
  // p = 0 与 p = 1 的退化点
  @test.assert_eq(
    true,
    _binomial_close(@stats.binomial_pmf(0.0, 20.0, 0.0), 1.0),
  )
  @test.assert_eq(
    true,
    _binomial_close(@stats.binomial_pmf(1.0, 20.0, 0.0), 0.0),
  )
  @test.assert_eq(
    true,
    _binomial_close(@stats.binomial_pmf(20.0, 20.0, 1.0), 1.0),
  )
  @test.assert_eq(
    true,
    _binomial_close(@stats.binomial_pmf(19.0, 20.0, 1.0), 0.0),
  )
  @test.assert_eq(
    true,
    _binomial_close(@stats.binomial_pmf(5.0, 20.0, 0.0), 0.0),
  )
}

///|
test "binomial cdf logcdf sf logsf match golden values" {
  @test.assert_eq(
    true,
    _binomial_close(@stats.binomial_cdf(6.0, 20.0, 0.3), 0.608009812200923963),
  )
  @test.assert_eq(
    true,
    _binomial_close(@stats.binomial_sf(6.0, 20.0, 0.3), 0.391990187799076037),
  )
  @test.assert_eq(
    true,
    _binomial_close(
      @stats.binomial_logcdf(6.0, 20.0, 0.3),
      @math.ln(0.608009812200923963),
    ),
  )
  @test.assert_eq(
    true,
    _binomial_close(
      @stats.binomial_logsf(6.0, 20.0, 0.3),
      @math.ln(0.391990187799076037),
    ),
  )
  @test.assert_eq(
    true,
    _binomial_close(@stats.binomial_cdf(-0.5, 20.0, 0.3), 0.0),
  )
  @test.assert_eq(
    true,
    _binomial_close(@stats.binomial_cdf(20.0, 20.0, 0.3), 1.0),
  )
  @test.assert_eq(
    true,
    _binomial_close(@stats.binomial_sf(-0.5, 20.0, 0.3), 1.0),
  )
  @test.assert_eq(
    true,
    _binomial_close(@stats.binomial_sf(20.0, 20.0, 0.3), 0.0),
  )
  @test.assert_eq(true, @stats.binomial_logcdf(-0.5, 20.0, 0.3).is_inf())
  @test.assert_eq(
    true,
    _binomial_close(@stats.binomial_logsf(-0.5, 20.0, 0.3), 0.0),
  )
  @test.assert_eq(
    true,
    _binomial_close(
      @stats.binomial_cdf(6.0, 20.0, 0.3) + @stats.binomial_sf(6.0, 20.0, 0.3),
      1.0,
    ),
  )
}

///|
test "binomial ppf and isf return the minimal integer" {
  // P(X ≤ 8) < 0.9 ≤ P(X ≤ 9)
  @test.assert_eq(
    true,
    _binomial_close(@stats.binomial_ppf(0.9, 20.0, 0.3), 9.0),
  )
  @test.assert_eq(
    true,
    _binomial_close(@stats.binomial_isf(0.1, 20.0, 0.3), 9.0),
  )
  @test.assert_eq(
    true,
    _binomial_close(@stats.binomial_ppf(0.0, 20.0, 0.3), 0.0),
  )
  @test.assert_eq(
    true,
    _binomial_close(@stats.binomial_ppf(1.0, 20.0, 0.3), 20.0),
  )
  @test.assert_eq(
    true,
    _binomial_close(@stats.binomial_isf(0.0, 20.0, 0.3), 20.0),
  )
  @test.assert_eq(
    true,
    _binomial_close(@stats.binomial_isf(1.0, 20.0, 0.3), 0.0),
  )
  // 定义自检
  let p = 0.37
  let k = @stats.binomial_ppf(p, 20.0, 0.3)
  @test.assert_eq(true, @stats.binomial_cdf(k, 20.0, 0.3) >= p)
  @test.assert_eq(true, @stats.binomial_cdf(k - 1.0, 20.0, 0.3) < p)
}

///|
test "binomial functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.binomial_pmf(1.0, -1.0, 0.5) |> ignore },
    fn() raise { @stats.binomial_pmf(1.0, 2.5, 0.5) |> ignore },
    fn() raise { @stats.binomial_pmf(1.0, 4.0, -0.1) |> ignore },
    fn() raise { @stats.binomial_pmf(1.0, 4.0, 1.1) |> ignore },
    fn() raise { @stats.binomial_logpmf(1.0, -1.0, 0.5) |> ignore },
    fn() raise { @stats.binomial_cdf(1.0, 2.5, 0.5) |> ignore },
    fn() raise { @stats.binomial_logcdf(1.0, 4.0, 2.0) |> ignore },
    fn() raise { @stats.binomial_sf(1.0, -2.0, 0.5) |> ignore },
    fn() raise { @stats.binomial_logsf(1.0, 4.0, -0.5) |> ignore },
    fn() raise { @stats.binomial_ppf(0.5, 2.5, 0.5) |> ignore },
    fn() raise { @stats.binomial_isf(0.5, 4.0, 2.0) |> ignore },
    fn() raise { @stats.binomial_ppf(-0.1, 4.0, 0.5) |> ignore },
    fn() raise { @stats.binomial_ppf(1.5, 4.0, 0.5) |> ignore },
    fn() raise { @stats.binomial_isf(-0.1, 4.0, 0.5) |> ignore },
    fn() raise { @stats.binomial_isf(1.5, 4.0, 0.5) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
