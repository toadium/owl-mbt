///|
/// ToppLeone(a) 的八个入口黄金值回归，a = 1.5 为主、a = 1 与 a = 3 覆盖退化与另一形状。
/// 黄金值由 mpmath（40 位十进制）算得；容差 `1e-13 * (1 + |黄金值|)`。

///|
fn _topp_leone_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13 * (1.0 + b.abs())
}

///|
test "topp leone pdf and logpdf match golden values" {
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_pdf(0.01, 1.5), 0.41897005859607677),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_logpdf(0.01, 1.5), -0.86995582081123692),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_pdf(0.1, 1.5), 1.1769027147559819),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_logpdf(0.1, 1.5), 0.16288616959945794),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_pdf(0.25, 1.5), 1.4882351124738322),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_logpdf(0.25, 1.5), 0.3975909296240948),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_pdf(0.5, 1.5), 1.299038105676658),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_logpdf(0.5, 1.5), 0.26162407188227392),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_pdf(0.75, 1.5), 0.72618437741389067),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_logpdf(0.75, 1.5), -0.31995133302056651),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_pdf(0.9, 1.5), 0.29849623113198599),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_logpdf(0.9, 1.5), -1.2089979722526867),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_pdf(0.99, 1.5), 0.029998499962498125),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_logpdf(0.99, 1.5), -3.5066078998201484),
  )
}

///|
test "topp leone tail functions match golden values" {
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_cdf(0.01, 1.5), 0.002807240459953511),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_logcdf(0.01, 1.5), -5.8755533208775355),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_sf(0.01, 1.5), 0.99719275954004649),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(
      @stats.topp_leone_logsf(0.01, 1.5),
      -0.0028111881492598748,
    ),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_cdf(0.1, 1.5), 0.082819079927272797),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_logcdf(0.1, 1.5), -2.4910968102324764),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_sf(0.1, 1.5), 0.9171809200727272),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_logsf(0.1, 1.5), -0.086450530577682635),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_cdf(0.25, 1.5), 0.2893790496476896),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_logcdf(0.25, 1.5), -1.2400178597767019),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_sf(0.25, 1.5), 0.7106209503523104),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_logsf(0.25, 1.5), -0.34161611320624215),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_cdf(0.5, 1.5), 0.64951905283832899),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_logcdf(0.5, 1.5), -0.43152310867767139),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_sf(0.5, 1.5), 0.35048094716167101),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_logsf(0.5, 1.5), -1.0484489330101873),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_cdf(0.75, 1.5), 0.90773047176736333),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(
      @stats.topp_leone_logcdf(0.75, 1.5),
      -0.096807781706356758,
    ),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_sf(0.75, 1.5), 0.092269528232636668),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_logsf(0.75, 1.5), -2.3830413303056141),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_cdf(0.9, 1.5), 0.98503756273555376),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_logcdf(0.9, 1.5), -0.015075503780252162),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_sf(0.9, 1.5), 0.014962437264446245),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_logsf(0.9, 1.5), -4.2022124009592168),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_cdf(0.99, 1.5), 0.9998500037500625),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(
      @stats.topp_leone_logcdf(0.99, 1.5),
      -0.0001500075005000375,
    ),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_sf(0.99, 1.5), 0.00014999624993749766),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_logsf(0.99, 1.5), -8.8049002645972163),
  )
}

///|
test "topp leone quantiles match golden values" {
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_ppf(0.01, 1.5), 0.023483685920264714),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_isf(0.01, 1.5), 0.91828202492416931),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_ppf(0.1, 1.5), 0.11424804205871968),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_isf(0.1, 1.5), 0.73955759136837499),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_ppf(0.25, 1.5), 0.22337284556361916),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_isf(0.25, 1.5), 0.58224625941071057),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_ppf(0.5, 1.5), 0.39169129954227729),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_isf(0.5, 1.5), 0.39169129954227729),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_ppf(0.75, 1.5), 0.58224625941071057),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_isf(0.75, 1.5), 0.22337284556361916),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_ppf(0.9, 1.5), 0.73955759136837499),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_isf(0.9, 1.5), 0.11424804205871968),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_ppf(0.99, 1.5), 0.91828202492416931),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_isf(0.99, 1.5), 0.023483685920264714),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_ppf(0.01, 3.0), 0.11424804205871968),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_ppf(0.5, 3.0), 0.54579798105259345),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_ppf(0.99, 3.0), 0.94216829081374444),
  )
  @test.assert_eq(true, @stats.topp_leone_ppf(0, 1.5) == 0.0)
  @test.assert_eq(true, @stats.topp_leone_ppf(1, 1.5) == 1.0)
  @test.assert_eq(true, @stats.topp_leone_isf(0, 1.5) == 1.0)
  @test.assert_eq(true, @stats.topp_leone_isf(1, 1.5) == 0.0)
}

///|
test "topp leone degenerate a = 1 branch" {
  // a = 1 时 x = 0 的对数密度是 (a - 1) * ln x 的 0 * -inf，必须单独给 ln 2
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_logpdf(0, 1.0), 0.69314718055994531),
  )
  @test.assert_eq(true, _topp_leone_close(@stats.topp_leone_pdf(0, 1.0), 2.0))
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_pdf(0.25, 1.0), 1.5),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_logpdf(0.25, 1.0), 0.40546510810816438),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_cdf(0.25, 1.0), 0.4375),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_logcdf(0.25, 1.0), -0.82667857318446793),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_sf(0.25, 1.0), 0.5625),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_logsf(0.25, 1.0), -0.57536414490356185),
  )
  @test.assert_eq(true, _topp_leone_close(@stats.topp_leone_pdf(0.5, 1.0), 1.0))
  @test.assert_eq(true, @stats.topp_leone_logpdf(0.5, 1.0) == 0.0)
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_cdf(0.5, 1.0), 0.75),
  )
  @test.assert_eq(true, _topp_leone_close(@stats.topp_leone_sf(0.5, 1.0), 0.25))
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_logsf(0.5, 1.0), -1.3862943611198906),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_pdf(0.75, 1.0), 0.5),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_cdf(0.75, 1.0), 0.9375),
  )
  @test.assert_eq(
    true,
    _topp_leone_close(@stats.topp_leone_sf(0.75, 1.0), 0.0625),
  )
}

///|
test "topp leone clamps the support boundary" {
  @test.assert_eq(true, @stats.topp_leone_pdf(-0.5, 1.5) == 0.0)
  @test.assert_eq(true, @stats.topp_leone_pdf(1.5, 1.5) == 0.0)
  // x = 0 处 a > 1 与 a < 1 的两支：前者密度为 0，后者发散。
  @test.assert_eq(true, @stats.topp_leone_logpdf(0, 1.5) < 0.0)
  @test.assert_eq(true, @stats.topp_leone_logpdf(0, 0.5) > 0.0)
  @test.assert_eq(true, @stats.topp_leone_logpdf(-0.5, 1.5) < 0.0)
  @test.assert_eq(true, @stats.topp_leone_logpdf(1.5, 1.5) < 0.0)
  @test.assert_eq(true, @stats.topp_leone_cdf(0, 1.5) == 0.0)
  @test.assert_eq(true, @stats.topp_leone_cdf(1, 1.5) == 1.0)
  @test.assert_eq(true, @stats.topp_leone_cdf(-0.5, 1.5) == 0.0)
  @test.assert_eq(true, @stats.topp_leone_cdf(2, 1.5) == 1.0)
  @test.assert_eq(true, @stats.topp_leone_sf(0, 1.5) == 1.0)
  @test.assert_eq(true, @stats.topp_leone_sf(1, 1.5) == 0.0)
  @test.assert_eq(true, @stats.topp_leone_logsf(0, 1.5) == 0.0)
  @test.assert_eq(true, @stats.topp_leone_logsf(1, 1.5) < 0.0)
  @test.assert_eq(true, @stats.topp_leone_logcdf(0, 1.5) < 0.0)
  @test.assert_eq(true, @stats.topp_leone_logcdf(1, 1.5) == 0.0)
  @test.assert_eq(true, @stats.topp_leone_pdf(0, 1.5) == 0.0)
}

///|
test "topp leone rejects invalid arguments" {
  let mut raised = false
  try @stats.topp_leone_pdf(0.5, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.topp_leone_logpdf(0.5, -1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.topp_leone_cdf(0.5, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.topp_leone_logcdf(0.5, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.topp_leone_sf(0.5, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.topp_leone_logsf(0.5, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.topp_leone_ppf(0.5, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.topp_leone_isf(0.5, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.topp_leone_ppf(-0.1, 1.5) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.topp_leone_ppf(1.1, 1.5) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.topp_leone_isf(-0.1, 1.5) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.topp_leone_isf(1.1, 1.5) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
}
