///|
/// LogitNormal(mu = 0.5, sigma = 0.8) 的八个入口黄金值回归。
/// 黄金值由 mpmath（40 位十进制）算得；容差 1e-13（绝对值）。

///|
fn _logit_normal_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "logit normal pdf and logpdf match golden values" {
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_pdf(0.05, 0.5, 0.8),
      0.0009901596936397778,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_logpdf(0.05, 0.5, 0.8),
      -6.91764432113732,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_pdf(0.2, 0.5, 0.8),
      0.19340203838901135,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_logpdf(0.2, 0.5, 0.8),
      -1.642984156261447,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_pdf(0.5, 0.5, 0.8),
      1.640804842751875,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_logpdf(0.5, 0.5, 0.8),
      0.4951868792294276,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_pdf(0.8, 0.5, 0.8),
      1.6872513470115191,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_logpdf(0.8, 0.5, 0.8),
      0.5231007829883823,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_pdf(0.95, 0.5, 0.8),
      0.09857294798841144,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_logpdf(0.95, 0.5, 0.8),
      -2.316958416189757,
    ),
  )
  // 支撑两端：密度为 0 / 对数密度为 -inf
  @test.assert_eq(
    true,
    _logit_normal_close(@stats.logit_normal_pdf(0.0, 0.5, 0.8), 0.0),
  )
  @test.assert_eq(true, @stats.logit_normal_logpdf(0.0, 0.5, 0.8).is_inf())
  @test.assert_eq(
    true,
    _logit_normal_close(@stats.logit_normal_pdf(1.0, 0.5, 0.8), 0.0),
  )
  @test.assert_eq(true, @stats.logit_normal_logpdf(1.0, 0.5, 0.8).is_inf())
  @test.assert_eq(true, @stats.logit_normal_logpdf(-0.5, 0.5, 0.8).is_inf())
}

///|
test "logit normal cdf and logcdf match golden values" {
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_cdf(0.05, 0.5, 0.8),
      8.32861604704795e-06,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_logcdf(0.05, 0.5, 0.8),
      -11.695813256399006,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_cdf(0.2, 0.5, 0.8),
      0.009190114894057357,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_logcdf(0.2, 0.5, 0.8),
      -4.689626840618986,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_cdf(0.5, 0.5, 0.8),
      0.26598552904870054,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_logcdf(0.5, 0.5, 0.8),
      -1.3243133737528388,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_cdf(0.8, 0.5, 0.8),
      0.8660405758413425,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_logcdf(0.8, 0.5, 0.8),
      -0.1438235171970743,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_cdf(0.95, 0.5, 0.8),
      0.998876754508157,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_logcdf(0.95, 0.5, 0.8),
      -0.0011238768048510408,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(@stats.logit_normal_cdf(0.0, 0.5, 0.8), 0.0),
  )
  @test.assert_eq(true, @stats.logit_normal_logcdf(0.0, 0.5, 0.8).is_inf())
  @test.assert_eq(
    true,
    _logit_normal_close(@stats.logit_normal_cdf(1.0, 0.5, 0.8), 1.0),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(@stats.logit_normal_logcdf(1.0, 0.5, 0.8), 0.0),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_cdf(0.42, 0.5, 0.8) +
      @stats.logit_normal_sf(0.42, 0.5, 0.8),
      1.0,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_logcdf(0.63, 0.5, 0.8),
      @math.ln(@stats.logit_normal_cdf(0.63, 0.5, 0.8)),
    ),
  )
}

///|
test "logit normal sf and logsf match golden values" {
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_sf(0.05, 0.5, 0.8),
      0.999991671383953,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_logsf(0.05, 0.5, 0.8),
      -8.328650730163153e-06,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_sf(0.2, 0.5, 0.8),
      0.9908098851059426,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_logsf(0.2, 0.5, 0.8),
      -0.00923260452333986,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_sf(0.5, 0.5, 0.8),
      0.7340144709512995,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_logsf(0.5, 0.5, 0.8),
      -0.3092265353694572,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_sf(0.8, 0.5, 0.8),
      0.13395942415865747,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_logsf(0.8, 0.5, 0.8),
      -2.01021832967199,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_sf(0.95, 0.5, 0.8),
      0.0011232454918429639,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_logsf(0.95, 0.5, 0.8),
      -6.791533023515971,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(@stats.logit_normal_sf(0.0, 0.5, 0.8), 1.0),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(@stats.logit_normal_logsf(0.0, 0.5, 0.8), 0.0),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(@stats.logit_normal_sf(1.0, 0.5, 0.8), 0.0),
  )
  @test.assert_eq(true, @stats.logit_normal_logsf(1.0, 0.5, 0.8).is_inf())
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_logsf(0.77, 0.5, 0.8),
      @math.ln(@stats.logit_normal_sf(0.77, 0.5, 0.8)),
    ),
  )
}

///|
test "logit normal ppf and isf invert cdf" {
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_ppf(0.1, 0.5, 0.8),
      0.3716274725720662,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_isf(0.1, 0.5, 0.8),
      0.821308985422513,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_ppf(0.25, 0.5, 0.8),
      0.4901033426866476,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_isf(0.25, 0.5, 0.8),
      0.7387712359702703,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_ppf(0.5, 0.5, 0.8),
      0.6224593312018546,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_isf(0.5, 0.5, 0.8),
      0.6224593312018546,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_ppf(0.75, 0.5, 0.8),
      0.7387712359702703,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_isf(0.75, 0.5, 0.8),
      0.4901033426866476,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_ppf(0.9, 0.5, 0.8),
      0.821308985422513,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_isf(0.9, 0.5, 0.8),
      0.3716274725720662,
    ),
  )
  // 中位数：p = 0.5 时 ppf 回到 logistic(mu)
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_ppf(0.5, 0.5, 0.8),
      1.0 / (1.0 + @math.exp(-0.5)),
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_isf(0.3, 0.5, 0.8),
      @stats.logit_normal_ppf(0.7, 0.5, 0.8),
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_ppf(@stats.logit_normal_cdf(0.35, 0.5, 0.8), 0.5, 0.8),
      0.35,
    ),
  )
  @test.assert_eq(
    true,
    _logit_normal_close(
      @stats.logit_normal_isf(@stats.logit_normal_sf(0.72, 0.5, 0.8), 0.5, 0.8),
      0.72,
    ),
  )
}

///|
test "logit normal functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.logit_normal_pdf(0.5, 0.5, 0.0) |> ignore },
    fn() raise { @stats.logit_normal_logpdf(0.5, 0.5, -1.0) |> ignore },
    fn() raise { @stats.logit_normal_cdf(0.5, 0.5, 0.0) |> ignore },
    fn() raise { @stats.logit_normal_logcdf(0.5, 0.5, -2.0) |> ignore },
    fn() raise { @stats.logit_normal_sf(0.5, 0.5, 0.0) |> ignore },
    fn() raise { @stats.logit_normal_logsf(0.5, 0.5, 0.0) |> ignore },
    fn() raise { @stats.logit_normal_ppf(0.5, 0.5, -3.0) |> ignore },
    fn() raise { @stats.logit_normal_isf(0.5, 0.5, 0.0) |> ignore },
    fn() raise { @stats.logit_normal_ppf(-0.1, 0.5, 0.8) |> ignore },
    fn() raise { @stats.logit_normal_ppf(1.5, 0.5, 0.8) |> ignore },
    fn() raise { @stats.logit_normal_isf(-0.1, 0.5, 0.8) |> ignore },
    fn() raise { @stats.logit_normal_isf(1.5, 0.5, 0.8) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
