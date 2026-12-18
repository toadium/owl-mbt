///|
/// Cauchy(mu = 0.5, sigma = 1.5) 的八个入口黄金值回归。
/// 黄金值由 mpmath（40 位十进制）算得；容差 1e-13（绝对值）。

///|
fn _cauchy_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "cauchy pdf and logpdf match golden values" {
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_pdf(-4, 0.5, 1.5), 0.021220659078919377),
  )
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_logpdf(-4, 0.5, 1.5), -3.8527800869516104),
  )
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_pdf(-1, 0.5, 1.5), 0.1061032953945969),
  )
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_logpdf(-1, 0.5, 1.5), -2.24334217451751),
  )
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_pdf(0, 0.5, 1.5), 0.1909859317102744),
  )
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_logpdf(0, 0.5, 1.5), -1.6555555096153909),
  )
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_pdf(0.5, 0.5, 1.5), 0.2122065907891938),
  )
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_logpdf(0.5, 0.5, 1.5), -1.5501949939575645),
  )
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_pdf(2, 0.5, 1.5), 0.1061032953945969),
  )
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_logpdf(2, 0.5, 1.5), -2.24334217451751),
  )
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_pdf(5, 0.5, 1.5), 0.021220659078919377),
  )
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_logpdf(5, 0.5, 1.5), -3.8527800869516104),
  )
  // 对称性：pdf(mu + d) = pdf(mu - d)
  @test.assert_eq(
    true,
    _cauchy_close(
      @stats.cauchy_pdf(2.5, 0.5, 1.5),
      @stats.cauchy_pdf(-1.5, 0.5, 1.5),
    ),
  )
}

///|
test "cauchy cdf and logcdf match golden values" {
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_cdf(-4, 0.5, 1.5), 0.10241638234956672),
  )
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_logcdf(-4, 0.5, 1.5), -2.278708595290299),
  )
  @test.assert_eq(true, _cauchy_close(@stats.cauchy_cdf(-1, 0.5, 1.5), 0.25))
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_logcdf(-1, 0.5, 1.5), -1.3862943611198906),
  )
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_cdf(0, 0.5, 1.5), 0.39758361765043326),
  )
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_logcdf(0, 0.5, 1.5), -0.9223500081410605),
  )
  @test.assert_eq(true, _cauchy_close(@stats.cauchy_cdf(0.5, 0.5, 1.5), 0.5))
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_logcdf(0.5, 0.5, 1.5), -0.6931471805599453),
  )
  @test.assert_eq(true, _cauchy_close(@stats.cauchy_cdf(2, 0.5, 1.5), 0.75))
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_logcdf(2, 0.5, 1.5), -0.2876820724517809),
  )
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_cdf(5, 0.5, 1.5), 0.8975836176504333),
  )
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_logcdf(5, 0.5, 1.5), -0.10804899566097342),
  )
  // 中心：cdf(mu) = 1/2
  @test.assert_eq(true, _cauchy_close(@stats.cauchy_cdf(0.5, 0.5, 1.5), 0.5))
  @test.assert_eq(
    true,
    _cauchy_close(
      @stats.cauchy_cdf(-2.0, 0.5, 1.5) + @stats.cauchy_sf(-2.0, 0.5, 1.5),
      1.0,
    ),
  )
  @test.assert_eq(
    true,
    _cauchy_close(
      @stats.cauchy_logcdf(-1.0, 0.5, 1.5),
      @math.ln(@stats.cauchy_cdf(-1.0, 0.5, 1.5)),
    ),
  )
}

///|
test "cauchy sf and logsf match golden values" {
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_sf(-4, 0.5, 1.5), 0.8975836176504333),
  )
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_logsf(-4, 0.5, 1.5), -0.10804899566097342),
  )
  @test.assert_eq(true, _cauchy_close(@stats.cauchy_sf(-1, 0.5, 1.5), 0.75))
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_logsf(-1, 0.5, 1.5), -0.2876820724517809),
  )
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_sf(0, 0.5, 1.5), 0.6024163823495667),
  )
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_logsf(0, 0.5, 1.5), -0.5068064077308313),
  )
  @test.assert_eq(true, _cauchy_close(@stats.cauchy_sf(0.5, 0.5, 1.5), 0.5))
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_logsf(0.5, 0.5, 1.5), -0.6931471805599453),
  )
  @test.assert_eq(true, _cauchy_close(@stats.cauchy_sf(2, 0.5, 1.5), 0.25))
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_logsf(2, 0.5, 1.5), -1.3862943611198906),
  )
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_sf(5, 0.5, 1.5), 0.10241638234956672),
  )
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_logsf(5, 0.5, 1.5), -2.278708595290299),
  )
  @test.assert_eq(true, _cauchy_close(@stats.cauchy_sf(0.5, 0.5, 1.5), 0.5))
  @test.assert_eq(
    true,
    _cauchy_close(
      @stats.cauchy_logsf(4.0, 0.5, 1.5),
      @math.ln(@stats.cauchy_sf(4.0, 0.5, 1.5)),
    ),
  )
}

///|
test "cauchy ppf and isf invert cdf" {
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_ppf(0.1, 0.5, 1.5), -4.11652530576288),
  )
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_isf(0.1, 0.5, 1.5), 5.11652530576288),
  )
  @test.assert_eq(true, _cauchy_close(@stats.cauchy_ppf(0.25, 0.5, 1.5), -1.0))
  @test.assert_eq(true, _cauchy_close(@stats.cauchy_isf(0.25, 0.5, 1.5), 2.0))
  @test.assert_eq(true, _cauchy_close(@stats.cauchy_ppf(0.5, 0.5, 1.5), 0.5))
  @test.assert_eq(true, _cauchy_close(@stats.cauchy_isf(0.5, 0.5, 1.5), 0.5))
  @test.assert_eq(true, _cauchy_close(@stats.cauchy_ppf(0.75, 0.5, 1.5), 2.0))
  @test.assert_eq(true, _cauchy_close(@stats.cauchy_isf(0.75, 0.5, 1.5), -1.0))
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_ppf(0.9, 0.5, 1.5), 5.11652530576288),
  )
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_isf(0.9, 0.5, 1.5), -4.11652530576288),
  )
  @test.assert_eq(true, _cauchy_close(@stats.cauchy_ppf(0.5, 0.5, 1.5), 0.5))
  @test.assert_eq(true, @stats.cauchy_ppf(0.0, 0.5, 1.5) < 0.0)
  @test.assert_eq(true, @stats.cauchy_ppf(1.0, 0.5, 1.5) > 0.0)
  @test.assert_eq(true, @stats.cauchy_isf(0.0, 0.5, 1.5) > 0.0)
  @test.assert_eq(true, @stats.cauchy_isf(1.0, 0.5, 1.5) < 0.0)
  @test.assert_eq(
    true,
    _cauchy_close(
      @stats.cauchy_isf(0.3, 0.5, 1.5),
      @stats.cauchy_ppf(0.7, 0.5, 1.5),
    ),
  )
  @test.assert_eq(
    true,
    _cauchy_close(
      @stats.cauchy_ppf(@stats.cauchy_cdf(2.4, 0.5, 1.5), 0.5, 1.5),
      2.4,
    ),
  )
  @test.assert_eq(
    true,
    _cauchy_close(
      @stats.cauchy_isf(@stats.cauchy_sf(-2.4, 0.5, 1.5), 0.5, 1.5),
      -2.4,
    ),
  )
}

///|
test "cauchy equals student t with one degree of freedom" {
  // Cauchy(0, 1) 就是 t(1)，四个尾量与密度应逐位同源
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_cdf(-3, 0.0, 1.0), @stats.student_cdf(-3, 1.0)),
  )
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_sf(-3, 0.0, 1.0), @stats.student_sf(-3, 1.0)),
  )
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_pdf(-3, 0.0, 1.0), @stats.student_pdf(-3, 1.0)),
  )
  @test.assert_eq(
    true,
    _cauchy_close(
      @stats.cauchy_cdf(-0.5, 0.0, 1.0),
      @stats.student_cdf(-0.5, 1.0),
    ),
  )
  @test.assert_eq(
    true,
    _cauchy_close(
      @stats.cauchy_sf(-0.5, 0.0, 1.0),
      @stats.student_sf(-0.5, 1.0),
    ),
  )
  @test.assert_eq(
    true,
    _cauchy_close(
      @stats.cauchy_pdf(-0.5, 0.0, 1.0),
      @stats.student_pdf(-0.5, 1.0),
    ),
  )
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_cdf(0, 0.0, 1.0), @stats.student_cdf(0, 1.0)),
  )
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_sf(0, 0.0, 1.0), @stats.student_sf(0, 1.0)),
  )
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_pdf(0, 0.0, 1.0), @stats.student_pdf(0, 1.0)),
  )
  @test.assert_eq(
    true,
    _cauchy_close(
      @stats.cauchy_cdf(1.2, 0.0, 1.0),
      @stats.student_cdf(1.2, 1.0),
    ),
  )
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_sf(1.2, 0.0, 1.0), @stats.student_sf(1.2, 1.0)),
  )
  @test.assert_eq(
    true,
    _cauchy_close(
      @stats.cauchy_pdf(1.2, 0.0, 1.0),
      @stats.student_pdf(1.2, 1.0),
    ),
  )
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_cdf(4, 0.0, 1.0), @stats.student_cdf(4, 1.0)),
  )
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_sf(4, 0.0, 1.0), @stats.student_sf(4, 1.0)),
  )
  @test.assert_eq(
    true,
    _cauchy_close(@stats.cauchy_pdf(4, 0.0, 1.0), @stats.student_pdf(4, 1.0)),
  )
  @test.assert_eq(
    true,
    _cauchy_close(
      @stats.cauchy_ppf(0.35, 0.0, 1.0),
      @stats.student_ppf(0.35, 1.0),
    ),
  )
}

///|
test "cauchy functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.cauchy_pdf(1.0, 0.0, 0.0) |> ignore },
    fn() raise { @stats.cauchy_logpdf(1.0, 0.0, -1.0) |> ignore },
    fn() raise { @stats.cauchy_cdf(1.0, 0.0, 0.0) |> ignore },
    fn() raise { @stats.cauchy_logcdf(1.0, 0.0, -2.0) |> ignore },
    fn() raise { @stats.cauchy_sf(1.0, 0.0, 0.0) |> ignore },
    fn() raise { @stats.cauchy_logsf(1.0, 0.0, 0.0) |> ignore },
    fn() raise { @stats.cauchy_ppf(0.5, 0.0, -3.0) |> ignore },
    fn() raise { @stats.cauchy_isf(0.5, 0.0, 0.0) |> ignore },
    fn() raise { @stats.cauchy_ppf(-0.1, 0.0, 1.0) |> ignore },
    fn() raise { @stats.cauchy_ppf(1.5, 0.0, 1.0) |> ignore },
    fn() raise { @stats.cauchy_isf(-0.1, 0.0, 1.0) |> ignore },
    fn() raise { @stats.cauchy_isf(1.5, 0.0, 1.0) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
