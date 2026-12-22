///|
/// Irwin–Hall 分布的黄金值（mpmath dps=60，闭式求和）。

///|
fn _ih_close(got : Double, gold : Double) -> Bool {
  (got - gold).abs() <= 1.0e-13 * (1.0 + gold.abs())
}

///|
test "irwin hall n=2 matches the triangular density" {
  @test.assert_eq(true, _ih_close(@stats.irwin_hall_pdf(0.5, 2.0), 0.5))
  @test.assert_eq(true, _ih_close(@stats.irwin_hall_pdf(1.0, 2.0), 1.0))
  @test.assert_eq(true, _ih_close(@stats.irwin_hall_pdf(1.5, 2.0), 0.5))
  @test.assert_eq(true, _ih_close(@stats.irwin_hall_pdf(1.9, 2.0), 0.1))
  @test.assert_eq(true, _ih_close(@stats.irwin_hall_cdf(0.5, 2.0), 0.125))
  @test.assert_eq(true, _ih_close(@stats.irwin_hall_cdf(1.0, 2.0), 0.5))
  @test.assert_eq(true, _ih_close(@stats.irwin_hall_cdf(1.5, 2.0), 0.875))
  @test.assert_eq(true, _ih_close(@stats.irwin_hall_cdf(1.9, 2.0), 0.995))
}

///|
test "irwin hall n=3 matches the quadratic spline" {
  @test.assert_eq(true, _ih_close(@stats.irwin_hall_pdf(0.5, 3.0), 0.125))
  @test.assert_eq(true, _ih_close(@stats.irwin_hall_pdf(1.0, 3.0), 0.5))
  @test.assert_eq(true, _ih_close(@stats.irwin_hall_pdf(1.5, 3.0), 0.75))
  @test.assert_eq(true, _ih_close(@stats.irwin_hall_pdf(2.5, 3.0), 0.125))
  @test.assert_eq(true, _ih_close(@stats.irwin_hall_cdf(0.5, 3.0), 1.0 / 48.0))
  @test.assert_eq(true, _ih_close(@stats.irwin_hall_cdf(1.0, 3.0), 1.0 / 6.0))
  @test.assert_eq(true, _ih_close(@stats.irwin_hall_cdf(1.5, 3.0), 0.5))
  @test.assert_eq(true, _ih_close(@stats.irwin_hall_cdf(2.5, 3.0), 47.0 / 48.0))
}

///|
test "irwin hall n=5 matches the quartic spline" {
  @test.assert_eq(
    true,
    _ih_close(@stats.irwin_hall_pdf(0.5, 5.0), 0.002604166666666667),
  )
  @test.assert_eq(
    true,
    _ih_close(@stats.irwin_hall_pdf(1.0, 5.0), 0.04166666666666667),
  )
  @test.assert_eq(
    true,
    _ih_close(@stats.irwin_hall_pdf(2.5, 5.0), 0.5989583333333333),
  )
  @test.assert_eq(
    true,
    _ih_close(@stats.irwin_hall_cdf(0.5, 5.0), 0.0002604166666666667),
  )
  @test.assert_eq(
    true,
    _ih_close(@stats.irwin_hall_cdf(1.0, 5.0), 0.008333333333333333),
  )
  @test.assert_eq(true, _ih_close(@stats.irwin_hall_cdf(2.5, 5.0), 0.5))
}

///|
test "irwin hall n=1 degenerates to the uniform" {
  @test.assert_eq(true, _ih_close(@stats.irwin_hall_pdf(0.25, 1.0), 1.0))
  @test.assert_eq(true, _ih_close(@stats.irwin_hall_cdf(0.25, 1.0), 0.25))
  @test.assert_eq(true, _ih_close(@stats.irwin_hall_ppf(0.25, 1.0), 0.25))
  @test.assert_eq(true, _ih_close(@stats.irwin_hall_sf(0.25, 1.0), 0.75))
}

///|
test "irwin hall ppf matches the bisection inverse" {
  @test.assert_eq(
    true,
    _ih_close(@stats.irwin_hall_ppf(0.25, 2.0), 0.70710678118654752),
  )
  @test.assert_eq(true, _ih_close(@stats.irwin_hall_ppf(0.5, 2.0), 1.0))
  @test.assert_eq(
    true,
    _ih_close(@stats.irwin_hall_ppf(0.9, 2.0), 1.5527864045000421),
  )
  @test.assert_eq(
    true,
    _ih_close(@stats.irwin_hall_ppf(0.1, 3.0), 0.84343266530174924),
  )
  @test.assert_eq(
    true,
    _ih_close(@stats.irwin_hall_ppf(0.75, 5.0), 2.9469598090592468),
  )
}

///|
test "irwin hall tails are mirror images" {
  for n in [2.0, 3.0, 5.0] {
    for x in [0.3, 0.7, 1.2, 2.4] {
      if x > 0.0 && x < n {
        @test.assert_eq(
          true,
          _ih_close(@stats.irwin_hall_sf(x, n), @stats.irwin_hall_cdf(n - x, n)),
        )
        @test.assert_eq(
          true,
          _ih_close(
            @stats.irwin_hall_sf(x, n) + @stats.irwin_hall_cdf(x, n),
            1.0,
          ),
        )
      }
    }
    for q in [0.15, 0.4, 0.85] {
      @test.assert_eq(
        true,
        _ih_close(@stats.irwin_hall_isf(q, n), n - @stats.irwin_hall_ppf(q, n)),
      )
    }
  }
}

///|
test "irwin hall log entries are logs of the levels" {
  for (x, n) in [(0.5, 2.0), (1.5, 3.0), (2.5, 5.0)] {
    @test.assert_eq(
      true,
      _ih_close(
        @stats.irwin_hall_logpdf(x, n),
        @math.ln(@stats.irwin_hall_pdf(x, n)),
      ),
    )
    @test.assert_eq(
      true,
      _ih_close(
        @stats.irwin_hall_logcdf(x, n),
        @math.ln(@stats.irwin_hall_cdf(x, n)),
      ),
    )
    @test.assert_eq(
      true,
      _ih_close(
        @stats.irwin_hall_logsf(x, n),
        @math.ln(@stats.irwin_hall_sf(x, n)),
      ),
    )
  }
}

///|
test "irwin hall support edges and rejections" {
  @test.assert_eq(@stats.irwin_hall_cdf(-1.0, 3.0), 0.0)
  @test.assert_eq(@stats.irwin_hall_cdf(0.0, 3.0), 0.0)
  @test.assert_eq(@stats.irwin_hall_cdf(3.0, 3.0), 1.0)
  @test.assert_eq(@stats.irwin_hall_cdf(4.0, 3.0), 1.0)
  @test.assert_eq(@stats.irwin_hall_pdf(0.0, 3.0), 0.0)
  @test.assert_eq(@stats.irwin_hall_pdf(3.0, 3.0), 0.0)
  @test.assert_eq(@stats.irwin_hall_logpdf(-0.5, 3.0), -1.0 / 0.0)
  @test.assert_eq(@stats.irwin_hall_logcdf(-0.5, 3.0), -1.0 / 0.0)
  @test.assert_eq(@stats.irwin_hall_logsf(3.5, 3.0), -1.0 / 0.0)
  @test.assert_eq(@stats.irwin_hall_ppf(0.0, 3.0), 0.0)
  @test.assert_eq(@stats.irwin_hall_ppf(1.0, 3.0), 3.0)
  let mut raised = false
  try @stats.irwin_hall_cdf(1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.irwin_hall_pdf(1.0, 1.5) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.irwin_hall_ppf(1.5, 3.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.irwin_hall_isf(-0.1, 3.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
}
