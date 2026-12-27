///|
/// Balding–Nichols 分布的黄金值（mpmath dps=60）与 Beta 映射互校。

///|
fn _bn_close(got : Double, gold : Double) -> Bool {
  (got - gold).abs() <= 1.0e-11 * (1.0 + gold.abs())
}

///|
test "balding nichols p=0.2 fst=0.1 golden values" {
  @test.assert_eq(
    true,
    _bn_close(@stats.balding_nichols_cdf(0.05, 0.2, 0.1), 0.0853320122389579575),
  )
  @test.assert_eq(
    true,
    _bn_close(@stats.balding_nichols_pdf(0.05, 0.2, 0.1), 2.72981666625873788),
  )
  @test.assert_eq(
    true,
    _bn_close(@stats.balding_nichols_sf(0.05, 0.2, 0.1), 0.914667987761042042),
  )
  @test.assert_eq(
    true,
    _bn_close(@stats.balding_nichols_cdf(0.2, 0.2, 0.1), 0.567286338308057238),
  )
  @test.assert_eq(
    true,
    _bn_close(@stats.balding_nichols_pdf(0.2, 0.2, 0.1), 2.85136648466509215),
  )
  @test.assert_eq(
    true,
    _bn_close(@stats.balding_nichols_cdf(0.5, 0.2, 0.1), 0.975499741025212681),
  )
  @test.assert_eq(
    true,
    _bn_close(@stats.balding_nichols_sf(0.5, 0.2, 0.1), 0.0245002589747873185),
  )
  @test.assert_eq(
    true,
    _bn_close(@stats.balding_nichols_cdf(0.8, 0.2, 0.1), 0.99995449727603368),
  )
  @test.assert_eq(
    true,
    _bn_close(
      @stats.balding_nichols_sf(0.8, 0.2, 0.1),
      0.0000455027239663197999,
    ),
  )
}

///|
test "balding nichols p=0.6 fst=0.25 golden values" {
  @test.assert_eq(
    true,
    _bn_close(
      @stats.balding_nichols_cdf(0.05, 0.6, 0.25),
      0.00587501524281910806,
    ),
  )
  @test.assert_eq(
    true,
    _bn_close(@stats.balding_nichols_pdf(0.05, 0.6, 0.25), 0.210716988146640675),
  )
  @test.assert_eq(
    true,
    _bn_close(@stats.balding_nichols_cdf(0.2, 0.6, 0.25), 0.0697425110941051707),
  )
  @test.assert_eq(
    true,
    _bn_close(@stats.balding_nichols_pdf(0.2, 0.6, 0.25), 0.617192755201189135),
  )
  @test.assert_eq(
    true,
    _bn_close(@stats.balding_nichols_cdf(0.5, 0.6, 0.25), 0.3443964128506209),
  )
  @test.assert_eq(
    true,
    _bn_close(@stats.balding_nichols_pdf(0.5, 0.6, 0.25), 1.16936160473579879),
  )
  @test.assert_eq(
    true,
    _bn_close(@stats.balding_nichols_cdf(0.8, 0.6, 0.25), 0.742507302790272111),
  )
  @test.assert_eq(
    true,
    _bn_close(@stats.balding_nichols_sf(0.8, 0.6, 0.25), 0.257492697209727889),
  )
}

///|
test "balding nichols p=0.05 fst=0.05 golden values" {
  @test.assert_eq(
    true,
    _bn_close(
      @stats.balding_nichols_cdf(0.05, 0.05, 0.05),
      0.625745448641374155,
    ),
  )
  @test.assert_eq(
    true,
    _bn_close(@stats.balding_nichols_pdf(0.05, 0.05, 0.05), 7.32615427621195353),
  )
  @test.assert_eq(
    true,
    _bn_close(@stats.balding_nichols_sf(0.05, 0.05, 0.05), 0.374254551358625845),
  )
  @test.assert_eq(
    true,
    _bn_close(@stats.balding_nichols_cdf(0.2, 0.05, 0.05), 0.983967037245721701),
  )
  @test.assert_eq(
    true,
    _bn_close(@stats.balding_nichols_pdf(0.2, 0.05, 0.05), 0.3649806736167666),
  )
  @test.assert_eq(
    true,
    _bn_close(@stats.balding_nichols_cdf(0.5, 0.05, 0.05), 0.999996811890049989),
  )
  @test.assert_eq(
    true,
    _bn_close(
      @stats.balding_nichols_sf(0.5, 0.05, 0.05),
      3.18810995001056066e-6,
    ),
  )
  @test.assert_eq(
    true,
    _bn_close(
      @stats.balding_nichols_sf(0.8, 0.05, 0.05),
      2.04793131985120506e-13,
    ),
  )
}

///|
test "balding nichols ppf and isf golden values" {
  @test.assert_eq(
    true,
    _bn_close(@stats.balding_nichols_ppf(0.05, 0.2, 0.1), 0.0360148515187658199),
  )
  @test.assert_eq(
    true,
    _bn_close(@stats.balding_nichols_isf(0.05, 0.2, 0.1), 0.442033035178460529),
  )
  @test.assert_eq(
    true,
    _bn_close(@stats.balding_nichols_ppf(0.5, 0.2, 0.1), 0.177330036582337912),
  )
  @test.assert_eq(
    true,
    _bn_close(@stats.balding_nichols_ppf(0.05, 0.6, 0.25), 0.165772578189177883),
  )
  @test.assert_eq(
    true,
    _bn_close(@stats.balding_nichols_isf(0.05, 0.6, 0.25), 0.95191484234246426),
  )
  @test.assert_eq(
    true,
    _bn_close(@stats.balding_nichols_ppf(0.5, 0.6, 0.25), 0.624615788695507618),
  )
  @test.assert_eq(
    true,
    _bn_close(
      @stats.balding_nichols_ppf(0.05, 0.05, 0.05),
      0.00236748991513913084,
    ),
  )
  @test.assert_eq(
    true,
    _bn_close(
      @stats.balding_nichols_isf(0.05, 0.05, 0.05),
      0.148520342195801358,
    ),
  )
  @test.assert_eq(
    true,
    _bn_close(
      @stats.balding_nichols_ppf(0.95, 0.05, 0.05),
      0.148520342195801358,
    ),
  )
}

///|
test "balding nichols matches beta with mapped shapes" {
  let cases = [(0.2, 0.1), (0.6, 0.25), (0.05, 0.05), (0.9, 0.4)]
  for (p, fst) in cases {
    let a = p * (1.0 - fst) / fst
    let b = (1.0 - p) * (1.0 - fst) / fst
    for x in [0.05, 0.25, 0.5, 0.75, 0.95] {
      @test.assert_eq(
        true,
        _bn_close(
          @stats.balding_nichols_cdf(x, p, fst),
          @stats.beta_cdf(x, a, b),
        ),
      )
      @test.assert_eq(
        true,
        _bn_close(
          @stats.balding_nichols_pdf(x, p, fst),
          @stats.beta_pdf(x, a, b),
        ),
      )
      @test.assert_eq(
        true,
        _bn_close(@stats.balding_nichols_sf(x, p, fst), @stats.beta_sf(x, a, b)),
      )
    }
    for q in [0.05, 0.5, 0.95] {
      @test.assert_eq(
        true,
        _bn_close(
          @stats.balding_nichols_ppf(q, p, fst),
          @stats.beta_ppf(q, a, b),
        ),
      )
      @test.assert_eq(
        true,
        _bn_close(
          @stats.balding_nichols_isf(q, p, fst),
          @stats.beta_isf(q, a, b),
        ),
      )
    }
  }
}

///|
test "balding nichols log entries are logs of the levels" {
  let cases = [(0.2, 0.1), (0.6, 0.25), (0.05, 0.05)]
  for (p, fst) in cases {
    for x in [0.05, 0.25, 0.5, 0.75, 0.95] {
      @test.assert_eq(
        true,
        _bn_close(
          @stats.balding_nichols_logpdf(x, p, fst),
          @math.ln(@stats.balding_nichols_pdf(x, p, fst)),
        ),
      )
      @test.assert_eq(
        true,
        _bn_close(
          @stats.balding_nichols_logcdf(x, p, fst),
          @math.ln(@stats.balding_nichols_cdf(x, p, fst)),
        ),
      )
      @test.assert_eq(
        true,
        _bn_close(
          @stats.balding_nichols_logsf(x, p, fst),
          @math.ln(@stats.balding_nichols_sf(x, p, fst)),
        ),
      )
    }
  }
}

///|
test "balding nichols tails conserve mass and round-trip" {
  let cases = [(0.2, 0.1), (0.6, 0.25), (0.05, 0.05)]
  for (p, fst) in cases {
    for x in [0.05, 0.25, 0.5, 0.75, 0.95] {
      @test.assert_eq(
        true,
        _bn_close(
          @stats.balding_nichols_cdf(x, p, fst) +
          @stats.balding_nichols_sf(x, p, fst),
          1.0,
        ),
      )
    }
    for q in [0.05, 0.25, 0.5, 0.75, 0.95] {
      @test.assert_eq(
        true,
        _bn_close(
          @stats.balding_nichols_cdf(
            @stats.balding_nichols_ppf(q, p, fst),
            p,
            fst,
          ),
          q,
        ),
      )
      @test.assert_eq(
        true,
        _bn_close(
          @stats.balding_nichols_sf(
            @stats.balding_nichols_isf(q, p, fst),
            p,
            fst,
          ),
          q,
        ),
      )
      @test.assert_eq(
        true,
        _bn_close(
          @stats.balding_nichols_isf(q, p, fst),
          @stats.balding_nichols_ppf(1.0 - q, p, fst),
        ),
      )
    }
  }
}

///|
test "balding nichols support boundary and rejections" {
  // 支撑端点与外部取值继承 Beta。
  @test.assert_eq(@stats.balding_nichols_cdf(0.0, 0.2, 0.1), 0.0)
  @test.assert_eq(@stats.balding_nichols_cdf(-0.5, 0.2, 0.1), 0.0)
  @test.assert_eq(@stats.balding_nichols_cdf(1.0, 0.2, 0.1), 1.0)
  @test.assert_eq(@stats.balding_nichols_cdf(1.5, 0.2, 0.1), 1.0)
  @test.assert_eq(@stats.balding_nichols_sf(0.0, 0.2, 0.1), 1.0)
  @test.assert_eq(@stats.balding_nichols_sf(1.0, 0.2, 0.1), 0.0)
  @test.assert_eq(@stats.balding_nichols_pdf(-0.5, 0.2, 0.1), 0.0)
  @test.assert_eq(@stats.balding_nichols_pdf(1.5, 0.2, 0.1), 0.0)
  @test.assert_eq(@stats.balding_nichols_logcdf(-0.5, 0.2, 0.1), -1.0 / 0.0)
  @test.assert_eq(@stats.balding_nichols_logsf(1.5, 0.2, 0.1), -1.0 / 0.0)
  @test.assert_eq(@stats.balding_nichols_logpdf(-0.5, 0.2, 0.1), -1.0 / 0.0)
  @test.assert_eq(@stats.balding_nichols_ppf(0.0, 0.2, 0.1), 0.0)
  @test.assert_eq(@stats.balding_nichols_ppf(1.0, 0.2, 0.1), 1.0)
  @test.assert_eq(@stats.balding_nichols_isf(0.0, 0.2, 0.1), 1.0)
  @test.assert_eq(@stats.balding_nichols_isf(1.0, 0.2, 0.1), 0.0)
  // p 的边界：0、1 与区间外都必须拒绝（端点在映射前就应抛错）。
  let bad_ps = [0.0, 1.0, -0.2, 1.2]
  for p in bad_ps {
    let mut raised = false
    try @stats.balding_nichols_ppf(0.0, p, 0.1) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
  }
  // fst 的边界：0、1 与区间外都必须拒绝。
  let bad_fsts = [0.0, 1.0, -0.1, 1.5]
  for fst in bad_fsts {
    let mut raised = false
    try @stats.balding_nichols_pdf(0.5, 0.2, fst) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
  }
}
