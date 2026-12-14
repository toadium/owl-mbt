///|
/// Zipf–Mandelbrot 分布 ZM(N, s, θ) 的 pmf/logpmf/cdf/logcdf/sf/logsf/ppf/isf 回归。
/// 黄金值由 mpmath 40 位精度计算；容差 1e-13（截断和误差）。

///|
fn _zm_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "zipf_mandelbrot pmf and logpmf match golden values" {
  @test.assert_eq(
    true,
    _zm_close(
      @stats.zipf_mandelbrot_pmf(1.0, 10.0, 1.2, 1.5),
      0.2560216122147321433819,
    ),
  )
  @test.assert_eq(
    true,
    _zm_close(
      @stats.zipf_mandelbrot_pmf(5.0, 10.0, 1.2, 1.5),
      0.0813408320407104660152,
    ),
  )
  @test.assert_eq(
    true,
    _zm_close(
      @stats.zipf_mandelbrot_pmf(10.0, 10.0, 1.2, 1.5),
      0.04101731519725971502655,
    ),
  )
  @test.assert_eq(
    true,
    _zm_close(
      @stats.zipf_mandelbrot_logpmf(1.0, 10.0, 1.2, 1.5),
      -1.362493415352173891087,
    ),
  )
  @test.assert_eq(
    true,
    _zm_close(
      @stats.zipf_mandelbrot_logpmf(5.0, 10.0, 1.2, 1.5),
      -2.509107149385097524831,
    ),
  )
  // 支撑集外与非整数点没有质量
  @test.assert_eq(
    true,
    _zm_close(@stats.zipf_mandelbrot_pmf(0.0, 10.0, 1.2, 1.5), 0.0),
  )
  @test.assert_eq(
    true,
    _zm_close(@stats.zipf_mandelbrot_pmf(11.0, 10.0, 1.2, 1.5), 0.0),
  )
  @test.assert_eq(
    true,
    _zm_close(@stats.zipf_mandelbrot_pmf(2.5, 10.0, 1.2, 1.5), 0.0),
  )
  @test.assert_eq(
    true,
    @stats.zipf_mandelbrot_logpmf(0.0, 10.0, 1.2, 1.5).is_inf(),
  )
  @test.assert_eq(
    true,
    @stats.zipf_mandelbrot_logpmf(11.0, 10.0, 1.2, 1.5).is_inf(),
  )
  // θ = 0 时与 0.5.8 的 Zipf 完全一致
  @test.assert_eq(
    true,
    _zm_close(
      @stats.zipf_mandelbrot_pmf(5.0, 12.0, 1.3, 0.0),
      @stats.zipf_pmf(5.0, 12.0, 1.3),
    ),
  )
  @test.assert_eq(
    true,
    _zm_close(
      @stats.zipf_mandelbrot_pmf(5.0, 12.0, 1.3, 0.0),
      0.05207777618409565349286,
    ),
  )
  // 全支撑集求和为 1
  let mut total = 0.0
  let mut k = 1.0
  while k <= 10.0 {
    total += @stats.zipf_mandelbrot_pmf(k, 10.0, 1.2, 1.5)
    k += 1.0
  }
  @test.assert_eq(true, _zm_close(total, 1.0))
}

///|
test "zipf_mandelbrot cdf logcdf sf logsf match golden values" {
  @test.assert_eq(
    true,
    _zm_close(
      @stats.zipf_mandelbrot_cdf(1.0, 10.0, 1.2, 1.5),
      0.2560216122147321433819,
    ),
  )
  @test.assert_eq(
    true,
    _zm_close(
      @stats.zipf_mandelbrot_cdf(5.0, 10.0, 1.2, 1.5),
      0.7341887342128254236416,
    ),
  )
  @test.assert_eq(
    true,
    _zm_close(
      @stats.zipf_mandelbrot_sf(5.0, 10.0, 1.2, 1.5),
      0.2658112657871745763584,
    ),
  )
  @test.assert_eq(
    true,
    _zm_close(
      @stats.zipf_mandelbrot_sf(9.0, 10.0, 1.2, 1.5),
      0.04101731519725971502655,
    ),
  )
  @test.assert_eq(
    true,
    _zm_close(
      @stats.zipf_mandelbrot_logcdf(5.0, 10.0, 1.2, 1.5),
      @math.ln(0.7341887342128254236416),
    ),
  )
  @test.assert_eq(
    true,
    _zm_close(
      @stats.zipf_mandelbrot_logsf(5.0, 10.0, 1.2, 1.5),
      @math.ln(0.2658112657871745763584),
    ),
  )
  // floor 口径：5.8 与 5.0 同值
  @test.assert_eq(
    true,
    _zm_close(
      @stats.zipf_mandelbrot_cdf(5.8, 10.0, 1.2, 1.5),
      @stats.zipf_mandelbrot_cdf(5.0, 10.0, 1.2, 1.5),
    ),
  )
  // 支撑集外的两侧
  @test.assert_eq(
    true,
    _zm_close(@stats.zipf_mandelbrot_cdf(0.5, 10.0, 1.2, 1.5), 0.0),
  )
  @test.assert_eq(
    true,
    _zm_close(@stats.zipf_mandelbrot_sf(0.5, 10.0, 1.2, 1.5), 1.0),
  )
  @test.assert_eq(
    true,
    @stats.zipf_mandelbrot_logcdf(0.5, 10.0, 1.2, 1.5).is_inf(),
  )
  @test.assert_eq(
    true,
    _zm_close(@stats.zipf_mandelbrot_logsf(0.5, 10.0, 1.2, 1.5), 0.0),
  )
  @test.assert_eq(
    true,
    _zm_close(@stats.zipf_mandelbrot_cdf(10.0, 10.0, 1.2, 1.5), 1.0),
  )
  @test.assert_eq(
    true,
    _zm_close(@stats.zipf_mandelbrot_sf(10.0, 10.0, 1.2, 1.5), 0.0),
  )
  @test.assert_eq(
    true,
    @stats.zipf_mandelbrot_logsf(10.0, 10.0, 1.2, 1.5).is_inf(),
  )
  @test.assert_eq(
    true,
    _zm_close(
      @stats.zipf_mandelbrot_cdf(5.0, 10.0, 1.2, 1.5) +
      @stats.zipf_mandelbrot_sf(5.0, 10.0, 1.2, 1.5),
      1.0,
    ),
  )
}

///|
test "zipf_mandelbrot ppf and isf return the minimal integer" {
  @test.assert_eq(
    true,
    _zm_close(@stats.zipf_mandelbrot_ppf(0.5, 10.0, 1.2, 1.5), 3.0),
  )
  @test.assert_eq(
    true,
    _zm_close(@stats.zipf_mandelbrot_ppf(0.9, 10.0, 1.2, 1.5), 8.0),
  )
  @test.assert_eq(
    true,
    _zm_close(@stats.zipf_mandelbrot_isf(0.2, 10.0, 1.2, 1.5), 6.0),
  )
  @test.assert_eq(
    true,
    _zm_close(@stats.zipf_mandelbrot_isf(0.05, 10.0, 1.2, 1.5), 9.0),
  )
  @test.assert_eq(
    true,
    _zm_close(@stats.zipf_mandelbrot_ppf(0.0, 10.0, 1.2, 1.5), 1.0),
  )
  @test.assert_eq(
    true,
    _zm_close(@stats.zipf_mandelbrot_ppf(1.0, 10.0, 1.2, 1.5), 10.0),
  )
  @test.assert_eq(
    true,
    _zm_close(@stats.zipf_mandelbrot_isf(0.0, 10.0, 1.2, 1.5), 10.0),
  )
  @test.assert_eq(
    true,
    _zm_close(@stats.zipf_mandelbrot_isf(1.0, 10.0, 1.2, 1.5), 1.0),
  )
  // 定义自检：ppf(p) 是第一个 cdf ≥ p 的整数
  let q = 0.41
  let k = @stats.zipf_mandelbrot_ppf(q, 10.0, 1.2, 1.5)
  @test.assert_eq(true, @stats.zipf_mandelbrot_cdf(k, 10.0, 1.2, 1.5) >= q)
  @test.assert_eq(true, @stats.zipf_mandelbrot_cdf(k - 1.0, 10.0, 1.2, 1.5) < q)
  let k2 = @stats.zipf_mandelbrot_isf(0.3, 10.0, 1.2, 1.5)
  @test.assert_eq(true, @stats.zipf_mandelbrot_sf(k2, 10.0, 1.2, 1.5) <= 0.3)
  @test.assert_eq(
    true,
    @stats.zipf_mandelbrot_sf(k2 - 1.0, 10.0, 1.2, 1.5) > 0.3,
  )
  // ppf 与 isf 互补
  @test.assert_eq(
    true,
    _zm_close(
      @stats.zipf_mandelbrot_ppf(0.999, 10.0, 1.2, 1.5),
      @stats.zipf_mandelbrot_isf(0.001, 10.0, 1.2, 1.5),
    ),
  )
  // N = 1 的退化情形
  @test.assert_eq(
    true,
    _zm_close(@stats.zipf_mandelbrot_pmf(1.0, 1.0, 2.0, 3.0), 1.0),
  )
}

///|
test "zipf_mandelbrot functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.zipf_mandelbrot_pmf(1.0, 0.0, 1.2, 1.5) |> ignore },
    fn() raise { @stats.zipf_mandelbrot_pmf(1.0, 10.5, 1.2, 1.5) |> ignore },
    fn() raise { @stats.zipf_mandelbrot_pmf(1.0, 10.0, 0.0, 1.5) |> ignore },
    fn() raise { @stats.zipf_mandelbrot_pmf(1.0, 10.0, 1.2, -0.5) |> ignore },
    fn() raise { @stats.zipf_mandelbrot_logpmf(1.0, 0.0, 1.2, 1.5) |> ignore },
    fn() raise { @stats.zipf_mandelbrot_logpmf(1.0, 10.0, -1.0, 1.5) |> ignore },
    fn() raise { @stats.zipf_mandelbrot_logpmf(1.0, 10.0, 1.2, -1.0) |> ignore },
    fn() raise { @stats.zipf_mandelbrot_cdf(1.0, 10.5, 1.2, 1.5) |> ignore },
    fn() raise { @stats.zipf_mandelbrot_logcdf(1.0, 10.0, 1.2, -1.0) |> ignore },
    fn() raise { @stats.zipf_mandelbrot_sf(1.0, 0.0, 1.2, 1.5) |> ignore },
    fn() raise { @stats.zipf_mandelbrot_logsf(1.0, 10.0, 0.0, 1.5) |> ignore },
    fn() raise { @stats.zipf_mandelbrot_ppf(0.5, 0.0, 1.2, 1.5) |> ignore },
    fn() raise { @stats.zipf_mandelbrot_isf(0.5, 10.5, 1.2, 1.5) |> ignore },
    fn() raise { @stats.zipf_mandelbrot_ppf(-0.1, 10.0, 1.2, 1.5) |> ignore },
    fn() raise { @stats.zipf_mandelbrot_ppf(1.5, 10.0, 1.2, 1.5) |> ignore },
    fn() raise { @stats.zipf_mandelbrot_isf(-0.1, 10.0, 1.2, 1.5) |> ignore },
    fn() raise { @stats.zipf_mandelbrot_isf(1.5, 10.0, 1.2, 1.5) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
