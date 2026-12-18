///|
/// Chi(k) 的八个入口黄金值回归：k = 3 为主，k = 0.5 与 k = 1 覆盖 x = 0 的两条退化支
/// 与另外两种形状。
/// 黄金值由 mpmath（60 位十进制）算得；容差 `1e-13 * (1 + |黄金值|)`。

///|
fn _chi_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13 * (1.0 + b.abs())
}

///|
test "chi pdf and logpdf match golden values" {
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_pdf(0.2, 3.0), 0.031283415518036473),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_logpdf(0.2, 3.0), -3.4646671775129280),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_pdf(0.8, 3.0), 0.37080518753469793),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_logpdf(0.8, 3.0), -0.99207845527314686),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_pdf(1.5, 3.0), 0.58282918049651277),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_logpdf(1.5, 3.0), -0.53986113642839866),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_pdf(2.5, 3.0), 0.21910375616960671),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_logpdf(2.5, 3.0), -1.5182098888964173),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_pdf(4.0, 3.0), 0.0042825672244763312),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_logpdf(4.0, 3.0), -5.4532026304049461),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_pdf(0.1, 0.5), 1.4595532667480828),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_logpdf(0.1, 0.5), 0.37813040721890433),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_pdf(0.5, 0.5), 0.57892140748045988),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_logpdf(0.5, 0.5), -0.54658854899814582),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_pdf(2.0, 0.5), 0.044390236624992623),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_logpdf(2.0, 0.5), -3.1147357295580911),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_pdf(0.5, 1.0), 0.70413065352859895),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_logpdf(0.5, 1.0), -0.35079135264472743),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_pdf(2.0, 1.0), 0.10798193302637610),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_logpdf(2.0, 1.0), -2.2257913526447274),
  )
}

///|
test "chi tail functions match golden values" {
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_cdf(0.2, 3.0), 0.0021023412880236952),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_logcdf(0.2, 3.0), -6.1647036562322591),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_sf(0.2, 3.0), 0.99789765871197630),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_logsf(0.2, 3.0), -0.0021045543096979278),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_cdf(1.5, 3.0), 0.47783281046460868),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_logcdf(1.5, 3.0), -0.73849437657658306),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_sf(1.5, 3.0), 0.52216718953539131),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_logsf(1.5, 3.0), -0.64976745591399228),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_cdf(4.0, 3.0), 0.99886601571021467),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_logcdf(4.0, 3.0), -0.0011346277364550014),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_sf(4.0, 3.0), 0.0011339842897853226),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_logsf(4.0, 3.0), -6.7820179275773716),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_cdf(0.1, 0.5), 0.29308089472101959),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_logcdf(0.1, 0.5), -1.2273066168732117),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_sf(0.1, 0.5), 0.70691910527898040),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_logsf(0.1, 0.5), -0.34683903932226458),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_cdf(2.0, 0.5), 0.98271398814048322),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_logcdf(2.0, 0.5), -0.017437159319538099),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_sf(2.0, 0.5), 0.017286011859516773),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_logsf(2.0, 0.5), -4.0578576675755188),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_cdf(0.5, 1.0), 0.38292492254802620),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_logcdf(0.5, 1.0), -0.95991633369562231),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_sf(0.5, 1.0), 0.61707507745197379),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_logsf(0.5, 1.0), -0.48276458103367329),
  )
}

///|
test "chi quantiles match golden values" {
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_ppf(0.001, 3.0), 0.15587682898908591),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_isf(0.001, 3.0), 4.0331422236561570),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_ppf(0.1, 3.0), 0.76444383322464135),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_isf(0.1, 3.0), 2.5002777108094058),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_ppf(0.5, 3.0), 1.5381722544550523),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_isf(0.5, 3.0), 1.5381722544550523),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_ppf(0.9, 3.0), 2.5002777108094060),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_isf(0.9, 3.0), 0.76444383322464127),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_ppf(0.999, 3.0), 4.0331422236561567),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_isf(0.999, 3.0), 0.15587682898908595),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_ppf(0.25, 0.5), 0.072693563732883492),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_isf(0.25, 0.5), 0.72197784173509454),
  )
}

///|
test "chi ties to chi2 by the square transform" {
  let xs = [0.3, 1.2, 2.7]
  for x in xs {
    @test.assert_eq(
      true,
      _chi_close(@stats.chi_cdf(x, 3.0), @stats.chi2_cdf(x * x, 3.0)),
    )
    @test.assert_eq(
      true,
      _chi_close(@stats.chi_sf(x, 3.0), @stats.chi2_sf(x * x, 3.0)),
    )
    @test.assert_eq(
      true,
      _chi_close(@stats.chi_logcdf(x, 3.0), @stats.chi2_logcdf(x * x, 3.0)),
    )
    @test.assert_eq(
      true,
      _chi_close(@stats.chi_logsf(x, 3.0), @stats.chi2_logsf(x * x, 3.0)),
    )
    @test.assert_eq(
      true,
      _chi_close(@stats.chi_pdf(x, 3.0), 2.0 * x * @stats.chi2_pdf(x * x, 3.0)),
    )
  }
  @test.assert_eq(
    true,
    _chi_close(
      @stats.chi_ppf(0.37, 3.0),
      @maths.sqrt(@stats.chi2_ppf(0.37, 3.0)),
    ),
  )
  @test.assert_eq(
    true,
    _chi_close(
      @stats.chi_isf(0.37, 3.0),
      @maths.sqrt(@stats.chi2_isf(0.37, 3.0)),
    ),
  )
}

///|
test "chi reproduces half normal rayleigh and maxwell" {
  // k = 1 是 |N(0, 1)|，k = 2 是 Rayleigh(1)，k = 3 是 Maxwell(1)。
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_pdf(1.3, 1.0), @stats.half_normal_pdf(1.3, 1.0)),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_cdf(1.3, 1.0), @stats.half_normal_cdf(1.3, 1.0)),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_sf(1.3, 1.0), @stats.half_normal_sf(1.3, 1.0)),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_ppf(0.42, 1.0), @stats.half_normal_ppf(0.42, 1.0)),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_pdf(1.3, 2.0), @stats.rayleigh_pdf(1.3, 1.0)),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_logpdf(1.3, 2.0), @stats.rayleigh_logpdf(1.3, 1.0)),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_cdf(1.3, 2.0), @stats.rayleigh_cdf(1.3, 1.0)),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_sf(1.3, 2.0), @stats.rayleigh_sf(1.3, 1.0)),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_isf(0.42, 2.0), @stats.rayleigh_isf(0.42, 1.0)),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_pdf(1.3, 3.0), @stats.maxwell_pdf(1.3, 1.0)),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_cdf(1.3, 3.0), @stats.maxwell_cdf(1.3, 1.0)),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_logsf(1.3, 3.0), @stats.maxwell_logsf(1.3, 1.0)),
  )
  @test.assert_eq(
    true,
    _chi_close(@stats.chi_ppf(0.42, 3.0), @stats.maxwell_ppf(0.42, 1.0)),
  )
}

///|
test "chi handles the support boundary" {
  // k > 1 时密度在 0 处为 0，k = 1 为 sqrt(2 / pi)，k < 1 发散。
  @test.assert_eq(true, @stats.chi_pdf(0, 3.0) == 0.0)
  @test.assert_eq(true, @stats.chi_logpdf(0, 3.0) < 0.0)
  @test.assert_eq(true, @stats.chi_logpdf(0, 1.0) == -0.22579135264472743)
  @test.assert_eq(true, _chi_close(@stats.chi_pdf(0, 1.0), 0.79788456080286536))
  @test.assert_eq(true, @stats.chi_logpdf(0, 0.5) > 0.0)
  @test.assert_eq(true, @stats.chi_cdf(0, 3.0) == 0.0)
  @test.assert_eq(true, @stats.chi_logcdf(0, 3.0) < 0.0)
  @test.assert_eq(true, @stats.chi_sf(0, 3.0) == 1.0)
  @test.assert_eq(true, @stats.chi_logsf(0, 3.0) == 0.0)
  @test.assert_eq(true, @stats.chi_pdf(-1.0, 3.0) == 0.0)
  @test.assert_eq(true, @stats.chi_logpdf(-1.0, 3.0) < 0.0)
  @test.assert_eq(true, @stats.chi_cdf(-1.0, 3.0) == 0.0)
  @test.assert_eq(true, @stats.chi_logcdf(-1.0, 3.0) < 0.0)
  @test.assert_eq(true, @stats.chi_sf(-1.0, 3.0) == 1.0)
  @test.assert_eq(true, @stats.chi_logsf(-1.0, 3.0) == 0.0)
}

///|
test "chi rejects invalid arguments" {
  let mut raised = false
  try @stats.chi_pdf(1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.chi_logpdf(1.0, -2.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.chi_cdf(1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.chi_logcdf(1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.chi_sf(1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.chi_logsf(1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.chi_ppf(0.5, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.chi_ppf(-0.1, 3.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.chi_isf(0.5, -1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.chi_isf(1.5, 3.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
}
