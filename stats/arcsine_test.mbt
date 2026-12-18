///|
/// Arcsine(a = -1, b = 3) 的八个入口黄金值回归。
/// 黄金值由 mpmath（40 位十进制）算得；容差 `1e-13 * (1 + |黄金值|)`。
/// 密度按开支撑 `(a, b)` 处理，两端取 `0` / `-inf`。

///|
fn _arcsine_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13 * (1.0 + b.abs())
}

///|
test "arcsine pdf and logpdf match golden values" {
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_pdf(-0.5, -1, 3), 0.24061965677016708),
  )
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_logpdf(-0.5, -1, 3), -1.4245377798171115),
  )
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_pdf(0, -1, 3), 0.18377629847393068),
  )
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_logpdf(0, -1, 3), -1.694036030183455),
  )
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_pdf(1, -1, 3), 0.15915494309189534),
  )
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_logpdf(1, -1, 3), -1.8378770664093455),
  )
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_pdf(2, -1, 3), 0.18377629847393068),
  )
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_logpdf(2, -1, 3), -1.694036030183455),
  )
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_pdf(2.5, -1, 3), 0.24061965677016708),
  )
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_logpdf(2.5, -1, 3), -1.4245377798171115),
  )
  @test.assert_eq(true, @stats.arcsine_pdf(-1, -1, 3) == 0.0)
  @test.assert_eq(true, @stats.arcsine_pdf(3, -1, 3) == 0.0)
  @test.assert_eq(true, @stats.arcsine_logpdf(-1, -1, 3) < 0.0)
  @test.assert_eq(true, @stats.arcsine_logpdf(-1, -1, 3).is_inf())
  @test.assert_eq(true, @stats.arcsine_logpdf(4, -1, 3).is_inf())
}

///|
test "arcsine tail functions match golden values" {
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_cdf(-0.5, -1, 3), 0.23005345616261589),
  )
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_logcdf(-0.5, -1, 3), -1.4694435789655138),
  )
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_sf(-0.5, -1, 3), 0.76994654383738411),
  )
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_logsf(-0.5, -1, 3), -0.26143419013214917),
  )
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_cdf(0, -1, 3), 0.33333333333333333),
  )
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_logcdf(0, -1, 3), -1.0986122886681097),
  )
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_sf(0, -1, 3), 0.66666666666666667),
  )
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_logsf(0, -1, 3), -0.40546510810816438),
  )
  @test.assert_eq(true, _arcsine_close(@stats.arcsine_cdf(1, -1, 3), 0.5))
  @test.assert_eq(true, _arcsine_close(@stats.arcsine_sf(1, -1, 3), 0.5))
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_cdf(2, -1, 3), 0.66666666666666667),
  )
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_logcdf(2, -1, 3), -0.40546510810816438),
  )
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_sf(2, -1, 3), 0.33333333333333333),
  )
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_logsf(2, -1, 3), -1.0986122886681097),
  )
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_cdf(2.5, -1, 3), 0.76994654383738411),
  )
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_logcdf(2.5, -1, 3), -0.26143419013214917),
  )
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_sf(2.5, -1, 3), 0.23005345616261589),
  )
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_logsf(2.5, -1, 3), -1.4694435789655138),
  )
  @test.assert_eq(true, @stats.arcsine_cdf(-2, -1, 3) == 0.0)
  @test.assert_eq(true, @stats.arcsine_cdf(5, -1, 3) == 1.0)
  @test.assert_eq(true, @stats.arcsine_sf(-2, -1, 3) == 1.0)
  @test.assert_eq(true, @stats.arcsine_sf(5, -1, 3) == 0.0)
  @test.assert_eq(true, @stats.arcsine_logcdf(-2, -1, 3).is_inf())
  @test.assert_eq(true, @stats.arcsine_logcdf(5, -1, 3) == 0.0)
  @test.assert_eq(true, @stats.arcsine_logsf(-2, -1, 3) == 0.0)
  @test.assert_eq(true, @stats.arcsine_logsf(5, -1, 3).is_inf())
}

///|
test "arcsine quantiles match golden values" {
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_ppf(0.01, -1, 3), -0.99901312073146311),
  )
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_isf(0.01, -1, 3), 2.9990131207314631),
  )
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_ppf(0.1, -1, 3), -0.90211303259030714),
  )
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_isf(0.1, -1, 3), 2.9021130325903071),
  )
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_ppf(0.25, -1, 3), -0.41421356237309505),
  )
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_isf(0.25, -1, 3), 2.414213562373095),
  )
  @test.assert_eq(true, _arcsine_close(@stats.arcsine_ppf(0.5, -1, 3), 1.0))
  @test.assert_eq(true, _arcsine_close(@stats.arcsine_isf(0.5, -1, 3), 1.0))
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_ppf(0.75, -1, 3), 2.414213562373095),
  )
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_isf(0.75, -1, 3), -0.41421356237309505),
  )
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_ppf(0.9, -1, 3), 2.9021130325903071),
  )
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_isf(0.9, -1, 3), -0.90211303259030714),
  )
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_ppf(0.99, -1, 3), 2.9990131207314631),
  )
  @test.assert_eq(
    true,
    _arcsine_close(@stats.arcsine_isf(0.99, -1, 3), -0.99901312073146311),
  )
  @test.assert_eq(true, @stats.arcsine_ppf(0, -1, 3) == -1.0)
  @test.assert_eq(true, @stats.arcsine_ppf(1, -1, 3) == 3.0)
  @test.assert_eq(true, @stats.arcsine_isf(0, -1, 3) == 3.0)
  @test.assert_eq(true, @stats.arcsine_isf(1, -1, 3) == -1.0)
}

///|
test "arcsine matches the scaled beta law" {
  // Arcsine(a, b) 即 Beta(1/2, 1/2) 在 [a, b] 上的仿射像
  for x in [0.0, 0.5, 1.0, 1.5, 2.0] {
    let u = (x + 1.0) / 4.0
    @test.assert_eq(
      true,
      _arcsine_close(@stats.arcsine_cdf(x, -1, 3), @stats.beta_cdf(u, 0.5, 0.5)),
    )
    @test.assert_eq(
      true,
      _arcsine_close(@stats.arcsine_sf(x, -1, 3), @stats.beta_sf(u, 0.5, 0.5)),
    )
  }
}

///|
test "arcsine rejects invalid arguments" {
  let mut raised = false
  try @stats.arcsine_pdf(1.0, 3.0, -1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.arcsine_logpdf(1.0, 1.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.arcsine_cdf(1.0, 3.0, -1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.arcsine_logcdf(1.0, 3.0, -1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.arcsine_sf(1.0, 3.0, -1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.arcsine_logsf(1.0, 3.0, -1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.arcsine_ppf(0.5, 3.0, -1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.arcsine_isf(0.5, 3.0, -1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.arcsine_ppf(-0.1, -1.0, 3.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.arcsine_ppf(1.1, -1.0, 3.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.arcsine_isf(-0.1, -1.0, 3.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.arcsine_isf(1.1, -1.0, 3.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
}
