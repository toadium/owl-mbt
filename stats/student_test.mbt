///|
/// Student t 分布 t(ν) 的 pdf/logpdf/cdf/logcdf/ppf/sf/logsf/isf 回归。
/// 黄金值由 mpmath 40 位精度计算；容差 1e-12（绝对值），分位数 1e-10。

///|
fn _student_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-12
}

///|
test "student pdf and logpdf match golden values" {
  @test.assert_eq(
    true,
    _student_close(@stats.student_pdf(1.2, 7.0), 0.182168574189738737),
  )
  @test.assert_eq(
    true,
    _student_close(@stats.student_logpdf(1.2, 7.0), -1.70282278878158573),
  )
  // 对称
  @test.assert_eq(
    true,
    _student_close(@stats.student_pdf(-1.2, 7.0), @stats.student_pdf(1.2, 7.0)),
  )
  // ν=1 时是标准 Cauchy：f(1) = 1/(2π)
  @test.assert_eq(
    true,
    _student_close(
      @stats.student_pdf(1.0, 1.0),
      1.0 / (2.0 * 3.141592653589793),
    ),
  )
}

///|
test "student cdf logcdf sf logsf match golden values" {
  @test.assert_eq(
    true,
    _student_close(@stats.student_cdf(1.2, 7.0), 0.865414031586396777),
  )
  @test.assert_eq(
    true,
    _student_close(@stats.student_sf(1.2, 7.0), 0.134585968413603223),
  )
  @test.assert_eq(
    true,
    _student_close(@stats.student_cdf(-1.2, 7.0), 0.134585968413603223),
  )
  @test.assert_eq(
    true,
    _student_close(@stats.student_sf(-1.2, 7.0), 0.865414031586396777),
  )
  @test.assert_eq(
    true,
    _student_close(
      @stats.student_logcdf(1.2, 7.0),
      @math.ln(0.865414031586396777),
    ),
  )
  @test.assert_eq(
    true,
    _student_close(
      @stats.student_logsf(1.2, 7.0),
      @math.ln(0.134585968413603223),
    ),
  )
  // t = 0 精确 0.5
  @test.assert_eq(true, _student_close(@stats.student_cdf(0.0, 7.0), 0.5))
  @test.assert_eq(true, _student_close(@stats.student_sf(0.0, 7.0), 0.5))
  // ν=1 的 Cauchy：cdf(1) = 3/4
  @test.assert_eq(true, _student_close(@stats.student_cdf(1.0, 1.0), 0.75))
}

///|
test "student ppf and isf invert cdf" {
  @test.assert_eq(
    true,
    (@stats.student_ppf(0.975, 7.0) - 2.36462425159278534).abs() < 1.0e-10,
  )
  @test.assert_eq(
    true,
    (@stats.student_isf(0.025, 7.0) - 2.36462425159278534).abs() < 1.0e-10,
  )
  @test.assert_eq(
    true,
    (@stats.student_ppf(0.05, 7.0) + 1.89457860509000739).abs() < 1.0e-10,
  )
  // 上尾 p > 0.5 的负根：由对称性 isf(p) = -ppf(p)。
  @test.assert_eq(
    true,
    (@stats.student_isf(0.975, 7.0) + 2.36462425159278534).abs() < 1.0e-10,
  )
  @test.assert_eq(
    true,
    (@stats.student_isf(0.95, 7.0) + 1.89457860509000739).abs() < 1.0e-10,
  )
  for p in [0.05, 0.25, 0.75, 0.95] {
    @test.assert_eq(
      true,
      (@stats.student_isf(p, 7.0) + @stats.student_ppf(p, 7.0)).abs() < 1.0e-12,
    )
  }
  @test.assert_eq(true, @stats.student_ppf(0.0, 7.0).is_inf())
  @test.assert_eq(true, @stats.student_ppf(1.0, 7.0).is_inf())
  @test.assert_eq(true, @stats.student_isf(0.0, 7.0).is_inf())
  @test.assert_eq(true, @stats.student_isf(1.0, 7.0).is_inf())
  @test.assert_eq(true, _student_close(@stats.student_ppf(0.5, 7.0), 0.0))
  @test.assert_eq(true, _student_close(@stats.student_isf(0.5, 7.0), 0.0))
  // round-trip
  let x = 1.2
  @test.assert_eq(
    true,
    (@stats.student_ppf(@stats.student_cdf(x, 7.0), 7.0) - x).abs() < 1.0e-10,
  )
  @test.assert_eq(
    true,
    (@stats.student_isf(@stats.student_sf(x, 7.0), 7.0) - x).abs() < 1.0e-10,
  )
  // 负半轴的 round-trip 走 p > 0.5 的上尾分支。
  let xneg = -1.2
  @test.assert_eq(
    true,
    (@stats.student_isf(@stats.student_sf(xneg, 7.0), 7.0) - xneg).abs() <
    1.0e-10,
  )
  // 大自由度退化到正态：t(1e6) 的 0.975 分位数 ≈ 1.959964
  @test.assert_eq(
    true,
    (@stats.student_ppf(0.975, 1.0e6) - 1.9599639845400536).abs() < 1.0e-4,
  )
}

///|
test "student functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.student_pdf(1.0, 0.0) |> ignore },
    fn() raise { @stats.student_pdf(1.0, -1.0) |> ignore },
    fn() raise { @stats.student_logpdf(1.0, 0.0) |> ignore },
    fn() raise { @stats.student_cdf(1.0, -2.0) |> ignore },
    fn() raise { @stats.student_logcdf(1.0, 0.0) |> ignore },
    fn() raise { @stats.student_sf(1.0, 0.0) |> ignore },
    fn() raise { @stats.student_logsf(1.0, -1.0) |> ignore },
    fn() raise { @stats.student_ppf(0.5, 0.0) |> ignore },
    fn() raise { @stats.student_isf(0.5, 0.0) |> ignore },
    fn() raise { @stats.student_ppf(-0.1, 1.0) |> ignore },
    fn() raise { @stats.student_ppf(1.5, 1.0) |> ignore },
    fn() raise { @stats.student_isf(-0.1, 1.0) |> ignore },
    fn() raise { @stats.student_isf(1.5, 1.0) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
