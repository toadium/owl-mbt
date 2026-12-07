///|
/// `copy_row_to` / `copy_col_to` read `mat.shape[1]` without checking the rank,
/// so a 1-D `mat` aborted the process; a 2-D `vec` whose `numel` happened to
/// match slipped past the length check and was copied as if flat. Both are
/// rejected now, while the valid 2-D path keeps its behaviour.
test "copy_row_to/copy_col_to: rank guards" {
  let v = @ndarray.of_array([1.0, 2.0, 3.0], [3])
  let m = @ndarray.zeros([3, 3])
  let m3 = @ndarray.zeros([3, 3, 3])
  for bad in [v, m3] {
    try @ndarray.copy_row_to(v, bad, 0) catch {
      @core.OwlError::InvalidArgument(_) =>
        inspect("copy_row_to rejected mat", content="copy_row_to rejected mat")
      _ => fail("copy_row_to: expected InvalidArgument")
    } noraise {
      _ => fail("copy_row_to: expected raise")
    }
    try @ndarray.copy_col_to(v, bad, 0) catch {
      @core.OwlError::InvalidArgument(_) =>
        inspect("copy_col_to rejected mat", content="copy_col_to rejected mat")
      _ => fail("copy_col_to: expected InvalidArgument")
    } noraise {
      _ => fail("copy_col_to: expected raise")
    }
  }
  let v2 = @ndarray.of_array([1.0, 2.0, 3.0], [1, 3])
  try @ndarray.copy_row_to(v2, m, 0) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect("copy_row_to rejected vec", content="copy_row_to rejected vec")
    _ => fail("copy_row_to: expected InvalidArgument for 2-D vec")
  } noraise {
    _ => fail("copy_row_to: expected raise for 2-D vec")
  }
  try @ndarray.copy_col_to(v2, m, 0) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect("copy_col_to rejected vec", content="copy_col_to rejected vec")
    _ => fail("copy_col_to: expected InvalidArgument for 2-D vec")
  } noraise {
    _ => fail("copy_col_to: expected raise for 2-D vec")
  }
  let row = @ndarray.of_array([9.0, 8.0, 7.0], [3])
  @ndarray.copy_row_to(row, m, 1)
  @test.assert_eq(8.0, m.data[4])
  @ndarray.copy_col_to(row, m, 2)
  @test.assert_eq(9.0, m.data[2])
  @test.assert_eq(8.0, m.data[5])
}
