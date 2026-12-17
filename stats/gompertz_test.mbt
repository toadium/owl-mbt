///|
/// Gompertz 分布 Gompertz(eta = 1.5, b = 2.0) 的八个入口黄金值回归。
/// 黄金值由 mpmath（40 位十进制）算得；容差 1e-13（绝对值）。

///|
fn _gompertz_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "gompertz pdf and logpdf match golden values" {
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_pdf(0.1, 1.5, 2.0), 1.8726755623069458),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_logpdf(0.1, 1.5, 2.0), 0.6273681902555678),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_pdf(0.5, 1.5, 2.0), 0.9548641738767254),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_logpdf(0.5, 1.5, 2.0), -0.04618617492362091),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_pdf(1, 1.5, 2.0), 0.08637086132616606),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_logpdf(1, 1.5, 2.0), -2.449104913224141),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_pdf(1.5, 1.5, 2.0), 0.00023082887228824),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_logpdf(1.5, 1.5, 2.0), -8.373833934584756),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_pdf(2, 1.5, 2.0), 3.566609933757739e-10),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_logpdf(2, 1.5, 2.0), -21.75423538369028),
  )
  // 支撑左端点：pdf(0) = b、logpdf(0) = ln b
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_pdf(0.0, 1.5, 2.0), 2.0),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_logpdf(0.0, 1.5, 2.0), 0.6931471805599453),
  )
  // 支撑外由钳位取 x = 0 的极限值
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_pdf(-1.0, 1.5, 2.0), 2.0),
  )
}

///|
test "gompertz cdf and logcdf match golden values" {
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_cdf(0.1, 1.5, 2.0), 0.19408660313306575),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_logcdf(0.1, 1.5, 2.0), -1.6394508116267723),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_cdf(0.5, 1.5, 2.0), 0.7744770509249772),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_logcdf(0.5, 1.5, 2.0), -0.25556725039058437),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_cdf(1, 1.5, 2.0), 0.9903640279400674),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_logcdf(1, 1.5, 2.0), -0.0096826984504467),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_cdf(1.5, 1.5, 2.0), 0.9999878354079271),
  )
  @test.assert_eq(
    true,
    _gompertz_close(
      @stats.gompertz_logcdf(1.5, 1.5, 2.0),
      -1.2164666062085237e-05,
    ),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_cdf(2, 1.5, 2.0), 0.9999999999911214),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_logcdf(2, 1.5, 2.0), -8.878552630714377e-12),
  )
  // 左端点与小 x：cdf 用 expm1，logcdf 在 cdf 下溢后仍有限
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_cdf(0.0, 1.5, 2.0), 0.0),
  )
  @test.assert_eq(true, @stats.gompertz_logcdf(0.0, 1.5, 2.0).is_inf())
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_cdf(1.0e-8, 1.5, 2.0), 1.999999995e-08),
  )
  @test.assert_eq(
    true,
    _gompertz_close(
      @stats.gompertz_logcdf(1.0e-8, 1.5, 2.0),
      -17.72753356589242,
    ),
  )
}

///|
test "gompertz sf and logsf match golden values" {
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_sf(0.1, 1.5, 2.0), 0.8059133968669342),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_logsf(0.1, 1.5, 2.0), -0.2157789903043775),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_sf(0.5, 1.5, 2.0), 0.22552294907502282),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_logsf(0.5, 1.5, 2.0), -1.4893333554835662),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_sf(1, 1.5, 2.0), 0.00963597205993263),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_logsf(1, 1.5, 2.0), -4.642252093784086),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_sf(1.5, 1.5, 2.0), 1.2164592072835055e-05),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_logsf(1.5, 1.5, 2.0), -11.316981115144701),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_sf(2, 1.5, 2.0), 8.878552630674963e-12),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_logsf(2, 1.5, 2.0), -25.447382564250223),
  )
  // 端点与互补
  @test.assert_eq(true, _gompertz_close(@stats.gompertz_sf(0.0, 1.5, 2.0), 1.0))
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_logsf(0.0, 1.5, 2.0), 0.0),
  )
  @test.assert_eq(
    true,
    _gompertz_close(
      @stats.gompertz_cdf(1.7, 1.5, 2.0) + @stats.gompertz_sf(1.7, 1.5, 2.0),
      1.0,
    ),
  )
  @test.assert_eq(
    true,
    _gompertz_close(
      @stats.gompertz_logsf(1.7, 1.5, 2.0),
      @math.ln(@stats.gompertz_sf(1.7, 1.5, 2.0)),
    ),
  )
}

///|
test "gompertz ppf and isf invert cdf" {
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_ppf(0.1, 1.5, 2.0), 0.050702386804188385),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_isf(0.1, 1.5, 2.0), 0.6687864457388746),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_ppf(0.25, 1.5, 2.0), 0.1302471160892689),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_isf(0.25, 1.5, 2.0), 0.47520861429890154),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_ppf(0.5, 1.5, 2.0), 0.27907898596144276),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_isf(0.5, 1.5, 2.0), 0.27907898596144276),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_ppf(0.75, 1.5, 2.0), 0.47520861429890154),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_isf(0.75, 1.5, 2.0), 0.1302471160892689),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_ppf(0.9, 1.5, 2.0), 0.6687864457388746),
  )
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_isf(0.9, 1.5, 2.0), 0.050702386804188385),
  )
  // 端点：ppf(0) = 0、ppf(1) = +inf、isf(0) = +inf、isf(1) = 0
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_ppf(0.0, 1.5, 2.0), 0.0),
  )
  @test.assert_eq(true, @stats.gompertz_ppf(1.0, 1.5, 2.0).is_inf())
  @test.assert_eq(true, @stats.gompertz_isf(0.0, 1.5, 2.0).is_inf())
  @test.assert_eq(
    true,
    _gompertz_close(@stats.gompertz_isf(1.0, 1.5, 2.0), 0.0),
  )
  // round-trip
  @test.assert_eq(
    true,
    _gompertz_close(
      @stats.gompertz_ppf(@stats.gompertz_cdf(0.9, 1.5, 2.0), 1.5, 2.0),
      0.9,
    ),
  )
  @test.assert_eq(
    true,
    _gompertz_close(
      @stats.gompertz_isf(@stats.gompertz_sf(2.6, 1.5, 2.0), 1.5, 2.0),
      2.6,
    ),
  )
}

///|
test "gompertz functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.gompertz_pdf(1.0, 0.0, 2.0) |> ignore },
    fn() raise { @stats.gompertz_logpdf(1.0, -1.0, 2.0) |> ignore },
    fn() raise { @stats.gompertz_cdf(1.0, 1.5, 0.0) |> ignore },
    fn() raise { @stats.gompertz_logcdf(1.0, 1.5, -2.0) |> ignore },
    fn() raise { @stats.gompertz_sf(1.0, 0.0, 2.0) |> ignore },
    fn() raise { @stats.gompertz_logsf(1.0, 1.5, 0.0) |> ignore },
    fn() raise { @stats.gompertz_ppf(0.5, -3.0, 2.0) |> ignore },
    fn() raise { @stats.gompertz_isf(0.5, 1.5, -4.0) |> ignore },
    fn() raise { @stats.gompertz_ppf(-0.1, 1.5, 2.0) |> ignore },
    fn() raise { @stats.gompertz_ppf(1.5, 1.5, 2.0) |> ignore },
    fn() raise { @stats.gompertz_isf(-0.1, 1.5, 2.0) |> ignore },
    fn() raise { @stats.gompertz_isf(1.5, 1.5, 2.0) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
