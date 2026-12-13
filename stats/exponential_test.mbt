///|
/// 指数分布 Exp(λ) 的 pdf/logpdf/cdf/logcdf/ppf/sf/logsf/isf 黄金值回归。
/// 黄金值由 Python `math` 生成；容差 1e-12（绝对值）。

///|
fn _exp_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-12
}

///|
test "exponential pdf and logpdf match golden values" {
  // Exp(2) 在 x = 0.5 处：2·e^{-1}
  @test.assert_eq(
    true,
    _exp_close(@stats.exponential_pdf(0.5, 2.0), 0.7357588823428847),
  )
  @test.assert_eq(true, _exp_close(@stats.exponential_pdf(0.0, 2.0), 2.0))
  // 负半轴为 0 / -inf
  @test.assert_eq(true, _exp_close(@stats.exponential_pdf(-0.1, 2.0), 0.0))
  @test.assert_eq(true, @stats.exponential_logpdf(-0.1, 2.0).is_inf())
  @test.assert_eq(
    true,
    _exp_close(@stats.exponential_logpdf(0.0, 2.0), 0.6931471805599453),
  )
  @test.assert_eq(
    true,
    _exp_close(@stats.exponential_logpdf(0.5, 2.0), -0.3068528194400547),
  )
  // logpdf 与 pdf 互为指数关系
  @test.assert_eq(
    true,
    _exp_close(
      @math.exp(@stats.exponential_logpdf(1.3, 0.4)),
      @stats.exponential_pdf(1.3, 0.4),
    ),
  )
}

///|
test "exponential cdf logcdf sf logsf match golden values" {
  @test.assert_eq(
    true,
    _exp_close(@stats.exponential_cdf(0.5, 2.0), 0.6321205588285577),
  )
  @test.assert_eq(true, _exp_close(@stats.exponential_cdf(-1.0, 2.0), 0.0))
  @test.assert_eq(true, _exp_close(@stats.exponential_cdf(0.0, 2.0), 0.0))
  // 小 x：cdf(1e-12) ≈ 1e-12，不能用 1 - exp 抵消
  @test.assert_eq(
    true,
    (@stats.exponential_cdf(1.0e-12, 1.0) - 1.0e-12).abs() < 1.0e-18,
  )
  @test.assert_eq(
    true,
    _exp_close(@stats.exponential_logcdf(0.5, 2.0), -0.45867514538708193),
  )
  @test.assert_eq(true, @stats.exponential_logcdf(0.0, 2.0).is_inf())
  // 小 λx（< ln2）走 expm1 支：ln(1 - e^{-0.2})
  @test.assert_eq(
    true,
    _exp_close(@stats.exponential_logcdf(0.1, 2.0), -1.7077718009705196),
  )
  @test.assert_eq(
    true,
    _exp_close(@stats.exponential_sf(0.5, 2.0), 0.36787944117144233),
  )
  @test.assert_eq(true, _exp_close(@stats.exponential_sf(0.0, 2.0), 1.0))
  @test.assert_eq(true, _exp_close(@stats.exponential_sf(-1.0, 2.0), 1.0))
  // 远尾：sf(50) = e^{-100} 仍可表示，logsf 不下溢
  @test.assert_eq(true, _exp_close(@stats.exponential_logsf(0.5, 2.0), -1.0))
  @test.assert_eq(true, _exp_close(@stats.exponential_logsf(0.0, 2.0), 0.0))
  @test.assert_eq(
    true,
    _exp_close(@stats.exponential_logsf(500.0, 2.0), -1000.0),
  )
  @test.assert_eq(true, _exp_close(@stats.exponential_sf(500.0, 2.0), 0.0))
  // cdf + sf = 1
  @test.assert_eq(
    true,
    _exp_close(
      @stats.exponential_cdf(0.7, 1.5) + @stats.exponential_sf(0.7, 1.5),
      1.0,
    ),
  )
}

///|
test "exponential ppf and isf invert cdf" {
  @test.assert_eq(
    true,
    _exp_close(@stats.exponential_ppf(0.5, 2.0), 0.34657359027997264),
  )
  @test.assert_eq(
    true,
    _exp_close(@stats.exponential_ppf(0.025, 2.0), 0.012658903992144949),
  )
  @test.assert_eq(true, _exp_close(@stats.exponential_ppf(0.0, 2.0), 0.0))
  @test.assert_eq(true, @stats.exponential_ppf(1.0, 2.0).is_inf())
  @test.assert_eq(
    true,
    _exp_close(@stats.exponential_isf(0.025, 2.0), 1.8444397270569681),
  )
  @test.assert_eq(true, _exp_close(@stats.exponential_isf(1.0, 2.0), 0.0))
  @test.assert_eq(true, @stats.exponential_isf(0.0, 2.0).is_inf())
  // round-trip：ppf(cdf(x)) = x
  @test.assert_eq(
    true,
    _exp_close(
      @stats.exponential_ppf(@stats.exponential_cdf(0.9, 1.3), 1.3),
      0.9,
    ),
  )
  @test.assert_eq(
    true,
    _exp_close(
      @stats.exponential_isf(@stats.exponential_sf(0.9, 1.3), 1.3),
      0.9,
    ),
  )
}

///|
test "exponential functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.exponential_pdf(0.0, 0.0) |> ignore },
    fn() raise { @stats.exponential_logpdf(0.0, -1.0) |> ignore },
    fn() raise { @stats.exponential_cdf(0.0, 0.0) |> ignore },
    fn() raise { @stats.exponential_logcdf(0.0, -2.0) |> ignore },
    fn() raise { @stats.exponential_sf(0.0, 0.0) |> ignore },
    fn() raise { @stats.exponential_logsf(0.0, -0.5) |> ignore },
    fn() raise { @stats.exponential_ppf(0.5, 0.0) |> ignore },
    fn() raise { @stats.exponential_isf(0.5, 0.0) |> ignore },
    fn() raise { @stats.exponential_ppf(-0.1, 1.0) |> ignore },
    fn() raise { @stats.exponential_ppf(1.5, 1.0) |> ignore },
    fn() raise { @stats.exponential_isf(-0.1, 1.0) |> ignore },
    fn() raise { @stats.exponential_isf(1.5, 1.0) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
