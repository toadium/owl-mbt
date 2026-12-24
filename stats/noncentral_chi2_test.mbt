///|
/// 非中心卡方分布的黄金值（mpmath dps=60，Poisson 混合求和）。

///|
fn _ncchi2_close(got : Double, gold : Double) -> Bool {
  (got - gold).abs() <= 1.0e-11 * (1.0 + gold.abs())
}

///|
test "noncentral chi2 with lambda zero matches central chi2" {
  for x in [0.5, 2.0, 5.0, 20.0] {
    @test.assert_eq(
      true,
      _ncchi2_close(
        @stats.noncentral_chi2_cdf(x, 3.0, 0.0),
        @stats.chi2_cdf(x, 3.0),
      ),
    )
    @test.assert_eq(
      true,
      _ncchi2_close(
        @stats.noncentral_chi2_sf(x, 3.0, 0.0),
        @stats.chi2_sf(x, 3.0),
      ),
    )
    @test.assert_eq(
      true,
      _ncchi2_close(
        @stats.noncentral_chi2_pdf(x, 3.0, 0.0),
        @stats.chi2_pdf(x, 3.0),
      ),
    )
  }
  @test.assert_eq(
    true,
    _ncchi2_close(
      @stats.noncentral_chi2_ppf(0.5, 3.0, 0.0),
      @stats.chi2_ppf(0.5, 3.0),
    ),
  )
  @test.assert_eq(
    true,
    _ncchi2_close(
      @stats.noncentral_chi2_isf(0.9, 3.0, 0.0),
      @stats.chi2_isf(0.9, 3.0),
    ),
  )
}

///|
test "noncentral chi2 cdf and sf golden values" {
  @test.assert_eq(
    true,
    _ncchi2_close(
      @stats.noncentral_chi2_cdf(0.5, 3.0, 2.0),
      0.0328395619031782391,
    ),
  )
  @test.assert_eq(
    true,
    _ncchi2_close(
      @stats.noncentral_chi2_cdf(2.0, 3.0, 2.0),
      0.220733087074121237,
    ),
  )
  @test.assert_eq(
    true,
    _ncchi2_close(
      @stats.noncentral_chi2_cdf(5.0, 3.0, 2.0),
      0.593405180083155627,
    ),
  )
  @test.assert_eq(
    true,
    _ncchi2_close(
      @stats.noncentral_chi2_cdf(20.0, 3.0, 2.0),
      0.996256107502542015,
    ),
  )
  @test.assert_eq(
    true,
    _ncchi2_close(
      @stats.noncentral_chi2_sf(0.5, 3.0, 2.0),
      0.967160438096821761,
    ),
  )
  @test.assert_eq(
    true,
    _ncchi2_close(
      @stats.noncentral_chi2_sf(20.0, 3.0, 2.0),
      0.0037438924974579852,
    ),
  )
  @test.assert_eq(
    true,
    _ncchi2_close(
      @stats.noncentral_chi2_cdf(5.0, 2.0, 10.0),
      0.131719445718275998,
    ),
  )
  @test.assert_eq(
    true,
    _ncchi2_close(
      @stats.noncentral_chi2_sf(20.0, 2.0, 10.0),
      0.119793752316078337,
    ),
  )
  @test.assert_eq(
    true,
    _ncchi2_close(
      @stats.noncentral_chi2_cdf(2.0, 1.0, 4.0),
      0.278689687340666968,
    ),
  )
  @test.assert_eq(
    true,
    _ncchi2_close(
      @stats.noncentral_chi2_cdf(5.0, 2.5, 1.0),
      0.761461391498192883,
    ),
  )
  @test.assert_eq(
    true,
    _ncchi2_close(
      @stats.noncentral_chi2_cdf(20.0, 4.0, 30.0),
      0.0951204365182047379,
    ),
  )
}

///|
test "noncentral chi2 pdf golden values" {
  @test.assert_eq(
    true,
    _ncchi2_close(
      @stats.noncentral_chi2_pdf(0.5, 3.0, 2.0),
      0.0949815362139769278,
    ),
  )
  @test.assert_eq(
    true,
    _ncchi2_close(
      @stats.noncentral_chi2_pdf(2.0, 3.0, 2.0),
      0.138464022717677565,
    ),
  )
  @test.assert_eq(
    true,
    _ncchi2_close(
      @stats.noncentral_chi2_pdf(5.0, 2.0, 10.0),
      0.0497945018109303309,
    ),
  )
  @test.assert_eq(
    true,
    _ncchi2_close(
      @stats.noncentral_chi2_pdf(5.0, 1.0, 4.0),
      0.0867661907175949404,
    ),
  )
  @test.assert_eq(
    true,
    _ncchi2_close(
      @stats.noncentral_chi2_pdf(20.0, 4.0, 30.0),
      0.0195498657389396313,
    ),
  )
}

///|
test "noncentral chi2 tails conserve mass and log entries match" {
  for (x, k, lambda) in [(0.5, 3.0, 2.0), (5.0, 2.0, 10.0), (20.0, 4.0, 30.0)] {
    @test.assert_eq(
      true,
      _ncchi2_close(
        @stats.noncentral_chi2_cdf(x, k, lambda) +
        @stats.noncentral_chi2_sf(x, k, lambda),
        1.0,
      ),
    )
    @test.assert_eq(
      true,
      _ncchi2_close(
        @stats.noncentral_chi2_logcdf(x, k, lambda),
        @math.ln(@stats.noncentral_chi2_cdf(x, k, lambda)),
      ),
    )
    @test.assert_eq(
      true,
      _ncchi2_close(
        @stats.noncentral_chi2_logsf(x, k, lambda),
        @math.ln(@stats.noncentral_chi2_sf(x, k, lambda)),
      ),
    )
    @test.assert_eq(
      true,
      _ncchi2_close(
        @stats.noncentral_chi2_logpdf(x, k, lambda),
        @math.ln(@stats.noncentral_chi2_pdf(x, k, lambda)),
      ),
    )
  }
}

///|
test "noncentral chi2 ppf and isf golden values" {
  @test.assert_eq(
    true,
    _ncchi2_close(
      @stats.noncentral_chi2_ppf(0.05, 3.0, 2.0),
      0.669948328667667931,
    ),
  )
  @test.assert_eq(
    true,
    _ncchi2_close(
      @stats.noncentral_chi2_ppf(0.5, 3.0, 2.0),
      4.13751512339911725,
    ),
  )
  @test.assert_eq(
    true,
    _ncchi2_close(
      @stats.noncentral_chi2_ppf(0.95, 3.0, 2.0),
      12.2837537231280134,
    ),
  )
  @test.assert_eq(
    true,
    _ncchi2_close(
      @stats.noncentral_chi2_isf(0.05, 3.0, 2.0),
      12.283753723128016,
    ),
  )
  @test.assert_eq(
    true,
    _ncchi2_close(
      @stats.noncentral_chi2_isf(0.95, 3.0, 2.0),
      0.669948328667668323,
    ),
  )
  @test.assert_eq(
    true,
    _ncchi2_close(
      @stats.noncentral_chi2_ppf(0.95, 2.0, 10.0),
      24.3441500147198771,
    ),
  )
  @test.assert_eq(
    true,
    _ncchi2_close(
      @stats.noncentral_chi2_isf(0.05, 2.0, 10.0),
      24.3441500147198811,
    ),
  )
  @test.assert_eq(
    true,
    _ncchi2_close(
      @stats.noncentral_chi2_ppf(0.5, 1.0, 4.0),
      4.00031745194540309,
    ),
  )
  @test.assert_eq(
    true,
    _ncchi2_close(
      @stats.noncentral_chi2_ppf(0.95, 4.0, 30.0),
      54.1454885923466648,
    ),
  )
}

///|
test "noncentral chi2 ppf and isf round-trip" {
  for (p, k, lambda) in [(0.25, 3.0, 2.0), (0.8, 2.0, 10.0), (0.6, 4.0, 30.0)] {
    let q = @stats.noncentral_chi2_ppf(p, k, lambda)
    @test.assert_eq(
      true,
      _ncchi2_close(@stats.noncentral_chi2_cdf(q, k, lambda), p),
    )
    let r = @stats.noncentral_chi2_isf(p, k, lambda)
    @test.assert_eq(
      true,
      _ncchi2_close(@stats.noncentral_chi2_sf(r, k, lambda), p),
    )
  }
}

///|
test "noncentral chi2 support edges and rejections" {
  @test.assert_eq(@stats.noncentral_chi2_cdf(0.0, 3.0, 2.0), 0.0)
  @test.assert_eq(@stats.noncentral_chi2_cdf(-1.0, 3.0, 2.0), 0.0)
  @test.assert_eq(@stats.noncentral_chi2_sf(0.0, 3.0, 2.0), 1.0)
  @test.assert_eq(@stats.noncentral_chi2_pdf(0.0, 3.0, 2.0), 0.0)
  @test.assert_eq(@stats.noncentral_chi2_logpdf(-1.0, 3.0, 2.0), -1.0 / 0.0)
  @test.assert_eq(@stats.noncentral_chi2_logcdf(-1.0, 3.0, 2.0), -1.0 / 0.0)
  @test.assert_eq(@stats.noncentral_chi2_logsf(0.0, 3.0, 2.0), 0.0)
  @test.assert_eq(@stats.noncentral_chi2_ppf(0.0, 3.0, 2.0), 0.0)
  @test.assert_eq(@stats.noncentral_chi2_ppf(1.0, 3.0, 2.0), 1.0 / 0.0)
  @test.assert_eq(@stats.noncentral_chi2_isf(0.0, 3.0, 2.0), 1.0 / 0.0)
  @test.assert_eq(@stats.noncentral_chi2_isf(1.0, 3.0, 2.0), 0.0)
  let mut raised = false
  try @stats.noncentral_chi2_cdf(1.0, 0.0, 2.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.noncentral_chi2_pdf(1.0, 3.0, -1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.noncentral_chi2_ppf(1.5, 3.0, 2.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.noncentral_chi2_isf(-0.1, 3.0, 2.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
}
