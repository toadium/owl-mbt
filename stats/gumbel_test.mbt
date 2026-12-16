///|
/// Gumbel 分布 Gumbel(mu, beta) 的 pdf/logpdf/cdf/logcdf/ppf/sf/logsf/isf 黄金值回归。
/// 黄金值由 mpmath（40 位十进制）算得；容差 1e-13（绝对值）。

///|
fn _gumbel_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "gumbel pdf and logpdf match golden values" {
  // Gumbel(mu = 1, beta = 2)
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_pdf(-2.0, 1.0, 2.0), 0.02535355680499036),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_pdf(0.0, 1.0, 2.0), 0.1585209605389711),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_pdf(1.0, 1.0, 2.0), 0.18393972058572117),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_pdf(3.0, 1.0, 2.0), 0.12732319002179126),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_pdf(6.0, 1.0, 2.0), 0.03780808995871326),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_logpdf(-2.0, 1.0, 2.0), -3.67483625089801),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_logpdf(1.0, 1.0, 2.0), -1.6931471805599454),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_logpdf(6.0, 1.0, 2.0), -3.275232179183844),
  )
  // 远端：pdf 与 logpdf 仍有限
  @test.assert_eq(true, @stats.gumbel_logpdf(-30.0, 1.0, 2.0).is_finite())
  @test.assert_eq(true, @stats.gumbel_pdf(-30.0, 1.0, 2.0).abs() < 1.0e-5)
}

///|
test "gumbel cdf and logcdf match golden values" {
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_cdf(-2.0, 1.0, 2.0), 0.011314286380459623),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_cdf(0.0, 1.0, 2.0), 0.19229564554796493),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_cdf(1.0, 1.0, 2.0), 0.36787944117144233),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_cdf(3.0, 1.0, 2.0), 0.6922006275553464),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_cdf(6.0, 1.0, 2.0), 0.9211936551755158),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_logcdf(-2.0, 1.0, 2.0), -4.481689070338065),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_logcdf(0.0, 1.0, 2.0), -1.6487212707001282),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_logcdf(1.0, 1.0, 2.0), -1.0),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_logcdf(3.0, 1.0, 2.0), -0.36787944117144233),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_logcdf(6.0, 1.0, 2.0), -0.0820849986238988),
  )
  // 左尾：logcdf 用 -u，cdf 已下溢但 logcdf 仍有限
  @test.assert_eq(true, @stats.gumbel_logcdf(-40.0, 1.0, 2.0).is_finite())
  @test.assert_eq(true, _gumbel_close(@stats.gumbel_cdf(-40.0, 1.0, 2.0), 0.0))
}

///|
test "gumbel sf and logsf match golden values" {
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_sf(-2.0, 1.0, 2.0), 0.9886857136195404),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_sf(0.0, 1.0, 2.0), 0.8077043544520351),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_sf(1.0, 1.0, 2.0), 0.6321205588285577),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_sf(3.0, 1.0, 2.0), 0.30779937244465365),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_sf(6.0, 1.0, 2.0), 0.07880634482448418),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_logsf(-2.0, 1.0, 2.0), -0.01137877984508326),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_logsf(0.0, 1.0, 2.0), -0.21355918537343414),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_logsf(1.0, 1.0, 2.0), -0.4586751453870819),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_logsf(3.0, 1.0, 2.0), -1.1783070964207178),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_logsf(6.0, 1.0, 2.0), -2.5407617672824996),
  )
  // 远右尾：u 很小，走 ln(-expm1(-u)) 一支
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_logsf(12.0, 1.0, 2.0), -5.502042689815129),
  )
  // 互补与对数一致
  @test.assert_eq(
    true,
    _gumbel_close(
      @stats.gumbel_cdf(2.7, 1.0, 2.0) + @stats.gumbel_sf(2.7, 1.0, 2.0),
      1.0,
    ),
  )
  @test.assert_eq(
    true,
    _gumbel_close(
      @stats.gumbel_logsf(-1.7, 1.0, 2.0),
      @math.ln(@stats.gumbel_sf(-1.7, 1.0, 2.0)),
    ),
  )
  @test.assert_eq(
    true,
    _gumbel_close(
      @stats.gumbel_logcdf(4.4, 1.0, 2.0),
      @math.ln(@stats.gumbel_cdf(4.4, 1.0, 2.0)),
    ),
  )
}

///|
test "gumbel ppf and isf invert cdf" {
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_ppf(0.1, 1.0, 2.0), -0.6680648904959116),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_ppf(0.25, 1.0, 2.0), 0.34673148004343804),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_ppf(0.5, 1.0, 2.0), 1.7330258411633287),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_ppf(0.75, 1.0, 2.0), 3.4917986474144764),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_ppf(0.9, 1.0, 2.0), 5.5007346546248905),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_isf(0.1, 1.0, 2.0), 5.5007346546248905),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_isf(0.25, 1.0, 2.0), 3.4917986474144764),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_isf(0.5, 1.0, 2.0), 1.7330258411633287),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_isf(0.75, 1.0, 2.0), 0.34673148004343804),
  )
  @test.assert_eq(
    true,
    _gumbel_close(@stats.gumbel_isf(0.9, 1.0, 2.0), -0.6680648904959116),
  )
  // 端点：ppf(0) = -inf、ppf(1) = +inf；isf(0) = +inf、isf(1) = -inf
  @test.assert_eq(true, @stats.gumbel_ppf(0.0, 1.0, 2.0).is_inf())
  @test.assert_eq(true, @stats.gumbel_ppf(0.0, 1.0, 2.0) < 0.0)
  @test.assert_eq(true, @stats.gumbel_ppf(1.0, 1.0, 2.0).is_inf())
  @test.assert_eq(true, @stats.gumbel_ppf(1.0, 1.0, 2.0) > 0.0)
  @test.assert_eq(true, @stats.gumbel_isf(0.0, 1.0, 2.0).is_inf())
  @test.assert_eq(true, @stats.gumbel_isf(0.0, 1.0, 2.0) > 0.0)
  @test.assert_eq(true, @stats.gumbel_isf(1.0, 1.0, 2.0).is_inf())
  @test.assert_eq(true, @stats.gumbel_isf(1.0, 1.0, 2.0) < 0.0)
  // round-trip
  @test.assert_eq(
    true,
    _gumbel_close(
      @stats.gumbel_ppf(@stats.gumbel_cdf(3.3, 1.0, 2.0), 1.0, 2.0),
      3.3,
    ),
  )
  @test.assert_eq(
    true,
    _gumbel_close(
      @stats.gumbel_isf(@stats.gumbel_sf(-0.4, 1.0, 2.0), 1.0, 2.0),
      -0.4,
    ),
  )
  // 定义一致性：isf(p) = ppf(1 - p)
  @test.assert_eq(
    true,
    _gumbel_close(
      @stats.gumbel_isf(0.3, 1.0, 2.0),
      @stats.gumbel_ppf(0.7, 1.0, 2.0),
    ),
  )
}

///|
test "gumbel functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.gumbel_pdf(0.0, 1.0, 0.0) |> ignore },
    fn() raise { @stats.gumbel_logpdf(0.0, 1.0, -1.0) |> ignore },
    fn() raise { @stats.gumbel_cdf(0.0, 1.0, 0.0) |> ignore },
    fn() raise { @stats.gumbel_logcdf(0.0, 1.0, -2.0) |> ignore },
    fn() raise { @stats.gumbel_sf(0.0, 1.0, 0.0) |> ignore },
    fn() raise { @stats.gumbel_logsf(0.0, 1.0, -0.5) |> ignore },
    fn() raise { @stats.gumbel_ppf(0.5, 1.0, 0.0) |> ignore },
    fn() raise { @stats.gumbel_isf(0.5, 1.0, -3.0) |> ignore },
    fn() raise { @stats.gumbel_ppf(-0.1, 1.0, 2.0) |> ignore },
    fn() raise { @stats.gumbel_ppf(1.5, 1.0, 2.0) |> ignore },
    fn() raise { @stats.gumbel_isf(-0.1, 1.0, 2.0) |> ignore },
    fn() raise { @stats.gumbel_isf(1.5, 1.0, 2.0) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
