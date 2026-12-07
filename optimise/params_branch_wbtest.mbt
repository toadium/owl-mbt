///|
/// White-box optimiser branches (0.3.13): momentum state update, the
/// `Stopping::Const` early break, and both ends of `Clipping::Value`.
/// `Params` fields other than `epochs` / `learning_rate` have no public
/// setters, so these branches are only reachable from inside the package.

///|
fn _ob_params(
  momentum : Momentum,
  clipping : Clipping,
  stopping : Stopping,
) -> Params {
  {
    epochs: 3.0,
    batch: Batch::Full,
    gradient: GradientMethod::GD,
    learning_rate: LearningRate::Const(0.1),
    regularisation: Regularisation::None,
    momentum,
    clipping,
    stopping,
    verbosity: false,
  }
}

///|
test "momentum carries the previous update" {
  let p = _ob_params(
    Momentum::Standard(0.9),
    Clipping::Value(-0.5, 0.5),
    Stopping::None,
  )
  let (state, x) = minimise_fun(
    p,
    v => @algodiff.sqr(v),
    @algodiff.pack_flt(2.0),
  )
  // The step is clipped to +-0.5, so it must move down but cannot overshoot far.
  let xv = @algodiff.unpack_flt(x)
  @test.assert_eq(true, xv < 2.0)
  @test.assert_eq(true, xv > 0.0)
  @test.assert_eq(true, @algodiff.unpack_flt(state.us[0][0]) != 0.0)
}

///|
test "Stopping::Const breaks out of the loop" {
  let p = _ob_params(Momentum::None, Clipping::None, Stopping::Const(1.0e9))
  let (state, _) = minimise_fun(
    p,
    v => @algodiff.sqr(v),
    @algodiff.pack_flt(2.0),
  )
  @test.assert_eq(true, state.stop)
  // Stopped on the first pass, before any parameter update was recorded.
  @test.assert_eq(0, state.current_batch)
}

///|
test "Clipping::Value clamps both ends and leaves the middle alone" {
  let lo = run_clipping(Clipping::Value(0.0, 1.0), @algodiff.pack_flt(-2.0))
  @test.assert_eq(0.0, @algodiff.unpack_flt(lo))
  let hi = run_clipping(Clipping::Value(0.0, 1.0), @algodiff.pack_flt(3.0))
  @test.assert_eq(1.0, @algodiff.unpack_flt(hi))
  let mid = run_clipping(Clipping::Value(0.0, 1.0), @algodiff.pack_flt(0.5))
  @test.assert_eq(0.5, @algodiff.unpack_flt(mid))
}

///|
test "Clipping::L2norm rescales oversized gradients" {
  let g = @algodiff.pack_flt(10.0)
  let clipped = run_clipping(Clipping::L2norm(1.0), g)
  @test.assert_eq(true, (@algodiff.unpack_flt(clipped) - 1.0).abs() < 1.0e-12)
  // A gradient already inside the ball is unchanged.
  let small = run_clipping(Clipping::L2norm(1.0), @algodiff.pack_flt(0.5))
  @test.assert_eq(0.5, @algodiff.unpack_flt(small))
}
