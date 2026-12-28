///|
/// 对数拉普拉斯分布的黄金值（mpmath dps=60）与 Laplace 对数坐标互校。

///|
fn _ll_close(got : Double, gold : Double) -> Bool {
  (got - gold).abs() <= 1.0e-11 * (1.0 + gold.abs())
}

///|
test "log laplace mu=0 b=1 golden values" {
  let xs = [0.2, 0.5, 1.0, 2.0, 5.0]
  let cdfs = [0.1, 0.25, 0.5, 0.75, 0.9]
  let pdfs = [0.5, 0.5, 0.5, 0.125, 0.02]
  let sfs = [0.9, 0.75, 0.5, 0.25, 0.1]
  for i in 0..<5 {
    @test.assert_eq(
      true,
      _ll_close(@stats.log_laplace_cdf(xs[i], 0.0, 1.0), cdfs[i]),
    )
    @test.assert_eq(
      true,
      _ll_close(@stats.log_laplace_pdf(xs[i], 0.0, 1.0), pdfs[i]),
    )
    @test.assert_eq(
      true,
      _ll_close(@stats.log_laplace_sf(xs[i], 0.0, 1.0), sfs[i]),
    )
  }
}

///|
test "log laplace mu=0.3 b=1.5 golden values" {
  let xs = [0.2, 0.5, 1.0, 2.0, 5.0]
  let cdfs = [
    0.140000989456784708, 0.257884027499807766, 0.409365376538990929, 0.61528223864858624,
    0.79114306623415348,
  ]
  let pdfs = [
    0.466669964855949025, 0.343845369999743687, 0.272910251025993953, 0.128239253783804587,
    0.027847591168779536,
  ]
  let sfs = [
    0.859999010543215292, 0.742115972500192234, 0.590634623461009071, 0.38471776135141376,
    0.20885693376584652,
  ]
  for i in 0..<5 {
    @test.assert_eq(
      true,
      _ll_close(@stats.log_laplace_cdf(xs[i], 0.3, 1.5), cdfs[i]),
    )
    @test.assert_eq(
      true,
      _ll_close(@stats.log_laplace_pdf(xs[i], 0.3, 1.5), pdfs[i]),
    )
    @test.assert_eq(
      true,
      _ll_close(@stats.log_laplace_sf(xs[i], 0.3, 1.5), sfs[i]),
    )
  }
}

///|
test "log laplace mu=-0.4 b=0.5 golden values" {
  let xs = [0.2, 0.5, 1.0, 2.0, 5.0]
  let cdfs = [
    0.0445108185698493521, 0.278192616061558451, 0.775335517941389204, 0.943833879485347301,
    0.991013420717655568,
  ]
  let pdfs = [
    0.445108185698493521, 1.1127704642462338, 0.449328964117221591, 0.0561661205146526989,
    0.00359463171293777273,
  ]
  let sfs = [
    0.955489181430150648, 0.721807383938441549, 0.224664482058610796, 0.0561661205146526989,
    0.00898657928234443183,
  ]
  for i in 0..<5 {
    @test.assert_eq(
      true,
      _ll_close(@stats.log_laplace_cdf(xs[i], -0.4, 0.5), cdfs[i]),
    )
    @test.assert_eq(
      true,
      _ll_close(@stats.log_laplace_pdf(xs[i], -0.4, 0.5), pdfs[i]),
    )
    @test.assert_eq(
      true,
      _ll_close(@stats.log_laplace_sf(xs[i], -0.4, 0.5), sfs[i]),
    )
  }
}

///|
test "log laplace ppf and isf golden values" {
  let qs = [0.05, 0.25, 0.5, 0.75, 0.95]
  let ppf01 = [0.1, 0.5, 1.0, 2.0, 10.0]
  let isf01 = [10.0, 2.0, 1.0, 0.5, 0.1]
  let ppf2 = [
    0.0426862835157912169, 0.477247158240689393, 1.3498588075760031, 3.81797726592551515,
    42.6862835157912169,
  ]
  let isf2 = [
    42.6862835157912169, 3.81797726592551515, 1.3498588075760031, 0.477247158240689393,
    0.0426862835157912169,
  ]
  let ppf3 = [
    0.211973810674154177, 0.473987850117079262, 0.670320046035639301, 0.947975700234158525,
    2.11973810674154177,
  ]
  let isf3 = [
    2.11973810674154177, 0.947975700234158525, 0.670320046035639301, 0.473987850117079262,
    0.211973810674154177,
  ]
  for i in 0..<5 {
    @test.assert_eq(
      true,
      _ll_close(@stats.log_laplace_ppf(qs[i], 0.0, 1.0), ppf01[i]),
    )
    @test.assert_eq(
      true,
      _ll_close(@stats.log_laplace_isf(qs[i], 0.0, 1.0), isf01[i]),
    )
    @test.assert_eq(
      true,
      _ll_close(@stats.log_laplace_ppf(qs[i], 0.3, 1.5), ppf2[i]),
    )
    @test.assert_eq(
      true,
      _ll_close(@stats.log_laplace_isf(qs[i], 0.3, 1.5), isf2[i]),
    )
    @test.assert_eq(
      true,
      _ll_close(@stats.log_laplace_ppf(qs[i], -0.4, 0.5), ppf3[i]),
    )
    @test.assert_eq(
      true,
      _ll_close(@stats.log_laplace_isf(qs[i], -0.4, 0.5), isf3[i]),
    )
  }
  // b = 2 时与单参数 Log-Laplace(c = 1 / b = 0.5) 的闭式同源：cdf = x^c / 2 (x<=1)。
  for x in [0.1, 0.25, 0.5, 0.8] {
    @test.assert_eq(
      true,
      _ll_close(@stats.log_laplace_cdf(x, 0.0, 2.0), 0.5 * @maths.sqrt(x)),
    )
    @test.assert_eq(
      true,
      _ll_close(@stats.log_laplace_sf(x, 0.0, 2.0), 1.0 - 0.5 * @maths.sqrt(x)),
    )
  }
}

///|
test "log laplace matches laplace under log coordinate" {
  let cases = [(0.0, 1.0), (0.3, 1.5), (-0.4, 0.5)]
  for (mu, b) in cases {
    for x in [0.2, 0.5, 1.0, 2.0, 5.0] {
      let y = @math.ln(x)
      @test.assert_eq(
        true,
        _ll_close(
          @stats.log_laplace_cdf(x, mu, b),
          @stats.laplace_cdf(y, mu, b),
        ),
      )
      @test.assert_eq(
        true,
        _ll_close(@stats.log_laplace_sf(x, mu, b), @stats.laplace_sf(y, mu, b)),
      )
      @test.assert_eq(
        true,
        _ll_close(
          @stats.log_laplace_logcdf(x, mu, b),
          @stats.laplace_logcdf(y, mu, b),
        ),
      )
      @test.assert_eq(
        true,
        _ll_close(
          @stats.log_laplace_logsf(x, mu, b),
          @stats.laplace_logsf(y, mu, b),
        ),
      )
      @test.assert_eq(
        true,
        _ll_close(
          @stats.log_laplace_pdf(x, mu, b),
          @stats.laplace_pdf(y, mu, b) / x,
        ),
      )
      @test.assert_eq(
        true,
        _ll_close(
          @stats.log_laplace_logpdf(x, mu, b),
          @stats.laplace_logpdf(y, mu, b) - y,
        ),
      )
    }
  }
}

///|
test "log laplace log entries are logs of the levels" {
  let cases = [(0.0, 1.0), (0.3, 1.5), (-0.4, 0.5)]
  for (mu, b) in cases {
    for x in [0.1, 0.2, 0.5, 1.0, 2.0, 5.0] {
      @test.assert_eq(
        true,
        _ll_close(
          @stats.log_laplace_logpdf(x, mu, b),
          @math.ln(@stats.log_laplace_pdf(x, mu, b)),
        ),
      )
      @test.assert_eq(
        true,
        _ll_close(
          @stats.log_laplace_logcdf(x, mu, b),
          @math.ln(@stats.log_laplace_cdf(x, mu, b)),
        ),
      )
      @test.assert_eq(
        true,
        _ll_close(
          @stats.log_laplace_logsf(x, mu, b),
          @math.ln(@stats.log_laplace_sf(x, mu, b)),
        ),
      )
    }
  }
}

///|
test "log laplace tails conserve mass and round-trip" {
  let cases = [(0.0, 1.0), (0.3, 1.5), (-0.4, 0.5)]
  for (mu, b) in cases {
    for x in [0.1, 0.2, 0.5, 1.0, 2.0, 5.0, 20.0] {
      @test.assert_eq(
        true,
        _ll_close(
          @stats.log_laplace_cdf(x, mu, b) + @stats.log_laplace_sf(x, mu, b),
          1.0,
        ),
      )
    }
    for q in [0.05, 0.25, 0.5, 0.75, 0.95] {
      @test.assert_eq(
        true,
        _ll_close(
          @stats.log_laplace_cdf(@stats.log_laplace_ppf(q, mu, b), mu, b),
          q,
        ),
      )
      @test.assert_eq(
        true,
        _ll_close(
          @stats.log_laplace_sf(@stats.log_laplace_isf(q, mu, b), mu, b),
          q,
        ),
      )
      @test.assert_eq(
        true,
        _ll_close(
          @stats.log_laplace_isf(q, mu, b),
          @stats.log_laplace_ppf(1.0 - q, mu, b),
        ),
      )
      @test.assert_eq(
        true,
        _ll_close(
          @stats.log_laplace_cdf(@stats.log_laplace_isf(q, mu, b), mu, b),
          1.0 - q,
        ),
      )
    }
  }
}

///|
test "log laplace support boundary endpoints and rejections" {
  for x in [-0.5, 0.0] {
    @test.assert_eq(@stats.log_laplace_cdf(x, 0.0, 1.0), 0.0)
    @test.assert_eq(@stats.log_laplace_sf(x, 0.0, 1.0), 1.0)
    @test.assert_eq(@stats.log_laplace_logcdf(x, 0.0, 1.0), -1.0 / 0.0)
    @test.assert_eq(@stats.log_laplace_logsf(x, 0.0, 1.0), 0.0)
    @test.assert_eq(@stats.log_laplace_pdf(x, 0.0, 1.0), 0.0)
    @test.assert_eq(@stats.log_laplace_logpdf(x, 0.0, 1.0), -1.0 / 0.0)
  }
  @test.assert_eq(@stats.log_laplace_ppf(0.0, 0.0, 1.0), 0.0)
  @test.assert_eq(@stats.log_laplace_ppf(1.0, 0.0, 1.0), 1.0 / 0.0)
  @test.assert_eq(@stats.log_laplace_isf(0.0, 0.0, 1.0), 1.0 / 0.0)
  @test.assert_eq(@stats.log_laplace_isf(1.0, 0.0, 1.0), 0.0)
  // b <= 0 在八个入口（含端点）都被拒收。
  for b in [0.0, -1.0, -0.5] {
    let mut raised = false
    try @stats.log_laplace_pdf(1.0, 0.0, b) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.log_laplace_logpdf(1.0, 0.0, b) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.log_laplace_cdf(1.0, 0.0, b) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.log_laplace_logcdf(1.0, 0.0, b) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.log_laplace_sf(1.0, 0.0, b) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.log_laplace_logsf(1.0, 0.0, b) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.log_laplace_ppf(0.5, 0.0, b) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.log_laplace_isf(0.5, 0.0, b) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
  }
  let mut raised = false
  try @stats.log_laplace_ppf(0.0, 0.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.log_laplace_isf(1.0, 0.0, -1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  for q in [-0.1, 1.5] {
    raised = false
    try @stats.log_laplace_ppf(q, 0.0, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.log_laplace_isf(q, 0.0, 1.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
  }
}
