///|
/// FoldedNormal(mu, sigma) 的八个入口黄金值回归，mu = 1、sigma = 0.8 为主，
/// 另有 mu = 0（退化为半正态）与 mu 符号不变性的交叉比对。
/// 黄金值由 mpmath（60 位十进制）算得；容差 `1e-13 * (1 + |黄金值|)`。

///|
fn _folded_normal_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13 * (1.0 + b.abs())
}

///|
test "folded normal pdf and logpdf match golden values" {
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_pdf(0.0, 1.0, 0.8),
      0.45662271347255478,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_logpdf(0.0, 1.0, 0.8),
      -0.78389780133051765,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_pdf(0.3, 1.0, 0.8),
      0.47324158313641072,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_logpdf(0.3, 1.0, 0.8),
      -0.74814927428824234,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_pdf(0.9, 1.0, 0.8),
      0.52451198471832909,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_logpdf(0.9, 1.0, 0.8),
      -0.64528700161021419,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_pdf(1.5, 1.0, 0.8),
      0.41397903323196723,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_logpdf(1.5, 1.0, 0.8),
      -0.88193995080652086,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_pdf(2.5, 1.0, 0.8),
      0.086017637326151403,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_logpdf(2.5, 1.0, 0.8),
      -2.4532029185679146,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_pdf(4.0, 1.0, 0.8),
      0.00044074624546157975,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_logpdf(4.0, 1.0, 0.8),
      -7.7270412552442341,
    ),
  )
}

///|
test "folded normal tail functions match golden values" {
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_cdf(0.3, 1.0, 0.8),
      0.13870567343729108,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_logcdf(0.3, 1.0, 0.8),
      -1.9754010481194620,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_sf(0.3, 1.0, 0.8),
      0.86129432656270892,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_logsf(0.3, 1.0, 0.8),
      -0.14931899027162166,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_cdf(0.9, 1.0, 0.8),
      0.44148730007414876,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_logcdf(0.9, 1.0, 0.8),
      -0.81760602475582109,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_sf(0.9, 1.0, 0.8),
      0.55851269992585124,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_logsf(0.9, 1.0, 0.8),
      -0.58247792138342881,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_cdf(1.5, 1.0, 0.8),
      0.73312544565219102,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_logcdf(1.5, 1.0, 0.8),
      -0.31043845169435544,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_sf(1.5, 1.0, 0.8),
      0.26687455434780898,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_logsf(1.5, 1.0, 0.8),
      -1.3209765648917562,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_cdf(4.0, 1.0, 0.8),
      0.99991158250957285,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_logcdf(4.0, 1.0, 0.8),
      -0.000088421399483874202,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_sf(4.0, 1.0, 0.8),
      0.000088417490427146463,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_logsf(4.0, 1.0, 0.8),
      -9.3334407523807899,
    ),
  )
}

///|
test "folded normal quantiles match golden values" {
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_ppf(0.001, 1.0, 0.8),
      0.0021899902653768755,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_isf(0.001, 1.0, 0.8),
      3.4721885388070549,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_ppf(0.1, 1.0, 0.8),
      0.21752995388270860,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_isf(0.1, 1.0, 0.8),
      2.0255959469473402,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_ppf(0.5, 1.0, 0.8),
      1.0119378698797468,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_isf(0.5, 1.0, 0.8),
      1.0119378698797468,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_ppf(0.9, 1.0, 0.8),
      2.0255959469473403,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_isf(0.9, 1.0, 0.8),
      0.21752995388270854,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_ppf(0.999, 1.0, 0.8),
      3.4721885388070547,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_isf(0.999, 1.0, 0.8),
      0.0021899902653768774,
    ),
  )
}

///|
test "folded normal at mu = 0 is the half normal" {
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_pdf(0.7, 0.0, 0.8),
      0.68013749594635872,
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_logpdf(0.7, 0.0, 0.8),
      @stats.half_normal_logpdf(0.7, 0.8),
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_cdf(0.7, 0.0, 0.8),
      @stats.half_normal_cdf(0.7, 0.8),
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_logcdf(0.7, 0.0, 0.8),
      @stats.half_normal_logcdf(0.7, 0.8),
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_sf(0.7, 0.0, 0.8),
      @stats.half_normal_sf(0.7, 0.8),
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_logsf(0.7, 0.0, 0.8),
      @stats.half_normal_logsf(0.7, 0.8),
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_ppf(0.42, 0.0, 0.8),
      @stats.half_normal_ppf(0.42, 0.8),
    ),
  )
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_isf(0.42, 0.0, 0.8),
      @stats.half_normal_isf(0.42, 0.8),
    ),
  )
}

///|
test "folded normal is invariant under the mean sign" {
  let xs = [0.0, 0.4, 1.1, 2.6]
  for x in xs {
    @test.assert_eq(
      true,
      _folded_normal_close(
        @stats.folded_normal_pdf(x, 1.0, 0.8),
        @stats.folded_normal_pdf(x, -1.0, 0.8),
      ),
    )
    @test.assert_eq(
      true,
      _folded_normal_close(
        @stats.folded_normal_logpdf(x, 1.0, 0.8),
        @stats.folded_normal_logpdf(x, -1.0, 0.8),
      ),
    )
    @test.assert_eq(
      true,
      _folded_normal_close(
        @stats.folded_normal_cdf(x, 1.0, 0.8),
        @stats.folded_normal_cdf(x, -1.0, 0.8),
      ),
    )
    @test.assert_eq(
      true,
      _folded_normal_close(
        @stats.folded_normal_sf(x, 1.0, 0.8),
        @stats.folded_normal_sf(x, -1.0, 0.8),
      ),
    )
  }
}

///|
test "folded normal clamps the support boundary" {
  @test.assert_eq(true, @stats.folded_normal_cdf(0.0, 1.0, 0.8) == 0.0)
  @test.assert_eq(true, @stats.folded_normal_sf(0.0, 1.0, 0.8) == 1.0)
  @test.assert_eq(
    true,
    @stats.folded_normal_logsf(0.0, 1.0, 0.8).abs() < 1.0e-15,
  )
  @test.assert_eq(true, @stats.folded_normal_logcdf(0.0, 1.0, 0.8) < 0.0)
  // 左侧没有质量，负 x 一律夹到 0：密度取 0 处，两侧尾取端点值。
  @test.assert_eq(
    true,
    _folded_normal_close(
      @stats.folded_normal_pdf(-0.5, 1.0, 0.8),
      @stats.folded_normal_pdf(0.0, 1.0, 0.8),
    ),
  )
  @test.assert_eq(true, @stats.folded_normal_cdf(-0.5, 1.0, 0.8) == 0.0)
  @test.assert_eq(true, @stats.folded_normal_sf(-0.5, 1.0, 0.8) == 1.0)
  @test.assert_eq(true, @stats.folded_normal_logcdf(-0.5, 1.0, 0.8) < 0.0)
  @test.assert_eq(
    true,
    @stats.folded_normal_logsf(-0.5, 1.0, 0.8).abs() < 1.0e-15,
  )
}

///|
test "folded normal quantiles invert the tails" {
  let ps = [0.05, 0.3, 0.6, 0.95]
  for p in ps {
    @test.assert_eq(
      true,
      _folded_normal_close(
        @stats.folded_normal_cdf(
          @stats.folded_normal_ppf(p, 1.0, 0.8),
          1.0,
          0.8,
        ),
        p,
      ),
    )
    @test.assert_eq(
      true,
      _folded_normal_close(
        @stats.folded_normal_sf(@stats.folded_normal_isf(p, 1.0, 0.8), 1.0, 0.8),
        p,
      ),
    )
  }
  @test.assert_eq(true, @stats.folded_normal_ppf(0.0, 1.0, 0.8) == 0.0)
  // 远右尾：初始上界不够，必须先倍增再二分。
  @test.assert_eq(
    true,
    @stats.folded_normal_ppf(0.9999999999, 1.0, 0.8) >
    @stats.folded_normal_ppf(0.999, 1.0, 0.8),
  )
  @test.assert_eq(
    true,
    @stats.folded_normal_isf(1.0e-12, 1.0, 0.8) >
    @stats.folded_normal_isf(0.001, 1.0, 0.8),
  )
  @test.assert_eq(true, @stats.folded_normal_ppf(1.0, 1.0, 0.8) > 1.0e300)
  @test.assert_eq(true, @stats.folded_normal_isf(0.0, 1.0, 0.8) > 1.0e300)
  @test.assert_eq(true, @stats.folded_normal_isf(1.0, 1.0, 0.8) == 0.0)
}

///|
test "folded normal rejects invalid arguments" {
  let mut raised = false
  try @stats.folded_normal_pdf(1.0, 0.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.folded_normal_logpdf(1.0, 0.0, -1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.folded_normal_cdf(1.0, 0.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.folded_normal_logcdf(1.0, 0.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.folded_normal_sf(1.0, 0.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.folded_normal_logsf(1.0, 0.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.folded_normal_ppf(0.5, 0.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.folded_normal_ppf(-0.5, 0.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.folded_normal_isf(0.5, 0.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.folded_normal_isf(1.5, 0.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
}
