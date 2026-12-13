///|
/// 均匀分布 U(a, b) 的 pdf/logpdf/cdf/logcdf/ppf/sf/logsf/isf 黄金值回归。
/// 黄金值由 Python 算术直接给出；容差 1e-12（绝对值）。

///|
fn _uniform_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-12
}

///|
test "uniform pdf and logpdf match golden values" {
  // U(2, 5)：密度恒为 1/3
  @test.assert_eq(
    true,
    _uniform_close(@stats.uniform_pdf(3.0, 2.0, 5.0), 0.3333333333333333),
  )
  @test.assert_eq(
    true,
    _uniform_close(@stats.uniform_pdf(2.0, 2.0, 5.0), 1.0 / 3.0),
  )
  @test.assert_eq(
    true,
    _uniform_close(@stats.uniform_pdf(5.0, 2.0, 5.0), 1.0 / 3.0),
  )
  // 支撑区间外为 0 / -inf
  @test.assert_eq(
    true,
    _uniform_close(@stats.uniform_pdf(1.999, 2.0, 5.0), 0.0),
  )
  @test.assert_eq(
    true,
    _uniform_close(@stats.uniform_pdf(5.001, 2.0, 5.0), 0.0),
  )
  @test.assert_eq(
    true,
    _uniform_close(@stats.uniform_logpdf(3.0, 2.0, 5.0), -1.0986122886681098),
  )
  @test.assert_eq(true, @stats.uniform_logpdf(1.0, 2.0, 5.0).is_inf())
  // logpdf 与 pdf 互为指数关系
  @test.assert_eq(
    true,
    _uniform_close(
      @math.exp(@stats.uniform_logpdf(3.7, -1.0, 4.0)),
      @stats.uniform_pdf(3.7, -1.0, 4.0),
    ),
  )
}

///|
test "uniform cdf logcdf sf logsf match golden values" {
  @test.assert_eq(true, _uniform_close(@stats.uniform_cdf(3.5, 2.0, 5.0), 0.5))
  @test.assert_eq(true, _uniform_close(@stats.uniform_cdf(1.0, 2.0, 5.0), 0.0))
  @test.assert_eq(true, _uniform_close(@stats.uniform_cdf(9.0, 2.0, 5.0), 1.0))
  @test.assert_eq(
    true,
    _uniform_close(@stats.uniform_logcdf(3.5, 2.0, 5.0), -0.6931471805599453),
  )
  @test.assert_eq(true, @stats.uniform_logcdf(2.0, 2.0, 5.0).is_inf())
  @test.assert_eq(
    true,
    _uniform_close(@stats.uniform_logcdf(9.0, 2.0, 5.0), 0.0),
  )
  @test.assert_eq(true, _uniform_close(@stats.uniform_sf(3.5, 2.0, 5.0), 0.5))
  @test.assert_eq(true, _uniform_close(@stats.uniform_sf(1.0, 2.0, 5.0), 1.0))
  @test.assert_eq(true, _uniform_close(@stats.uniform_sf(9.0, 2.0, 5.0), 0.0))
  @test.assert_eq(
    true,
    _uniform_close(@stats.uniform_logsf(3.5, 2.0, 5.0), -0.6931471805599453),
  )
  @test.assert_eq(
    true,
    _uniform_close(@stats.uniform_logsf(1.0, 2.0, 5.0), 0.0),
  )
  @test.assert_eq(true, @stats.uniform_logsf(9.0, 2.0, 5.0).is_inf())
  // cdf + sf = 1
  @test.assert_eq(
    true,
    _uniform_close(
      @stats.uniform_cdf(2.3, 2.0, 5.0) + @stats.uniform_sf(2.3, 2.0, 5.0),
      1.0,
    ),
  )
}

///|
test "uniform ppf and isf invert cdf" {
  @test.assert_eq(
    true,
    _uniform_close(@stats.uniform_ppf(0.25, 2.0, 5.0), 2.75),
  )
  @test.assert_eq(true, _uniform_close(@stats.uniform_ppf(0.5, 2.0, 5.0), 3.5))
  // 端点精确
  @test.assert_eq(true, _uniform_close(@stats.uniform_ppf(0.0, 2.0, 5.0), 2.0))
  @test.assert_eq(true, _uniform_close(@stats.uniform_ppf(1.0, 2.0, 5.0), 5.0))
  @test.assert_eq(
    true,
    _uniform_close(@stats.uniform_isf(0.25, 2.0, 5.0), 4.25),
  )
  @test.assert_eq(true, _uniform_close(@stats.uniform_isf(0.0, 2.0, 5.0), 5.0))
  @test.assert_eq(true, _uniform_close(@stats.uniform_isf(1.0, 2.0, 5.0), 2.0))
  // round-trip：ppf(cdf(x)) = x，isf(sf(x)) = x
  @test.assert_eq(
    true,
    _uniform_close(
      @stats.uniform_ppf(@stats.uniform_cdf(4.1, 1.0, 6.0), 1.0, 6.0),
      4.1,
    ),
  )
  @test.assert_eq(
    true,
    _uniform_close(
      @stats.uniform_isf(@stats.uniform_sf(4.1, 1.0, 6.0), 1.0, 6.0),
      4.1,
    ),
  )
}

///|
test "uniform functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.uniform_pdf(0.0, 1.0, 1.0) |> ignore },
    fn() raise { @stats.uniform_logpdf(0.0, 2.0, 1.0) |> ignore },
    fn() raise { @stats.uniform_cdf(0.0, 1.0, 0.0) |> ignore },
    fn() raise { @stats.uniform_logcdf(0.0, 3.0, 1.0) |> ignore },
    fn() raise { @stats.uniform_sf(0.0, 1.0, 1.0) |> ignore },
    fn() raise { @stats.uniform_logsf(0.0, 2.0, 2.0) |> ignore },
    fn() raise { @stats.uniform_ppf(0.5, 1.0, 0.5) |> ignore },
    fn() raise { @stats.uniform_isf(0.5, 9.0, 3.0) |> ignore },
    fn() raise { @stats.uniform_ppf(-0.1, 0.0, 1.0) |> ignore },
    fn() raise { @stats.uniform_ppf(1.5, 0.0, 1.0) |> ignore },
    fn() raise { @stats.uniform_isf(-0.1, 0.0, 1.0) |> ignore },
    fn() raise { @stats.uniform_isf(1.5, 0.0, 1.0) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
