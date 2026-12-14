///|
/// 超几何分布 Hypergeom(N, K, n) 的 pmf/logpmf/cdf/logcdf/sf/logsf/ppf/isf 回归。
/// 黄金值由 mpmath 40 位精度计算；容差 1e-13（求和误差）。

///|
fn _hyper_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "hypergeometric pmf and logpmf match golden values" {
  @test.assert_eq(
    true,
    _hyper_close(
      @stats.hypergeometric_pmf(4.0, 50.0, 20.0, 10.0),
      0.28005860310537131804,
    ),
  )
  @test.assert_eq(
    true,
    _hyper_close(
      @stats.hypergeometric_pmf(0.0, 50.0, 20.0, 10.0),
      0.0029248638425452608241,
    ),
  )
  @test.assert_eq(
    true,
    _hyper_close(
      @stats.hypergeometric_logpmf(4.0, 50.0, 20.0, 10.0),
      -1.2727564009075105367,
    ),
  )
  // 支撑集外与非整数点没有质量
  @test.assert_eq(
    true,
    _hyper_close(@stats.hypergeometric_pmf(-1.0, 50.0, 20.0, 10.0), 0.0),
  )
  @test.assert_eq(
    true,
    _hyper_close(@stats.hypergeometric_pmf(11.0, 50.0, 20.0, 10.0), 0.0),
  )
  @test.assert_eq(
    true,
    _hyper_close(@stats.hypergeometric_pmf(2.5, 50.0, 20.0, 10.0), 0.0),
  )
  @test.assert_eq(
    true,
    @stats.hypergeometric_logpmf(-1.0, 50.0, 20.0, 10.0).is_inf(),
  )
  @test.assert_eq(
    true,
    @stats.hypergeometric_logpmf(2.5, 50.0, 20.0, 10.0).is_inf(),
  )
}

///|
test "hypergeometric cdf logcdf sf logsf match golden values" {
  @test.assert_eq(
    true,
    _hyper_close(
      @stats.hypergeometric_cdf(4.0, 50.0, 20.0, 10.0),
      0.64502688988220808666,
    ),
  )
  @test.assert_eq(
    true,
    _hyper_close(
      @stats.hypergeometric_sf(4.0, 50.0, 20.0, 10.0),
      0.35497311011779191334,
    ),
  )
  @test.assert_eq(
    true,
    _hyper_close(
      @stats.hypergeometric_cdf(5.0, 50.0, 20.0, 10.0),
      0.86011189706713325891,
    ),
  )
  @test.assert_eq(
    true,
    _hyper_close(
      @stats.hypergeometric_logcdf(4.0, 50.0, 20.0, 10.0),
      @math.ln(0.64502688988220808666),
    ),
  )
  @test.assert_eq(
    true,
    _hyper_close(
      @stats.hypergeometric_logsf(4.0, 50.0, 20.0, 10.0),
      @math.ln(0.35497311011779191334),
    ),
  )
  // floor 口径：4.7 与 4.0 同值
  @test.assert_eq(
    true,
    _hyper_close(
      @stats.hypergeometric_cdf(4.7, 50.0, 20.0, 10.0),
      @stats.hypergeometric_cdf(4.0, 50.0, 20.0, 10.0),
    ),
  )
  // 支撑集外的两侧
  @test.assert_eq(
    true,
    _hyper_close(@stats.hypergeometric_cdf(-0.5, 50.0, 20.0, 10.0), 0.0),
  )
  @test.assert_eq(
    true,
    _hyper_close(@stats.hypergeometric_sf(-0.5, 50.0, 20.0, 10.0), 1.0),
  )
  @test.assert_eq(
    true,
    @stats.hypergeometric_logcdf(-0.5, 50.0, 20.0, 10.0).is_inf(),
  )
  @test.assert_eq(
    true,
    _hyper_close(@stats.hypergeometric_logsf(-0.5, 50.0, 20.0, 10.0), 0.0),
  )
  @test.assert_eq(
    true,
    _hyper_close(@stats.hypergeometric_cdf(10.0, 50.0, 20.0, 10.0), 1.0),
  )
  @test.assert_eq(
    true,
    _hyper_close(@stats.hypergeometric_sf(10.0, 50.0, 20.0, 10.0), 0.0),
  )
  @test.assert_eq(
    true,
    @stats.hypergeometric_logsf(10.0, 50.0, 20.0, 10.0).is_inf(),
  )
  @test.assert_eq(
    true,
    _hyper_close(
      @stats.hypergeometric_cdf(4.0, 50.0, 20.0, 10.0) +
      @stats.hypergeometric_sf(4.0, 50.0, 20.0, 10.0),
      1.0,
    ),
  )
}

///|
test "hypergeometric ppf and isf return the minimal integer" {
  @test.assert_eq(
    true,
    _hyper_close(@stats.hypergeometric_ppf(0.9, 50.0, 20.0, 10.0), 6.0),
  )
  @test.assert_eq(
    true,
    _hyper_close(@stats.hypergeometric_isf(0.1, 50.0, 20.0, 10.0), 6.0),
  )
  @test.assert_eq(
    true,
    _hyper_close(@stats.hypergeometric_ppf(0.0, 50.0, 20.0, 10.0), 0.0),
  )
  @test.assert_eq(
    true,
    _hyper_close(@stats.hypergeometric_ppf(1.0, 50.0, 20.0, 10.0), 10.0),
  )
  @test.assert_eq(
    true,
    _hyper_close(@stats.hypergeometric_isf(0.0, 50.0, 20.0, 10.0), 10.0),
  )
  @test.assert_eq(
    true,
    _hyper_close(@stats.hypergeometric_isf(1.0, 50.0, 20.0, 10.0), 0.0),
  )
  // 支撑集下界被抬高：N=10, K=8, n=5 → lo = 3, hi = 5
  @test.assert_eq(
    true,
    _hyper_close(@stats.hypergeometric_ppf(0.0, 10.0, 8.0, 5.0), 3.0),
  )
  @test.assert_eq(
    true,
    _hyper_close(@stats.hypergeometric_ppf(1.0, 10.0, 8.0, 5.0), 5.0),
  )
  @test.assert_eq(
    true,
    _hyper_close(@stats.hypergeometric_pmf(2.0, 10.0, 8.0, 5.0), 0.0),
  )
  @test.assert_eq(
    true,
    _hyper_close(@stats.hypergeometric_cdf(2.0, 10.0, 8.0, 5.0), 0.0),
  )
  @test.assert_eq(
    true,
    _hyper_close(@stats.hypergeometric_sf(2.0, 10.0, 8.0, 5.0), 1.0),
  )
  // 支撑集上界被压到 K：N=10, K=3, n=5 → lo = 0, hi = 3
  @test.assert_eq(
    true,
    _hyper_close(@stats.hypergeometric_ppf(1.0, 10.0, 3.0, 5.0), 3.0),
  )
  @test.assert_eq(
    true,
    _hyper_close(@stats.hypergeometric_cdf(3.0, 10.0, 3.0, 5.0), 1.0),
  )
  // ppf 与 isf 互补：ppf(p) == isf(1 - p)
  @test.assert_eq(
    true,
    _hyper_close(
      @stats.hypergeometric_ppf(0.999, 50.0, 20.0, 10.0),
      @stats.hypergeometric_isf(0.001, 50.0, 20.0, 10.0),
    ),
  )
  // 定义自检：ppf(p) 是第一个 cdf ≥ p 的整数
  let q = 0.37
  let k = @stats.hypergeometric_ppf(q, 50.0, 20.0, 10.0)
  @test.assert_eq(true, @stats.hypergeometric_cdf(k, 50.0, 20.0, 10.0) >= q)
  @test.assert_eq(
    true,
    @stats.hypergeometric_cdf(k - 1.0, 50.0, 20.0, 10.0) < q,
  )
  // 同样的定义自检落在 isf 一侧
  let k2 = @stats.hypergeometric_isf(0.3, 50.0, 20.0, 10.0)
  @test.assert_eq(true, @stats.hypergeometric_sf(k2, 50.0, 20.0, 10.0) <= 0.3)
  @test.assert_eq(
    true,
    @stats.hypergeometric_sf(k2 - 1.0, 50.0, 20.0, 10.0) > 0.3,
  )
}

///|
test "hypergeometric functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.hypergeometric_pmf(1.0, -1.0, 2.0, 3.0) |> ignore },
    fn() raise { @stats.hypergeometric_pmf(1.0, 10.5, 2.0, 3.0) |> ignore },
    fn() raise { @stats.hypergeometric_pmf(1.0, 10.0, -1.0, 3.0) |> ignore },
    fn() raise { @stats.hypergeometric_pmf(1.0, 10.0, 11.0, 3.0) |> ignore },
    fn() raise { @stats.hypergeometric_pmf(1.0, 10.0, 2.5, 3.0) |> ignore },
    fn() raise { @stats.hypergeometric_pmf(1.0, 10.0, 2.0, -1.0) |> ignore },
    fn() raise { @stats.hypergeometric_pmf(1.0, 10.0, 2.0, 11.0) |> ignore },
    fn() raise { @stats.hypergeometric_pmf(1.0, 10.0, 2.0, 3.5) |> ignore },
    fn() raise { @stats.hypergeometric_logpmf(1.0, -1.0, 2.0, 3.0) |> ignore },
    fn() raise { @stats.hypergeometric_cdf(1.0, 10.0, 11.0, 3.0) |> ignore },
    fn() raise { @stats.hypergeometric_logcdf(1.0, 10.0, 2.0, 11.0) |> ignore },
    fn() raise { @stats.hypergeometric_sf(1.0, -1.0, 2.0, 3.0) |> ignore },
    fn() raise { @stats.hypergeometric_logsf(1.0, 10.0, -1.0, 3.0) |> ignore },
    fn() raise { @stats.hypergeometric_ppf(0.5, -1.0, 2.0, 3.0) |> ignore },
    fn() raise { @stats.hypergeometric_isf(0.5, 10.5, 2.0, 3.0) |> ignore },
    fn() raise { @stats.hypergeometric_ppf(-0.1, 10.0, 2.0, 3.0) |> ignore },
    fn() raise { @stats.hypergeometric_ppf(1.5, 10.0, 2.0, 3.0) |> ignore },
    fn() raise { @stats.hypergeometric_isf(-0.1, 10.0, 2.0, 3.0) |> ignore },
    fn() raise { @stats.hypergeometric_isf(1.5, 10.0, 2.0, 3.0) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
