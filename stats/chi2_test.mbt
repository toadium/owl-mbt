///|
/// 卡方分布 χ²(k) 的 pdf/logpdf/cdf/logcdf/ppf/sf/logsf/isf 回归。
/// 黄金值由 mpmath 40 位精度计算；容差 1e-12（绝对值），分位数 1e-10。

///|
fn _chi2_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-12
}

///|
test "chi2 pdf and logpdf match golden values" {
  @test.assert_eq(
    true,
    _chi2_close(@stats.chi2_pdf(3.5, 5.0), 0.151312753471971501),
  )
  @test.assert_eq(
    true,
    _chi2_close(@stats.chi2_logpdf(3.5, 5.0), @math.ln(0.151312753471971501)),
  )
  @test.assert_eq(true, _chi2_close(@stats.chi2_pdf(-0.1, 5.0), 0.0))
  @test.assert_eq(true, @stats.chi2_logpdf(-0.1, 5.0).is_inf())
  // k = 2 时 pdf 是纯指数：f(0) = 1/2
  @test.assert_eq(true, _chi2_close(@stats.chi2_pdf(0.0, 2.0), 0.5))
}

///|
test "chi2 cdf logcdf sf logsf match golden values" {
  @test.assert_eq(
    true,
    _chi2_close(@stats.chi2_cdf(3.5, 5.0), 0.376612372250417965),
  )
  @test.assert_eq(
    true,
    _chi2_close(@stats.chi2_sf(3.5, 5.0), 0.623387627749582035),
  )
  @test.assert_eq(true, _chi2_close(@stats.chi2_cdf(0.0, 5.0), 0.0))
  @test.assert_eq(true, _chi2_close(@stats.chi2_sf(0.0, 5.0), 1.0))
  @test.assert_eq(true, @stats.chi2_logcdf(0.0, 5.0).is_inf())
  @test.assert_eq(true, _chi2_close(@stats.chi2_logsf(0.0, 5.0), 0.0))
  // cdf + sf = 1
  @test.assert_eq(
    true,
    _chi2_close(@stats.chi2_cdf(3.5, 5.0) + @stats.chi2_sf(3.5, 5.0), 1.0),
  )
}

///|
test "chi2 ppf and isf invert cdf" {
  // χ²(5) 的 0.95 分位数 = 11.07049769351635
  @test.assert_eq(
    true,
    (@stats.chi2_ppf(0.95, 5.0) - 11.0704976935163542).abs() < 1.0e-10,
  )
  @test.assert_eq(
    true,
    (@stats.chi2_isf(0.05, 5.0) - 11.0704976935163542).abs() < 1.0e-10,
  )
  @test.assert_eq(true, _chi2_close(@stats.chi2_ppf(0.0, 5.0), 0.0))
  @test.assert_eq(true, @stats.chi2_ppf(1.0, 5.0).is_inf())
  @test.assert_eq(true, _chi2_close(@stats.chi2_isf(1.0, 5.0), 0.0))
  @test.assert_eq(true, @stats.chi2_isf(0.0, 5.0).is_inf())
  // round-trip
  let x = 3.5
  @test.assert_eq(
    true,
    (@stats.chi2_ppf(@stats.chi2_cdf(x, 5.0), 5.0) - x).abs() < 1.0e-10,
  )
  @test.assert_eq(
    true,
    (@stats.chi2_isf(@stats.chi2_sf(x, 5.0), 5.0) - x).abs() < 1.0e-10,
  )
}

///|
test "chi2 agrees with gamma at shape k/2 scale 2" {
  let x = 4.2
  @test.assert_eq(
    true,
    _chi2_close(@stats.chi2_pdf(x, 7.0), @stats.gamma_pdf(x, 3.5, 2.0)),
  )
  @test.assert_eq(
    true,
    _chi2_close(@stats.chi2_cdf(x, 7.0), @stats.gamma_cdf(x, 3.5, 2.0)),
  )
  @test.assert_eq(
    true,
    _chi2_close(@stats.chi2_sf(x, 7.0), @stats.gamma_sf(x, 3.5, 2.0)),
  )
}

///|
test "chi2 functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.chi2_pdf(1.0, 0.0) |> ignore },
    fn() raise { @stats.chi2_pdf(1.0, -1.0) |> ignore },
    fn() raise { @stats.chi2_logpdf(1.0, 0.0) |> ignore },
    fn() raise { @stats.chi2_cdf(1.0, -2.0) |> ignore },
    fn() raise { @stats.chi2_logcdf(1.0, 0.0) |> ignore },
    fn() raise { @stats.chi2_sf(1.0, 0.0) |> ignore },
    fn() raise { @stats.chi2_logsf(1.0, -1.0) |> ignore },
    fn() raise { @stats.chi2_ppf(0.5, 0.0) |> ignore },
    fn() raise { @stats.chi2_isf(0.5, 0.0) |> ignore },
    fn() raise { @stats.chi2_ppf(-0.1, 1.0) |> ignore },
    fn() raise { @stats.chi2_ppf(1.5, 1.0) |> ignore },
    fn() raise { @stats.chi2_isf(-0.1, 1.0) |> ignore },
    fn() raise { @stats.chi2_isf(1.5, 1.0) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
