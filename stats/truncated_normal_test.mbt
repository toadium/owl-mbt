///|
/// 截断正态分布的黄金值（mpmath dps=60）。

///|
fn _tn_close(got : Double, gold : Double) -> Bool {
  (got - gold).abs() <= 1.0e-11 * (1.0 + gold.abs())
}

///|
test "truncated normal standard interval golden values" {
  let mu = 0.0
  let s = 1.0
  let a = -1.0
  let b = 2.0
  @test.assert_eq(
    true,
    _tn_close(
      @stats.truncated_normal_cdf(-0.25, mu, s, a, b),
      0.296408522851510462,
    ),
  )
  @test.assert_eq(
    true,
    _tn_close(
      @stats.truncated_normal_cdf(0.5, mu, s, a, b),
      0.65088042133662713,
    ),
  )
  @test.assert_eq(
    true,
    _tn_close(
      @stats.truncated_normal_pdf(-0.25, mu, s, a, b),
      0.472356047954640788,
    ),
  )
  @test.assert_eq(
    true,
    _tn_close(
      @stats.truncated_normal_pdf(0.5, mu, s, a, b),
      0.430085075923224715,
    ),
  )
  @test.assert_eq(
    true,
    _tn_close(
      @stats.truncated_normal_sf(1.25, mu, s, a, b),
      0.101270690386544287,
    ),
  )
}

///|
test "truncated normal right-tail interval golden values" {
  let mu = 0.0
  let s = 1.0
  let a = 1.0
  let b = 3.0
  @test.assert_eq(
    true,
    _tn_close(
      @stats.truncated_normal_cdf(1.5, mu, s, a, b),
      0.583883823517670974,
    ),
  )
  @test.assert_eq(
    true,
    _tn_close(
      @stats.truncated_normal_cdf(2.5, mu, s, a, b),
      0.969106154928121004,
    ),
  )
  @test.assert_eq(
    true,
    _tn_close(
      @stats.truncated_normal_pdf(1.5, mu, s, a, b),
      0.823351467755295946,
    ),
  )
  @test.assert_eq(
    true,
    _tn_close(
      @stats.truncated_normal_pdf(2.5, mu, s, a, b),
      0.111428504091943759,
    ),
  )
  @test.assert_eq(
    true,
    _tn_close(
      @stats.truncated_normal_sf(2.0, mu, s, a, b),
      0.136042627373583622,
    ),
  )
}

///|
test "truncated normal negative-tail interval golden values" {
  let mu = 0.0
  let s = 1.0
  let a = -3.0
  let b = -1.0
  @test.assert_eq(
    true,
    _tn_close(
      @stats.truncated_normal_cdf(-2.0, mu, s, a, b),
      0.136042627373583622,
    ),
  )
  @test.assert_eq(
    true,
    _tn_close(
      @stats.truncated_normal_cdf(-1.5, mu, s, a, b),
      0.416116176482329026,
    ),
  )
  @test.assert_eq(
    true,
    _tn_close(
      @stats.truncated_normal_pdf(-2.0, mu, s, a, b),
      0.343223955753736955,
    ),
  )
  @test.assert_eq(
    true,
    _tn_close(
      @stats.truncated_normal_pdf(-1.5, mu, s, a, b),
      0.823351467755295946,
    ),
  )
  @test.assert_eq(
    true,
    _tn_close(
      @stats.truncated_normal_sf(-2.5, mu, s, a, b),
      0.969106154928121004,
    ),
  )
}

///|
test "truncated normal shifted scaled golden values" {
  let mu = 2.0
  let s = 0.5
  let a = 1.0
  let b = 3.5
  @test.assert_eq(
    true,
    _tn_close(
      @stats.truncated_normal_cdf(1.625, mu, s, a, b),
      0.208912006037330765,
    ),
  )
  @test.assert_eq(
    true,
    _tn_close(
      @stats.truncated_normal_cdf(2.25, mu, s, a, b),
      0.685226303790129944,
    ),
  )
  @test.assert_eq(
    true,
    _tn_close(
      @stats.truncated_normal_pdf(2.25, mu, s, a, b),
      0.721519290049810102,
    ),
  )
  @test.assert_eq(
    true,
    _tn_close(
      @stats.truncated_normal_pdf(2.875, mu, s, a, b),
      0.176815906295655478,
    ),
  )
  @test.assert_eq(
    true,
    _tn_close(
      @stats.truncated_normal_sf(2.875, mu, s, a, b),
      0.0396651911275149727,
    ),
  )
}

///|
test "truncated normal ppf and isf golden values" {
  @test.assert_eq(
    true,
    _tn_close(
      @stats.truncated_normal_ppf(0.1, 0.0, 1.0, -1.0, 2.0),
      -0.704647821094745195,
    ),
  )
  @test.assert_eq(
    true,
    _tn_close(
      @stats.truncated_normal_ppf(0.5, 0.0, 1.0, -1.0, 2.0),
      0.171163918017824773,
    ),
  )
  @test.assert_eq(
    true,
    _tn_close(
      @stats.truncated_normal_isf(0.1, 0.0, 1.0, -1.0, 2.0),
      1.25571536415021522,
    ),
  )
  @test.assert_eq(
    true,
    _tn_close(
      @stats.truncated_normal_ppf(0.1, 0.0, 1.0, 1.0, 3.0),
      1.06727109486119584,
    ),
  )
  @test.assert_eq(
    true,
    _tn_close(
      @stats.truncated_normal_ppf(0.9, 0.0, 1.0, 1.0, 3.0),
      2.11816770458551788,
    ),
  )
  @test.assert_eq(
    true,
    _tn_close(
      @stats.truncated_normal_isf(0.9, 0.0, 1.0, 1.0, 3.0),
      1.06727109486119584,
    ),
  )
  @test.assert_eq(
    true,
    _tn_close(
      @stats.truncated_normal_ppf(0.5, 2.0, 0.5, 1.0, 3.5),
      2.01341221614153928,
    ),
  )
  @test.assert_eq(
    true,
    _tn_close(
      @stats.truncated_normal_isf(0.1, 2.0, 0.5, 1.0, 3.5),
      2.64380782321082053,
    ),
  )
  @test.assert_eq(
    true,
    _tn_close(
      @stats.truncated_normal_ppf(0.5, 0.0, 1.0, -3.0, -1.0),
      -1.40505423323911041,
    ),
  )
}

///|
/// isf 与 ppf 的互补关系在若干参数下往返成立。
test "truncated normal tails conserve mass and round-trip" {
  let cases = [
    (0.0, 1.0, -1.0, 2.0),
    (0.0, 1.0, 1.0, 3.0),
    (0.0, 1.0, -3.0, -1.0),
    (2.0, 0.5, 1.0, 3.5),
  ]
  for (mu, s, a, b) in cases {
    for x in [a, a + 0.25 * (b - a), a + 0.5 * (b - a), a + 0.75 * (b - a), b] {
      let c = @stats.truncated_normal_cdf(x, mu, s, a, b)
      let sf = @stats.truncated_normal_sf(x, mu, s, a, b)
      @test.assert_eq(true, _tn_close(c + sf, 1.0))
      if x > a && x < b {
        @test.assert_eq(
          true,
          _tn_close(@stats.truncated_normal_logcdf(x, mu, s, a, b), @math.ln(c)),
        )
        @test.assert_eq(
          true,
          _tn_close(@stats.truncated_normal_logsf(x, mu, s, a, b), @math.ln(sf)),
        )
        @test.assert_eq(
          true,
          _tn_close(
            @stats.truncated_normal_logpdf(x, mu, s, a, b),
            @math.ln(@stats.truncated_normal_pdf(x, mu, s, a, b)),
          ),
        )
      }
    }
    for q in [0.1, 0.5, 0.9] {
      @test.assert_eq(
        true,
        _tn_close(
          @stats.truncated_normal_cdf(
            @stats.truncated_normal_ppf(q, mu, s, a, b),
            mu,
            s,
            a,
            b,
          ),
          q,
        ),
      )
      @test.assert_eq(
        true,
        _tn_close(
          @stats.truncated_normal_sf(
            @stats.truncated_normal_isf(q, mu, s, a, b),
            mu,
            s,
            a,
            b,
          ),
          q,
        ),
      )
      @test.assert_eq(
        true,
        _tn_close(
          @stats.truncated_normal_isf(q, mu, s, a, b),
          @stats.truncated_normal_ppf(1.0 - q, mu, s, a, b),
        ),
      )
    }
  }
}

///|
test "truncated normal support edges and endpoint quantiles" {
  @test.assert_eq(@stats.truncated_normal_cdf(-1.0, 0.0, 1.0, -1.0, 2.0), 0.0)
  @test.assert_eq(@stats.truncated_normal_cdf(-2.0, 0.0, 1.0, -1.0, 2.0), 0.0)
  @test.assert_eq(@stats.truncated_normal_cdf(2.0, 0.0, 1.0, -1.0, 2.0), 1.0)
  @test.assert_eq(@stats.truncated_normal_cdf(3.0, 0.0, 1.0, -1.0, 2.0), 1.0)
  @test.assert_eq(@stats.truncated_normal_sf(-2.0, 0.0, 1.0, -1.0, 2.0), 1.0)
  @test.assert_eq(@stats.truncated_normal_sf(3.0, 0.0, 1.0, -1.0, 2.0), 0.0)
  @test.assert_eq(@stats.truncated_normal_pdf(-2.0, 0.0, 1.0, -1.0, 2.0), 0.0)
  @test.assert_eq(@stats.truncated_normal_pdf(3.0, 0.0, 1.0, -1.0, 2.0), 0.0)
  @test.assert_eq(
    @stats.truncated_normal_logpdf(-2.0, 0.0, 1.0, -1.0, 2.0),
    -1.0 / 0.0,
  )
  @test.assert_eq(
    @stats.truncated_normal_logpdf(3.0, 0.0, 1.0, -1.0, 2.0),
    -1.0 / 0.0,
  )
  @test.assert_eq(
    @stats.truncated_normal_logcdf(-1.0, 0.0, 1.0, -1.0, 2.0),
    -1.0 / 0.0,
  )
  @test.assert_eq(@stats.truncated_normal_logcdf(2.0, 0.0, 1.0, -1.0, 2.0), 0.0)
  @test.assert_eq(@stats.truncated_normal_logsf(-1.0, 0.0, 1.0, -1.0, 2.0), 0.0)
  @test.assert_eq(
    @stats.truncated_normal_logsf(2.0, 0.0, 1.0, -1.0, 2.0),
    -1.0 / 0.0,
  )
  @test.assert_eq(@stats.truncated_normal_ppf(0.0, 0.0, 1.0, -1.0, 2.0), -1.0)
  @test.assert_eq(@stats.truncated_normal_ppf(1.0, 0.0, 1.0, -1.0, 2.0), 2.0)
  @test.assert_eq(@stats.truncated_normal_isf(0.0, 0.0, 1.0, -1.0, 2.0), 2.0)
  @test.assert_eq(@stats.truncated_normal_isf(1.0, 0.0, 1.0, -1.0, 2.0), -1.0)
  // 端点处密度仍取闭支撑上的值（连续密度在端点的极限）。
  @test.assert_eq(
    true,
    _tn_close(
      @stats.truncated_normal_pdf(-1.0, 0.0, 1.0, -1.0, 2.0),
      0.295592861650033636,
    ),
  )
  @test.assert_eq(
    true,
    _tn_close(
      @stats.truncated_normal_pdf(2.0, 0.0, 1.0, -1.0, 2.0),
      0.065955682558704667,
    ),
  )
}

///|
test "truncated normal rejects bad shapes and quantiles" {
  let mut raised = false
  try @stats.truncated_normal_cdf(0.0, 0.0, 0.0, -1.0, 2.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.truncated_normal_pdf(0.0, 0.0, 1.0, 2.0, 2.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.truncated_normal_sf(0.0, 0.0, 1.0, 3.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.truncated_normal_ppf(-0.1, 0.0, 1.0, -1.0, 2.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.truncated_normal_ppf(1.5, 0.0, 1.0, -1.0, 2.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.truncated_normal_isf(-0.1, 0.0, 1.0, -1.0, 2.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.truncated_normal_isf(1.5, 0.0, 1.0, -1.0, 2.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
}
