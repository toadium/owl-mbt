///|
/// 半正态分布 HalfNormal(sigma = 2.0) 的八个入口黄金值回归。
/// 黄金值由 mpmath（40 位十进制）算得；容差 1e-13（绝对值）。

///|
fn _half_normal_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "half_normal pdf and logpdf match golden values" {
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_pdf(0.25, 2.0), 0.39583768694474947),
  )
  @test.assert_eq(
    true,
    _half_normal_close(
      @stats.half_normal_logpdf(0.25, 2.0),
      -0.9267510332046728,
    ),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_pdf(0.5, 2.0), 0.3866681168028492),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_logpdf(0.5, 2.0), -0.9501885332046728),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_pdf(1, 2.0), 0.35206532676429947),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_logpdf(1, 2.0), -1.0439385332046727),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_pdf(3, 2.0), 0.12951759566589172),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_logpdf(3, 2.0), -2.0439385332046727),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_pdf(6, 2.0), 0.0044318484119380075),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_logpdf(6, 2.0), -5.418938533204673),
  )
  // 支撑左端点 pdf(0) = sqrt(2 / pi) / sigma，负数一侧取同一极限
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_pdf(0.0, 2.0), 0.3989422804014327),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_pdf(-3.0, 2.0), 0.3989422804014327),
  )
  @test.assert_eq(
    true,
    _half_normal_close(
      @stats.half_normal_logpdf(-3.0, 2.0),
      -0.9189385332046728,
    ),
  )
}

///|
test "half_normal cdf and logcdf match golden values" {
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_cdf(0.25, 2.0), 0.09947644966022579),
  )
  @test.assert_eq(
    true,
    _half_normal_close(
      @stats.half_normal_logcdf(0.25, 2.0),
      -2.3078343496642404,
    ),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_cdf(0.5, 2.0), 0.19741265136584746),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_logcdf(0.5, 2.0), -1.622459064037205),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_cdf(1, 2.0), 0.3829249225480262),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_logcdf(1, 2.0), -0.9599163336956223),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_cdf(3, 2.0), 0.8663855974622838),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_logcdf(3, 2.0), -0.1434252068611771),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_cdf(6, 2.0), 0.9973002039367398),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_logcdf(6, 2.0), -0.002703447085475963),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_cdf(0.0, 2.0), 0.0),
  )
  @test.assert_eq(true, @stats.half_normal_logcdf(0.0, 2.0).is_inf())
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_cdf(-1.0, 2.0), 0.0),
  )
  // 左端：cdf(x) ≈ sqrt(2 / pi) x / sigma，logcdf 不丢有效位
  @test.assert_eq(
    true,
    _half_normal_close(
      @stats.half_normal_cdf(1.0e-9, 2.0),
      3.9894228040143266e-10,
    ),
  )
  @test.assert_eq(
    true,
    _half_normal_close(
      @stats.half_normal_logcdf(1.0e-9, 2.0),
      -21.642204370151084,
    ),
  )
}

///|
test "half_normal sf and logsf match golden values" {
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_sf(0.25, 2.0), 0.9005235503397742),
  )
  @test.assert_eq(
    true,
    _half_normal_close(
      @stats.half_normal_logsf(0.25, 2.0),
      -0.10477896219307878,
    ),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_sf(0.5, 2.0), 0.8025873486341526),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_logsf(0.5, 2.0), -0.21991458425118973),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_sf(1, 2.0), 0.6170750774519738),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_logsf(1, 2.0), -0.4827645810336733),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_sf(3, 2.0), 0.13361440253771614),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_logsf(3, 2.0), -2.0127972202639444),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_sf(6, 2.0), 0.002699796063260189),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_logsf(6, 2.0), -5.914579040950405),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_sf(0.0, 2.0), 1.0),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_logsf(0.0, 2.0), 0.0),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_sf(-2.0, 2.0), 1.0),
  )
  @test.assert_eq(
    true,
    _half_normal_close(
      @stats.half_normal_cdf(1.7, 2.0) + @stats.half_normal_sf(1.7, 2.0),
      1.0,
    ),
  )
}

///|
test "half_normal ppf and isf invert cdf" {
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_ppf(0.1, 2.0), 0.2513226937101481),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_isf(0.1, 2.0), 3.2897072539029453),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_ppf(0.25, 2.0), 0.6372787279287503),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_isf(0.25, 2.0), 2.300698760752016),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_ppf(0.5, 2.0), 1.3489795003921634),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_isf(0.5, 2.0), 1.3489795003921634),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_ppf(0.75, 2.0), 2.300698760752016),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_isf(0.75, 2.0), 0.6372787279287503),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_ppf(0.9, 2.0), 3.2897072539029453),
  )
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_isf(0.9, 2.0), 0.2513226937101481),
  )
  // 端点：ppf(0) = 0、ppf(1) = +inf、isf(0) = +inf、isf(1) = 0
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_ppf(0.0, 2.0), 0.0),
  )
  @test.assert_eq(true, @stats.half_normal_ppf(1.0, 2.0).is_inf())
  @test.assert_eq(true, @stats.half_normal_isf(0.0, 2.0).is_inf())
  @test.assert_eq(
    true,
    _half_normal_close(@stats.half_normal_isf(1.0, 2.0), 0.0),
  )
  // isf(p) = ppf(1 - p)
  @test.assert_eq(
    true,
    _half_normal_close(
      @stats.half_normal_isf(0.3, 2.0),
      @stats.half_normal_ppf(0.7, 2.0),
    ),
  )
  // round-trip
  @test.assert_eq(
    true,
    _half_normal_close(
      @stats.half_normal_ppf(@stats.half_normal_cdf(1.3, 2.0), 2.0),
      1.3,
    ),
  )
  @test.assert_eq(
    true,
    _half_normal_close(
      @stats.half_normal_isf(@stats.half_normal_sf(4.4, 2.0), 2.0),
      4.4,
    ),
  )
}

///|
test "half_normal functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.half_normal_pdf(1.0, 0.0) |> ignore },
    fn() raise { @stats.half_normal_logpdf(1.0, -1.0) |> ignore },
    fn() raise { @stats.half_normal_cdf(1.0, 0.0) |> ignore },
    fn() raise { @stats.half_normal_logcdf(1.0, -2.0) |> ignore },
    fn() raise { @stats.half_normal_sf(1.0, 0.0) |> ignore },
    fn() raise { @stats.half_normal_logsf(1.0, 0.0) |> ignore },
    fn() raise { @stats.half_normal_ppf(0.5, -3.0) |> ignore },
    fn() raise { @stats.half_normal_isf(0.5, -4.0) |> ignore },
    fn() raise { @stats.half_normal_ppf(-0.1, 2.0) |> ignore },
    fn() raise { @stats.half_normal_ppf(1.5, 2.0) |> ignore },
    fn() raise { @stats.half_normal_isf(-0.1, 2.0) |> ignore },
    fn() raise { @stats.half_normal_isf(1.5, 2.0) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
