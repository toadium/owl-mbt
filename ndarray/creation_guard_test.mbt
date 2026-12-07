///|
/// Creation guards added in 0.3.23: `of_array` and `of_arrays` used to trust the
/// caller's data length. A short source read past its end (native `PanicError`,
/// process abort); a longer one silently dropped the tail.

///|
fn _cg_raises(f : () -> Unit raise) -> Bool {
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
test "of_array requires an exact-length source" {
  // Short source: used to index past the end of the array.
  @test.assert_eq(
    true,
    _cg_raises(fn() raise { @ndarray.of_array([1.0, 2.0], [3]) |> ignore }),
  )
  @test.assert_eq(
    true,
    _cg_raises(fn() raise { @ndarray.of_array([1.0], [2, 2]) |> ignore }),
  )
  // Long source: used to drop the tail without a word.
  @test.assert_eq(
    true,
    _cg_raises(fn() raise {
      @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [3]) |> ignore
    }),
  )
  @test.assert_eq(
    true,
    _cg_raises(fn() raise { @ndarray.of_array([1.0], [0, 3]) |> ignore }),
  )
  // Exact length keeps working, including the zero-element shape.
  let a = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [2, 3])
  @test.assert_eq([2, 3], a.shape)
  @test.assert_eq(6, a.data.length())
  @test.assert_eq(1.0, a.data[0])
  @test.assert_eq(6.0, a.data[5])
  let empty = @ndarray.of_array([], [0, 3])
  @test.assert_eq([0, 3], empty.shape)
  @test.assert_eq(0, empty.data.length())
  let vec = @ndarray.of_array([4.0], [1])
  @test.assert_eq([1], vec.shape)
  @test.assert_eq(4.0, vec.data[0])
}

///|
test "of_arrays requires rows of equal length" {
  // Ragged rows: the short one used to be indexed out of bounds.
  @test.assert_eq(
    true,
    _cg_raises(fn() raise { @ndarray.of_arrays([[1.0, 2.0], [3.0]]) |> ignore }),
  )
  @test.assert_eq(
    true,
    _cg_raises(fn() raise {
      @ndarray.of_arrays([[1.0, 2.0], [3.0, 4.0], [5.0]]) |> ignore
    }),
  )
  @test.assert_eq(
    true,
    _cg_raises(fn() raise { @ndarray.of_arrays([[], [1.0]]) |> ignore }),
  )
  // The long one used to lose its tail silently.
  @test.assert_eq(
    true,
    _cg_raises(fn() raise { @ndarray.of_arrays([[1.0], [2.0, 3.0]]) |> ignore }),
  )
  // Non-ragged shapes keep working, including the degenerate ones.
  let m = @ndarray.of_arrays([[1.0, 2.0, 3.0], [4.0, 5.0, 6.0]])
  @test.assert_eq([2, 3], m.shape)
  @test.assert_eq(6, m.data.length())
  for i in 0..<6 {
    @test.assert_eq((i + 1).to_double(), m.data[i])
  }
  let single = @ndarray.of_arrays([[7.0]])
  @test.assert_eq([1, 1], single.shape)
  @test.assert_eq(7.0, single.data[0])
  let none = @ndarray.of_arrays([])
  @test.assert_eq([0, 0], none.shape)
  @test.assert_eq(0, none.data.length())
  let empty_row = @ndarray.of_arrays([[]])
  @test.assert_eq([1, 0], empty_row.shape)
  @test.assert_eq(0, empty_row.data.length())
}
