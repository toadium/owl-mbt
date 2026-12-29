///|
/// 广义 Gamma 分布的黄金值（mpmath dps=60）、特例互校与边界。

///|
fn _gg_close(got : Double, gold : Double) -> Bool {
  (got - gold).abs() <= 1.0e-11 * (1.0 + gold.abs())
}

///|
test "generalized gamma golden values case one" {
  let xs = [0.2, 0.5, 1.0, 2.0, 4.0, 8.0]
  let cdfs = [
    0.00034617461310779686, 0.0093308373085587476, 0.089418885387162038, 0.493377845382903,
    0.96748952469843299, 0.99999804203822755,
  ]
  let pdfs = [
    0.0063651387947487479, 0.064697318484707961, 0.26616220184887496, 0.44555870460000375,
    0.058635187005189735, 5.7996169992755543e-6,
  ]
  let sfs = [
    0.9996538253868922, 0.99066916269144125, 0.91058111461283796, 0.506622154617097,
    0.032510475301567007, 1.9579617724471812e-6,
  ]
  for i in 0..<6 {
    @test.assert_eq(
      true,
      _gg_close(@stats.generalized_gamma_cdf(xs[i], 2.5, 1.2, 1.5), cdfs[i]),
    )
    @test.assert_eq(
      true,
      _gg_close(@stats.generalized_gamma_pdf(xs[i], 2.5, 1.2, 1.5), pdfs[i]),
    )
    @test.assert_eq(
      true,
      _gg_close(@stats.generalized_gamma_sf(xs[i], 2.5, 1.2, 1.5), sfs[i]),
    )
  }
}

///|
test "generalized gamma golden values case two" {
  let xs = [0.05, 0.2, 0.5, 1.0, 2.0]
  let cdfs = [
    0.04363373907788596, 0.28600685613888734, 0.76118762356258605, 0.99123765164086357,
    0.99999996292069356,
  ]
  let pdfs = [
    1.2145736105622807, 1.8201352687913185, 1.1336325406748352, 0.074473344230253397,
    6.037804847203905e-7,
  ]
  let sfs = [
    0.95636626092211404, 0.71399314386111266, 0.23881237643741395, 0.0087623483591364267,
    3.7079306443678537e-8,
  ]
  for i in 0..<5 {
    @test.assert_eq(
      true,
      _gg_close(@stats.generalized_gamma_cdf(xs[i], 0.7, 0.5, 2.0), cdfs[i]),
    )
    @test.assert_eq(
      true,
      _gg_close(@stats.generalized_gamma_pdf(xs[i], 0.7, 0.5, 2.0), pdfs[i]),
    )
    @test.assert_eq(
      true,
      _gg_close(@stats.generalized_gamma_sf(xs[i], 0.7, 0.5, 2.0), sfs[i]),
    )
  }
}

///|
test "generalized gamma ppf and isf golden values" {
  let qs = [0.05, 0.25, 0.5, 0.75, 0.95]
  let ppfs1 = [
    0.82759648148886154, 1.456579231262181, 2.0148896165156415, 2.6667453301968062,
    3.7549660331262358,
  ]
  let isfs1 = [
    3.7549660331262358, 2.6667453301968062, 2.0148896165156415, 1.456579231262181,
    0.82759648148886154,
  ]
  let ppfs2 = [
    0.055143448007012557, 0.18011449402810835, 0.31914876957166908, 0.49028233878406758,
    0.77178689070370527,
  ]
  let isfs2 = [
    0.77178689070370527, 0.49028233878406758, 0.31914876957166908, 0.18011449402810835,
    0.055143448007012557,
  ]
  for i in 0..<5 {
    @test.assert_eq(
      true,
      _gg_close(@stats.generalized_gamma_ppf(qs[i], 2.5, 1.2, 1.5), ppfs1[i]),
    )
    @test.assert_eq(
      true,
      _gg_close(@stats.generalized_gamma_isf(qs[i], 2.5, 1.2, 1.5), isfs1[i]),
    )
    @test.assert_eq(
      true,
      _gg_close(@stats.generalized_gamma_ppf(qs[i], 0.7, 0.5, 2.0), ppfs2[i]),
    )
    @test.assert_eq(
      true,
      _gg_close(@stats.generalized_gamma_isf(qs[i], 0.7, 0.5, 2.0), isfs2[i]),
    )
  }
}

///|
test "generalized gamma log entries are logs of the levels" {
  let cases = [(2.5, 1.2, 1.5), (0.7, 0.5, 2.0)]
  for (a, d, p) in cases {
    for x in [0.1, 0.5, 1.0, 2.0, 4.0] {
      @test.assert_eq(
        true,
        _gg_close(
          @stats.generalized_gamma_logpdf(x, a, d, p),
          @math.ln(@stats.generalized_gamma_pdf(x, a, d, p)),
        ),
      )
      @test.assert_eq(
        true,
        _gg_close(
          @stats.generalized_gamma_logcdf(x, a, d, p),
          @math.ln(@stats.generalized_gamma_cdf(x, a, d, p)),
        ),
      )
      @test.assert_eq(
        true,
        _gg_close(
          @stats.generalized_gamma_logsf(x, a, d, p),
          @math.ln(@stats.generalized_gamma_sf(x, a, d, p)),
        ),
      )
    }
  }
}

///|
test "generalized gamma a one equals weibull" {
  let xs = [0.5, 1.0, 2.0, 3.0, 5.0]
  for x in xs {
    @test.assert_eq(
      true,
      _gg_close(
        @stats.generalized_gamma_cdf(x, 1.0, 2.0, 3.0),
        @stats.weibull_cdf(x, 3.0, 2.0),
      ),
    )
    @test.assert_eq(
      true,
      _gg_close(
        @stats.generalized_gamma_pdf(x, 1.0, 2.0, 3.0),
        @stats.weibull_pdf(x, 3.0, 2.0),
      ),
    )
    @test.assert_eq(
      true,
      _gg_close(
        @stats.generalized_gamma_sf(x, 1.0, 2.0, 3.0),
        @stats.weibull_sf(x, 3.0, 2.0),
      ),
    )
  }
  for q in [0.05, 0.25, 0.5, 0.75, 0.95] {
    @test.assert_eq(
      true,
      _gg_close(
        @stats.generalized_gamma_ppf(q, 1.0, 2.0, 3.0),
        @stats.weibull_ppf(q, 3.0, 2.0),
      ),
    )
    @test.assert_eq(
      true,
      _gg_close(
        @stats.generalized_gamma_isf(q, 1.0, 2.0, 3.0),
        @stats.weibull_isf(q, 3.0, 2.0),
      ),
    )
  }
}

///|
test "generalized gamma p one equals gamma" {
  let xs = [0.2, 0.5, 1.0, 2.0, 4.0]
  for x in xs {
    @test.assert_eq(
      true,
      _gg_close(
        @stats.generalized_gamma_cdf(x, 2.5, 1.2, 1.0),
        @stats.gamma_cdf(x, 2.5, 1.2),
      ),
    )
    @test.assert_eq(
      true,
      _gg_close(
        @stats.generalized_gamma_pdf(x, 2.5, 1.2, 1.0),
        @stats.gamma_pdf(x, 2.5, 1.2),
      ),
    )
    @test.assert_eq(
      true,
      _gg_close(
        @stats.generalized_gamma_sf(x, 2.5, 1.2, 1.0),
        @stats.gamma_sf(x, 2.5, 1.2),
      ),
    )
  }
  for q in [0.05, 0.5, 0.95] {
    @test.assert_eq(
      true,
      _gg_close(
        @stats.generalized_gamma_ppf(q, 2.5, 1.2, 1.0),
        @stats.gamma_ppf(q, 2.5, 1.2),
      ),
    )
    @test.assert_eq(
      true,
      _gg_close(
        @stats.generalized_gamma_isf(q, 2.5, 1.2, 1.0),
        @stats.gamma_isf(q, 2.5, 1.2),
      ),
    )
  }
}

///|
test "generalized gamma round-trip and monotonicity" {
  let cases = [(2.5, 1.2, 1.5), (0.7, 0.5, 2.0)]
  for (a, d, p) in cases {
    for q in [0.05, 0.25, 0.5, 0.75, 0.95] {
      @test.assert_eq(
        true,
        _gg_close(
          @stats.generalized_gamma_cdf(
            @stats.generalized_gamma_ppf(q, a, d, p),
            a,
            d,
            p,
          ),
          q,
        ),
      )
      @test.assert_eq(
        true,
        _gg_close(
          @stats.generalized_gamma_sf(
            @stats.generalized_gamma_isf(q, a, d, p),
            a,
            d,
            p,
          ),
          q,
        ),
      )
      @test.assert_eq(
        true,
        _gg_close(
          @stats.generalized_gamma_isf(q, a, d, p),
          @stats.generalized_gamma_ppf(1.0 - q, a, d, p),
        ),
      )
    }
    let mut prev = @stats.generalized_gamma_cdf(0.01, a, d, p)
    for i in 1..<=16 {
      let cur = @stats.generalized_gamma_cdf(
        0.01 + 0.25 * i.to_double(),
        a,
        d,
        p,
      )
      @test.assert_eq(cur >= prev, true)
      prev = cur
    }
  }
}

///|
test "generalized gamma boundaries at zero and below support" {
  // x < 0：零密度、分布取值 0/1、对数取值 -inf/0。
  @test.assert_eq(
    @stats.generalized_gamma_logpdf(-1.0, 2.5, 1.2, 1.5),
    -1.0 / 0.0,
  )
  @test.assert_eq(@stats.generalized_gamma_pdf(-1.0, 2.5, 1.2, 1.5), 0.0)
  @test.assert_eq(@stats.generalized_gamma_cdf(-1.0, 2.5, 1.2, 1.5), 0.0)
  @test.assert_eq(
    @stats.generalized_gamma_logcdf(-1.0, 2.5, 1.2, 1.5),
    -1.0 / 0.0,
  )
  @test.assert_eq(@stats.generalized_gamma_sf(-1.0, 2.5, 1.2, 1.5), 1.0)
  @test.assert_eq(@stats.generalized_gamma_logsf(-1.0, 2.5, 1.2, 1.5), 0.0)
  // x = 0 且 a p < 1：密度发散，logpdf = +inf。
  @test.assert_eq(
    @stats.generalized_gamma_logpdf(0.0, 0.5, 1.0, 1.0),
    1.0 / 0.0,
  )
  @test.assert_eq(@stats.generalized_gamma_pdf(0.0, 0.5, 1.0, 1.0), 1.0 / 0.0)
  // x = 0 且 a p > 1：密度为零，logpdf = -inf。
  @test.assert_eq(
    @stats.generalized_gamma_logpdf(0.0, 2.5, 1.2, 1.5),
    -1.0 / 0.0,
  )
  @test.assert_eq(@stats.generalized_gamma_pdf(0.0, 2.5, 1.2, 1.5), 0.0)
  // x = 0 且 a p = 1：密度取有限极限 p / (d Gamma(a))。
  @test.assert_eq(
    true,
    _gg_close(
      @stats.generalized_gamma_logpdf(0.0, 2.5, 2.0, 0.4),
      -1.89412078290702,
    ),
  )
  @test.assert_eq(
    true,
    _gg_close(
      @stats.generalized_gamma_pdf(0.0, 2.5, 2.0, 0.4),
      0.15045055561273496,
    ),
  )
  // x = 0 的分布取值。
  @test.assert_eq(@stats.generalized_gamma_cdf(0.0, 2.5, 1.2, 1.5), 0.0)
  @test.assert_eq(
    @stats.generalized_gamma_logcdf(0.0, 2.5, 1.2, 1.5),
    -1.0 / 0.0,
  )
  @test.assert_eq(@stats.generalized_gamma_sf(0.0, 2.5, 1.2, 1.5), 1.0)
  @test.assert_eq(@stats.generalized_gamma_logsf(0.0, 2.5, 1.2, 1.5), 0.0)
  // 分位端点。
  @test.assert_eq(@stats.generalized_gamma_ppf(0.0, 2.5, 1.2, 1.5), 0.0)
  @test.assert_eq(@stats.generalized_gamma_ppf(1.0, 2.5, 1.2, 1.5), 1.0 / 0.0)
  @test.assert_eq(@stats.generalized_gamma_isf(0.0, 2.5, 1.2, 1.5), 1.0 / 0.0)
  @test.assert_eq(@stats.generalized_gamma_isf(1.0, 2.5, 1.2, 1.5), 0.0)
}

///|
test "generalized gamma rejections" {
  // a 下界。
  for bad in [0.0, -1.0] {
    let mut raised = false
    try @stats.generalized_gamma_pdf(1.0, bad, 1.0, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_gamma_logpdf(1.0, bad, 1.0, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_gamma_cdf(1.0, bad, 1.0, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_gamma_logcdf(1.0, bad, 1.0, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_gamma_sf(1.0, bad, 1.0, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_gamma_logsf(1.0, bad, 1.0, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_gamma_ppf(0.5, bad, 1.0, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_gamma_isf(0.5, bad, 1.0, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
  }
  // d 下界。
  for bad in [0.0, -0.5] {
    let mut raised = false
    try @stats.generalized_gamma_pdf(1.0, 1.0, bad, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_gamma_logpdf(1.0, 1.0, bad, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_gamma_cdf(1.0, 1.0, bad, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_gamma_logcdf(1.0, 1.0, bad, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_gamma_sf(1.0, 1.0, bad, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_gamma_logsf(1.0, 1.0, bad, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_gamma_ppf(0.5, 1.0, bad, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_gamma_isf(0.5, 1.0, bad, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
  }
  // p 下界。
  for bad in [0.0, -1.0] {
    let mut raised = false
    try @stats.generalized_gamma_pdf(1.0, 1.0, 1.0, bad) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_gamma_logpdf(1.0, 1.0, 1.0, bad) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_gamma_cdf(1.0, 1.0, 1.0, bad) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_gamma_logcdf(1.0, 1.0, 1.0, bad) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_gamma_sf(1.0, 1.0, 1.0, bad) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_gamma_logsf(1.0, 1.0, 1.0, bad) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_gamma_ppf(0.5, 1.0, 1.0, bad) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_gamma_isf(0.5, 1.0, 1.0, bad) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
  }
  // 端点也在参数校验之后。
  let mut raised = false
  try @stats.generalized_gamma_ppf(0.0, 0.0, 1.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.generalized_gamma_isf(1.0, 1.0, 1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  // q 越界拒收。
  for q in [-0.1, 1.5] {
    raised = false
    try @stats.generalized_gamma_ppf(q, 2.5, 1.2, 1.5) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_gamma_isf(q, 2.5, 1.2, 1.5) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
  }
}
