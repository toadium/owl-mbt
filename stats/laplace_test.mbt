///|
/// 拉普拉斯分布 Laplace(mu, b) 的 pdf/logpdf/cdf/logcdf/ppf/sf/logsf/isf 黄金值回归。
/// 黄金值由 mpmath（40 位十进制）算得；容差 1e-13（绝对值）。

///|
fn _laplace_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "laplace pdf and logpdf match golden values" {
  // Laplace(2, 1.5)
  @test.assert_eq(
    true,
    _laplace_close(@stats.laplace_pdf(3.2, 2.0, 1.5), 0.1497763213724072),
  )
  @test.assert_eq(
    true,
    _laplace_close(@stats.laplace_pdf(0.5, 2.0, 1.5), 0.12262648039048077),
  )
  @test.assert_eq(
    true,
    _laplace_close(@stats.laplace_pdf(2.0, 2.0, 1.5), 0.3333333333333333),
  )
  @test.assert_eq(
    true,
    _laplace_close(@stats.laplace_logpdf(3.2, 2.0, 1.5), -1.8986122886681098),
  )
  @test.assert_eq(
    true,
    _laplace_close(@stats.laplace_logpdf(0.5, 2.0, 1.5), -2.0986122886681098),
  )
  @test.assert_eq(
    true,
    _laplace_close(@stats.laplace_logpdf(-1.0, 2.0, 1.5), -3.0986122886681098),
  )
  // 对称性：pdf(mu - d) = pdf(mu + d)
  @test.assert_eq(
    true,
    _laplace_close(
      @stats.laplace_pdf(0.5, 2.0, 1.5),
      @stats.laplace_pdf(3.5, 2.0, 1.5),
    ),
  )
  // logpdf 与 pdf 互为指数关系
  @test.assert_eq(
    true,
    _laplace_close(
      @math.exp(@stats.laplace_logpdf(6.5, 2.0, 1.5)),
      @stats.laplace_pdf(6.5, 2.0, 1.5),
    ),
  )
}

///|
test "laplace cdf logcdf sf logsf match golden values" {
  @test.assert_eq(
    true,
    _laplace_close(@stats.laplace_cdf(3.2, 2.0, 1.5), 0.7753355179413892),
  )
  @test.assert_eq(
    true,
    _laplace_close(@stats.laplace_cdf(0.5, 2.0, 1.5), 0.18393972058572116),
  )
  @test.assert_eq(
    true,
    _laplace_close(@stats.laplace_cdf(-1.0, 2.0, 1.5), 0.06766764161830635),
  )
  @test.assert_eq(true, _laplace_close(@stats.laplace_cdf(2.0, 2.0, 1.5), 0.5))
  @test.assert_eq(
    true,
    _laplace_close(@stats.laplace_sf(3.2, 2.0, 1.5), 0.2246644820586108),
  )
  @test.assert_eq(
    true,
    _laplace_close(@stats.laplace_sf(0.5, 2.0, 1.5), 0.8160602794142788),
  )
  @test.assert_eq(
    true,
    _laplace_close(@stats.laplace_sf(6.5, 2.0, 1.5), 0.024893534183931972),
  )
  @test.assert_eq(
    true,
    _laplace_close(@stats.laplace_logcdf(3.2, 2.0, 1.5), -0.25445941693838917),
  )
  @test.assert_eq(
    true,
    _laplace_close(@stats.laplace_logcdf(0.5, 2.0, 1.5), -1.6931471805599454),
  )
  @test.assert_eq(
    true,
    _laplace_close(@stats.laplace_logsf(3.2, 2.0, 1.5), -1.4931471805599453),
  )
  @test.assert_eq(
    true,
    _laplace_close(@stats.laplace_logsf(0.5, 2.0, 1.5), -0.20326705491519533),
  )
  // 两侧互补：cdf + sf = 1，logcdf 与 ln(cdf) 一致
  @test.assert_eq(
    true,
    _laplace_close(
      @stats.laplace_cdf(4.4, 2.0, 1.5) + @stats.laplace_sf(4.4, 2.0, 1.5),
      1.0,
    ),
  )
  @test.assert_eq(
    true,
    _laplace_close(
      @stats.laplace_logcdf(10.0, 2.0, 1.5),
      @math.ln(@stats.laplace_cdf(10.0, 2.0, 1.5)),
    ),
  )
  @test.assert_eq(
    true,
    _laplace_close(
      @stats.laplace_logsf(-6.0, 2.0, 1.5),
      @math.ln(@stats.laplace_sf(-6.0, 2.0, 1.5)),
    ),
  )
}

///|
test "laplace ppf and isf invert cdf" {
  @test.assert_eq(
    true,
    _laplace_close(@stats.laplace_ppf(0.25, 2.0, 1.5), 0.960279229160082),
  )
  @test.assert_eq(true, _laplace_close(@stats.laplace_ppf(0.5, 2.0, 1.5), 2.0))
  @test.assert_eq(
    true,
    _laplace_close(@stats.laplace_ppf(0.75, 2.0, 1.5), 3.039720770839918),
  )
  @test.assert_eq(
    true,
    _laplace_close(@stats.laplace_ppf(0.9, 2.0, 1.5), 4.414156868651151),
  )
  @test.assert_eq(
    true,
    _laplace_close(@stats.laplace_isf(0.25, 2.0, 1.5), 3.039720770839918),
  )
  @test.assert_eq(true, _laplace_close(@stats.laplace_isf(0.5, 2.0, 1.5), 2.0))
  @test.assert_eq(
    true,
    _laplace_close(@stats.laplace_isf(0.9, 2.0, 1.5), -0.41415686865115056),
  )
  @test.assert_eq(
    true,
    _laplace_close(@stats.laplace_isf(0.1, 2.0, 1.5), 4.414156868651151),
  )
  // 端点：ppf 取 -inf / +inf，isf 取 +inf / -inf
  @test.assert_eq(true, @stats.laplace_ppf(0.0, 2.0, 1.5).is_inf())
  @test.assert_eq(true, @stats.laplace_ppf(1.0, 2.0, 1.5).is_inf())
  @test.assert_eq(true, @stats.laplace_isf(0.0, 2.0, 1.5).is_inf())
  @test.assert_eq(true, @stats.laplace_isf(1.0, 2.0, 1.5).is_inf())
  // round-trip：ppf(cdf(x)) = x，isf(sf(x)) = x
  @test.assert_eq(
    true,
    _laplace_close(
      @stats.laplace_ppf(@stats.laplace_cdf(4.7, 2.0, 1.5), 2.0, 1.5),
      4.7,
    ),
  )
  @test.assert_eq(
    true,
    _laplace_close(
      @stats.laplace_isf(@stats.laplace_sf(0.3, 2.0, 1.5), 2.0, 1.5),
      0.3,
    ),
  )
  // 分位点互反：isf(p) = ppf(1 - p)
  @test.assert_eq(
    true,
    _laplace_close(
      @stats.laplace_isf(0.35, 2.0, 1.5),
      @stats.laplace_ppf(0.65, 2.0, 1.5),
    ),
  )
}

///|
test "laplace functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.laplace_pdf(0.0, 0.0, 0.0) |> ignore },
    fn() raise { @stats.laplace_logpdf(0.0, 0.0, -1.0) |> ignore },
    fn() raise { @stats.laplace_cdf(0.0, 0.0, 0.0) |> ignore },
    fn() raise { @stats.laplace_logcdf(0.0, 1.0, -2.0) |> ignore },
    fn() raise { @stats.laplace_sf(0.0, 0.0, 0.0) |> ignore },
    fn() raise { @stats.laplace_logsf(0.0, 1.0, -0.5) |> ignore },
    fn() raise { @stats.laplace_ppf(0.5, 0.0, 0.0) |> ignore },
    fn() raise { @stats.laplace_isf(0.5, 1.0, -3.0) |> ignore },
    fn() raise { @stats.laplace_ppf(-0.1, 0.0, 1.0) |> ignore },
    fn() raise { @stats.laplace_ppf(1.5, 0.0, 1.0) |> ignore },
    fn() raise { @stats.laplace_isf(-0.1, 0.0, 1.0) |> ignore },
    fn() raise { @stats.laplace_isf(1.5, 0.0, 1.0) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
