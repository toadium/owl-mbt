///|
/// Branch arms that the main suites leave untouched (0.3.14): negative slice
/// bounds, descending strides, degenerate scan lanes, and diagonal offsets
/// that fall outside the matrix.

///|
fn _ba_mat() -> @ndarray.Ndarray raise {
  @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [2, 3])
}

///|
test "slice honours negative bounds and descending steps" {
  // A single negative index resolves from the end.
  let row = @ndarray.get_slice([[-1]], _ba_mat())
  @test.assert_eq([1, 3], row.shape)
  @test.assert_eq(4.0, row.data[0])
  // Range with a negative step walks backwards.
  let rev = @ndarray.get_slice([[], [2, 0, -1]], _ba_mat())
  @test.assert_eq([2, 3], rev.shape)
  @test.assert_eq(3.0, rev.data[0])
  @test.assert_eq(2.0, rev.data[1])
  @test.assert_eq(1.0, rev.data[2])
  @test.assert_eq(6.0, rev.data[3])
  // Range without a step picks the direction from the bounds.
  let down = @ndarray.get_slice([[1, 0]], _ba_mat())
  @test.assert_eq([2, 3], down.shape)
  @test.assert_eq(4.0, down.data[0])
  @test.assert_eq(1.0, down.data[3])
}

///|
test "scan on a length-one lane returns a copy" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0], [1, 3])
  let y = @ndarray.scan((a, _b) => a + 1.0, x, axis=0)
  @test.assert_eq(x.shape, y.shape)
  for i in 0..<3 {
    @test.assert_eq(x.data[i], y.data[i])
  }
}

///|
test "diag clamps offsets that fall outside the matrix" {
  let wide = _ba_mat()
  // k beyond the last column: no elements.
  @test.assert_eq(0, @ndarray.diag(wide, k=5).shape[0])
  // Negative offset larger than the row count: no elements.
  @test.assert_eq(0, @ndarray.diag(wide, k=-5).shape[0])
  // Valid offsets on both sides.
  @test.assert_eq(2, @ndarray.diag(wide, k=1).shape[0])
  @test.assert_eq(4.0, @ndarray.diag(wide, k=-1).data[0])
  @test.assert_eq(2.0, @ndarray.diag(wide, k=1).data[0])
}

///|
test "trace works for tall and wide matrices" {
  let tall = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [4, 1])
  @test.assert_eq(1.0, @ndarray.trace(tall))
  let wide = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [1, 4])
  @test.assert_eq(1.0, @ndarray.trace(wide))
}
