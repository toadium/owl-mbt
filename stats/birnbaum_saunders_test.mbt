///|
/// Birnbaum–Saunders 分布的黄金值（mpmath dps=60）与正态变量互校。

///|
fn _bs_close(got : Double, gold : Double) -> Bool {
  (got - gold).abs() <= 1.0e-11 * (1.0 + gold.abs())
}

///|
test "birnbaum saunders alpha=0.5 beta=2 golden values" {
  let xs = [0.5, 1.0, 2.0, 4.0, 8.0]
  let cdfs = [
    0.00134989803163009453, 0.0786496035251425653, 0.5, 0.921350396474857435, 0.998650101968369905,
  ]
  let pdfs = [
    0.0221592420596900359, 0.311330623065446028, 0.398942280401432678, 0.0778326557663615069,
    0.00138495262873062724,
  ]
  let sfs = [
    0.998650101968369905, 0.921350396474857435, 0.5, 0.0786496035251425653, 0.00134989803163009453,
  ]
  for i in 0..<5 {
    @test.assert_eq(
      true,
      _bs_close(@stats.birnbaum_saunders_cdf(xs[i], 0.5, 2.0), cdfs[i]),
    )
    @test.assert_eq(
      true,
      _bs_close(@stats.birnbaum_saunders_pdf(xs[i], 0.5, 2.0), pdfs[i]),
    )
    @test.assert_eq(
      true,
      _bs_close(@stats.birnbaum_saunders_sf(xs[i], 0.5, 2.0), sfs[i]),
    )
  }
}

///|
test "birnbaum saunders alpha=1 beta=1 golden values" {
  let xs = [0.25, 0.5, 1.0, 2.0, 4.0]
  let cdfs = [
    0.066807201268858066, 0.239750061093476731, 0.5, 0.760249938906523269, 0.933192798731141934,
  ]
  let pdfs = [
    0.647587978329458638, 0.659086934201583596, 0.398942280401432678, 0.164771733550395899,
    0.0404742486455911649,
  ]
  let sfs = [
    0.933192798731141934, 0.760249938906523269, 0.5, 0.239750061093476731, 0.066807201268858066,
  ]
  for i in 0..<5 {
    @test.assert_eq(
      true,
      _bs_close(@stats.birnbaum_saunders_cdf(xs[i], 1.0, 1.0), cdfs[i]),
    )
    @test.assert_eq(
      true,
      _bs_close(@stats.birnbaum_saunders_pdf(xs[i], 1.0, 1.0), pdfs[i]),
    )
    @test.assert_eq(
      true,
      _bs_close(@stats.birnbaum_saunders_sf(xs[i], 1.0, 1.0), sfs[i]),
    )
  }
}

///|
test "birnbaum saunders alpha=1.5 beta=0.5 golden values" {
  let xs = [0.1, 0.25, 0.5, 1.0, 2.0]
  let cdfs = [
    0.116518991136952692, 0.318675944116968533, 0.5, 0.681324055883031467, 0.841344746068542949,
  ]
  let pdfs = [
    1.75236038930944654, 1.00971804299131607, 0.531923040535243571, 0.252429510747829017,
    0.100821135216309729,
  ]
  let sfs = [
    0.883481008863047308, 0.681324055883031467, 0.5, 0.318675944116968533, 0.158655253931457051,
  ]
  for i in 0..<5 {
    @test.assert_eq(
      true,
      _bs_close(@stats.birnbaum_saunders_cdf(xs[i], 1.5, 0.5), cdfs[i]),
    )
    @test.assert_eq(
      true,
      _bs_close(@stats.birnbaum_saunders_pdf(xs[i], 1.5, 0.5), pdfs[i]),
    )
    @test.assert_eq(
      true,
      _bs_close(@stats.birnbaum_saunders_sf(xs[i], 1.5, 0.5), sfs[i]),
    )
  }
}

///|
test "birnbaum saunders ppf and isf golden values" {
  let qs = [0.05, 0.25, 0.5, 0.75, 0.95]
  let ppf1 = [
    0.897891756007518987, 1.4297225050470367, 2.0, 2.79774570651274968, 4.4548799710401883,
  ]
  let isf1 = [
    4.4548799710401883, 2.79774570651274968, 2.0, 1.4297225050470367, 0.897891756007518987,
  ]
  let ppf2 = [
    0.223092220738119107, 0.515654886038424361, 1.0, 1.93928153708114839, 4.48245123335729546,
  ]
  let isf2 = [
    4.48245123335729546, 1.93928153708114839, 1.0, 0.515654886038424361, 0.223092220738119107,
  ]
  let ppf3 = [
    0.0627992840904317069, 0.188991306350325981, 0.5, 1.32281216965919336, 3.98093710176690968,
  ]
  let isf3 = [
    3.98093710176690968, 1.32281216965919336, 0.5, 0.188991306350325981, 0.0627992840904317069,
  ]
  for i in 0..<5 {
    @test.assert_eq(
      true,
      _bs_close(@stats.birnbaum_saunders_ppf(qs[i], 0.5, 2.0), ppf1[i]),
    )
    @test.assert_eq(
      true,
      _bs_close(@stats.birnbaum_saunders_isf(qs[i], 0.5, 2.0), isf1[i]),
    )
    @test.assert_eq(
      true,
      _bs_close(@stats.birnbaum_saunders_ppf(qs[i], 1.0, 1.0), ppf2[i]),
    )
    @test.assert_eq(
      true,
      _bs_close(@stats.birnbaum_saunders_isf(qs[i], 1.0, 1.0), isf2[i]),
    )
    @test.assert_eq(
      true,
      _bs_close(@stats.birnbaum_saunders_ppf(qs[i], 1.5, 0.5), ppf3[i]),
    )
    @test.assert_eq(
      true,
      _bs_close(@stats.birnbaum_saunders_isf(qs[i], 1.5, 0.5), isf3[i]),
    )
  }
}

///|
test "birnbaum saunders log entries are logs of the levels" {
  let cases = [(0.5, 2.0), (1.0, 1.0), (1.5, 0.5)]
  for (alpha, beta) in cases {
    for x in [0.2, 0.5, 1.0, 2.0, 5.0] {
      @test.assert_eq(
        true,
        _bs_close(
          @stats.birnbaum_saunders_logpdf(x, alpha, beta),
          @math.ln(@stats.birnbaum_saunders_pdf(x, alpha, beta)),
        ),
      )
      @test.assert_eq(
        true,
        _bs_close(
          @stats.birnbaum_saunders_logcdf(x, alpha, beta),
          @math.ln(@stats.birnbaum_saunders_cdf(x, alpha, beta)),
        ),
      )
      @test.assert_eq(
        true,
        _bs_close(
          @stats.birnbaum_saunders_logsf(x, alpha, beta),
          @math.ln(@stats.birnbaum_saunders_sf(x, alpha, beta)),
        ),
      )
    }
  }
}

///|
test "birnbaum saunders tails conserve mass and round-trip" {
  let cases = [(0.5, 2.0), (1.0, 1.0), (1.5, 0.5)]
  for (alpha, beta) in cases {
    // 中位数参数：F(beta) = 1/2。
    @test.assert_eq(
      true,
      _bs_close(@stats.birnbaum_saunders_cdf(beta, alpha, beta), 0.5),
    )
    for x in [0.2, 0.5, 1.0, 2.0, 5.0] {
      @test.assert_eq(
        true,
        _bs_close(
          @stats.birnbaum_saunders_cdf(x, alpha, beta) +
          @stats.birnbaum_saunders_sf(x, alpha, beta),
          1.0,
        ),
      )
    }
    for q in [0.05, 0.25, 0.5, 0.75, 0.95] {
      @test.assert_eq(
        true,
        _bs_close(
          @stats.birnbaum_saunders_cdf(
            @stats.birnbaum_saunders_ppf(q, alpha, beta),
            alpha,
            beta,
          ),
          q,
        ),
      )
      @test.assert_eq(
        true,
        _bs_close(
          @stats.birnbaum_saunders_sf(
            @stats.birnbaum_saunders_isf(q, alpha, beta),
            alpha,
            beta,
          ),
          q,
        ),
      )
      @test.assert_eq(
        true,
        _bs_close(
          @stats.birnbaum_saunders_isf(q, alpha, beta),
          @stats.birnbaum_saunders_ppf(1.0 - q, alpha, beta),
        ),
      )
      @test.assert_eq(
        true,
        _bs_close(
          @stats.birnbaum_saunders_cdf(
            @stats.birnbaum_saunders_isf(q, alpha, beta),
            alpha,
            beta,
          ),
          1.0 - q,
        ),
      )
    }
  }
}

///|
test "birnbaum saunders support boundary and endpoints" {
  // 支撑端点与外部。
  @test.assert_eq(@stats.birnbaum_saunders_cdf(0.0, 1.0, 1.0), 0.0)
  @test.assert_eq(@stats.birnbaum_saunders_cdf(-0.5, 1.0, 1.0), 0.0)
  @test.assert_eq(@stats.birnbaum_saunders_sf(0.0, 1.0, 1.0), 1.0)
  @test.assert_eq(@stats.birnbaum_saunders_sf(-0.5, 1.0, 1.0), 1.0)
  @test.assert_eq(@stats.birnbaum_saunders_pdf(-0.5, 1.0, 1.0), 0.0)
  @test.assert_eq(@stats.birnbaum_saunders_logcdf(-0.5, 1.0, 1.0), -1.0 / 0.0)
  @test.assert_eq(@stats.birnbaum_saunders_logsf(-0.5, 1.0, 1.0), 0.0)
  @test.assert_eq(@stats.birnbaum_saunders_logpdf(-0.5, 1.0, 1.0), -1.0 / 0.0)
  @test.assert_eq(@stats.birnbaum_saunders_ppf(0.0, 1.0, 1.0), 0.0)
  @test.assert_eq(@stats.birnbaum_saunders_ppf(1.0, 1.0, 1.0), 1.0 / 0.0)
  @test.assert_eq(@stats.birnbaum_saunders_isf(0.0, 1.0, 1.0), 1.0 / 0.0)
  @test.assert_eq(@stats.birnbaum_saunders_isf(1.0, 1.0, 1.0), 0.0)
  // 单调性。
  let mut prev = @stats.birnbaum_saunders_cdf(0.1, 1.0, 1.0)
  for i in 1..<=20 {
    let x = 0.1 + 0.25 * i.to_double()
    let cur = @stats.birnbaum_saunders_cdf(x, 1.0, 1.0)
    @test.assert_eq(cur >= prev, true)
    prev = cur
  }
}

///|
test "birnbaum saunders rejections" {
  let bad_alphas = [0.0, -1.0, -0.5]
  for a in bad_alphas {
    let mut raised = false
    try @stats.birnbaum_saunders_pdf(1.0, a, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.birnbaum_saunders_logpdf(1.0, a, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.birnbaum_saunders_cdf(1.0, a, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.birnbaum_saunders_logcdf(1.0, a, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.birnbaum_saunders_sf(1.0, a, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.birnbaum_saunders_logsf(1.0, a, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.birnbaum_saunders_ppf(0.5, a, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.birnbaum_saunders_isf(0.5, a, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
  }
  let bad_betas = [0.0, -1.0, -0.5]
  for b in bad_betas {
    let mut raised = false
    try @stats.birnbaum_saunders_cdf(1.0, 1.0, b) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.birnbaum_saunders_ppf(0.5, 1.0, b) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
  }
  // 端点也在参数校验之后。
  let mut raised = false
  try @stats.birnbaum_saunders_ppf(0.0, 0.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.birnbaum_saunders_isf(1.0, 1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  // q 越界拒收。
  for q in [-0.1, 1.5] {
    raised = false
    try @stats.birnbaum_saunders_ppf(q, 1.0, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.birnbaum_saunders_isf(q, 1.0, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
  }
}
