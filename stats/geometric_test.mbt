///|
/// 几何分布 Geom(p) 的 pmf/logpmf/cdf/logcdf/ppf/sf/logsf/isf 回归。
/// 黄金值由 mpmath 40 位精度计算；容差 1e-13（绝对值）。

///|
fn _geometric_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "geometric pmf and logpmf match golden values" {
  @test.assert_eq(
    true,
    _geometric_close(@stats.geometric_pmf(4.0, 0.3), 0.07203),
  )
  @test.assert_eq(true, _geometric_close(@stats.geometric_pmf(0.0, 0.3), 0.3))
  @test.assert_eq(
    true,
    _geometric_close(@stats.geometric_logpmf(4.0, 0.3), -2.6306725800808655083),
  )
  // 非整数点与负点没有质量
  @test.assert_eq(true, _geometric_close(@stats.geometric_pmf(2.5, 0.3), 0.0))
  @test.assert_eq(true, _geometric_close(@stats.geometric_pmf(-1.0, 0.3), 0.0))
  @test.assert_eq(true, @stats.geometric_logpmf(2.5, 0.3).is_inf())
  @test.assert_eq(true, @stats.geometric_logpmf(-1.0, 0.3).is_inf())
  // p = 1 退化：质量全部落在 0
  @test.assert_eq(true, _geometric_close(@stats.geometric_pmf(0.0, 1.0), 1.0))
  @test.assert_eq(true, _geometric_close(@stats.geometric_pmf(1.0, 1.0), 0.0))
  @test.assert_eq(true, @stats.geometric_logpmf(1.0, 1.0).is_inf())
}

///|
test "geometric cdf logcdf sf logsf match golden values" {
  @test.assert_eq(
    true,
    _geometric_close(@stats.geometric_cdf(4.0, 0.3), 0.83193),
  )
  @test.assert_eq(
    true,
    _geometric_close(@stats.geometric_sf(4.0, 0.3), 0.16807),
  )
  @test.assert_eq(
    true,
    _geometric_close(@stats.geometric_logcdf(4.0, 0.3), @math.ln(0.83193)),
  )
  @test.assert_eq(
    true,
    _geometric_close(@stats.geometric_logsf(4.0, 0.3), @math.ln(0.16807)),
  )
  // floor 口径：4.9 与 4.0 同值
  @test.assert_eq(
    true,
    _geometric_close(
      @stats.geometric_cdf(4.9, 0.3),
      @stats.geometric_cdf(4.0, 0.3),
    ),
  )
  @test.assert_eq(true, _geometric_close(@stats.geometric_cdf(-0.5, 0.3), 0.0))
  @test.assert_eq(true, _geometric_close(@stats.geometric_sf(-0.5, 0.3), 1.0))
  @test.assert_eq(true, @stats.geometric_logcdf(-0.5, 0.3).is_inf())
  @test.assert_eq(
    true,
    _geometric_close(@stats.geometric_logsf(-0.5, 0.3), 0.0),
  )
  @test.assert_eq(
    true,
    _geometric_close(
      @stats.geometric_cdf(4.0, 0.3) + @stats.geometric_sf(4.0, 0.3),
      1.0,
    ),
  )
  // p = 1 退化：cdf 恒为 1、sf 恒为 0
  @test.assert_eq(true, _geometric_close(@stats.geometric_cdf(0.0, 1.0), 1.0))
  @test.assert_eq(true, _geometric_close(@stats.geometric_sf(3.0, 1.0), 0.0))
  @test.assert_eq(true, @stats.geometric_logsf(3.0, 1.0).is_inf())
}

///|
test "geometric ppf and isf return the minimal integer" {
  // P(X ≤ 5) = 0.882351 < 0.9 ≤ P(X ≤ 6)
  @test.assert_eq(true, _geometric_close(@stats.geometric_ppf(0.9, 0.3), 6.0))
  @test.assert_eq(true, _geometric_close(@stats.geometric_isf(0.1, 0.3), 6.0))
  @test.assert_eq(true, _geometric_close(@stats.geometric_ppf(0.0, 0.3), 0.0))
  @test.assert_eq(true, @stats.geometric_ppf(1.0, 0.3).is_inf())
  @test.assert_eq(true, @stats.geometric_isf(0.0, 0.3).is_inf())
  @test.assert_eq(true, _geometric_close(@stats.geometric_isf(1.0, 0.3), 0.0))
  // 极小的 p：初始上界不够，isf 必须倍增定界
  let far = @stats.geometric_isf(1.0e-300, 0.3)
  @test.assert_eq(true, far > 1000.0)
  @test.assert_eq(true, @stats.geometric_sf(far, 0.3) <= 1.0e-300)
  @test.assert_eq(true, @stats.geometric_sf(far - 1.0, 0.3) > 1.0e-300)
  // p = 1 退化：任何分位数都是 0
  @test.assert_eq(true, _geometric_close(@stats.geometric_ppf(0.5, 1.0), 0.0))
  @test.assert_eq(true, _geometric_close(@stats.geometric_isf(0.5, 1.0), 0.0))
  // ppf 与 isf 互补：ppf(p) == isf(1 - p)
  @test.assert_eq(
    true,
    _geometric_close(
      @stats.geometric_ppf(0.999, 0.3),
      @stats.geometric_isf(0.001, 0.3),
    ),
  )
  // 定义自检：ppf(p) 是第一个 cdf ≥ p 的整数
  let q = 0.37
  let k = @stats.geometric_ppf(q, 0.3)
  @test.assert_eq(true, @stats.geometric_cdf(k, 0.3) >= q)
  @test.assert_eq(true, @stats.geometric_cdf(k - 1.0, 0.3) < q)
}

///|
test "geometric functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.geometric_pmf(1.0, 0.0) |> ignore },
    fn() raise { @stats.geometric_pmf(1.0, -1.0) |> ignore },
    fn() raise { @stats.geometric_pmf(1.0, 1.5) |> ignore },
    fn() raise { @stats.geometric_logpmf(1.0, 0.0) |> ignore },
    fn() raise { @stats.geometric_cdf(1.0, -2.0) |> ignore },
    fn() raise { @stats.geometric_logcdf(1.0, 0.0) |> ignore },
    fn() raise { @stats.geometric_sf(1.0, 0.0) |> ignore },
    fn() raise { @stats.geometric_logsf(1.0, 1.5) |> ignore },
    fn() raise { @stats.geometric_ppf(0.5, 0.0) |> ignore },
    fn() raise { @stats.geometric_isf(0.5, 0.0) |> ignore },
    fn() raise { @stats.geometric_ppf(-0.1, 0.5) |> ignore },
    fn() raise { @stats.geometric_ppf(1.5, 0.5) |> ignore },
    fn() raise { @stats.geometric_isf(-0.1, 0.5) |> ignore },
    fn() raise { @stats.geometric_isf(1.5, 0.5) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
