///|
/// 三角分布 Triangular(a, b, c) 的 pdf/logpdf/cdf/logcdf/ppf/sf/logsf/isf 黄金值回归。
/// 黄金值由 mpmath（40 位十进制）算得；容差 1e-13（绝对值）。

///|
fn _tri_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "triangular pdf and logpdf match golden values" {
  // Triangular(1, 5, 3)：对称
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_pdf(2.0, 1.0, 5.0, 3.0), 0.25),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_pdf(3.0, 1.0, 5.0, 3.0), 0.5),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_pdf(4.0, 1.0, 5.0, 3.0), 0.25),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_pdf(4.6, 1.0, 5.0, 3.0), 0.1),
  )
  // 端点与支撑外
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_pdf(1.0, 1.0, 5.0, 3.0), 0.0),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_pdf(5.0, 1.0, 5.0, 3.0), 0.0),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_pdf(0.5, 1.0, 5.0, 3.0), 0.0),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_pdf(5.5, 1.0, 5.0, 3.0), 0.0),
  )
  @test.assert_eq(
    true,
    _tri_close(
      @stats.triangular_logpdf(2.0, 1.0, 5.0, 3.0),
      -1.3862943611198906,
    ),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_logpdf(4.6, 1.0, 5.0, 3.0), -2.302585092994046),
  )
  @test.assert_eq(true, @stats.triangular_logpdf(1.0, 1.0, 5.0, 3.0).is_inf())
  @test.assert_eq(true, @stats.triangular_logpdf(9.0, 1.0, 5.0, 3.0).is_inf())
  // logpdf 与 pdf 互为指数关系
  @test.assert_eq(
    true,
    _tri_close(
      @math.exp(@stats.triangular_logpdf(2.3, 1.0, 5.0, 3.0)),
      @stats.triangular_pdf(2.3, 1.0, 5.0, 3.0),
    ),
  )
  // 非对称 Triangular(0, 4, 1)
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_pdf(0.5, 0.0, 4.0, 1.0), 0.25),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_pdf(2.0, 0.0, 4.0, 1.0), 0.3333333333333333),
  )
}

///|
test "triangular degenerate modes keep a finite density" {
  // c = a：左退化，x = a 处密度取右支极限 2 / (b - a)
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_pdf(1.0, 1.0, 5.0, 1.0), 0.5),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_pdf(2.0, 1.0, 5.0, 1.0), 0.375),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_pdf(3.5, 1.0, 5.0, 1.0), 0.1875),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_cdf(2.0, 1.0, 5.0, 1.0), 0.4375),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_cdf(3.5, 1.0, 5.0, 1.0), 0.859375),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_sf(3.5, 1.0, 5.0, 1.0), 0.140625),
  )
  // c = b：右退化，x = b 处密度取左支极限 2 / (b - a)
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_pdf(5.0, 1.0, 5.0, 5.0), 0.5),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_pdf(2.0, 1.0, 5.0, 5.0), 0.125),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_pdf(1.0, 1.0, 5.0, 5.0), 0.0),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_cdf(2.0, 1.0, 5.0, 5.0), 0.0625),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_cdf(5.0, 1.0, 5.0, 5.0), 1.0),
  )
  // 退化众数下 pdf 仍归一：∫ = (b - a) / 2 * 峰值口径，用两点数值核对面积
  @test.assert_eq(
    true,
    _tri_close(
      @stats.triangular_cdf(3.0, 1.0, 5.0, 1.0) +
      @stats.triangular_sf(3.0, 1.0, 5.0, 1.0),
      1.0,
    ),
  )
}

///|
test "triangular cdf logcdf sf logsf match golden values" {
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_cdf(2.0, 1.0, 5.0, 3.0), 0.125),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_cdf(3.0, 1.0, 5.0, 3.0), 0.5),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_cdf(4.0, 1.0, 5.0, 3.0), 0.875),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_cdf(4.6, 1.0, 5.0, 3.0), 0.98),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_cdf(1.0, 1.0, 5.0, 3.0), 0.0),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_cdf(5.0, 1.0, 5.0, 3.0), 1.0),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_sf(4.6, 1.0, 5.0, 3.0), 0.02),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_sf(2.0, 1.0, 5.0, 3.0), 0.875),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_sf(1.0, 1.0, 5.0, 3.0), 1.0),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_sf(5.0, 1.0, 5.0, 3.0), 0.0),
  )
  @test.assert_eq(
    true,
    _tri_close(
      @stats.triangular_logcdf(2.0, 1.0, 5.0, 3.0),
      -2.0794415416798357,
    ),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_logcdf(5.0, 1.0, 5.0, 3.0), 0.0),
  )
  @test.assert_eq(true, @stats.triangular_logcdf(0.0, 1.0, 5.0, 3.0).is_inf())
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_logsf(4.6, 1.0, 5.0, 3.0), -3.912023005428146),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_logsf(1.0, 1.0, 5.0, 3.0), 0.0),
  )
  @test.assert_eq(true, @stats.triangular_logsf(5.0, 1.0, 5.0, 3.0).is_inf())
  // 右支的 log1p 表达与 ln(cdf) 一致
  @test.assert_eq(
    true,
    _tri_close(
      @stats.triangular_logcdf(4.9, 1.0, 5.0, 3.0),
      @math.ln(@stats.triangular_cdf(4.9, 1.0, 5.0, 3.0)),
    ),
  )
  @test.assert_eq(
    true,
    _tri_close(
      @stats.triangular_logsf(1.1, 1.0, 5.0, 3.0),
      @math.ln(@stats.triangular_sf(1.1, 1.0, 5.0, 3.0)),
    ),
  )
}

///|
test "triangular ppf and isf invert cdf" {
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_ppf(0.0, 1.0, 5.0, 3.0), 1.0),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_ppf(0.125, 1.0, 5.0, 3.0), 2.0),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_ppf(0.25, 1.0, 5.0, 3.0), 2.414213562373095),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_ppf(0.5, 1.0, 5.0, 3.0), 3.0),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_ppf(0.875, 1.0, 5.0, 3.0), 4.0),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_ppf(1.0, 1.0, 5.0, 3.0), 5.0),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_isf(0.0, 1.0, 5.0, 3.0), 5.0),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_isf(0.125, 1.0, 5.0, 3.0), 4.0),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_isf(0.25, 1.0, 5.0, 3.0), 3.585786437626905),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_isf(0.5, 1.0, 5.0, 3.0), 3.0),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_isf(1.0, 1.0, 5.0, 3.0), 1.0),
  )
  // round-trip：ppf(cdf(x)) = x，isf(sf(x)) = x（两侧各取一点）
  @test.assert_eq(
    true,
    _tri_close(
      @stats.triangular_ppf(
        @stats.triangular_cdf(1.7, 1.0, 5.0, 3.0),
        1.0,
        5.0,
        3.0,
      ),
      1.7,
    ),
  )
  @test.assert_eq(
    true,
    _tri_close(
      @stats.triangular_ppf(
        @stats.triangular_cdf(4.4, 1.0, 5.0, 3.0),
        1.0,
        5.0,
        3.0,
      ),
      4.4,
    ),
  )
  @test.assert_eq(
    true,
    _tri_close(
      @stats.triangular_isf(
        @stats.triangular_sf(4.4, 1.0, 5.0, 3.0),
        1.0,
        5.0,
        3.0,
      ),
      4.4,
    ),
  )
  @test.assert_eq(
    true,
    _tri_close(
      @stats.triangular_isf(
        @stats.triangular_sf(1.7, 1.0, 5.0, 3.0),
        1.0,
        5.0,
        3.0,
      ),
      1.7,
    ),
  )
  // 退化众数下端点仍精确
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_ppf(0.0, 1.0, 5.0, 1.0), 1.0),
  )
  @test.assert_eq(
    true,
    _tri_close(@stats.triangular_isf(0.0, 1.0, 5.0, 5.0), 5.0),
  )
}

///|
test "triangular functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.triangular_pdf(0.0, 1.0, 1.0, 1.0) |> ignore },
    fn() raise { @stats.triangular_logpdf(0.0, 2.0, 1.0, 1.5) |> ignore },
    fn() raise { @stats.triangular_logpdf(0.0, 1.0, 5.0, 0.5) |> ignore },
    fn() raise { @stats.triangular_cdf(0.0, 1.0, 5.0, 5.5) |> ignore },
    fn() raise { @stats.triangular_logcdf(0.0, 3.0, 2.0, 2.5) |> ignore },
    fn() raise { @stats.triangular_sf(0.0, 1.0, 5.0, 0.0) |> ignore },
    fn() raise { @stats.triangular_logsf(0.0, 1.0, 5.0, 9.0) |> ignore },
    fn() raise { @stats.triangular_ppf(0.5, 1.0, 5.0, 0.5) |> ignore },
    fn() raise { @stats.triangular_isf(0.5, 5.0, 1.0, 3.0) |> ignore },
    fn() raise { @stats.triangular_ppf(-0.1, 0.0, 1.0, 0.5) |> ignore },
    fn() raise { @stats.triangular_ppf(1.5, 0.0, 1.0, 0.5) |> ignore },
    fn() raise { @stats.triangular_isf(-0.1, 0.0, 1.0, 0.5) |> ignore },
    fn() raise { @stats.triangular_isf(1.5, 0.0, 1.0, 0.5) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
