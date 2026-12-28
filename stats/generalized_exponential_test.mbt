///|
/// 广义指数分布 Generalized Exponential 的黄金值（mpmath dps=60）、
/// 与 Exponential / Weibull 的退化互校。

///|
fn _gexp_close(got : Double, gold : Double) -> Bool {
  (got - gold).abs() <= 1.0e-11 * (1.0 + gold.abs())
}

///|
test "generalized exponential beta=2.5 lambda=1.2 golden values" {
  let xs = [0.1, 0.25, 0.5, 1.0, 2.0, 4.0]
  let cdfs = [
    0.00429991931479815306, 0.0341988236386068023, 0.136739732759801729, 0.408217138210319054,
    0.78839986392025203, 0.979552449394249173,
  ]
  let pdfs = [
    0.101177070528392313, 0.293251073559245511, 0.498978004255041727, 0.527840387107084618,
    0.23597305903234593, 0.0243850897597786164,
  ]
  let sfs = [
    0.995700080685201847, 0.965801176361393198, 0.863260267240198271, 0.591782861789680946,
    0.21160013607974797, 0.0204475506057508266,
  ]
  for i in 0..<6 {
    @test.assert_eq(
      true,
      _gexp_close(@stats.generalized_exponential_cdf(xs[i], 2.5, 1.2), cdfs[i]),
    )
    @test.assert_eq(
      true,
      _gexp_close(@stats.generalized_exponential_pdf(xs[i], 2.5, 1.2), pdfs[i]),
    )
    @test.assert_eq(
      true,
      _gexp_close(@stats.generalized_exponential_sf(xs[i], 2.5, 1.2), sfs[i]),
    )
  }
}

///|
test "generalized exponential beta=0.7 lambda=0.5 golden values" {
  let xs = [0.2, 0.5, 1.0, 2.0, 4.0, 8.0]
  let cdfs = [
    0.192719806883991162, 0.347815161784484018, 0.520520247963580077, 0.725370585889238608,
    0.903219731196197757, 0.987143546660028529,
  ]
  let pdfs = [
    0.641355363665076087, 0.428607087507262139, 0.280832608726755965, 0.147752074692492544,
    0.0494794381241354323, 0.00644612250828355381,
  ]
  let sfs = [
    0.807280193116008838, 0.652184838215515982, 0.479479752036419923, 0.274629414110761392,
    0.0967802688038022425, 0.0128564533399714709,
  ]
  for i in 0..<6 {
    @test.assert_eq(
      true,
      _gexp_close(@stats.generalized_exponential_cdf(xs[i], 0.7, 0.5), cdfs[i]),
    )
    @test.assert_eq(
      true,
      _gexp_close(@stats.generalized_exponential_pdf(xs[i], 0.7, 0.5), pdfs[i]),
    )
    @test.assert_eq(
      true,
      _gexp_close(@stats.generalized_exponential_sf(xs[i], 0.7, 0.5), sfs[i]),
    )
  }
}

///|
test "generalized exponential ppf and isf golden values" {
  let qs = [0.05, 0.25, 0.5, 0.75, 0.95]
  let ppf1 = [
    0.299265912784025239, 0.711779945259732565, 1.18186009820206798, 1.84931232592521378,
    3.24727258320141574,
  ]
  let isf1 = [
    3.24727258320141574, 1.84931232592521378, 1.18186009820206798, 0.711779945259732565,
    0.299265912784025239,
  ]
  let ppf2 = [
    0.0278894697993813305, 0.297025977847672258, 0.928833958660579092, 2.17536791064476808,
    5.29986931573752321,
  ]
  let isf2 = [
    5.29986931573752321, 2.17536791064476808, 0.928833958660579092, 0.297025977847672258,
    0.0278894697993813305,
  ]
  for i in 0..<5 {
    @test.assert_eq(
      true,
      _gexp_close(@stats.generalized_exponential_ppf(qs[i], 2.5, 1.2), ppf1[i]),
    )
    @test.assert_eq(
      true,
      _gexp_close(@stats.generalized_exponential_isf(qs[i], 2.5, 1.2), isf1[i]),
    )
    @test.assert_eq(
      true,
      _gexp_close(@stats.generalized_exponential_ppf(qs[i], 0.7, 0.5), ppf2[i]),
    )
    @test.assert_eq(
      true,
      _gexp_close(@stats.generalized_exponential_isf(qs[i], 0.7, 0.5), isf2[i]),
    )
  }
}

///|
test "generalized exponential log entries are logs of the levels" {
  let cases = [(2.5, 1.2), (0.7, 0.5), (1.0, 0.8)]
  for (beta, lambda) in cases {
    for x in [0.05, 0.2, 0.5, 1.0, 2.0, 4.0] {
      @test.assert_eq(
        true,
        _gexp_close(
          @stats.generalized_exponential_logpdf(x, beta, lambda),
          @math.ln(@stats.generalized_exponential_pdf(x, beta, lambda)),
        ),
      )
      @test.assert_eq(
        true,
        _gexp_close(
          @stats.generalized_exponential_logcdf(x, beta, lambda),
          @math.ln(@stats.generalized_exponential_cdf(x, beta, lambda)),
        ),
      )
      @test.assert_eq(
        true,
        _gexp_close(
          @stats.generalized_exponential_logsf(x, beta, lambda),
          @math.ln(@stats.generalized_exponential_sf(x, beta, lambda)),
        ),
      )
    }
  }
}

///|
test "generalized exponential beta=1 reduces to exponential" {
  for lambda in [0.7, 2.0] {
    for x in [0.1, 0.5, 1.0, 2.0, 4.0] {
      @test.assert_eq(
        true,
        _gexp_close(
          @stats.generalized_exponential_pdf(x, 1.0, lambda),
          @stats.exponential_pdf(x, lambda),
        ),
      )
      @test.assert_eq(
        true,
        _gexp_close(
          @stats.generalized_exponential_logpdf(x, 1.0, lambda),
          @stats.exponential_logpdf(x, lambda),
        ),
      )
      @test.assert_eq(
        true,
        _gexp_close(
          @stats.generalized_exponential_cdf(x, 1.0, lambda),
          @stats.exponential_cdf(x, lambda),
        ),
      )
      @test.assert_eq(
        true,
        _gexp_close(
          @stats.generalized_exponential_logcdf(x, 1.0, lambda),
          @stats.exponential_logcdf(x, lambda),
        ),
      )
      @test.assert_eq(
        true,
        _gexp_close(
          @stats.generalized_exponential_sf(x, 1.0, lambda),
          @stats.exponential_sf(x, lambda),
        ),
      )
      @test.assert_eq(
        true,
        _gexp_close(
          @stats.generalized_exponential_logsf(x, 1.0, lambda),
          @stats.exponential_logsf(x, lambda),
        ),
      )
    }
    for q in [0.05, 0.25, 0.5, 0.75, 0.95] {
      @test.assert_eq(
        true,
        _gexp_close(
          @stats.generalized_exponential_ppf(q, 1.0, lambda),
          @stats.exponential_ppf(q, lambda),
        ),
      )
      @test.assert_eq(
        true,
        _gexp_close(
          @stats.generalized_exponential_isf(q, 1.0, lambda),
          @stats.exponential_isf(q, lambda),
        ),
      )
    }
  }
}

///|
test "generalized exponential is a power of the exponential cdf" {
  let cases = [(2.5, 1.2), (0.7, 0.5)]
  for (beta, lambda) in cases {
    for x in [0.1, 0.5, 1.0, 2.0, 4.0] {
      @test.assert_eq(
        true,
        _gexp_close(
          @stats.generalized_exponential_cdf(x, beta, lambda),
          @maths.pow(@stats.exponential_cdf(x, lambda), beta),
        ),
      )
    }
    for q in [0.05, 0.25, 0.5, 0.75, 0.95] {
      @test.assert_eq(
        true,
        _gexp_close(
          @stats.generalized_exponential_ppf(q, beta, lambda),
          @stats.exponential_ppf(@maths.pow(q, 1.0 / beta), lambda),
        ),
      )
      @test.assert_eq(
        true,
        _gexp_close(
          @stats.generalized_exponential_isf(q, beta, lambda),
          @stats.exponential_isf(1.0 - @maths.pow(1.0 - q, 1.0 / beta), lambda),
        ),
      )
    }
  }
}

///|
test "generalized exponential round-trip and mass conservation" {
  let cases = [(2.5, 1.2), (0.7, 0.5), (1.0, 0.8)]
  for (beta, lambda) in cases {
    for x in [0.1, 0.5, 1.0, 2.0, 4.0] {
      @test.assert_eq(
        true,
        _gexp_close(
          @stats.generalized_exponential_cdf(x, beta, lambda) +
          @stats.generalized_exponential_sf(x, beta, lambda),
          1.0,
        ),
      )
    }
    for q in [0.05, 0.25, 0.5, 0.75, 0.95] {
      @test.assert_eq(
        true,
        _gexp_close(
          @stats.generalized_exponential_cdf(
            @stats.generalized_exponential_ppf(q, beta, lambda),
            beta,
            lambda,
          ),
          q,
        ),
      )
      @test.assert_eq(
        true,
        _gexp_close(
          @stats.generalized_exponential_sf(
            @stats.generalized_exponential_isf(q, beta, lambda),
            beta,
            lambda,
          ),
          q,
        ),
      )
      @test.assert_eq(
        true,
        _gexp_close(
          @stats.generalized_exponential_isf(q, beta, lambda),
          @stats.generalized_exponential_ppf(1.0 - q, beta, lambda),
        ),
      )
      @test.assert_eq(
        true,
        _gexp_close(
          @stats.generalized_exponential_cdf(
            @stats.generalized_exponential_isf(q, beta, lambda),
            beta,
            lambda,
          ),
          1.0 - q,
        ),
      )
    }
  }
}

///|
test "generalized exponential boundary and monotonicity" {
  for x in [0.0, -0.5] {
    @test.assert_eq(@stats.generalized_exponential_cdf(x, 2.0, 1.0), 0.0)
    @test.assert_eq(@stats.generalized_exponential_sf(x, 2.0, 1.0), 1.0)
    @test.assert_eq(@stats.generalized_exponential_pdf(x, 2.0, 1.0), 0.0)
    @test.assert_eq(
      @stats.generalized_exponential_logcdf(x, 2.0, 1.0),
      -1.0 / 0.0,
    )
    @test.assert_eq(@stats.generalized_exponential_logsf(x, 2.0, 1.0), 0.0)
    @test.assert_eq(
      @stats.generalized_exponential_logpdf(x, 2.0, 1.0),
      -1.0 / 0.0,
    )
  }
  @test.assert_eq(@stats.generalized_exponential_ppf(0.0, 2.0, 1.0), 0.0)
  @test.assert_eq(@stats.generalized_exponential_ppf(1.0, 2.0, 1.0), 1.0 / 0.0)
  @test.assert_eq(@stats.generalized_exponential_isf(0.0, 2.0, 1.0), 1.0 / 0.0)
  @test.assert_eq(@stats.generalized_exponential_isf(1.0, 2.0, 1.0), 0.0)
  // 单调性。
  let mut prev = @stats.generalized_exponential_cdf(0.05, 0.7, 0.5)
  let mut prevq = @stats.generalized_exponential_ppf(0.05, 0.7, 0.5)
  for i in 1..<=18 {
    let cur = @stats.generalized_exponential_cdf(
      0.05 + 0.25 * i.to_double(),
      0.7,
      0.5,
    )
    @test.assert_eq(cur >= prev, true)
    prev = cur
    let q = 0.05 + 0.05 * i.to_double()
    let curq = @stats.generalized_exponential_ppf(q, 0.7, 0.5)
    @test.assert_eq(curq >= prevq, true)
    prevq = curq
  }
}

///|
test "generalized exponential rejections" {
  for b in [0.0, -1.0, -0.5] {
    let mut raised = false
    try @stats.generalized_exponential_pdf(1.0, b, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_exponential_logpdf(1.0, b, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_exponential_cdf(1.0, b, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_exponential_logcdf(1.0, b, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_exponential_sf(1.0, b, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_exponential_logsf(1.0, b, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_exponential_ppf(0.5, b, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_exponential_isf(0.5, b, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
  }
  for l in [0.0, -1.0, -0.5] {
    let mut raised = false
    try @stats.generalized_exponential_pdf(1.0, 1.0, l) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_exponential_logpdf(1.0, 1.0, l) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_exponential_cdf(1.0, 1.0, l) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_exponential_logcdf(1.0, 1.0, l) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_exponential_sf(1.0, 1.0, l) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_exponential_logsf(1.0, 1.0, l) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_exponential_ppf(0.5, 1.0, l) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_exponential_isf(0.5, 1.0, l) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
  }
  // 端点也在参数校验之后。
  let mut raised = false
  try @stats.generalized_exponential_ppf(0.0, 0.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.generalized_exponential_isf(1.0, 1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  // q 越界拒收。
  for q in [-0.1, 1.5] {
    raised = false
    try @stats.generalized_exponential_ppf(q, 1.0, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.generalized_exponential_isf(q, 1.0, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
  }
}
