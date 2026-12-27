///|
/// 广义逻辑分布（Type I）的黄金值（mpmath dps=60）。

///|
fn _gl_close(got : Double, gold : Double) -> Bool {
  (got - gold).abs() <= 1.0e-11 * (1.0 + gold.abs())
}

///|
test "generalized logistic alpha=1 matches logistic golden values" {
  for x in [-2.0, -1.0, 0.0, 1.0, 2.0] {
    @test.assert_eq(
      true,
      _gl_close(
        @stats.generalized_logistic_cdf(x, 0.0, 1.0, 1.0),
        @stats.logistic_cdf(x, 0.0, 1.0),
      ),
    )
    @test.assert_eq(
      true,
      _gl_close(
        @stats.generalized_logistic_pdf(x, 0.0, 1.0, 1.0),
        @stats.logistic_pdf(x, 0.0, 1.0),
      ),
    )
  }
  @test.assert_eq(
    true,
    _gl_close(
      @stats.generalized_logistic_cdf(2.0, 0.0, 1.0, 1.0),
      0.880797077977882444,
    ),
  )
  @test.assert_eq(
    true,
    _gl_close(
      @stats.generalized_logistic_pdf(2.0, 0.0, 1.0, 1.0),
      0.104993585403506517,
    ),
  )
  @test.assert_eq(
    true,
    _gl_close(
      @stats.generalized_logistic_sf(2.0, 0.0, 1.0, 1.0),
      0.119202922022117556,
    ),
  )
}

///|
test "generalized logistic alpha=3 golden values" {
  @test.assert_eq(
    true,
    _gl_close(
      @stats.generalized_logistic_cdf(-3.0, 1.0, 2.0, 3.0),
      0.00169379444493431118,
    ),
  )
  @test.assert_eq(
    true,
    _gl_close(
      @stats.generalized_logistic_pdf(-3.0, 1.0, 2.0, 3.0),
      0.00223783379668996589,
    ),
  )
  @test.assert_eq(
    true,
    _gl_close(
      @stats.generalized_logistic_sf(-3.0, 1.0, 2.0, 3.0),
      0.998306205555065689,
    ),
  )
  @test.assert_eq(
    true,
    _gl_close(@stats.generalized_logistic_cdf(1.0, 1.0, 2.0, 3.0), 0.125),
  )
  @test.assert_eq(
    true,
    _gl_close(@stats.generalized_logistic_pdf(1.0, 1.0, 2.0, 3.0), 0.09375),
  )
  @test.assert_eq(
    true,
    _gl_close(
      @stats.generalized_logistic_cdf(5.0, 1.0, 2.0, 3.0),
      0.683325449344546137,
    ),
  )
  @test.assert_eq(
    true,
    _gl_close(
      @stats.generalized_logistic_pdf(5.0, 1.0, 2.0, 3.0),
      0.12218158538091956,
    ),
  )
  @test.assert_eq(
    true,
    _gl_close(
      @stats.generalized_logistic_sf(5.0, 1.0, 2.0, 3.0),
      0.316674550655453863,
    ),
  )
}

///|
test "generalized logistic alpha=0.5 golden values" {
  @test.assert_eq(
    true,
    _gl_close(
      @stats.generalized_logistic_cdf(-2.1, -0.5, 0.8, 0.5),
      0.345257761711619679,
    ),
  )
  @test.assert_eq(
    true,
    _gl_close(
      @stats.generalized_logistic_pdf(-2.1, -0.5, 0.8, 0.5),
      0.190063767290486647,
    ),
  )
  @test.assert_eq(
    true,
    _gl_close(
      @stats.generalized_logistic_cdf(0.3, -0.5, 0.8, 0.5),
      0.855019636400243664,
    ),
  )
  @test.assert_eq(
    true,
    _gl_close(
      @stats.generalized_logistic_pdf(0.3, -0.5, 0.8, 0.5),
      0.143718872695461218,
    ),
  )
  @test.assert_eq(
    true,
    _gl_close(
      @stats.generalized_logistic_sf(0.3, -0.5, 0.8, 0.5),
      0.144980363599756336,
    ),
  )
  // alpha = 0.5 时 mu 处 cdf = 2^(-0.5)。
  @test.assert_eq(
    true,
    _gl_close(
      @stats.generalized_logistic_cdf(-0.5, -0.5, 0.8, 0.5),
      0.707106781186547524,
    ),
  )
}

///|
test "generalized logistic ppf and isf golden values" {
  @test.assert_eq(
    true,
    _gl_close(
      @stats.generalized_logistic_ppf(0.05, 0.0, 1.0, 1.0),
      -2.94443897916644046,
    ),
  )
  @test.assert_eq(
    true,
    _gl_close(
      @stats.generalized_logistic_isf(0.05, 0.0, 1.0, 1.0),
      2.94443897916644046,
    ),
  )
  @test.assert_eq(
    true,
    _gl_close(@stats.generalized_logistic_ppf(0.5, 0.0, 1.0, 1.0), 0.0),
  )
  @test.assert_eq(
    true,
    _gl_close(
      @stats.generalized_logistic_ppf(0.05, 1.0, 2.0, 3.0),
      -0.0781468815728413164,
    ),
  )
  @test.assert_eq(
    true,
    _gl_close(
      @stats.generalized_logistic_isf(0.05, 1.0, 2.0, 3.0),
      9.12049294955396,
    ),
  )
  @test.assert_eq(
    true,
    _gl_close(
      @stats.generalized_logistic_ppf(0.95, 1.0, 2.0, 3.0),
      9.12049294955396,
    ),
  )
  @test.assert_eq(
    true,
    _gl_close(
      @stats.generalized_logistic_ppf(0.05, -0.5, 0.8, 0.5),
      -5.29116913351189077,
    ),
  )
  @test.assert_eq(
    true,
    _gl_close(
      @stats.generalized_logistic_isf(0.05, -0.5, 0.8, 0.5),
      1.28025304976258759,
    ),
  )
  @test.assert_eq(
    true,
    _gl_close(
      @stats.generalized_logistic_ppf(0.95, -0.5, 0.8, 0.5),
      1.28025304976258759,
    ),
  )
}

///|
test "generalized logistic log entries are logs of the levels" {
  let cases = [(0.0, 1.0, 1.0), (1.0, 2.0, 3.0), (-0.5, 0.8, 0.5)]
  for (mu, s, alpha) in cases {
    for x in [mu - 2.0 * s, mu - 0.5 * s, mu, mu + 0.5 * s, mu + 2.0 * s] {
      @test.assert_eq(
        true,
        _gl_close(
          @stats.generalized_logistic_logpdf(x, mu, s, alpha),
          @math.ln(@stats.generalized_logistic_pdf(x, mu, s, alpha)),
        ),
      )
      @test.assert_eq(
        true,
        _gl_close(
          @stats.generalized_logistic_logcdf(x, mu, s, alpha),
          @math.ln(@stats.generalized_logistic_cdf(x, mu, s, alpha)),
        ),
      )
      @test.assert_eq(
        true,
        _gl_close(
          @stats.generalized_logistic_logsf(x, mu, s, alpha),
          @math.ln(@stats.generalized_logistic_sf(x, mu, s, alpha)),
        ),
      )
    }
  }
}

///|
test "generalized logistic tails conserve mass and round-trip" {
  let cases = [(0.0, 1.0, 1.0), (1.0, 2.0, 3.0), (-0.5, 0.8, 0.5)]
  for (mu, s, alpha) in cases {
    for x in [mu - 2.0 * s, mu - 0.5 * s, mu, mu + 0.5 * s, mu + 2.0 * s] {
      @test.assert_eq(
        true,
        _gl_close(
          @stats.generalized_logistic_cdf(x, mu, s, alpha) +
          @stats.generalized_logistic_sf(x, mu, s, alpha),
          1.0,
        ),
      )
    }
    for q in [0.05, 0.25, 0.5, 0.75, 0.95] {
      @test.assert_eq(
        true,
        _gl_close(
          @stats.generalized_logistic_cdf(
            @stats.generalized_logistic_ppf(q, mu, s, alpha),
            mu,
            s,
            alpha,
          ),
          q,
        ),
      )
      @test.assert_eq(
        true,
        _gl_close(
          @stats.generalized_logistic_sf(
            @stats.generalized_logistic_isf(q, mu, s, alpha),
            mu,
            s,
            alpha,
          ),
          q,
        ),
      )
      @test.assert_eq(
        true,
        _gl_close(
          @stats.generalized_logistic_isf(q, mu, s, alpha),
          @stats.generalized_logistic_ppf(1.0 - q, mu, s, alpha),
        ),
      )
    }
  }
}

///|
test "generalized logistic far tails stay finite in the log domain" {
  let z = 40.0
  // alpha = 1、s = 1：z 处 sf ≈ exp(-z)、-z 处 cdf ≈ exp(-z)。
  @test.assert_eq(
    true,
    _gl_close(@stats.generalized_logistic_logsf(z, 0.0, 1.0, 1.0), -z),
  )
  @test.assert_eq(
    true,
    _gl_close(@stats.generalized_logistic_logcdf(-z, 0.0, 1.0, 1.0), -z),
  )
  // alpha = 2：z 处 sf ≈ 2 exp(-z)，故 logsf ≈ -z + ln 2。
  @test.assert_eq(
    true,
    _gl_close(
      @stats.generalized_logistic_logsf(z, 0.0, 1.0, 2.0),
      -z + @math.ln(2.0),
    ),
  )
  // 左尾 alpha = 0.5：logcdf ≈ 0.5 z（z 为负）。
  @test.assert_eq(
    true,
    _gl_close(@stats.generalized_logistic_logcdf(-z, 0.0, 1.0, 0.5), -0.5 * z),
  )
  // 极右处的 sf 不因 1 - cdf 相消而变 0。
  @test.assert_eq(@stats.generalized_logistic_sf(z, 0.0, 1.0, 1.0) > 0.0, true)
  @test.assert_eq(
    true,
    _gl_close(
      @stats.generalized_logistic_sf(10.0, 0.0, 1.0, 1.0),
      @math.exp(-10.0) / (1.0 + @math.exp(-10.0)),
    ),
  )
  // 左尾 logpdf ≈ alpha * z + ln alpha - ln s。
  @test.assert_eq(
    true,
    _gl_close(
      @stats.generalized_logistic_logpdf(-z, 0.0, 1.0, 3.0),
      3.0 * -z + @math.ln(3.0),
    ),
  )
}

///|
test "generalized logistic endpoint quantiles and rejections" {
  @test.assert_eq(
    @stats.generalized_logistic_ppf(0.0, 0.0, 1.0, 1.0),
    -1.0 / 0.0,
  )
  @test.assert_eq(
    @stats.generalized_logistic_ppf(1.0, 0.0, 1.0, 1.0),
    1.0 / 0.0,
  )
  @test.assert_eq(
    @stats.generalized_logistic_isf(0.0, 0.0, 1.0, 1.0),
    1.0 / 0.0,
  )
  @test.assert_eq(
    @stats.generalized_logistic_isf(1.0, 0.0, 1.0, 1.0),
    -1.0 / 0.0,
  )
  let mut raised = false
  try @stats.generalized_logistic_pdf(1.0, 0.0, 0.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.generalized_logistic_pdf(1.0, 0.0, -1.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.generalized_logistic_pdf(1.0, 0.0, 1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.generalized_logistic_sf(1.0, 0.0, 1.0, -2.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  // 分位端点在除法之前返回，参数校验必须独立生效。
  raised = false
  try @stats.generalized_logistic_ppf(0.0, 0.0, 0.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.generalized_logistic_isf(1.0, 0.0, 1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.generalized_logistic_ppf(-0.1, 0.0, 1.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.generalized_logistic_ppf(1.5, 0.0, 1.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.generalized_logistic_isf(-0.1, 0.0, 1.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.generalized_logistic_isf(1.5, 0.0, 1.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
}

///|
test "generalized logistic is monotone and left-skewed for small alpha" {
  let mut prev = @stats.generalized_logistic_cdf(-8.0, 0.0, 1.0, 0.5)
  for i in 1..<=40 {
    let x = -8.0 + 0.4 * i.to_double()
    let cur = @stats.generalized_logistic_cdf(x, 0.0, 1.0, 0.5)
    @test.assert_eq(cur >= prev, true)
    prev = cur
  }
  // alpha < 1 时左尾更重（左偏），中位数落在 mu 之下：
  // alpha = 0.5 时中位数为 mu - s * ln 3。
  @test.assert_eq(
    true,
    _gl_close(
      @stats.generalized_logistic_ppf(0.5, 0.0, 0.8, 0.5),
      -0.8 * @math.ln(3.0),
    ),
  )
}
