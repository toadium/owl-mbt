///|
/// Kumaraswamy 分布 Kumaraswamy(a, b) 的 pdf/logpdf/cdf/logcdf/ppf/sf/logsf/isf 黄金值回归。
/// 黄金值由 mpmath（40 位十进制）算得；容差 1e-13（绝对值）。

///|
fn _kumaraswamy_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "kumaraswamy pdf and logpdf match golden values" {
  // Kumaraswamy(a = 2, b = 3)
  @test.assert_eq(
    true,
    _kumaraswamy_close(@stats.kumaraswamy_pdf(0.1, 2.0, 3.0), 0.58806),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(@stats.kumaraswamy_pdf(0.3, 2.0, 3.0), 1.49058),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(@stats.kumaraswamy_pdf(0.5, 2.0, 3.0), 1.6875),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(@stats.kumaraswamy_pdf(0.8, 2.0, 3.0), 0.62208),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(@stats.kumaraswamy_pdf(0.95, 2.0, 3.0), 0.054185625),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(
      @stats.kumaraswamy_logpdf(0.1, 2.0, 3.0),
      -0.5309262954729936,
    ),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(
      @stats.kumaraswamy_logpdf(0.5, 2.0, 3.0),
      0.5232481437645478,
    ),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(
      @stats.kumaraswamy_logpdf(0.95, 2.0, 3.0),
      -2.9153396271161667,
    ),
  )
  // 支撑外由夹取给出端点极限
  @test.assert_eq(
    true,
    _kumaraswamy_close(@stats.kumaraswamy_pdf(-0.5, 2.0, 3.0), 0.0),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(@stats.kumaraswamy_pdf(0.0, 2.0, 3.0), 0.0),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(@stats.kumaraswamy_pdf(1.5, 2.0, 3.0), 0.0),
  )
  @test.assert_eq(true, @stats.kumaraswamy_logpdf(0.0, 2.0, 3.0).is_inf())
  @test.assert_eq(true, @stats.kumaraswamy_logpdf(1.5, 2.0, 3.0).is_inf())
  @test.assert_eq(true, @stats.kumaraswamy_logpdf(-0.5, 2.0, 3.0).is_inf())
}

///|
test "kumaraswamy cdf and logcdf match golden values" {
  @test.assert_eq(
    true,
    _kumaraswamy_close(@stats.kumaraswamy_cdf(0.1, 2.0, 3.0), 0.029701),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(@stats.kumaraswamy_cdf(0.3, 2.0, 3.0), 0.246429),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(@stats.kumaraswamy_cdf(0.5, 2.0, 3.0), 0.578125),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(@stats.kumaraswamy_cdf(0.8, 2.0, 3.0), 0.953344),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(@stats.kumaraswamy_cdf(0.95, 2.0, 3.0), 0.999073140625),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(
      @stats.kumaraswamy_logcdf(0.1, 2.0, 3.0),
      -3.516574563706636,
    ),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(
      @stats.kumaraswamy_logcdf(0.5, 2.0, 3.0),
      -0.5479651707154474,
    ),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(
      @stats.kumaraswamy_logcdf(0.8, 2.0, 3.0),
      -0.04777947508775394,
    ),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(
      @stats.kumaraswamy_logcdf(0.95, 2.0, 3.0),
      -0.0009272891747469854,
    ),
  )
  // 端点
  @test.assert_eq(
    true,
    _kumaraswamy_close(@stats.kumaraswamy_cdf(0.0, 2.0, 3.0), 0.0),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(@stats.kumaraswamy_cdf(-0.5, 2.0, 3.0), 0.0),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(@stats.kumaraswamy_cdf(1.0, 2.0, 3.0), 1.0),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(@stats.kumaraswamy_cdf(1.5, 2.0, 3.0), 1.0),
  )
  @test.assert_eq(true, @stats.kumaraswamy_logcdf(0.0, 2.0, 3.0).is_inf())
  @test.assert_eq(true, @stats.kumaraswamy_logcdf(-0.5, 2.0, 3.0).is_inf())
  @test.assert_eq(
    true,
    _kumaraswamy_close(@stats.kumaraswamy_logcdf(1.5, 2.0, 3.0), 0.0),
  )
}

///|
test "kumaraswamy sf and logsf match golden values" {
  @test.assert_eq(
    true,
    _kumaraswamy_close(@stats.kumaraswamy_sf(0.1, 2.0, 3.0), 0.970299),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(@stats.kumaraswamy_sf(0.3, 2.0, 3.0), 0.753571),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(@stats.kumaraswamy_sf(0.5, 2.0, 3.0), 0.421875),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(@stats.kumaraswamy_sf(0.8, 2.0, 3.0), 0.046656),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(@stats.kumaraswamy_sf(0.95, 2.0, 3.0), 0.000926859375),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(
      @stats.kumaraswamy_logsf(0.1, 2.0, 3.0),
      -0.030151007560504324,
    ),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(
      @stats.kumaraswamy_logsf(0.5, 2.0, 3.0),
      -0.8630462173553428,
    ),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(
      @stats.kumaraswamy_logsf(0.8, 2.0, 3.0),
      -3.064953742595944,
    ),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(
      @stats.kumaraswamy_logsf(0.95, 2.0, 3.0),
      -6.983708702935007,
    ),
  )
  // 端点
  @test.assert_eq(
    true,
    _kumaraswamy_close(@stats.kumaraswamy_sf(0.0, 2.0, 3.0), 1.0),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(@stats.kumaraswamy_sf(-0.5, 2.0, 3.0), 1.0),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(@stats.kumaraswamy_sf(1.5, 2.0, 3.0), 0.0),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(@stats.kumaraswamy_logsf(0.0, 2.0, 3.0), 0.0),
  )
  @test.assert_eq(true, @stats.kumaraswamy_logsf(1.5, 2.0, 3.0).is_inf())
  @test.assert_eq(true, @stats.kumaraswamy_logsf(1.5, 2.0, 3.0) < 0.0)
  // 互补与对数一致
  @test.assert_eq(
    true,
    _kumaraswamy_close(
      @stats.kumaraswamy_cdf(0.37, 2.0, 3.0) +
      @stats.kumaraswamy_sf(0.37, 2.0, 3.0),
      1.0,
    ),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(
      @stats.kumaraswamy_logsf(0.37, 2.0, 3.0),
      @math.ln(@stats.kumaraswamy_sf(0.37, 2.0, 3.0)),
    ),
  )
}

///|
test "kumaraswamy ppf and isf invert cdf" {
  @test.assert_eq(
    true,
    _kumaraswamy_close(
      @stats.kumaraswamy_ppf(0.1, 2.0, 3.0),
      0.18577032969333462,
    ),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(
      @stats.kumaraswamy_ppf(0.25, 2.0, 3.0),
      0.30238998591873073,
    ),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(
      @stats.kumaraswamy_ppf(0.5, 2.0, 3.0),
      0.45420201894740655,
    ),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(
      @stats.kumaraswamy_ppf(0.75, 2.0, 3.0),
      0.6083087004577227,
    ),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(
      @stats.kumaraswamy_ppf(0.9, 2.0, 3.0),
      0.7320116915997463,
    ),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(
      @stats.kumaraswamy_isf(0.1, 2.0, 3.0),
      0.7320116915997463,
    ),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(
      @stats.kumaraswamy_isf(0.25, 2.0, 3.0),
      0.6083087004577227,
    ),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(
      @stats.kumaraswamy_isf(0.5, 2.0, 3.0),
      0.45420201894740655,
    ),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(
      @stats.kumaraswamy_isf(0.75, 2.0, 3.0),
      0.30238998591873073,
    ),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(
      @stats.kumaraswamy_isf(0.9, 2.0, 3.0),
      0.18577032969333462,
    ),
  )
  // 端点
  @test.assert_eq(
    true,
    _kumaraswamy_close(@stats.kumaraswamy_ppf(0.0, 2.0, 3.0), 0.0),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(@stats.kumaraswamy_ppf(1.0, 2.0, 3.0), 1.0),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(@stats.kumaraswamy_isf(0.0, 2.0, 3.0), 1.0),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(@stats.kumaraswamy_isf(1.0, 2.0, 3.0), 0.0),
  )
  // round-trip
  @test.assert_eq(
    true,
    _kumaraswamy_close(
      @stats.kumaraswamy_ppf(@stats.kumaraswamy_cdf(0.42, 2.0, 3.0), 2.0, 3.0),
      0.42,
    ),
  )
  @test.assert_eq(
    true,
    _kumaraswamy_close(
      @stats.kumaraswamy_isf(@stats.kumaraswamy_sf(0.66, 2.0, 3.0), 2.0, 3.0),
      0.66,
    ),
  )
}

///|
test "kumaraswamy functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.kumaraswamy_pdf(0.5, 0.0, 3.0) |> ignore },
    fn() raise { @stats.kumaraswamy_logpdf(0.5, -1.0, 3.0) |> ignore },
    fn() raise { @stats.kumaraswamy_cdf(0.5, 2.0, 0.0) |> ignore },
    fn() raise { @stats.kumaraswamy_logcdf(0.5, 2.0, -2.0) |> ignore },
    fn() raise { @stats.kumaraswamy_sf(0.5, 0.0, 3.0) |> ignore },
    fn() raise { @stats.kumaraswamy_logsf(0.5, 2.0, 0.0) |> ignore },
    fn() raise { @stats.kumaraswamy_ppf(0.5, -3.0, 3.0) |> ignore },
    fn() raise { @stats.kumaraswamy_isf(0.5, 2.0, -4.0) |> ignore },
    fn() raise { @stats.kumaraswamy_ppf(-0.1, 2.0, 3.0) |> ignore },
    fn() raise { @stats.kumaraswamy_ppf(1.5, 2.0, 3.0) |> ignore },
    fn() raise { @stats.kumaraswamy_isf(-0.1, 2.0, 3.0) |> ignore },
    fn() raise { @stats.kumaraswamy_isf(1.5, 2.0, 3.0) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
