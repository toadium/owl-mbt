///|
/// 对数逻辑分布 LogLogistic(alpha = 1.5, beta = 2.5) 的八个入口黄金值回归。
/// 黄金值由 mpmath（40 位十进制）算得；容差 1e-13（绝对值）。

///|
fn _log_logistic_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "log_logistic pdf and logpdf match golden values" {
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_pdf(0.25, 1.5, 2.5),
      0.11087338505871394,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_logpdf(0.25, 1.5, 2.5),
      -2.199366403881569,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_pdf(0.5, 1.5, 2.5),
      0.2832442774931062,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_logpdf(0.5, 1.5, 2.5),
      -1.261445582303326,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_pdf(1, 1.5, 2.5),
      0.4884182999906484,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_logpdf(1, 1.5, 2.5),
      -0.716583068179221,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_pdf(2, 1.5, 2.5),
      0.2753340202870615,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_logpdf(2, 1.5, 2.5),
      -1.2897702991430537,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_pdf(5, 1.5, 2.5),
      0.022386072675075995,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_logpdf(5, 1.5, 2.5),
      -3.799316269068263,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_pdf(10, 1.5, 2.5),
      0.0021410749795361516,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_logpdf(10, 1.5, 2.5),
      -6.14644724918624,
    ),
  )
  // 左端点：beta > 1 时密度取 0、logpdf 取 -inf
  @test.assert_eq(
    true,
    _log_logistic_close(@stats.log_logistic_pdf(0.0, 1.5, 2.5), 0.0),
  )
  @test.assert_eq(true, @stats.log_logistic_logpdf(0.0, 1.5, 2.5).is_inf())
  @test.assert_eq(true, @stats.log_logistic_logpdf(-1.0, 1.5, 2.5).is_inf())
  // beta = 1 时 pdf(0) = 1 / alpha
  @test.assert_eq(
    true,
    _log_logistic_close(@stats.log_logistic_pdf(0.0, 2.0, 1.0), 0.5),
  )
}

///|
test "log_logistic cdf and logcdf match golden values" {
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_cdf(0.25, 1.5, 2.5),
      0.01121307147783851,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_logcdf(0.25, 1.5, 2.5),
      -4.490675084972876,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_cdf(0.5, 1.5, 2.5),
      0.06028288127322271,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_logcdf(0.5, 1.5, 2.5),
      -2.8087071082038504,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_cdf(1, 1.5, 2.5),
      0.26626365279712993,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_logcdf(1, 1.5, 2.5),
      -1.3232682851618935,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_cdf(2, 1.5, 2.5),
      0.6724319685277379,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_logcdf(2, 1.5, 2.5),
      -0.3968543346639056,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_cdf(5, 1.5, 2.5),
      0.9530208103937919,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_logcdf(5, 1.5, 2.5),
      -0.04811853884673882,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_cdf(10, 1.5, 2.5),
      0.9913610689522069,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_logcdf(10, 1.5, 2.5),
      -0.008676462925823018,
    ),
  )
  // 左端点与左尾：logcdf 在 cdf 已丢失有效位时仍为有限值
  @test.assert_eq(
    true,
    _log_logistic_close(@stats.log_logistic_cdf(0.0, 1.5, 2.5), 0.0),
  )
  @test.assert_eq(true, @stats.log_logistic_logcdf(0.0, 1.5, 2.5).is_inf())
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_cdf(0.5, 1.5, 2.5),
      0.06028288127322271,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_logcdf(0.5, 1.5, 2.5),
      -2.8087071082038504,
    ),
  )
}

///|
test "log_logistic sf and logsf match golden values" {
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_sf(0.25, 1.5, 2.5),
      0.9887869285221615,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_logsf(0.25, 1.5, 2.5),
      -0.011276411902738549,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_sf(0.5, 1.5, 2.5),
      0.9397171187267773,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_logsf(0.5, 1.5, 2.5),
      -0.06217638653357606,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(@stats.log_logistic_sf(1, 1.5, 2.5), 0.7337363472028701),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_logsf(1, 1.5, 2.5),
      -0.3096055148914826,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_sf(2, 1.5, 2.5),
      0.32756803147226204,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_logsf(2, 1.5, 2.5),
      -1.116059515793358,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_sf(5, 1.5, 2.5),
      0.04697918960620803,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_logsf(5, 1.5, 2.5),
      -3.0580505496615786,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_sf(10, 1.5, 2.5),
      0.00863893104779313,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_logsf(10, 1.5, 2.5),
      -4.751476425140527,
    ),
  )
  // 端点与互补
  @test.assert_eq(
    true,
    _log_logistic_close(@stats.log_logistic_sf(0.0, 1.5, 2.5), 1.0),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(@stats.log_logistic_logsf(0.0, 1.5, 2.5), 0.0),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_cdf(3.3, 1.5, 2.5) +
      @stats.log_logistic_sf(3.3, 1.5, 2.5),
      1.0,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_logsf(3.3, 1.5, 2.5),
      @math.ln(@stats.log_logistic_sf(3.3, 1.5, 2.5)),
    ),
  )
}

///|
test "log_logistic ppf and isf invert cdf" {
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_ppf(0.1, 1.5, 2.5),
      0.6228654698077587,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_isf(0.1, 1.5, 2.5),
      3.612337027921038,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_ppf(0.25, 1.5, 2.5),
      0.9665910224658814,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_isf(0.25, 1.5, 2.5),
      2.3277683608730397,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(@stats.log_logistic_ppf(0.5, 1.5, 2.5), 1.5),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(@stats.log_logistic_isf(0.5, 1.5, 2.5), 1.5),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_ppf(0.75, 1.5, 2.5),
      2.3277683608730397,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_isf(0.75, 1.5, 2.5),
      0.9665910224658814,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_ppf(0.9, 1.5, 2.5),
      3.612337027921038,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_isf(0.9, 1.5, 2.5),
      0.6228654698077587,
    ),
  )
  // 端点：ppf(0) = 0、ppf(1) = +inf、isf(0) = +inf、isf(1) = 0
  @test.assert_eq(
    true,
    _log_logistic_close(@stats.log_logistic_ppf(0.0, 1.5, 2.5), 0.0),
  )
  @test.assert_eq(true, @stats.log_logistic_ppf(1.0, 1.5, 2.5).is_inf())
  @test.assert_eq(true, @stats.log_logistic_isf(0.0, 1.5, 2.5).is_inf())
  @test.assert_eq(
    true,
    _log_logistic_close(@stats.log_logistic_isf(1.0, 1.5, 2.5), 0.0),
  )
  // round-trip
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_ppf(@stats.log_logistic_cdf(0.8, 1.5, 2.5), 1.5, 2.5),
      0.8,
    ),
  )
  @test.assert_eq(
    true,
    _log_logistic_close(
      @stats.log_logistic_isf(@stats.log_logistic_sf(6.4, 1.5, 2.5), 1.5, 2.5),
      6.4,
    ),
  )
}

///|
test "log_logistic functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.log_logistic_pdf(1.0, 0.0, 2.5) |> ignore },
    fn() raise { @stats.log_logistic_logpdf(1.0, -1.0, 2.5) |> ignore },
    fn() raise { @stats.log_logistic_cdf(1.0, 1.5, 0.0) |> ignore },
    fn() raise { @stats.log_logistic_logcdf(1.0, 1.5, -2.0) |> ignore },
    fn() raise { @stats.log_logistic_sf(1.0, 0.0, 2.5) |> ignore },
    fn() raise { @stats.log_logistic_logsf(1.0, 1.5, 0.0) |> ignore },
    fn() raise { @stats.log_logistic_ppf(0.5, -3.0, 2.5) |> ignore },
    fn() raise { @stats.log_logistic_isf(0.5, 1.5, -4.0) |> ignore },
    fn() raise { @stats.log_logistic_ppf(-0.1, 1.5, 2.5) |> ignore },
    fn() raise { @stats.log_logistic_ppf(1.5, 1.5, 2.5) |> ignore },
    fn() raise { @stats.log_logistic_isf(-0.1, 1.5, 2.5) |> ignore },
    fn() raise { @stats.log_logistic_isf(1.5, 1.5, 2.5) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
