///|
/// 0.3.31 regression suite (ndarray part): softmax's scalar contract and the
/// `split` axis normalisation.
///
/// `softmax(scalar)` used to raise from the axis normalizer while
/// `log_sum_exp(scalar)` worked; `split` rejected negative axes although
/// `concatenate` accepted them, so a negative-axis concat could not be undone.
test "softmax of a rank-0 array is 1.0" {
  let s = @ndarray.create([], 2.0)
  let y = @ndarray.softmax(s)
  @test.assert_eq(0, y.shape.length())
  @test.assert_eq(1, y.data.length())
  @test.assert_eq(1.0, y.data[0])
  // A single element normalizes to 1 whatever its sign.
  let n = @ndarray.create([], -3.5)
  @test.assert_eq(1.0, @ndarray.softmax(n).data[0])
}

///|
test "split accepts negative axes and round-trips concatenate" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [2, 3])
  let parts = @ndarray.split(x, [1, 2], axis=-1)
  @test.assert_eq(2, parts.length())
  @test.assert_eq(2, parts[0].shape.length())
  @test.assert_eq(1, parts[0].shape[1])
  @test.assert_eq(2, parts[1].shape[1])
  @test.assert_eq(1.0, @ndarray.get(parts[0], [0, 0]))
  @test.assert_eq(6.0, @ndarray.get(parts[1], [1, 1]))
  // axis=-2 splits the leading dimension.
  let rows = @ndarray.split(x, [1, 1], axis=-2)
  @test.assert_eq(1, rows[0].shape[0])
  @test.assert_eq(3, rows[0].shape[1])
  // Round trip through concatenate with the same negative axis.
  let back = @ndarray.concatenate([parts[0], parts[1]], axis=-1)
  @test.assert_eq(true, @ndarray.equal(back, x))
  // Out of range still raises.
  try ignore(@ndarray.split(x, [3], axis=2)) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect("split rejected axis 2", content="split rejected axis 2")
    _ => fail("expected InvalidArgument for split axis 2")
  } noraise {
    _ => fail("expected raise for split axis 2")
  }
  try ignore(@ndarray.split(x, [3], axis=-3)) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect("split rejected axis -3", content="split rejected axis -3")
    _ => fail("expected InvalidArgument for split axis -3")
  } noraise {
    _ => fail("expected raise for split axis -3")
  }
}
