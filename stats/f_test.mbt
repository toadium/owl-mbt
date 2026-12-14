///|
/// F 分布 F(d1, d2) 的 pdf/logpdf/cdf/logcdf/ppf/sf/logsf/isf 回归。
/// 黄金值由 mpmath 40 位精度计算；容差 1e-12（绝对值），分位数 1e-10。

///|
fn _f_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-12
}

///|
test "f pdf and logpdf match golden values" {
  @test.assert_eq(
    true,
    _f_close(@stats.f_pdf(2.3, 5.0, 11.0), 0.114856071707663706),
  )
  @test.assert_eq(
    true,
    _f_close(@stats.f_logpdf(2.3, 5.0, 11.0), -2.1640754848302718),
  )
  @test.assert_eq(true, _f_close(@stats.f_pdf(0.0, 5.0, 11.0), 0.0))
  @test.assert_eq(true, _f_close(@stats.f_pdf(-1.0, 5.0, 11.0), 0.0))
  @test.assert_eq(true, @stats.f_logpdf(0.0, 5.0, 11.0).is_inf())
  // d1 = d2 = 2 时 pdf 闭式 1/(1+x)^2，f(1) = 1/4
  @test.assert_eq(true, _f_close(@stats.f_pdf(1.0, 2.0, 2.0), 0.25))
}

///|
test "f cdf logcdf sf logsf match golden values" {
  @test.assert_eq(
    true,
    _f_close(@stats.f_cdf(2.3, 5.0, 11.0), 0.884026042749189866),
  )
  @test.assert_eq(
    true,
    _f_close(@stats.f_sf(2.3, 5.0, 11.0), 0.115973957250810134),
  )
  @test.assert_eq(
    true,
    _f_close(@stats.f_logcdf(2.3, 5.0, 11.0), @math.ln(0.884026042749189866)),
  )
  @test.assert_eq(
    true,
    _f_close(@stats.f_logsf(2.3, 5.0, 11.0), @math.ln(0.115973957250810134)),
  )
  @test.assert_eq(true, _f_close(@stats.f_cdf(0.0, 5.0, 11.0), 0.0))
  @test.assert_eq(true, _f_close(@stats.f_sf(0.0, 5.0, 11.0), 1.0))
  @test.assert_eq(true, @stats.f_logcdf(0.0, 5.0, 11.0).is_inf())
  @test.assert_eq(true, _f_close(@stats.f_logsf(0.0, 5.0, 11.0), 0.0))
  @test.assert_eq(
    true,
    _f_close(@stats.f_cdf(2.3, 5.0, 11.0) + @stats.f_sf(2.3, 5.0, 11.0), 1.0),
  )
}

///|
test "f ppf and isf invert cdf" {
  @test.assert_eq(
    true,
    (@stats.f_ppf(0.95, 5.0, 11.0) - 3.20387426272962137).abs() < 1.0e-10,
  )
  @test.assert_eq(
    true,
    (@stats.f_isf(0.05, 5.0, 11.0) - 3.20387426272962137).abs() < 1.0e-10,
  )
  @test.assert_eq(true, _f_close(@stats.f_ppf(0.0, 5.0, 11.0), 0.0))
  @test.assert_eq(true, @stats.f_ppf(1.0, 5.0, 11.0).is_inf())
  @test.assert_eq(true, @stats.f_isf(0.0, 5.0, 11.0).is_inf())
  @test.assert_eq(true, _f_close(@stats.f_isf(1.0, 5.0, 11.0), 0.0))
  // round-trip
  let x = 2.3
  @test.assert_eq(
    true,
    (@stats.f_ppf(@stats.f_cdf(x, 5.0, 11.0), 5.0, 11.0) - x).abs() < 1.0e-10,
  )
  @test.assert_eq(
    true,
    (@stats.f_isf(@stats.f_sf(x, 5.0, 11.0), 5.0, 11.0) - x).abs() < 1.0e-10,
  )
}

///|
test "f functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.f_pdf(1.0, 0.0, 2.0) |> ignore },
    fn() raise { @stats.f_pdf(1.0, 2.0, -1.0) |> ignore },
    fn() raise { @stats.f_logpdf(1.0, 0.0, 2.0) |> ignore },
    fn() raise { @stats.f_cdf(1.0, -2.0, 2.0) |> ignore },
    fn() raise { @stats.f_logcdf(1.0, 0.0, 2.0) |> ignore },
    fn() raise { @stats.f_sf(1.0, 0.0, 2.0) |> ignore },
    fn() raise { @stats.f_logsf(1.0, 2.0, -1.0) |> ignore },
    fn() raise { @stats.f_ppf(0.5, 0.0, 2.0) |> ignore },
    fn() raise { @stats.f_isf(0.5, 0.0, 2.0) |> ignore },
    fn() raise { @stats.f_ppf(-0.1, 2.0, 2.0) |> ignore },
    fn() raise { @stats.f_ppf(1.5, 2.0, 2.0) |> ignore },
    fn() raise { @stats.f_isf(-0.1, 2.0, 2.0) |> ignore },
    fn() raise { @stats.f_isf(1.5, 2.0, 2.0) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
