///|
/// LogSeries(p) 的八个入口：mpmath 黄金值（p = 0.5 / 0.9）、同一 p 下
/// `cdf(k) + sf(k) = 1`、非整数点的零质量口径、分位的台阶判据与端点。
/// 黄金值由 mpmath（60 位十进制）算得；容差 `1e-13 * (1 + |黄金值|)`。

///|
fn _logseries_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13 * (1.0 + b.abs())
}

///|
test "logseries pmf and logpmf match golden values" {
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_pmf(1.0, 0.5), 0.72134752044448170),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_logpmf(1.0, 0.5), -0.32663425997828098),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_pmf(2.0, 0.5), 0.18033688011112043),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_logpmf(2.0, 0.5), -1.7129286210981716),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_pmf(3.0, 0.5), 0.060112293370373475),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_logpmf(3.0, 0.5), -2.8115409097662813),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_pmf(4.0, 0.5), 0.022542110013890053),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_logpmf(4.0, 0.5), -3.7923701627780075),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_pmf(5.0, 0.5), 0.0090168440055560213),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_pmf(6.0, 0.5), 0.0037570183356483422),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_pmf(7.0, 0.5), 0.0016101507152778610),
  )
  // p = 0.9 的较远处质量。
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_pmf(1.0, 0.9), 0.39086503371292665),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_pmf(5.0, 0.9), 0.051289309723810234),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_pmf(20.0, 0.9), 0.0026400035108470946),
  )
}

///|
test "logseries tail functions match golden values" {
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_cdf(1.0, 0.5), 0.72134752044448170),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_logcdf(1.0, 0.5), -0.32663425997828098),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_sf(1.0, 0.5), 0.27865247955551830),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_logsf(1.0, 0.5), -1.2777898665474772),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_cdf(2.0, 0.5), 0.90168440055560213),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_logcdf(2.0, 0.5), -0.10349070866407123),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_sf(2.0, 0.5), 0.098315599444397870),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_logsf(2.0, 0.5), -2.3195725722077177),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_cdf(3.0, 0.5), 0.96179669392597561),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_sf(3.0, 0.5), 0.038203306074024395),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_logsf(3.0, 0.5), -3.2648332206741055),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_cdf(5.0, 0.5), 0.99335564794542168),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_sf(5.0, 0.5), 0.0066443520545783206),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_cdf(7.0, 0.5), 0.99872281699634788),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_sf(7.0, 0.5), 0.0012771830036521174),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_logsf(7.0, 0.5), -6.6630984047191476),
  )
  // p = 0.9。
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_cdf(1.0, 0.9), 0.39086503371292665),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_sf(1.0, 0.9), 0.60913496628707336),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_cdf(5.0, 0.9), 0.79481232010422495),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_sf(5.0, 0.9), 0.20518767989577506),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_cdf(20.0, 0.9), 0.98296029994008518),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_sf(20.0, 0.9), 0.017039700059914822),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_cdf(40.0, 0.9), 0.99881134300400126),
  )
  @test.assert_eq(
    true,
    _logseries_close(@stats.logseries_sf(40.0, 0.9), 0.0011886569959987380),
  )
}

///|
test "logseries cdf and sf are complementary" {
  let ks = [1.0, 2.0, 4.0, 9.0, 16.0]
  for k in ks {
    @test.assert_eq(
      true,
      _logseries_close(
        @stats.logseries_cdf(k, 0.6) + @stats.logseries_sf(k, 0.6),
        1.0,
      ),
    )
    @test.assert_eq(
      true,
      _logseries_close(
        @stats.logseries_logcdf(k, 0.6),
        @math.ln(@stats.logseries_cdf(k, 0.6)),
      ),
    )
    @test.assert_eq(
      true,
      _logseries_close(
        @stats.logseries_logsf(k, 0.6),
        @math.ln(@stats.logseries_sf(k, 0.6)),
      ),
    )
  }
  // 部分和饱和后仍不超过 1。
  @test.assert_eq(true, @stats.logseries_cdf(1.0e9, 0.5) <= 1.0)
  @test.assert_eq(true, @stats.logseries_cdf(1.0e9, 0.5) > 0.999999)
  @test.assert_eq(true, @stats.logseries_sf(1.0e9, 0.5) >= 0.0)
}

///|
test "logseries keeps the integer support contract" {
  @test.assert_eq(true, @stats.logseries_pmf(2.5, 0.5) == 0.0)
  @test.assert_eq(true, @stats.logseries_pmf(0.0, 0.5) == 0.0)
  @test.assert_eq(true, @stats.logseries_pmf(-1.0, 0.5) == 0.0)
  @test.assert_eq(true, @stats.logseries_logpmf(2.5, 0.5) < 0.0)
  @test.assert_eq(true, @stats.logseries_logpmf(0.0, 0.5) < 0.0)
  @test.assert_eq(true, @stats.logseries_cdf(0.5, 0.5) == 0.0)
  @test.assert_eq(true, @stats.logseries_logcdf(0.5, 0.5) < 0.0)
  @test.assert_eq(true, @stats.logseries_sf(0.5, 0.5) == 1.0)
  @test.assert_eq(true, @stats.logseries_logsf(0.5, 0.5) == 0.0)
  // 离散台阶：cdf / sf 按 floor(x) 取整。
  @test.assert_eq(
    true,
    _logseries_close(
      @stats.logseries_cdf(3.7, 0.5),
      @stats.logseries_cdf(3.0, 0.5),
    ),
  )
  @test.assert_eq(
    true,
    _logseries_close(
      @stats.logseries_sf(3.7, 0.5),
      @stats.logseries_sf(3.0, 0.5),
    ),
  )
}

///|
test "logseries quantiles follow the staircase" {
  @test.assert_eq(true, @stats.logseries_ppf(0.0, 0.5) == 1.0)
  @test.assert_eq(true, @stats.logseries_ppf(0.1, 0.5) == 1.0)
  @test.assert_eq(true, @stats.logseries_ppf(0.5, 0.5) == 1.0)
  @test.assert_eq(true, @stats.logseries_ppf(0.9, 0.5) == 2.0)
  @test.assert_eq(true, @stats.logseries_ppf(0.99, 0.5) == 5.0)
  @test.assert_eq(true, @stats.logseries_ppf(0.5, 0.9) == 2.0)
  @test.assert_eq(true, @stats.logseries_ppf(0.9, 0.9) == 9.0)
  @test.assert_eq(true, @stats.logseries_isf(0.1, 0.5) == 2.0)
  @test.assert_eq(true, @stats.logseries_isf(0.5, 0.5) == 1.0)
  @test.assert_eq(true, @stats.logseries_isf(0.9, 0.5) == 1.0)
  @test.assert_eq(true, @stats.logseries_isf(0.5, 0.9) == 2.0)
  @test.assert_eq(true, @stats.logseries_isf(0.9, 0.9) == 1.0)
  @test.assert_eq(true, @stats.logseries_isf(1.0, 0.5) == 1.0)
  @test.assert_eq(true, @stats.logseries_ppf(1.0, 0.5) > 1.0e300)
  @test.assert_eq(true, @stats.logseries_isf(0.0, 0.5) > 1.0e300)
  // 台阶判据：ppf(q) 满足 cdf(k-1) < q <= cdf(k)。
  let qs = [0.25, 0.75, 0.95]
  for q in qs {
    let k = @stats.logseries_ppf(q, 0.7)
    @test.assert_eq(true, @stats.logseries_cdf(k, 0.7) >= q)
    @test.assert_eq(true, k == 1.0 || @stats.logseries_cdf(k - 1.0, 0.7) < q)
  }
  // isf(q) 满足 sf(k) <= q < sf(k-1)。
  let qs2 = [0.05, 0.2]
  for q in qs2 {
    let k = @stats.logseries_isf(q, 0.7)
    @test.assert_eq(true, @stats.logseries_sf(k, 0.7) <= q)
    @test.assert_eq(true, k == 1.0 || @stats.logseries_sf(k - 1.0, 0.7) > q)
  }
}

///|
test "logseries rejects parameters and probabilities outside range" {
  let mut raised = false
  try @stats.logseries_pmf(1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.logseries_pmf(1.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.logseries_logpmf(1.0, -0.5) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.logseries_cdf(1.0, 1.5) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.logseries_logcdf(1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.logseries_sf(1.0, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.logseries_logsf(1.0, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.logseries_ppf(0.5, 1.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.logseries_ppf(-0.1, 0.5) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.logseries_ppf(1.1, 0.5) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.logseries_isf(0.5, 0.0) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.logseries_isf(-0.1, 0.5) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
  raised = false
  try @stats.logseries_isf(1.1, 0.5) catch {
    _ => raised = true
  } noraise {
    _ => ()
  }
  @test.assert_eq(true, raised)
}
