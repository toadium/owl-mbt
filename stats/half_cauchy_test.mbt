///|
/// HalfCauchy(sigma = 1.5) 的八个入口黄金值回归。
/// 黄金值由 mpmath（40 位十进制）算得；容差取 `1e-13 * (1 + |黄金值|)`——分位数在
/// `p -> 1` 处量级到 1e3，纯绝对容差会被双精度 `tan` 的末位吃掉。

///|
fn _half_cauchy_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13 * (1.0 + b.abs())
}

///|
test "half_cauchy pdf and logpdf match golden values" {
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_pdf(0, 1.5), 0.42441318157838756),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_logpdf(0, 1.5), -0.85704781339761925),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_pdf(0.5, 1.5), 0.38197186342054881),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(
      @stats.half_cauchy_logpdf(0.5, 1.5),
      -0.96240832905544555,
    ),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_pdf(1.5, 1.5), 0.21220659078919378),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_logpdf(1.5, 1.5), -1.5501949939575646),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_pdf(3, 1.5), 0.084882636315677512),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_logpdf(3, 1.5), -2.4664857258317196),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_pdf(10, 1.5), 0.0093391653648055943),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_logpdf(10, 1.5), -4.6735383921042016),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_pdf(100, 1.5), 9.5471484771063712e-5),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_logpdf(100, 1.5), -9.2566829438487695),
  )
}

///|
test "half_cauchy tail functions match golden values" {
  @test.assert_eq(true, _half_cauchy_close(@stats.half_cauchy_cdf(0, 1.5), 0.0))
  @test.assert_eq(true, _half_cauchy_close(@stats.half_cauchy_sf(0, 1.5), 1.0))
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_logsf(0, 1.5), 0.0),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_cdf(0.5, 1.5), 0.20483276469913345),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_logcdf(0.5, 1.5), -1.5855614147303533),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_sf(0.5, 1.5), 0.79516723530086655),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_logsf(0.5, 1.5), -0.22920282758111515),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_cdf(1.5, 1.5), 0.5),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_sf(1.5, 1.5), 0.5),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_cdf(3, 1.5), 0.70483276469913345),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_logcdf(3, 1.5), -0.34979471750208644),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_sf(3, 1.5), 0.29516723530086655),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_logsf(3, 1.5), -1.220213183944065),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_cdf(10, 1.5), 0.90521371544502075),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(
      @stats.half_cauchy_logcdf(10, 1.5),
      -0.099584213498147266,
    ),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_sf(10, 1.5), 0.094786284554979252),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_logsf(10, 1.5), -2.3561305578780798),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_sf(100, 1.5), 0.0095485804849408983),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(
      @stats.half_cauchy_logcdf(100, 1.5),
      -0.0095944604723344944,
    ),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_logsf(100, 1.5), -4.6513627758578902),
  )
}

///|
test "half_cauchy quantiles match golden values" {
  @test.assert_eq(
    true,
    _half_cauchy_close(
      @stats.half_cauchy_ppf(0.001, 1.5),
      0.0023561964280865501,
    ),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_isf(0.001, 1.5), 954.92887315307942),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_ppf(0.1, 1.5), 0.23757666048680444),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_isf(0.1, 1.5), 9.4706272720125646),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_ppf(0.25, 1.5), 0.62132034355964257),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_isf(0.25, 1.5), 3.6213203435596426),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_ppf(0.5, 1.5), 1.5),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_isf(0.5, 1.5), 1.5),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_ppf(0.75, 1.5), 3.6213203435596426),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_isf(0.75, 1.5), 0.62132034355964257),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_ppf(0.9, 1.5), 9.4706272720125646),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_isf(0.9, 1.5), 0.23757666048680444),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(@stats.half_cauchy_ppf(0.999, 1.5), 954.92887315307942),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(
      @stats.half_cauchy_isf(0.999, 1.5),
      0.0023561964280865501,
    ),
  )
  @test.assert_eq(true, @stats.half_cauchy_ppf(0, 1.5) == 0.0)
  @test.assert_eq(true, @stats.half_cauchy_ppf(1, 1.5) > 0.0)
  @test.assert_eq(true, @stats.half_cauchy_ppf(1, 1.5).is_inf())
  @test.assert_eq(true, @stats.half_cauchy_isf(0, 1.5).is_inf())
  @test.assert_eq(true, @stats.half_cauchy_isf(1, 1.5) == 0.0)
}

///|
test "half_cauchy matches half of cauchy mass" {
  let x = 2.5
  @test.assert_eq(
    true,
    _half_cauchy_close(
      @stats.half_cauchy_cdf(x, 1.5),
      2.0 * @stats.cauchy_cdf(x, 0.0, 1.5) - 1.0,
    ),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(
      @stats.half_cauchy_pdf(x, 1.5),
      2.0 * @stats.cauchy_pdf(x, 0.0, 1.5),
    ),
  )
  @test.assert_eq(
    true,
    _half_cauchy_close(
      @stats.half_cauchy_sf(x, 1.5),
      2.0 * @stats.cauchy_sf(x, 0.0, 1.5),
    ),
  )
}

///|
test "half_cauchy clamps negative support" {
  @test.assert_eq(
    true,
    @stats.half_cauchy_pdf(-3, 1.5) == @stats.half_cauchy_pdf(0, 1.5),
  )
  @test.assert_eq(true, @stats.half_cauchy_cdf(-3, 1.5) == 0.0)
  @test.assert_eq(
    true,
    @stats.half_cauchy_logcdf(-3, 1.5).is_inf() &&
    @stats.half_cauchy_logcdf(-3, 1.5) < 0.0,
  )
  @test.assert_eq(true, @stats.half_cauchy_sf(-3, 1.5) == 1.0)
  @test.assert_eq(true, @stats.half_cauchy_logsf(-3, 1.5) == 0.0)
  @test.assert_eq(
    true,
    @stats.half_cauchy_logpdf(-3, 1.5) == @stats.half_cauchy_logpdf(0, 1.5),
  )
}

///|
test "half_cauchy rejects invalid arguments" {
  let mut raised = false
  try @stats.half_cauchy_pdf(1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.half_cauchy_logpdf(1.0, -1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.half_cauchy_cdf(1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.half_cauchy_logcdf(1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.half_cauchy_sf(1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.half_cauchy_logsf(1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.half_cauchy_ppf(0.5, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.half_cauchy_isf(0.5, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.half_cauchy_ppf(-0.1, 1.5) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.half_cauchy_ppf(1.1, 1.5) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.half_cauchy_isf(-0.1, 1.5) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.half_cauchy_isf(1.1, 1.5) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
}
