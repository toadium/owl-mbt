///|
/// Burr XII 分布 Burr(c = 2, k = 3) 的八个入口黄金值回归。
/// 黄金值由 mpmath（40 位十进制）算得；容差 1e-13（绝对值）。

///|
fn _burr_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "burr pdf and logpdf match golden values" {
  @test.assert_eq(true, _burr_close(@stats.burr_pdf(0.5, 2.0, 3.0), 1.2288))
  @test.assert_eq(
    true,
    _burr_close(@stats.burr_logpdf(0.5, 2.0, 3.0), 0.20603808341127067),
  )
  @test.assert_eq(true, _burr_close(@stats.burr_pdf(1, 2.0, 3.0), 0.375))
  @test.assert_eq(
    true,
    _burr_close(@stats.burr_logpdf(1, 2.0, 3.0), -0.9808292530117262),
  )
  @test.assert_eq(
    true,
    _burr_close(@stats.burr_pdf(1.5, 2.0, 3.0), 0.08066944434718672),
  )
  @test.assert_eq(
    true,
    _burr_close(@stats.burr_logpdf(1.5, 2.0, 3.0), -2.517395408030365),
  )
  @test.assert_eq(true, _burr_close(@stats.burr_pdf(2, 2.0, 3.0), 0.0192))
  @test.assert_eq(
    true,
    _burr_close(@stats.burr_logpdf(2, 2.0, 3.0), -3.952844999948401),
  )
  @test.assert_eq(true, _burr_close(@stats.burr_pdf(3, 2.0, 3.0), 0.0018))
  @test.assert_eq(
    true,
    _burr_close(@stats.burr_logpdf(3, 2.0, 3.0), -6.319968614080018),
  )
  // c > 1：x -> 0+ 时密度趋于 0；负一侧取同一边界值
  @test.assert_eq(true, _burr_close(@stats.burr_pdf(0.0, 2.0, 3.0), 0.0))
  @test.assert_eq(true, @stats.burr_logpdf(0.0, 2.0, 3.0).is_inf())
  @test.assert_eq(true, _burr_close(@stats.burr_pdf(-1.0, 2.0, 3.0), 0.0))
  @test.assert_eq(true, @stats.burr_logpdf(-1.0, 2.0, 3.0).is_inf())
  // c = 1 时 x = 0 处密度为 k
  @test.assert_eq(true, _burr_close(@stats.burr_pdf(0.0, 1.0, 3.0), 3.0))
  @test.assert_eq(
    true,
    _burr_close(@stats.burr_logpdf(0.0, 1.0, 3.0), 1.0986122886681098),
  )
  // c < 1 时按右极限记为 +inf
  @test.assert_eq(true, @stats.burr_pdf(0.0, 0.5, 3.0).is_inf())
  @test.assert_eq(true, @stats.burr_logpdf(0.0, 0.5, 3.0).is_inf())
}

///|
test "burr cdf and logcdf match golden values" {
  @test.assert_eq(true, _burr_close(@stats.burr_cdf(0.5, 2.0, 3.0), 0.488))
  @test.assert_eq(
    true,
    _burr_close(@stats.burr_logcdf(0.5, 2.0, 3.0), -0.7174398731289898),
  )
  @test.assert_eq(true, _burr_close(@stats.burr_cdf(1, 2.0, 3.0), 0.875))
  @test.assert_eq(
    true,
    _burr_close(@stats.burr_logcdf(1, 2.0, 3.0), -0.13353139262452263),
  )
  @test.assert_eq(
    true,
    _burr_close(@stats.burr_cdf(1.5, 2.0, 3.0), 0.9708693673190715),
  )
  @test.assert_eq(
    true,
    _burr_close(@stats.burr_logcdf(1.5, 2.0, 3.0), -0.02956335391325964),
  )
  @test.assert_eq(true, _burr_close(@stats.burr_cdf(2, 2.0, 3.0), 0.992))
  @test.assert_eq(
    true,
    _burr_close(@stats.burr_logcdf(2, 2.0, 3.0), -0.00803217169726426),
  )
  @test.assert_eq(true, _burr_close(@stats.burr_cdf(3, 2.0, 3.0), 0.999))
  @test.assert_eq(
    true,
    _burr_close(@stats.burr_logcdf(3, 2.0, 3.0), -0.0010005003335835335),
  )
  @test.assert_eq(true, _burr_close(@stats.burr_cdf(0.0, 2.0, 3.0), 0.0))
  @test.assert_eq(true, @stats.burr_logcdf(0.0, 2.0, 3.0).is_inf())
  @test.assert_eq(
    true,
    _burr_close(
      @stats.burr_cdf(0.7, 2.0, 3.0) + @stats.burr_sf(0.7, 2.0, 3.0),
      1.0,
    ),
  )
  @test.assert_eq(
    true,
    _burr_close(
      @stats.burr_logcdf(1.3, 2.0, 3.0),
      @math.ln(@stats.burr_cdf(1.3, 2.0, 3.0)),
    ),
  )
}

///|
test "burr sf and logsf match golden values" {
  @test.assert_eq(true, _burr_close(@stats.burr_sf(0.5, 2.0, 3.0), 0.512))
  @test.assert_eq(
    true,
    _burr_close(@stats.burr_logsf(0.5, 2.0, 3.0), -0.6694306539426292),
  )
  @test.assert_eq(true, _burr_close(@stats.burr_sf(1, 2.0, 3.0), 0.125))
  @test.assert_eq(
    true,
    _burr_close(@stats.burr_logsf(1, 2.0, 3.0), -2.0794415416798357),
  )
  @test.assert_eq(
    true,
    _burr_close(@stats.burr_sf(1.5, 2.0, 3.0), 0.02913063268092854),
  )
  @test.assert_eq(
    true,
    _burr_close(@stats.burr_logsf(1.5, 2.0, 3.0), -3.5359649890249383),
  )
  @test.assert_eq(true, _burr_close(@stats.burr_sf(2, 2.0, 3.0), 0.008))
  @test.assert_eq(
    true,
    _burr_close(@stats.burr_logsf(2, 2.0, 3.0), -4.8283137373023015),
  )
  @test.assert_eq(true, _burr_close(@stats.burr_sf(3, 2.0, 3.0), 0.001))
  @test.assert_eq(
    true,
    _burr_close(@stats.burr_logsf(3, 2.0, 3.0), -6.907755278982137),
  )
  @test.assert_eq(true, _burr_close(@stats.burr_sf(0.0, 2.0, 3.0), 1.0))
  @test.assert_eq(true, _burr_close(@stats.burr_logsf(0.0, 2.0, 3.0), 0.0))
  @test.assert_eq(
    true,
    _burr_close(
      @stats.burr_logsf(2.3, 2.0, 3.0),
      @math.ln(@stats.burr_sf(2.3, 2.0, 3.0)),
    ),
  )
}

///|
test "burr ppf and isf invert cdf" {
  @test.assert_eq(
    true,
    _burr_close(@stats.burr_ppf(0.1, 2.0, 3.0), 0.18906128279287193),
  )
  @test.assert_eq(
    true,
    _burr_close(@stats.burr_isf(0.1, 2.0, 3.0), 1.0744462248209),
  )
  @test.assert_eq(
    true,
    _burr_close(@stats.burr_ppf(0.25, 2.0, 3.0), 0.31724188925520047),
  )
  @test.assert_eq(
    true,
    _burr_close(@stats.burr_isf(0.25, 2.0, 3.0), 0.76642093654088),
  )
  @test.assert_eq(
    true,
    _burr_close(@stats.burr_ppf(0.5, 2.0, 3.0), 0.5098245285339585),
  )
  @test.assert_eq(
    true,
    _burr_close(@stats.burr_isf(0.5, 2.0, 3.0), 0.5098245285339585),
  )
  @test.assert_eq(
    true,
    _burr_close(@stats.burr_ppf(0.75, 2.0, 3.0), 0.76642093654088),
  )
  @test.assert_eq(
    true,
    _burr_close(@stats.burr_isf(0.75, 2.0, 3.0), 0.31724188925520047),
  )
  @test.assert_eq(
    true,
    _burr_close(@stats.burr_ppf(0.9, 2.0, 3.0), 1.0744462248209),
  )
  @test.assert_eq(
    true,
    _burr_close(@stats.burr_isf(0.9, 2.0, 3.0), 0.18906128279287193),
  )
  @test.assert_eq(true, _burr_close(@stats.burr_ppf(0.0, 2.0, 3.0), 0.0))
  @test.assert_eq(true, @stats.burr_ppf(1.0, 2.0, 3.0).is_inf())
  @test.assert_eq(true, @stats.burr_isf(0.0, 2.0, 3.0).is_inf())
  @test.assert_eq(true, _burr_close(@stats.burr_isf(1.0, 2.0, 3.0), 0.0))
  @test.assert_eq(
    true,
    _burr_close(@stats.burr_isf(0.3, 2.0, 3.0), @stats.burr_ppf(0.7, 2.0, 3.0)),
  )
  @test.assert_eq(
    true,
    _burr_close(@stats.burr_ppf(@stats.burr_cdf(1.1, 2.0, 3.0), 2.0, 3.0), 1.1),
  )
  @test.assert_eq(
    true,
    _burr_close(@stats.burr_isf(@stats.burr_sf(2.9, 2.0, 3.0), 2.0, 3.0), 2.9),
  )
}

///|
test "burr functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.burr_pdf(1.0, 0.0, 3.0) |> ignore },
    fn() raise { @stats.burr_logpdf(1.0, 2.0, -1.0) |> ignore },
    fn() raise { @stats.burr_cdf(1.0, -2.0, 3.0) |> ignore },
    fn() raise { @stats.burr_logcdf(1.0, 2.0, 0.0) |> ignore },
    fn() raise { @stats.burr_sf(1.0, 0.0, 3.0) |> ignore },
    fn() raise { @stats.burr_logsf(1.0, 2.0, -3.0) |> ignore },
    fn() raise { @stats.burr_ppf(0.5, -1.0, 3.0) |> ignore },
    fn() raise { @stats.burr_isf(0.5, 2.0, 0.0) |> ignore },
    fn() raise { @stats.burr_ppf(-0.1, 2.0, 3.0) |> ignore },
    fn() raise { @stats.burr_ppf(1.5, 2.0, 3.0) |> ignore },
    fn() raise { @stats.burr_isf(-0.1, 2.0, 3.0) |> ignore },
    fn() raise { @stats.burr_isf(1.5, 2.0, 3.0) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
