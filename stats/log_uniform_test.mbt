///|
/// 对数均匀分布 LogUniform(a = 0.5, b = 8.0) 的八个入口黄金值回归。
/// 黄金值由 mpmath（40 位十进制）算得；容差 1e-13（绝对值）。

///|
fn _log_uniform_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "log_uniform pdf and logpdf match golden values" {
  @test.assert_eq(
    true,
    _log_uniform_close(
      @stats.log_uniform_pdf(0.75, 0.5, 8.0),
      0.4808983469629878,
    ),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(
      @stats.log_uniform_logpdf(0.75, 0.5, 8.0),
      -0.7320993680864454,
    ),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_pdf(1, 0.5, 8.0), 0.36067376022224085),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(
      @stats.log_uniform_logpdf(1, 0.5, 8.0),
      -1.0197814405382264,
    ),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(
      @stats.log_uniform_pdf(1.5, 0.5, 8.0),
      0.2404491734814939,
    ),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(
      @stats.log_uniform_logpdf(1.5, 0.5, 8.0),
      -1.4252465486463908,
    ),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_pdf(3, 0.5, 8.0), 0.12022458674074694),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(
      @stats.log_uniform_logpdf(3, 0.5, 8.0),
      -2.118393729206336,
    ),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_pdf(6, 0.5, 8.0), 0.06011229337037347),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(
      @stats.log_uniform_logpdf(6, 0.5, 8.0),
      -2.8115409097662813,
    ),
  )
  // 支撑外：pdf = 0、logpdf = -inf
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_pdf(0.4, 0.5, 8.0), 0.0),
  )
  @test.assert_eq(true, @stats.log_uniform_logpdf(0.4, 0.5, 8.0).is_inf())
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_pdf(8.1, 0.5, 8.0), 0.0),
  )
  @test.assert_eq(true, @stats.log_uniform_logpdf(8.1, 0.5, 8.0).is_inf())
  // 端点上的密度 = 1 / (b ln(b/a))
  @test.assert_eq(
    true,
    _log_uniform_close(
      @stats.log_uniform_pdf(8.0, 0.5, 8.0),
      0.045084220027780106,
    ),
  )
}

///|
test "log_uniform cdf and logcdf match golden values" {
  @test.assert_eq(
    true,
    _log_uniform_close(
      @stats.log_uniform_cdf(0.75, 0.5, 8.0),
      0.14624062518028905,
    ),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(
      @stats.log_uniform_logcdf(0.75, 0.5, 8.0),
      -1.9225018962561062,
    ),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_cdf(1, 0.5, 8.0), 0.25),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(
      @stats.log_uniform_logcdf(1, 0.5, 8.0),
      -1.3862943611198906,
    ),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_cdf(1.5, 0.5, 8.0), 0.396240625180289),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(
      @stats.log_uniform_logcdf(1.5, 0.5, 8.0),
      -0.9257336129215272,
    ),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_cdf(3, 0.5, 8.0), 0.646240625180289),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(
      @stats.log_uniform_logcdf(3, 0.5, 8.0),
      -0.436583359755567,
    ),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_cdf(6, 0.5, 8.0), 0.896240625180289),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(
      @stats.log_uniform_logcdf(6, 0.5, 8.0),
      -0.10954634717290034,
    ),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_cdf(0.5, 0.5, 8.0), 0.0),
  )
  @test.assert_eq(true, @stats.log_uniform_logcdf(0.5, 0.5, 8.0).is_inf())
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_cdf(0.1, 0.5, 8.0), 0.0),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_cdf(8.0, 0.5, 8.0), 1.0),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_logcdf(8.0, 0.5, 8.0), 0.0),
  )
  // 下端：cdf ≈ (x - a) / (a ln(b/a))，logcdf ≈ ln(x - a) - ln(a ln(b/a))
  @test.assert_eq(
    true,
    _log_uniform_close(
      @stats.log_uniform_cdf(0.5 + 1.0e-12, 0.5, 8.0),
      7.213475204437604e-13,
    ),
  )
}

///|
test "log_uniform sf and logsf match golden values" {
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_sf(0.75, 0.5, 8.0), 0.853759374819711),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(
      @stats.log_uniform_logsf(0.75, 0.5, 8.0),
      -0.15810588740227335,
    ),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_sf(1, 0.5, 8.0), 0.75),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(
      @stats.log_uniform_logsf(1, 0.5, 8.0),
      -0.2876820724517809,
    ),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_sf(1.5, 0.5, 8.0), 0.603759374819711),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(
      @stats.log_uniform_logsf(1.5, 0.5, 8.0),
      -0.5045795464842122,
    ),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_sf(3, 0.5, 8.0), 0.353759374819711),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(
      @stats.log_uniform_logsf(3, 0.5, 8.0),
      -1.0391383291187084,
    ),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_sf(6, 0.5, 8.0), 0.10375937481971095),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(
      @stats.log_uniform_logsf(6, 0.5, 8.0),
      -2.2656807642454644,
    ),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_sf(0.5, 0.5, 8.0), 1.0),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_logsf(0.5, 0.5, 8.0), 0.0),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_sf(8.0, 0.5, 8.0), 0.0),
  )
  @test.assert_eq(true, @stats.log_uniform_logsf(8.0, 0.5, 8.0).is_inf())
  @test.assert_eq(
    true,
    _log_uniform_close(
      @stats.log_uniform_cdf(1.7, 0.5, 8.0) +
      @stats.log_uniform_sf(1.7, 0.5, 8.0),
      1.0,
    ),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(
      @stats.log_uniform_logsf(1.7, 0.5, 8.0),
      @math.ln(@stats.log_uniform_sf(1.7, 0.5, 8.0)),
    ),
  )
}

///|
test "log_uniform ppf and isf invert cdf" {
  @test.assert_eq(
    true,
    _log_uniform_close(
      @stats.log_uniform_ppf(0.1, 0.5, 8.0),
      0.6597539553864471,
    ),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_isf(0.1, 0.5, 8.0), 6.062866266041592),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_ppf(0.25, 0.5, 8.0), 1.0),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_isf(0.25, 0.5, 8.0), 4.0),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_ppf(0.5, 0.5, 8.0), 2.0),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_isf(0.5, 0.5, 8.0), 2.0),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_ppf(0.75, 0.5, 8.0), 4.0),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_isf(0.75, 0.5, 8.0), 1.0),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_ppf(0.9, 0.5, 8.0), 6.062866266041592),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(
      @stats.log_uniform_isf(0.9, 0.5, 8.0),
      0.6597539553864471,
    ),
  )
  // 端点：ppf(0) = a、ppf(1) = b、isf(0) = b、isf(1) = a
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_ppf(0.0, 0.5, 8.0), 0.5),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_ppf(1.0, 0.5, 8.0), 8.0),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_isf(0.0, 0.5, 8.0), 8.0),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_isf(1.0, 0.5, 8.0), 0.5),
  )
  // 中位数 = 几何平均 sqrt(a b)
  @test.assert_eq(
    true,
    _log_uniform_close(@stats.log_uniform_ppf(0.5, 0.5, 8.0), 2.0),
  )
  // round-trip
  @test.assert_eq(
    true,
    _log_uniform_close(
      @stats.log_uniform_ppf(@stats.log_uniform_cdf(1.3, 0.5, 8.0), 0.5, 8.0),
      1.3,
    ),
  )
  @test.assert_eq(
    true,
    _log_uniform_close(
      @stats.log_uniform_isf(@stats.log_uniform_sf(4.4, 0.5, 8.0), 0.5, 8.0),
      4.4,
    ),
  )
}

///|
test "log_uniform functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.log_uniform_pdf(1.0, 0.0, 8.0) |> ignore },
    fn() raise { @stats.log_uniform_logpdf(1.0, -1.0, 8.0) |> ignore },
    fn() raise { @stats.log_uniform_cdf(1.0, 0.5, 0.5) |> ignore },
    fn() raise { @stats.log_uniform_logcdf(1.0, 2.0, 1.0) |> ignore },
    fn() raise { @stats.log_uniform_sf(1.0, 0.0, 1.0) |> ignore },
    fn() raise { @stats.log_uniform_logsf(1.0, 1.0, 1.0) |> ignore },
    fn() raise { @stats.log_uniform_ppf(0.5, -3.0, 8.0) |> ignore },
    fn() raise { @stats.log_uniform_isf(0.5, 0.5, -4.0) |> ignore },
    fn() raise { @stats.log_uniform_ppf(-0.1, 0.5, 8.0) |> ignore },
    fn() raise { @stats.log_uniform_ppf(1.5, 0.5, 8.0) |> ignore },
    fn() raise { @stats.log_uniform_isf(-0.1, 0.5, 8.0) |> ignore },
    fn() raise { @stats.log_uniform_isf(1.5, 0.5, 8.0) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
