///|
/// Weibull 分布 Weibull(k, lambda) 的 pdf/logpdf/cdf/logcdf/ppf/sf/logsf/isf 黄金值回归。
/// 黄金值由 mpmath（40 位十进制）算得；容差 1e-13（绝对值）。

///|
fn _weibull_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "weibull pdf and logpdf match golden values" {
  // Weibull(k = 1.5, lambda = 2)
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_pdf(0.5, 1.5, 2.0), 0.3309363384692233),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_pdf(1.0, 1.5, 2.0), 0.372391688219422),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_pdf(2.0, 1.5, 2.0), 0.27590958087858174),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_pdf(3.0, 1.5, 2.0), 0.1463042640445423),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_pdf(5.0, 1.5, 2.0), 0.022768351902866135),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_pdf(8.0, 1.5, 2.0), 0.0005031939418537678),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_logpdf(0.5, 1.5, 2.0), -1.1058292530117262),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_logpdf(2.0, 1.5, 2.0), -1.287682072451781),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_logpdf(5.0, 1.5, 2.0), -3.7823837817251776),
  )
  // 支撑边界
  @test.assert_eq(true, _weibull_close(@stats.weibull_pdf(0.0, 1.5, 2.0), 0.0))
  @test.assert_eq(true, _weibull_close(@stats.weibull_pdf(-1.0, 1.5, 2.0), 0.0))
  @test.assert_eq(true, @stats.weibull_logpdf(0.0, 1.5, 2.0).is_inf())
  @test.assert_eq(true, @stats.weibull_logpdf(-1.0, 1.5, 2.0).is_inf())
  @test.assert_eq(true, @stats.weibull_logpdf(0.0, 1.5, 2.0) < 0.0)
}

///|
test "weibull cdf and logcdf match golden values" {
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_cdf(0.5, 1.5, 2.0), 0.1175030974154046),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_cdf(1.0, 1.5, 2.0), 0.2978114986734404),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_cdf(2.0, 1.5, 2.0), 0.6321205588285577),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_cdf(3.0, 1.5, 2.0), 0.8407240915099786),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_cdf(5.0, 1.5, 2.0), 0.9808000398449905),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_logcdf(0.5, 1.5, 2.0), -2.141290584763201),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_logcdf(2.0, 1.5, 2.0), -0.4586751453870819),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_logcdf(3.0, 1.5, 2.0), -0.1734917447628602),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_logcdf(5.0, 1.5, 2.0), -0.01938667317520065),
  )
  // 支撑边界
  @test.assert_eq(true, _weibull_close(@stats.weibull_cdf(0.0, 1.5, 2.0), 0.0))
  @test.assert_eq(true, _weibull_close(@stats.weibull_cdf(-1.0, 1.5, 2.0), 0.0))
  @test.assert_eq(true, @stats.weibull_logcdf(0.0, 1.5, 2.0).is_inf())
  @test.assert_eq(true, @stats.weibull_logcdf(-2.0, 1.5, 2.0).is_inf())
}

///|
test "weibull sf and logsf match golden values" {
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_sf(0.5, 1.5, 2.0), 0.8824969025845955),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_sf(1.0, 1.5, 2.0), 0.7021885013265596),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_sf(2.0, 1.5, 2.0), 0.36787944117144233),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_sf(3.0, 1.5, 2.0), 0.15927590849002137),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_sf(5.0, 1.5, 2.0), 0.019199960155009543),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_sf(8.0, 1.5, 2.0), 0.0003354626279025118),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_logsf(0.5, 1.5, 2.0), -0.125),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_logsf(2.0, 1.5, 2.0), -1.0),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_logsf(5.0, 1.5, 2.0), -3.952847075210474),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_logsf(8.0, 1.5, 2.0), -8.0),
  )
  // 远右尾：logsf 仍精确，sf 已下溢
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_logsf(40.0, 1.5, 2.0), -89.44271909999159),
  )
  @test.assert_eq(true, _weibull_close(@stats.weibull_sf(0.0, 1.5, 2.0), 1.0))
  @test.assert_eq(true, _weibull_close(@stats.weibull_sf(-1.0, 1.5, 2.0), 1.0))
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_logsf(0.0, 1.5, 2.0), 0.0),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_logsf(-1.0, 1.5, 2.0), 0.0),
  )
  // 互补与对数一致
  @test.assert_eq(
    true,
    _weibull_close(
      @stats.weibull_cdf(2.7, 1.5, 2.0) + @stats.weibull_sf(2.7, 1.5, 2.0),
      1.0,
    ),
  )
  @test.assert_eq(
    true,
    _weibull_close(
      @stats.weibull_logsf(2.7, 1.5, 2.0),
      @math.ln(@stats.weibull_sf(2.7, 1.5, 2.0)),
    ),
  )
}

///|
test "weibull ppf and isf invert cdf" {
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_ppf(0.1, 1.5, 2.0), 0.44615105127383416),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_ppf(0.25, 1.5, 2.0), 0.8715758634060475),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_ppf(0.5, 1.5, 2.0), 1.5664395375493027),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_ppf(0.75, 1.5, 2.0), 2.486567769750343),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_ppf(0.9, 1.5, 2.0), 3.487443027192823),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_isf(0.1, 1.5, 2.0), 3.487443027192823),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_isf(0.25, 1.5, 2.0), 2.486567769750343),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_isf(0.5, 1.5, 2.0), 1.5664395375493027),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_isf(0.75, 1.5, 2.0), 0.8715758634060475),
  )
  @test.assert_eq(
    true,
    _weibull_close(@stats.weibull_isf(0.9, 1.5, 2.0), 0.44615105127383416),
  )
  // 端点
  @test.assert_eq(true, _weibull_close(@stats.weibull_ppf(0.0, 1.5, 2.0), 0.0))
  @test.assert_eq(true, @stats.weibull_ppf(1.0, 1.5, 2.0).is_inf())
  @test.assert_eq(true, @stats.weibull_isf(0.0, 1.5, 2.0).is_inf())
  @test.assert_eq(true, _weibull_close(@stats.weibull_isf(1.0, 1.5, 2.0), 0.0))
  // round-trip
  @test.assert_eq(
    true,
    _weibull_close(
      @stats.weibull_ppf(@stats.weibull_cdf(4.2, 1.5, 2.0), 1.5, 2.0),
      4.2,
    ),
  )
  @test.assert_eq(
    true,
    _weibull_close(
      @stats.weibull_isf(@stats.weibull_sf(6.6, 1.5, 2.0), 1.5, 2.0),
      6.6,
    ),
  )
}

///|
test "weibull functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.weibull_pdf(1.0, 0.0, 2.0) |> ignore },
    fn() raise { @stats.weibull_logpdf(1.0, -1.0, 2.0) |> ignore },
    fn() raise { @stats.weibull_cdf(1.0, 1.5, 0.0) |> ignore },
    fn() raise { @stats.weibull_logcdf(1.0, 1.5, -2.0) |> ignore },
    fn() raise { @stats.weibull_sf(1.0, 0.0, 2.0) |> ignore },
    fn() raise { @stats.weibull_logsf(1.0, 1.5, 0.0) |> ignore },
    fn() raise { @stats.weibull_ppf(0.5, -3.0, 2.0) |> ignore },
    fn() raise { @stats.weibull_isf(0.5, 1.5, -4.0) |> ignore },
    fn() raise { @stats.weibull_ppf(-0.1, 1.5, 2.0) |> ignore },
    fn() raise { @stats.weibull_ppf(1.5, 1.5, 2.0) |> ignore },
    fn() raise { @stats.weibull_isf(-0.1, 1.5, 2.0) |> ignore },
    fn() raise { @stats.weibull_isf(1.5, 1.5, 2.0) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
