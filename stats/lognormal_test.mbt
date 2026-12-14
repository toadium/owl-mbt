///|
/// 对数正态分布 LogNormal(μ, σ) 的 pdf/logpdf/cdf/logcdf/ppf/sf/logsf/isf 回归。
/// 黄金值由 mpmath 40 位精度计算；容差 1e-12（绝对值），分位数 1e-10。

///|
fn _lognormal_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-12
}

///|
test "lognormal pdf and logpdf match golden values" {
  @test.assert_eq(
    true,
    _lognormal_close(@stats.lognormal_pdf(2.0, 0.5, 0.75), 0.257286666446784565),
  )
  @test.assert_eq(
    true,
    _lognormal_close(
      @stats.lognormal_logpdf(2.0, 0.5, 0.75),
      -1.35756438207573145,
    ),
  )
  @test.assert_eq(
    true,
    _lognormal_close(@stats.lognormal_pdf(0.0, 0.5, 0.75), 0.0),
  )
  @test.assert_eq(
    true,
    _lognormal_close(@stats.lognormal_pdf(-1.0, 0.5, 0.75), 0.0),
  )
  @test.assert_eq(true, @stats.lognormal_logpdf(0.0, 0.5, 0.75).is_inf())
  // x = exp(μ) 处 pdf = 1/(exp(μ)·σ·√(2π))
  @test.assert_eq(
    true,
    _lognormal_close(
      @stats.lognormal_pdf(@math.exp(0.5), 0.5, 0.75),
      1.0 / (@math.exp(0.5) * 0.75 * 2.5066282746310002),
    ),
  )
}

///|
test "lognormal cdf logcdf sf logsf match golden values" {
  @test.assert_eq(
    true,
    _lognormal_close(@stats.lognormal_cdf(2.0, 0.5, 0.75), 0.601615005916127506),
  )
  @test.assert_eq(
    true,
    _lognormal_close(@stats.lognormal_sf(2.0, 0.5, 0.75), 0.398384994083872494),
  )
  @test.assert_eq(
    true,
    _lognormal_close(
      @stats.lognormal_logcdf(2.0, 0.5, 0.75),
      @math.ln(0.601615005916127506),
    ),
  )
  @test.assert_eq(
    true,
    _lognormal_close(
      @stats.lognormal_logsf(2.0, 0.5, 0.75),
      @math.ln(0.398384994083872494),
    ),
  )
  // x = exp(μ) 时 cdf = 0.5
  @test.assert_eq(
    true,
    _lognormal_close(@stats.lognormal_cdf(@math.exp(0.5), 0.5, 0.75), 0.5),
  )
  @test.assert_eq(
    true,
    _lognormal_close(@stats.lognormal_cdf(0.0, 0.5, 0.75), 0.0),
  )
  @test.assert_eq(
    true,
    _lognormal_close(@stats.lognormal_sf(0.0, 0.5, 0.75), 1.0),
  )
  @test.assert_eq(true, @stats.lognormal_logcdf(0.0, 0.5, 0.75).is_inf())
  @test.assert_eq(
    true,
    _lognormal_close(@stats.lognormal_logsf(0.0, 0.5, 0.75), 0.0),
  )
}

///|
test "lognormal ppf and isf invert cdf" {
  @test.assert_eq(
    true,
    (@stats.lognormal_ppf(0.9, 0.5, 0.75) - 4.31097317873761071).abs() < 1.0e-10,
  )
  @test.assert_eq(
    true,
    (@stats.lognormal_isf(0.05, 0.5, 0.75) - 5.66122454891891625).abs() <
    1.0e-10,
  )
  @test.assert_eq(
    true,
    _lognormal_close(@stats.lognormal_ppf(0.0, 0.5, 0.75), 0.0),
  )
  @test.assert_eq(true, @stats.lognormal_ppf(1.0, 0.5, 0.75).is_inf())
  @test.assert_eq(true, @stats.lognormal_isf(0.0, 0.5, 0.75).is_inf())
  @test.assert_eq(
    true,
    _lognormal_close(@stats.lognormal_isf(1.0, 0.5, 0.75), 0.0),
  )
  // round-trip
  let x = 2.0
  @test.assert_eq(
    true,
    (@stats.lognormal_ppf(@stats.lognormal_cdf(x, 0.5, 0.75), 0.5, 0.75) - x).abs() <
    1.0e-10,
  )
  @test.assert_eq(
    true,
    (@stats.lognormal_isf(@stats.lognormal_sf(x, 0.5, 0.75), 0.5, 0.75) - x).abs() <
    1.0e-10,
  )
}

///|
test "lognormal functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.lognormal_pdf(1.0, 0.0, 0.0) |> ignore },
    fn() raise { @stats.lognormal_pdf(1.0, 0.0, -1.0) |> ignore },
    fn() raise { @stats.lognormal_logpdf(1.0, 0.0, 0.0) |> ignore },
    fn() raise { @stats.lognormal_cdf(1.0, 0.0, -2.0) |> ignore },
    fn() raise { @stats.lognormal_logcdf(1.0, 0.0, 0.0) |> ignore },
    fn() raise { @stats.lognormal_sf(1.0, 0.0, 0.0) |> ignore },
    fn() raise { @stats.lognormal_logsf(1.0, 0.0, -1.0) |> ignore },
    fn() raise { @stats.lognormal_ppf(0.5, 0.0, 0.0) |> ignore },
    fn() raise { @stats.lognormal_isf(0.5, 0.0, 0.0) |> ignore },
    fn() raise { @stats.lognormal_ppf(-0.1, 0.0, 1.0) |> ignore },
    fn() raise { @stats.lognormal_ppf(1.5, 0.0, 1.0) |> ignore },
    fn() raise { @stats.lognormal_isf(-0.1, 0.0, 1.0) |> ignore },
    fn() raise { @stats.lognormal_isf(1.5, 0.0, 1.0) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
