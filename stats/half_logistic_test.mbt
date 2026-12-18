///|
/// 半逻辑分布 HalfLogistic(sigma = 2.0) 的八个入口黄金值回归。
/// 黄金值由 mpmath（40 位十进制）算得；容差 1e-13（绝对值）。

///|
fn _half_logistic_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "half_logistic pdf and logpdf match golden values" {
  @test.assert_eq(
    true,
    _half_logistic_close(
      @stats.half_logistic_pdf(0.25, 2.0),
      0.24902597501361748,
    ),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(
      @stats.half_logistic_logpdf(0.25, 2.0),
      -1.3901980706343382,
    ),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(
      @stats.half_logistic_pdf(0.5, 2.0),
      0.24613408273759835,
    ),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(
      @stats.half_logistic_logpdf(0.5, 2.0),
      -1.4018788397576871,
    ),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(@stats.half_logistic_pdf(1, 2.0), 0.2350037122015945),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(
      @stats.half_logistic_logpdf(1, 2.0),
      -1.4481539683602134,
    ),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(@stats.half_logistic_pdf(3, 2.0), 0.14914645207033286),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(
      @stats.half_logistic_logpdf(3, 2.0),
      -1.9028265559655049,
    ),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(
      @stats.half_logistic_pdf(10, 2.0),
      0.006648056670790155,
    ),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(
      @stats.half_logistic_logpdf(10, 2.0),
      -5.0134306969782365,
    ),
  )
  // 支撑左端点：pdf(0) = 1 / (2 sigma)、logpdf(0) = -ln(2 sigma)
  @test.assert_eq(
    true,
    _half_logistic_close(@stats.half_logistic_pdf(0.0, 2.0), 0.25),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(@stats.half_logistic_pdf(-1.0, 2.0), 0.25),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(
      @stats.half_logistic_logpdf(0.0, 2.0),
      -1.3862943611198906,
    ),
  )
}

///|
test "half_logistic cdf and logcdf match golden values" {
  @test.assert_eq(
    true,
    _half_logistic_close(
      @stats.half_logistic_cdf(0.25, 2.0),
      0.062418746747512514,
    ),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(
      @stats.half_logistic_logcdf(0.25, 2.0),
      -2.77388962008037,
    ),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(
      @stats.half_logistic_cdf(0.5, 2.0),
      0.12435300177159621,
    ),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(
      @stats.half_logistic_logcdf(0.5, 2.0),
      -2.0846309693248757,
    ),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(@stats.half_logistic_cdf(1, 2.0), 0.24491866240370913),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(
      @stats.half_logistic_logcdf(1, 2.0),
      -1.4068291137472952,
    ),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(@stats.half_logistic_cdf(3, 2.0), 0.6351489523872873),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(
      @stats.half_logistic_logcdf(3, 2.0),
      -0.4538957369082064,
    ),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(@stats.half_logistic_cdf(10, 2.0), 0.9866142981514303),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(
      @stats.half_logistic_logcdf(10, 2.0),
      -0.013476097938606626,
    ),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(@stats.half_logistic_cdf(0.0, 2.0), 0.0),
  )
  @test.assert_eq(true, @stats.half_logistic_logcdf(0.0, 2.0).is_inf())
  // 小 x：cdf ≈ x / (2 sigma)，logcdf ≈ ln(x / (2 sigma))，都由 logsf 的 expm1 保住
  @test.assert_eq(
    true,
    _half_logistic_close(@stats.half_logistic_cdf(1.0e-9, 2.0), 2.5e-10),
  )
}

///|
test "half_logistic sf and logsf match golden values" {
  @test.assert_eq(
    true,
    _half_logistic_close(@stats.half_logistic_sf(0.25, 2.0), 0.9375812532524875),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(
      @stats.half_logistic_logsf(0.25, 2.0),
      -0.06445185475722376,
    ),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(@stats.half_logistic_sf(0.5, 2.0), 0.8756469982284038),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(
      @stats.half_logistic_logsf(0.5, 2.0),
      -0.13279223931889825,
    ),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(@stats.half_logistic_sf(1, 2.0), 0.7550813375962909),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(
      @stats.half_logistic_logsf(1, 2.0),
      -0.28092980362016134,
    ),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(@stats.half_logistic_sf(3, 2.0), 0.3648510476127127),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(@stats.half_logistic_logsf(3, 2.0), -1.008266097422807),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(@stats.half_logistic_sf(10, 2.0), 0.013385701848569711),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(
      @stats.half_logistic_logsf(10, 2.0),
      -4.313568167929173,
    ),
  )
  // 端点与互补
  @test.assert_eq(
    true,
    _half_logistic_close(@stats.half_logistic_sf(0.0, 2.0), 1.0),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(@stats.half_logistic_logsf(0.0, 2.0), 0.0),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(
      @stats.half_logistic_cdf(1.7, 2.0) + @stats.half_logistic_sf(1.7, 2.0),
      1.0,
    ),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(
      @stats.half_logistic_logsf(7.3, 2.0),
      @math.ln(@stats.half_logistic_sf(7.3, 2.0)),
    ),
  )
}

///|
test "half_logistic ppf and isf invert cdf" {
  @test.assert_eq(
    true,
    _half_logistic_close(@stats.half_logistic_ppf(0.1, 2.0), 0.4013413909243023),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(@stats.half_logistic_isf(0.1, 2.0), 5.8888779583328805),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(
      @stats.half_logistic_ppf(0.25, 2.0),
      1.0216512475319814,
    ),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(
      @stats.half_logistic_isf(0.25, 2.0),
      3.8918202981106265,
    ),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(@stats.half_logistic_ppf(0.5, 2.0), 2.1972245773362196),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(@stats.half_logistic_isf(0.5, 2.0), 2.1972245773362196),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(
      @stats.half_logistic_ppf(0.75, 2.0),
      3.8918202981106265,
    ),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(
      @stats.half_logistic_isf(0.75, 2.0),
      1.0216512475319814,
    ),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(@stats.half_logistic_ppf(0.9, 2.0), 5.8888779583328805),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(@stats.half_logistic_isf(0.9, 2.0), 0.4013413909243023),
  )
  // 端点：ppf(0) = 0、ppf(1) = +inf、isf(0) = +inf、isf(1) = 0
  @test.assert_eq(
    true,
    _half_logistic_close(@stats.half_logistic_ppf(0.0, 2.0), 0.0),
  )
  @test.assert_eq(true, @stats.half_logistic_ppf(1.0, 2.0).is_inf())
  @test.assert_eq(true, @stats.half_logistic_isf(0.0, 2.0).is_inf())
  @test.assert_eq(
    true,
    _half_logistic_close(@stats.half_logistic_isf(1.0, 2.0), 0.0),
  )
  // 对称：isf(p) = ppf(1 - p)
  @test.assert_eq(
    true,
    _half_logistic_close(
      @stats.half_logistic_isf(0.3, 2.0),
      @stats.half_logistic_ppf(0.7, 2.0),
    ),
  )
  // round-trip
  @test.assert_eq(
    true,
    _half_logistic_close(
      @stats.half_logistic_ppf(@stats.half_logistic_cdf(1.3, 2.0), 2.0),
      1.3,
    ),
  )
  @test.assert_eq(
    true,
    _half_logistic_close(
      @stats.half_logistic_isf(@stats.half_logistic_sf(4.4, 2.0), 2.0),
      4.4,
    ),
  )
}

///|
test "half_logistic functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.half_logistic_pdf(1.0, 0.0) |> ignore },
    fn() raise { @stats.half_logistic_logpdf(1.0, -1.0) |> ignore },
    fn() raise { @stats.half_logistic_cdf(1.0, 0.0) |> ignore },
    fn() raise { @stats.half_logistic_logcdf(1.0, -2.0) |> ignore },
    fn() raise { @stats.half_logistic_sf(1.0, 0.0) |> ignore },
    fn() raise { @stats.half_logistic_logsf(1.0, 0.0) |> ignore },
    fn() raise { @stats.half_logistic_ppf(0.5, -3.0) |> ignore },
    fn() raise { @stats.half_logistic_isf(0.5, -4.0) |> ignore },
    fn() raise { @stats.half_logistic_ppf(-0.1, 2.0) |> ignore },
    fn() raise { @stats.half_logistic_ppf(1.5, 2.0) |> ignore },
    fn() raise { @stats.half_logistic_isf(-0.1, 2.0) |> ignore },
    fn() raise { @stats.half_logistic_isf(1.5, 2.0) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
