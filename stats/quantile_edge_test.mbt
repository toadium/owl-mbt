///|
/// Quantile argument guards (0.3.12): `p` outside [0, 1] and empty input must
/// raise `InvalidArgument` instead of producing `y[-1]` / out-of-range reads.

///|
fn _sq_raises(f : () -> Unit raise) -> Bool {
  try {
    f()
    false
  } catch {
    _ => true
  }
}

///|
test "quantile rejects probabilities outside [0, 1]" {
  let q = @stats.quantile([1.0, 2.0, 3.0])
  @test.assert_eq(true, _sq_raises(fn() raise { q(-0.1) |> ignore }))
  @test.assert_eq(true, _sq_raises(fn() raise { q(1.5) |> ignore }))
  @test.assert_eq(1.0, q(0.0))
  @test.assert_eq(3.0, q(1.0))
  @test.assert_eq(2.0, q(0.5))
}

///|
test "quantile rejects an empty array" {
  let q = @stats.quantile([])
  @test.assert_eq(true, _sq_raises(fn() raise { q(0.5) |> ignore }))
  // percentile / median go through the same closure.
  @test.assert_eq(
    true,
    _sq_raises(fn() raise { @stats.percentile([], 50.0) |> ignore }),
  )
  @test.assert_eq(true, _sq_raises(fn() raise { @stats.median([]) |> ignore }))
}
