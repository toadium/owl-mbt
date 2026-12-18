///|
/// Power(alpha = 2.5) 的八个入口黄金值回归。
/// 黄金值由 mpmath（40 位十进制）算得；容差 1e-13（绝对值）。

///|
fn _power_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "power pdf and logpdf match golden values" {
  @test.assert_eq(
    true,
    _power_close(@stats.power_pdf(0.1, 2.5), 0.07905694150420949),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_logpdf(0.1, 2.5), -2.5375869076169133),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_pdf(0.3, 2.5), 0.4107919181288746),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_logpdf(0.3, 2.5), -0.889668474614749),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_pdf(0.5, 2.5), 0.8838834764831844),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_logpdf(0.5, 2.5), -0.12343003896576289),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_pdf(0.8, 2.5), 1.7888543819998317),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_logpdf(0.8, 2.5), 0.5815754049028404),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_pdf(0.95, 2.5), 2.314863656892129),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_logpdf(0.95, 2.5), 0.8393507902928292),
  )
  // alpha > 1：两个端点的密度分别为 0 与 +inf
  @test.assert_eq(true, _power_close(@stats.power_pdf(0.0, 2.5), 0.0))
  @test.assert_eq(true, @stats.power_logpdf(0.0, 2.5).is_inf())
  @test.assert_eq(true, @stats.power_pdf(1.0, 2.5).is_inf())
  @test.assert_eq(true, @stats.power_logpdf(1.0, 2.5).is_inf())
  // alpha = 1：支撑内密度恒为 1，两个端点为 1
  @test.assert_eq(true, _power_close(@stats.power_pdf(0.4, 1.0), 1.0))
  @test.assert_eq(true, _power_close(@stats.power_pdf(0.0, 1.0), 1.0))
  @test.assert_eq(true, _power_close(@stats.power_pdf(1.0, 1.0), 1.0))
  // alpha < 1：x -> 0+ 时密度发散、x -> 1- 时趋于 0
  @test.assert_eq(true, @stats.power_pdf(0.0, 0.5).is_inf())
  @test.assert_eq(true, @stats.power_logpdf(0.0, 0.5).is_inf())
  @test.assert_eq(true, _power_close(@stats.power_pdf(1.0, 0.5), 0.0))
  @test.assert_eq(true, @stats.power_logpdf(1.0, 0.5).is_inf())
}

///|
test "power cdf and logcdf match golden values" {
  @test.assert_eq(
    true,
    _power_close(@stats.power_cdf(0.1, 2.5), 0.0031622776601683794),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_logcdf(0.1, 2.5), -5.756462732485114),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_cdf(0.3, 2.5), 0.04929503017546495),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_logcdf(0.3, 2.5), -3.00993201081484),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_cdf(0.5, 2.5), 0.1767766952966369),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_logcdf(0.5, 2.5), -1.7328679513998633),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_cdf(0.8, 2.5), 0.5724334022399462),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_logcdf(0.8, 2.5), -0.5578588782855244),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_cdf(0.95, 2.5), 0.879648189619009),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_logcdf(0.95, 2.5), -0.12823323596887634),
  )
  @test.assert_eq(true, _power_close(@stats.power_cdf(0.0, 2.5), 0.0))
  @test.assert_eq(true, @stats.power_logcdf(0.0, 2.5).is_inf())
  @test.assert_eq(true, _power_close(@stats.power_cdf(1.0, 2.5), 1.0))
  @test.assert_eq(true, _power_close(@stats.power_logcdf(1.0, 2.5), 0.0))
  @test.assert_eq(
    true,
    _power_close(@stats.power_cdf(0.37, 2.5) + @stats.power_sf(0.37, 2.5), 1.0),
  )
  @test.assert_eq(
    true,
    _power_close(
      @stats.power_logcdf(0.66, 2.5),
      @math.ln(@stats.power_cdf(0.66, 2.5)),
    ),
  )
}

///|
test "power sf and logsf match golden values" {
  @test.assert_eq(
    true,
    _power_close(@stats.power_sf(0.1, 2.5), 0.9968377223398316),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_logsf(0.1, 2.5), -0.003167288226157326),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_sf(0.3, 2.5), 0.950704969824535),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_logsf(0.3, 2.5), -0.050551496088441755),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_sf(0.5, 2.5), 0.8232233047033631),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_logsf(0.5, 2.5), -0.1945277849706882),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_sf(0.8, 2.5), 0.42756659776005385),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_logsf(0.8, 2.5), -0.8496452185043818),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_sf(0.95, 2.5), 0.120351810380991),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_logsf(0.95, 2.5), -2.117336072232286),
  )
  @test.assert_eq(true, _power_close(@stats.power_sf(0.0, 2.5), 1.0))
  @test.assert_eq(true, _power_close(@stats.power_logsf(0.0, 2.5), 0.0))
  @test.assert_eq(true, _power_close(@stats.power_sf(1.0, 2.5), 0.0))
  @test.assert_eq(true, @stats.power_logsf(1.0, 2.5).is_inf())
  @test.assert_eq(
    true,
    _power_close(
      @stats.power_logsf(0.71, 2.5),
      @math.ln(@stats.power_sf(0.71, 2.5)),
    ),
  )
}

///|
test "power ppf and isf invert cdf" {
  @test.assert_eq(
    true,
    _power_close(@stats.power_ppf(0.1, 2.5), 0.39810717055349726),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_isf(0.1, 2.5), 0.9587315155141827),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_ppf(0.25, 2.5), 0.5743491774985175),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_isf(0.25, 2.5), 0.8913012289830017),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_ppf(0.5, 2.5), 0.757858283255199),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_isf(0.5, 2.5), 0.757858283255199),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_ppf(0.75, 2.5), 0.8913012289830017),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_isf(0.75, 2.5), 0.5743491774985175),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_ppf(0.9, 2.5), 0.9587315155141827),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_isf(0.9, 2.5), 0.39810717055349726),
  )
  @test.assert_eq(true, _power_close(@stats.power_ppf(0.0, 2.5), 0.0))
  @test.assert_eq(true, _power_close(@stats.power_ppf(1.0, 2.5), 1.0))
  @test.assert_eq(true, _power_close(@stats.power_isf(0.0, 2.5), 1.0))
  @test.assert_eq(true, _power_close(@stats.power_isf(1.0, 2.5), 0.0))
  @test.assert_eq(
    true,
    _power_close(@stats.power_isf(0.3, 2.5), @stats.power_ppf(0.7, 2.5)),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_ppf(@stats.power_cdf(0.44, 2.5), 2.5), 0.44),
  )
  @test.assert_eq(
    true,
    _power_close(@stats.power_isf(@stats.power_sf(0.83, 2.5), 2.5), 0.83),
  )
}

///|
test "power functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.power_pdf(0.5, 0.0) |> ignore },
    fn() raise { @stats.power_logpdf(0.5, -1.0) |> ignore },
    fn() raise { @stats.power_cdf(0.5, 0.0) |> ignore },
    fn() raise { @stats.power_logcdf(0.5, -2.0) |> ignore },
    fn() raise { @stats.power_sf(0.5, 0.0) |> ignore },
    fn() raise { @stats.power_logsf(0.5, 0.0) |> ignore },
    fn() raise { @stats.power_ppf(0.5, -3.0) |> ignore },
    fn() raise { @stats.power_isf(0.5, 0.0) |> ignore },
    fn() raise { @stats.power_ppf(-0.1, 2.5) |> ignore },
    fn() raise { @stats.power_ppf(1.5, 2.5) |> ignore },
    fn() raise { @stats.power_isf(-0.1, 2.5) |> ignore },
    fn() raise { @stats.power_isf(1.5, 2.5) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
