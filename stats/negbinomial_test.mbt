///|
/// 负二项分布 NB(r, p) 的 pmf/logpmf/cdf/logcdf/ppf/sf/logsf/isf 回归。
/// 黄金值由 mpmath 40 位精度计算（r = 2.5 取非整数，覆盖 Gamma 连续化）；容差 1e-13。

///|
fn _negbinomial_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "negbinomial pmf and logpmf match golden values" {
  @test.assert_eq(
    true,
    _negbinomial_close(
      @stats.negbinomial_pmf(4.0, 2.5, 0.35),
      0.11673351207768182168,
    ),
  )
  @test.assert_eq(
    true,
    _negbinomial_close(
      @stats.negbinomial_pmf(0.0, 2.5, 0.35),
      0.072471977342970296521,
    ),
  )
  @test.assert_eq(
    true,
    _negbinomial_close(
      @stats.negbinomial_logpmf(4.0, 2.5, 0.35),
      -2.1478616165802345011,
    ),
  )
  // 非整数点与负点没有质量
  @test.assert_eq(
    true,
    _negbinomial_close(@stats.negbinomial_pmf(2.5, 2.5, 0.35), 0.0),
  )
  @test.assert_eq(
    true,
    _negbinomial_close(@stats.negbinomial_pmf(-1.0, 2.5, 0.35), 0.0),
  )
  @test.assert_eq(true, @stats.negbinomial_logpmf(2.5, 2.5, 0.35).is_inf())
  // p = 1 退化：质量全部落在 0
  @test.assert_eq(
    true,
    _negbinomial_close(@stats.negbinomial_pmf(0.0, 2.5, 1.0), 1.0),
  )
  @test.assert_eq(
    true,
    _negbinomial_close(@stats.negbinomial_pmf(1.0, 2.5, 1.0), 0.0),
  )
  @test.assert_eq(true, @stats.negbinomial_logpmf(1.0, 2.5, 1.0).is_inf())
}

///|
test "negbinomial cdf logcdf sf logsf match golden values" {
  @test.assert_eq(
    true,
    _negbinomial_close(
      @stats.negbinomial_cdf(4.0, 2.5, 0.35),
      0.57154329582727474856,
    ),
  )
  @test.assert_eq(
    true,
    _negbinomial_close(
      @stats.negbinomial_sf(4.0, 2.5, 0.35),
      0.42845670417272525144,
    ),
  )
  @test.assert_eq(
    true,
    _negbinomial_close(
      @stats.negbinomial_logcdf(4.0, 2.5, 0.35),
      @math.ln(0.57154329582727474856),
    ),
  )
  @test.assert_eq(
    true,
    _negbinomial_close(
      @stats.negbinomial_logsf(4.0, 2.5, 0.35),
      @math.ln(0.42845670417272525144),
    ),
  )
  // floor 口径：4.7 与 4.0 同值
  @test.assert_eq(
    true,
    _negbinomial_close(
      @stats.negbinomial_cdf(4.7, 2.5, 0.35),
      @stats.negbinomial_cdf(4.0, 2.5, 0.35),
    ),
  )
  @test.assert_eq(
    true,
    _negbinomial_close(@stats.negbinomial_cdf(-0.5, 2.5, 0.35), 0.0),
  )
  @test.assert_eq(
    true,
    _negbinomial_close(@stats.negbinomial_sf(-0.5, 2.5, 0.35), 1.0),
  )
  @test.assert_eq(true, @stats.negbinomial_logcdf(-0.5, 2.5, 0.35).is_inf())
  @test.assert_eq(
    true,
    _negbinomial_close(@stats.negbinomial_logsf(-0.5, 2.5, 0.35), 0.0),
  )
  @test.assert_eq(
    true,
    _negbinomial_close(
      @stats.negbinomial_cdf(4.0, 2.5, 0.35) +
      @stats.negbinomial_sf(4.0, 2.5, 0.35),
      1.0,
    ),
  )
  // p = 1 退化：cdf 恒为 1、sf 恒为 0
  @test.assert_eq(
    true,
    _negbinomial_close(@stats.negbinomial_cdf(0.0, 2.5, 1.0), 1.0),
  )
  @test.assert_eq(
    true,
    _negbinomial_close(@stats.negbinomial_sf(3.0, 2.5, 1.0), 0.0),
  )
  @test.assert_eq(true, @stats.negbinomial_logsf(3.0, 2.5, 1.0).is_inf())
}

///|
test "negbinomial ppf and isf return the minimal integer" {
  // P(X ≤ 9) = 0.899438... < 0.9 ≤ P(X ≤ 10)
  @test.assert_eq(
    true,
    _negbinomial_close(@stats.negbinomial_ppf(0.9, 2.5, 0.35), 10.0),
  )
  @test.assert_eq(
    true,
    _negbinomial_close(@stats.negbinomial_isf(0.1, 2.5, 0.35), 10.0),
  )
  @test.assert_eq(
    true,
    _negbinomial_close(@stats.negbinomial_ppf(0.0, 2.5, 0.35), 0.0),
  )
  @test.assert_eq(true, @stats.negbinomial_ppf(1.0, 2.5, 0.35).is_inf())
  @test.assert_eq(true, @stats.negbinomial_isf(0.0, 2.5, 0.35).is_inf())
  @test.assert_eq(
    true,
    _negbinomial_close(@stats.negbinomial_isf(1.0, 2.5, 0.35), 0.0),
  )
  // p = 1 退化：任何分位数都是 0
  @test.assert_eq(
    true,
    _negbinomial_close(@stats.negbinomial_ppf(0.5, 2.5, 1.0), 0.0),
  )
  @test.assert_eq(
    true,
    _negbinomial_close(@stats.negbinomial_isf(0.5, 2.5, 1.0), 0.0),
  )
  // 极小的 p：初始上界不够，isf 必须倍增定界
  let far = @stats.negbinomial_isf(1.0e-300, 2.5, 0.35)
  @test.assert_eq(true, far > 52.0)
  @test.assert_eq(true, @stats.negbinomial_sf(far, 2.5, 0.35) <= 1.0e-300)
  // ppf 与 isf 互补：ppf(p) == isf(1 - p)
  @test.assert_eq(
    true,
    _negbinomial_close(
      @stats.negbinomial_ppf(0.999, 2.5, 0.35),
      @stats.negbinomial_isf(0.001, 2.5, 0.35),
    ),
  )
  // 定义自检：ppf(p) 是第一个 cdf ≥ p 的整数
  let q = 0.37
  let k = @stats.negbinomial_ppf(q, 2.5, 0.35)
  @test.assert_eq(true, @stats.negbinomial_cdf(k, 2.5, 0.35) >= q)
  @test.assert_eq(true, @stats.negbinomial_cdf(k - 1.0, 2.5, 0.35) < q)
  // r = 1 与几何分布同分布
  @test.assert_eq(
    true,
    _negbinomial_close(
      @stats.negbinomial_cdf(4.0, 1.0, 0.3),
      @stats.geometric_cdf(4.0, 0.3),
    ),
  )
}

///|
test "negbinomial functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.negbinomial_pmf(1.0, 0.0, 0.5) |> ignore },
    fn() raise { @stats.negbinomial_pmf(1.0, -1.0, 0.5) |> ignore },
    fn() raise { @stats.negbinomial_pmf(1.0, 2.0, 0.0) |> ignore },
    fn() raise { @stats.negbinomial_pmf(1.0, 2.0, 1.5) |> ignore },
    fn() raise { @stats.negbinomial_logpmf(1.0, 0.0, 0.5) |> ignore },
    fn() raise { @stats.negbinomial_cdf(1.0, -2.0, 0.5) |> ignore },
    fn() raise { @stats.negbinomial_logcdf(1.0, 0.0, 0.5) |> ignore },
    fn() raise { @stats.negbinomial_sf(1.0, 2.0, 0.0) |> ignore },
    fn() raise { @stats.negbinomial_logsf(1.0, 2.0, 1.5) |> ignore },
    fn() raise { @stats.negbinomial_ppf(0.5, 0.0, 0.5) |> ignore },
    fn() raise { @stats.negbinomial_isf(0.5, 0.0, 0.5) |> ignore },
    fn() raise { @stats.negbinomial_ppf(-0.1, 1.0, 0.5) |> ignore },
    fn() raise { @stats.negbinomial_ppf(1.5, 1.0, 0.5) |> ignore },
    fn() raise { @stats.negbinomial_isf(-0.1, 1.0, 0.5) |> ignore },
    fn() raise { @stats.negbinomial_isf(1.5, 1.0, 0.5) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
