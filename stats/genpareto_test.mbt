///|
/// 广义 Pareto 分布 GPD 的八个入口黄金值回归：三组参数覆盖 xi > 0、xi = 0、xi < 0 三支。
/// 黄金值由 mpmath（40 位十进制）算得；容差 1e-13（绝对值）。

///|
fn _genpareto_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "genpareto pdf and logpdf match golden values" {
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_pdf(0.1, 0.3, 2.0), 0.468759937760647),
  )
  @test.assert_eq(
    true,
    _genpareto_close(
      @stats.genpareto_logpdf(0.1, 0.3, 2.0),
      -0.7576645013661981,
    ),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_pdf(0.5, 0.3, 2.0), 0.3654825608469475),
  )
  @test.assert_eq(
    true,
    _genpareto_close(
      @stats.genpareto_logpdf(0.5, 0.3, 2.0),
      -1.0065367140716586,
    ),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_pdf(1, 0.3, 2.0), 0.2728638669070324),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_logpdf(1, 0.3, 2.0), -1.298782264185633),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_pdf(2, 0.3, 2.0), 0.16040410473621003),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_logpdf(2, 0.3, 2.0), -1.8300589932524065),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_pdf(4, 0.3, 2.0), 0.06523040568072117),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_logpdf(4, 0.3, 2.0), -2.7298295739581326),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_pdf(0.1, 0.0, 2.0), 0.475614712250357),
  )
  @test.assert_eq(
    true,
    _genpareto_close(
      @stats.genpareto_logpdf(0.1, 0.0, 2.0),
      -0.7431471805599453,
    ),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_pdf(0.5, 0.0, 2.0), 0.38940039153570244),
  )
  @test.assert_eq(
    true,
    _genpareto_close(
      @stats.genpareto_logpdf(0.5, 0.0, 2.0),
      -0.9431471805599453,
    ),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_pdf(1, 0.0, 2.0), 0.3032653298563167),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_logpdf(1, 0.0, 2.0), -1.1931471805599454),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_pdf(2, 0.0, 2.0), 0.18393972058572117),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_logpdf(2, 0.0, 2.0), -1.6931471805599454),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_pdf(4, 0.0, 2.0), 0.06766764161830635),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_logpdf(4, 0.0, 2.0), -2.6931471805599454),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_pdf(0.1, -0.2, 1.0), 0.92236816),
  )
  @test.assert_eq(
    true,
    _genpareto_close(
      @stats.genpareto_logpdf(0.1, -0.2, 1.0),
      -0.0808108292700778,
    ),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_pdf(0.5, -0.2, 1.0), 0.6561),
  )
  @test.assert_eq(
    true,
    _genpareto_close(
      @stats.genpareto_logpdf(0.5, -0.2, 1.0),
      -0.4214420626313052,
    ),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_pdf(1, -0.2, 1.0), 0.4096),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_logpdf(1, -0.2, 1.0), -0.8925742052568391),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_pdf(2, -0.2, 1.0), 0.1296),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_logpdf(2, -0.2, 1.0), -2.043302495063963),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_pdf(4, -0.2, 1.0), 0.0016),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_logpdf(4, -0.2, 1.0), -6.437751649736401),
  )
  // x = 0 处 pdf = 1 / sigma，logpdf = -ln sigma
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_pdf(0.0, 0.3, 2.0), 0.5),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_pdf(0.0, -0.2, 1.0), 1.0),
  )
}

///|
test "genpareto cdf and logcdf match golden values" {
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_cdf(0.1, 0.3, 2.0), 0.04841732634588658),
  )
  @test.assert_eq(
    true,
    _genpareto_close(
      @stats.genpareto_logcdf(0.1, 0.3, 2.0),
      -3.0278975469669174,
    ),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_cdf(0.5, 0.3, 2.0), 0.21421249417906288),
  )
  @test.assert_eq(
    true,
    _genpareto_close(
      @stats.genpareto_logcdf(0.5, 0.3, 2.0),
      -1.5407867931688275,
    ),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_cdf(1, 0.3, 2.0), 0.3724131061138255),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_logcdf(1, 0.3, 2.0), -0.9877515405523589),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_cdf(2, 0.3, 2.0), 0.582949327685854),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_logcdf(2, 0.3, 2.0), -0.5396550128999184),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_cdf(4, 0.3, 2.0), 0.7912627018216922),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_logcdf(4, 0.3, 2.0), -0.23412525279737753),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_cdf(0.1, 0.0, 2.0), 0.04877057549928599),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_logcdf(0.1, 0.0, 2.0), -3.020628109057377),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_cdf(0.5, 0.0, 2.0), 0.22119921692859512),
  )
  @test.assert_eq(
    true,
    _genpareto_close(
      @stats.genpareto_logcdf(0.5, 0.0, 2.0),
      -1.5086915494460322,
    ),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_cdf(1, 0.0, 2.0), 0.3934693402873666),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_logcdf(1, 0.0, 2.0), -0.9327521295671886),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_cdf(2, 0.0, 2.0), 0.6321205588285577),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_logcdf(2, 0.0, 2.0), -0.4586751453870819),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_cdf(4, 0.0, 2.0), 0.8646647167633873),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_logcdf(4, 0.0, 2.0), -0.14541345786885906),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_cdf(0.1, -0.2, 1.0), 0.0960792032),
  )
  @test.assert_eq(
    true,
    _genpareto_close(
      @stats.genpareto_logcdf(0.1, -0.2, 1.0),
      -2.3425823943338893,
    ),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_cdf(0.5, -0.2, 1.0), 0.40951),
  )
  @test.assert_eq(
    true,
    _genpareto_close(
      @stats.genpareto_logcdf(0.5, -0.2, 1.0),
      -0.8927939559627569,
    ),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_cdf(1, -0.2, 1.0), 0.67232),
  )
  @test.assert_eq(
    true,
    _genpareto_close(
      @stats.genpareto_logcdf(1, -0.2, 1.0),
      -0.39702086132550146,
    ),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_cdf(2, -0.2, 1.0), 0.92224),
  )
  @test.assert_eq(
    true,
    _genpareto_close(
      @stats.genpareto_logcdf(2, -0.2, 1.0),
      -0.08094978561103447,
    ),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_cdf(4, -0.2, 1.0), 0.99968),
  )
  @test.assert_eq(
    true,
    _genpareto_close(
      @stats.genpareto_logcdf(4, -0.2, 1.0),
      -0.00032005121092528875,
    ),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_cdf(0.0, 0.3, 2.0), 0.0),
  )
  @test.assert_eq(true, @stats.genpareto_logcdf(0.0, 0.3, 2.0).is_inf())
  // xi < 0 的上界 sigma / |xi| = 5：cdf 取到 1
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_cdf(5.0, -0.2, 1.0), 1.0),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_logcdf(5.0, -0.2, 1.0), 0.0),
  )
}

///|
test "genpareto sf and logsf match golden values" {
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_sf(0.1, 0.3, 2.0), 0.9515826736541134),
  )
  @test.assert_eq(
    true,
    _genpareto_close(
      @stats.genpareto_logsf(0.1, 0.3, 2.0),
      -0.049628708312502184,
    ),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_sf(0.5, 0.3, 2.0), 0.7857875058209371),
  )
  @test.assert_eq(
    true,
    _genpareto_close(
      @stats.genpareto_logsf(0.5, 0.3, 2.0),
      -0.24106887193208706,
    ),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_sf(1, 0.3, 2.0), 0.6275868938861745),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_logsf(1, 0.3, 2.0), -0.465873141250529),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_sf(2, 0.3, 2.0), 0.4170506723141461),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_logsf(2, 0.3, 2.0), -0.8745475482249702),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_sf(4, 0.3, 2.0), 0.20873729817830775),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_logsf(4, 0.3, 2.0), -1.5666787641524518),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_sf(0.1, 0.0, 2.0), 0.951229424500714),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_logsf(0.1, 0.0, 2.0), -0.05),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_sf(0.5, 0.0, 2.0), 0.7788007830714049),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_logsf(0.5, 0.0, 2.0), -0.25),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_sf(1, 0.0, 2.0), 0.6065306597126334),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_logsf(1, 0.0, 2.0), -0.5),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_sf(2, 0.0, 2.0), 0.36787944117144233),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_logsf(2, 0.0, 2.0), -1.0),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_sf(4, 0.0, 2.0), 0.1353352832366127),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_logsf(4, 0.0, 2.0), -2.0),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_sf(0.1, -0.2, 1.0), 0.9039207968),
  )
  @test.assert_eq(
    true,
    _genpareto_close(
      @stats.genpareto_logsf(0.1, -0.2, 1.0),
      -0.10101353658759724,
    ),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_sf(0.5, -0.2, 1.0), 0.59049),
  )
  @test.assert_eq(
    true,
    _genpareto_close(
      @stats.genpareto_logsf(0.5, -0.2, 1.0),
      -0.5268025782891315,
    ),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_sf(1, -0.2, 1.0), 0.32768),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_logsf(1, -0.2, 1.0), -1.1157177565710488),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_sf(2, -0.2, 1.0), 0.07776),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_logsf(2, -0.2, 1.0), -2.5541281188299534),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_sf(4, -0.2, 1.0), 0.00032),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_logsf(4, -0.2, 1.0), -8.047189562170502),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_sf(0.0, 0.3, 2.0), 1.0),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_logsf(0.0, 0.3, 2.0), 0.0),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_sf(5.0, -0.2, 1.0), 0.0),
  )
  @test.assert_eq(
    true,
    _genpareto_close(
      @stats.genpareto_cdf(1.7, 0.3, 2.0) + @stats.genpareto_sf(1.7, 0.3, 2.0),
      1.0,
    ),
  )
}

///|
test "genpareto ppf and isf invert cdf" {
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_ppf(0.1, 0.3, 2.0), 0.2140866495212669),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_isf(0.1, 0.3, 2.0), 6.63508209979253),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_ppf(0.25, 0.3, 2.0), 0.6009223837956735),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_isf(0.25, 0.3, 2.0), 3.4381104434026537),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_ppf(0.5, 0.3, 2.0), 1.5409627556327752),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_isf(0.5, 0.3, 2.0), 1.5409627556327752),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_ppf(0.75, 0.3, 2.0), 3.4381104434026537),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_isf(0.75, 0.3, 2.0), 0.6009223837956735),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_ppf(0.9, 0.3, 2.0), 6.63508209979253),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_isf(0.9, 0.3, 2.0), 0.2140866495212669),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_ppf(0.1, 0.0, 2.0), 0.2107210313156526),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_isf(0.1, 0.0, 2.0), 4.605170185988092),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_ppf(0.25, 0.0, 2.0), 0.5753641449035618),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_isf(0.25, 0.0, 2.0), 2.772588722239781),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_ppf(0.5, 0.0, 2.0), 1.3862943611198906),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_isf(0.5, 0.0, 2.0), 1.3862943611198906),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_ppf(0.75, 0.0, 2.0), 2.772588722239781),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_isf(0.75, 0.0, 2.0), 0.5753641449035618),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_ppf(0.9, 0.0, 2.0), 4.605170185988092),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_isf(0.9, 0.0, 2.0), 0.2107210313156526),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_ppf(0.1, -0.2, 1.0), 0.10425818819511605),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_isf(0.1, -0.2, 1.0), 1.8452132775990338),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_ppf(0.25, -0.2, 1.0), 0.2795624435254901),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_isf(0.25, -0.2, 1.0), 1.2107085837240048),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_ppf(0.5, -0.2, 1.0), 0.6472471835193793),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_isf(0.5, -0.2, 1.0), 0.6472471835193793),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_ppf(0.75, -0.2, 1.0), 1.2107085837240048),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_isf(0.75, -0.2, 1.0), 0.2795624435254901),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_ppf(0.9, -0.2, 1.0), 1.8452132775990338),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_isf(0.9, -0.2, 1.0), 0.10425818819511605),
  )
  // 端点：xi > 0 时 ppf(1) = +inf；xi < 0 时 ppf(1) = 上界 sigma / |xi|
  @test.assert_eq(true, @stats.genpareto_ppf(1.0, 0.3, 2.0).is_inf())
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_ppf(1.0, -0.2, 1.0), 5.0),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_ppf(0.0, 0.3, 2.0), 0.0),
  )
  @test.assert_eq(true, @stats.genpareto_isf(0.0, 0.3, 2.0).is_inf())
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_isf(0.0, -0.2, 1.0), 5.0),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_isf(1.0, 0.3, 2.0), 0.0),
  )
  // isf(p) = ppf(1 - p) 与 round-trip
  @test.assert_eq(
    true,
    _genpareto_close(
      @stats.genpareto_isf(0.3, 0.3, 2.0),
      @stats.genpareto_ppf(0.7, 0.3, 2.0),
    ),
  )
  @test.assert_eq(
    true,
    _genpareto_close(
      @stats.genpareto_ppf(@stats.genpareto_cdf(1.3, -0.2, 1.0), -0.2, 1.0),
      1.3,
    ),
  )
  @test.assert_eq(
    true,
    _genpareto_close(
      @stats.genpareto_isf(@stats.genpareto_sf(0.8, 0.0, 2.0), 0.0, 2.0),
      0.8,
    ),
  )
}

///|
test "genpareto returns support tails outside the support" {
  // 下界外：pdf 0 / logpdf -inf / cdf 0 / logcdf -inf / sf 1 / logsf 0
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_pdf(-1.0, 0.3, 2.0), 0.0),
  )
  @test.assert_eq(true, @stats.genpareto_logpdf(-1.0, 0.3, 2.0).is_inf())
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_cdf(-1.0, 0.3, 2.0), 0.0),
  )
  @test.assert_eq(true, @stats.genpareto_logcdf(-1.0, 0.3, 2.0).is_inf())
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_sf(-1.0, 0.3, 2.0), 1.0),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_logsf(-1.0, 0.3, 2.0), 0.0),
  )
  // xi < 0 的上界外：pdf 0 / logpdf -inf / cdf 1 / logcdf 0 / sf 0 / logsf -inf
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_pdf(6.0, -0.2, 1.0), 0.0),
  )
  @test.assert_eq(true, @stats.genpareto_logpdf(6.0, -0.2, 1.0).is_inf())
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_cdf(6.0, -0.2, 1.0), 1.0),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_logcdf(6.0, -0.2, 1.0), 0.0),
  )
  @test.assert_eq(
    true,
    _genpareto_close(@stats.genpareto_sf(6.0, -0.2, 1.0), 0.0),
  )
  @test.assert_eq(true, @stats.genpareto_logsf(6.0, -0.2, 1.0).is_inf())
}

///|
test "genpareto functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.genpareto_pdf(1.0, 0.3, 0.0) |> ignore },
    fn() raise { @stats.genpareto_logpdf(1.0, 0.3, -1.0) |> ignore },
    fn() raise { @stats.genpareto_cdf(1.0, 0.3, 0.0) |> ignore },
    fn() raise { @stats.genpareto_logcdf(1.0, 0.3, -2.0) |> ignore },
    fn() raise { @stats.genpareto_sf(1.0, 0.3, 0.0) |> ignore },
    fn() raise { @stats.genpareto_logsf(1.0, 0.3, 0.0) |> ignore },
    fn() raise { @stats.genpareto_ppf(0.5, 0.3, -3.0) |> ignore },
    fn() raise { @stats.genpareto_isf(0.5, 0.3, -4.0) |> ignore },
    fn() raise { @stats.genpareto_ppf(-0.1, 0.3, 2.0) |> ignore },
    fn() raise { @stats.genpareto_ppf(1.5, 0.3, 2.0) |> ignore },
    fn() raise { @stats.genpareto_isf(-0.1, 0.3, 2.0) |> ignore },
    fn() raise { @stats.genpareto_isf(1.5, 0.3, 2.0) |> ignore },
    fn() raise { @stats.genpareto_pdf(1.0, 0.0 / 0.0, 2.0) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
