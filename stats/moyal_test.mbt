///|
/// Moyal 分布的黄金值（mpmath dps=60）与对称性、尾端互校。

///|
fn _moyal_close(got : Double, gold : Double) -> Bool {
  (got - gold).abs() <= 1.0e-11 * (1.0 + gold.abs())
}

///|
test "moyal standard golden values" {
  let xs = [-1.0, 0.0, 1.0, 2.0, 4.0]
  let cdfs = [
    0.0992047504111146998, 0.317310507862914103, 0.544162429362303047, 0.712963130479188277,
    0.892346789695768998,
  ]
  let pdfs = [
    0.168962336906997288, 0.24197072451914335, 0.201316244064887929, 0.13716013394564377,
    0.0534987840888831992,
  ]
  let sfs = [
    0.9007952495888853, 0.682689492137085897, 0.455837570637696953, 0.287036869520811723,
    0.107653210304231002,
  ]
  for i in 0..<5 {
    @test.assert_eq(
      true,
      _moyal_close(@stats.moyal_cdf(xs[i], 0.0, 1.0), cdfs[i]),
    )
    @test.assert_eq(
      true,
      _moyal_close(@stats.moyal_pdf(xs[i], 0.0, 1.0), pdfs[i]),
    )
    @test.assert_eq(
      true,
      _moyal_close(@stats.moyal_sf(xs[i], 0.0, 1.0), sfs[i]),
    )
  }
}

///|
test "moyal shifted scaled golden values" {
  let xs = [-2.0, 0.0, 1.5, 4.0, 8.0]
  let cdfs = [
    0.0164455144142588584, 0.145671638318133405, 0.317310507862914103, 0.592469094226871779,
    0.843896657063688927,
  ]
  let pdfs = [
    0.0269334289564169723, 0.100702392377115134, 0.120985362259571675, 0.0925192903210474708,
    0.0385240399726402558,
  ]
  let sfs = [
    0.983554485585741142, 0.854328361681866595, 0.682689492137085897, 0.407530905773128221,
    0.156103342936311073,
  ]
  for i in 0..<5 {
    @test.assert_eq(
      true,
      _moyal_close(@stats.moyal_cdf(xs[i], 1.5, 2.0), cdfs[i]),
    )
    @test.assert_eq(
      true,
      _moyal_close(@stats.moyal_pdf(xs[i], 1.5, 2.0), pdfs[i]),
    )
    @test.assert_eq(
      true,
      _moyal_close(@stats.moyal_sf(xs[i], 1.5, 2.0), sfs[i]),
    )
  }
}

///|
test "moyal standard ppf and isf golden values" {
  let qs = [0.05, 0.25, 0.5, 0.75, 0.95]
  let ppfs = [
    -1.34585219567786592, -0.280131410514316894, 0.787597599201782183, 2.28739067241094137,
    5.53857147203617652,
  ]
  let isfs = [
    5.53857147203617652, 2.28739067241094137, 0.787597599201782183, -0.280131410514316894,
    -1.34585219567786592,
  ]
  for i in 0..<5 {
    @test.assert_eq(
      true,
      _moyal_close(@stats.moyal_ppf(qs[i], 0.0, 1.0), ppfs[i]),
    )
    @test.assert_eq(
      true,
      _moyal_close(@stats.moyal_isf(qs[i], 0.0, 1.0), isfs[i]),
    )
  }
}

///|
test "moyal shifted scaled ppf and isf golden values" {
  let qs = [0.05, 0.25, 0.5, 0.75, 0.95]
  let ppfs = [
    -1.19170439135573185, 0.939737178971366212, 3.07519519840356437, 6.07478134482188274,
    12.577142944072353,
  ]
  let isfs = [
    12.577142944072353, 6.07478134482188274, 3.07519519840356437, 0.939737178971366212,
    -1.19170439135573185,
  ]
  for i in 0..<5 {
    @test.assert_eq(
      true,
      _moyal_close(@stats.moyal_ppf(qs[i], 1.5, 2.0), ppfs[i]),
    )
    @test.assert_eq(
      true,
      _moyal_close(@stats.moyal_isf(qs[i], 1.5, 2.0), isfs[i]),
    )
  }
}

///|
test "moyal log entries are logs of the levels" {
  let cases = [(0.0, 1.0), (1.5, 2.0)]
  for (mu, sigma) in cases {
    for x in [-2.0, -0.5, 0.0, 0.5, 1.5, 4.0] {
      @test.assert_eq(
        true,
        _moyal_close(
          @stats.moyal_logpdf(x, mu, sigma),
          @math.ln(@stats.moyal_pdf(x, mu, sigma)),
        ),
      )
      @test.assert_eq(
        true,
        _moyal_close(
          @stats.moyal_logcdf(x, mu, sigma),
          @math.ln(@stats.moyal_cdf(x, mu, sigma)),
        ),
      )
      @test.assert_eq(
        true,
        _moyal_close(
          @stats.moyal_logsf(x, mu, sigma),
          @math.ln(@stats.moyal_sf(x, mu, sigma)),
        ),
      )
    }
  }
  // 右尾远处：t 很小，erf 走小参数段，logsf 仍为有限负值。
  let ls = @stats.moyal_logsf(100.0, 0.0, 1.0)
  @test.assert_eq(ls < -45.0 && ls > -55.0, true)
  @test.assert_eq(@stats.moyal_sf(100.0, 0.0, 1.0) > 0.0, true)
  @test.assert_eq(@stats.moyal_cdf(100.0, 0.0, 1.0), 1.0)
}

///|
test "moyal symmetry and round-trip" {
  // 位置点：F(mu) = erfc(1/sqrt(2)) = 2 Phi(-1)。
  @test.assert_eq(
    true,
    _moyal_close(@stats.moyal_cdf(0.0, 0.0, 1.0), 0.317310507862914103),
  )
  @test.assert_eq(
    true,
    _moyal_close(@stats.moyal_cdf(1.0, 1.0, 1.0), 0.317310507862914103),
  )
  let cases = [(0.0, 1.0), (1.5, 2.0)]
  for (mu, sigma) in cases {
    for x in [-3.0, -1.0, 0.0, 1.0, 3.0] {
      @test.assert_eq(
        true,
        _moyal_close(
          @stats.moyal_cdf(x, mu, sigma) + @stats.moyal_sf(x, mu, sigma),
          1.0,
        ),
      )
    }
    for q in [0.05, 0.25, 0.5, 0.75, 0.95] {
      @test.assert_eq(
        true,
        _moyal_close(
          @stats.moyal_cdf(@stats.moyal_ppf(q, mu, sigma), mu, sigma),
          q,
        ),
      )
      @test.assert_eq(
        true,
        _moyal_close(
          @stats.moyal_sf(@stats.moyal_isf(q, mu, sigma), mu, sigma),
          q,
        ),
      )
      @test.assert_eq(
        true,
        _moyal_close(
          @stats.moyal_isf(q, mu, sigma),
          @stats.moyal_ppf(1.0 - q, mu, sigma),
        ),
      )
      @test.assert_eq(
        true,
        _moyal_close(
          @stats.moyal_cdf(@stats.moyal_isf(q, mu, sigma), mu, sigma),
          1.0 - q,
        ),
      )
    }
  }
}

///|
test "moyal boundaries and monotonicity" {
  @test.assert_eq(@stats.moyal_ppf(0.0, 0.0, 1.0), -1.0 / 0.0)
  @test.assert_eq(@stats.moyal_ppf(1.0, 0.0, 1.0), 1.0 / 0.0)
  @test.assert_eq(@stats.moyal_isf(0.0, 0.0, 1.0), 1.0 / 0.0)
  @test.assert_eq(@stats.moyal_isf(1.0, 0.0, 1.0), -1.0 / 0.0)
  // 左尾远处：cdf 下溢为 0，sf 舍入到 1，logcdf 走 gaussian_logsf 的 -inf。
  @test.assert_eq(@stats.moyal_cdf(-10.0, 0.0, 1.0), 0.0)
  @test.assert_eq(@stats.moyal_sf(-10.0, 0.0, 1.0), 1.0)
  @test.assert_eq(@stats.moyal_logcdf(-10.0, 0.0, 1.0), -1.0 / 0.0)
  @test.assert_eq(@stats.moyal_logsf(-10.0, 0.0, 1.0), 0.0)
  // 分布函数与分位函数单调。
  let mut prev = @stats.moyal_cdf(-4.0, 0.0, 1.0)
  let mut prevq = @stats.moyal_ppf(0.05, 0.0, 1.0)
  for i in 1..<=18 {
    let cur = @stats.moyal_cdf(-4.0 + 0.5 * i.to_double(), 0.0, 1.0)
    @test.assert_eq(cur >= prev, true)
    prev = cur
    let q = 0.05 + 0.05 * i.to_double()
    let curq = @stats.moyal_ppf(q, 0.0, 1.0)
    @test.assert_eq(curq >= prevq, true)
    prevq = curq
  }
}

///|
test "moyal rejections" {
  let bad_sigmas = [0.0, -1.0, -0.5]
  for s in bad_sigmas {
    let mut raised = false
    try @stats.moyal_pdf(0.0, 0.0, s) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.moyal_logpdf(0.0, 0.0, s) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.moyal_cdf(0.0, 0.0, s) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.moyal_logcdf(0.0, 0.0, s) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.moyal_sf(0.0, 0.0, s) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.moyal_logsf(0.0, 0.0, s) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.moyal_ppf(0.5, 0.0, s) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.moyal_isf(0.5, 0.0, s) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
  }
  // 端点也在参数校验之后。
  let mut raised = false
  try @stats.moyal_ppf(0.0, 0.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.moyal_isf(1.0, 0.0, -1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  // q 越界拒收。
  for q in [-0.1, 1.5] {
    raised = false
    try @stats.moyal_ppf(q, 0.0, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.moyal_isf(q, 0.0, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
  }
}
