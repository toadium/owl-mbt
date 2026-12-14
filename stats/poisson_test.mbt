///|
/// 泊松分布 Poisson(λ) 的 pmf/logpmf/cdf/logcdf/ppf/sf/logsf/isf 回归。
/// 黄金值由 mpmath 40 位精度计算；容差 1e-13（绝对值）。

///|
fn _poisson_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "poisson pmf and logpmf match golden values" {
  @test.assert_eq(
    true,
    _poisson_close(@stats.poisson_pmf(3.0, 3.7), 0.208720131050350197),
  )
  @test.assert_eq(
    true,
    _poisson_close(@stats.poisson_pmf(0.0, 3.7), 0.0247235264703393912),
  )
  @test.assert_eq(
    true,
    _poisson_close(@stats.poisson_logpmf(3.0, 3.7), -1.56676101027751872),
  )
  // 非整数点与负点没有质量
  @test.assert_eq(true, _poisson_close(@stats.poisson_pmf(2.5, 3.7), 0.0))
  @test.assert_eq(true, _poisson_close(@stats.poisson_pmf(-1.0, 3.7), 0.0))
  @test.assert_eq(true, @stats.poisson_logpmf(2.5, 3.7).is_inf())
  @test.assert_eq(true, @stats.poisson_logpmf(-1.0, 3.7).is_inf())
}

///|
test "poisson cdf logcdf sf logsf match golden values" {
  @test.assert_eq(
    true,
    _poisson_close(@stats.poisson_cdf(3.0, 3.7), 0.494153244150418469),
  )
  @test.assert_eq(
    true,
    _poisson_close(@stats.poisson_sf(3.0, 3.7), 0.505846755849581531),
  )
  @test.assert_eq(
    true,
    _poisson_close(
      @stats.poisson_logcdf(3.0, 3.7),
      @math.ln(0.494153244150418469),
    ),
  )
  @test.assert_eq(
    true,
    _poisson_close(
      @stats.poisson_logsf(3.0, 3.7),
      @math.ln(0.505846755849581531),
    ),
  )
  // floor 口径：3.9 与 3.0 同值
  @test.assert_eq(
    true,
    _poisson_close(@stats.poisson_cdf(3.9, 3.7), @stats.poisson_cdf(3.0, 3.7)),
  )
  @test.assert_eq(true, _poisson_close(@stats.poisson_cdf(-0.5, 3.7), 0.0))
  @test.assert_eq(true, _poisson_close(@stats.poisson_sf(-0.5, 3.7), 1.0))
  @test.assert_eq(true, @stats.poisson_logcdf(-0.5, 3.7).is_inf())
  @test.assert_eq(true, _poisson_close(@stats.poisson_logsf(-0.5, 3.7), 0.0))
  @test.assert_eq(
    true,
    _poisson_close(
      @stats.poisson_cdf(3.0, 3.7) + @stats.poisson_sf(3.0, 3.7),
      1.0,
    ),
  )
}

///|
test "poisson ppf and isf return the minimal integer" {
  // P(X ≤ 5) < 0.9 ≤ P(X ≤ 6)，故 0.9 分位数为 6
  @test.assert_eq(true, _poisson_close(@stats.poisson_ppf(0.9, 3.7), 6.0))
  @test.assert_eq(true, _poisson_close(@stats.poisson_isf(0.1, 3.7), 6.0))
  @test.assert_eq(true, _poisson_close(@stats.poisson_ppf(0.0, 3.7), 0.0))
  @test.assert_eq(true, @stats.poisson_ppf(1.0, 3.7).is_inf())
  @test.assert_eq(true, @stats.poisson_isf(0.0, 3.7).is_inf())
  @test.assert_eq(true, _poisson_close(@stats.poisson_isf(1.0, 3.7), 0.0))
  // 极小的 p：初始上界不够，isf 必须倍增定界
  let far = @stats.poisson_isf(1.0e-300, 3.7)
  @test.assert_eq(true, far > 33.0)
  @test.assert_eq(true, @stats.poisson_sf(far, 3.7) <= 1.0e-300)
  // ppf 与 isf 互补：ppf(p) == isf(1 - p)
  @test.assert_eq(
    true,
    _poisson_close(
      @stats.poisson_ppf(0.999, 3.7),
      @stats.poisson_isf(0.001, 3.7),
    ),
  )
  // 定义自检：ppf(p) 是第一个 cdf ≥ p 的整数
  let p = 0.37
  let k = @stats.poisson_ppf(p, 3.7)
  @test.assert_eq(true, @stats.poisson_cdf(k, 3.7) >= p)
  @test.assert_eq(true, @stats.poisson_cdf(k - 1.0, 3.7) < p)
}

///|
test "poisson functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.poisson_pmf(1.0, 0.0) |> ignore },
    fn() raise { @stats.poisson_pmf(1.0, -1.0) |> ignore },
    fn() raise { @stats.poisson_logpmf(1.0, 0.0) |> ignore },
    fn() raise { @stats.poisson_cdf(1.0, -2.0) |> ignore },
    fn() raise { @stats.poisson_logcdf(1.0, 0.0) |> ignore },
    fn() raise { @stats.poisson_sf(1.0, 0.0) |> ignore },
    fn() raise { @stats.poisson_logsf(1.0, -1.0) |> ignore },
    fn() raise { @stats.poisson_ppf(0.5, 0.0) |> ignore },
    fn() raise { @stats.poisson_isf(0.5, 0.0) |> ignore },
    fn() raise { @stats.poisson_ppf(-0.1, 1.0) |> ignore },
    fn() raise { @stats.poisson_ppf(1.5, 1.0) |> ignore },
    fn() raise { @stats.poisson_isf(-0.1, 1.0) |> ignore },
    fn() raise { @stats.poisson_isf(1.5, 1.0) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
