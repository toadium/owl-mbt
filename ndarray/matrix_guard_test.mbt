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

///|
test "of_rows and of_cols require 1-D rows of equal length" {
  let r0 = @ndarray.of_array([1.0, 2.0], [2])
  let r1 = @ndarray.of_array([3.0, 4.0], [2])
  let m = @ndarray.of_rows([r0, r1])
  @test.assert_eq([2, 2], m.shape)
  @test.assert_eq(1.0, m.data[0])
  @test.assert_eq(4.0, m.data[3])
  let c0 = @ndarray.of_array([1.0, 2.0], [2])
  let c1 = @ndarray.of_array([3.0, 4.0], [2])
  let mc = @ndarray.of_cols([c0, c1])
  @test.assert_eq([2, 2], mc.shape)
  @test.assert_eq(1.0, mc.data[0])
  @test.assert_eq(2.0, mc.data[2])
  // Empty selections are legal.
  @test.assert_eq([0, 0], @ndarray.of_rows([]).shape)
  @test.assert_eq([0, 0], @ndarray.of_cols([]).shape)
  // Ragged rows used to read past the shorter buffer (panic).
  let short = @ndarray.of_array([3.0], [1])
  @test.assert_eq(
    true,
    _mg_raises(fn() raise { @ndarray.of_rows([r0, short]) |> ignore }),
  )
  @test.assert_eq(
    true,
    _mg_raises(fn() raise { @ndarray.of_cols([c0, short]) |> ignore }),
  )
  // A 2-D "row" used to be reinterpreted with its row count as the width.
  let matrix_row = @ndarray.of_array([1.0, 2.0], [2, 1])
  @test.assert_eq(
    true,
    _mg_raises(fn() raise { @ndarray.of_rows([r0, matrix_row]) |> ignore }),
  )
  @test.assert_eq(
    true,
    _mg_raises(fn() raise { @ndarray.of_cols([c0, matrix_row]) |> ignore }),
  )
  // The very first element is checked too (a lone 2-D element must not pass).
  @test.assert_eq(
    true,
    _mg_raises(fn() raise { @ndarray.of_rows([matrix_row]) |> ignore }),
  )
  @test.assert_eq(
    true,
    _mg_raises(fn() raise { @ndarray.of_cols([matrix_row]) |> ignore }),
  )
}

///|
/// `to_rows` / `to_cols` used to read `shape[1]` unguarded: a 1-D input
/// aborted the process and a 3-D input was silently flattened. They also never
/// had an empty-input case. Round-tripping with `of_rows` / `of_cols` is the
/// invariant worth pinning.
test "to_rows/to_cols: rank guard, empty shapes and round trip" {
  let v = @ndarray.of_array([1.0, 2.0, 3.0], [3])
  let t3 = @ndarray.zeros([2, 2, 2])
  for bad in [v, t3] {
    @test.assert_eq(
      true,
      _mg_raises(fn() raise { @ndarray.to_rows(bad) |> ignore }),
    )
    @test.assert_eq(
      true,
      _mg_raises(fn() raise { @ndarray.to_cols(bad) |> ignore }),
    )
  }
  let m = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [2, 3])
  let back_r = @ndarray.of_rows(@ndarray.to_rows(m))
  let back_c = @ndarray.of_cols(@ndarray.to_cols(m))
  @test.assert_eq([2, 3], back_r.shape)
  @test.assert_eq([2, 3], back_c.shape)
  for i in 0..<6 {
    @test.assert_eq(m.data[i], back_r.data[i])
    @test.assert_eq(m.data[i], back_c.data[i])
  }
  let empty = @ndarray.zeros([0, 0])
  @test.assert_eq(0, @ndarray.to_rows(empty).length())
  @test.assert_eq(0, @ndarray.to_cols(empty).length())
  let no_rows = @ndarray.zeros([0, 3])
  @test.assert_eq(0, @ndarray.to_rows(no_rows).length())
  @test.assert_eq(3, @ndarray.to_cols(no_rows).length())
  @test.assert_eq(0, @ndarray.to_cols(no_rows)[0].data.length())
  let no_cols = @ndarray.zeros([3, 0])
  @test.assert_eq(3, @ndarray.to_rows(no_cols).length())
  @test.assert_eq(0, @ndarray.to_rows(no_cols)[2].data.length())
  @test.assert_eq(0, @ndarray.to_cols(no_cols).length())
}
