///|
/// 对数 Cauchy 分布 LogCauchy(mu = 0.5, sigma = 0.8) 的八个入口黄金值回归。
/// 黄金值由 mpmath（40 位十进制）算得；容差 1e-13（绝对值）。

///|
fn _log_cauchy_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "log_cauchy pdf and logpdf match golden values" {
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_pdf(0.2, 0.5, 0.8), 0.2501586466080245),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(
      @stats.log_cauchy_logpdf(0.2, 0.5, 0.8),
      -1.3856599759526205,
    ),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_pdf(0.5, 0.5, 0.8), 0.24679965589112493),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(
      @stats.log_cauchy_logpdf(0.5, 0.5, 0.8),
      -1.3991783812341902,
    ),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_pdf(1, 0.5, 0.8), 0.28612124600790173),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(
      @stats.log_cauchy_logpdf(1, 0.5, 0.8),
      -1.2513396209076584,
    ),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_pdf(2, 0.5, 0.8), 0.18798591153749766),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(
      @stats.log_cauchy_logpdf(2, 0.5, 0.8),
      -1.6713882575905588,
    ),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_pdf(5, 0.5, 0.8), 0.027222660413779184),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(
      @stats.log_cauchy_logpdf(5, 0.5, 0.8),
      -3.6037055490704772,
    ),
  )
  // 支撑外：pdf = 0、logpdf = -inf
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_pdf(0.0, 0.5, 0.8), 0.0),
  )
  @test.assert_eq(true, @stats.log_cauchy_logpdf(0.0, 0.5, 0.8).is_inf())
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_pdf(-1.0, 0.5, 0.8), 0.0),
  )
  // 中位数 exp(mu)：与 sigma 无关
  @test.assert_eq(
    true,
    _log_cauchy_close(
      @stats.log_cauchy_pdf(1.6487212707001282, 0.5, 0.8),
      0.24133088157513477,
    ),
  )
}

///|
test "log_cauchy cdf and logcdf match golden values" {
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_cdf(0.2, 0.5, 0.8), 0.11538405122576544),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(
      @stats.log_cauchy_logcdf(0.2, 0.5, 0.8),
      -2.159489138742025,
    ),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_cdf(0.5, 0.5, 0.8), 0.18800933921590024),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(
      @stats.log_cauchy_logcdf(0.5, 0.5, 0.8),
      -1.6712636407057129,
    ),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_cdf(1, 0.5, 0.8), 0.32219231551064725),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(
      @stats.log_cauchy_logcdf(1, 0.5, 0.8),
      -1.1326066585837447,
    ),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_cdf(2, 0.5, 0.8), 0.5754077444513995),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(
      @stats.log_cauchy_logcdf(2, 0.5, 0.8),
      -0.5526763687070899,
    ),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_cdf(5, 0.5, 0.8), 0.8011397742230144),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(
      @stats.log_cauchy_logcdf(5, 0.5, 0.8),
      -0.22171984748287124,
    ),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_cdf(0.0, 0.5, 0.8), 0.0),
  )
  @test.assert_eq(true, @stats.log_cauchy_logcdf(0.0, 0.5, 0.8).is_inf())
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_cdf(-2.0, 0.5, 0.8), 0.0),
  )
  // 左尾：cdf(x) ≈ x / (pi sigma exp(mu))，由 atan 的倒数形式保住相对精度
  @test.assert_eq(
    true,
    _log_cauchy_close(
      @stats.log_cauchy_cdf(1.0e-8, 0.5, 0.8),
      0.013450695888712944,
    ),
  )
}

///|
test "log_cauchy sf and logsf match golden values" {
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_sf(0.2, 0.5, 0.8), 0.8846159487742346),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(
      @stats.log_cauchy_logsf(0.2, 0.5, 0.8),
      -0.1226016843477488,
    ),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_sf(0.5, 0.5, 0.8), 0.8119906607840998),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(
      @stats.log_cauchy_logsf(0.5, 0.5, 0.8),
      -0.20826644038401593,
    ),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_sf(1, 0.5, 0.8), 0.6778076844893528),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(
      @stats.log_cauchy_logsf(1, 0.5, 0.8),
      -0.38889168247399575,
    ),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_sf(2, 0.5, 0.8), 0.4245922555486004),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_logsf(2, 0.5, 0.8), -0.8566259692844075),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_sf(5, 0.5, 0.8), 0.19886022577698556),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_logsf(5, 0.5, 0.8), -1.6151530840743944),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_sf(0.0, 0.5, 0.8), 1.0),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_logsf(0.0, 0.5, 0.8), 0.0),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(
      @stats.log_cauchy_cdf(1.7, 0.5, 0.8) + @stats.log_cauchy_sf(1.7, 0.5, 0.8),
      1.0,
    ),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(
      @stats.log_cauchy_logsf(9.0, 0.5, 0.8),
      @math.ln(@stats.log_cauchy_sf(9.0, 0.5, 0.8)),
    ),
  )
}

///|
test "log_cauchy ppf and isf invert cdf" {
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_ppf(0.1, 0.5, 0.8), 0.14055634624132557),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_isf(0.1, 0.5, 0.8), 19.33944571803213),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_ppf(0.25, 0.5, 0.8), 0.7408182206817179),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_isf(0.25, 0.5, 0.8), 3.669296667619244),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_ppf(0.5, 0.5, 0.8), 1.6487212707001282),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_isf(0.5, 0.5, 0.8), 1.6487212707001282),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_ppf(0.75, 0.5, 0.8), 3.669296667619244),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_isf(0.75, 0.5, 0.8), 0.7408182206817179),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_ppf(0.9, 0.5, 0.8), 19.33944571803213),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_isf(0.9, 0.5, 0.8), 0.14055634624132557),
  )
  // 端点：ppf(0) = 0、ppf(1) = +inf、isf(0) = +inf、isf(1) = 0
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_ppf(0.0, 0.5, 0.8), 0.0),
  )
  @test.assert_eq(true, @stats.log_cauchy_ppf(1.0, 0.5, 0.8).is_inf())
  @test.assert_eq(true, @stats.log_cauchy_isf(0.0, 0.5, 0.8).is_inf())
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_isf(1.0, 0.5, 0.8), 0.0),
  )
  // 中位数 exp(mu)
  @test.assert_eq(
    true,
    _log_cauchy_close(@stats.log_cauchy_ppf(0.5, 0.5, 0.8), 1.6487212707001282),
  )
  // isf(p) = ppf(1 - p) 与 round-trip
  @test.assert_eq(
    true,
    _log_cauchy_close(
      @stats.log_cauchy_isf(0.3, 0.5, 0.8),
      @stats.log_cauchy_ppf(0.7, 0.5, 0.8),
    ),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(
      @stats.log_cauchy_ppf(@stats.log_cauchy_cdf(1.3, 0.5, 0.8), 0.5, 0.8),
      1.3,
    ),
  )
  @test.assert_eq(
    true,
    _log_cauchy_close(
      @stats.log_cauchy_isf(@stats.log_cauchy_sf(2.2, 0.5, 0.8), 0.5, 0.8),
      2.2,
    ),
  )
}

///|
test "log_cauchy functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.log_cauchy_pdf(1.0, 0.5, 0.0) |> ignore },
    fn() raise { @stats.log_cauchy_logpdf(1.0, 0.5, -1.0) |> ignore },
    fn() raise { @stats.log_cauchy_cdf(1.0, 0.5, 0.0) |> ignore },
    fn() raise { @stats.log_cauchy_logcdf(1.0, 0.5, -2.0) |> ignore },
    fn() raise { @stats.log_cauchy_sf(1.0, 0.5, 0.0) |> ignore },
    fn() raise { @stats.log_cauchy_logsf(1.0, 0.5, 0.0) |> ignore },
    fn() raise { @stats.log_cauchy_ppf(0.5, 0.5, -3.0) |> ignore },
    fn() raise { @stats.log_cauchy_isf(0.5, 0.5, -4.0) |> ignore },
    fn() raise { @stats.log_cauchy_ppf(-0.1, 0.5, 0.8) |> ignore },
    fn() raise { @stats.log_cauchy_ppf(1.5, 0.5, 0.8) |> ignore },
    fn() raise { @stats.log_cauchy_isf(-0.1, 0.5, 0.8) |> ignore },
    fn() raise { @stats.log_cauchy_isf(1.5, 0.5, 0.8) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
