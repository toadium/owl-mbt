///|
/// InvChi2(k = 7) 的八个入口黄金值回归。
/// 黄金值由 mpmath（40 位十进制）算得；容差 `1e-13 * (1 + |黄金值|)`。

///|
fn _inv_chi2_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13 * (1.0 + b.abs())
}

///|
test "inverse chi2 pdf and logpdf match golden values" {
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_pdf(0.05, 7), 0.86399050198283918),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_logpdf(0.05, 7), -0.14619350331392334),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_pdf(0.2, 7), 3.0510380337346848),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_logpdf(0.2, 7), 1.1154818716465689),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_pdf(0.5, 7), 0.22139066529098384),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_logpdf(0.5, 7), -1.5078264217871289),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_pdf(1.0, 7), 0.016131381634609557),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_logpdf(1.0, 7), -4.1269887343068828),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_pdf(3.0, 7), 0.00016046885244670052),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_logpdf(3.0, 7), -8.7374106999800431),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_pdf(10.0, 7), 8.0002596562009065e-7),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_logpdf(10.0, 7), -14.038621652780088),
  )
}

///|
test "inverse chi2 tail functions match golden values" {
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_cdf(0.05, 7), 0.0055696830729455713),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_logcdf(0.05, 7), -5.1904171255943225),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_sf(0.05, 7), 0.99443031692705443),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_logsf(0.05, 7), -0.0055852515924360062),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_cdf(0.2, 7), 0.65996322969428271),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_logcdf(0.2, 7), -0.41557115809808964),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_sf(0.2, 7), 0.34003677030571729),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_logsf(0.2, 7), -1.0787015192615067),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_cdf(0.5, 7), 0.95984036873010156),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_logcdf(0.5, 7), -0.040988290919545774),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_sf(0.5, 7), 0.040159631269898443),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_logsf(0.5, 7), -3.214892985167247),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_cdf(1.0, 7), 0.99482853651651548),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_logcdf(1.0, 7), -0.0051848817822515552),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_sf(1.0, 7), 0.0051714634834845177),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_logsf(1.0, 7), -5.2645995582784677),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_cdf(3.0, 7), 0.99985720260090504),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_logcdf(3.0, 7), -0.00014280759561425547),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_sf(3.0, 7), 0.00014279739909495882),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_logsf(3.0, 7), -8.8540837218453967),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_sf(10.0, 7), 2.3114187985968834e-6),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_logcdf(10.0, 7), -2.311421469929431e-6),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_logsf(10.0, 7), -12.9776490234465),
  )
}

///|
test "inverse chi2 quantiles match golden values" {
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_ppf(0.05, 7), 0.071087653073578707),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_isf(0.05, 7), 0.46139296461080966),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_ppf(0.25, 7), 0.11065438454985427),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_isf(0.25, 7), 0.23502579099386652),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_ppf(0.5, 7), 0.15758426609126637),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_isf(0.5, 7), 0.15758426609126637),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_ppf(0.75, 7), 0.23502579099386652),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_isf(0.75, 7), 0.11065438454985427),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_ppf(0.95, 7), 0.46139296461080966),
  )
  @test.assert_eq(
    true,
    _inv_chi2_close(@stats.inverse_chi2_isf(0.95, 7), 0.071087653073578707),
  )
  @test.assert_eq(true, @stats.inverse_chi2_ppf(0, 7) == 0.0)
  @test.assert_eq(true, @stats.inverse_chi2_ppf(1, 7).is_inf())
  @test.assert_eq(true, @stats.inverse_chi2_isf(0, 7).is_inf())
  @test.assert_eq(true, @stats.inverse_chi2_isf(1, 7) == 0.0)
}

///|
test "inverse chi2 equals inverse gamma at half dof" {
  let x = 1.3
  @test.assert_eq(
    true,
    @stats.inverse_chi2_pdf(x, 7) == @stats.inverse_gamma_pdf(x, 3.5, 0.5),
  )
  @test.assert_eq(
    true,
    @stats.inverse_chi2_logpdf(x, 7) == @stats.inverse_gamma_logpdf(x, 3.5, 0.5),
  )
  @test.assert_eq(
    true,
    @stats.inverse_chi2_cdf(x, 7) == @stats.inverse_gamma_cdf(x, 3.5, 0.5),
  )
  @test.assert_eq(
    true,
    @stats.inverse_chi2_logcdf(x, 7) == @stats.inverse_gamma_logcdf(x, 3.5, 0.5),
  )
  @test.assert_eq(
    true,
    @stats.inverse_chi2_sf(x, 7) == @stats.inverse_gamma_sf(x, 3.5, 0.5),
  )
  @test.assert_eq(
    true,
    @stats.inverse_chi2_logsf(x, 7) == @stats.inverse_gamma_logsf(x, 3.5, 0.5),
  )
  @test.assert_eq(
    true,
    @stats.inverse_chi2_ppf(0.3, 7) == @stats.inverse_gamma_ppf(0.3, 3.5, 0.5),
  )
  @test.assert_eq(
    true,
    @stats.inverse_chi2_isf(0.3, 7) == @stats.inverse_gamma_isf(0.3, 3.5, 0.5),
  )
  // 小于 1 的自由度必须被接受（与 InvGamma(0.5, 0.5) 同源）
  @test.assert_eq(
    true,
    @stats.inverse_chi2_pdf(1.3, 1.0) == @stats.inverse_gamma_pdf(1.3, 0.5, 0.5),
  )
  @test.assert_eq(
    true,
    @stats.inverse_chi2_cdf(0.7, 1.0) == @stats.inverse_gamma_cdf(0.7, 0.5, 0.5),
  )
}

///|
test "inverse chi2 clamps the support boundary" {
  @test.assert_eq(true, @stats.inverse_chi2_pdf(0, 7) == 0.0)
  @test.assert_eq(true, @stats.inverse_chi2_cdf(0, 7) == 0.0)
  @test.assert_eq(true, @stats.inverse_chi2_sf(0, 7) == 1.0)
  @test.assert_eq(true, @stats.inverse_chi2_logsf(0, 7) == 0.0)
  @test.assert_eq(true, @stats.inverse_chi2_logpdf(0, 7) < 0.0)
  @test.assert_eq(true, @stats.inverse_chi2_logcdf(0, 7) < 0.0)
}

///|
test "inverse chi2 rejects invalid arguments" {
  let mut raised = false
  try @stats.inverse_chi2_pdf(1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.inverse_chi2_logpdf(1.0, -1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.inverse_chi2_cdf(1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.inverse_chi2_logcdf(1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.inverse_chi2_sf(1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.inverse_chi2_logsf(1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.inverse_chi2_ppf(0.5, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.inverse_chi2_isf(0.5, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.inverse_chi2_ppf(-0.1, 7) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.inverse_chi2_ppf(1.1, 7) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.inverse_chi2_isf(-0.1, 7) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.inverse_chi2_isf(1.1, 7) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
}
