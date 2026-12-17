///|
/// Beta prime 分布 BetaPrime(a = 2.5, b = 3.5) 的八个入口黄金值回归。
/// 黄金值由 mpmath（40 位十进制）算得；pdf/logpdf 容差 1e-13，
/// 走不完全 Beta 的 cdf/logcdf/sf/logsf/ppf/isf 容差 1e-12（`beta_inc` 连分式与二分求根的口径）。

///|
fn _beta_prime_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
fn _beta_prime_loose(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-12
}

///|
test "beta_prime pdf and logpdf match golden values" {
  @test.assert_eq(
    true,
    _beta_prime_close(@stats.beta_prime_pdf(0.25, 2.5, 3.5), 0.8900589525734787),
  )
  @test.assert_eq(
    true,
    _beta_prime_close(
      @stats.beta_prime_logpdf(0.25, 2.5, 3.5),
      -0.11646757960304185,
    ),
  )
  @test.assert_eq(
    true,
    _beta_prime_close(@stats.beta_prime_pdf(0.5, 2.5, 3.5), 0.843094565838936),
  )
  @test.assert_eq(
    true,
    _beta_prime_close(
      @stats.beta_prime_logpdf(0.5, 2.5, 3.5),
      -0.17067614952685164,
    ),
  )
  @test.assert_eq(
    true,
    _beta_prime_close(@stats.beta_prime_pdf(1, 2.5, 3.5), 0.4244131815783876),
  )
  @test.assert_eq(
    true,
    _beta_prime_close(
      @stats.beta_prime_logpdf(1, 2.5, 3.5),
      -0.8570478133976193,
    ),
  )
  @test.assert_eq(
    true,
    _beta_prime_close(@stats.beta_prime_pdf(2, 2.5, 3.5), 0.105386820729867),
  )
  @test.assert_eq(
    true,
    _beta_prime_close(
      @stats.beta_prime_logpdf(2, 2.5, 3.5),
      -2.2501176912066874,
    ),
  )
  @test.assert_eq(
    true,
    _beta_prime_close(@stats.beta_prime_pdf(5, 2.5, 3.5), 0.006509031032621647),
  )
  @test.assert_eq(
    true,
    _beta_prime_close(@stats.beta_prime_logpdf(5, 2.5, 3.5), -5.034564676755127),
  )
  // 支撑左端点：a > 1 时密度取 0、logpdf 取 -inf
  @test.assert_eq(
    true,
    _beta_prime_close(@stats.beta_prime_pdf(0.0, 2.5, 3.5), 0.0),
  )
  @test.assert_eq(true, @stats.beta_prime_logpdf(0.0, 2.5, 3.5).is_inf())
  @test.assert_eq(true, @stats.beta_prime_logpdf(-1.0, 2.5, 3.5).is_inf())
  // a = 1 时 pdf(0) = b
  @test.assert_eq(
    true,
    _beta_prime_close(@stats.beta_prime_pdf(0.0, 1.0, 3.0), 3.0),
  )
}

///|
test "beta_prime cdf and logcdf match golden values" {
  @test.assert_eq(
    true,
    _beta_prime_loose(
      @stats.beta_prime_cdf(0.25, 2.5, 3.5),
      0.13281730977804912,
    ),
  )
  @test.assert_eq(
    true,
    _beta_prime_loose(
      @stats.beta_prime_logcdf(0.25, 2.5, 3.5),
      -2.0187807057197125,
    ),
  )
  @test.assert_eq(
    true,
    _beta_prime_loose(@stats.beta_prime_cdf(0.5, 2.5, 3.5), 0.358975504006219),
  )
  @test.assert_eq(
    true,
    _beta_prime_loose(
      @stats.beta_prime_logcdf(0.5, 2.5, 3.5),
      -1.0245011267878648,
    ),
  )
  @test.assert_eq(
    true,
    _beta_prime_loose(@stats.beta_prime_cdf(1, 2.5, 3.5), 0.669765272631355),
  )
  @test.assert_eq(
    true,
    _beta_prime_loose(
      @stats.beta_prime_logcdf(1, 2.5, 3.5),
      -0.40082796733648113,
    ),
  )
  @test.assert_eq(
    true,
    _beta_prime_loose(@stats.beta_prime_cdf(2, 2.5, 3.5), 0.8939528657454618),
  )
  @test.assert_eq(
    true,
    _beta_prime_loose(
      @stats.beta_prime_logcdf(2, 2.5, 3.5),
      -0.11210222807831945,
    ),
  )
  @test.assert_eq(
    true,
    _beta_prime_loose(@stats.beta_prime_cdf(5, 2.5, 3.5), 0.9880844467808007),
  )
  @test.assert_eq(
    true,
    _beta_prime_loose(
      @stats.beta_prime_logcdf(5, 2.5, 3.5),
      -0.011987112436627843,
    ),
  )
  // 左端点：cdf = 0、logcdf = -inf
  @test.assert_eq(
    true,
    _beta_prime_loose(@stats.beta_prime_cdf(0.0, 2.5, 3.5), 0.0),
  )
  @test.assert_eq(true, @stats.beta_prime_logcdf(0.0, 2.5, 3.5).is_inf())
  @test.assert_eq(
    true,
    _beta_prime_loose(@stats.beta_prime_cdf(-1.0, 2.5, 3.5), 0.0),
  )
}

///|
test "beta_prime sf and logsf match golden values" {
  @test.assert_eq(
    true,
    _beta_prime_loose(@stats.beta_prime_sf(0.25, 2.5, 3.5), 0.8671826902219509),
  )
  @test.assert_eq(
    true,
    _beta_prime_loose(
      @stats.beta_prime_logsf(0.25, 2.5, 3.5),
      -0.14250560903338771,
    ),
  )
  @test.assert_eq(
    true,
    _beta_prime_loose(@stats.beta_prime_sf(0.5, 2.5, 3.5), 0.641024495993781),
  )
  @test.assert_eq(
    true,
    _beta_prime_loose(
      @stats.beta_prime_logsf(0.5, 2.5, 3.5),
      -0.4446876075127427,
    ),
  )
  @test.assert_eq(
    true,
    _beta_prime_loose(@stats.beta_prime_sf(1, 2.5, 3.5), 0.33023472736864495),
  )
  @test.assert_eq(
    true,
    _beta_prime_loose(@stats.beta_prime_logsf(1, 2.5, 3.5), -1.1079515823155461),
  )
  @test.assert_eq(
    true,
    _beta_prime_loose(@stats.beta_prime_sf(2, 2.5, 3.5), 0.10604713425453821),
  )
  @test.assert_eq(
    true,
    _beta_prime_loose(@stats.beta_prime_logsf(2, 2.5, 3.5), -2.2438716209246037),
  )
  @test.assert_eq(
    true,
    _beta_prime_loose(@stats.beta_prime_sf(5, 2.5, 3.5), 0.011915553219199298),
  )
  @test.assert_eq(
    true,
    _beta_prime_loose(@stats.beta_prime_logsf(5, 2.5, 3.5), -4.429910739026767),
  )
  // 端点与互补
  @test.assert_eq(
    true,
    _beta_prime_loose(@stats.beta_prime_sf(0.0, 2.5, 3.5), 1.0),
  )
  @test.assert_eq(
    true,
    _beta_prime_loose(@stats.beta_prime_logsf(0.0, 2.5, 3.5), 0.0),
  )
  @test.assert_eq(
    true,
    _beta_prime_loose(
      @stats.beta_prime_cdf(1.7, 2.5, 3.5) + @stats.beta_prime_sf(1.7, 2.5, 3.5),
      1.0,
    ),
  )
  @test.assert_eq(
    true,
    _beta_prime_loose(
      @stats.beta_prime_logsf(1.7, 2.5, 3.5),
      @math.ln(@stats.beta_prime_sf(1.7, 2.5, 3.5)),
    ),
  )
}

///|
test "beta_prime ppf and isf invert cdf" {
  @test.assert_eq(
    true,
    _beta_prime_loose(@stats.beta_prime_ppf(0.1, 2.5, 3.5), 0.21208645735140635),
  )
  @test.assert_eq(
    true,
    _beta_prime_loose(@stats.beta_prime_isf(0.1, 2.5, 3.5), 2.059531782627295),
  )
  @test.assert_eq(
    true,
    _beta_prime_loose(
      @stats.beta_prime_ppf(0.25, 2.5, 3.5),
      0.37722784395587294,
    ),
  )
  @test.assert_eq(
    true,
    _beta_prime_loose(@stats.beta_prime_isf(0.25, 2.5, 3.5), 1.2221835735790603),
  )
  @test.assert_eq(
    true,
    _beta_prime_loose(@stats.beta_prime_ppf(0.5, 2.5, 3.5), 0.6858998075576316),
  )
  @test.assert_eq(
    true,
    _beta_prime_loose(@stats.beta_prime_isf(0.5, 2.5, 3.5), 0.6858998075576316),
  )
  @test.assert_eq(
    true,
    _beta_prime_loose(@stats.beta_prime_ppf(0.75, 2.5, 3.5), 1.2221835735790603),
  )
  @test.assert_eq(
    true,
    _beta_prime_loose(
      @stats.beta_prime_isf(0.75, 2.5, 3.5),
      0.37722784395587294,
    ),
  )
  @test.assert_eq(
    true,
    _beta_prime_loose(@stats.beta_prime_ppf(0.9, 2.5, 3.5), 2.059531782627295),
  )
  @test.assert_eq(
    true,
    _beta_prime_loose(@stats.beta_prime_isf(0.9, 2.5, 3.5), 0.21208645735140635),
  )
  // 端点：ppf(0) = 0、ppf(1) = +inf、isf(0) = +inf、isf(1) = 0
  @test.assert_eq(
    true,
    _beta_prime_loose(@stats.beta_prime_ppf(0.0, 2.5, 3.5), 0.0),
  )
  @test.assert_eq(true, @stats.beta_prime_ppf(1.0, 2.5, 3.5).is_inf())
  @test.assert_eq(true, @stats.beta_prime_isf(0.0, 2.5, 3.5).is_inf())
  @test.assert_eq(
    true,
    _beta_prime_loose(@stats.beta_prime_isf(1.0, 2.5, 3.5), 0.0),
  )
  // round-trip
  @test.assert_eq(
    true,
    _beta_prime_loose(
      @stats.beta_prime_ppf(@stats.beta_prime_cdf(1.3, 2.5, 3.5), 2.5, 3.5),
      1.3,
    ),
  )
  @test.assert_eq(
    true,
    _beta_prime_loose(
      @stats.beta_prime_isf(@stats.beta_prime_sf(4.4, 2.5, 3.5), 2.5, 3.5),
      4.4,
    ),
  )
}

///|
test "beta_prime functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.beta_prime_pdf(1.0, 0.0, 3.5) |> ignore },
    fn() raise { @stats.beta_prime_logpdf(1.0, -1.0, 3.5) |> ignore },
    fn() raise { @stats.beta_prime_cdf(1.0, 2.5, 0.0) |> ignore },
    fn() raise { @stats.beta_prime_logcdf(1.0, 2.5, -2.0) |> ignore },
    fn() raise { @stats.beta_prime_sf(1.0, 0.0, 3.5) |> ignore },
    fn() raise { @stats.beta_prime_logsf(1.0, 2.5, 0.0) |> ignore },
    fn() raise { @stats.beta_prime_ppf(0.5, -3.0, 3.5) |> ignore },
    fn() raise { @stats.beta_prime_isf(0.5, 2.5, -4.0) |> ignore },
    fn() raise { @stats.beta_prime_ppf(-0.1, 2.5, 3.5) |> ignore },
    fn() raise { @stats.beta_prime_ppf(1.5, 2.5, 3.5) |> ignore },
    fn() raise { @stats.beta_prime_isf(-0.1, 2.5, 3.5) |> ignore },
    fn() raise { @stats.beta_prime_isf(1.5, 2.5, 3.5) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
