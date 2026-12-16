///|
/// 逻辑分布 Logistic(mu, s) 的 pdf/logpdf/cdf/logcdf/ppf/sf/logsf/isf 黄金值回归。
/// 黄金值由 mpmath（40 位十进制）算得；容差 1e-13（绝对值）。

///|
fn _logistic_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "logistic pdf and logpdf match golden values" {
  // Logistic(1, 2)
  @test.assert_eq(
    true,
    _logistic_close(@stats.logistic_pdf(-1.0, 1.0, 2.0), 0.09830596662074093),
  )
  @test.assert_eq(
    true,
    _logistic_close(@stats.logistic_pdf(1.0, 1.0, 2.0), 0.125),
  )
  @test.assert_eq(
    true,
    _logistic_close(@stats.logistic_pdf(4.0, 1.0, 2.0), 0.07457322603516643),
  )
  @test.assert_eq(
    true,
    _logistic_close(@stats.logistic_pdf(-5.0, 1.0, 2.0), 0.022588329865456066),
  )
  @test.assert_eq(
    true,
    _logistic_close(@stats.logistic_logpdf(-1.0, 1.0, 2.0), -2.319670555596391),
  )
  @test.assert_eq(
    true,
    _logistic_close(@stats.logistic_logpdf(1.0, 1.0, 2.0), -2.0794415416798357),
  )
  @test.assert_eq(
    true,
    _logistic_close(@stats.logistic_logpdf(9.0, 1.0, 2.0), -4.729447036395565),
  )
  // 对称：pdf(mu - d) = pdf(mu + d)
  @test.assert_eq(
    true,
    _logistic_close(
      @stats.logistic_pdf(-1.0, 1.0, 2.0),
      @stats.logistic_pdf(3.0, 1.0, 2.0),
    ),
  )
  // logpdf 与 pdf 互为指数关系
  @test.assert_eq(
    true,
    _logistic_close(
      @math.exp(@stats.logistic_logpdf(-2.3, 1.0, 2.0)),
      @stats.logistic_pdf(-2.3, 1.0, 2.0),
    ),
  )
}

///|
test "logistic cdf logcdf sf logsf match golden values" {
  @test.assert_eq(
    true,
    _logistic_close(@stats.logistic_cdf(-1.0, 1.0, 2.0), 0.2689414213699951),
  )
  @test.assert_eq(
    true,
    _logistic_close(@stats.logistic_cdf(1.0, 1.0, 2.0), 0.5),
  )
  @test.assert_eq(
    true,
    _logistic_close(@stats.logistic_cdf(4.0, 1.0, 2.0), 0.8175744761936437),
  )
  @test.assert_eq(
    true,
    _logistic_close(@stats.logistic_cdf(-5.0, 1.0, 2.0), 0.04742587317756678),
  )
  @test.assert_eq(
    true,
    _logistic_close(@stats.logistic_cdf(9.0, 1.0, 2.0), 0.9820137900379084),
  )
  @test.assert_eq(
    true,
    _logistic_close(@stats.logistic_sf(-1.0, 1.0, 2.0), 0.7310585786300049),
  )
  @test.assert_eq(
    true,
    _logistic_close(@stats.logistic_sf(4.0, 1.0, 2.0), 0.18242552380635634),
  )
  @test.assert_eq(
    true,
    _logistic_close(@stats.logistic_sf(-5.0, 1.0, 2.0), 0.9525741268224332),
  )
  @test.assert_eq(
    true,
    _logistic_close(@stats.logistic_sf(9.0, 1.0, 2.0), 0.017986209962091558),
  )
  @test.assert_eq(
    true,
    _logistic_close(@stats.logistic_logcdf(-1.0, 1.0, 2.0), -1.3132616875182228),
  )
  @test.assert_eq(
    true,
    _logistic_close(@stats.logistic_logcdf(1.0, 1.0, 2.0), -0.6931471805599453),
  )
  @test.assert_eq(
    true,
    _logistic_close(@stats.logistic_logcdf(4.0, 1.0, 2.0), -0.2014132779827524),
  )
  @test.assert_eq(
    true,
    _logistic_close(@stats.logistic_logcdf(-5.0, 1.0, 2.0), -3.048587351573742),
  )
  @test.assert_eq(
    true,
    _logistic_close(@stats.logistic_logsf(-1.0, 1.0, 2.0), -0.31326168751822283),
  )
  @test.assert_eq(
    true,
    _logistic_close(@stats.logistic_logsf(4.0, 1.0, 2.0), -1.7014132779827524),
  )
  @test.assert_eq(
    true,
    _logistic_close(@stats.logistic_logsf(-5.0, 1.0, 2.0), -0.04858735157374206),
  )
  @test.assert_eq(
    true,
    _logistic_close(@stats.logistic_logsf(9.0, 1.0, 2.0), -4.01814992791781),
  )
  // 互补与对数一致
  @test.assert_eq(
    true,
    _logistic_close(
      @stats.logistic_cdf(2.7, 1.0, 2.0) + @stats.logistic_sf(2.7, 1.0, 2.0),
      1.0,
    ),
  )
  @test.assert_eq(
    true,
    _logistic_close(
      @stats.logistic_logcdf(2.7, 1.0, 2.0),
      @math.ln(@stats.logistic_cdf(2.7, 1.0, 2.0)),
    ),
  )
  @test.assert_eq(
    true,
    _logistic_close(
      @stats.logistic_logsf(2.7, 1.0, 2.0),
      @math.ln(@stats.logistic_sf(2.7, 1.0, 2.0)),
    ),
  )
}

///|
test "logistic ppf and isf invert cdf" {
  @test.assert_eq(
    true,
    _logistic_close(@stats.logistic_ppf(0.1, 1.0, 2.0), -3.394449154672439),
  )
  @test.assert_eq(
    true,
    _logistic_close(@stats.logistic_ppf(0.25, 1.0, 2.0), -1.1972245773362194),
  )
  @test.assert_eq(
    true,
    _logistic_close(@stats.logistic_ppf(0.5, 1.0, 2.0), 1.0),
  )
  @test.assert_eq(
    true,
    _logistic_close(@stats.logistic_ppf(0.75, 1.0, 2.0), 3.1972245773362196),
  )
  @test.assert_eq(
    true,
    _logistic_close(@stats.logistic_ppf(0.9, 1.0, 2.0), 5.394449154672439),
  )
  @test.assert_eq(
    true,
    _logistic_close(@stats.logistic_isf(0.1, 1.0, 2.0), 5.394449154672439),
  )
  @test.assert_eq(
    true,
    _logistic_close(@stats.logistic_isf(0.5, 1.0, 2.0), 1.0),
  )
  @test.assert_eq(
    true,
    _logistic_close(@stats.logistic_isf(0.9, 1.0, 2.0), -3.394449154672439),
  )
  // 端点：ppf 取 -inf / +inf，isf 取 +inf / -inf
  @test.assert_eq(true, @stats.logistic_ppf(0.0, 1.0, 2.0).is_inf())
  @test.assert_eq(true, @stats.logistic_ppf(1.0, 1.0, 2.0).is_inf())
  @test.assert_eq(true, @stats.logistic_isf(0.0, 1.0, 2.0).is_inf())
  @test.assert_eq(true, @stats.logistic_isf(1.0, 1.0, 2.0).is_inf())
  // round-trip
  @test.assert_eq(
    true,
    _logistic_close(
      @stats.logistic_ppf(@stats.logistic_cdf(3.3, 1.0, 2.0), 1.0, 2.0),
      3.3,
    ),
  )
  @test.assert_eq(
    true,
    _logistic_close(
      @stats.logistic_isf(@stats.logistic_sf(-0.4, 1.0, 2.0), 1.0, 2.0),
      -0.4,
    ),
  )
  // 对称：isf(p) = 2 mu - ppf(p)
  @test.assert_eq(
    true,
    _logistic_close(
      @stats.logistic_isf(0.3, 1.0, 2.0),
      2.0 - @stats.logistic_ppf(0.3, 1.0, 2.0),
    ),
  )
}

///|
test "logistic functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.logistic_pdf(0.0, 0.0, 0.0) |> ignore },
    fn() raise { @stats.logistic_logpdf(0.0, 0.0, -1.0) |> ignore },
    fn() raise { @stats.logistic_cdf(0.0, 0.0, 0.0) |> ignore },
    fn() raise { @stats.logistic_logcdf(0.0, 1.0, -2.0) |> ignore },
    fn() raise { @stats.logistic_sf(0.0, 0.0, 0.0) |> ignore },
    fn() raise { @stats.logistic_logsf(0.0, 1.0, -0.5) |> ignore },
    fn() raise { @stats.logistic_ppf(0.5, 0.0, 0.0) |> ignore },
    fn() raise { @stats.logistic_isf(0.5, 1.0, -3.0) |> ignore },
    fn() raise { @stats.logistic_ppf(-0.1, 0.0, 1.0) |> ignore },
    fn() raise { @stats.logistic_ppf(1.5, 0.0, 1.0) |> ignore },
    fn() raise { @stats.logistic_isf(-0.1, 0.0, 1.0) |> ignore },
    fn() raise { @stats.logistic_isf(1.5, 0.0, 1.0) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
