///|
/// 非中心 Beta 分布的黄金值（mpmath dps=60）与 λ = 0 的 Beta 退化互校。

///|
fn _nbeta_close(got : Double, gold : Double) -> Bool {
  (got - gold).abs() <= 1.0e-11 * (1.0 + gold.abs())
}

///|
test "noncentral beta lambda=3 golden values" {
  @test.assert_eq(
    true,
    _nbeta_close(
      @stats.noncentral_beta_cdf(0.1, 2.0, 5.0, 3.0),
      0.0354750800098708658,
    ),
  )
  @test.assert_eq(
    true,
    _nbeta_close(
      @stats.noncentral_beta_pdf(0.1, 2.0, 5.0, 3.0),
      0.721474303560804335,
    ),
  )
  @test.assert_eq(
    true,
    _nbeta_close(
      @stats.noncentral_beta_sf(0.1, 2.0, 5.0, 3.0),
      0.964524919990129134,
    ),
  )
  @test.assert_eq(
    true,
    _nbeta_close(
      @stats.noncentral_beta_cdf(0.3, 2.0, 5.0, 3.0),
      0.31119711375669315,
    ),
  )
  @test.assert_eq(
    true,
    _nbeta_close(
      @stats.noncentral_beta_cdf(0.5, 2.0, 5.0, 3.0),
      0.702592630688663652,
    ),
  )
  @test.assert_eq(
    true,
    _nbeta_close(
      @stats.noncentral_beta_pdf(0.5, 2.0, 5.0, 3.0),
      1.77216922628893236,
    ),
  )
  @test.assert_eq(
    true,
    _nbeta_close(
      @stats.noncentral_beta_cdf(0.9, 2.0, 5.0, 3.0),
      0.999570834471173368,
    ),
  )
  @test.assert_eq(
    true,
    _nbeta_close(
      @stats.noncentral_beta_pdf(0.9, 2.0, 5.0, 3.0),
      0.0199444598905102777,
    ),
  )
  @test.assert_eq(
    true,
    _nbeta_close(
      @stats.noncentral_beta_sf(0.9, 2.0, 5.0, 3.0),
      0.00042916552882663154,
    ),
  )
}

///|
test "noncentral beta lambda=10 golden values" {
  @test.assert_eq(
    true,
    _nbeta_close(
      @stats.noncentral_beta_cdf(0.2, 0.8, 1.5, 10.0),
      0.00838974875527709666,
    ),
  )
  @test.assert_eq(
    true,
    _nbeta_close(
      @stats.noncentral_beta_pdf(0.2, 0.8, 1.5, 10.0),
      0.0797768127921122248,
    ),
  )
  @test.assert_eq(
    true,
    _nbeta_close(
      @stats.noncentral_beta_sf(0.2, 0.8, 1.5, 10.0),
      0.991610251244722903,
    ),
  )
  @test.assert_eq(
    true,
    _nbeta_close(
      @stats.noncentral_beta_cdf(0.5, 0.8, 1.5, 10.0),
      0.0827747990180643709,
    ),
  )
  @test.assert_eq(
    true,
    _nbeta_close(
      @stats.noncentral_beta_pdf(0.5, 0.8, 1.5, 10.0),
      0.536821746602752883,
    ),
  )
  @test.assert_eq(
    true,
    _nbeta_close(
      @stats.noncentral_beta_cdf(0.8, 0.8, 1.5, 10.0),
      0.466025082225398546,
    ),
  )
  @test.assert_eq(
    true,
    _nbeta_close(
      @stats.noncentral_beta_pdf(0.8, 0.8, 1.5, 10.0),
      2.32469322697122053,
    ),
  )
  @test.assert_eq(
    true,
    _nbeta_close(
      @stats.noncentral_beta_sf(0.8, 0.8, 1.5, 10.0),
      0.533974917774601454,
    ),
  )
}

///|
test "noncentral beta ppf and isf golden values" {
  @test.assert_eq(
    true,
    _nbeta_close(
      @stats.noncentral_beta_ppf(0.05, 2.0, 5.0, 3.0),
      0.118399489361850936,
    ),
  )
  @test.assert_eq(
    true,
    _nbeta_close(
      @stats.noncentral_beta_isf(0.05, 2.0, 5.0, 3.0),
      0.700588913561817772,
    ),
  )
  @test.assert_eq(
    true,
    _nbeta_close(
      @stats.noncentral_beta_ppf(0.5, 2.0, 5.0, 3.0),
      0.395034453382588778,
    ),
  )
  @test.assert_eq(
    true,
    _nbeta_close(
      @stats.noncentral_beta_ppf(0.95, 2.0, 5.0, 3.0),
      0.700588913561817772,
    ),
  )
  @test.assert_eq(
    true,
    _nbeta_close(
      @stats.noncentral_beta_ppf(0.05, 0.8, 1.5, 10.0),
      0.424702779864189385,
    ),
  )
  @test.assert_eq(
    true,
    _nbeta_close(
      @stats.noncentral_beta_isf(0.05, 0.8, 1.5, 10.0),
      0.971906821404350308,
    ),
  )
  @test.assert_eq(
    true,
    _nbeta_close(
      @stats.noncentral_beta_ppf(0.5, 0.8, 1.5, 10.0),
      0.814239862412297035,
    ),
  )
  @test.assert_eq(
    true,
    _nbeta_close(
      @stats.noncentral_beta_isf(0.95, 0.8, 1.5, 10.0),
      0.424702779864189385,
    ),
  )
}

///|
test "noncentral beta lambda=0 degenerates to beta" {
  for x in [0.05, 0.2, 0.5, 0.8, 0.95] {
    @test.assert_eq(
      true,
      _nbeta_close(
        @stats.noncentral_beta_cdf(x, 2.0, 5.0, 0.0),
        @stats.beta_cdf(x, 2.0, 5.0),
      ),
    )
    @test.assert_eq(
      true,
      _nbeta_close(
        @stats.noncentral_beta_pdf(x, 2.0, 5.0, 0.0),
        @stats.beta_pdf(x, 2.0, 5.0),
      ),
    )
    @test.assert_eq(
      true,
      _nbeta_close(
        @stats.noncentral_beta_sf(x, 2.0, 5.0, 0.0),
        @stats.beta_sf(x, 2.0, 5.0),
      ),
    )
  }
  for q in [0.05, 0.5, 0.95] {
    @test.assert_eq(
      true,
      _nbeta_close(
        @stats.noncentral_beta_ppf(q, 2.0, 5.0, 0.0),
        @stats.beta_ppf(q, 2.0, 5.0),
      ),
    )
    @test.assert_eq(
      true,
      _nbeta_close(
        @stats.noncentral_beta_isf(q, 2.0, 5.0, 0.0),
        @stats.beta_isf(q, 2.0, 5.0),
      ),
    )
  }
}

///|
test "noncentral beta log entries are logs of the levels" {
  let cases = [(2.0, 5.0, 3.0), (0.8, 1.5, 10.0), (2.0, 5.0, 0.0)]
  for (a, b, lambda) in cases {
    for x in [0.1, 0.35, 0.5, 0.7, 0.9] {
      @test.assert_eq(
        true,
        _nbeta_close(
          @stats.noncentral_beta_logpdf(x, a, b, lambda),
          @math.ln(@stats.noncentral_beta_pdf(x, a, b, lambda)),
        ),
      )
      @test.assert_eq(
        true,
        _nbeta_close(
          @stats.noncentral_beta_logcdf(x, a, b, lambda),
          @math.ln(@stats.noncentral_beta_cdf(x, a, b, lambda)),
        ),
      )
      @test.assert_eq(
        true,
        _nbeta_close(
          @stats.noncentral_beta_logsf(x, a, b, lambda),
          @math.ln(@stats.noncentral_beta_sf(x, a, b, lambda)),
        ),
      )
    }
  }
}

///|
test "noncentral beta tails conserve mass and round-trip" {
  let cases = [(2.0, 5.0, 3.0), (0.8, 1.5, 10.0), (2.0, 5.0, 0.0)]
  for (a, b, lambda) in cases {
    for x in [0.1, 0.35, 0.5, 0.7, 0.9] {
      @test.assert_eq(
        true,
        _nbeta_close(
          @stats.noncentral_beta_cdf(x, a, b, lambda) +
          @stats.noncentral_beta_sf(x, a, b, lambda),
          1.0,
        ),
      )
    }
    for q in [0.05, 0.25, 0.5, 0.75, 0.95] {
      @test.assert_eq(
        true,
        _nbeta_close(
          @stats.noncentral_beta_cdf(
            @stats.noncentral_beta_ppf(q, a, b, lambda),
            a,
            b,
            lambda,
          ),
          q,
        ),
      )
      @test.assert_eq(
        true,
        _nbeta_close(
          @stats.noncentral_beta_sf(
            @stats.noncentral_beta_isf(q, a, b, lambda),
            a,
            b,
            lambda,
          ),
          q,
        ),
      )
      @test.assert_eq(
        true,
        _nbeta_close(
          @stats.noncentral_beta_isf(q, a, b, lambda),
          @stats.noncentral_beta_ppf(1.0 - q, a, b, lambda),
        ),
      )
    }
  }
}

///|
test "noncentral beta support boundary and rejections" {
  @test.assert_eq(@stats.noncentral_beta_cdf(0.0, 2.0, 5.0, 3.0), 0.0)
  @test.assert_eq(@stats.noncentral_beta_cdf(-0.5, 2.0, 5.0, 3.0), 0.0)
  @test.assert_eq(@stats.noncentral_beta_cdf(1.0, 2.0, 5.0, 3.0), 1.0)
  @test.assert_eq(@stats.noncentral_beta_cdf(1.5, 2.0, 5.0, 3.0), 1.0)
  @test.assert_eq(@stats.noncentral_beta_sf(0.0, 2.0, 5.0, 3.0), 1.0)
  @test.assert_eq(@stats.noncentral_beta_sf(1.0, 2.0, 5.0, 3.0), 0.0)
  @test.assert_eq(@stats.noncentral_beta_pdf(-0.5, 2.0, 5.0, 3.0), 0.0)
  @test.assert_eq(@stats.noncentral_beta_pdf(1.5, 2.0, 5.0, 3.0), 0.0)
  @test.assert_eq(
    @stats.noncentral_beta_logcdf(-0.5, 2.0, 5.0, 3.0),
    -1.0 / 0.0,
  )
  @test.assert_eq(@stats.noncentral_beta_logcdf(1.5, 2.0, 5.0, 3.0), 0.0)
  @test.assert_eq(@stats.noncentral_beta_logsf(-0.5, 2.0, 5.0, 3.0), 0.0)
  @test.assert_eq(@stats.noncentral_beta_logsf(1.5, 2.0, 5.0, 3.0), -1.0 / 0.0)
  @test.assert_eq(
    @stats.noncentral_beta_logpdf(-0.5, 2.0, 5.0, 3.0),
    -1.0 / 0.0,
  )
  @test.assert_eq(@stats.noncentral_beta_ppf(0.0, 2.0, 5.0, 3.0), 0.0)
  @test.assert_eq(@stats.noncentral_beta_ppf(1.0, 2.0, 5.0, 3.0), 1.0)
  @test.assert_eq(@stats.noncentral_beta_isf(0.0, 2.0, 5.0, 3.0), 1.0)
  @test.assert_eq(@stats.noncentral_beta_isf(1.0, 2.0, 5.0, 3.0), 0.0)
  let mut raised = false
  try @stats.noncentral_beta_pdf(0.5, 0.0, 5.0, 3.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.noncentral_beta_pdf(0.5, 2.0, 0.0, 3.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.noncentral_beta_pdf(0.5, 2.0, 5.0, -1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  // 端点在混合求和之前返回，参数校验必须独立生效。
  raised = false
  try @stats.noncentral_beta_ppf(0.0, 2.0, 5.0, -1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.noncentral_beta_ppf(-0.1, 2.0, 5.0, 3.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.noncentral_beta_ppf(1.5, 2.0, 5.0, 3.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.noncentral_beta_isf(-0.1, 2.0, 5.0, 3.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.noncentral_beta_isf(1.5, 2.0, 5.0, 3.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
}

///|
test "noncentral beta is monotone and stochastically increasing in lambda" {
  let mut prev = @stats.noncentral_beta_cdf(0.05, 2.0, 5.0, 3.0)
  for i in 1..<=40 {
    let x = 0.05 + 0.0225 * i.to_double()
    let cur = @stats.noncentral_beta_cdf(x, 2.0, 5.0, 3.0)
    @test.assert_eq(cur >= prev, true)
    prev = cur
  }
  // λ 增大把质量推向右侧：cdf(0.5) 随 λ 递减，且低于 Beta(2, 5) 的 0.8125。
  @test.assert_eq(
    @stats.noncentral_beta_cdf(0.5, 2.0, 5.0, 3.0) <
    @stats.noncentral_beta_cdf(0.5, 2.0, 5.0, 0.0),
    true,
  )
  @test.assert_eq(
    @stats.noncentral_beta_cdf(0.5, 2.0, 5.0, 10.0) <
    @stats.noncentral_beta_cdf(0.5, 2.0, 5.0, 3.0),
    true,
  )
}
