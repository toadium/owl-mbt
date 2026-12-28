///|
/// 非对称拉普拉斯分布的黄金值（mpmath dps=60）、kappa=1 退化与镜像对称互校。

///|
fn _la_close(got : Double, gold : Double) -> Bool {
  (got - gold).abs() <= 1.0e-11 * (1.0 + gold.abs())
}

///|
test "laplace asymmetric kappa=2 golden values" {
  let xs = [-1.5, -0.5, 0.0, 0.5, 1.5]
  let pdfs = [
    0.188946621096405883, 0.311520313228561947, 0.4, 0.147151776468576929, 0.0199148273471455772,
  ]
  let cdfs = [
    0.377893242192811766, 0.623040626457123895, 0.8, 0.926424111765711536, 0.990042586326427211,
  ]
  let sfs = [
    0.622106757807188234, 0.376959373542876105, 0.2, 0.0735758882342884643, 0.0099574136735727886,
  ]
  for i in 0..<5 {
    @test.assert_eq(
      true,
      _la_close(@stats.laplace_asymmetric_pdf(xs[i], 2.0), pdfs[i]),
    )
    @test.assert_eq(
      true,
      _la_close(@stats.laplace_asymmetric_cdf(xs[i], 2.0), cdfs[i]),
    )
    @test.assert_eq(
      true,
      _la_close(@stats.laplace_asymmetric_sf(xs[i], 2.0), sfs[i]),
    )
  }
}

///|
test "laplace asymmetric kappa=0.5 golden values" {
  let xs = [-1.5, -0.5, 0.0, 0.5, 1.5]
  let pdfs = [
    0.0199148273471455772, 0.147151776468576929, 0.4, 0.311520313228561947, 0.188946621096405883,
  ]
  let cdfs = [
    0.0099574136735727886, 0.0735758882342884643, 0.2, 0.376959373542876105, 0.622106757807188234,
  ]
  let sfs = [
    0.990042586326427211, 0.926424111765711536, 0.8, 0.623040626457123895, 0.377893242192811766,
  ]
  for i in 0..<5 {
    @test.assert_eq(
      true,
      _la_close(@stats.laplace_asymmetric_pdf(xs[i], 0.5), pdfs[i]),
    )
    @test.assert_eq(
      true,
      _la_close(@stats.laplace_asymmetric_cdf(xs[i], 0.5), cdfs[i]),
    )
    @test.assert_eq(
      true,
      _la_close(@stats.laplace_asymmetric_sf(xs[i], 0.5), sfs[i]),
    )
  }
}

///|
test "laplace asymmetric kappa=1 matches laplace distribution" {
  for x in [-1.0, -0.25, 0.0, 0.5, 1.0] {
    @test.assert_eq(
      true,
      _la_close(
        @stats.laplace_asymmetric_pdf(x, 1.0),
        @stats.laplace_pdf(x, 0.0, 1.0),
      ),
    )
    @test.assert_eq(
      true,
      _la_close(
        @stats.laplace_asymmetric_logpdf(x, 1.0),
        @stats.laplace_logpdf(x, 0.0, 1.0),
      ),
    )
    @test.assert_eq(
      true,
      _la_close(
        @stats.laplace_asymmetric_cdf(x, 1.0),
        @stats.laplace_cdf(x, 0.0, 1.0),
      ),
    )
    @test.assert_eq(
      true,
      _la_close(
        @stats.laplace_asymmetric_logcdf(x, 1.0),
        @stats.laplace_logcdf(x, 0.0, 1.0),
      ),
    )
    @test.assert_eq(
      true,
      _la_close(
        @stats.laplace_asymmetric_sf(x, 1.0),
        @stats.laplace_sf(x, 0.0, 1.0),
      ),
    )
    @test.assert_eq(
      true,
      _la_close(
        @stats.laplace_asymmetric_logsf(x, 1.0),
        @stats.laplace_logsf(x, 0.0, 1.0),
      ),
    )
  }
  for q in [0.05, 0.25, 0.5, 0.75, 0.95] {
    @test.assert_eq(
      true,
      _la_close(
        @stats.laplace_asymmetric_ppf(q, 1.0),
        @stats.laplace_ppf(q, 0.0, 1.0),
      ),
    )
    @test.assert_eq(
      true,
      _la_close(
        @stats.laplace_asymmetric_isf(q, 1.0),
        @stats.laplace_isf(q, 0.0, 1.0),
      ),
    )
  }
}

///|
test "laplace asymmetric ppf and isf golden values" {
  let qs = [0.05, 0.25, 0.5, 0.75, 0.95]
  let ppf2 = [
    -5.54517744447956248, -2.32630161961136173, -0.940007258491471107, -0.129077042275142343,
    0.693147180559945309,
  ]
  let isf2 = [
    0.693147180559945309, -0.129077042275142343, -0.940007258491471107, -2.32630161961136173,
    -5.54517744447956248,
  ]
  let ppf05 = [
    -0.693147180559945309, 0.129077042275142343, 0.940007258491471107, 2.32630161961136173,
    5.54517744447956248,
  ]
  let isf05 = [
    5.54517744447956248, 2.32630161961136173, 0.940007258491471107, 0.129077042275142343,
    -0.693147180559945309,
  ]
  for i in 0..<5 {
    @test.assert_eq(
      true,
      _la_close(@stats.laplace_asymmetric_ppf(qs[i], 2.0), ppf2[i]),
    )
    @test.assert_eq(
      true,
      _la_close(@stats.laplace_asymmetric_isf(qs[i], 2.0), isf2[i]),
    )
    @test.assert_eq(
      true,
      _la_close(@stats.laplace_asymmetric_ppf(qs[i], 0.5), ppf05[i]),
    )
    @test.assert_eq(
      true,
      _la_close(@stats.laplace_asymmetric_isf(qs[i], 0.5), isf05[i]),
    )
  }
}

///|
test "laplace asymmetric log entries are logs of the levels" {
  let cases = [
    (2.0, -1.5),
    (2.0, 1.5),
    (0.5, -1.5),
    (0.5, 1.5),
    (1.0, -1.0),
    (1.0, 1.0),
    (2.0, 0.0),
    (0.5, 0.0),
  ]
  for (k, x) in cases {
    @test.assert_eq(
      true,
      _la_close(
        @stats.laplace_asymmetric_logpdf(x, k),
        @math.ln(@stats.laplace_asymmetric_pdf(x, k)),
      ),
    )
    @test.assert_eq(
      true,
      _la_close(
        @stats.laplace_asymmetric_logcdf(x, k),
        @math.ln(@stats.laplace_asymmetric_cdf(x, k)),
      ),
    )
    @test.assert_eq(
      true,
      _la_close(
        @stats.laplace_asymmetric_logsf(x, k),
        @math.ln(@stats.laplace_asymmetric_sf(x, k)),
      ),
    )
  }
  // 远处右尾 logsf 仍有限，走线性反对数不经 1-cdf。
  @test.assert_eq(
    true,
    _la_close(
      @stats.laplace_asymmetric_logsf(20.0, 2.0),
      -40.0 - @maths.log1p(4.0),
    ),
  )
}

///|
test "laplace asymmetric mirror symmetry in kappa" {
  for k in [2.0, 0.5, 1.5, 0.3] {
    for x in [-2.0, -0.5, 0.0, 0.5, 2.0] {
      @test.assert_eq(
        true,
        _la_close(
          @stats.laplace_asymmetric_cdf(x, k) +
          @stats.laplace_asymmetric_cdf(-x, 1.0 / k),
          1.0,
        ),
      )
      @test.assert_eq(
        true,
        _la_close(
          @stats.laplace_asymmetric_pdf(x, k),
          @stats.laplace_asymmetric_pdf(-x, 1.0 / k),
        ),
      )
    }
    for q in [0.05, 0.25, 0.5, 0.75, 0.95] {
      @test.assert_eq(
        true,
        _la_close(
          @stats.laplace_asymmetric_ppf(q, k),
          -@stats.laplace_asymmetric_ppf(1.0 - q, 1.0 / k),
        ),
      )
      @test.assert_eq(
        true,
        _la_close(
          @stats.laplace_asymmetric_cdf(@stats.laplace_asymmetric_ppf(q, k), k),
          q,
        ),
      )
      @test.assert_eq(
        true,
        _la_close(
          @stats.laplace_asymmetric_sf(@stats.laplace_asymmetric_isf(q, k), k),
          q,
        ),
      )
      @test.assert_eq(
        true,
        _la_close(
          @stats.laplace_asymmetric_isf(q, k),
          @stats.laplace_asymmetric_ppf(1.0 - q, k),
        ),
      )
      @test.assert_eq(
        true,
        _la_close(
          @stats.laplace_asymmetric_cdf(@stats.laplace_asymmetric_isf(q, k), k),
          1.0 - q,
        ),
      )
    }
  }
}

///|
test "laplace asymmetric boundaries and endpoints" {
  // 左尾远端正向收敛，右尾远端 sf 衰减到 0。
  @test.assert_eq(@stats.laplace_asymmetric_cdf(-50.0, 2.0) < 1.0e-4, true)
  @test.assert_eq(@stats.laplace_asymmetric_sf(50.0, 2.0) < 1.0e-40, true)
  @test.assert_eq(@stats.laplace_asymmetric_logsf(-50.0, 2.0) < 0.0, true)
  @test.assert_eq(_la_close(@stats.laplace_asymmetric_pdf(0.0, 2.0), 0.4), true)
  @test.assert_eq(@stats.laplace_asymmetric_ppf(0.0, 2.0), -1.0 / 0.0)
  @test.assert_eq(@stats.laplace_asymmetric_ppf(1.0, 2.0), 1.0 / 0.0)
  @test.assert_eq(@stats.laplace_asymmetric_isf(0.0, 2.0), 1.0 / 0.0)
  @test.assert_eq(@stats.laplace_asymmetric_isf(1.0, 2.0), -1.0 / 0.0)
  @test.assert_eq(@stats.laplace_asymmetric_ppf(0.0, 0.5), -1.0 / 0.0)
  @test.assert_eq(@stats.laplace_asymmetric_ppf(1.0, 0.5), 1.0 / 0.0)
  // 单调性：cdf 在远离分界点处递增。
  let mut prev = @stats.laplace_asymmetric_cdf(-5.0, 2.0)
  for i in 1..<=20 {
    let x = -5.0 + 0.5 * i.to_double()
    let cur = @stats.laplace_asymmetric_cdf(x, 2.0)
    @test.assert_eq(cur >= prev, true)
    prev = cur
  }
}

///|
test "laplace asymmetric rejections" {
  let bad_kappas = [0.0, -1.0, -0.5]
  for k in bad_kappas {
    let mut raised = false
    try @stats.laplace_asymmetric_pdf(0.5, k) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.laplace_asymmetric_logpdf(0.5, k) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.laplace_asymmetric_cdf(0.5, k) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.laplace_asymmetric_logcdf(0.5, k) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.laplace_asymmetric_sf(0.5, k) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.laplace_asymmetric_logsf(0.5, k) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.laplace_asymmetric_ppf(0.5, k) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.laplace_asymmetric_isf(0.5, k) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
  }
  // 端点也在参数校验之后，坏 kappa 必须抛错。
  let mut raised = false
  try @stats.laplace_asymmetric_ppf(0.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  raised = false
  try @stats.laplace_asymmetric_isf(1.0, -1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(raised, true)
  // q 越界拒收。
  for q in [-0.1, 1.5] {
    raised = false
    try @stats.laplace_asymmetric_ppf(q, 2.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
    raised = false
    try @stats.laplace_asymmetric_isf(q, 2.0) catch {
      _ => raised = true
    } noraise {
      _ => ()
    }
    @test.assert_eq(raised, true)
  }
}
