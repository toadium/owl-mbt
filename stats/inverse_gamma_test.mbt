///|
/// InvGamma(alpha = 2.5, beta = 3) 的八个入口黄金值回归。
/// 黄金值由 mpmath（40 位十进制，`Q(a, b/x)` 走 `gammainc(a, b/x, inf)`）算得；
/// 容差 `1e-13 * (1 + |黄金值|)`——`x = 0.2` 处的 cdf 量级到 1e-5、分位到大数，
/// 纯绝对容差会被尾部量级吃掉。

///|
fn _inv_gamma_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13 * (1.0 + b.abs())
}

///|
test "inverse gamma pdf and logpdf match golden values" {
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_pdf(0.2, 2.5, 3.0),
      0.0010026393005362348,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_logpdf(0.2, 2.5, 3.0),
      -6.9051194552832936,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_pdf(0.5, 2.5, 3.0),
      0.32885544001058496,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_logpdf(0.5, 2.5, 3.0),
      -1.1121370168428363,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_pdf(1.0, 2.5, 3.0),
      0.58382607995569752,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_logpdf(1.0, 2.5, 3.0),
      -0.53815214880264493,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_pdf(2.0, 2.5, 3.0),
      0.23127049470565392,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_logpdf(2.0, 2.5, 3.0),
      -1.4641672807624535,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_pdf(5.0, 2.5, 3.0),
      0.023024766401479672,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_logpdf(5.0, 2.5, 3.0),
      -3.7711848423219962,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_pdf(20.0, 2.5, 3.0),
      0.00028210954465238433,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_logpdf(20.0, 2.5, 3.0),
      -8.1732151062416134,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_pdf(200.0, 2.5, 3.0),
      1.0210512351216532e-7,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_logpdf(200.0, 2.5, 3.0),
      -16.097262931720773,
    ),
  )
}

///|
test "inverse gamma tail functions match golden values" {
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_cdf(0.2, 2.5, 3.0),
      1.4748581038443052e-5,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_logcdf(0.2, 2.5, 3.0),
      -11.124363680589559,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_sf(0.2, 2.5, 3.0),
      0.99998525141896156,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_logsf(0.2, 2.5, 3.0),
      -1.4748689799833761e-5,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_cdf(0.5, 2.5, 3.0),
      0.03478778050624185,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_logcdf(0.5, 2.5, 3.0),
      -3.3584890887421024,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_sf(0.5, 2.5, 3.0),
      0.96521221949375815,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_logsf(0.5, 2.5, 3.0),
      -0.035407285247413496,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_cdf(1.0, 2.5, 3.0),
      0.3062189184132784,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_logcdf(1.0, 2.5, 3.0),
      -1.1834550131691672,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(@stats.inverse_gamma_sf(1.0, 2.5, 3.0), 0.6937810815867216),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_logsf(1.0, 2.5, 3.0),
      -0.36559881263791901,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_cdf(2.0, 2.5, 3.0),
      0.69998583587862751,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_logcdf(2.0, 2.5, 3.0),
      -0.35669517860255537,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_sf(2.0, 2.5, 3.0),
      0.30001416412137249,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_logsf(2.0, 2.5, 3.0),
      -1.2039255917025611,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_cdf(5.0, 2.5, 3.0),
      0.94487736500212192,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_logcdf(5.0, 2.5, 3.0),
      -0.056700132394098808,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_sf(5.0, 2.5, 3.0),
      0.055122634997878085,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_logsf(5.0, 2.5, 3.0),
      -2.8981948486682908,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_sf(20.0, 2.5, 3.0),
      0.0023569137394711449,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_logsf(20.0, 2.5, 3.0),
      -6.0504022532917652,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_sf(200.0, 2.5, 3.0),
      8.2035343624470402e-6,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_logcdf(200.0, 2.5, 3.0),
      -8.2035680116190863e-6,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_logsf(200.0, 2.5, 3.0),
      -11.710945476745808,
    ),
  )
}

///|
test "inverse gamma quantiles match golden values" {
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_ppf(0.01, 2.5, 3.0),
      0.39771255703981106,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_isf(0.01, 2.5, 3.0),
      10.824500845131498,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_ppf(0.1, 2.5, 3.0),
      0.64960677300616079,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_isf(0.1, 2.5, 3.0),
      3.7259953056050913,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_ppf(0.25, 2.5, 3.0),
      0.90556746082946138,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_isf(0.25, 2.5, 3.0),
      2.2433237484237302,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_ppf(0.5, 2.5, 3.0),
      1.3788474986575563,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_isf(0.5, 2.5, 3.0),
      1.3788474986575563,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_ppf(0.75, 2.5, 3.0),
      2.2433237484237302,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_isf(0.75, 2.5, 3.0),
      0.90556746082946138,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_ppf(0.9, 2.5, 3.0),
      3.7259953056050913,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_isf(0.9, 2.5, 3.0),
      0.64960677300616079,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_ppf(0.99, 2.5, 3.0),
      10.824500845131498,
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_isf(0.99, 2.5, 3.0),
      0.39771255703981106,
    ),
  )
  @test.assert_eq(true, @stats.inverse_gamma_ppf(0, 2.5, 3.0) == 0.0)
  @test.assert_eq(true, @stats.inverse_gamma_ppf(1, 2.5, 3.0).is_inf())
  @test.assert_eq(true, @stats.inverse_gamma_isf(0, 2.5, 3.0).is_inf())
  @test.assert_eq(true, @stats.inverse_gamma_isf(1, 2.5, 3.0) == 0.0)
}

///|
test "inverse gamma matches reciprocal gamma law" {
  // 若 Y ~ Gamma(alpha, 1)，则 beta / Y ~ InvGamma(alpha, beta)：
  // cdf(x) = P(Y > beta / x) = gamma_sf(beta / x, alpha, 1)
  let x = 1.7
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_cdf(x, 2.5, 3.0),
      @stats.gamma_sf(3.0 / x, 2.5, 1.0),
    ),
  )
  @test.assert_eq(
    true,
    _inv_gamma_close(
      @stats.inverse_gamma_sf(x, 2.5, 3.0),
      @stats.gamma_cdf(3.0 / x, 2.5, 1.0),
    ),
  )
}

///|
test "inverse gamma clamps the support boundary" {
  @test.assert_eq(true, @stats.inverse_gamma_pdf(0, 2.5, 3.0) == 0.0)
  @test.assert_eq(true, @stats.inverse_gamma_pdf(-1, 2.5, 3.0) == 0.0)
  @test.assert_eq(true, @stats.inverse_gamma_cdf(0, 2.5, 3.0) == 0.0)
  @test.assert_eq(true, @stats.inverse_gamma_sf(0, 2.5, 3.0) == 1.0)
  @test.assert_eq(true, @stats.inverse_gamma_logsf(0, 2.5, 3.0) == 0.0)
  @test.assert_eq(true, @stats.inverse_gamma_logpdf(0, 2.5, 3.0).is_inf())
  @test.assert_eq(true, @stats.inverse_gamma_logpdf(0, 2.5, 3.0) < 0.0)
  @test.assert_eq(true, @stats.inverse_gamma_logcdf(0, 2.5, 3.0).is_inf())
  @test.assert_eq(true, @stats.inverse_gamma_logcdf(0, 2.5, 3.0) < 0.0)
}

///|
test "inverse gamma rejects invalid arguments" {
  let mut raised = false
  try @stats.inverse_gamma_pdf(1.0, 0.0, 3.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.inverse_gamma_pdf(1.0, 2.5, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.inverse_gamma_logpdf(1.0, -1.0, 3.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.inverse_gamma_logpdf(1.0, 2.5, -1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.inverse_gamma_cdf(1.0, 0.0, 3.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.inverse_gamma_logcdf(1.0, 0.0, 3.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.inverse_gamma_sf(1.0, 0.0, 3.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.inverse_gamma_logsf(1.0, 0.0, 3.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.inverse_gamma_ppf(0.5, 0.0, 3.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.inverse_gamma_isf(0.5, 0.0, 3.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.inverse_gamma_ppf(-0.1, 2.5, 3.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.inverse_gamma_ppf(1.1, 2.5, 3.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.inverse_gamma_isf(-0.1, 2.5, 3.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.inverse_gamma_isf(1.1, 2.5, 3.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
}
