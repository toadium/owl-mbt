///|
/// 双曲正割分布的黄金值（mpmath dps=60）与对称性、尾端对数域互校。

///|
fn _hs_close(got : Double, gold : Double) -> Bool {
  (got - gold).abs() <= 1.0e-11 * (1.0 + gold.abs())
}

///|
test "hypersecant golden values" {
  let xs = [-4.0, -2.0, -1.0, -0.5, 0.0, 0.5, 1.0, 2.0, 4.0]
  let cdfs = [
    0.00118884958479554855, 0.0274937290010744868, 0.130481886427156351, 0.272333899613221493,
    0.5, 0.727666100386778507, 0.869518113572843649, 0.972506270998925513, 0.998811150415204451,
  ]
  let pdfs = [
    0.00186743621931856367, 0.0431333691670272073, 0.19926840766919334, 0.377469854357065634,
    0.5, 0.377469854357065634, 0.19926840766919334, 0.0431333691670272073, 0.00186743621931856367,
  ]
  let sfs = [
    0.998811150415204451, 0.972506270998925513, 0.869518113572843649, 0.727666100386778507,
    0.5, 0.272333899613221493, 0.130481886427156351, 0.0274937290010744868, 0.00118884958479554855,
  ]
  for i in 0..<9 {
    @test.assert_eq(true, _hs_close(@stats.hypsecant_cdf(xs[i]), cdfs[i]))
    @test.assert_eq(true, _hs_close(@stats.hypsecant_pdf(xs[i]), pdfs[i]))
    @test.assert_eq(true, _hs_close(@stats.hypsecant_sf(xs[i]), sfs[i]))
  }
}

///|
test "hypersecant log entries are logs of the levels" {
  for x in [-4.0, -2.0, -1.0, 0.0, 1.0, 2.0, 4.0] {
    @test.assert_eq(
      true,
      _hs_close(@stats.hypsecant_logpdf(x), @math.ln(@stats.hypsecant_pdf(x))),
    )
    @test.assert_eq(
      true,
      _hs_close(@stats.hypsecant_logcdf(x), @math.ln(@stats.hypsecant_cdf(x))),
    )
    @test.assert_eq(
      true,
      _hs_close(@stats.hypsecant_logsf(x), @math.ln(@stats.hypsecant_sf(x))),
    )
  }
  // 远端尾：ln(2/pi) - pi |x| / 2，走小 atan 分支，不因 exp 下溢丢尾。
  let tail = -0.451582705289454864 - 100.0 * 1.57079632679489662
  @test.assert_eq(true, _hs_close(@stats.hypsecant_logcdf(-100.0), tail))
  @test.assert_eq(true, _hs_close(@stats.hypsecant_logsf(100.0), tail))
  @test.assert_eq(
    true,
    _hs_close(@stats.hypsecant_logpdf(100.0), -100.0 * 1.57079632679489662),
  )
}

///|
test "hypersecant ppf and isf golden values" {
  let qs = [0.05, 0.25, 0.75, 0.95]
  let ppfs = [
    -1.61834503474267719, -0.561099852339180127, 0.561099852339180127, 1.61834503474267719,
  ]
  let isfs = [
    1.61834503474267719, 0.561099852339180127, -0.561099852339180127, -1.61834503474267719,
  ]
  for i in 0..<4 {
    @test.assert_eq(true, _hs_close(@stats.hypsecant_ppf(qs[i]), ppfs[i]))
    @test.assert_eq(true, _hs_close(@stats.hypsecant_isf(qs[i]), isfs[i]))
  }
  // 中位点对称落到 0。
  @test.assert_eq(@stats.hypsecant_ppf(0.5).abs() < 1.0e-12, true)
  @test.assert_eq(@stats.hypsecant_isf(0.5).abs() < 1.0e-12, true)
}

///|
test "hypersecant symmetry and mirror identities" {
  for x in [-3.0, -1.5, -0.25, 0.0, 0.25, 1.5, 3.0] {
    @test.assert_eq(
      true,
      _hs_close(@stats.hypsecant_pdf(-x), @stats.hypsecant_pdf(x)),
    )
    @test.assert_eq(
      true,
      _hs_close(@stats.hypsecant_cdf(-x), @stats.hypsecant_sf(x)),
    )
    @test.assert_eq(
      true,
      _hs_close(@stats.hypsecant_cdf(x) + @stats.hypsecant_sf(x), 1.0),
    )
    @test.assert_eq(
      true,
      _hs_close(@stats.hypsecant_logcdf(-x), @stats.hypsecant_logsf(x)),
    )
  }
  for q in [0.05, 0.25, 0.75, 0.95] {
    @test.assert_eq(
      true,
      _hs_close(@stats.hypsecant_isf(q), -@stats.hypsecant_ppf(q)),
    )
    @test.assert_eq(
      true,
      _hs_close(@stats.hypsecant_ppf(1.0 - q), -@stats.hypsecant_ppf(q)),
    )
  }
}

///|
test "hypersecant tails conserve mass and round-trip" {
  for x in [-6.0, -2.0, -0.5, 0.0, 0.5, 2.0, 6.0] {
    @test.assert_eq(
      true,
      _hs_close(@stats.hypsecant_cdf(x) + @stats.hypsecant_sf(x), 1.0),
    )
  }
  for q in [0.05, 0.25, 0.5, 0.75, 0.95] {
    @test.assert_eq(
      true,
      _hs_close(@stats.hypsecant_cdf(@stats.hypsecant_ppf(q)), q),
    )
    @test.assert_eq(
      true,
      _hs_close(@stats.hypsecant_sf(@stats.hypsecant_isf(q)), q),
    )
    @test.assert_eq(
      true,
      _hs_close(@stats.hypsecant_cdf(@stats.hypsecant_isf(q)), 1.0 - q),
    )
  }
}

///|
test "hypersecant boundaries and quantile monotonicity" {
  @test.assert_eq(@stats.hypsecant_cdf(0.0), 0.5)
  @test.assert_eq(@stats.hypsecant_pdf(0.0), 0.5)
  @test.assert_eq(@stats.hypsecant_sf(0.0), 0.5)
  @test.assert_eq(@stats.hypsecant_ppf(0.0), -1.0 / 0.0)
  @test.assert_eq(@stats.hypsecant_ppf(1.0), 1.0 / 0.0)
  @test.assert_eq(@stats.hypsecant_isf(0.0), 1.0 / 0.0)
  @test.assert_eq(@stats.hypsecant_isf(1.0), -1.0 / 0.0)
  // cdf 远端：-100 仍为正的小量，+100 已舍入到 1，sf(+100) 仍为正的小量。
  @test.assert_eq(@stats.hypsecant_cdf(-100.0) > 0.0, true)
  @test.assert_eq(@stats.hypsecant_sf(100.0) > 0.0, true)
  @test.assert_eq(@stats.hypsecant_cdf(100.0), 1.0)
  // 分位函数单调递增。
  let mut prev = @stats.hypsecant_ppf(0.05)
  for i in 1..<=18 {
    let q = 0.05 + 0.05 * i.to_double()
    let cur = @stats.hypsecant_ppf(q)
    @test.assert_eq(cur >= prev, true)
    prev = cur
  }
}

///|
test "hypersecant cdf and sf match closed-form at classic points" {
  // x = 1 时 cdf = 1/2 + atan(tanh(pi/4))? 用直接式核对镜像两侧连续。
  for x in [0.1, 0.5, 1.0, 2.0] {
    let u = x * 1.57079632679489662
    let c = 0.636619772367581343 * @math.atan(@math.exp(u))
    let s = 0.636619772367581343 * @math.atan(@math.exp(-u))
    @test.assert_eq(true, _hs_close(@stats.hypsecant_cdf(x), c))
    @test.assert_eq(true, _hs_close(@stats.hypsecant_sf(x), s))
    @test.assert_eq(true, _hs_close(@stats.hypsecant_cdf(x), 1.0 - s))
    @test.assert_eq(true, _hs_close(@stats.hypsecant_sf(x), 1.0 - c))
  }
}

///|
test "hypersecant rejections" {
  let bad_qs = [-0.1, 1.5, -1.0, 2.0]
  for q in bad_qs {
    let mut raised = false
    try @stats.hypsecant_ppf(q) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.hypsecant_isf(q) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
  }
}
