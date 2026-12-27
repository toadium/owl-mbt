///|
/// 广义正态分布的黄金值（mpmath dps=60）。

///|
fn _gn_close(got : Double, gold : Double) -> Bool {
  (got - gold).abs() <= 1.0e-11 * (1.0 + gold.abs())
}

///|
test "generalized normal gaussian case beta=2 golden values" {
  @test.assert_eq(
    true,
    _gn_close(
      @stats.generalized_normal_cdf(-1.0, 0.0, 1.0, 2.0),
      0.0786496035251425653,
    ),
  )
  @test.assert_eq(
    true,
    _gn_close(@stats.generalized_normal_cdf(0.0, 0.0, 1.0, 2.0), 0.5),
  )
  @test.assert_eq(
    true,
    _gn_close(
      @stats.generalized_normal_cdf(1.0, 0.0, 1.0, 2.0),
      0.921350396474857435,
    ),
  )
  @test.assert_eq(
    true,
    _gn_close(
      @stats.generalized_normal_pdf(0.0, 0.0, 1.0, 2.0),
      0.564189583547756287,
    ),
  )
  @test.assert_eq(
    true,
    _gn_close(
      @stats.generalized_normal_pdf(1.0, 0.0, 1.0, 2.0),
      0.207553748710297352,
    ),
  )
  @test.assert_eq(
    true,
    _gn_close(
      @stats.generalized_normal_sf(2.0, 0.0, 1.0, 2.0),
      0.00233886749052363292,
    ),
  )
  // beta = 2 退化为 N(0, alpha^2 / 2) = N(0, 0.5)。
  let s = @maths.sqrt(0.5)
  for x in [-2.0, -1.0, 0.0, 1.0, 2.0] {
    @test.assert_eq(
      true,
      _gn_close(
        @stats.generalized_normal_cdf(x, 0.0, 1.0, 2.0),
        @stats.gaussian_cdf(x, 0.0, s),
      ),
    )
    @test.assert_eq(
      true,
      _gn_close(
        @stats.generalized_normal_pdf(x, 0.0, 1.0, 2.0),
        @stats.gaussian_pdf(x, 0.0, s),
      ),
    )
    @test.assert_eq(
      true,
      _gn_close(
        @stats.generalized_normal_sf(x, 0.0, 1.0, 2.0),
        @stats.gaussian_sf(x, 0.0, s),
      ),
    )
  }
}

///|
test "generalized normal laplace case beta=1 golden values" {
  @test.assert_eq(
    true,
    _gn_close(
      @stats.generalized_normal_cdf(-3.0, 1.0, 2.0, 1.0),
      0.0676676416183063459,
    ),
  )
  @test.assert_eq(
    true,
    _gn_close(
      @stats.generalized_normal_cdf(-1.0, 1.0, 2.0, 1.0),
      0.183939720585721161,
    ),
  )
  @test.assert_eq(
    true,
    _gn_close(@stats.generalized_normal_pdf(1.0, 1.0, 2.0, 1.0), 0.25),
  )
  @test.assert_eq(
    true,
    _gn_close(
      @stats.generalized_normal_pdf(5.0, 1.0, 2.0, 1.0),
      0.033833820809153173,
    ),
  )
  @test.assert_eq(
    true,
    _gn_close(
      @stats.generalized_normal_sf(3.0, 1.0, 2.0, 1.0),
      0.183939720585721161,
    ),
  )
  // beta = 1 退化为 Laplace(mu, alpha)。
  for x in [-3.0, 0.0, 3.0] {
    @test.assert_eq(
      true,
      _gn_close(
        @stats.generalized_normal_cdf(x, 1.0, 2.0, 1.0),
        @stats.laplace_cdf(x, 1.0, 2.0),
      ),
    )
    @test.assert_eq(
      true,
      _gn_close(
        @stats.generalized_normal_pdf(x, 1.0, 2.0, 1.0),
        @stats.laplace_pdf(x, 1.0, 2.0),
      ),
    )
  }
}

///|
test "generalized normal beta=3 golden values" {
  @test.assert_eq(
    true,
    _gn_close(
      @stats.generalized_normal_cdf(-3.0, 0.0, 1.5, 3.0),
      0.0000145564792002978598,
    ),
  )
  @test.assert_eq(
    true,
    _gn_close(
      @stats.generalized_normal_cdf(-1.5, 0.0, 1.5, 3.0),
      0.0478557057145592856,
    ),
  )
  @test.assert_eq(
    true,
    _gn_close(
      @stats.generalized_normal_pdf(1.5, 0.0, 1.5, 3.0),
      0.137322837536313705,
    ),
  )
  @test.assert_eq(
    true,
    _gn_close(
      @stats.generalized_normal_pdf(3.0, 0.0, 1.5, 3.0),
      0.000125222219008137239,
    ),
  )
  @test.assert_eq(
    true,
    _gn_close(
      @stats.generalized_normal_sf(3.0, 0.0, 1.5, 3.0),
      0.0000145564792002978598,
    ),
  )
}

///|
test "generalized normal beta=0.5 golden values" {
  @test.assert_eq(
    true,
    _gn_close(
      @stats.generalized_normal_cdf(-2.1, -0.5, 0.8, 0.5),
      0.293467858755468997,
    ),
  )
  @test.assert_eq(
    true,
    _gn_close(
      @stats.generalized_normal_cdf(0.3, -0.5, 0.8, 0.5),
      0.632120558828557678,
    ),
  )
  @test.assert_eq(
    true,
    _gn_close(
      @stats.generalized_normal_pdf(-1.3, -0.5, 0.8, 0.5),
      0.114962325366075725,
    ),
  )
  @test.assert_eq(
    true,
    _gn_close(
      @stats.generalized_normal_pdf(1.1, -0.5, 0.8, 0.5),
      0.0759739795106919409,
    ),
  )
  @test.assert_eq(
    true,
    _gn_close(
      @stats.generalized_normal_sf(1.1, -0.5, 0.8, 0.5),
      0.293467858755468997,
    ),
  )
}

///|
test "generalized normal ppf and isf golden values" {
  @test.assert_eq(
    true,
    _gn_close(
      @stats.generalized_normal_ppf(0.05, 0.0, 1.0, 2.0),
      -1.16308715367667409,
    ),
  )
  @test.assert_eq(
    true,
    _gn_close(
      @stats.generalized_normal_isf(0.05, 0.0, 1.0, 2.0),
      1.16308715367667409,
    ),
  )
  @test.assert_eq(
    true,
    _gn_close(@stats.generalized_normal_ppf(0.5, 0.0, 1.0, 2.0), 0.0),
  )
  @test.assert_eq(
    true,
    _gn_close(
      @stats.generalized_normal_ppf(0.05, 1.0, 2.0, 1.0),
      -3.60517018598809137,
    ),
  )
  @test.assert_eq(
    true,
    _gn_close(
      @stats.generalized_normal_isf(0.05, 1.0, 2.0, 1.0),
      5.60517018598809137,
    ),
  )
  @test.assert_eq(
    true,
    _gn_close(@stats.generalized_normal_ppf(0.5, 1.0, 2.0, 1.0), 1.0),
  )
  @test.assert_eq(
    true,
    _gn_close(
      @stats.generalized_normal_ppf(0.95, 0.0, 1.5, 3.0),
      1.48462228102450524,
    ),
  )
  @test.assert_eq(
    true,
    _gn_close(
      @stats.generalized_normal_isf(0.95, 0.0, 1.5, 3.0),
      -1.48462228102450524,
    ),
  )
  @test.assert_eq(
    true,
    _gn_close(
      @stats.generalized_normal_ppf(0.05, -0.5, 0.8, 0.5),
      -12.6039383998988009,
    ),
  )
  @test.assert_eq(
    true,
    _gn_close(
      @stats.generalized_normal_isf(0.05, -0.5, 0.8, 0.5),
      11.6039383998988009,
    ),
  )
}

///|
test "generalized normal log entries are logs of the levels" {
  let cases = [
    (0.0, 1.0, 2.0),
    (1.0, 2.0, 1.0),
    (0.0, 1.5, 3.0),
    (-0.5, 0.8, 0.5),
  ]
  for (mu, alpha, beta) in cases {
    for
      x in [
        mu - 2.0 * alpha,
        mu - 0.5 * alpha,
        mu,
        mu + 0.5 * alpha,
        mu + 2.0 * alpha,
      ] {
      @test.assert_eq(
        true,
        _gn_close(
          @stats.generalized_normal_logpdf(x, mu, alpha, beta),
          @math.ln(@stats.generalized_normal_pdf(x, mu, alpha, beta)),
        ),
      )
      @test.assert_eq(
        true,
        _gn_close(
          @stats.generalized_normal_logcdf(x, mu, alpha, beta),
          @math.ln(@stats.generalized_normal_cdf(x, mu, alpha, beta)),
        ),
      )
      @test.assert_eq(
        true,
        _gn_close(
          @stats.generalized_normal_logsf(x, mu, alpha, beta),
          @math.ln(@stats.generalized_normal_sf(x, mu, alpha, beta)),
        ),
      )
    }
  }
}

///|
test "generalized normal tails conserve mass and round-trip" {
  let cases = [
    (0.0, 1.0, 2.0),
    (1.0, 2.0, 1.0),
    (0.0, 1.5, 3.0),
    (-0.5, 0.8, 0.5),
  ]
  for (mu, alpha, beta) in cases {
    for
      x in [
        mu - 2.0 * alpha,
        mu - 0.5 * alpha,
        mu,
        mu + 0.5 * alpha,
        mu + 2.0 * alpha,
      ] {
      @test.assert_eq(
        true,
        _gn_close(
          @stats.generalized_normal_cdf(x, mu, alpha, beta) +
          @stats.generalized_normal_sf(x, mu, alpha, beta),
          1.0,
        ),
      )
    }
    for q in [0.05, 0.25, 0.5, 0.75, 0.95] {
      @test.assert_eq(
        true,
        _gn_close(
          @stats.generalized_normal_cdf(
            @stats.generalized_normal_ppf(q, mu, alpha, beta),
            mu,
            alpha,
            beta,
          ),
          q,
        ),
      )
      @test.assert_eq(
        true,
        _gn_close(
          @stats.generalized_normal_sf(
            @stats.generalized_normal_isf(q, mu, alpha, beta),
            mu,
            alpha,
            beta,
          ),
          q,
        ),
      )
      @test.assert_eq(
        true,
        _gn_close(
          @stats.generalized_normal_isf(q, mu, alpha, beta),
          @stats.generalized_normal_ppf(1.0 - q, mu, alpha, beta),
        ),
      )
    }
  }
}

///|
test "generalized normal endpoint quantiles and rejections" {
  @test.assert_eq(@stats.generalized_normal_ppf(0.0, 0.0, 1.0, 2.0), -1.0 / 0.0)
  @test.assert_eq(@stats.generalized_normal_ppf(1.0, 0.0, 1.0, 2.0), 1.0 / 0.0)
  @test.assert_eq(@stats.generalized_normal_isf(0.0, 0.0, 1.0, 2.0), 1.0 / 0.0)
  @test.assert_eq(@stats.generalized_normal_isf(1.0, 0.0, 1.0, 2.0), -1.0 / 0.0)
  let mut raised = false
  try @stats.generalized_normal_pdf(1.0, 0.0, 0.0, 2.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.generalized_normal_pdf(0.0, 0.0, 1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.generalized_normal_sf(0.0, 0.0, -1.0, 2.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.generalized_normal_ppf(-0.1, 0.0, 1.0, 2.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.generalized_normal_ppf(1.5, 0.0, 1.0, 2.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.generalized_normal_isf(-0.1, 0.0, 1.0, 2.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.generalized_normal_isf(1.5, 0.0, 1.0, 2.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
}
