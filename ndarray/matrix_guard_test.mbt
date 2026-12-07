///|
fn _mg_raises(f : () -> Unit raise) -> Bool {
  try {
    f()
    false
  } catch {
    _ => true
  }
}

///|
test "row and rows reject out-of-range indices instead of reading past the buffer" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [2, 3])
  // Positive controls.
  let r0 = @ndarray.row(a, 0)
  @test.assert_eq([3], r0.shape)
  @test.assert_eq(1.0, r0.data[0])
  @test.assert_eq(3.0, r0.data[2])
  let r1 = @ndarray.row(a, 1)
  @test.assert_eq(4.0, r1.data[0])
  @test.assert_eq(6.0, r1.data[2])
  @test.assert_eq([2, 3], @ndarray.rows(a, [0, 1]).shape)
  // Negative and past-the-end indices used to index the buffer unchecked.
  @test.assert_eq(
    true,
    _mg_raises(fn() raise { @ndarray.row(a, -1) |> ignore }),
  )
  @test.assert_eq(true, _mg_raises(fn() raise { @ndarray.row(a, 2) |> ignore }))
  @test.assert_eq(
    true,
    _mg_raises(fn() raise { @ndarray.rows(a, [0, 2]) |> ignore }),
  )
  @test.assert_eq(
    true,
    _mg_raises(fn() raise { @ndarray.rows(a, [-1]) |> ignore }),
  )
  // Empty selection is legal and keeps the column width.
  @test.assert_eq([0, 3], @ndarray.rows(a, []).shape)
}

///|
test "row and rows reject non-2D input" {
  let v = @ndarray.of_array([1.0, 2.0], [2])
  let cube = @ndarray.zeros([2, 2, 2])
  @test.assert_eq(true, _mg_raises(fn() raise { @ndarray.row(v, 0) |> ignore }))
  @test.assert_eq(
    true,
    _mg_raises(fn() raise { @ndarray.rows(cube, [0]) |> ignore }),
  )
}

///|
test "diag and trace reject non-2D input" {
  let v = @ndarray.of_array([1.0, 2.0], [2])
  let cube = @ndarray.zeros([2, 2, 2])
  @test.assert_eq(true, _mg_raises(fn() raise { @ndarray.diag(v) |> ignore }))
  @test.assert_eq(true, _mg_raises(fn() raise { @ndarray.trace(v) |> ignore }))
  @test.assert_eq(
    true,
    _mg_raises(fn() raise { @ndarray.trace(cube) |> ignore }),
  )
  // Positive controls: 2-D diagonal / trace unchanged.
  let m = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2])
  @test.assert_eq(1.0, @ndarray.diag(m).data[0])
  @test.assert_eq(4.0, @ndarray.diag(m).data[1])
  @test.assert_eq(5.0, @ndarray.trace(m))
  @test.assert_eq(
    6.0,
    @ndarray.trace(@ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [2, 3])),
  )
}
