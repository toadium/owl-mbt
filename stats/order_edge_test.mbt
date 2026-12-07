///|
/// Order-statistics edge tests (0.3.11): discordant pairs in `kendall_tau`,
/// `rank` tie strategies, and the empty-input guards of `minmax_i` / `min` / `max`.

///|
fn _so_raises(f : () -> Unit raise) -> Bool {
  try {
    f()
    false
  } catch {
    _ => true
  }
}

///|
test "kendall_tau counts discordant pairs" {
  // Perfectly reversed: 0 concordant, 3 discordant -> tau = -1.
  @test.assert_eq(-1.0, @stats.kendall_tau([1.0, 2.0, 3.0], [3.0, 2.0, 1.0]))
  @test.assert_eq(1.0, @stats.kendall_tau([1.0, 2.0, 3.0], [1.0, 2.0, 3.0]))
  // One discordant pair and two concordant: (2 - 1) / 3.
  @test.assert_eq(
    1.0 / 3.0,
    @stats.kendall_tau([1.0, 2.0, 3.0], [2.0, 1.0, 3.0]),
  )
}

///|
test "kendall_tau rejects short input" {
  @test.assert_eq(
    true,
    _so_raises(fn() raise { @stats.kendall_tau([1.0], [2.0]) |> ignore }),
  )
  @test.assert_eq(
    true,
    _so_raises(fn() raise { @stats.kendall_tau([], []) |> ignore }),
  )
}

///|
test "rank honours tie strategies" {
  let v = [1.0, 1.0, 2.0]
  @test.assert_eq([1.5, 1.5, 3.0], @stats.rank(v))
  @test.assert_eq(
    [1.0, 1.0, 3.0],
    @stats.rank(v, ties_strategy=@stats.TiesStrategy::Min),
  )
  @test.assert_eq(
    [2.0, 2.0, 3.0],
    @stats.rank(v, ties_strategy=@stats.TiesStrategy::Max),
  )
  // No ties: all strategies agree.
  let u = [3.0, 1.0, 2.0]
  @test.assert_eq([3.0, 1.0, 2.0], @stats.rank(u))
  @test.assert_eq(
    [3.0, 1.0, 2.0],
    @stats.rank(u, ties_strategy=@stats.TiesStrategy::Min),
  )
}

///|
test "minmax_i and min/max reject empty arrays" {
  @test.assert_eq(
    true,
    _so_raises(fn() raise { @stats.minmax_i([]) |> ignore }),
  )
  @test.assert_eq(true, _so_raises(fn() raise { @stats.min([]) |> ignore }))
  @test.assert_eq(true, _so_raises(fn() raise { @stats.max([]) |> ignore }))
  @test.assert_eq((1, 2), @stats.minmax_i([5.0, 1.0, 9.0, 3.0]))
  @test.assert_eq(1.0, @stats.min([5.0, 1.0, 9.0]))
  @test.assert_eq(9.0, @stats.max([5.0, 1.0, 9.0]))
}
