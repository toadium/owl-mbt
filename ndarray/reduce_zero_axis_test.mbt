///|
/// Reducing along an axis of length zero used to divide by
/// `shape[axis] * slice_size == 0` inside `reduce_params`, which on the native
/// backend is a `STATUS_INTEGER_DIVIDE_BY_ZERO` abort — not a `PanicError` and
/// not catchable. `sum` must instead return an array of zeros shaped like the
/// input with the reduced axis collapsed.
test "reduce: zero-length axis does not divide by zero" {
  let a = @ndarray.zeros([0, 3])
  let s = @ndarray.sum(a, axis=Some(0))
  @test.assert_eq([1, 3], s.shape)
  @test.assert_eq(3, s.data.length())
  @test.assert_eq(0.0, s.data[0])
  @test.assert_eq(0.0, s.data[2])
  let flat = @ndarray.sum(a, axis=Some(0), keep_dims=false)
  @test.assert_eq([3], flat.shape)
  @test.assert_eq(0.0, flat.data[1])
  let s2 = @ndarray.sum(@ndarray.zeros([0, 0]), axis=Some(0))
  @test.assert_eq([1, 0], s2.shape)
  @test.assert_eq(0, s2.data.length())
}

///|
/// A zero-length axis collapses to a zero-length output when the reduction runs
/// over a different axis: `sum([3, 0], axis=1)` keeps three (empty) rows.
test "reduce: zero-length output axis stays empty" {
  let a = @ndarray.zeros([3, 0])
  let s = @ndarray.sum(a, axis=Some(1))
  @test.assert_eq([3, 1], s.shape)
  @test.assert_eq(0.0, s.data[2])
}

///|
/// `min` over an axis with no elements has no identity to fall back on. It used
/// to hand back `max_float` silently, which propagates as a plausible but wrong
/// number.
test "reduce: min on a zero-length axis raises" {
  let a = @ndarray.zeros([0, 3])
  try @ndarray.min(a, axis=Some(0)) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect("min rejected empty axis", content="min rejected empty axis")
    _ => fail("expected InvalidArgument for zero-length axis")
  } noraise {
    _ => fail("expected raise for zero-length axis")
  }
  // A non-empty axis is untouched.
  let b = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2])
  let mn = @ndarray.min(b, axis=Some(0))
  @test.assert_eq(1.0, mn.data[0])
  @test.assert_eq(2.0, mn.data[1])
}

///|
/// Same contract for `max`: ±`max_float` sentinels must not leak out as values.
test "reduce: max on a zero-length axis raises" {
  let a = @ndarray.zeros([0, 3])
  try @ndarray.max(a, axis=Some(0)) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect("max rejected empty axis", content="max rejected empty axis")
    _ => fail("expected InvalidArgument for zero-length axis")
  } noraise {
    _ => fail("expected raise for zero-length axis")
  }
  let b = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2])
  let mx = @ndarray.max(b, axis=Some(0))
  @test.assert_eq(3.0, mx.data[0])
  @test.assert_eq(4.0, mx.data[1])
}
