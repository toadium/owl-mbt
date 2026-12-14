///|
/// 离散幂律分布 Zipf(N, s) 的 pmf/logpmf/cdf/logcdf/sf/logsf/ppf/isf 回归。
/// 黄金值由 mpmath 40 位精度计算；容差 1e-13（截断和误差）。

///|
fn _zipf_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "zipf pmf and logpmf match golden values" {
  @test.assert_eq(
    true,
    _zipf_close(@stats.zipf_pmf(1.0, 12.0, 1.3), 0.4220009575692192908733),
  )
  @test.assert_eq(
    true,
    _zipf_close(@stats.zipf_pmf(5.0, 12.0, 1.3), 0.05207777618409565349286),
  )
  @test.assert_eq(
    true,
    _zipf_close(@stats.zipf_pmf(12.0, 12.0, 1.3), 0.0166869827333967335487),
  )
  @test.assert_eq(
    true,
    _zipf_close(@stats.zipf_logpmf(1.0, 12.0, 1.3), -0.8627476958273269717145),
  )
  @test.assert_eq(
    true,
    _zipf_close(@stats.zipf_logpmf(5.0, 12.0, 1.3), -2.955016981991657458695),
  )
  @test.assert_eq(
    true,
    _zipf_close(@stats.zipf_logpmf(12.0, 12.0, 1.3), -4.093126340551727375013),
  )
  // 支撑集外与非整数点没有质量
  @test.assert_eq(true, _zipf_close(@stats.zipf_pmf(0.0, 12.0, 1.3), 0.0))
  @test.assert_eq(true, _zipf_close(@stats.zipf_pmf(13.0, 12.0, 1.3), 0.0))
  @test.assert_eq(true, _zipf_close(@stats.zipf_pmf(2.5, 12.0, 1.3), 0.0))
  @test.assert_eq(true, @stats.zipf_logpmf(0.0, 12.0, 1.3).is_inf())
  @test.assert_eq(true, @stats.zipf_logpmf(13.0, 12.0, 1.3).is_inf())
  @test.assert_eq(true, @stats.zipf_logpmf(2.5, 12.0, 1.3).is_inf())
  // 全支撑集求和为 1
  let mut total = 0.0
  let mut k = 1.0
  while k <= 12.0 {
    total += @stats.zipf_pmf(k, 12.0, 1.3)
    k += 1.0
  }
  @test.assert_eq(true, _zipf_close(total, 1.0))
}

///|
test "zipf cdf logcdf sf logsf match golden values" {
  @test.assert_eq(
    true,
    _zipf_close(@stats.zipf_cdf(1.0, 12.0, 1.3), 0.4220009575692192908733),
  )
  @test.assert_eq(
    true,
    _zipf_close(@stats.zipf_cdf(5.0, 12.0, 1.3), 0.8162395232080469085853),
  )
  @test.assert_eq(
    true,
    _zipf_close(@stats.zipf_sf(5.0, 12.0, 1.3), 0.1837604767919530914147),
  )
  @test.assert_eq(
    true,
    _zipf_close(@stats.zipf_sf(11.0, 12.0, 1.3), 0.0166869827333967335487),
  )
  @test.assert_eq(
    true,
    _zipf_close(
      @stats.zipf_logcdf(5.0, 12.0, 1.3),
      @math.ln(0.8162395232080469085853),
    ),
  )
  @test.assert_eq(
    true,
    _zipf_close(
      @stats.zipf_logsf(5.0, 12.0, 1.3),
      @math.ln(0.1837604767919530914147),
    ),
  )
  // sf(0) 按定义是支撑集上方的整条尾巴
  @test.assert_eq(
    true,
    _zipf_close(
      @stats.zipf_sf(11.0, 12.0, 1.3),
      @stats.zipf_pmf(12.0, 12.0, 1.3),
    ),
  )
  // floor 口径：5.7 与 5.0 同值
  @test.assert_eq(
    true,
    _zipf_close(
      @stats.zipf_cdf(5.7, 12.0, 1.3),
      @stats.zipf_cdf(5.0, 12.0, 1.3),
    ),
  )
  // 支撑集外的两侧
  @test.assert_eq(true, _zipf_close(@stats.zipf_cdf(0.5, 12.0, 1.3), 0.0))
  @test.assert_eq(true, _zipf_close(@stats.zipf_sf(0.5, 12.0, 1.3), 1.0))
  @test.assert_eq(true, @stats.zipf_logcdf(0.5, 12.0, 1.3).is_inf())
  @test.assert_eq(true, _zipf_close(@stats.zipf_logsf(0.5, 12.0, 1.3), 0.0))
  @test.assert_eq(true, _zipf_close(@stats.zipf_cdf(12.0, 12.0, 1.3), 1.0))
  @test.assert_eq(true, _zipf_close(@stats.zipf_sf(12.0, 12.0, 1.3), 0.0))
  @test.assert_eq(true, @stats.zipf_logsf(12.0, 12.0, 1.3).is_inf())
  @test.assert_eq(
    true,
    _zipf_close(
      @stats.zipf_cdf(5.0, 12.0, 1.3) + @stats.zipf_sf(5.0, 12.0, 1.3),
      1.0,
    ),
  )
}

///|
test "zipf ppf and isf return the minimal integer" {
  @test.assert_eq(true, _zipf_close(@stats.zipf_ppf(0.6, 12.0, 1.3), 3.0))
  @test.assert_eq(true, _zipf_close(@stats.zipf_ppf(0.95, 12.0, 1.3), 10.0))
  @test.assert_eq(true, _zipf_close(@stats.zipf_isf(0.2, 12.0, 1.3), 5.0))
  @test.assert_eq(true, _zipf_close(@stats.zipf_isf(0.05, 12.0, 1.3), 10.0))
  @test.assert_eq(true, _zipf_close(@stats.zipf_ppf(0.0, 12.0, 1.3), 1.0))
  @test.assert_eq(true, _zipf_close(@stats.zipf_ppf(1.0, 12.0, 1.3), 12.0))
  @test.assert_eq(true, _zipf_close(@stats.zipf_isf(0.0, 12.0, 1.3), 12.0))
  @test.assert_eq(true, _zipf_close(@stats.zipf_isf(1.0, 12.0, 1.3), 1.0))
  // 定义自检：ppf(p) 是第一个 cdf ≥ p 的整数
  let q = 0.37
  let k = @stats.zipf_ppf(q, 12.0, 1.3)
  @test.assert_eq(true, @stats.zipf_cdf(k, 12.0, 1.3) >= q)
  @test.assert_eq(true, @stats.zipf_cdf(k - 1.0, 12.0, 1.3) < q)
  let k2 = @stats.zipf_isf(0.3, 12.0, 1.3)
  @test.assert_eq(true, @stats.zipf_sf(k2, 12.0, 1.3) <= 0.3)
  @test.assert_eq(true, @stats.zipf_sf(k2 - 1.0, 12.0, 1.3) > 0.3)
  // ppf 与 isf 互补
  @test.assert_eq(
    true,
    _zipf_close(
      @stats.zipf_ppf(0.999, 12.0, 1.3),
      @stats.zipf_isf(0.001, 12.0, 1.3),
    ),
  )
  // N = 1 的退化情形
  @test.assert_eq(true, _zipf_close(@stats.zipf_pmf(1.0, 1.0, 2.0), 1.0))
  @test.assert_eq(true, _zipf_close(@stats.zipf_cdf(1.0, 1.0, 2.0), 1.0))
}

///|
test "zipf functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.zipf_pmf(1.0, 0.0, 1.3) |> ignore },
    fn() raise { @stats.zipf_pmf(1.0, 12.5, 1.3) |> ignore },
    fn() raise { @stats.zipf_pmf(1.0, 12.0, 0.0) |> ignore },
    fn() raise { @stats.zipf_pmf(1.0, 12.0, -1.0) |> ignore },
    fn() raise { @stats.zipf_logpmf(1.0, 0.0, 1.3) |> ignore },
    fn() raise { @stats.zipf_logpmf(1.0, 12.0, -0.5) |> ignore },
    fn() raise { @stats.zipf_cdf(1.0, 12.5, 1.3) |> ignore },
    fn() raise { @stats.zipf_logcdf(1.0, 0.0, 1.3) |> ignore },
    fn() raise { @stats.zipf_sf(1.0, 12.0, 0.0) |> ignore },
    fn() raise { @stats.zipf_logsf(1.0, 12.0, -2.0) |> ignore },
    fn() raise { @stats.zipf_ppf(0.5, 0.0, 1.3) |> ignore },
    fn() raise { @stats.zipf_isf(0.5, 12.5, 1.3) |> ignore },
    fn() raise { @stats.zipf_ppf(-0.1, 12.0, 1.3) |> ignore },
    fn() raise { @stats.zipf_ppf(1.5, 12.0, 1.3) |> ignore },
    fn() raise { @stats.zipf_isf(-0.1, 12.0, 1.3) |> ignore },
    fn() raise { @stats.zipf_isf(1.5, 12.0, 1.3) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
