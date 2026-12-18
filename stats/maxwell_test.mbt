///|
/// Maxwell 分布 Maxwell(sigma = 2.0) 的八个入口黄金值回归。
/// 黄金值由 mpmath（40 位十进制）算得；容差 1e-13（绝对值）。

///|
fn _maxwell_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "maxwell pdf and logpdf match golden values" {
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_pdf(0.5, 2.0), 0.024166757300178074),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_logpdf(0.5, 2.0), -3.722777255444454),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_pdf(1, 2.0), 0.08801633169107487),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_logpdf(1, 2.0), -2.4302328943245635),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_pdf(2, 2.0), 0.24197072451914334),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_logpdf(2, 2.0), -1.4189385332046727),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_pdf(3, 2.0), 0.2914145902482564),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_logpdf(3, 2.0), -1.233008316988344),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_pdf(5, 2.0), 0.10955187808480336),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_logpdf(5, 2.0), -2.2113570694563625),
  )
  // x = 0 处 pdf = 0、logpdf = -inf；负数一侧取同一极限
  @test.assert_eq(true, _maxwell_close(@stats.maxwell_pdf(0.0, 2.0), 0.0))
  @test.assert_eq(true, @stats.maxwell_logpdf(0.0, 2.0).is_inf())
  @test.assert_eq(true, _maxwell_close(@stats.maxwell_pdf(-1.0, 2.0), 0.0))
  @test.assert_eq(true, @stats.maxwell_logpdf(-1.0, 2.0).is_inf())
}

///|
test "maxwell cdf and logcdf match golden values" {
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_cdf(0.5, 2.0), 0.004078592964422845),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_logcdf(0.5, 2.0), -5.502003211705592),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_cdf(1, 2.0), 0.03085959578372673),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_logcdf(1, 2.0), -3.478307530521542),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_cdf(2, 2.0), 0.1987480430987992),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_logcdf(2, 2.0), -1.615717371539946),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_cdf(3, 2.0), 0.4778328104646087),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_logcdf(3, 2.0), -0.738494376576583),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_cdf(5, 2.0), 0.899939166880605),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_logcdf(5, 2.0), -0.10542811029717575),
  )
  @test.assert_eq(true, _maxwell_close(@stats.maxwell_cdf(0.0, 2.0), 0.0))
  @test.assert_eq(true, @stats.maxwell_logcdf(0.0, 2.0).is_inf())
  @test.assert_eq(true, _maxwell_close(@stats.maxwell_cdf(-2.0, 2.0), 0.0))
}

///|
test "maxwell sf and logsf match golden values" {
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_sf(0.5, 2.0), 0.9959214070355772),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_logsf(0.5, 2.0), -0.004086933109804206),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_sf(1, 2.0), 0.9691404042162732),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_logsf(1, 2.0), -0.03134578159575508),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_sf(2, 2.0), 0.8012519569012008),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_logsf(2, 2.0), -0.22157982843984866),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_sf(3, 2.0), 0.5221671895353913),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_logsf(3, 2.0), -0.6497674559139923),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_sf(5, 2.0), 0.10006083311939495),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_logsf(5, 2.0), -2.30197694675851),
  )
  @test.assert_eq(true, _maxwell_close(@stats.maxwell_sf(0.0, 2.0), 1.0))
  @test.assert_eq(true, _maxwell_close(@stats.maxwell_logsf(0.0, 2.0), 0.0))
  @test.assert_eq(
    true,
    _maxwell_close(
      @stats.maxwell_cdf(1.7, 2.0) + @stats.maxwell_sf(1.7, 2.0),
      1.0,
    ),
  )
  @test.assert_eq(
    true,
    _maxwell_close(
      @stats.maxwell_logsf(2.2, 2.0),
      @math.ln(@stats.maxwell_sf(2.2, 2.0)),
    ),
  )
}

///|
test "maxwell ppf and isf invert cdf" {
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_ppf(0.1, 2.0), 1.5288876664492828),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_isf(0.1, 2.0), 5.000555421618812),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_ppf(0.25, 2.0), 2.2023014353586285),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_isf(0.25, 2.0), 4.053810521290957),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_ppf(0.5, 2.0), 3.0763445089101045),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_isf(0.5, 2.0), 3.0763445089101045),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_ppf(0.75, 2.0), 4.053810521290957),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_isf(0.75, 2.0), 2.2023014353586285),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_ppf(0.9, 2.0), 5.000555421618812),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_isf(0.9, 2.0), 1.5288876664492828),
  )
  // 端点：ppf(0) = 0、ppf(1) = +inf、isf(0) = +inf、isf(1) = 0
  @test.assert_eq(true, _maxwell_close(@stats.maxwell_ppf(0.0, 2.0), 0.0))
  @test.assert_eq(true, @stats.maxwell_ppf(1.0, 2.0).is_inf())
  @test.assert_eq(true, @stats.maxwell_isf(0.0, 2.0).is_inf())
  @test.assert_eq(true, _maxwell_close(@stats.maxwell_isf(1.0, 2.0), 0.0))
  // isf(p) = ppf(1 - p) 与 round-trip
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_isf(0.3, 2.0), @stats.maxwell_ppf(0.7, 2.0)),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_ppf(@stats.maxwell_cdf(1.3, 2.0), 2.0), 1.3),
  )
  @test.assert_eq(
    true,
    _maxwell_close(@stats.maxwell_isf(@stats.maxwell_sf(2.6, 2.0), 2.0), 2.6),
  )
}

///|
test "maxwell functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.maxwell_pdf(1.0, 0.0) |> ignore },
    fn() raise { @stats.maxwell_logpdf(1.0, -1.0) |> ignore },
    fn() raise { @stats.maxwell_cdf(1.0, 0.0) |> ignore },
    fn() raise { @stats.maxwell_logcdf(1.0, -2.0) |> ignore },
    fn() raise { @stats.maxwell_sf(1.0, 0.0) |> ignore },
    fn() raise { @stats.maxwell_logsf(1.0, 0.0) |> ignore },
    fn() raise { @stats.maxwell_ppf(0.5, -3.0) |> ignore },
    fn() raise { @stats.maxwell_isf(0.5, -4.0) |> ignore },
    fn() raise { @stats.maxwell_ppf(-0.1, 2.0) |> ignore },
    fn() raise { @stats.maxwell_ppf(1.5, 2.0) |> ignore },
    fn() raise { @stats.maxwell_isf(-0.1, 2.0) |> ignore },
    fn() raise { @stats.maxwell_isf(1.5, 2.0) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
