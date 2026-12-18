///|
/// WignerSemicircle(R) 的八个入口黄金值回归：R = 1 为主，R = 2.5 覆盖非单位半径。
/// 黄金值由 mpmath（60 位十进制）算得；容差 `1e-13 * (1 + |黄金值|)`。
/// 分位没有闭式，本仓在 `[-R, R]` 上定长二分，二分残差远小于该容差。

///|
fn _wigner_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13 * (1.0 + b.abs())
}

///|
test "wigner semicircle pdf and logpdf match golden values" {
  @test.assert_eq(
    true,
    _wigner_close(@stats.wigner_semicircle_pdf(-0.9, 1.0), 0.27749612532101541),
  )
  @test.assert_eq(
    true,
    _wigner_close(
      @stats.wigner_semicircle_logpdf(-0.9, 1.0),
      -1.2819483087002804,
    ),
  )
  @test.assert_eq(
    true,
    _wigner_close(@stats.wigner_semicircle_pdf(-0.5, 1.0), 0.55132889542179205),
  )
  @test.assert_eq(
    true,
    _wigner_close(
      @stats.wigner_semicircle_logpdf(-0.5, 1.0),
      -0.59542374151534533,
    ),
  )
  @test.assert_eq(
    true,
    _wigner_close(@stats.wigner_semicircle_pdf(0.0, 1.0), 0.63661977236758134),
  )
  @test.assert_eq(
    true,
    _wigner_close(
      @stats.wigner_semicircle_logpdf(0.0, 1.0),
      -0.45158270528945487,
    ),
  )
  @test.assert_eq(
    true,
    _wigner_close(@stats.wigner_semicircle_pdf(0.3, 1.0), 0.60729655725856827),
  )
  @test.assert_eq(
    true,
    _wigner_close(
      @stats.wigner_semicircle_logpdf(0.3, 1.0),
      -0.49873804502507553,
    ),
  )
  @test.assert_eq(
    true,
    _wigner_close(@stats.wigner_semicircle_pdf(0.75, 1.0), 0.42108439934779239),
  )
  @test.assert_eq(
    true,
    _wigner_close(
      @stats.wigner_semicircle_logpdf(0.75, 1.0),
      -0.86492199188168883,
    ),
  )
  @test.assert_eq(
    true,
    _wigner_close(@stats.wigner_semicircle_pdf(-2.0, 2.5), 0.15278874536821952),
  )
  @test.assert_eq(
    true,
    _wigner_close(@stats.wigner_semicircle_pdf(1.8, 2.5), 0.17671904398501005),
  )
}

///|
test "wigner semicircle tail functions match golden values" {
  @test.assert_eq(
    true,
    _wigner_close(@stats.wigner_semicircle_cdf(-0.9, 1.0), 0.018693036734249317),
  )
  @test.assert_eq(
    true,
    _wigner_close(
      @stats.wigner_semicircle_logcdf(-0.9, 1.0),
      -3.9796041916199025,
    ),
  )
  @test.assert_eq(
    true,
    _wigner_close(@stats.wigner_semicircle_sf(-0.9, 1.0), 0.98130696326575068),
  )
  @test.assert_eq(
    true,
    _wigner_close(
      @stats.wigner_semicircle_logsf(-0.9, 1.0),
      -0.018869959834658795,
    ),
  )
  @test.assert_eq(
    true,
    _wigner_close(@stats.wigner_semicircle_cdf(0.0, 1.0), 0.5),
  )
  @test.assert_eq(
    true,
    _wigner_close(
      @stats.wigner_semicircle_logcdf(0.0, 1.0),
      -0.69314718055994531,
    ),
  )
  @test.assert_eq(
    true,
    _wigner_close(@stats.wigner_semicircle_sf(0.0, 1.0), 0.5),
  )
  @test.assert_eq(
    true,
    _wigner_close(
      @stats.wigner_semicircle_logsf(0.0, 1.0),
      -0.69314718055994531,
    ),
  )
  @test.assert_eq(
    true,
    _wigner_close(@stats.wigner_semicircle_cdf(0.3, 1.0), 0.68808116760946352),
  )
  @test.assert_eq(
    true,
    _wigner_close(
      @stats.wigner_semicircle_logcdf(0.3, 1.0),
      -0.37384847183088939,
    ),
  )
  @test.assert_eq(
    true,
    _wigner_close(@stats.wigner_semicircle_sf(0.3, 1.0), 0.31191883239053648),
  )
  @test.assert_eq(
    true,
    _wigner_close(@stats.wigner_semicircle_logsf(0.3, 1.0), -1.1650122776126454),
  )
  @test.assert_eq(
    true,
    _wigner_close(@stats.wigner_semicircle_cdf(0.75, 1.0), 0.92785319359280626),
  )
  @test.assert_eq(
    true,
    _wigner_close(
      @stats.wigner_semicircle_logcdf(0.75, 1.0),
      -0.074881755269808045,
    ),
  )
  @test.assert_eq(
    true,
    _wigner_close(@stats.wigner_semicircle_sf(0.75, 1.0), 0.072146806407193739),
  )
  @test.assert_eq(
    true,
    _wigner_close(
      @stats.wigner_semicircle_logsf(0.75, 1.0),
      -2.6290522579824613,
    ),
  )
  @test.assert_eq(
    true,
    _wigner_close(@stats.wigner_semicircle_cdf(-2.0, 2.5), 0.052044019330913929),
  )
  @test.assert_eq(
    true,
    _wigner_close(
      @stats.wigner_semicircle_logcdf(-2.0, 2.5),
      -2.9556653929069221,
    ),
  )
  @test.assert_eq(
    true,
    _wigner_close(@stats.wigner_semicircle_sf(-2.0, 2.5), 0.94795598066908607),
  )
  @test.assert_eq(
    true,
    _wigner_close(
      @stats.wigner_semicircle_logsf(-2.0, 2.5),
      -0.053447211698570971,
    ),
  )
  @test.assert_eq(
    true,
    _wigner_close(@stats.wigner_semicircle_cdf(1.8, 2.5), 0.91490536424034885),
  )
  @test.assert_eq(
    true,
    _wigner_close(@stats.wigner_semicircle_sf(1.8, 2.5), 0.085094635759651147),
  )
}

///|
test "wigner semicircle quantiles match golden values" {
  @test.assert_eq(
    true,
    _wigner_close(@stats.wigner_semicircle_ppf(0.01, 1.0), -0.93433299339680810),
  )
  @test.assert_eq(
    true,
    _wigner_close(@stats.wigner_semicircle_isf(0.01, 1.0), 0.93433299339680810),
  )
  @test.assert_eq(
    true,
    _wigner_close(@stats.wigner_semicircle_ppf(0.1, 1.0), -0.68704882613254055),
  )
  @test.assert_eq(
    true,
    _wigner_close(@stats.wigner_semicircle_ppf(0.5, 1.0), 0.0),
  )
  @test.assert_eq(
    true,
    _wigner_close(@stats.wigner_semicircle_ppf(0.85, 1.0), 0.58513742288079504),
  )
  @test.assert_eq(
    true,
    _wigner_close(@stats.wigner_semicircle_isf(0.85, 1.0), -0.58513742288079504),
  )
  @test.assert_eq(
    true,
    _wigner_close(@stats.wigner_semicircle_ppf(0.99, 1.0), 0.93433299339680806),
  )
  @test.assert_eq(
    true,
    _wigner_close(@stats.wigner_semicircle_ppf(0.3, 2.5), -0.79922877447625973),
  )
  @test.assert_eq(
    true,
    _wigner_close(@stats.wigner_semicircle_isf(0.3, 2.5), 0.79922877447625950),
  )
}

///|
test "wigner semicircle is symmetric about zero" {
  let xs = [0.1, 0.45, 0.8]
  for x in xs {
    @test.assert_eq(
      true,
      _wigner_close(
        @stats.wigner_semicircle_cdf(-x, 1.5),
        @stats.wigner_semicircle_sf(x, 1.5),
      ),
    )
    @test.assert_eq(
      true,
      _wigner_close(
        @stats.wigner_semicircle_pdf(-x, 1.5),
        @stats.wigner_semicircle_pdf(x, 1.5),
      ),
    )
    @test.assert_eq(
      true,
      _wigner_close(
        @stats.wigner_semicircle_cdf(x, 1.5) +
        @stats.wigner_semicircle_cdf(-x, 1.5),
        1.0,
      ),
    )
  }
}

///|
test "wigner semicircle clamps the support boundary" {
  @test.assert_eq(true, @stats.wigner_semicircle_pdf(1.0, 1.0) == 0.0)
  @test.assert_eq(true, @stats.wigner_semicircle_pdf(-1.0, 1.0) == 0.0)
  @test.assert_eq(true, @stats.wigner_semicircle_logpdf(1.0, 1.0) < 0.0)
  @test.assert_eq(true, @stats.wigner_semicircle_logpdf(-1.0, 1.0) < 0.0)
  @test.assert_eq(true, @stats.wigner_semicircle_pdf(1.5, 1.0) == 0.0)
  @test.assert_eq(true, @stats.wigner_semicircle_logpdf(1.5, 1.0) < 0.0)
  @test.assert_eq(true, @stats.wigner_semicircle_cdf(-1.0, 1.0) == 0.0)
  @test.assert_eq(true, @stats.wigner_semicircle_cdf(1.0, 1.0) == 1.0)
  @test.assert_eq(true, @stats.wigner_semicircle_cdf(-2.0, 1.0) == 0.0)
  @test.assert_eq(true, @stats.wigner_semicircle_cdf(2.0, 1.0) == 1.0)
  @test.assert_eq(true, @stats.wigner_semicircle_logcdf(-1.0, 1.0) < 0.0)
  @test.assert_eq(true, @stats.wigner_semicircle_logcdf(1.0, 1.0) == 0.0)
  @test.assert_eq(true, @stats.wigner_semicircle_sf(-1.0, 1.0) == 1.0)
  @test.assert_eq(true, @stats.wigner_semicircle_sf(1.0, 1.0) == 0.0)
  @test.assert_eq(true, @stats.wigner_semicircle_logsf(-1.0, 1.0) == 0.0)
  @test.assert_eq(true, @stats.wigner_semicircle_logsf(1.0, 1.0) < 0.0)
}

///|
test "wigner semicircle quantiles hit the support ends" {
  @test.assert_eq(true, @stats.wigner_semicircle_ppf(0.0, 2.0) == -2.0)
  @test.assert_eq(true, @stats.wigner_semicircle_ppf(1.0, 2.0) == 2.0)
  @test.assert_eq(true, @stats.wigner_semicircle_isf(0.0, 2.0) == 2.0)
  @test.assert_eq(true, @stats.wigner_semicircle_isf(1.0, 2.0) == -2.0)
  // 分位与分布函数互为反函数（开区间内）。
  let ps = [0.2, 0.35, 0.7]
  for p in ps {
    @test.assert_eq(
      true,
      _wigner_close(
        @stats.wigner_semicircle_cdf(@stats.wigner_semicircle_ppf(p, 2.0), 2.0),
        p,
      ),
    )
    @test.assert_eq(
      true,
      _wigner_close(
        @stats.wigner_semicircle_sf(@stats.wigner_semicircle_isf(p, 2.0), 2.0),
        p,
      ),
    )
  }
}

///|
test "wigner semicircle rejects invalid arguments" {
  let mut raised = false
  try @stats.wigner_semicircle_pdf(0.5, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.wigner_semicircle_logpdf(0.5, -1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.wigner_semicircle_cdf(0.5, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.wigner_semicircle_logcdf(0.5, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.wigner_semicircle_sf(0.5, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.wigner_semicircle_logsf(0.5, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.wigner_semicircle_ppf(0.5, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.wigner_semicircle_ppf(-0.5, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.wigner_semicircle_isf(0.5, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.wigner_semicircle_isf(1.5, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
}
