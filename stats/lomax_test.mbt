///|
/// Lomax 分布 Lomax(alpha = 3, lambda = 2) 的八个入口黄金值回归。
/// 黄金值由 mpmath（40 位十进制）算得；容差 1e-13（绝对值）。

///|
fn _lomax_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "lomax pdf and logpdf match golden values" {
  @test.assert_eq(true, _lomax_close(@stats.lomax_pdf(0.5, 3.0, 2.0), 0.6144))
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_logpdf(0.5, 3.0, 2.0), -0.4871090971486746),
  )
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_pdf(1, 3.0, 2.0), 0.2962962962962963),
  )
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_logpdf(1, 3.0, 2.0), -1.2163953243244932),
  )
  @test.assert_eq(true, _lomax_close(@stats.lomax_pdf(2, 3.0, 2.0), 0.09375))
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_logpdf(2, 3.0, 2.0), -2.367123614131617),
  )
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_pdf(5, 3.0, 2.0), 0.009995835068721367),
  )
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_logpdf(5, 3.0, 2.0), -4.605586765873308),
  )
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_pdf(10, 3.0, 2.0), 0.0011574074074074073),
  )
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_logpdf(10, 3.0, 2.0), -6.761572768804055),
  )
  // 支撑左端点：密度取 alpha / lambda，logpdf 取 ln(alpha / lambda)
  @test.assert_eq(true, _lomax_close(@stats.lomax_pdf(0.0, 3.0, 2.0), 1.5))
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_logpdf(0.0, 3.0, 2.0), 0.4054651081081644),
  )
  // 支撑外由钳位取 x = 0 的极限值
  @test.assert_eq(true, _lomax_close(@stats.lomax_pdf(-1.0, 3.0, 2.0), 1.5))
}

///|
test "lomax cdf and logcdf match golden values" {
  @test.assert_eq(true, _lomax_close(@stats.lomax_cdf(0.5, 3.0, 2.0), 0.488))
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_logcdf(0.5, 3.0, 2.0), -0.7174398731289898),
  )
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_cdf(1, 3.0, 2.0), 0.7037037037037037),
  )
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_logcdf(1, 3.0, 2.0), -0.35139788683788864),
  )
  @test.assert_eq(true, _lomax_close(@stats.lomax_cdf(2, 3.0, 2.0), 0.875))
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_logcdf(2, 3.0, 2.0), -0.13353139262452263),
  )
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_cdf(5, 3.0, 2.0), 0.9766763848396501),
  )
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_logcdf(5, 3.0, 2.0), -0.02359991534087348),
  )
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_cdf(10, 3.0, 2.0), 0.9953703703703703),
  )
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_logcdf(10, 3.0, 2.0), -0.004640379556502205),
  )
  // 左端点：cdf = 0、logcdf = -inf；左尾 logcdf 在 cdf 已丢失时仍然有限
  @test.assert_eq(true, _lomax_close(@stats.lomax_cdf(0.0, 3.0, 2.0), 0.0))
  @test.assert_eq(true, @stats.lomax_logcdf(0.0, 3.0, 2.0).is_inf())
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_cdf(1.0e-12, 3.0, 2.0), 1.4999999999985e-12),
  )
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_logcdf(1.0e-12, 3.0, 2.0), -27.225556007821385),
  )
}

///|
test "lomax sf and logsf match golden values" {
  @test.assert_eq(true, _lomax_close(@stats.lomax_sf(0.5, 3.0, 2.0), 0.512))
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_logsf(0.5, 3.0, 2.0), -0.6694306539426292),
  )
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_sf(1, 3.0, 2.0), 0.2962962962962963),
  )
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_logsf(1, 3.0, 2.0), -1.2163953243244932),
  )
  @test.assert_eq(true, _lomax_close(@stats.lomax_sf(2, 3.0, 2.0), 0.125))
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_logsf(2, 3.0, 2.0), -2.0794415416798357),
  )
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_sf(5, 3.0, 2.0), 0.023323615160349854),
  )
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_logsf(5, 3.0, 2.0), -3.758288905486104),
  )
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_sf(10, 3.0, 2.0), 0.004629629629629629),
  )
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_logsf(10, 3.0, 2.0), -5.375278407684165),
  )
  // 端点与互补
  @test.assert_eq(true, _lomax_close(@stats.lomax_sf(0.0, 3.0, 2.0), 1.0))
  @test.assert_eq(true, _lomax_close(@stats.lomax_logsf(0.0, 3.0, 2.0), 0.0))
  @test.assert_eq(
    true,
    _lomax_close(
      @stats.lomax_cdf(1.7, 3.0, 2.0) + @stats.lomax_sf(1.7, 3.0, 2.0),
      1.0,
    ),
  )
  @test.assert_eq(
    true,
    _lomax_close(
      @stats.lomax_logsf(1.7, 3.0, 2.0),
      @math.ln(@stats.lomax_sf(1.7, 3.0, 2.0)),
    ),
  )
}

///|
test "lomax ppf and isf invert cdf" {
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_ppf(0.1, 3.0, 2.0), 0.07148833730257258),
  )
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_isf(0.1, 3.0, 2.0), 2.3088693800637676),
  )
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_ppf(0.25, 3.0, 2.0), 0.2012848325964178),
  )
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_isf(0.25, 3.0, 2.0), 1.174802103936399),
  )
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_ppf(0.5, 3.0, 2.0), 0.5198420997897464),
  )
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_isf(0.5, 3.0, 2.0), 0.5198420997897464),
  )
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_ppf(0.75, 3.0, 2.0), 1.174802103936399),
  )
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_isf(0.75, 3.0, 2.0), 0.2012848325964178),
  )
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_ppf(0.9, 3.0, 2.0), 2.3088693800637676),
  )
  @test.assert_eq(
    true,
    _lomax_close(@stats.lomax_isf(0.9, 3.0, 2.0), 0.07148833730257258),
  )
  // 端点：ppf(0) = 0、ppf(1) = +inf、isf(0) = +inf、isf(1) = 0
  @test.assert_eq(true, _lomax_close(@stats.lomax_ppf(0.0, 3.0, 2.0), 0.0))
  @test.assert_eq(true, @stats.lomax_ppf(1.0, 3.0, 2.0).is_inf())
  @test.assert_eq(true, @stats.lomax_isf(0.0, 3.0, 2.0).is_inf())
  @test.assert_eq(true, _lomax_close(@stats.lomax_isf(1.0, 3.0, 2.0), 0.0))
  // round-trip
  @test.assert_eq(
    true,
    _lomax_close(
      @stats.lomax_ppf(@stats.lomax_cdf(2.3, 3.0, 2.0), 3.0, 2.0),
      2.3,
    ),
  )
  @test.assert_eq(
    true,
    _lomax_close(
      @stats.lomax_isf(@stats.lomax_sf(7.1, 3.0, 2.0), 3.0, 2.0),
      7.1,
    ),
  )
}

///|
test "lomax functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.lomax_pdf(1.0, 0.0, 2.0) |> ignore },
    fn() raise { @stats.lomax_logpdf(1.0, -1.0, 2.0) |> ignore },
    fn() raise { @stats.lomax_cdf(1.0, 3.0, 0.0) |> ignore },
    fn() raise { @stats.lomax_logcdf(1.0, 3.0, -2.0) |> ignore },
    fn() raise { @stats.lomax_sf(1.0, 0.0, 2.0) |> ignore },
    fn() raise { @stats.lomax_logsf(1.0, 3.0, 0.0) |> ignore },
    fn() raise { @stats.lomax_ppf(0.5, -3.0, 2.0) |> ignore },
    fn() raise { @stats.lomax_isf(0.5, 3.0, -4.0) |> ignore },
    fn() raise { @stats.lomax_ppf(-0.1, 3.0, 2.0) |> ignore },
    fn() raise { @stats.lomax_ppf(1.5, 3.0, 2.0) |> ignore },
    fn() raise { @stats.lomax_isf(-0.1, 3.0, 2.0) |> ignore },
    fn() raise { @stats.lomax_isf(1.5, 3.0, 2.0) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
