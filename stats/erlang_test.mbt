///|
/// Erlang(k, θ) 的八个入口：与 `gamma_*` 的逐位同源、mpmath 黄金值、
/// `k = 1` 与指数分布的退化互校，以及形状的整数契约。
/// 黄金值由 mpmath（60 位十进制）算得；容差 `1e-13 * (1 + |黄金值|)`。

///|
fn _erlang_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13 * (1.0 + b.abs())
}

///|
test "erlang delegates to gamma entry by entry" {
  let xs = [0.5, 2.0, 5.0, 9.5]
  for x in xs {
    @test.assert_eq(
      true,
      @stats.erlang_pdf(x, 3.0, 2.0) == @stats.gamma_pdf(x, 3.0, 2.0),
    )
    @test.assert_eq(
      true,
      @stats.erlang_logpdf(x, 3.0, 2.0) == @stats.gamma_logpdf(x, 3.0, 2.0),
    )
    @test.assert_eq(
      true,
      @stats.erlang_cdf(x, 3.0, 2.0) == @stats.gamma_cdf(x, 3.0, 2.0),
    )
    @test.assert_eq(
      true,
      @stats.erlang_logcdf(x, 3.0, 2.0) == @stats.gamma_logcdf(x, 3.0, 2.0),
    )
    @test.assert_eq(
      true,
      @stats.erlang_sf(x, 3.0, 2.0) == @stats.gamma_sf(x, 3.0, 2.0),
    )
    @test.assert_eq(
      true,
      @stats.erlang_logsf(x, 3.0, 2.0) == @stats.gamma_logsf(x, 3.0, 2.0),
    )
  }
  let qs = [0.05, 0.5, 0.95]
  for q in qs {
    @test.assert_eq(
      true,
      @stats.erlang_ppf(q, 3.0, 2.0) == @stats.gamma_ppf(q, 3.0, 2.0),
    )
    @test.assert_eq(
      true,
      @stats.erlang_isf(q, 3.0, 2.0) == @stats.gamma_isf(q, 3.0, 2.0),
    )
  }
}

///|
test "erlang pdf and cdf match golden values" {
  @test.assert_eq(
    true,
    _erlang_close(@stats.erlang_pdf(0.5, 3.0, 2.0), 0.012168762235490701),
  )
  @test.assert_eq(
    true,
    _erlang_close(@stats.erlang_logpdf(0.5, 3.0, 2.0), -4.4088830833596719),
  )
  @test.assert_eq(
    true,
    _erlang_close(@stats.erlang_cdf(0.5, 3.0, 2.0), 0.0021614966897625126),
  )
  @test.assert_eq(
    true,
    _erlang_close(@stats.erlang_logcdf(0.5, 3.0, 2.0), -6.1369543853116060),
  )
  @test.assert_eq(
    true,
    _erlang_close(@stats.erlang_sf(0.5, 3.0, 2.0), 0.99783850331023749),
  )
  @test.assert_eq(
    true,
    _erlang_close(@stats.erlang_logsf(0.5, 3.0, 2.0), -0.0021638360954187432),
  )
  @test.assert_eq(
    true,
    _erlang_close(@stats.erlang_pdf(2.0, 3.0, 2.0), 0.091969860292860580),
  )
  @test.assert_eq(
    true,
    _erlang_close(@stats.erlang_logpdf(2.0, 3.0, 2.0), -2.3862943611198906),
  )
  @test.assert_eq(
    true,
    _erlang_close(@stats.erlang_cdf(2.0, 3.0, 2.0), 0.080301397071394196),
  )
  @test.assert_eq(
    true,
    _erlang_close(@stats.erlang_sf(2.0, 3.0, 2.0), 0.91969860292860580),
  )
  @test.assert_eq(
    true,
    _erlang_close(@stats.erlang_logsf(2.0, 3.0, 2.0), -0.083709268125844935),
  )
  @test.assert_eq(
    true,
    _erlang_close(@stats.erlang_pdf(5.0, 3.0, 2.0), 0.12825781034984187),
  )
  @test.assert_eq(
    true,
    _erlang_close(@stats.erlang_cdf(5.0, 3.0, 2.0), 0.45618688411667048),
  )
  @test.assert_eq(
    true,
    _erlang_close(@stats.erlang_logcdf(5.0, 3.0, 2.0), -0.78485271983740808),
  )
  @test.assert_eq(
    true,
    _erlang_close(@stats.erlang_sf(5.0, 3.0, 2.0), 0.54381311588332952),
  )
  @test.assert_eq(
    true,
    _erlang_close(@stats.erlang_logsf(5.0, 3.0, 2.0), -0.60914962812771409),
  )
  @test.assert_eq(
    true,
    _erlang_close(@stats.erlang_pdf(9.5, 3.0, 2.0), 0.048800968255102327),
  )
  @test.assert_eq(
    true,
    _erlang_close(@stats.erlang_logpdf(9.5, 3.0, 2.0), -3.0200051250267909),
  )
  @test.assert_eq(
    true,
    _erlang_close(@stats.erlang_cdf(9.5, 3.0, 2.0), 0.85265081607185170),
  )
  @test.assert_eq(
    true,
    _erlang_close(@stats.erlang_sf(9.5, 3.0, 2.0), 0.14734918392814830),
  )
  @test.assert_eq(
    true,
    _erlang_close(@stats.erlang_logsf(9.5, 3.0, 2.0), -1.9149501081364825),
  )
}

///|
test "erlang quantiles match golden values" {
  @test.assert_eq(
    true,
    _erlang_close(@stats.erlang_ppf(0.05, 3.0, 2.0), 1.6353828943279067),
  )
  @test.assert_eq(
    true,
    _erlang_close(@stats.erlang_ppf(0.5, 3.0, 2.0), 5.3481206274471206),
  )
  @test.assert_eq(
    true,
    _erlang_close(@stats.erlang_ppf(0.95, 3.0, 2.0), 12.591587243743977),
  )
  @test.assert_eq(
    true,
    _erlang_close(@stats.erlang_isf(0.05, 3.0, 2.0), 12.591587243743979),
  )
  @test.assert_eq(
    true,
    _erlang_close(@stats.erlang_isf(0.5, 3.0, 2.0), 5.3481206274471206),
  )
  @test.assert_eq(
    true,
    _erlang_close(@stats.erlang_isf(0.95, 3.0, 2.0), 1.6353828943279073),
  )
}

///|
test "erlang with unit shape is exponential" {
  let lambdas = [2.0]
  for lambda in lambdas {
    let theta = 1.0 / lambda
    let xs = [0.25, 1.0, 3.0]
    for x in xs {
      @test.assert_eq(
        true,
        _erlang_close(
          @stats.erlang_pdf(x, 1.0, theta),
          @stats.exponential_pdf(x, lambda),
        ),
      )
      @test.assert_eq(
        true,
        _erlang_close(
          @stats.erlang_cdf(x, 1.0, theta),
          @stats.exponential_cdf(x, lambda),
        ),
      )
      @test.assert_eq(
        true,
        _erlang_close(
          @stats.erlang_sf(x, 1.0, theta),
          @stats.exponential_sf(x, lambda),
        ),
      )
      @test.assert_eq(
        true,
        _erlang_close(
          @stats.erlang_logsf(x, 1.0, theta),
          @stats.exponential_logsf(x, lambda),
        ),
      )
    }
    let qs = [0.1, 0.5, 0.9]
    for q in qs {
      @test.assert_eq(
        true,
        _erlang_close(
          @stats.erlang_ppf(q, 1.0, theta),
          @stats.exponential_ppf(q, lambda),
        ),
      )
    }
  }
  // 黄金值：k = 1、θ = 0.5（rate 2）。
  @test.assert_eq(
    true,
    _erlang_close(@stats.erlang_pdf(0.25, 1.0, 0.5), 1.2130613194252669),
  )
  @test.assert_eq(
    true,
    _erlang_close(@stats.erlang_cdf(0.25, 1.0, 0.5), 0.39346934028736658),
  )
  @test.assert_eq(
    true,
    _erlang_close(@stats.erlang_cdf(1.0, 1.0, 0.5), 0.86466471676338731),
  )
  @test.assert_eq(
    true,
    _erlang_close(@stats.erlang_cdf(3.0, 1.0, 0.5), 0.99752124782333364),
  )
}

///|
test "erlang clamps the support boundary" {
  @test.assert_eq(true, @stats.erlang_pdf(-1.0, 3.0, 2.0) == 0.0)
  @test.assert_eq(true, @stats.erlang_logpdf(-1.0, 3.0, 2.0) < 0.0)
  @test.assert_eq(true, @stats.erlang_pdf(0.0, 3.0, 2.0) == 0.0)
  @test.assert_eq(true, @stats.erlang_pdf(0.0, 1.0, 2.0) == 0.5)
  @test.assert_eq(true, @stats.erlang_cdf(0.0, 3.0, 2.0) == 0.0)
  @test.assert_eq(true, @stats.erlang_logcdf(0.0, 3.0, 2.0) < 0.0)
  @test.assert_eq(true, @stats.erlang_sf(0.0, 3.0, 2.0) == 1.0)
  @test.assert_eq(true, @stats.erlang_logsf(0.0, 3.0, 2.0) == 0.0)
  @test.assert_eq(true, @stats.erlang_ppf(0.0, 3.0, 2.0) == 0.0)
  @test.assert_eq(true, @stats.erlang_ppf(1.0, 3.0, 2.0) > 1.0e300)
  @test.assert_eq(true, @stats.erlang_isf(0.0, 3.0, 2.0) > 1.0e300)
  @test.assert_eq(true, @stats.erlang_isf(1.0, 3.0, 2.0) == 0.0)
}

///|
test "erlang rejects non integer shapes and bad probabilities" {
  let mut raised = false
  try @stats.erlang_pdf(1.0, 2.5, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.erlang_logpdf(1.0, 0.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.erlang_cdf(1.0, 3.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.erlang_logcdf(1.0, 1.5, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.erlang_sf(1.0, 0.5, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.erlang_logsf(1.0, 3.0, -1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.erlang_ppf(0.5, 2.5, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.erlang_ppf(1.5, 3.0, 2.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.erlang_isf(0.5, 3.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.erlang_isf(-0.5, 3.0, 2.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
}
