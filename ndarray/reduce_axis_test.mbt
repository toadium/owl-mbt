///|
/// Regression tests for the 0.3.29 reduction axis contract: `None` means
/// "reduce the whole array", `Some(a)` is normalized and bounds checked so a
/// negative axis selects a real dimension instead of silently collapsing to
/// a full reduction.
test "reduce axis: None reduces the whole array, Some(-1) reduces the last axis" {
  let a = @ndarray.of_arrays([[1.0, 2.0, 3.0], [4.0, 5.0, 6.0]])
  // Default is a whole-array reduction with shape [1].
  let all = @ndarray.sum(a)
  @test.assert_eq(1, all.shape.length())
  @test.assert_eq(21.0, @ndarray.get(all, [0]))
  // Some(-1) is the last axis: row sums, shape [2, 1] with keep_dims.
  let rows = @ndarray.sum(a, axis=Some(-1))
  @test.assert_eq(2, rows.shape.length())
  @test.assert_eq(2, rows.shape[0].to_int())
  @test.assert_eq(1, rows.shape[1].to_int())
  @test.assert_eq(6.0, @ndarray.get(rows, [0, 0]))
  @test.assert_eq(15.0, @ndarray.get(rows, [1, 0]))
  // Some(-2) is the first axis: column sums, shape [3] without keep_dims.
  let cols = @ndarray.sum(a, axis=Some(-2), keep_dims=false)
  @test.assert_eq(1, cols.shape.length())
  @test.assert_eq(3, cols.shape[0].to_int())
  @test.assert_eq(5.0, @ndarray.get(cols, [0]))
  @test.assert_eq(7.0, @ndarray.get(cols, [1]))
  @test.assert_eq(9.0, @ndarray.get(cols, [2]))
  // Negative and positive forms must agree element by element.
  let rows_pos = @ndarray.sum(a, axis=Some(1))
  @test.assert_eq(true, @ndarray.equal(rows, rows_pos))
}

///|
test "reduce axis: min/max honour negative axes" {
  let a = @ndarray.of_arrays([[3.0, 1.0, 2.0], [0.0, 5.0, 4.0]])
  let mn = @ndarray.min(a, axis=Some(-1), keep_dims=false)
  @test.assert_eq(1.0, @ndarray.get(mn, [0]))
  @test.assert_eq(0.0, @ndarray.get(mn, [1]))
  let mx = @ndarray.max(a, axis=Some(-1), keep_dims=false)
  @test.assert_eq(3.0, @ndarray.get(mx, [0]))
  @test.assert_eq(5.0, @ndarray.get(mx, [1]))
  let mn0 = @ndarray.min(a, axis=Some(-2), keep_dims=false)
  @test.assert_eq(0.0, @ndarray.get(mn0, [0]))
  @test.assert_eq(1.0, @ndarray.get(mn0, [1]))
  @test.assert_eq(2.0, @ndarray.get(mn0, [2]))
  let mx0 = @ndarray.max(a, axis=Some(-2), keep_dims=false)
  @test.assert_eq(3.0, @ndarray.get(mx0, [0]))
  @test.assert_eq(5.0, @ndarray.get(mx0, [1]))
  @test.assert_eq(4.0, @ndarray.get(mx0, [2]))
  // Whole-array default still works and keeps shape [1].
  let gmax = @ndarray.max(a)
  @test.assert_eq(5.0, @ndarray.get(gmax, [0]))
}

///|
test "reduce axis: negative axis below -rank raises instead of reducing all" {
  let a = @ndarray.of_arrays([[1.0, 2.0], [3.0, 4.0]])
  let ops : Array[() -> Unit raise] = [
    () => ignore(@ndarray.sum(a, axis=Some(-3))),
    () => ignore(@ndarray.min(a, axis=Some(-3))),
    () => ignore(@ndarray.max(a, axis=Some(-3))),
  ]
  for i in 0..<ops.length() {
    try ops[i]() catch {
      @core.OwlError::InvalidArgument(_) =>
        inspect("rejected ${i}", content="rejected ${i}")
      _ => fail("expected InvalidArgument for negative axis ${i}")
    } noraise {
      _ => fail("expected raise for negative axis ${i}")
    }
  }
}

///|
test "axis_index: public normalizer agrees with reduction behaviour" {
  @test.assert_eq(2, @ndarray.axis_index("test", -1, 3))
  @test.assert_eq(0, @ndarray.axis_index("test", -3, 3))
  @test.assert_eq(1, @ndarray.axis_index("test", 1, 3))
  try ignore(@ndarray.axis_index("test", 3, 3)) catch {
    @core.OwlError::InvalidArgument(msg) =>
      @test.assert_eq(true, msg.contains("test"))
    _ => fail("expected InvalidArgument for axis == rank")
  } noraise {
    _ => fail("expected raise for axis == rank")
  }
}
