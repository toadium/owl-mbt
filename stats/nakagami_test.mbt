///|
/// Nakagami 分布 Nakagami(m = 2, omega = 3) 的八个入口黄金值回归。
/// 黄金值由 mpmath（40 位十进制）算得；容差 1e-13（绝对值）。

///|
fn _nakagami_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "nakagami pdf and logpdf match golden values" {
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_pdf(0.5, 2.0, 3.0), 0.09405352498784601),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_logpdf(0.5, 2.0, 3.0), -2.363891244002886),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_pdf(1, 2.0, 3.0), 0.4563707724734151),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_logpdf(1, 2.0, 3.0), -0.7844497023230501),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_pdf(1.5, 2.0, 3.0), 0.6693904804452895),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_logpdf(1.5, 2.0, 3.0), -0.40138771133189033),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_pdf(2, 2.0, 3.0), 0.49410454202881093),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_logpdf(2, 2.0, 3.0), -0.7050081606432141),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_pdf(3, 2.0, 3.0), 0.059490052239992604),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_logpdf(3, 2.0, 3.0), -2.8219461696520542),
  )
  // m = 2 > 1/2：x = 0 处密度为 0、对数密度为 -inf；负一侧取同一极限
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_pdf(0.0, 2.0, 3.0), 0.0),
  )
  @test.assert_eq(true, @stats.nakagami_logpdf(0.0, 2.0, 3.0).is_inf())
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_pdf(-1.0, 2.0, 3.0), 0.0),
  )
  @test.assert_eq(true, @stats.nakagami_logpdf(-1.0, 2.0, 3.0).is_inf())
  // m = 1/2 时 x = 0 处 x^0 = 1，密度停在归一化常数 sqrt(2 / (pi omega))
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_pdf(0.0, 0.5, 3.0), 0.46065886596178063),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_logpdf(0.0, 0.5, 3.0), -0.7750974969787823),
  )
}

///|
test "nakagami cdf and logcdf match golden values" {
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_cdf(0.5, 2.0, 3.0), 0.012437987627616914),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_logcdf(0.5, 2.0, 3.0), -4.386999971025414),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_cdf(1, 2.0, 3.0), 0.14430480161234663),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_logcdf(1, 2.0, 3.0), -1.935827538549082),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_cdf(1.5, 2.0, 3.0), 0.4421745996289254),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_logcdf(1.5, 2.0, 3.0), -0.8160504531201045),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_cdf(2, 2.0, 3.0), 0.7452273455163944),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_logcdf(2, 2.0, 3.0), -0.2940659453879868),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_cdf(3, 2.0, 3.0), 0.9826487347633355),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_logcdf(3, 2.0, 3.0), -0.01750356271308095),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_cdf(0.0, 2.0, 3.0), 0.0),
  )
  @test.assert_eq(true, @stats.nakagami_logcdf(0.0, 2.0, 3.0).is_inf())
  @test.assert_eq(
    true,
    _nakagami_close(
      @stats.nakagami_cdf(1.7, 2.0, 3.0) + @stats.nakagami_sf(1.7, 2.0, 3.0),
      1.0,
    ),
  )
  @test.assert_eq(
    true,
    _nakagami_close(
      @stats.nakagami_logcdf(2.2, 2.0, 3.0),
      @math.ln(@stats.nakagami_cdf(2.2, 2.0, 3.0)),
    ),
  )
}

///|
test "nakagami sf and logsf match golden values" {
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_sf(0.5, 2.0, 3.0), 0.9875620123723831),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_logsf(0.5, 2.0, 3.0), -0.012515986839408362),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_sf(1, 2.0, 3.0), 0.8556951983876534),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_logsf(1, 2.0, 3.0), -0.155841042900676),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_sf(1.5, 2.0, 3.0), 0.5578254003710745),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_logsf(1.5, 2.0, 3.0), -0.5837092681258449),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_sf(2, 2.0, 3.0), 0.25477265448360564),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_logsf(2, 2.0, 3.0), -1.3673836825364059),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_sf(3, 2.0, 3.0), 0.01735126523666451),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_logsf(3, 2.0, 3.0), -4.0540898509446865),
  )
  @test.assert_eq(true, _nakagami_close(@stats.nakagami_sf(0.0, 2.0, 3.0), 1.0))
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_logsf(0.0, 2.0, 3.0), 0.0),
  )
  @test.assert_eq(
    true,
    _nakagami_close(
      @stats.nakagami_logsf(1.9, 2.0, 3.0),
      @math.ln(@stats.nakagami_sf(1.9, 2.0, 3.0)),
    ),
  )
}

///|
test "nakagami ppf and isf invert cdf" {
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_ppf(0.1, 2.0, 3.0), 0.8931502743572428),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_isf(0.1, 2.0, 3.0), 2.4154875811730316),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_ppf(0.25, 2.0, 3.0), 1.2007989609723044),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_isf(0.25, 2.0, 3.0), 2.0097143561547606),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_ppf(0.5, 2.0, 3.0), 1.5866696206283748),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_isf(0.5, 2.0, 3.0), 1.5866696206283748),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_ppf(0.75, 2.0, 3.0), 2.0097143561547606),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_isf(0.75, 2.0, 3.0), 1.2007989609723044),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_ppf(0.9, 2.0, 3.0), 2.4154875811730316),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_isf(0.9, 2.0, 3.0), 0.8931502743572428),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_ppf(0.0, 2.0, 3.0), 0.0),
  )
  @test.assert_eq(true, @stats.nakagami_ppf(1.0, 2.0, 3.0).is_inf())
  @test.assert_eq(true, @stats.nakagami_isf(0.0, 2.0, 3.0).is_inf())
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_isf(1.0, 2.0, 3.0), 0.0),
  )
  @test.assert_eq(
    true,
    _nakagami_close(
      @stats.nakagami_isf(0.3, 2.0, 3.0),
      @stats.nakagami_ppf(0.7, 2.0, 3.0),
    ),
  )
  @test.assert_eq(
    true,
    _nakagami_close(
      @stats.nakagami_ppf(@stats.nakagami_cdf(1.4, 2.0, 3.0), 2.0, 3.0),
      1.4,
    ),
  )
  @test.assert_eq(
    true,
    _nakagami_close(
      @stats.nakagami_isf(@stats.nakagami_sf(2.4, 2.0, 3.0), 2.0, 3.0),
      2.4,
    ),
  )
}

///|
test "nakagami agrees with maxwell on m = 3/2" {
  // Maxwell(sigma) 即 Nakagami(3/2, 3 sigma^2)，四个尾量应逐位同源
  @test.assert_eq(
    true,
    _nakagami_close(
      @stats.nakagami_cdf(0.5, 1.5, 12.0),
      @stats.maxwell_cdf(0.5, 2.0),
    ),
  )
  @test.assert_eq(
    true,
    _nakagami_close(
      @stats.nakagami_sf(0.5, 1.5, 12.0),
      @stats.maxwell_sf(0.5, 2.0),
    ),
  )
  @test.assert_eq(
    true,
    _nakagami_close(
      @stats.nakagami_cdf(1, 1.5, 12.0),
      @stats.maxwell_cdf(1, 2.0),
    ),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_sf(1, 1.5, 12.0), @stats.maxwell_sf(1, 2.0)),
  )
  @test.assert_eq(
    true,
    _nakagami_close(
      @stats.nakagami_cdf(1.5, 1.5, 12.0),
      @stats.maxwell_cdf(1.5, 2.0),
    ),
  )
  @test.assert_eq(
    true,
    _nakagami_close(
      @stats.nakagami_sf(1.5, 1.5, 12.0),
      @stats.maxwell_sf(1.5, 2.0),
    ),
  )
  @test.assert_eq(
    true,
    _nakagami_close(
      @stats.nakagami_cdf(2, 1.5, 12.0),
      @stats.maxwell_cdf(2, 2.0),
    ),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_sf(2, 1.5, 12.0), @stats.maxwell_sf(2, 2.0)),
  )
  @test.assert_eq(
    true,
    _nakagami_close(
      @stats.nakagami_cdf(3, 1.5, 12.0),
      @stats.maxwell_cdf(3, 2.0),
    ),
  )
  @test.assert_eq(
    true,
    _nakagami_close(@stats.nakagami_sf(3, 1.5, 12.0), @stats.maxwell_sf(3, 2.0)),
  )
  @test.assert_eq(
    true,
    _nakagami_close(
      @stats.nakagami_logcdf(2.5, 1.5, 12.0),
      @stats.maxwell_logcdf(2.5, 2.0),
    ),
  )
  @test.assert_eq(
    true,
    _nakagami_close(
      @stats.nakagami_logsf(2.5, 1.5, 12.0),
      @stats.maxwell_logsf(2.5, 2.0),
    ),
  )
  @test.assert_eq(
    true,
    _nakagami_close(
      @stats.nakagami_ppf(0.6, 1.5, 12.0),
      @stats.maxwell_ppf(0.6, 2.0),
    ),
  )
}

///|
test "nakagami functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.nakagami_pdf(1.0, 0.4, 3.0) |> ignore },
    fn() raise { @stats.nakagami_logpdf(1.0, 2.0, 0.0) |> ignore },
    fn() raise { @stats.nakagami_cdf(1.0, 0.0, 3.0) |> ignore },
    fn() raise { @stats.nakagami_logcdf(1.0, 2.0, -1.0) |> ignore },
    fn() raise { @stats.nakagami_sf(1.0, -1.0, 3.0) |> ignore },
    fn() raise { @stats.nakagami_logsf(1.0, 2.0, 0.0) |> ignore },
    fn() raise { @stats.nakagami_ppf(0.5, 0.1, 3.0) |> ignore },
    fn() raise { @stats.nakagami_isf(0.5, 2.0, -2.0) |> ignore },
    fn() raise { @stats.nakagami_ppf(-0.1, 2.0, 3.0) |> ignore },
    fn() raise { @stats.nakagami_ppf(1.5, 2.0, 3.0) |> ignore },
    fn() raise { @stats.nakagami_isf(-0.1, 2.0, 3.0) |> ignore },
    fn() raise { @stats.nakagami_isf(1.5, 2.0, 3.0) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
