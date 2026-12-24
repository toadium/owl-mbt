///|
/// 非中心 F 分布的黄金值（mpmath dps=60，Poisson 混合求和）。

///|
fn _ncf_close(got : Double, gold : Double) -> Bool {
  (got - gold).abs() <= 1.0e-10 * (1.0 + gold.abs())
}

///|
test "noncentral f with lambda zero matches central f" {
  for x in [0.3, 1.0, 3.0, 10.0] {
    @test.assert_eq(
      true,
      _ncf_close(
        @stats.noncentral_f_cdf(x, 5.0, 10.0, 0.0),
        @stats.f_cdf(x, 5.0, 10.0),
      ),
    )
    @test.assert_eq(
      true,
      _ncf_close(
        @stats.noncentral_f_sf(x, 5.0, 10.0, 0.0),
        @stats.f_sf(x, 5.0, 10.0),
      ),
    )
    @test.assert_eq(
      true,
      _ncf_close(
        @stats.noncentral_f_pdf(x, 5.0, 10.0, 0.0),
        @stats.f_pdf(x, 5.0, 10.0),
      ),
    )
  }
  @test.assert_eq(
    true,
    _ncf_close(
      @stats.noncentral_f_ppf(0.5, 5.0, 10.0, 0.0),
      @stats.f_ppf(0.5, 5.0, 10.0),
    ),
  )
  @test.assert_eq(
    true,
    _ncf_close(
      @stats.noncentral_f_isf(0.9, 5.0, 10.0, 0.0),
      @stats.f_isf(0.9, 5.0, 10.0),
    ),
  )
}

///|
test "noncentral f cdf and sf golden values" {
  @test.assert_eq(
    true,
    _ncf_close(
      @stats.noncentral_f_cdf(0.3, 5.0, 10.0, 3.0),
      0.0324847931187570578,
    ),
  )
  @test.assert_eq(
    true,
    _ncf_close(
      @stats.noncentral_f_cdf(1.0, 5.0, 10.0, 3.0),
      0.297324276988545063,
    ),
  )
  @test.assert_eq(
    true,
    _ncf_close(
      @stats.noncentral_f_cdf(3.0, 5.0, 10.0, 3.0),
      0.816701599947000246,
    ),
  )
  @test.assert_eq(
    true,
    _ncf_close(
      @stats.noncentral_f_cdf(10.0, 5.0, 10.0, 3.0),
      0.993990533479248646,
    ),
  )
  @test.assert_eq(
    true,
    _ncf_close(
      @stats.noncentral_f_sf(3.0, 5.0, 10.0, 3.0),
      0.183298400052999754,
    ),
  )
  @test.assert_eq(
    true,
    _ncf_close(
      @stats.noncentral_f_sf(10.0, 5.0, 10.0, 3.0),
      0.00600946652075135803,
    ),
  )
  @test.assert_eq(
    true,
    _ncf_close(
      @stats.noncentral_f_cdf(1.0, 3.0, 7.0, 10.0),
      0.0423070443580499065,
    ),
  )
  @test.assert_eq(
    true,
    _ncf_close(
      @stats.noncentral_f_cdf(3.0, 3.0, 7.0, 10.0),
      0.316314300785575922,
    ),
  )
  @test.assert_eq(
    true,
    _ncf_close(
      @stats.noncentral_f_cdf(10.0, 2.0, 12.0, 30.0),
      0.187066005879578503,
    ),
  )
  @test.assert_eq(
    true,
    _ncf_close(
      @stats.noncentral_f_sf(1.0, 2.0, 12.0, 30.0),
      0.999976992878535676,
    ),
  )
}

///|
test "noncentral f pdf golden values" {
  @test.assert_eq(
    true,
    _ncf_close(
      @stats.noncentral_f_pdf(0.3, 5.0, 10.0, 3.0),
      0.232884605010778648,
    ),
  )
  @test.assert_eq(
    true,
    _ncf_close(
      @stats.noncentral_f_pdf(1.0, 5.0, 10.0, 3.0),
      0.422686382997379665,
    ),
  )
  @test.assert_eq(
    true,
    _ncf_close(
      @stats.noncentral_f_pdf(3.0, 5.0, 10.0, 3.0),
      0.120299211494221504,
    ),
  )
  @test.assert_eq(
    true,
    _ncf_close(
      @stats.noncentral_f_pdf(1.0, 3.0, 7.0, 10.0),
      0.0894659026081580116,
    ),
  )
  @test.assert_eq(
    true,
    _ncf_close(
      @stats.noncentral_f_pdf(10.0, 2.0, 12.0, 30.0),
      0.0483484184395375125,
    ),
  )
}

///|
test "noncentral f tails conserve mass and log entries match" {
  for
    (x, d1, d2, lambda) in [
      (1.0, 5.0, 10.0, 3.0),
      (3.0, 3.0, 7.0, 10.0),
      (10.0, 2.0, 12.0, 30.0),
    ] {
    @test.assert_eq(
      true,
      _ncf_close(
        @stats.noncentral_f_cdf(x, d1, d2, lambda) +
        @stats.noncentral_f_sf(x, d1, d2, lambda),
        1.0,
      ),
    )
    @test.assert_eq(
      true,
      _ncf_close(
        @stats.noncentral_f_logcdf(x, d1, d2, lambda),
        @math.ln(@stats.noncentral_f_cdf(x, d1, d2, lambda)),
      ),
    )
    @test.assert_eq(
      true,
      _ncf_close(
        @stats.noncentral_f_logsf(x, d1, d2, lambda),
        @math.ln(@stats.noncentral_f_sf(x, d1, d2, lambda)),
      ),
    )
    @test.assert_eq(
      true,
      _ncf_close(
        @stats.noncentral_f_logpdf(x, d1, d2, lambda),
        @math.ln(@stats.noncentral_f_pdf(x, d1, d2, lambda)),
      ),
    )
  }
}

///|
test "noncentral f ppf and isf golden values" {
  @test.assert_eq(
    true,
    _ncf_close(
      @stats.noncentral_f_ppf(0.05, 5.0, 10.0, 3.0),
      0.367963279755696683,
    ),
  )
  @test.assert_eq(
    true,
    _ncf_close(
      @stats.noncentral_f_ppf(0.5, 5.0, 10.0, 3.0),
      1.52540929116262388,
    ),
  )
  @test.assert_eq(
    true,
    _ncf_close(
      @stats.noncentral_f_ppf(0.95, 5.0, 10.0, 3.0),
      5.17908452556015601,
    ),
  )
  @test.assert_eq(
    true,
    _ncf_close(
      @stats.noncentral_f_isf(0.05, 5.0, 10.0, 3.0),
      5.17908452556015756,
    ),
  )
  @test.assert_eq(
    true,
    _ncf_close(
      @stats.noncentral_f_isf(0.95, 5.0, 10.0, 3.0),
      0.367963279755696831,
    ),
  )
  @test.assert_eq(
    true,
    _ncf_close(
      @stats.noncentral_f_ppf(0.5, 3.0, 7.0, 10.0),
      4.37573737655201315,
    ),
  )
  @test.assert_eq(
    true,
    _ncf_close(
      @stats.noncentral_f_ppf(0.95, 2.0, 12.0, 30.0),
      41.432130164657674,
    ),
  )
  @test.assert_eq(
    true,
    _ncf_close(
      @stats.noncentral_f_isf(0.05, 2.0, 12.0, 30.0),
      41.4321301646576828,
    ),
  )
}

///|
test "noncentral f ppf and isf round-trip" {
  for
    (q, d1, d2, lambda) in [
      (0.25, 5.0, 10.0, 3.0),
      (0.8, 3.0, 7.0, 10.0),
      (0.6, 2.5, 4.5, 3.0),
    ] {
    let x = @stats.noncentral_f_ppf(q, d1, d2, lambda)
    @test.assert_eq(
      true,
      _ncf_close(@stats.noncentral_f_cdf(x, d1, d2, lambda), q),
    )
    let y = @stats.noncentral_f_isf(q, d1, d2, lambda)
    @test.assert_eq(
      true,
      _ncf_close(@stats.noncentral_f_sf(y, d1, d2, lambda), q),
    )
  }
}

///|
test "noncentral f support edges and rejections" {
  @test.assert_eq(@stats.noncentral_f_cdf(0.0, 5.0, 10.0, 3.0), 0.0)
  @test.assert_eq(@stats.noncentral_f_cdf(-1.0, 5.0, 10.0, 3.0), 0.0)
  @test.assert_eq(@stats.noncentral_f_sf(0.0, 5.0, 10.0, 3.0), 1.0)
  @test.assert_eq(@stats.noncentral_f_pdf(0.0, 5.0, 10.0, 3.0), 0.0)
  @test.assert_eq(@stats.noncentral_f_logpdf(-1.0, 5.0, 10.0, 3.0), -1.0 / 0.0)
  @test.assert_eq(@stats.noncentral_f_logcdf(-1.0, 5.0, 10.0, 3.0), -1.0 / 0.0)
  @test.assert_eq(@stats.noncentral_f_logsf(0.0, 5.0, 10.0, 3.0), 0.0)
  @test.assert_eq(@stats.noncentral_f_ppf(0.0, 5.0, 10.0, 3.0), 0.0)
  @test.assert_eq(@stats.noncentral_f_ppf(1.0, 5.0, 10.0, 3.0), 1.0 / 0.0)
  @test.assert_eq(@stats.noncentral_f_isf(0.0, 5.0, 10.0, 3.0), 1.0 / 0.0)
  @test.assert_eq(@stats.noncentral_f_isf(1.0, 5.0, 10.0, 3.0), 0.0)
  let mut raised = false
  try @stats.noncentral_f_cdf(1.0, 0.0, 10.0, 3.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.noncentral_f_pdf(1.0, 5.0, 0.0, 3.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.noncentral_f_sf(1.0, 5.0, 10.0, -1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.noncentral_f_ppf(1.5, 5.0, 10.0, 3.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.noncentral_f_isf(-0.1, 5.0, 10.0, 3.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
}
