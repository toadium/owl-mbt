///|
/// Gamma 分布 Gamma(k, θ) 的 pdf/logpdf/cdf/logcdf/ppf/sf/logsf/isf 回归。
/// 黄金值由 mpmath 40 位精度计算；容差 1e-12（绝对值），分位数 1e-10。

///|
fn _gamma_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-12
}

///|
test "gamma pdf and logpdf match golden values" {
  @test.assert_eq(
    true,
    _gamma_close(@stats.gamma_logpdf(3.0, 2.5, 1.5), -1.65042720774116558),
  )
  @test.assert_eq(
    true,
    _gamma_close(@stats.gamma_pdf(3.0, 2.5, 1.5), 0.19196788093577974),
  )
  // logpdf 与 pdf 互为指数关系
  @test.assert_eq(
    true,
    _gamma_close(
      @math.exp(@stats.gamma_logpdf(2.2, 0.8, 3.0)),
      @stats.gamma_pdf(2.2, 0.8, 3.0),
    ),
  )
  // x < 0 为 0 / -inf
  @test.assert_eq(true, _gamma_close(@stats.gamma_pdf(-0.1, 2.5, 1.5), 0.0))
  @test.assert_eq(true, @stats.gamma_logpdf(-0.1, 2.5, 1.5).is_inf())
  // x = 0：形状决定极限
  @test.assert_eq(true, @stats.gamma_pdf(0.0, 0.5, 1.5).is_inf())
  @test.assert_eq(true, _gamma_close(@stats.gamma_pdf(0.0, 1.0, 4.0), 0.25))
  @test.assert_eq(true, _gamma_close(@stats.gamma_pdf(0.0, 2.0, 1.5), 0.0))
}

///|
test "gamma cdf logcdf sf logsf match golden values" {
  @test.assert_eq(
    true,
    _gamma_close(@stats.gamma_cdf(3.0, 2.5, 1.5), 0.450584048647219767),
  )
  @test.assert_eq(
    true,
    _gamma_close(@stats.gamma_sf(3.0, 2.5, 1.5), 0.549415951352780233),
  )
  @test.assert_eq(true, _gamma_close(@stats.gamma_cdf(0.0, 2.5, 1.5), 0.0))
  @test.assert_eq(true, _gamma_close(@stats.gamma_sf(0.0, 2.5, 1.5), 1.0))
  @test.assert_eq(true, @stats.gamma_logcdf(0.0, 2.5, 1.5).is_inf())
  @test.assert_eq(true, _gamma_close(@stats.gamma_logsf(0.0, 2.5, 1.5), 0.0))
  @test.assert_eq(
    true,
    _gamma_close(
      @stats.gamma_logcdf(3.0, 2.5, 1.5),
      @math.ln(0.450584048647219767),
    ),
  )
  @test.assert_eq(
    true,
    _gamma_close(
      @stats.gamma_logsf(3.0, 2.5, 1.5),
      @math.ln(0.549415951352780233),
    ),
  )
  // cdf + sf = 1
  @test.assert_eq(
    true,
    _gamma_close(
      @stats.gamma_cdf(2.2, 0.8, 3.0) + @stats.gamma_sf(2.2, 0.8, 3.0),
      1.0,
    ),
  )
}

///|
test "gamma ppf and isf invert cdf" {
  @test.assert_eq(
    true,
    (@stats.gamma_ppf(0.9, 2.5, 1.5) - 6.92726767483583884).abs() < 1.0e-10,
  )
  @test.assert_eq(
    true,
    (@stats.gamma_isf(0.01, 2.5, 1.5) - 11.3147043520417426).abs() < 1.0e-10,
  )
  @test.assert_eq(true, _gamma_close(@stats.gamma_ppf(0.0, 2.5, 1.5), 0.0))
  @test.assert_eq(true, @stats.gamma_ppf(1.0, 2.5, 1.5).is_inf())
  @test.assert_eq(true, _gamma_close(@stats.gamma_isf(1.0, 2.5, 1.5), 0.0))
  @test.assert_eq(true, @stats.gamma_isf(0.0, 2.5, 1.5).is_inf())
  // round-trip：ppf(cdf(x)) = x，isf(sf(x)) = x
  let x = 2.2
  @test.assert_eq(
    true,
    (@stats.gamma_ppf(@stats.gamma_cdf(x, 0.8, 3.0), 0.8, 3.0) - x).abs() <
    1.0e-10,
  )
  @test.assert_eq(
    true,
    (@stats.gamma_isf(@stats.gamma_sf(x, 0.8, 3.0), 0.8, 3.0) - x).abs() <
    1.0e-10,
  )
}

///|
test "gamma functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.gamma_pdf(1.0, 0.0, 1.0) |> ignore },
    fn() raise { @stats.gamma_pdf(1.0, 1.0, 0.0) |> ignore },
    fn() raise { @stats.gamma_logpdf(1.0, -1.0, 1.0) |> ignore },
    fn() raise { @stats.gamma_cdf(1.0, 1.0, -2.0) |> ignore },
    fn() raise { @stats.gamma_logcdf(1.0, 0.0, 1.0) |> ignore },
    fn() raise { @stats.gamma_sf(1.0, 1.0, 0.0) |> ignore },
    fn() raise { @stats.gamma_logsf(1.0, 0.0, 1.0) |> ignore },
    fn() raise { @stats.gamma_ppf(0.5, 0.0, 1.0) |> ignore },
    fn() raise { @stats.gamma_isf(0.5, 1.0, 0.0) |> ignore },
    fn() raise { @stats.gamma_ppf(-0.1, 1.0, 1.0) |> ignore },
    fn() raise { @stats.gamma_ppf(1.5, 1.0, 1.0) |> ignore },
    fn() raise { @stats.gamma_isf(-0.1, 1.0, 1.0) |> ignore },
    fn() raise { @stats.gamma_isf(1.5, 1.0, 1.0) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
