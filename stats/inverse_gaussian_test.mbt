///|
/// 逆高斯（Wald）分布 IG(mu, lambda) 的 pdf/logpdf/cdf/logcdf/ppf/sf/logsf/isf 黄金值回归。
/// 黄金值由 mpmath（40 位十进制）算得；容差 1e-13（绝对值）。

///|
fn _ig_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "inverse gaussian pdf and logpdf match golden values" {
  // IG(1.5, 3.0)
  @test.assert_eq(
    true,
    _ig_close(@stats.inverse_gaussian_pdf(0.2, 1.5, 3.0), 0.0276312236629252),
  )
  @test.assert_eq(
    true,
    _ig_close(@stats.inverse_gaussian_pdf(0.5, 1.5, 3.0), 0.5151768952550601),
  )
  @test.assert_eq(
    true,
    _ig_close(@stats.inverse_gaussian_pdf(1.5, 1.5, 3.0), 0.3761263890318375),
  )
  @test.assert_eq(
    true,
    _ig_close(@stats.inverse_gaussian_pdf(3.0, 1.5, 3.0), 0.08065690817304778),
  )
  @test.assert_eq(
    true,
    _ig_close(@stats.inverse_gaussian_pdf(5.0, 1.5, 3.0), 0.01206890956118204),
  )
  @test.assert_eq(
    true,
    _ig_close(
      @stats.inverse_gaussian_logpdf(0.2, 1.5, 3.0),
      -3.5888088535528007,
    ),
  )
  @test.assert_eq(
    true,
    _ig_close(
      @stats.inverse_gaussian_logpdf(3.0, 1.5, 3.0),
      -2.5175508218727824,
    ),
  )
  @test.assert_eq(
    true,
    _ig_close(@stats.inverse_gaussian_logpdf(8.0, 1.5, 3.0), -7.009628034723705),
  )
  // 支撑外
  @test.assert_eq(
    true,
    _ig_close(@stats.inverse_gaussian_pdf(0.0, 1.5, 3.0), 0.0),
  )
  @test.assert_eq(
    true,
    _ig_close(@stats.inverse_gaussian_pdf(-2.0, 1.5, 3.0), 0.0),
  )
  @test.assert_eq(true, @stats.inverse_gaussian_logpdf(0.0, 1.5, 3.0).is_inf())
  @test.assert_eq(true, @stats.inverse_gaussian_logpdf(-1.0, 1.5, 3.0).is_inf())
  // logpdf 与 pdf 互为指数关系
  @test.assert_eq(
    true,
    _ig_close(
      @math.exp(@stats.inverse_gaussian_logpdf(0.7, 1.5, 3.0)),
      @stats.inverse_gaussian_pdf(0.7, 1.5, 3.0),
    ),
  )
}

///|
test "inverse gaussian cdf logcdf sf logsf match golden values" {
  @test.assert_eq(
    true,
    _ig_close(@stats.inverse_gaussian_cdf(0.2, 1.5, 3.0), 0.0007048751688035255),
  )
  @test.assert_eq(
    true,
    _ig_close(@stats.inverse_gaussian_cdf(0.5, 1.5, 3.0), 0.08101400873363488),
  )
  @test.assert_eq(
    true,
    _ig_close(@stats.inverse_gaussian_cdf(1.5, 1.5, 3.0), 0.6276978381552529),
  )
  @test.assert_eq(
    true,
    _ig_close(@stats.inverse_gaussian_cdf(3.0, 1.5, 3.0), 0.9150466813289289),
  )
  @test.assert_eq(
    true,
    _ig_close(@stats.inverse_gaussian_cdf(5.0, 1.5, 3.0), 0.9861914822506976),
  )
  @test.assert_eq(
    true,
    _ig_close(@stats.inverse_gaussian_sf(0.2, 1.5, 3.0), 0.9992951248311965),
  )
  @test.assert_eq(
    true,
    _ig_close(@stats.inverse_gaussian_sf(3.0, 1.5, 3.0), 0.08495331867107106),
  )
  @test.assert_eq(
    true,
    _ig_close(@stats.inverse_gaussian_sf(8.0, 1.5, 3.0), 0.0011108768527015694),
  )
  @test.assert_eq(
    true,
    _ig_close(@stats.inverse_gaussian_logcdf(0.2, 1.5, 3.0), -7.257489836356871),
  )
  @test.assert_eq(
    true,
    _ig_close(
      @stats.inverse_gaussian_logcdf(1.5, 1.5, 3.0),
      -0.46569637773778103,
    ),
  )
  @test.assert_eq(
    true,
    _ig_close(@stats.inverse_gaussian_logsf(3.0, 1.5, 3.0), -2.465653365458088),
  )
  @test.assert_eq(
    true,
    _ig_close(@stats.inverse_gaussian_logsf(8.0, 1.5, 3.0), -6.802605618121209),
  )
  // 支撑下界与互补
  @test.assert_eq(
    true,
    _ig_close(@stats.inverse_gaussian_cdf(0.0, 1.5, 3.0), 0.0),
  )
  @test.assert_eq(true, @stats.inverse_gaussian_logcdf(0.0, 1.5, 3.0).is_inf())
  @test.assert_eq(
    true,
    _ig_close(@stats.inverse_gaussian_sf(0.0, 1.5, 3.0), 1.0),
  )
  @test.assert_eq(
    true,
    _ig_close(@stats.inverse_gaussian_logsf(0.0, 1.5, 3.0), 0.0),
  )
  @test.assert_eq(
    true,
    _ig_close(
      @stats.inverse_gaussian_cdf(2.2, 1.5, 3.0) +
      @stats.inverse_gaussian_sf(2.2, 1.5, 3.0),
      1.0,
    ),
  )
  // 左尾极限：第二项与第一项同阶（此点 Phi(u) 已下溢至 0，cdf 全由第二项贡献）
  @test.assert_eq(
    true,
    _ig_close(
      @stats.inverse_gaussian_logcdf(0.02, 1.5, 3.0),
      -75.75082923757869,
    ),
  )
  @test.assert_eq(true, @stats.inverse_gaussian_cdf(0.02, 1.5, 3.0) > 0.0)
  @test.assert_eq(true, @stats.inverse_gaussian_cdf(0.02, 1.5, 3.0) < 1.0e-30)
  // 右尾的 logsf 与 ln(sf) 一致
  @test.assert_eq(
    true,
    _ig_close(
      @stats.inverse_gaussian_logsf(4.0, 1.5, 3.0),
      @math.ln(@stats.inverse_gaussian_sf(4.0, 1.5, 3.0)),
    ),
  )
}

///|
test "inverse gaussian ppf and isf invert cdf" {
  @test.assert_eq(
    true,
    _ig_close(@stats.inverse_gaussian_ppf(0.1, 1.5, 3.0), 0.5354776752796033),
  )
  @test.assert_eq(
    true,
    _ig_close(@stats.inverse_gaussian_ppf(0.25, 1.5, 3.0), 0.7773570504646973),
  )
  @test.assert_eq(
    true,
    _ig_close(@stats.inverse_gaussian_ppf(0.5, 1.5, 3.0), 1.2065085619440024),
  )
  @test.assert_eq(
    true,
    _ig_close(@stats.inverse_gaussian_ppf(0.75, 1.5, 3.0), 1.895029836239876),
  )
  @test.assert_eq(
    true,
    _ig_close(@stats.inverse_gaussian_ppf(0.9, 1.5, 3.0), 2.828993004189791),
  )
  // p 接近 1：需要把上界翻倍若干次（5.37 已越过 2 * mu）
  @test.assert_eq(
    true,
    _ig_close(@stats.inverse_gaussian_ppf(0.99, 1.5, 3.0), 5.371395497056379),
  )
  @test.assert_eq(
    true,
    _ig_close(@stats.inverse_gaussian_isf(0.1, 1.5, 3.0), 2.828993004189791),
  )
  @test.assert_eq(
    true,
    _ig_close(@stats.inverse_gaussian_isf(0.5, 1.5, 3.0), 1.2065085619440024),
  )
  @test.assert_eq(
    true,
    _ig_close(@stats.inverse_gaussian_isf(0.9, 1.5, 3.0), 0.5354776752796033),
  )
  // 端点
  @test.assert_eq(
    true,
    _ig_close(@stats.inverse_gaussian_ppf(0.0, 1.5, 3.0), 0.0),
  )
  @test.assert_eq(true, @stats.inverse_gaussian_ppf(1.0, 1.5, 3.0).is_inf())
  @test.assert_eq(true, @stats.inverse_gaussian_isf(0.0, 1.5, 3.0).is_inf())
  @test.assert_eq(
    true,
    _ig_close(@stats.inverse_gaussian_isf(1.0, 1.5, 3.0), 0.0),
  )
  // round-trip：ppf(cdf(x)) = x，isf(sf(x)) = x
  @test.assert_eq(
    true,
    _ig_close(
      @stats.inverse_gaussian_ppf(
        @stats.inverse_gaussian_cdf(0.9, 1.5, 3.0),
        1.5,
        3.0,
      ),
      0.9,
    ),
  )
  @test.assert_eq(
    true,
    _ig_close(
      @stats.inverse_gaussian_isf(
        @stats.inverse_gaussian_sf(4.2, 1.5, 3.0),
        1.5,
        3.0,
      ),
      4.2,
    ),
  )
}

///|
test "inverse gaussian functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.inverse_gaussian_pdf(1.0, 0.0, 3.0) |> ignore },
    fn() raise { @stats.inverse_gaussian_logpdf(1.0, 1.5, 0.0) |> ignore },
    fn() raise { @stats.inverse_gaussian_cdf(1.0, -1.0, 3.0) |> ignore },
    fn() raise { @stats.inverse_gaussian_logcdf(1.0, 1.5, -3.0) |> ignore },
    fn() raise { @stats.inverse_gaussian_sf(1.0, 0.0, 0.0) |> ignore },
    fn() raise { @stats.inverse_gaussian_logsf(1.0, 1.5, 0.0) |> ignore },
    fn() raise { @stats.inverse_gaussian_ppf(0.5, 0.0, 3.0) |> ignore },
    fn() raise { @stats.inverse_gaussian_isf(0.5, 1.5, -1.0) |> ignore },
    fn() raise { @stats.inverse_gaussian_ppf(-0.1, 1.5, 3.0) |> ignore },
    fn() raise { @stats.inverse_gaussian_ppf(1.5, 1.5, 3.0) |> ignore },
    fn() raise { @stats.inverse_gaussian_isf(-0.1, 1.5, 3.0) |> ignore },
    fn() raise { @stats.inverse_gaussian_isf(1.5, 1.5, 3.0) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
