///|
/// Tukey(λ) 的八个入口：mpmath 黄金值（λ = 2 / 0 / -1 / 0.5）、
/// 反对称性 `sf(x) = cdf(-x)` 与 `isf(q) = -ppf(q)`、`cdf(0) = 0.5`、
/// 有界支撑（λ > 0）的端点与支撑外、无界支撑（λ ≤ 0）的尾部、
/// 分位端点与 `q` 越界抛错。黄金值由 mpmath（50 位十进制，cdf 用
/// `findroot(solver='bisect')` 反演）算得；容差 `1e-13 * (1 + |黄金值|)`。

///|
fn _tukey_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13 * (1.0 + b.abs())
}

///|
test "tukey lambda ppf and isf are the closed-form quantiles" {
  @test.assert_eq(true, _tukey_close(@stats.tukey_lambda_ppf(0.25, 2.0), -0.25))
  @test.assert_eq(true, _tukey_close(@stats.tukey_lambda_ppf(0.5, 2.0), 0.0))
  @test.assert_eq(true, _tukey_close(@stats.tukey_lambda_ppf(0.75, 2.0), 0.25))
  @test.assert_eq(
    true,
    _tukey_close(@stats.tukey_lambda_ppf(0.1, 0.0), -2.19722457733621938),
  )
  @test.assert_eq(
    true,
    _tukey_close(@stats.tukey_lambda_ppf(0.9, 0.0), 2.19722457733621938),
  )
  @test.assert_eq(
    true,
    _tukey_close(@stats.tukey_lambda_ppf(0.3, -1.0), -1.90476190476190476),
  )
  @test.assert_eq(true, _tukey_close(@stats.tukey_lambda_ppf(0.8, -1.0), 3.75))
  @test.assert_eq(
    true,
    _tukey_close(@stats.tukey_lambda_ppf(0.6, 0.5), 0.284282274415615021),
  )
  // isf 与 ppf 反对称
  @test.assert_eq(
    true,
    _tukey_close(
      @stats.tukey_lambda_isf(0.25, 2.0),
      -@stats.tukey_lambda_ppf(0.25, 2.0),
    ),
  )
  @test.assert_eq(
    true,
    _tukey_close(@stats.tukey_lambda_isf(0.9, 0.0), -2.19722457733621938),
  )
  @test.assert_eq(true, _tukey_close(@stats.tukey_lambda_isf(0.8, -1.0), -3.75))
}

///|
test "tukey lambda cdf and sf match golden values" {
  @test.assert_eq(true, _tukey_close(@stats.tukey_lambda_cdf(-0.2, 2.0), 0.3))
  @test.assert_eq(true, _tukey_close(@stats.tukey_lambda_cdf(0.0, 2.0), 0.5))
  @test.assert_eq(true, _tukey_close(@stats.tukey_lambda_cdf(0.1, 2.0), 0.6))
  @test.assert_eq(
    true,
    _tukey_close(@stats.tukey_lambda_cdf(-1.5, 0.0), 0.18242552380635634),
  )
  @test.assert_eq(
    true,
    _tukey_close(@stats.tukey_lambda_cdf(-0.3, 0.0), 0.425557483188341013),
  )
  @test.assert_eq(
    true,
    _tukey_close(@stats.tukey_lambda_cdf(0.7, 0.0), 0.668187772168166107),
  )
  @test.assert_eq(
    true,
    _tukey_close(@stats.tukey_lambda_cdf(2.0, 0.0), 0.880797077977882444),
  )
  @test.assert_eq(
    true,
    _tukey_close(@stats.tukey_lambda_cdf(-3.0, -1.0), 0.232408120756001784),
  )
  @test.assert_eq(
    true,
    _tukey_close(@stats.tukey_lambda_cdf(-0.5, -1.0), 0.438447187191169725),
  )
  @test.assert_eq(
    true,
    _tukey_close(@stats.tukey_lambda_cdf(1.2, -1.0), 0.638491982474216745),
  )
  @test.assert_eq(
    true,
    _tukey_close(@stats.tukey_lambda_cdf(-1.6, 0.5), 0.0335238484123759623),
  )
  @test.assert_eq(
    true,
    _tukey_close(@stats.tukey_lambda_cdf(-0.8, 0.5), 0.228706800674989274),
  )
  @test.assert_eq(true, _tukey_close(@stats.tukey_lambda_cdf(0.4, 0.5), 0.64))
  // sf 是 cdf 的镜像
  @test.assert_eq(
    true,
    _tukey_close(
      @stats.tukey_lambda_sf(-0.2, 2.0),
      @stats.tukey_lambda_cdf(0.2, 2.0),
    ),
  )
  @test.assert_eq(
    true,
    _tukey_close(@stats.tukey_lambda_sf(1.5, 0.0), 0.18242552380635634),
  )
  @test.assert_eq(
    true,
    _tukey_close(@stats.tukey_lambda_sf(-1.2, -1.0), 0.638491982474216745),
  )
}

///|
test "tukey lambda logcdf and logsf are the logs of the tails" {
  @test.assert_eq(
    true,
    _tukey_close(@stats.tukey_lambda_logcdf(-0.2, 2.0), @math.ln(0.3)),
  )
  @test.assert_eq(
    true,
    _tukey_close(@stats.tukey_lambda_logsf(0.1, 2.0), @math.ln(0.4)),
  )
  @test.assert_eq(
    true,
    _tukey_close(
      @stats.tukey_lambda_logcdf(2.0, 0.0),
      @math.ln(0.880797077977882444),
    ),
  )
  @test.assert_eq(
    true,
    _tukey_close(
      @stats.tukey_lambda_logsf(-2.0, 0.0),
      @math.ln(0.880797077977882444),
    ),
  )
}

///|
test "tukey lambda pdf and logpdf match golden values" {
  @test.assert_eq(true, _tukey_close(@stats.tukey_lambda_pdf(-0.2, 2.0), 1.0))
  @test.assert_eq(true, _tukey_close(@stats.tukey_lambda_pdf(0.1, 2.0), 1.0))
  @test.assert_eq(
    true,
    _tukey_close(@stats.tukey_lambda_pdf(-1.5, 0.0), 0.149146452070332857),
  )
  @test.assert_eq(
    true,
    _tukey_close(@stats.tukey_lambda_pdf(-0.3, 0.0), 0.244458311690745869),
  )
  @test.assert_eq(true, _tukey_close(@stats.tukey_lambda_pdf(0.0, 0.0), 0.25))
  @test.assert_eq(
    true,
    _tukey_close(@stats.tukey_lambda_pdf(0.7, 0.0), 0.22171287329310905),
  )
  @test.assert_eq(
    true,
    _tukey_close(@stats.tukey_lambda_pdf(2.0, 0.0), 0.104993585403506517),
  )
  @test.assert_eq(
    true,
    _tukey_close(@stats.tukey_lambda_pdf(-3.0, -1.0), 0.049477755974974542),
  )
  @test.assert_eq(
    true,
    _tukey_close(@stats.tukey_lambda_pdf(-0.5, -1.0), 0.119429999418672424),
  )
  @test.assert_eq(true, _tukey_close(@stats.tukey_lambda_pdf(0.0, -1.0), 0.125))
  @test.assert_eq(
    true,
    _tukey_close(@stats.tukey_lambda_pdf(1.2, -1.0), 0.0989632460329554258),
  )
  @test.assert_eq(
    true,
    _tukey_close(@stats.tukey_lambda_pdf(-1.6, 0.5), 0.154348726628257954),
  )
  @test.assert_eq(
    true,
    _tukey_close(@stats.tukey_lambda_pdf(-0.8, 0.5), 0.30962810792528398),
  )
  @test.assert_eq(
    true,
    _tukey_close(@stats.tukey_lambda_pdf(0.0, 0.5), 0.353553390593273762),
  )
  @test.assert_eq(
    true,
    _tukey_close(@stats.tukey_lambda_pdf(0.4, 0.5), 0.342857142857142857),
  )
  @test.assert_eq(
    true,
    _tukey_close(
      @stats.tukey_lambda_logpdf(0.0, 0.5),
      @math.ln(0.353553390593273762),
    ),
  )
  @test.assert_eq(
    true,
    _tukey_close(@stats.tukey_lambda_logpdf(0.0, 0.0), @math.ln(0.25)),
  )
}

///|
test "tukey lambda bounded support clamps outside [-1/lambda, 1/lambda]" {
  @test.assert_eq(@stats.tukey_lambda_cdf(-0.5, 2.0), 0.0)
  @test.assert_eq(@stats.tukey_lambda_cdf(-0.7, 2.0), 0.0)
  @test.assert_eq(@stats.tukey_lambda_cdf(0.5, 2.0), 1.0)
  @test.assert_eq(@stats.tukey_lambda_cdf(0.8, 2.0), 1.0)
  @test.assert_eq(@stats.tukey_lambda_pdf(-0.7, 2.0), 0.0)
  @test.assert_eq(@stats.tukey_lambda_pdf(0.7, 2.0), 0.0)
  @test.assert_eq(@stats.tukey_lambda_pdf(0.5, 2.0), 0.0)
  @test.assert_eq(@stats.tukey_lambda_logpdf(-0.7, 2.0), -1.0 / 0.0)
  @test.assert_eq(@stats.tukey_lambda_logcdf(-0.7, 2.0), -1.0 / 0.0)
  @test.assert_eq(@stats.tukey_lambda_logsf(0.7, 2.0), -1.0 / 0.0)
  @test.assert_eq(@stats.tukey_lambda_sf(-0.7, 2.0), 1.0)
  @test.assert_eq(@stats.tukey_lambda_sf(0.7, 2.0), 0.0)
  // λ = 0.5 的支撑是 [-2, 2]
  @test.assert_eq(@stats.tukey_lambda_cdf(-2.0, 0.5), 0.0)
  @test.assert_eq(@stats.tukey_lambda_cdf(2.0, 0.5), 1.0)
  @test.assert_eq(@stats.tukey_lambda_pdf(2.0, 0.5), 0.0)
}

///|
test "tukey lambda unbounded support for non-positive lambda" {
  @test.assert_eq(true, @stats.tukey_lambda_pdf(-60.0, 0.0) > 0.0)
  @test.assert_eq(true, @stats.tukey_lambda_pdf(60.0, -1.0) > 0.0)
  @test.assert_eq(true, @stats.tukey_lambda_cdf(-60.0, 0.0) > 0.0)
  @test.assert_eq(true, @stats.tukey_lambda_cdf(60.0, -1.0) < 1.0)
}

///|
test "tukey lambda cdf is symmetric around zero" {
  @test.assert_eq(true, _tukey_close(@stats.tukey_lambda_cdf(0.0, 0.5), 0.5))
  @test.assert_eq(true, _tukey_close(@stats.tukey_lambda_cdf(0.0, -1.0), 0.5))
  @test.assert_eq(
    true,
    _tukey_close(
      @stats.tukey_lambda_cdf(-0.8, 0.5) + @stats.tukey_lambda_cdf(0.8, 0.5),
      1.0,
    ),
  )
  @test.assert_eq(
    true,
    _tukey_close(
      @stats.tukey_lambda_cdf(-1.2, -1.0) + @stats.tukey_lambda_cdf(1.2, -1.0),
      1.0,
    ),
  )
}

///|
test "tukey lambda quantile endpoints and out-of-range q" {
  @test.assert_eq(@stats.tukey_lambda_ppf(0.0, 2.0), -0.5)
  @test.assert_eq(@stats.tukey_lambda_ppf(1.0, 2.0), 0.5)
  @test.assert_eq(@stats.tukey_lambda_isf(0.0, 2.0), 0.5)
  @test.assert_eq(@stats.tukey_lambda_isf(1.0, 2.0), -0.5)
  @test.assert_eq(@stats.tukey_lambda_ppf(0.0, 0.0), -1.0 / 0.0)
  @test.assert_eq(@stats.tukey_lambda_ppf(1.0, 0.0), 1.0 / 0.0)
  @test.assert_eq(@stats.tukey_lambda_isf(0.0, -1.0), 1.0 / 0.0)
  @test.assert_eq(@stats.tukey_lambda_isf(1.0, -1.0), -1.0 / 0.0)
  let mut raised = false
  try @stats.tukey_lambda_ppf(1.2, 2.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.tukey_lambda_ppf(-0.1, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.tukey_lambda_isf(2.0, -1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
}
