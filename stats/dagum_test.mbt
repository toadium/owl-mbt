///|
/// Dagum 分布的黄金值（mpmath dps=60）。

///|
fn _dagum_close(got : Double, gold : Double) -> Bool {
  (got - gold).abs() <= 1.0e-12 * (1.0 + gold.abs())
}

///|
test "dagum a=2 p=1 golden values" {
  @test.assert_eq(true, _dagum_close(@stats.dagum_cdf(0.5, 2.0, 1.0), 0.2))
  @test.assert_eq(true, _dagum_close(@stats.dagum_cdf(1.0, 2.0, 1.0), 0.5))
  @test.assert_eq(true, _dagum_close(@stats.dagum_cdf(2.0, 2.0, 1.0), 0.8))
  @test.assert_eq(
    true,
    _dagum_close(@stats.dagum_cdf(4.0, 2.0, 1.0), 0.941176470588235294),
  )
  @test.assert_eq(true, _dagum_close(@stats.dagum_pdf(0.5, 2.0, 1.0), 0.64))
  @test.assert_eq(true, _dagum_close(@stats.dagum_pdf(1.0, 2.0, 1.0), 0.5))
  @test.assert_eq(true, _dagum_close(@stats.dagum_pdf(2.0, 2.0, 1.0), 0.16))
  @test.assert_eq(
    true,
    _dagum_close(@stats.dagum_pdf(4.0, 2.0, 1.0), 0.0276816608996539792),
  )
}

///|
test "dagum shape pairs golden values" {
  @test.assert_eq(
    true,
    _dagum_close(@stats.dagum_cdf(0.5, 1.5, 3.0), 0.0178212780530848136),
  )
  @test.assert_eq(true, _dagum_close(@stats.dagum_cdf(1.0, 1.5, 3.0), 0.125))
  @test.assert_eq(
    true,
    _dagum_close(@stats.dagum_pdf(0.5, 1.5, 3.0), 0.947972964154520048),
  )
  @test.assert_eq(true, _dagum_close(@stats.dagum_pdf(1.0, 1.5, 3.0), 0.28125))
  @test.assert_eq(
    true,
    _dagum_close(@stats.dagum_cdf(0.5, 3.0, 2.0), 0.012345679012345679),
  )
  @test.assert_eq(true, _dagum_close(@stats.dagum_cdf(1.0, 3.0, 2.0), 0.25))
  @test.assert_eq(
    true,
    _dagum_close(@stats.dagum_pdf(0.5, 3.0, 2.0), 1.05349794238683128),
  )
  @test.assert_eq(
    true,
    _dagum_close(@stats.dagum_pdf(2.0, 3.0, 2.0), 0.0329218106995884774),
  )
}

///|
test "dagum tails conserve mass" {
  for (a, p) in [(2.0, 1.0), (1.5, 3.0), (3.0, 2.0)] {
    for x in [0.5, 1.0, 2.0, 4.0, 10.0] {
      @test.assert_eq(
        true,
        _dagum_close(@stats.dagum_cdf(x, a, p) + @stats.dagum_sf(x, a, p), 1.0),
      )
      @test.assert_eq(
        true,
        _dagum_close(@stats.dagum_sf(x, a, p), 1.0 - @stats.dagum_cdf(x, a, p)),
      )
    }
  }
}

///|
test "dagum ppf and isf golden values" {
  @test.assert_eq(
    true,
    _dagum_close(@stats.dagum_ppf(0.05, 2.0, 1.0), 0.229415733870561773),
  )
  @test.assert_eq(true, _dagum_close(@stats.dagum_ppf(0.5, 2.0, 1.0), 1.0))
  @test.assert_eq(
    true,
    _dagum_close(@stats.dagum_ppf(0.95, 2.0, 1.0), 4.35889894354067151),
  )
  @test.assert_eq(
    true,
    _dagum_close(@stats.dagum_isf(0.05, 2.0, 1.0), 4.35889894354067151),
  )
  @test.assert_eq(
    true,
    _dagum_close(@stats.dagum_isf(0.95, 2.0, 1.0), 0.229415733870561873),
  )
  @test.assert_eq(
    true,
    _dagum_close(@stats.dagum_ppf(0.05, 1.5, 3.0), 0.698107418153448957),
  )
  @test.assert_eq(
    true,
    _dagum_close(@stats.dagum_ppf(0.95, 1.5, 3.0), 14.9817228753996023),
  )
  @test.assert_eq(
    true,
    _dagum_close(@stats.dagum_isf(0.05, 1.5, 3.0), 14.9817228753996023),
  )
  @test.assert_eq(
    true,
    _dagum_close(@stats.dagum_ppf(0.5, 3.0, 2.0), 1.3415037626305777),
  )
}

///|
test "dagum ppf and isf round-trip" {
  for (a, p) in [(2.0, 1.0), (1.5, 3.0), (3.0, 2.0)] {
    for q in [0.1, 0.5, 0.9] {
      @test.assert_eq(
        true,
        _dagum_close(@stats.dagum_cdf(@stats.dagum_ppf(q, a, p), a, p), q),
      )
      @test.assert_eq(
        true,
        _dagum_close(@stats.dagum_sf(@stats.dagum_isf(q, a, p), a, p), q),
      )
    }
  }
}

///|
test "dagum log entries are logs of the levels" {
  for (x, a, p) in [(0.5, 2.0, 1.0), (1.0, 1.5, 3.0), (2.0, 3.0, 2.0)] {
    @test.assert_eq(
      true,
      _dagum_close(
        @stats.dagum_logpdf(x, a, p),
        @math.ln(@stats.dagum_pdf(x, a, p)),
      ),
    )
    @test.assert_eq(
      true,
      _dagum_close(
        @stats.dagum_logcdf(x, a, p),
        @math.ln(@stats.dagum_cdf(x, a, p)),
      ),
    )
    @test.assert_eq(
      true,
      _dagum_close(
        @stats.dagum_logsf(x, a, p),
        @math.ln(@stats.dagum_sf(x, a, p)),
      ),
    )
  }
}

///|
test "dagum support edges and endpoint quantiles" {
  @test.assert_eq(@stats.dagum_cdf(0.0, 2.0, 1.0), 0.0)
  @test.assert_eq(@stats.dagum_cdf(-1.0, 2.0, 1.0), 0.0)
  @test.assert_eq(@stats.dagum_sf(0.0, 2.0, 1.0), 1.0)
  @test.assert_eq(@stats.dagum_pdf(0.0, 2.0, 1.0), 0.0)
  @test.assert_eq(@stats.dagum_logpdf(0.0, 2.0, 1.0), -1.0 / 0.0)
  @test.assert_eq(@stats.dagum_logpdf(-1.0, 2.0, 1.0), -1.0 / 0.0)
  @test.assert_eq(@stats.dagum_logcdf(0.0, 2.0, 1.0), -1.0 / 0.0)
  @test.assert_eq(@stats.dagum_logsf(0.0, 2.0, 1.0), 0.0)
  @test.assert_eq(@stats.dagum_ppf(0.0, 2.0, 1.0), 0.0)
  @test.assert_eq(@stats.dagum_ppf(1.0, 2.0, 1.0), 1.0 / 0.0)
  @test.assert_eq(@stats.dagum_isf(0.0, 2.0, 1.0), 1.0 / 0.0)
  @test.assert_eq(@stats.dagum_isf(1.0, 2.0, 1.0), 0.0)
}

///|
test "dagum rejects bad shapes and quantiles" {
  let mut raised = false
  try @stats.dagum_cdf(1.0, 0.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.dagum_pdf(1.0, 1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.dagum_sf(1.0, -1.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.dagum_ppf(1.5, 2.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.dagum_isf(-0.1, 2.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
}
