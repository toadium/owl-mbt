///|
/// 对数 Student-t 分布的黄金值（mpmath dps=60）与与 `student_*` 的一致性。

///|
fn _lt_close(got : Double, gold : Double) -> Bool {
  (got - gold).abs() <= 1.0e-11 * (1.0 + gold.abs())
}

///|
test "log t df=5 golden values" {
  @test.assert_eq(
    true,
    _lt_close(
      @stats.log_t_cdf(0.367879441171442322, 5.0, 0.0, 1.0),
      0.181608733824561313,
    ),
  )
  @test.assert_eq(
    true,
    _lt_close(
      @stats.log_t_pdf(0.367879441171442322, 5.0, 0.0, 1.0),
      0.597151601218735995,
    ),
  )
  @test.assert_eq(
    true,
    _lt_close(
      @stats.log_t_sf(0.367879441171442322, 5.0, 0.0, 1.0),
      0.818391266175438687,
    ),
  )
  @test.assert_eq(true, _lt_close(@stats.log_t_cdf(1.0, 5.0, 0.0, 1.0), 0.5))
  @test.assert_eq(
    true,
    _lt_close(@stats.log_t_pdf(1.0, 5.0, 0.0, 1.0), 0.379606689822494431),
  )
  @test.assert_eq(
    true,
    _lt_close(
      @stats.log_t_cdf(7.38905609893065023, 5.0, 0.0, 1.0),
      0.949030260585070822,
    ),
  )
  @test.assert_eq(
    true,
    _lt_close(
      @stats.log_t_pdf(7.38905609893065023, 5.0, 0.0, 1.0),
      0.00880901558395752132,
    ),
  )
  @test.assert_eq(
    true,
    _lt_close(
      @stats.log_t_sf(7.38905609893065023, 5.0, 0.0, 1.0),
      0.0509697394149291781,
    ),
  )
  // mu = 0、sigma = 1 时逐入口等于 student_*(ln x, df)。
  for x in [0.1, 0.5, 1.0, 2.0, 10.0] {
    @test.assert_eq(
      true,
      _lt_close(
        @stats.log_t_cdf(x, 5.0, 0.0, 1.0),
        @stats.student_cdf(@math.ln(x), 5.0),
      ),
    )
  }
}

///|
test "log t location scale df=3 golden values" {
  @test.assert_eq(
    true,
    _lt_close(
      @stats.log_t_cdf(1.10517091807564762, 3.0, 0.5, 0.4),
      0.195501109477885321,
    ),
  )
  @test.assert_eq(
    true,
    _lt_close(
      @stats.log_t_pdf(1.10517091807564762, 3.0, 0.5, 0.4),
      0.467684075833192398,
    ),
  )
  @test.assert_eq(
    true,
    _lt_close(
      @stats.log_t_sf(1.10517091807564762, 3.0, 0.5, 0.4),
      0.804498890522114679,
    ),
  )
  @test.assert_eq(
    true,
    _lt_close(@stats.log_t_cdf(1.64872127070012815, 3.0, 0.5, 0.4), 0.5),
  )
  @test.assert_eq(
    true,
    _lt_close(
      @stats.log_t_pdf(2.45960311115694966, 3.0, 0.5, 0.4),
      0.210144001328248448,
    ),
  )
  @test.assert_eq(
    true,
    _lt_close(
      @stats.log_t_cdf(3.66929666761924422, 3.0, 0.5, 0.4),
      0.930337015720578412,
    ),
  )
  @test.assert_eq(
    true,
    _lt_close(
      @stats.log_t_sf(3.66929666761924422, 3.0, 0.5, 0.4),
      0.0696629842794215884,
    ),
  )
  @test.assert_eq(
    true,
    _lt_close(@stats.log_t_ppf(0.05, 3.0, 0.5, 0.4), 0.643170533879853788),
  )
  @test.assert_eq(
    true,
    _lt_close(@stats.log_t_isf(0.05, 3.0, 0.5, 0.4), 4.22637805258477303),
  )
}

///|
test "log t df=1 matches log cauchy golden values" {
  @test.assert_eq(
    true,
    _lt_close(@stats.log_t_cdf(0.367879441171442322, 1.0, 0.0, 1.0), 0.25),
  )
  @test.assert_eq(
    true,
    _lt_close(@stats.log_t_pdf(1.0, 1.0, 0.0, 1.0), 0.318309886183790672),
  )
  @test.assert_eq(
    true,
    _lt_close(@stats.log_t_cdf(2.71828182845904524, 1.0, 0.0, 1.0), 0.75),
  )
  @test.assert_eq(
    true,
    _lt_close(@stats.log_t_sf(2.71828182845904524, 1.0, 0.0, 1.0), 0.25),
  )
  @test.assert_eq(
    true,
    _lt_close(@stats.log_t_ppf(0.05, 1.0, 0.0, 1.0), 0.00181122563822525879),
  )
  @test.assert_eq(
    true,
    _lt_close(@stats.log_t_isf(0.05, 1.0, 0.0, 1.0), 552.112325982673532),
  )
  // df = 1 退化为对数柯西分布。
  for x in [0.2, 0.7, 1.0, 2.0, 5.0] {
    @test.assert_eq(
      true,
      _lt_close(
        @stats.log_t_cdf(x, 1.0, 0.5, 0.4),
        @stats.log_cauchy_cdf(x, 0.5, 0.4),
      ),
    )
    @test.assert_eq(
      true,
      _lt_close(
        @stats.log_t_pdf(x, 1.0, 0.5, 0.4),
        @stats.log_cauchy_pdf(x, 0.5, 0.4),
      ),
    )
    @test.assert_eq(
      true,
      _lt_close(
        @stats.log_t_sf(x, 1.0, 0.5, 0.4),
        @stats.log_cauchy_sf(x, 0.5, 0.4),
      ),
    )
  }
  for q in [0.05, 0.5, 0.95] {
    @test.assert_eq(
      true,
      _lt_close(
        @stats.log_t_ppf(q, 1.0, 0.5, 0.4),
        @stats.log_cauchy_ppf(q, 0.5, 0.4),
      ),
    )
  }
}

///|
test "log t log entries are logs of the levels" {
  let cases = [(5.0, 0.0, 1.0), (3.0, 0.5, 0.4), (1.0, 0.0, 1.0)]
  for (df, mu, sigma) in cases {
    for k in [-2.0, -0.5, 0.0, 0.5, 2.0] {
      let x = @math.exp(mu + sigma * k)
      @test.assert_eq(
        true,
        _lt_close(
          @stats.log_t_logpdf(x, df, mu, sigma),
          @math.ln(@stats.log_t_pdf(x, df, mu, sigma)),
        ),
      )
      @test.assert_eq(
        true,
        _lt_close(
          @stats.log_t_logcdf(x, df, mu, sigma),
          @math.ln(@stats.log_t_cdf(x, df, mu, sigma)),
        ),
      )
      @test.assert_eq(
        true,
        _lt_close(
          @stats.log_t_logsf(x, df, mu, sigma),
          @math.ln(@stats.log_t_sf(x, df, mu, sigma)),
        ),
      )
    }
  }
}

///|
test "log t tails conserve mass and round-trip" {
  let cases = [(5.0, 0.0, 1.0), (3.0, 0.5, 0.4), (1.0, 0.0, 1.0)]
  for (df, mu, sigma) in cases {
    for k in [-2.0, -0.5, 0.0, 0.5, 2.0] {
      let x = @math.exp(mu + sigma * k)
      @test.assert_eq(
        true,
        _lt_close(
          @stats.log_t_cdf(x, df, mu, sigma) + @stats.log_t_sf(x, df, mu, sigma),
          1.0,
        ),
      )
    }
    for q in [0.05, 0.25, 0.5, 0.75, 0.95] {
      @test.assert_eq(
        true,
        _lt_close(
          @stats.log_t_cdf(@stats.log_t_ppf(q, df, mu, sigma), df, mu, sigma),
          q,
        ),
      )
      @test.assert_eq(
        true,
        _lt_close(
          @stats.log_t_sf(@stats.log_t_isf(q, df, mu, sigma), df, mu, sigma),
          q,
        ),
      )
      @test.assert_eq(
        true,
        _lt_close(
          @stats.log_t_isf(q, df, mu, sigma),
          @stats.log_t_ppf(1.0 - q, df, mu, sigma),
        ),
      )
    }
  }
}

///|
test "log t support boundary and rejections" {
  // 支撑外 x <= 0 的取值。
  @test.assert_eq(@stats.log_t_pdf(0.0, 3.0, 0.0, 1.0), 0.0)
  @test.assert_eq(@stats.log_t_pdf(-1.0, 3.0, 0.0, 1.0), 0.0)
  @test.assert_eq(@stats.log_t_cdf(0.0, 3.0, 0.0, 1.0), 0.0)
  @test.assert_eq(@stats.log_t_cdf(-2.0, 3.0, 0.0, 1.0), 0.0)
  @test.assert_eq(@stats.log_t_sf(-2.0, 3.0, 0.0, 1.0), 1.0)
  @test.assert_eq(@stats.log_t_logcdf(-2.0, 3.0, 0.0, 1.0), -1.0 / 0.0)
  @test.assert_eq(@stats.log_t_logsf(-2.0, 3.0, 0.0, 1.0), 0.0)
  @test.assert_eq(@stats.log_t_logpdf(-2.0, 3.0, 0.0, 1.0), -1.0 / 0.0)
  // 端点分位。
  @test.assert_eq(@stats.log_t_ppf(0.0, 3.0, 0.0, 1.0), 0.0)
  @test.assert_eq(@stats.log_t_ppf(1.0, 3.0, 0.0, 1.0), 1.0 / 0.0)
  @test.assert_eq(@stats.log_t_isf(0.0, 3.0, 0.0, 1.0), 1.0 / 0.0)
  @test.assert_eq(@stats.log_t_isf(1.0, 3.0, 0.0, 1.0), 0.0)
  // 参数与分位点拒收。
  let mut raised = false
  try @stats.log_t_pdf(1.0, 0.0, 0.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.log_t_pdf(1.0, 3.0, 0.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  // 分位端点在调用 student_* 之前就返回，df/sigma 的校验必须独立生效。
  raised = false
  try @stats.log_t_ppf(0.0, 0.0, 0.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.log_t_isf(1.0, 3.0, 0.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.log_t_sf(1.0, 3.0, 0.0, -1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.log_t_ppf(-0.1, 3.0, 0.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.log_t_ppf(1.5, 3.0, 0.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.log_t_isf(-0.1, 3.0, 0.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.log_t_isf(1.5, 3.0, 0.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
}

///|
test "log t tail stays finite in the log domain" {
  // 极右处直接继承 student_logsf，不经过 1 - cdf。
  let x = 1.0e8
  for df in [1.0, 3.0, 5.0] {
    @test.assert_eq(
      true,
      _lt_close(
        @stats.log_t_logsf(x, df, 0.0, 1.0),
        @stats.student_logsf(@math.ln(x), df),
      ),
    )
    @test.assert_eq(@stats.log_t_logsf(x, df, 0.0, 1.0) < 0.0, true)
    @test.assert_eq(@stats.log_t_sf(x, df, 0.0, 1.0) > 0.0, true)
    @test.assert_eq(@stats.log_t_cdf(x, df, 0.0, 1.0) <= 1.0, true)
  }
  // 极左处 logcdf 有限且为负。
  let xl = 1.0e-8
  for df in [1.0, 3.0, 5.0] {
    @test.assert_eq(
      true,
      _lt_close(
        @stats.log_t_logcdf(xl, df, 0.0, 1.0),
        @stats.student_logcdf(@math.ln(xl), df),
      ),
    )
    @test.assert_eq(@stats.log_t_logcdf(xl, df, 0.0, 1.0) < 0.0, true)
    @test.assert_eq(@stats.log_t_logpdf(xl, df, 0.0, 1.0) > 0.0, true)
  }
}

///|
test "log t is monotone and heavier-tailed than lognormal" {
  let mut prev = @stats.log_t_cdf(0.05, 3.0, 0.0, 1.0)
  for i in 1..<=60 {
    let x = 0.05 + 0.1 * i.to_double()
    let cur = @stats.log_t_cdf(x, 3.0, 0.0, 1.0)
    @test.assert_eq(cur >= prev, true)
    prev = cur
  }
  // 同一位置 y = ln x 上 student 上尾比正态重：
  // x = e^2 处 log-t(df=3) 的生存概率大于 lognormal(0, 1) 的生存概率。
  let x = @math.exp(2.0)
  @test.assert_eq(
    @stats.log_t_sf(x, 3.0, 0.0, 1.0) > @stats.lognormal_sf(x, 0.0, 1.0),
    true,
  )
  // 中位数位于 exp(mu)。
  @test.assert_eq(
    true,
    _lt_close(@stats.log_t_ppf(0.5, 4.0, 0.7, 0.3), @math.exp(0.7)),
  )
}
