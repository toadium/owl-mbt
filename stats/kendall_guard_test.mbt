///|
/// `kendall_tau` pairs the samples by position: the pair count came from
/// `x0.length()` and `x1` was indexed unguarded. A shorter `x1` read past its
/// end (native `PanicError`), a longer one had its tail silently ignored and the
/// result was a τ over a truncated sample.

///|
fn _kt_raises(f : () -> Unit raise) -> Bool {
  try {
    f()
    false
  } catch {
    _ => true
  } noraise {
    _ => false
  }
}

///|
test "kendall_tau rejects unequal sample lengths" {
  @test.assert_eq(
    true,
    _kt_raises(fn() raise {
      @stats.kendall_tau([1.0, 2.0, 3.0], [1.0]) |> ignore
    }),
  )
  @test.assert_eq(
    true,
    _kt_raises(fn() raise {
      @stats.kendall_tau([1.0], [1.0, 2.0, 3.0]) |> ignore
    }),
  )
  @test.assert_eq(
    true,
    _kt_raises(fn() raise {
      @stats.kendall_tau([1.0, 2.0, 3.0], [1.0, 2.0, 3.0, 4.0]) |> ignore
    }),
  )
  // Zero-length pairs keep failing on the "at least 2 elements" rule.
  @test.assert_eq(
    true,
    _kt_raises(fn() raise { @stats.kendall_tau([], []) |> ignore }),
  )
}

///|
test "kendall_tau is unchanged on equal-length samples" {
  // Perfect concordance over 4 points: 6 concordant pairs, 0 discordant.
  @test.assert_eq(
    1.0,
    @stats.kendall_tau([1.0, 2.0, 3.0, 4.0], [10.0, 20.0, 30.0, 40.0]),
  )
  // Perfect reversal.
  @test.assert_eq(-1.0, @stats.kendall_tau([1.0, 2.0, 3.0], [3.0, 2.0, 1.0]))
  // A tie in `x1` removes that pair from both counts: 2 of 3 pairs agree.
  @test.assert_eq(
    2.0 / 3.0,
    @stats.kendall_tau([1.0, 2.0, 3.0], [1.0, 1.0, 2.0]),
  )
}
