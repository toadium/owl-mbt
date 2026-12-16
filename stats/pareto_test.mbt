///|
/// Pareto 分布 Pareto(alpha, xm) 的 pdf/logpdf/cdf/logcdf/ppf/sf/logsf/isf 黄金值回归。
/// 黄金值由 mpmath（40 位十进制）算得；容差 1e-13（绝对值）。

///|
fn _pareto_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "pareto pdf and logpdf match golden values" {
  // Pareto(alpha = 2.5, xm = 1.5)
  @test.assert_eq(
    true,
    _pareto_close(@stats.pareto_pdf(1.5, 2.5, 1.5), 1.6666666666666667),
  )
  @test.assert_eq(
    true,
    _pareto_close(@stats.pareto_pdf(2.0, 2.5, 1.5), 0.6089241120359334),
  )
  @test.assert_eq(
    true,
    _pareto_close(@stats.pareto_pdf(3.0, 2.5, 1.5), 0.1473139127471974),
  )
  @test.assert_eq(
    true,
    _pareto_close(@stats.pareto_pdf(6.0, 2.5, 1.5), 0.013020833333333334),
  )
  @test.assert_eq(
    true,
    _pareto_close(@stats.pareto_pdf(20.0, 2.5, 1.5), 0.00019255871162291),
  )
  @test.assert_eq(
    true,
    _pareto_close(@stats.pareto_logpdf(1.5, 2.5, 1.5), 0.5108256237659907),
  )
  @test.assert_eq(
    true,
    _pareto_close(@stats.pareto_logpdf(3.0, 2.5, 1.5), -1.9151895081938179),
  )
  @test.assert_eq(
    true,
    _pareto_close(@stats.pareto_logpdf(20.0, 2.5, 1.5), -8.555109455294402),
  )
  // 支撑外：密度与对数密度分别为 0 与 -inf
  @test.assert_eq(true, _pareto_close(@stats.pareto_pdf(1.4, 2.5, 1.5), 0.0))
  @test.assert_eq(true, @stats.pareto_logpdf(1.4, 2.5, 1.5).is_inf())
  @test.assert_eq(true, @stats.pareto_logpdf(1.4, 2.5, 1.5) < 0.0)
}

///|
test "pareto cdf and logcdf match golden values" {
  @test.assert_eq(true, _pareto_close(@stats.pareto_cdf(1.5, 2.5, 1.5), 0.0))
  @test.assert_eq(
    true,
    _pareto_close(@stats.pareto_cdf(2.0, 2.5, 1.5), 0.5128607103712533),
  )
  @test.assert_eq(
    true,
    _pareto_close(@stats.pareto_cdf(3.0, 2.5, 1.5), 0.8232233047033631),
  )
  @test.assert_eq(
    true,
    _pareto_close(@stats.pareto_cdf(6.0, 2.5, 1.5), 0.96875),
  )
  @test.assert_eq(
    true,
    _pareto_close(@stats.pareto_cdf(20.0, 2.5, 1.5), 0.9984595303070167),
  )
  @test.assert_eq(
    true,
    _pareto_close(@stats.pareto_logcdf(3.0, 2.5, 1.5), -0.1945277849706882),
  )
  @test.assert_eq(
    true,
    _pareto_close(@stats.pareto_logcdf(6.0, 2.5, 1.5), -0.0317486983145803),
  )
  @test.assert_eq(
    true,
    _pareto_close(@stats.pareto_logcdf(20.0, 2.5, 1.5), -0.001541657436366),
  )
  // 支撑下界与支撑外
  @test.assert_eq(true, @stats.pareto_logcdf(1.5, 2.5, 1.5).is_inf())
  @test.assert_eq(true, @stats.pareto_logcdf(1.5, 2.5, 1.5) < 0.0)
  @test.assert_eq(true, _pareto_close(@stats.pareto_cdf(1.0, 2.5, 1.5), 0.0))
  @test.assert_eq(true, @stats.pareto_logcdf(1.0, 2.5, 1.5).is_inf())
}

///|
test "pareto sf and logsf match golden values" {
  @test.assert_eq(true, _pareto_close(@stats.pareto_sf(1.5, 2.5, 1.5), 1.0))
  @test.assert_eq(
    true,
    _pareto_close(@stats.pareto_sf(2.0, 2.5, 1.5), 0.4871392896287467),
  )
  @test.assert_eq(
    true,
    _pareto_close(@stats.pareto_sf(3.0, 2.5, 1.5), 0.1767766952966369),
  )
  @test.assert_eq(true, _pareto_close(@stats.pareto_sf(6.0, 2.5, 1.5), 0.03125))
  @test.assert_eq(
    true,
    _pareto_close(@stats.pareto_sf(20.0, 2.5, 1.5), 0.0015404696929833),
  )
  @test.assert_eq(true, _pareto_close(@stats.pareto_logsf(1.5, 2.5, 1.5), 0.0))
  @test.assert_eq(
    true,
    _pareto_close(@stats.pareto_logsf(3.0, 2.5, 1.5), -1.7328679513998633),
  )
  @test.assert_eq(
    true,
    _pareto_close(@stats.pareto_logsf(6.0, 2.5, 1.5), -3.4657359027997265),
  )
  @test.assert_eq(
    true,
    _pareto_close(@stats.pareto_logsf(20.0, 2.5, 1.5), -6.475667913614566),
  )
  // 远右尾：1e6 处 logsf 仍精确，sf 已下溢
  @test.assert_eq(
    true,
    _pareto_close(@stats.pareto_logsf(1.0e6, 2.5, 1.5), -33.525113624640274),
  )
  // 支撑外
  @test.assert_eq(true, _pareto_close(@stats.pareto_sf(1.0, 2.5, 1.5), 1.0))
  @test.assert_eq(true, _pareto_close(@stats.pareto_logsf(1.0, 2.5, 1.5), 0.0))
  // 互补与对数一致
  @test.assert_eq(
    true,
    _pareto_close(
      @stats.pareto_cdf(2.7, 2.5, 1.5) + @stats.pareto_sf(2.7, 2.5, 1.5),
      1.0,
    ),
  )
  @test.assert_eq(
    true,
    _pareto_close(
      @stats.pareto_logsf(2.7, 2.5, 1.5),
      @math.ln(@stats.pareto_sf(2.7, 2.5, 1.5)),
    ),
  )
}

///|
test "pareto ppf and isf invert cdf" {
  @test.assert_eq(
    true,
    _pareto_close(@stats.pareto_ppf(0.1, 2.5, 1.5), 1.564567322265949),
  )
  @test.assert_eq(
    true,
    _pareto_close(@stats.pareto_ppf(0.25, 2.5, 1.5), 1.6829327181692993),
  )
  @test.assert_eq(
    true,
    _pareto_close(@stats.pareto_ppf(0.5, 2.5, 1.5), 1.9792618661593414),
  )
  @test.assert_eq(
    true,
    _pareto_close(@stats.pareto_ppf(0.9, 2.5, 1.5), 3.76782964726437),
  )
  @test.assert_eq(
    true,
    _pareto_close(@stats.pareto_ppf(0.99, 2.5, 1.5), 9.4643601672029),
  )
  @test.assert_eq(
    true,
    _pareto_close(@stats.pareto_isf(0.1, 2.5, 1.5), 3.76782964726437),
  )
  @test.assert_eq(
    true,
    _pareto_close(@stats.pareto_isf(0.25, 2.5, 1.5), 2.6116516898883724),
  )
  @test.assert_eq(
    true,
    _pareto_close(@stats.pareto_isf(0.5, 2.5, 1.5), 1.9792618661593414),
  )
  @test.assert_eq(
    true,
    _pareto_close(@stats.pareto_isf(0.9, 2.5, 1.5), 1.564567322265949),
  )
  @test.assert_eq(
    true,
    _pareto_close(@stats.pareto_isf(0.99, 2.5, 1.5), 1.506042338881361),
  )
  // 端点：ppf(0) = xm、ppf(1) = +inf；isf(0) = +inf、isf(1) = xm
  @test.assert_eq(true, _pareto_close(@stats.pareto_ppf(0.0, 2.5, 1.5), 1.5))
  @test.assert_eq(true, @stats.pareto_ppf(1.0, 2.5, 1.5).is_inf())
  @test.assert_eq(true, @stats.pareto_isf(0.0, 2.5, 1.5).is_inf())
  @test.assert_eq(true, _pareto_close(@stats.pareto_isf(1.0, 2.5, 1.5), 1.5))
  // round-trip
  @test.assert_eq(
    true,
    _pareto_close(
      @stats.pareto_ppf(@stats.pareto_cdf(4.2, 2.5, 1.5), 2.5, 1.5),
      4.2,
    ),
  )
  @test.assert_eq(
    true,
    _pareto_close(
      @stats.pareto_isf(@stats.pareto_sf(7.7, 2.5, 1.5), 2.5, 1.5),
      7.7,
    ),
  )
}

///|
test "pareto functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.pareto_pdf(2.0, 0.0, 1.0) |> ignore },
    fn() raise { @stats.pareto_pdf(2.0, 1.0, 0.0) |> ignore },
    fn() raise { @stats.pareto_logpdf(2.0, -1.0, 1.0) |> ignore },
    fn() raise { @stats.pareto_cdf(2.0, 1.0, -2.0) |> ignore },
    fn() raise { @stats.pareto_logcdf(2.0, 0.0, 1.0) |> ignore },
    fn() raise { @stats.pareto_sf(2.0, 1.0, 0.0) |> ignore },
    fn() raise { @stats.pareto_logsf(2.0, -0.5, 1.0) |> ignore },
    fn() raise { @stats.pareto_ppf(0.5, 0.0, 1.0) |> ignore },
    fn() raise { @stats.pareto_isf(0.5, 1.0, -3.0) |> ignore },
    fn() raise { @stats.pareto_ppf(-0.1, 2.5, 1.5) |> ignore },
    fn() raise { @stats.pareto_ppf(1.5, 2.5, 1.5) |> ignore },
    fn() raise { @stats.pareto_isf(-0.1, 2.5, 1.5) |> ignore },
    fn() raise { @stats.pareto_isf(1.5, 2.5, 1.5) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
