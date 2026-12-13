///|
/// 高斯分布 pdf/logpdf/cdf/logcdf/ppf/sf/logsf/isf 的黄金值回归。
/// 黄金值由 Python `statistics.NormalDist` 生成；容差 1e-12（绝对值）。

///|
fn _gauss_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-12
}

///|
test "gaussian pdf and logpdf match golden values" {
  @test.assert_eq(
    true,
    _gauss_close(@stats.gaussian_pdf(0.0, 0.0, 1.0), 0.3989422804014327),
  )
  @test.assert_eq(
    true,
    _gauss_close(@stats.gaussian_pdf(1.0, 0.0, 1.0), 0.24197072451914337),
  )
  @test.assert_eq(
    true,
    _gauss_close(@stats.gaussian_pdf(2.0, 1.0, 2.0), 0.17603266338214976),
  )
  @test.assert_eq(
    true,
    _gauss_close(@stats.gaussian_logpdf(0.0, 0.0, 1.0), -0.9189385332046727),
  )
  @test.assert_eq(
    true,
    _gauss_close(@stats.gaussian_logpdf(-2.0, 0.0, 1.0), -2.9189385332046727),
  )
  // logpdf 与 pdf 互为指数关系
  let x = 0.7
  let lp = @stats.gaussian_logpdf(x, 0.3, 1.4)
  @test.assert_eq(
    true,
    _gauss_close(@math.exp(lp), @stats.gaussian_pdf(x, 0.3, 1.4)),
  )
}

///|
test "gaussian cdf and logcdf match golden values and symmetry" {
  @test.assert_eq(
    true,
    _gauss_close(@stats.gaussian_cdf(1.0, 0.0, 1.0), 0.8413447460685428),
  )
  @test.assert_eq(
    true,
    _gauss_close(@stats.gaussian_cdf(-1.0, 0.0, 1.0), 0.15865525393145707),
  )
  @test.assert_eq(true, _gauss_close(@stats.gaussian_cdf(0.0, 0.0, 1.0), 0.5))
  @test.assert_eq(
    true,
    _gauss_close(@stats.gaussian_cdf(2.0, 1.0, 2.0), 0.691462461274013),
  )
  @test.assert_eq(
    true,
    _gauss_close(@stats.gaussian_logcdf(0.0, 0.0, 1.0), -0.6931471805599453),
  )
  @test.assert_eq(
    true,
    _gauss_close(@stats.gaussian_logcdf(-3.0, 0.0, 1.0), -6.607726221510348),
  )
  // 对称性：Φ(-x) + Φ(x) = 1
  @test.assert_eq(
    true,
    _gauss_close(
      @stats.gaussian_cdf(-1.2, 2.0, 3.0) + @stats.gaussian_cdf(5.2, 2.0, 3.0),
      1.0,
    ),
  )
}

///|
test "gaussian ppf matches golden values and round-trips" {
  @test.assert_eq(
    true,
    _gauss_close(@stats.gaussian_ppf(0.975, 0.0, 1.0), 1.9599639845400536),
  )
  @test.assert_eq(
    true,
    _gauss_close(@stats.gaussian_ppf(0.025, 0.0, 1.0), -1.9599639845400538),
  )
  @test.assert_eq(true, _gauss_close(@stats.gaussian_ppf(0.5, 0.0, 1.0), 0.0))
  @test.assert_eq(
    true,
    _gauss_close(@stats.gaussian_ppf(1.0e-4, 0.0, 1.0), -3.71901648545568),
  )
  @test.assert_eq(
    true,
    _gauss_close(@stats.gaussian_ppf(0.9999, 0.0, 1.0), 3.7190164854557084),
  )
  // 三个分支 + Newton 修正：round-trip cdf(ppf(p)) = p
  for p in [1.0e-6, 0.01, 0.3, 0.7, 0.99, 0.999999] {
    let z = @stats.gaussian_ppf(p, 0.5, 2.0)
    @test.assert_eq(true, _gauss_close(@stats.gaussian_cdf(z, 0.5, 2.0), p))
  }
}

///|
test "gaussian ppf and isf endpoints are infinite" {
  @test.assert_eq(true, @stats.gaussian_ppf(0.0, 0.0, 1.0).is_inf())
  @test.assert_eq(true, @stats.gaussian_ppf(0.0, 0.0, 1.0) < 0.0)
  @test.assert_eq(true, @stats.gaussian_ppf(1.0, 0.0, 1.0).is_inf())
  @test.assert_eq(true, @stats.gaussian_ppf(1.0, 0.0, 1.0) > 0.0)
  @test.assert_eq(true, @stats.gaussian_isf(0.0, 0.0, 1.0).is_inf())
  @test.assert_eq(true, @stats.gaussian_isf(0.0, 0.0, 1.0) > 0.0)
  @test.assert_eq(true, @stats.gaussian_isf(1.0, 0.0, 1.0).is_inf())
  @test.assert_eq(true, @stats.gaussian_isf(1.0, 0.0, 1.0) < 0.0)
}

///|
test "gaussian sf logsf isf complement cdf" {
  @test.assert_eq(
    true,
    _gauss_close(@stats.gaussian_sf(1.0, 0.0, 1.0), 0.15865525393145707),
  )
  @test.assert_eq(
    true,
    _gauss_close(@stats.gaussian_sf(-1.0, 0.0, 1.0), 0.8413447460685429),
  )
  @test.assert_eq(
    true,
    _gauss_close(@stats.gaussian_logsf(0.0, 0.0, 1.0), -0.6931471805599453),
  )
  // cdf + sf = 1
  @test.assert_eq(
    true,
    _gauss_close(
      @stats.gaussian_cdf(1.7, 0.0, 1.0) + @stats.gaussian_sf(1.7, 0.0, 1.0),
      1.0,
    ),
  )
  // isf(p) = ppf(1 - p)
  @test.assert_eq(
    true,
    _gauss_close(@stats.gaussian_isf(0.025, 0.0, 1.0), 1.9599639845400536),
  )
  @test.assert_eq(
    true,
    _gauss_close(@stats.gaussian_isf(0.975, 0.0, 1.0), -1.9599639845400538),
  )
  // logsf 在远尾仍可表示：z = 10 → ≈ -53.23
  @test.assert_eq(
    true,
    _gauss_close(@stats.gaussian_logsf(10.0, 0.0, 1.0), -53.23128515051246),
  )
}

///|
test "gaussian functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.gaussian_pdf(0.0, 0.0, 0.0) |> ignore },
    fn() raise { @stats.gaussian_logpdf(0.0, 0.0, -1.0) |> ignore },
    fn() raise { @stats.gaussian_cdf(0.0, 0.0, 0.0) |> ignore },
    fn() raise { @stats.gaussian_logcdf(0.0, 0.0, -2.0) |> ignore },
    fn() raise { @stats.gaussian_sf(0.0, 0.0, 0.0) |> ignore },
    fn() raise { @stats.gaussian_logsf(0.0, 0.0, -0.5) |> ignore },
    fn() raise { @stats.gaussian_ppf(0.5, 0.0, 0.0) |> ignore },
    fn() raise { @stats.gaussian_isf(0.5, 0.0, 0.0) |> ignore },
    fn() raise { @stats.gaussian_ppf(-0.1, 0.0, 1.0) |> ignore },
    fn() raise { @stats.gaussian_ppf(1.5, 0.0, 1.0) |> ignore },
    fn() raise { @stats.gaussian_isf(-0.1, 0.0, 1.0) |> ignore },
    fn() raise { @stats.gaussian_isf(1.5, 0.0, 1.0) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
