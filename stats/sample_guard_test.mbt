///|
/// Sampling / ordering guards (0.3.13): `choose` must reject `n < k`,
/// `cov` must reject unequal lengths, and `argsort` descending must resolve
/// ties to 0 without reordering them.

///|
fn _sg_raises(f : () -> Unit raise) -> Bool {
  try {
    f()
    false
  } catch {
    _ => true
  }
}

///|
test "choose rejects k greater than n" {
  @test.assert_eq(
    true,
    _sg_raises(fn() raise { @stats.choose([1, 2], 3) |> ignore }),
  )
  @test.assert_eq(2, @stats.choose([1, 2], 2).length())
}

///|
test "cov rejects arrays of different lengths" {
  @test.assert_eq(
    true,
    _sg_raises(fn() raise {
      @stats.cov(None, None, [1.0, 2.0], [1.0]) |> ignore
    }),
  )
  let c = @stats.cov(None, None, [1.0, 2.0, 3.0], [2.0, 4.0, 6.0])
  @test.assert_eq(true, (c - 4.0 / 3.0).abs() < 1.0e-12)
}

///|
test "argsort descending handles ties" {
  let x = [1.0, 1.0, 2.0]
  let inc = @stats.argsort(x, inc=false)
  @test.assert_eq(3, inc.length())
  // 2.0 comes first, the tied 1.0s keep their original order.
  @test.assert_eq(2, inc[0])
  @test.assert_eq(0, inc[1])
  @test.assert_eq(1, inc[2])
  let asc = @stats.argsort(x, inc=true)
  @test.assert_eq(2, asc[2])
}
