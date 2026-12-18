///|
/// GEV(mu = 1, sigma = 2, xi = 0.3) 的八个入口黄金值回归。
/// 黄金值由 mpmath（40 位十进制）算得；容差 1e-13（绝对值）。

///|
fn _gev_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "gev pdf and logpdf match golden values" {
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_pdf(-4, 1.0, 2.0, 0.3), 1.5357747304061946e-42),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_logpdf(-4, 1.0, 2.0, 0.3), -96.27953894167186),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_pdf(-1, 1.0, 2.0, 0.3), 0.08794204384395078),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_logpdf(-1, 1.0, 2.0, 0.3), -2.431077274153736),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_pdf(1, 1.0, 2.0, 0.3), 0.18393972058572117),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_logpdf(1, 1.0, 2.0, 0.3), -1.6931471805599454),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_pdf(3, 1.0, 2.0, 0.3), 0.10570430424864885),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_logpdf(3, 1.0, 2.0, 0.3), -2.2471096655665526),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_pdf(6, 1.0, 2.0, 0.3), 0.037893133176297604),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_logpdf(6, 1.0, 2.0, 0.3), -3.272985365992762),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_pdf(10, 1.0, 2.0, 0.3), 0.011636939898945469),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_logpdf(10, 1.0, 2.0, 0.3), -4.453570766521466),
  )
  // xi > 0 时的下界 mu - sigma / xi = -5.6667：界外密度与对数密度都取 0 / -inf
  @test.assert_eq(true, _gev_close(@stats.gev_pdf(-6.0, 1.0, 2.0, 0.3), 0.0))
  @test.assert_eq(true, @stats.gev_logpdf(-6.0, 1.0, 2.0, 0.3).is_inf())
}

///|
test "gev cdf and logcdf match golden values" {
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_cdf(-4, 1.0, 2.0, 0.3), 7.558417620060111e-45),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_logcdf(-4, 1.0, 2.0, 0.3), -101.59366732596477),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_cdf(-1, 1.0, 2.0, 0.3), 0.03749598129075432),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_logcdf(-1, 1.0, 2.0, 0.3), -3.283521517328298),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_cdf(1, 1.0, 2.0, 0.3), 0.36787944117144233),
  )
  @test.assert_eq(true, _gev_close(@stats.gev_logcdf(1, 1.0, 2.0, 0.3), -1.0))
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_cdf(3, 1.0, 2.0, 0.3), 0.6589875266751006),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_logcdf(3, 1.0, 2.0, 0.3), -0.4170506723141461),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_cdf(6, 1.0, 2.0, 0.3), 0.8565552661652627),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_logcdf(6, 1.0, 2.0, 0.3), -0.15483643771265185),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_cdf(10, 1.0, 2.0, 0.3), 0.9436903705371186),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_logcdf(10, 1.0, 2.0, 0.3), -0.05795716395189435),
  )
  // 下界以下：cdf = 0、logcdf = -inf
  @test.assert_eq(true, _gev_close(@stats.gev_cdf(-6.0, 1.0, 2.0, 0.3), 0.0))
  @test.assert_eq(true, @stats.gev_logcdf(-6.0, 1.0, 2.0, 0.3).is_inf())
  // xi < 0 时上界 mu - sigma / xi = 7.6667：界上 cdf = 1、logcdf = 0
  @test.assert_eq(true, _gev_close(@stats.gev_cdf(8.0, 1.0, 2.0, -0.3), 1.0))
  @test.assert_eq(true, _gev_close(@stats.gev_logcdf(8.0, 1.0, 2.0, -0.3), 0.0))
  @test.assert_eq(
    true,
    _gev_close(
      @stats.gev_cdf(2.5, 1.0, 2.0, 0.3) + @stats.gev_sf(2.5, 1.0, 2.0, 0.3),
      1.0,
    ),
  )
  @test.assert_eq(
    true,
    _gev_close(
      @stats.gev_logcdf(3.5, 1.0, 2.0, 0.3),
      @math.ln(@stats.gev_cdf(3.5, 1.0, 2.0, 0.3)),
    ),
  )
}

///|
test "gev sf and logsf match golden values" {
  @test.assert_eq(true, _gev_close(@stats.gev_sf(-4, 1.0, 2.0, 0.3), 1.0))
  @test.assert_eq(true, _gev_close(@stats.gev_logsf(-4, 1.0, 2.0, 0.3), 0.0))
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_sf(-1, 1.0, 2.0, 0.3), 0.9625040187092456),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_logsf(-1, 1.0, 2.0, 0.3), -0.03821703754658106),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_sf(1, 1.0, 2.0, 0.3), 0.6321205588285577),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_logsf(1, 1.0, 2.0, 0.3), -0.4586751453870819),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_sf(3, 1.0, 2.0, 0.3), 0.3410124733248993),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_logsf(3, 1.0, 2.0, 0.3), -1.0758362237022094),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_sf(6, 1.0, 2.0, 0.3), 0.14344473383473727),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_logsf(6, 1.0, 2.0, 0.3), -1.9418054480356115),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_sf(10, 1.0, 2.0, 0.3), 0.056309629462881435),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_logsf(10, 1.0, 2.0, 0.3), -2.876889720044818),
  )
  @test.assert_eq(true, _gev_close(@stats.gev_sf(-6.0, 1.0, 2.0, 0.3), 1.0))
  @test.assert_eq(true, _gev_close(@stats.gev_logsf(-6.0, 1.0, 2.0, 0.3), 0.0))
  @test.assert_eq(true, _gev_close(@stats.gev_sf(8.0, 1.0, 2.0, -0.3), 0.0))
  @test.assert_eq(true, @stats.gev_logsf(8.0, 1.0, 2.0, -0.3).is_inf())
  @test.assert_eq(
    true,
    _gev_close(
      @stats.gev_logsf(4.1, 1.0, 2.0, 0.3),
      @math.ln(@stats.gev_sf(4.1, 1.0, 2.0, 0.3)),
    ),
  )
}

///|
test "gev ppf and isf invert cdf" {
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_ppf(0.1, 1.0, 2.0, 0.3), -0.47575026981833235),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_isf(0.1, 1.0, 2.0, 0.3), 7.428329471879513),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_ppf(0.25, 1.0, 2.0, 0.3), 0.3777181216221191),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_isf(0.25, 1.0, 2.0, 0.3), 4.021350536788079),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_ppf(0.5, 1.0, 2.0, 0.3), 1.7748438975420666),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_isf(0.5, 1.0, 2.0, 0.3), 1.7748438975420666),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_ppf(0.75, 1.0, 2.0, 0.3), 4.021350536788079),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_isf(0.75, 1.0, 2.0, 0.3), 0.3777181216221191),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_ppf(0.9, 1.0, 2.0, 0.3), 7.428329471879513),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_isf(0.9, 1.0, 2.0, 0.3), -0.47575026981833235),
  )
  @test.assert_eq(
    true,
    _gev_close(
      @stats.gev_isf(0.3, 1.0, 2.0, 0.3),
      @stats.gev_ppf(0.7, 1.0, 2.0, 0.3),
    ),
  )
  @test.assert_eq(
    true,
    _gev_close(
      @stats.gev_ppf(@stats.gev_cdf(2.2, 1.0, 2.0, 0.3), 1.0, 2.0, 0.3),
      2.2,
    ),
  )
  @test.assert_eq(
    true,
    _gev_close(
      @stats.gev_isf(@stats.gev_sf(5.5, 1.0, 2.0, 0.3), 1.0, 2.0, 0.3),
      5.5,
    ),
  )
}

///|
test "gev degenerates to gumbel at xi = 0" {
  // xi = 0 时 GEV(mu, sigma, 0) 就是 Gumbel(mu, sigma)
  @test.assert_eq(
    true,
    _gev_close(
      @stats.gev_cdf(-2, 1.0, 2.0, 0.0),
      @stats.gumbel_cdf(-2, 1.0, 2.0),
    ),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_sf(-2, 1.0, 2.0, 0.0), @stats.gumbel_sf(-2, 1.0, 2.0)),
  )
  @test.assert_eq(
    true,
    _gev_close(
      @stats.gev_pdf(-2, 1.0, 2.0, 0.0),
      @stats.gumbel_pdf(-2, 1.0, 2.0),
    ),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_cdf(0, 1.0, 2.0, 0.0), @stats.gumbel_cdf(0, 1.0, 2.0)),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_sf(0, 1.0, 2.0, 0.0), @stats.gumbel_sf(0, 1.0, 2.0)),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_pdf(0, 1.0, 2.0, 0.0), @stats.gumbel_pdf(0, 1.0, 2.0)),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_cdf(1, 1.0, 2.0, 0.0), @stats.gumbel_cdf(1, 1.0, 2.0)),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_sf(1, 1.0, 2.0, 0.0), @stats.gumbel_sf(1, 1.0, 2.0)),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_pdf(1, 1.0, 2.0, 0.0), @stats.gumbel_pdf(1, 1.0, 2.0)),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_cdf(3, 1.0, 2.0, 0.0), @stats.gumbel_cdf(3, 1.0, 2.0)),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_sf(3, 1.0, 2.0, 0.0), @stats.gumbel_sf(3, 1.0, 2.0)),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_pdf(3, 1.0, 2.0, 0.0), @stats.gumbel_pdf(3, 1.0, 2.0)),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_cdf(7, 1.0, 2.0, 0.0), @stats.gumbel_cdf(7, 1.0, 2.0)),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_sf(7, 1.0, 2.0, 0.0), @stats.gumbel_sf(7, 1.0, 2.0)),
  )
  @test.assert_eq(
    true,
    _gev_close(@stats.gev_pdf(7, 1.0, 2.0, 0.0), @stats.gumbel_pdf(7, 1.0, 2.0)),
  )
  @test.assert_eq(
    true,
    _gev_close(
      @stats.gev_ppf(0.4, 1.0, 2.0, 0.0),
      @stats.gumbel_ppf(0.4, 1.0, 2.0),
    ),
  )
  @test.assert_eq(
    true,
    _gev_close(
      @stats.gev_isf(0.4, 1.0, 2.0, 0.0),
      @stats.gumbel_isf(0.4, 1.0, 2.0),
    ),
  )
}

///|
test "gev functions reject bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { @stats.gev_pdf(1.0, 1.0, 0.0, 0.3) |> ignore },
    fn() raise { @stats.gev_logpdf(1.0, 1.0, -1.0, 0.3) |> ignore },
    fn() raise { @stats.gev_cdf(1.0, 1.0, 0.0, -0.3) |> ignore },
    fn() raise { @stats.gev_logcdf(1.0, 1.0, -2.0, 0.0) |> ignore },
    fn() raise { @stats.gev_sf(1.0, 1.0, 0.0, 0.3) |> ignore },
    fn() raise { @stats.gev_logsf(1.0, 1.0, 0.0, 0.3) |> ignore },
    fn() raise { @stats.gev_pdf(1.0, 1.0, 2.0, 0.0 / 0.0) |> ignore },
    fn() raise { @stats.gev_cdf(1.0, 1.0, 2.0, 0.0 / 0.0) |> ignore },
    fn() raise { @stats.gev_ppf(0.5, 1.0, -3.0, 0.3) |> ignore },
    fn() raise { @stats.gev_isf(0.5, 1.0, 2.0, 0.0 / 0.0) |> ignore },
    fn() raise { @stats.gev_ppf(-0.1, 1.0, 2.0, 0.3) |> ignore },
    fn() raise { @stats.gev_ppf(1.5, 1.0, 2.0, 0.3) |> ignore },
    fn() raise { @stats.gev_isf(-0.1, 1.0, 2.0, 0.3) |> ignore },
    fn() raise { @stats.gev_isf(1.5, 1.0, 2.0, 0.3) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    @test.assert_eq(true, raised)
  }
}
