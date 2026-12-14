///|
/// 负超几何分布 NHGeom(N, K, r) 的 pmf/logpmf/cdf/logcdf/sf/logsf/ppf/isf 回归。
/// 黄金值由 mpmath 40 位精度计算；容差 1e-13（求和误差）。

///|
fn _nh_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "neg_hypergeometric pmf and logpmf match golden values" {
  @test.assert_eq(
    true,
    _nh_close(
      @stats.neg_hypergeometric_pmf(0.0, 40.0, 15.0, 4.0),
      0.01493598862019914651494,
    ),
  )
  @test.assert_eq(
    true,
    _nh_close(
      @stats.neg_hypergeometric_pmf(3.0, 40.0, 15.0, 4.0),
      0.0962262572169692912727,
    ),
  )
  @test.assert_eq(
    true,
    _nh_close(
      @stats.neg_hypergeometric_pmf(8.0, 40.0, 15.0, 4.0),
      0.08808475589375936166488,
    ),
  )
  @test.assert_eq(
    true,
    _nh_close(
      @stats.neg_hypergeometric_pmf(25.0, 40.0, 15.0, 4.0),
      8.14411907576999853592e-8,
    ),
  )
  @test.assert_eq(
    true,
    _nh_close(
      @stats.neg_hypergeometric_logpmf(3.0, 40.0, 15.0, 4.0),
      -2.341053014509585235201,
    ),
  )
  @test.assert_eq(
    true,
    _nh_close(
      @stats.neg_hypergeometric_logpmf(8.0, 40.0, 15.0, 4.0),
      -2.429455792864643054016,
    ),
  )
  // 支撑集外与非整数点没有质量
  @test.assert_eq(
    true,
    _nh_close(@stats.neg_hypergeometric_pmf(-1.0, 40.0, 15.0, 4.0), 0.0),
  )
  @test.assert_eq(
    true,
    _nh_close(@stats.neg_hypergeometric_pmf(26.0, 40.0, 15.0, 4.0), 0.0),
  )
  @test.assert_eq(
    true,
    _nh_close(@stats.neg_hypergeometric_pmf(2.5, 40.0, 15.0, 4.0), 0.0),
  )
  @test.assert_eq(
    true,
    @stats.neg_hypergeometric_logpmf(-1.0, 40.0, 15.0, 4.0).is_inf(),
  )
  @test.assert_eq(
    true,
    @stats.neg_hypergeometric_logpmf(26.0, 40.0, 15.0, 4.0).is_inf(),
  )
  // 全支撑集求和为 1
  let mut total = 0.0
  let mut k = 0.0
  while k <= 25.0 {
    total += @stats.neg_hypergeometric_pmf(k, 40.0, 15.0, 4.0)
    k += 1.0
  }
  @test.assert_eq(true, _nh_close(total, 1.0))
  // r = K 时 log_gamma(N-r-k+1) 与 log_gamma(N-K-k+1) 在 k = N-K+1 同时落在极点上：
  // 支撑集上界守卫必须挡在前面，否则 -inf + inf 相消成 NaN
  @test.assert_eq(
    true,
    _nh_close(@stats.neg_hypergeometric_pmf(4.0, 6.0, 3.0, 3.0), 0.0),
  )
  @test.assert_eq(
    true,
    @stats.neg_hypergeometric_logpmf(4.0, 6.0, 3.0, 3.0).is_inf(),
  )
}

///|
test "neg_hypergeometric cdf logcdf sf logsf match golden values" {
  @test.assert_eq(
    true,
    _nh_close(
      @stats.neg_hypergeometric_cdf(3.0, 40.0, 15.0, 4.0),
      0.2237748584497810504002,
    ),
  )
  @test.assert_eq(
    true,
    _nh_close(
      @stats.neg_hypergeometric_cdf(8.0, 40.0, 15.0, 4.0),
      0.7592858431290021946307,
    ),
  )
  @test.assert_eq(
    true,
    _nh_close(
      @stats.neg_hypergeometric_sf(3.0, 40.0, 15.0, 4.0),
      0.7762251415502189495998,
    ),
  )
  @test.assert_eq(
    true,
    _nh_close(
      @stats.neg_hypergeometric_sf(8.0, 40.0, 15.0, 4.0),
      0.2407141568709978053693,
    ),
  )
  @test.assert_eq(
    true,
    _nh_close(
      @stats.neg_hypergeometric_logcdf(3.0, 40.0, 15.0, 4.0),
      @math.ln(0.2237748584497810504002),
    ),
  )
  @test.assert_eq(
    true,
    _nh_close(
      @stats.neg_hypergeometric_logsf(3.0, 40.0, 15.0, 4.0),
      @math.ln(0.7762251415502189495998),
    ),
  )
  // floor 口径：3.7 与 3.0 同值
  @test.assert_eq(
    true,
    _nh_close(
      @stats.neg_hypergeometric_cdf(3.7, 40.0, 15.0, 4.0),
      @stats.neg_hypergeometric_cdf(3.0, 40.0, 15.0, 4.0),
    ),
  )
  // 支撑集外的两侧
  @test.assert_eq(
    true,
    _nh_close(@stats.neg_hypergeometric_cdf(-0.5, 40.0, 15.0, 4.0), 0.0),
  )
  @test.assert_eq(
    true,
    _nh_close(@stats.neg_hypergeometric_sf(-0.5, 40.0, 15.0, 4.0), 1.0),
  )
  @test.assert_eq(
    true,
    @stats.neg_hypergeometric_logcdf(-0.5, 40.0, 15.0, 4.0).is_inf(),
  )
  @test.assert_eq(
    true,
    _nh_close(@stats.neg_hypergeometric_logsf(-0.5, 40.0, 15.0, 4.0), 0.0),
  )
  @test.assert_eq(
    true,
    _nh_close(@stats.neg_hypergeometric_cdf(25.0, 40.0, 15.0, 4.0), 1.0),
  )
  @test.assert_eq(
    true,
    _nh_close(@stats.neg_hypergeometric_sf(25.0, 40.0, 15.0, 4.0), 0.0),
  )
  @test.assert_eq(
    true,
    @stats.neg_hypergeometric_logsf(25.0, 40.0, 15.0, 4.0).is_inf(),
  )
  @test.assert_eq(
    true,
    _nh_close(
      @stats.neg_hypergeometric_cdf(3.0, 40.0, 15.0, 4.0) +
      @stats.neg_hypergeometric_sf(3.0, 40.0, 15.0, 4.0),
      1.0,
    ),
  )
}

///|
test "neg_hypergeometric ppf and isf return the minimal integer" {
  @test.assert_eq(
    true,
    _nh_close(@stats.neg_hypergeometric_ppf(0.5, 40.0, 15.0, 4.0), 6.0),
  )
  @test.assert_eq(
    true,
    _nh_close(@stats.neg_hypergeometric_ppf(0.9, 40.0, 15.0, 4.0), 11.0),
  )
  @test.assert_eq(
    true,
    _nh_close(@stats.neg_hypergeometric_isf(0.1, 40.0, 15.0, 4.0), 11.0),
  )
  @test.assert_eq(
    true,
    _nh_close(@stats.neg_hypergeometric_isf(0.02, 40.0, 15.0, 4.0), 14.0),
  )
  @test.assert_eq(
    true,
    _nh_close(@stats.neg_hypergeometric_ppf(0.0, 40.0, 15.0, 4.0), 0.0),
  )
  @test.assert_eq(
    true,
    _nh_close(@stats.neg_hypergeometric_ppf(1.0, 40.0, 15.0, 4.0), 25.0),
  )
  @test.assert_eq(
    true,
    _nh_close(@stats.neg_hypergeometric_isf(0.0, 40.0, 15.0, 4.0), 25.0),
  )
  @test.assert_eq(
    true,
    _nh_close(@stats.neg_hypergeometric_isf(1.0, 40.0, 15.0, 4.0), 0.0),
  )
  // K = r = 1 时每次抽取都以 1/N 的概率直接成功，
  // 失败数在 0..N-1 上均匀
  @test.assert_eq(
    true,
    _nh_close(@stats.neg_hypergeometric_pmf(0.0, 6.0, 1.0, 1.0), 1.0 / 6.0),
  )
  @test.assert_eq(
    true,
    _nh_close(@stats.neg_hypergeometric_pmf(5.0, 6.0, 1.0, 1.0), 1.0 / 6.0),
  )
  @test.assert_eq(
    true,
    _nh_close(@stats.neg_hypergeometric_ppf(1.0, 6.0, 1.0, 1.0), 5.0),
  )
  // 定义自检：ppf(p) 是第一个 cdf ≥ p 的整数
  let q = 0.37
  let k = @stats.neg_hypergeometric_ppf(q, 40.0, 15.0, 4.0)
  @test.assert_eq(true, @stats.neg_hypergeometric_cdf(k, 40.0, 15.0, 4.0) >= q)
  @test.assert_eq(
    true,
    @stats.neg_hypergeometric_cdf(k - 1.0, 40.0, 15.0, 4.0) < q,
  )
  let k2 = @stats.neg_hypergeometric_isf(0.3, 40.0, 15.0, 4.0)
  @test.assert_eq(
    true,
    @stats.neg_hypergeometric_sf(k2, 40.0, 15.0, 4.0) <= 0.3,
  )
  @test.assert_eq(
    true,
    @stats.neg_hypergeometric_sf(k2 - 1.0, 40.0, 15.0, 4.0) > 0.3,
  )
  // ppf 与 isf 互补
  @test.assert_eq(
    true,
    _nh_close(
      @stats.neg_hypergeometric_ppf(0.999, 40.0, 15.0, 4.0),
      @stats.neg_hypergeometric_isf(0.001, 40.0, 15.0, 4.0),
    ),
  )
}

///|
test "neg_hypergeometric functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.neg_hypergeometric_pmf(1.0, 0.0, 1.0, 1.0) |> ignore },
    fn() raise { @stats.neg_hypergeometric_pmf(1.0, 40.5, 15.0, 4.0) |> ignore },
    fn() raise { @stats.neg_hypergeometric_pmf(1.0, 40.0, 0.0, 4.0) |> ignore },
    fn() raise { @stats.neg_hypergeometric_pmf(1.0, 40.0, 41.0, 4.0) |> ignore },
    fn() raise { @stats.neg_hypergeometric_pmf(1.0, 40.0, 15.5, 4.0) |> ignore },
    fn() raise { @stats.neg_hypergeometric_pmf(1.0, 40.0, 15.0, 0.0) |> ignore },
    fn() raise {
      @stats.neg_hypergeometric_pmf(1.0, 40.0, 15.0, 16.0) |> ignore
    },
    fn() raise { @stats.neg_hypergeometric_pmf(1.0, 40.0, 15.0, 3.5) |> ignore },
    fn() raise {
      @stats.neg_hypergeometric_logpmf(1.0, 0.0, 1.0, 1.0) |> ignore
    },
    fn() raise {
      @stats.neg_hypergeometric_logpmf(1.0, 40.0, 15.0, 16.0) |> ignore
    },
    fn() raise { @stats.neg_hypergeometric_cdf(1.0, 40.5, 15.0, 4.0) |> ignore },
    fn() raise {
      @stats.neg_hypergeometric_logcdf(1.0, 40.0, 0.0, 4.0) |> ignore
    },
    fn() raise { @stats.neg_hypergeometric_sf(1.0, 0.0, 1.0, 1.0) |> ignore },
    fn() raise {
      @stats.neg_hypergeometric_logsf(1.0, 40.0, 15.0, 0.0) |> ignore
    },
    fn() raise { @stats.neg_hypergeometric_ppf(0.5, 0.0, 1.0, 1.0) |> ignore },
    fn() raise { @stats.neg_hypergeometric_isf(0.5, 40.5, 15.0, 4.0) |> ignore },
    fn() raise {
      @stats.neg_hypergeometric_ppf(-0.1, 40.0, 15.0, 4.0) |> ignore
    },
    fn() raise { @stats.neg_hypergeometric_ppf(1.5, 40.0, 15.0, 4.0) |> ignore },
    fn() raise {
      @stats.neg_hypergeometric_isf(-0.1, 40.0, 15.0, 4.0) |> ignore
    },
    fn() raise { @stats.neg_hypergeometric_isf(1.5, 40.0, 15.0, 4.0) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
