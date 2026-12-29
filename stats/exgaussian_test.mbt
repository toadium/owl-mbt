///|
/// 指数修正高斯分布的黄金值（mpmath dps=60）、日志一致性、往返与边界。

///|
fn _exgaussian_close(got : Double, gold : Double) -> Bool {
  (got - gold).abs() <= 1.0e-11 * (1.0 + gold.abs())
}

///|
test "exgaussian golden values case one" {
  let xs = [-2.0, -1.0, 0.0, 1.0, 2.0, 4.0]
  let cdfs = [
    0.0099730410670269967, 0.084953318671071063, 0.33189799877682939, 0.6826894921370859,
    0.90958222643351445, 0.99754596852058652,
  ]
  let pdfs = [
    0.025554181762304421, 0.14740387052077198, 0.33620400244634121, 0.3173105078629141,
    0.13533528323661269, 0.0048447204751607247,
  ]
  let sfs = [
    0.990026958932973, 0.91504668132892894, 0.66810200122317061, 0.3173105078629141,
    0.090417773566485553, 0.0024540314794134823,
  ]
  for i in 0..<6 {
    @test.assert_eq(
      true,
      _exgaussian_close(@stats.exgaussian_cdf(xs[i], 0.0, 1.0, 2.0), cdfs[i]),
    )
    @test.assert_eq(
      true,
      _exgaussian_close(@stats.exgaussian_pdf(xs[i], 0.0, 1.0, 2.0), pdfs[i]),
    )
    @test.assert_eq(
      true,
      _exgaussian_close(@stats.exgaussian_sf(xs[i], 0.0, 1.0, 2.0), sfs[i]),
    )
  }
}

///|
test "exgaussian golden values case two" {
  let xs = [-0.5, 0.5, 1.5, 2.5, 4.0, 6.0]
  let cdfs = [
    2.6299345501796094e-6, 0.0029866949942258678, 0.12672282888450388, 0.51717129095161755,
    0.85339306091864456, 0.970400564832108,
  ]
  let pdfs = [
    2.3233045826352249e-5, 0.015810749563162672, 0.2986217368923969, 0.3680628616801626,
    0.11728532194382685, 0.0236795481343136,
  ]
  let sfs = [
    0.99999737006544982, 0.99701330500577413, 0.87327717111549612, 0.48282870904838245,
    0.14660693908135544, 0.029599435167892,
  ]
  for i in 0..<6 {
    @test.assert_eq(
      true,
      _exgaussian_close(@stats.exgaussian_cdf(xs[i], 1.5, 0.5, 0.8), cdfs[i]),
    )
    @test.assert_eq(
      true,
      _exgaussian_close(@stats.exgaussian_pdf(xs[i], 1.5, 0.5, 0.8), pdfs[i]),
    )
    @test.assert_eq(
      true,
      _exgaussian_close(@stats.exgaussian_sf(xs[i], 1.5, 0.5, 0.8), sfs[i]),
    )
  }
}

///|
test "exgaussian ppf and isf golden values" {
  let qs = [0.05, 0.25, 0.5, 0.75, 0.95]
  let ppfs1 = [
    -1.2866999728161022, -0.25797306289622174, 0.47286772005730405, 1.2251304671388406,
    2.3760020433937093,
  ]
  let isfs1 = [
    2.3760020433937093, 1.2251304671388406, 0.47286772005730405, -0.25797306289622174,
    -1.2866999728161022,
  ]
  let ppfs2 = [
    1.16571033485531, 1.8447229703335207, 2.4539380120151587, 3.3328021129008767,
    5.3446653419424789,
  ]
  let isfs2 = [
    5.3446653419424789, 3.3328021129008767, 2.4539380120151587, 1.8447229703335207,
    1.16571033485531,
  ]
  for i in 0..<5 {
    @test.assert_eq(
      true,
      _exgaussian_close(@stats.exgaussian_ppf(qs[i], 0.0, 1.0, 2.0), ppfs1[i]),
    )
    @test.assert_eq(
      true,
      _exgaussian_close(@stats.exgaussian_isf(qs[i], 0.0, 1.0, 2.0), isfs1[i]),
    )
    @test.assert_eq(
      true,
      _exgaussian_close(@stats.exgaussian_ppf(qs[i], 1.5, 0.5, 0.8), ppfs2[i]),
    )
    @test.assert_eq(
      true,
      _exgaussian_close(@stats.exgaussian_isf(qs[i], 1.5, 0.5, 0.8), isfs2[i]),
    )
  }
}

///|
test "exgaussian log entries and complement" {
  let cases = [(0.0, 1.0, 2.0), (1.5, 0.5, 0.8)]
  for (mu, sigma, lambda) in cases {
    for x in [-3.0, -1.0, 0.0, 1.0, 3.0, 10.0] {
      @test.assert_eq(
        true,
        _exgaussian_close(
          @stats.exgaussian_logpdf(x, mu, sigma, lambda),
          @math.ln(@stats.exgaussian_pdf(x, mu, sigma, lambda)),
        ),
      )
      @test.assert_eq(
        true,
        _exgaussian_close(
          @stats.exgaussian_logcdf(x, mu, sigma, lambda),
          @math.ln(@stats.exgaussian_cdf(x, mu, sigma, lambda)),
        ),
      )
      @test.assert_eq(
        true,
        _exgaussian_close(
          @stats.exgaussian_logsf(x, mu, sigma, lambda),
          @math.ln(@stats.exgaussian_sf(x, mu, sigma, lambda)),
        ),
      )
      @test.assert_eq(
        true,
        _exgaussian_close(
          @stats.exgaussian_cdf(x, mu, sigma, lambda) +
          @stats.exgaussian_sf(x, mu, sigma, lambda),
          1.0,
        ),
      )
    }
  }
}

///|
test "exgaussian far tails stay finite in log domain" {
  // 远左尾：cdf 下溢为 0，logcdf 仍为有限负值，sf 舍入到 1。
  @test.assert_eq(@stats.exgaussian_cdf(-40.0, 0.0, 1.0, 2.0), 0.0)
  @test.assert_eq(@stats.exgaussian_sf(-40.0, 0.0, 1.0, 2.0), 1.0)
  let lc = @stats.exgaussian_logcdf(-40.0, 0.0, 1.0, 2.0)
  @test.assert_eq(lc < -700.0 && lc > -900.0, true)
  @test.assert_eq(
    true,
    _exgaussian_close(@stats.exgaussian_logsf(-40.0, 0.0, 1.0, 2.0), 0.0),
  )
  // 远右尾：cdf 舍入到 1，sf 仍为正，logsf 有限。
  @test.assert_eq(@stats.exgaussian_cdf(40.0, 0.0, 1.0, 2.0), 1.0)
  @test.assert_eq(@stats.exgaussian_sf(40.0, 0.0, 1.0, 2.0) > 0.0, true)
  let ls = @stats.exgaussian_logsf(40.0, 0.0, 1.0, 2.0)
  @test.assert_eq(ls < -70.0 && ls > -85.0, true)
}

///|
test "exgaussian round-trip and monotonicity" {
  let cases = [(0.0, 1.0, 2.0), (1.5, 0.5, 0.8)]
  for (mu, sigma, lambda) in cases {
    for q in [0.01, 0.05, 0.25, 0.5, 0.75, 0.95, 0.99] {
      @test.assert_eq(
        true,
        _exgaussian_close(
          @stats.exgaussian_cdf(
            @stats.exgaussian_ppf(q, mu, sigma, lambda),
            mu,
            sigma,
            lambda,
          ),
          q,
        ),
      )
      @test.assert_eq(
        true,
        _exgaussian_close(
          @stats.exgaussian_sf(
            @stats.exgaussian_isf(q, mu, sigma, lambda),
            mu,
            sigma,
            lambda,
          ),
          q,
        ),
      )
      @test.assert_eq(
        true,
        _exgaussian_close(
          @stats.exgaussian_isf(q, mu, sigma, lambda),
          @stats.exgaussian_ppf(1.0 - q, mu, sigma, lambda),
        ),
      )
      @test.assert_eq(
        true,
        _exgaussian_close(
          @stats.exgaussian_cdf(
            @stats.exgaussian_isf(q, mu, sigma, lambda),
            mu,
            sigma,
            lambda,
          ),
          1.0 - q,
        ),
      )
    }
    let mut prev = @stats.exgaussian_cdf(-4.0, mu, sigma, lambda)
    for i in 1..<=16 {
      let cur = @stats.exgaussian_cdf(
        -4.0 + 0.5 * i.to_double(),
        mu,
        sigma,
        lambda,
      )
      @test.assert_eq(cur >= prev, true)
      prev = cur
    }
  }
}

///|
test "exgaussian boundaries" {
  @test.assert_eq(@stats.exgaussian_ppf(0.0, 0.0, 1.0, 2.0), -1.0 / 0.0)
  @test.assert_eq(@stats.exgaussian_ppf(1.0, 0.0, 1.0, 2.0), 1.0 / 0.0)
  @test.assert_eq(@stats.exgaussian_isf(0.0, 0.0, 1.0, 2.0), 1.0 / 0.0)
  @test.assert_eq(@stats.exgaussian_isf(1.0, 0.0, 1.0, 2.0), -1.0 / 0.0)
}

///|
test "exgaussian rejections" {
  // sigma 下界。
  for bad in [0.0, -1.0] {
    let mut raised = false
    try @stats.exgaussian_pdf(0.0, 0.0, bad, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.exgaussian_logpdf(0.0, 0.0, bad, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.exgaussian_cdf(0.0, 0.0, bad, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.exgaussian_logcdf(0.0, 0.0, bad, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.exgaussian_sf(0.0, 0.0, bad, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.exgaussian_logsf(0.0, 0.0, bad, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.exgaussian_ppf(0.5, 0.0, bad, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.exgaussian_isf(0.5, 0.0, bad, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
  }
  // lambda 下界。
  for bad in [0.0, -0.5] {
    let mut raised = false
    try @stats.exgaussian_pdf(0.0, 0.0, 1.0, bad) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.exgaussian_logpdf(0.0, 0.0, 1.0, bad) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.exgaussian_cdf(0.0, 0.0, 1.0, bad) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.exgaussian_logcdf(0.0, 0.0, 1.0, bad) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.exgaussian_sf(0.0, 0.0, 1.0, bad) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.exgaussian_logsf(0.0, 0.0, 1.0, bad) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.exgaussian_ppf(0.5, 0.0, 1.0, bad) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.exgaussian_isf(0.5, 0.0, 1.0, bad) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
  }
  // 端点也在参数校验之后。
  let mut raised = false
  try @stats.exgaussian_ppf(0.0, 0.0, 0.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.exgaussian_isf(1.0, 0.0, 1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  // q 越界拒收。
  for q in [-0.1, 1.5] {
    raised = false
    try @stats.exgaussian_ppf(q, 0.0, 1.0, 2.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.exgaussian_isf(q, 0.0, 1.0, 2.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
  }
}
