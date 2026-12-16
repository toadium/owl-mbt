///|
/// Fréchet 分布 Frechet(alpha, s) 的 pdf/logpdf/cdf/logcdf/ppf/sf/logsf/isf 黄金值回归。
/// 黄金值由 mpmath（40 位十进制）算得；容差 1e-13（绝对值）。

///|
fn _frechet_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
/// 相对容差：远左尾的 `logcdf` 幅值达到 1e8，绝对容差无意义。
fn _frechet_rel_close(a : Double, b : Double) -> Bool {
  (a - b).abs() / b.abs() < 1.0e-13
}

///|
test "frechet pdf and logpdf match golden values" {
  // Frechet(alpha = 2.5, s = 1.5)
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_pdf(1.0, 2.5, 1.5), 0.4379185002155793),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_pdf(1.5, 2.5, 1.5), 0.6131324019524039),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_pdf(2.0, 2.5, 1.5), 0.37411167890494825),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_pdf(3.0, 2.5, 1.5), 0.12344418066718958),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_pdf(5.0, 2.5, 1.5), 0.023461975748477714),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_pdf(10.0, 2.5, 1.5), 0.002159651234432448),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_logpdf(1.0, 2.5, 1.5), -0.8257224584865093),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_logpdf(2.0, 2.5, 1.5), -0.9832009194439893),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_logpdf(5.0, 2.5, 1.5), -3.7523742215502502),
  )
  // 支撑外
  @test.assert_eq(true, _frechet_close(@stats.frechet_pdf(0.0, 2.5, 1.5), 0.0))
  @test.assert_eq(true, _frechet_close(@stats.frechet_pdf(-1.0, 2.5, 1.5), 0.0))
  @test.assert_eq(true, @stats.frechet_logpdf(0.0, 2.5, 1.5).is_inf())
  @test.assert_eq(true, @stats.frechet_logpdf(-1.0, 2.5, 1.5).is_inf())
  @test.assert_eq(true, @stats.frechet_logpdf(0.0, 2.5, 1.5) < 0.0)
}

///|
test "frechet cdf and logcdf match golden values" {
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_cdf(1.0, 2.5, 1.5), 0.06356603700462545),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_cdf(1.5, 2.5, 1.5), 0.36787944117144233),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_cdf(2.0, 2.5, 1.5), 0.6143814500202801),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_cdf(3.0, 2.5, 1.5), 0.8379668855787558),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_cdf(5.0, 2.5, 1.5), 0.9519002489689183),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_logcdf(1.0, 2.5, 1.5), -2.7556759606310754),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_logcdf(1.5, 2.5, 1.5), -1.0),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_logcdf(2.0, 2.5, 1.5), -0.48713928962874674),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_logcdf(3.0, 2.5, 1.5), -0.1767766952966369),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_logcdf(5.0, 2.5, 1.5), -0.04929503017546495),
  )
  // 左尾：logcdf 有限、cdf 已下溢
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_cdf(0.001, 2.5, 1.5), 0.0),
  )
  @test.assert_eq(
    true,
    _frechet_rel_close(
      @stats.frechet_logcdf(0.001, 2.5, 1.5),
      -87142125.28966688,
    ),
  )
  // 支撑外
  @test.assert_eq(true, _frechet_close(@stats.frechet_cdf(0.0, 2.5, 1.5), 0.0))
  @test.assert_eq(true, _frechet_close(@stats.frechet_cdf(-1.0, 2.5, 1.5), 0.0))
  @test.assert_eq(true, @stats.frechet_logcdf(0.0, 2.5, 1.5).is_inf())
  @test.assert_eq(true, @stats.frechet_logcdf(-1.0, 2.5, 1.5).is_inf())
}

///|
test "frechet sf and logsf match golden values" {
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_sf(1.0, 2.5, 1.5), 0.9364339629953745),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_sf(1.5, 2.5, 1.5), 0.6321205588285577),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_sf(2.0, 2.5, 1.5), 0.38561854997971994),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_sf(3.0, 2.5, 1.5), 0.1620331144212442),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_sf(5.0, 2.5, 1.5), 0.04809975103108166),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_sf(10.0, 2.5, 1.5), 0.008676353828366159),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_logsf(1.0, 2.5, 1.5), -0.06567627427153819),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_logsf(1.5, 2.5, 1.5), -0.4586751453870819),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_logsf(2.0, 2.5, 1.5), -0.9529066106089617),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_logsf(3.0, 2.5, 1.5), -1.8199545546309518),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_logsf(5.0, 2.5, 1.5), -3.034478277952806),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_logsf(10.0, 2.5, 1.5), -4.747153904418689),
  )
  // 支撑外
  @test.assert_eq(true, _frechet_close(@stats.frechet_sf(0.0, 2.5, 1.5), 1.0))
  @test.assert_eq(true, _frechet_close(@stats.frechet_sf(-1.0, 2.5, 1.5), 1.0))
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_logsf(0.0, 2.5, 1.5), 0.0),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_logsf(-1.0, 2.5, 1.5), 0.0),
  )
  // 互补与对数一致
  @test.assert_eq(
    true,
    _frechet_close(
      @stats.frechet_cdf(2.7, 2.5, 1.5) + @stats.frechet_sf(2.7, 2.5, 1.5),
      1.0,
    ),
  )
  @test.assert_eq(
    true,
    _frechet_close(
      @stats.frechet_logsf(2.7, 2.5, 1.5),
      @math.ln(@stats.frechet_sf(2.7, 2.5, 1.5)),
    ),
  )
}

///|
test "frechet ppf and isf invert cdf" {
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_ppf(0.1, 2.5, 1.5), 1.074496446536117),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_ppf(0.25, 2.5, 1.5), 1.3162824060142812),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_ppf(0.5, 2.5, 1.5), 1.7368450475470228),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_ppf(0.75, 2.5, 1.5), 2.46902870779287),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_ppf(0.9, 2.5, 1.5), 3.6899467942023963),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_isf(0.1, 2.5, 1.5), 3.6899467942023963),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_isf(0.25, 2.5, 1.5), 2.46902870779287),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_isf(0.5, 2.5, 1.5), 1.7368450475470228),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_isf(0.75, 2.5, 1.5), 1.3162824060142812),
  )
  @test.assert_eq(
    true,
    _frechet_close(@stats.frechet_isf(0.9, 2.5, 1.5), 1.074496446536117),
  )
  // 端点：ppf(0) = 0、ppf(1) = +inf；isf(0) = +inf、isf(1) = 0
  @test.assert_eq(true, _frechet_close(@stats.frechet_ppf(0.0, 2.5, 1.5), 0.0))
  @test.assert_eq(true, @stats.frechet_ppf(1.0, 2.5, 1.5).is_inf())
  @test.assert_eq(true, @stats.frechet_isf(0.0, 2.5, 1.5).is_inf())
  @test.assert_eq(true, _frechet_close(@stats.frechet_isf(1.0, 2.5, 1.5), 0.0))
  // round-trip
  @test.assert_eq(
    true,
    _frechet_close(
      @stats.frechet_ppf(@stats.frechet_cdf(4.2, 2.5, 1.5), 2.5, 1.5),
      4.2,
    ),
  )
  @test.assert_eq(
    true,
    _frechet_close(
      @stats.frechet_isf(@stats.frechet_sf(6.6, 2.5, 1.5), 2.5, 1.5),
      6.6,
    ),
  )
}

///|
test "frechet functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.frechet_pdf(1.0, 0.0, 1.5) |> ignore },
    fn() raise { @stats.frechet_logpdf(1.0, -1.0, 1.5) |> ignore },
    fn() raise { @stats.frechet_cdf(1.0, 2.5, 0.0) |> ignore },
    fn() raise { @stats.frechet_logcdf(1.0, 2.5, -2.0) |> ignore },
    fn() raise { @stats.frechet_sf(1.0, 0.0, 1.5) |> ignore },
    fn() raise { @stats.frechet_logsf(1.0, 2.5, 0.0) |> ignore },
    fn() raise { @stats.frechet_ppf(0.5, -3.0, 1.5) |> ignore },
    fn() raise { @stats.frechet_isf(0.5, 2.5, -4.0) |> ignore },
    fn() raise { @stats.frechet_ppf(-0.1, 2.5, 1.5) |> ignore },
    fn() raise { @stats.frechet_ppf(1.5, 2.5, 1.5) |> ignore },
    fn() raise { @stats.frechet_isf(-0.1, 2.5, 1.5) |> ignore },
    fn() raise { @stats.frechet_isf(1.5, 2.5, 1.5) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
