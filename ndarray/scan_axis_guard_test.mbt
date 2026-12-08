///|
/// `scani` / `scan` axis contract (0.3.24). Before the guard, `axis = rank`
/// read `x.shape[rank]` (native `PanicError`, process abort) and any negative
/// axis — `-2`, `-7` — silently meant "last dimension" instead of counting from
/// the end.

///|
fn _sa_raises(f : () -> Unit raise) -> Bool {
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
test "scan rejects an axis outside [-rank, rank)" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [2, 3])
  for bad in [2, 5, -3, -9] {
    @test.assert_eq(
      true,
      _sa_raises(fn() raise {
        @ndarray.scan(fn(a, b) { a + b }, x, axis=bad) |> ignore
      }),
    )
    @test.assert_eq(
      true,
      _sa_raises(fn() raise {
        @ndarray.scani(fn(_i, a, b) { a + b }, x, axis=bad) |> ignore
      }),
    )
  }
  // A 1-D array has exactly one valid axis index, 0 (or -1).
  let v = @ndarray.of_array([1.0, 2.0], [2])
  @test.assert_eq(
    true,
    _sa_raises(fn() raise {
      @ndarray.scan(fn(a, b) { a + b }, v, axis=1) |> ignore
    }),
  )
  @test.assert_eq(
    true,
    _sa_raises(fn() raise {
      @ndarray.scan(fn(a, b) { a + b }, v, axis=-2) |> ignore
    }),
  )
}

///|
test "scan maps a negative axis from the end" {
  let m = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [2, 3])
  // -2 is axis 0: columns accumulate down the rows.
  let a0 = @ndarray.scan(fn(a, b) { a + b }, m, axis=0)
  let an2 = @ndarray.scan(fn(a, b) { a + b }, m, axis=-2)
  // -1 is axis 1: rows accumulate to the right.
  let a1 = @ndarray.scan(fn(a, b) { a + b }, m, axis=1)
  let an1 = @ndarray.scan(fn(a, b) { a + b }, m, axis=-1)
  let dflt = @ndarray.scan(fn(a, b) { a + b }, m)
  for i in 0..<6 {
    @test.assert_eq(a0.data[i], an2.data[i])
    @test.assert_eq(a1.data[i], an1.data[i])
    @test.assert_eq(a1.data[i], dflt.data[i])
  }
  // Explicit values, so a broken lane order cannot hide behind the aliases.
  let want0 = [1.0, 2.0, 3.0, 5.0, 7.0, 9.0]
  let want1 = [1.0, 3.0, 6.0, 4.0, 9.0, 15.0]
  for i in 0..<6 {
    @test.assert_eq(want0[i], a0.data[i])
    @test.assert_eq(want1[i], a1.data[i])
  }
}

///|
test "scan handles zero-length axes and rank-0 input" {
  // An empty axis is not an error: every lane is empty, the shape is kept.
  let empty = @ndarray.zeros([0, 3])
  let s = @ndarray.scan(fn(a, b) { a + b }, empty, axis=0)
  @test.assert_eq([0, 3], s.shape)
  @test.assert_eq(0, s.data.length())
  // Rank-0 arrays carry no axis; the single element is returned untouched.
  let scalar = @ndarray.of_array([2.5], [])
  let ss = @ndarray.scani(fn(_i, a, b) { a + b }, scalar)
  @test.assert_eq([], ss.shape)
  @test.assert_eq(1, ss.data.length())
  @test.assert_eq(2.5, ss.data[0])
}
