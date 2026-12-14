///|
/// Beta 分布 Beta(a, b) 的 pdf/logpdf/cdf/logcdf/ppf/sf/logsf/isf 回归。
/// 黄金值由 mpmath 40 位精度计算；容差 1e-12（绝对值），分位数 1e-10。

///|
fn _beta_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-12
}

///|
test "beta pdf and logpdf match golden values" {
  @test.assert_eq(
    true,
    _beta_close(@stats.beta_pdf(0.4, 2.5, 3.5), 1.9161828587118824),
  )
  @test.assert_eq(
    true,
    _beta_close(@stats.beta_logpdf(0.4, 2.5, 3.5), 0.650335112735843304),
  )
  // 区间外为 0 / -inf
  @test.assert_eq(true, _beta_close(@stats.beta_pdf(-0.1, 2.5, 3.5), 0.0))
  @test.assert_eq(true, _beta_close(@stats.beta_pdf(1.1, 2.5, 3.5), 0.0))
  @test.assert_eq(true, @stats.beta_logpdf(-0.1, 2.5, 3.5).is_inf())
  @test.assert_eq(true, @stats.beta_logpdf(1.1, 2.5, 3.5).is_inf())
  // 端点：a=1 时 f(0)=b，a>1 时 f(0)=0，a<1 时 f(0)=inf
  @test.assert_eq(true, _beta_close(@stats.beta_pdf(0.0, 1.0, 3.0), 3.0))
  @test.assert_eq(true, _beta_close(@stats.beta_pdf(0.0, 2.0, 3.0), 0.0))
  @test.assert_eq(true, @stats.beta_pdf(0.0, 0.5, 3.0).is_inf())
  @test.assert_eq(true, _beta_close(@stats.beta_pdf(1.0, 3.0, 1.0), 3.0))
  @test.assert_eq(true, _beta_close(@stats.beta_pdf(1.0, 3.0, 2.0), 0.0))
  @test.assert_eq(true, @stats.beta_pdf(1.0, 3.0, 0.5).is_inf())
  // Beta(1,1) 是 U(0,1)：f = 1
  @test.assert_eq(true, _beta_close(@stats.beta_pdf(0.3, 1.0, 1.0), 1.0))
}

///|
test "beta cdf logcdf sf logsf match golden values" {
  @test.assert_eq(
    true,
    _beta_close(@stats.beta_cdf(0.4, 2.5, 3.5), 0.486904191526117355),
  )
  @test.assert_eq(
    true,
    _beta_close(@stats.beta_sf(0.4, 2.5, 3.5), 0.513095808473882645),
  )
  @test.assert_eq(
    true,
    _beta_close(
      @stats.beta_logcdf(0.4, 2.5, 3.5),
      @math.ln(0.486904191526117355),
    ),
  )
  @test.assert_eq(
    true,
    _beta_close(
      @stats.beta_logsf(0.4, 2.5, 3.5),
      @math.ln(0.513095808473882645),
    ),
  )
  // 端点
  @test.assert_eq(true, _beta_close(@stats.beta_cdf(0.0, 2.5, 3.5), 0.0))
  @test.assert_eq(true, _beta_close(@stats.beta_cdf(1.0, 2.5, 3.5), 1.0))
  @test.assert_eq(true, _beta_close(@stats.beta_sf(0.0, 2.5, 3.5), 1.0))
  @test.assert_eq(true, _beta_close(@stats.beta_sf(1.0, 2.5, 3.5), 0.0))
  @test.assert_eq(true, @stats.beta_logcdf(0.0, 2.5, 3.5).is_inf())
  @test.assert_eq(true, _beta_close(@stats.beta_logcdf(1.0, 2.5, 3.5), 0.0))
  @test.assert_eq(true, _beta_close(@stats.beta_logsf(0.0, 2.5, 3.5), 0.0))
  @test.assert_eq(true, @stats.beta_logsf(1.0, 2.5, 3.5).is_inf())
  // cdf + sf = 1
  @test.assert_eq(
    true,
    _beta_close(
      @stats.beta_cdf(0.4, 2.5, 3.5) + @stats.beta_sf(0.4, 2.5, 3.5),
      1.0,
    ),
  )
}

///|
test "beta ppf and isf invert cdf" {
  @test.assert_eq(
    true,
    (@stats.beta_ppf(0.9, 2.5, 3.5) - 0.673152602735417419).abs() < 1.0e-10,
  )
  @test.assert_eq(
    true,
    (@stats.beta_isf(0.01, 2.5, 3.5) - 0.841994222393725848).abs() < 1.0e-10,
  )
  @test.assert_eq(true, _beta_close(@stats.beta_ppf(0.0, 2.5, 3.5), 0.0))
  @test.assert_eq(true, _beta_close(@stats.beta_ppf(1.0, 2.5, 3.5), 1.0))
  @test.assert_eq(true, _beta_close(@stats.beta_isf(0.0, 2.5, 3.5), 1.0))
  @test.assert_eq(true, _beta_close(@stats.beta_isf(1.0, 2.5, 3.5), 0.0))
  // round-trip
  let x = 0.4
  @test.assert_eq(
    true,
    (@stats.beta_ppf(@stats.beta_cdf(x, 2.5, 3.5), 2.5, 3.5) - x).abs() <
    1.0e-10,
  )
  @test.assert_eq(
    true,
    (@stats.beta_isf(@stats.beta_sf(x, 2.5, 3.5), 2.5, 3.5) - x).abs() < 1.0e-10,
  )
}

///|
test "beta functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.beta_pdf(0.5, 0.0, 1.0) |> ignore },
    fn() raise { @stats.beta_pdf(0.5, 1.0, -1.0) |> ignore },
    fn() raise { @stats.beta_logpdf(0.5, 0.0, 1.0) |> ignore },
    fn() raise { @stats.beta_cdf(0.5, -2.0, 1.0) |> ignore },
    fn() raise { @stats.beta_logcdf(0.5, 0.0, 1.0) |> ignore },
    fn() raise { @stats.beta_sf(0.5, 0.0, 1.0) |> ignore },
    fn() raise { @stats.beta_logsf(0.5, 1.0, -1.0) |> ignore },
    fn() raise { @stats.beta_ppf(0.5, 0.0, 1.0) |> ignore },
    fn() raise { @stats.beta_isf(0.5, 0.0, 1.0) |> ignore },
    fn() raise { @stats.beta_ppf(-0.1, 1.0, 1.0) |> ignore },
    fn() raise { @stats.beta_ppf(1.5, 1.0, 1.0) |> ignore },
    fn() raise { @stats.beta_isf(-0.1, 1.0, 1.0) |> ignore },
    fn() raise { @stats.beta_isf(1.5, 1.0, 1.0) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
