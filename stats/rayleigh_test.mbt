///|
/// Rayleigh 分布 Rayleigh(sigma) 的 pdf/logpdf/cdf/logcdf/ppf/sf/logsf/isf 黄金值回归。
/// 黄金值由 mpmath（40 位十进制）算得；容差 1e-13（绝对值）。

///|
fn _rayleigh_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "rayleigh pdf and logpdf match golden values" {
  // Rayleigh(sigma = 2)
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_pdf(0.5, 2.0), 0.121154154309543),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_pdf(1.0, 2.0), 0.22062422564614886),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_pdf(2.0, 2.0), 0.3032653298563167),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_pdf(4.0, 2.0), 0.1353352832366127),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_pdf(7.0, 2.0), 0.003828109456820049),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_logpdf(0.5, 2.0), -2.110691541679836),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_logpdf(2.0, 2.0), -1.1931471805599453),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_logpdf(7.0, 2.0), -5.565384212064577),
  )
  // 支撑边界：x < 0 密度为 0；x = 0 处 logpdf = -inf
  @test.assert_eq(true, _rayleigh_close(@stats.rayleigh_pdf(-1.0, 2.0), 0.0))
  @test.assert_eq(true, _rayleigh_close(@stats.rayleigh_pdf(0.0, 2.0), 0.0))
  @test.assert_eq(true, @stats.rayleigh_logpdf(0.0, 2.0).is_inf())
  @test.assert_eq(true, @stats.rayleigh_logpdf(0.0, 2.0) < 0.0)
  @test.assert_eq(true, @stats.rayleigh_logpdf(-1.0, 2.0).is_inf())
}

///|
test "rayleigh cdf and logcdf match golden values" {
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_cdf(0.5, 2.0), 0.03076676552365592),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_cdf(1.0, 2.0), 0.1175030974154046),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_cdf(2.0, 2.0), 0.3934693402873666),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_cdf(4.0, 2.0), 0.8646647167633873),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_cdf(7.0, 2.0), 0.9978125088818171),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_logcdf(0.5, 2.0), -3.4813202130266917),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_logcdf(2.0, 2.0), -0.9327521295671886),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_logcdf(4.0, 2.0), -0.14541345786885906),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_logcdf(7.0, 2.0), -0.002189887171747254),
  )
  // 远右尾：logcdf = -exp(-t) 仍在有效位内
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_logcdf(20.0, 2.0), -1.928749847963918e-22),
  )
  @test.assert_eq(true, _rayleigh_close(@stats.rayleigh_cdf(0.0, 2.0), 0.0))
  @test.assert_eq(true, _rayleigh_close(@stats.rayleigh_cdf(-1.0, 2.0), 0.0))
  @test.assert_eq(true, @stats.rayleigh_logcdf(-1.0, 2.0).is_inf())
  @test.assert_eq(true, @stats.rayleigh_logcdf(-1.0, 2.0) < 0.0)
}

///|
test "rayleigh sf and logsf match golden values" {
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_sf(0.5, 2.0), 0.9692332344763441),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_sf(1.0, 2.0), 0.8824969025845955),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_sf(2.0, 2.0), 0.6065306597126334),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_sf(4.0, 2.0), 0.1353352832366127),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_sf(7.0, 2.0), 0.002187491118182885),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_sf(20.0, 2.0), 1.928749847963918e-22),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_logsf(0.5, 2.0), -0.03125),
  )
  @test.assert_eq(true, _rayleigh_close(@stats.rayleigh_logsf(2.0, 2.0), -0.5))
  @test.assert_eq(true, _rayleigh_close(@stats.rayleigh_logsf(4.0, 2.0), -2.0))
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_logsf(7.0, 2.0), -6.125),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_logsf(30.0, 2.0), -112.5),
  )
  @test.assert_eq(true, _rayleigh_close(@stats.rayleigh_sf(-1.0, 2.0), 1.0))
  @test.assert_eq(true, _rayleigh_close(@stats.rayleigh_logsf(-1.0, 2.0), 0.0))
  // 互补与对数一致
  @test.assert_eq(
    true,
    _rayleigh_close(
      @stats.rayleigh_cdf(3.3, 2.0) + @stats.rayleigh_sf(3.3, 2.0),
      1.0,
    ),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(
      @stats.rayleigh_logcdf(1.7, 2.0),
      @math.ln(@stats.rayleigh_cdf(1.7, 2.0)),
    ),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(
      @stats.rayleigh_logsf(1.7, 2.0),
      @math.ln(@stats.rayleigh_sf(1.7, 2.0)),
    ),
  )
}

///|
test "rayleigh ppf and isf invert cdf" {
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_ppf(0.1, 2.0), 0.9180872100528416),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_ppf(0.25, 2.0), 1.5170552328818643),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_ppf(0.5, 2.0), 2.3548200450309493),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_ppf(0.75, 2.0), 3.330218444630791),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_ppf(0.9, 2.0), 4.291932052578695),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_isf(0.1, 2.0), 4.291932052578695),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_isf(0.25, 2.0), 3.330218444630791),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_isf(0.5, 2.0), 2.3548200450309493),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_isf(0.75, 2.0), 1.5170552328818643),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_isf(0.9, 2.0), 0.9180872100528416),
  )
  // 左端点附近：ppf(1e-6) 用 log1p 保精度
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_ppf(1.0e-6, 2.0), 0.002828427831853354),
  )
  // 端点：ppf(0) = 0、ppf(1) = +inf；isf(0) = +inf、isf(1) = 0
  @test.assert_eq(true, _rayleigh_close(@stats.rayleigh_ppf(0.0, 2.0), 0.0))
  @test.assert_eq(true, @stats.rayleigh_ppf(1.0, 2.0).is_inf())
  @test.assert_eq(true, @stats.rayleigh_isf(0.0, 2.0).is_inf())
  @test.assert_eq(true, _rayleigh_close(@stats.rayleigh_isf(1.0, 2.0), 0.0))
  // round-trip
  @test.assert_eq(
    true,
    _rayleigh_close(
      @stats.rayleigh_ppf(@stats.rayleigh_cdf(3.1, 2.0), 2.0),
      3.1,
    ),
  )
  @test.assert_eq(
    true,
    _rayleigh_close(@stats.rayleigh_isf(@stats.rayleigh_sf(5.4, 2.0), 2.0), 5.4),
  )
}

///|
test "rayleigh functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.rayleigh_pdf(1.0, 0.0) |> ignore },
    fn() raise { @stats.rayleigh_logpdf(1.0, -1.0) |> ignore },
    fn() raise { @stats.rayleigh_cdf(1.0, -2.0) |> ignore },
    fn() raise { @stats.rayleigh_logcdf(1.0, 0.0) |> ignore },
    fn() raise { @stats.rayleigh_sf(1.0, -0.5) |> ignore },
    fn() raise { @stats.rayleigh_logsf(1.0, 0.0) |> ignore },
    fn() raise { @stats.rayleigh_ppf(0.5, -3.0) |> ignore },
    fn() raise { @stats.rayleigh_isf(0.5, 0.0) |> ignore },
    fn() raise { @stats.rayleigh_ppf(-0.1, 2.0) |> ignore },
    fn() raise { @stats.rayleigh_ppf(1.5, 2.0) |> ignore },
    fn() raise { @stats.rayleigh_isf(-0.1, 2.0) |> ignore },
    fn() raise { @stats.rayleigh_isf(1.5, 2.0) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
