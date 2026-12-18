///|
/// Levy(mu = 1, c = 2) 的八个入口黄金值回归。
/// 黄金值由 mpmath（40 位十进制）算得；容差取 `1e-13 * (1 + |黄金值|)`——`isf(0.01)`
/// 量级到 1e4，纯绝对容差会被 `Phi^-1` 的末位放大吃掉。

///|
fn _levy_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13 * (1.0 + b.abs())
}

///|
test "levy pdf and logpdf match golden values" {
  @test.assert_eq(true, @stats.levy_pdf(1, 1, 2) == 0.0)
  @test.assert_eq(true, @stats.levy_logpdf(1, 1, 2) < 0.0)
  @test.assert_eq(true, @stats.levy_logpdf(1, 1, 2).is_inf())
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_pdf(1.05, 1, 2), 1.0401127475308774e-7),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_logpdf(1.05, 1, 2), -16.078766532593714),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_pdf(1.2, 1, 2), 0.042501833012601709),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_logpdf(1.2, 1, 2), -3.1582080742735495),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_pdf(1.5, 1, 2), 0.21596386605275221),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_logpdf(1.5, 1, 2), -1.5326441720847821),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_pdf(2, 1, 2), 0.20755374871029735),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_logpdf(2, 1, 2), -1.5723649429247001),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_pdf(3, 1, 2), 0.12098536225957167),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_logpdf(3, 1, 2), -2.1120857137646181),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_pdf(5, 1, 2), 0.0549239111834653),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_logpdf(5, 1, 2), -2.901806484604536),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_pdf(20, 1, 2), 0.0064630431864250618),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_logpdf(20, 1, 2), -5.0416549906217292),
  )
}

///|
test "levy tail functions match golden values" {
  @test.assert_eq(true, @stats.levy_cdf(1, 1, 2) == 0.0)
  @test.assert_eq(true, @stats.levy_cdf(0.5, 1, 2) == 0.0)
  @test.assert_eq(true, @stats.levy_sf(0.5, 1, 2) == 1.0)
  @test.assert_eq(true, @stats.levy_logsf(0.5, 1, 2) == 0.0)
  @test.assert_eq(true, @stats.levy_logcdf(0.5, 1, 2).is_inf())
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_cdf(1.05, 1, 2), 2.539628589470865e-10),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_logcdf(1.05, 1, 2), -22.093833084219643),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_sf(1.05, 1, 2), 0.99999999974603714),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_logsf(1.05, 1, 2), -2.5396285897933506e-10),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_cdf(1.2, 1, 2), 0.0015654022580025497),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_logcdf(1.2, 1, 2), -6.4596124541501218),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_sf(1.2, 1, 2), 0.99843459774199745),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_logsf(1.2, 1, 2), -0.0015666287802848454),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_cdf(1.5, 1, 2), 0.045500263896358414),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_logcdf(1.5, 1, 2), -3.0900371531220866),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_sf(1.5, 1, 2), 0.95449973610364159),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_logsf(1.5, 1, 2), -0.046567912292390164),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_cdf(2, 1, 2), 0.15729920705028513),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_logcdf(2, 1, 2), -1.8496055099332482),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_sf(2, 1, 2), 0.84270079294971487),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_logsf(2, 1, 2), -0.17114331524104096),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_cdf(3, 1, 2), 0.3173105078629141),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_logcdf(3, 1, 2), -1.1478744644493182),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_sf(3, 1, 2), 0.6826894921370859),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_logsf(3, 1, 2), -0.38171514630212607),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_cdf(20, 1, 2), 0.74560278892746151),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_logcdf(20, 1, 2), -0.29356227510345209),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_sf(20, 1, 2), 0.25439721107253849),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_logsf(20, 1, 2), -1.3688584103414404),
  )
}

///|
test "levy quantiles match golden values" {
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_ppf(0.01, 1, 2), 1.3014364986022794),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_isf(0.01, 1, 2), 12732.728770212462),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_ppf(0.1, 1, 2), 1.7392230189363898),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_isf(0.1, 1, 2), 127.65623535403349),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_ppf(0.25, 1, 2), 2.5113688601019455),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_isf(0.25, 1, 2), 20.698408643648749),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_ppf(0.5, 1, 2), 5.3962186766354648),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_isf(0.5, 1, 2), 5.3962186766354648),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_ppf(0.75, 1, 2), 20.698408643648749),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_isf(0.75, 1, 2), 2.5113688601019455),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_ppf(0.9, 1, 2), 127.65623535403349),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_isf(0.9, 1, 2), 1.7392230189363898),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_ppf(0.99, 1, 2), 12732.728770212462),
  )
  @test.assert_eq(
    true,
    _levy_close(@stats.levy_isf(0.99, 1, 2), 1.3014364986022794),
  )
  @test.assert_eq(true, @stats.levy_ppf(0, 1, 2) == 1.0)
  @test.assert_eq(true, @stats.levy_ppf(1, 1, 2).is_inf())
  @test.assert_eq(true, @stats.levy_isf(0, 1, 2).is_inf())
  @test.assert_eq(true, @stats.levy_isf(1, 1, 2) == 1.0)
}

///|
test "levy ppf roundtrips through cdf" {
  for p in [0.05, 0.2, 0.5, 0.8, 0.95] {
    let x = @stats.levy_ppf(p, 1, 2)
    @test.assert_eq(true, _levy_close(@stats.levy_cdf(x, 1, 2), p))
    let y = @stats.levy_isf(p, 1, 2)
    @test.assert_eq(true, _levy_close(@stats.levy_sf(y, 1, 2), p))
  }
}

///|
test "levy rejects invalid arguments" {
  let mut raised = false
  try @stats.levy_pdf(2.0, 1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.levy_logpdf(2.0, 1.0, -1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.levy_cdf(2.0, 1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.levy_logcdf(2.0, 1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.levy_sf(2.0, 1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.levy_logsf(2.0, 1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.levy_ppf(0.5, 1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.levy_isf(0.5, 1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.levy_ppf(-0.1, 1.0, 2.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.levy_ppf(1.1, 1.0, 2.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.levy_isf(-0.1, 1.0, 2.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.levy_isf(1.1, 1.0, 2.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
}
