///|
/// Bates 分布的黄金值（mpmath dps=60，经 Irwin–Hall 换元核对）。

///|
fn _bates_close(got : Double, gold : Double) -> Bool {
  (got - gold).abs() <= 1.0e-12 * (1.0 + gold.abs())
}

///|
test "bates n=2 matches the triangular density" {
  @test.assert_eq(
    true,
    _bates_close(@stats.bates_pdf(0.25, 2.0, 0.0, 1.0), 1.0),
  )
  @test.assert_eq(true, _bates_close(@stats.bates_pdf(0.5, 2.0, 0.0, 1.0), 2.0))
  @test.assert_eq(
    true,
    _bates_close(@stats.bates_pdf(0.75, 2.0, 0.0, 1.0), 1.0),
  )
  @test.assert_eq(
    true,
    _bates_close(@stats.bates_cdf(0.25, 2.0, 0.0, 1.0), 0.125),
  )
  @test.assert_eq(true, _bates_close(@stats.bates_cdf(0.5, 2.0, 0.0, 1.0), 0.5))
  @test.assert_eq(
    true,
    _bates_close(@stats.bates_cdf(0.75, 2.0, 0.0, 1.0), 0.875),
  )
}

///|
test "bates n=3 and n=5 golden values" {
  @test.assert_eq(
    true,
    _bates_close(@stats.bates_pdf(0.2, 3.0, 0.0, 1.0), 0.54000000000000016),
  )
  @test.assert_eq(
    true,
    _bates_close(@stats.bates_pdf(0.5, 3.0, 0.0, 1.0), 2.25),
  )
  @test.assert_eq(
    true,
    _bates_close(@stats.bates_cdf(0.2, 3.0, 0.0, 1.0), 0.036000000000000016),
  )
  @test.assert_eq(
    true,
    _bates_close(@stats.bates_cdf(0.8, 3.0, 0.0, 1.0), 0.964000000000000064),
  )
  @test.assert_eq(
    true,
    _bates_close(@stats.bates_cdf(0.3, 5.0, 0.0, 1.0), 0.0619791666666666667),
  )
  @test.assert_eq(
    true,
    _bates_close(@stats.bates_pdf(0.5, 5.0, 0.0, 1.0), 2.99479166666666667),
  )
  @test.assert_eq(
    true,
    _bates_close(@stats.bates_sf(0.7, 5.0, 0.0, 1.0), 0.0619791666666666667),
  )
}

///|
test "bates affine rescaling matches the general range" {
  @test.assert_eq(
    true,
    _bates_close(@stats.bates_cdf(-0.5, 4.0, -1.0, 2.0), 0.00823045267489711751),
  )
  @test.assert_eq(
    true,
    _bates_close(@stats.bates_cdf(0.5, 4.0, -1.0, 2.0), 0.5),
  )
  @test.assert_eq(
    true,
    _bates_close(@stats.bates_cdf(1.5, 4.0, -1.0, 2.0), 0.991769547325102888),
  )
  @test.assert_eq(
    true,
    _bates_close(@stats.bates_pdf(0.5, 4.0, -1.0, 2.0), 0.888888888888888889),
  )
  @test.assert_eq(
    true,
    _bates_close(@stats.bates_pdf(-0.5, 4.0, -1.0, 2.0), 0.0658436213991769438),
  )
}

///|
test "bates n=1 degenerates to the uniform" {
  @test.assert_eq(
    true,
    _bates_close(@stats.bates_pdf(0.25, 1.0, 0.0, 2.0), 0.5),
  )
  @test.assert_eq(
    true,
    _bates_close(@stats.bates_cdf(0.5, 1.0, 0.0, 2.0), 0.25),
  )
  @test.assert_eq(true, _bates_close(@stats.bates_sf(0.5, 1.0, 0.0, 2.0), 0.75))
  @test.assert_eq(
    true,
    _bates_close(@stats.bates_ppf(0.25, 1.0, 0.0, 2.0), 0.5),
  )
}

///|
test "bates ppf and isf match the bisection inverse" {
  @test.assert_eq(
    true,
    _bates_close(@stats.bates_ppf(0.1, 2.0, 0.0, 1.0), 0.223606797749978976),
  )
  @test.assert_eq(
    true,
    _bates_close(@stats.bates_ppf(0.9, 2.0, 0.0, 1.0), 0.776393202250021055),
  )
  @test.assert_eq(
    true,
    _bates_close(@stats.bates_ppf(0.1, 3.0, 0.0, 1.0), 0.281144221767249753),
  )
  @test.assert_eq(
    true,
    _bates_close(@stats.bates_ppf(0.9, 5.0, 0.0, 1.0), 0.66787223643082066),
  )
  @test.assert_eq(
    true,
    _bates_close(@stats.bates_isf(0.1, 5.0, 0.0, 1.0), 0.66787223643082066),
  )
  @test.assert_eq(
    true,
    _bates_close(@stats.bates_ppf(0.1, 4.0, -1.0, 2.0), -0.065065955770123847),
  )
}

///|
test "bates tails mirror and conserve mass" {
  for (n, a, b) in [(2.0, 0.0, 1.0), (3.0, 0.0, 1.0), (4.0, -1.0, 2.0)] {
    for frac in [0.2, 0.37, 0.5, 0.63, 0.81] {
      let x = a + (b - a) * frac
      @test.assert_eq(
        true,
        _bates_close(
          @stats.bates_cdf(x, n, a, b) + @stats.bates_sf(x, n, a, b),
          1.0,
        ),
      )
      @test.assert_eq(
        true,
        _bates_close(
          @stats.bates_sf(x, n, a, b),
          @stats.bates_cdf(a + b - x, n, a, b),
        ),
      )
    }
  }
}

///|
test "bates log entries are logs of the levels" {
  for
    (x, n, a, b) in [
      (0.3, 2.0, 0.0, 1.0),
      (0.6, 3.0, 0.0, 1.0),
      (0.5, 4.0, -1.0, 2.0),
    ] {
    @test.assert_eq(
      true,
      _bates_close(
        @stats.bates_logpdf(x, n, a, b),
        @math.ln(@stats.bates_pdf(x, n, a, b)),
      ),
    )
    @test.assert_eq(
      true,
      _bates_close(
        @stats.bates_logcdf(x, n, a, b),
        @math.ln(@stats.bates_cdf(x, n, a, b)),
      ),
    )
    @test.assert_eq(
      true,
      _bates_close(
        @stats.bates_logsf(x, n, a, b),
        @math.ln(@stats.bates_sf(x, n, a, b)),
      ),
    )
  }
}

///|
test "bates support edges and rejections" {
  @test.assert_eq(@stats.bates_cdf(-0.5, 3.0, 0.0, 1.0), 0.0)
  @test.assert_eq(@stats.bates_cdf(0.0, 3.0, 0.0, 1.0), 0.0)
  @test.assert_eq(@stats.bates_cdf(1.0, 3.0, 0.0, 1.0), 1.0)
  @test.assert_eq(@stats.bates_cdf(1.5, 3.0, 0.0, 1.0), 1.0)
  @test.assert_eq(@stats.bates_pdf(0.0, 3.0, 0.0, 1.0), 0.0)
  @test.assert_eq(@stats.bates_pdf(1.0, 3.0, 0.0, 1.0), 0.0)
  @test.assert_eq(@stats.bates_logpdf(-0.5, 3.0, 0.0, 1.0), -1.0 / 0.0)
  @test.assert_eq(@stats.bates_logcdf(-0.5, 3.0, 0.0, 1.0), -1.0 / 0.0)
  @test.assert_eq(@stats.bates_logsf(1.5, 3.0, 0.0, 1.0), -1.0 / 0.0)
  @test.assert_eq(@stats.bates_ppf(0.0, 3.0, 0.0, 1.0), 0.0)
  @test.assert_eq(@stats.bates_ppf(1.0, 3.0, 0.0, 1.0), 1.0)
  @test.assert_eq(@stats.bates_isf(0.0, 3.0, 0.0, 1.0), 1.0)
  @test.assert_eq(@stats.bates_isf(1.0, 3.0, 0.0, 1.0), 0.0)
  let mut raised = false
  try @stats.bates_cdf(0.5, 0.0, 0.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.bates_pdf(0.5, 1.5, 0.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.bates_sf(0.5, 3.0, 1.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.bates_ppf(0.5, 3.0, 2.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.bates_isf(1.5, 3.0, 0.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
}
