///|
/// `get_slice` / `set_slice` expanded a user-supplied spec without checking it
/// against the dimension: `[[0, 5]]` on a length-3 axis (and any step that walks
/// past the end, e.g. `[0, 2, -1]`) read outside the buffer and aborted the
/// process with `PanicError`, which `try/catch` cannot intercept. These tests
/// pin the `InvalidArgument` contract for every out-of-range shape of spec.
test "slice: out-of-range specs raise instead of panicking" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0], [3])
  let bad : Array[Array[Array[Int32]]] = [
    [[0, 5]],
    [[5]],
    [[-9]],
    [[-9, 1]],
    [[0, 2, -1]],
    [[3, 0, 1]],
  ]
  for spec in bad {
    try @ndarray.get_slice(spec, x) catch {
      @core.OwlError::InvalidArgument(_) =>
        inspect("slice rejected", content="slice rejected")
      _ => fail("expected InvalidArgument for out-of-range slice spec")
    } noraise {
      _ => fail("expected raise for out-of-range slice spec")
    }
    let v = @ndarray.of_array([9.0], [1])
    try @ndarray.set_slice(spec, x, v) catch {
      @core.OwlError::InvalidArgument(_) =>
        inspect("set_slice rejected", content="set_slice rejected")
      _ => fail("expected InvalidArgument for set_slice spec")
    } noraise {
      _ => fail("expected raise for set_slice spec")
    }
  }
}

///|
/// More axis specs than the array has dimensions used to index `dims[rank]`.
test "slice: too many axis specs raises" {
  let x = @ndarray.zeros([3])
  try @ndarray.get_slice([[0], [0]], x) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect("slice rejected extra spec", content="slice rejected extra spec")
    _ => fail("expected InvalidArgument for extra axis spec")
  } noraise {
    _ => fail("expected raise for extra axis spec")
  }
}

///|
/// A zero-sized dimension made the copy loop run once against an empty buffer;
/// the result must simply be empty, and `set_slice` must be a no-op.
test "slice: zero-sized dimensions return empty slices" {
  let x = @ndarray.zeros([0, 3])
  let r = @ndarray.get_slice([], x)
  @test.assert_eq([0, 3], r.shape)
  @test.assert_eq(0, r.data.length())
  let tail = @ndarray.zeros([3, 0])
  let r2 = @ndarray.get_slice([[], []], tail)
  @test.assert_eq([3, 0], r2.shape)
  @test.assert_eq(0, r2.data.length())
  let v = @ndarray.zeros([0, 3])
  let s = @ndarray.set_slice([], x, v)
  @test.assert_eq([0, 3], s.shape)
  @test.assert_eq(0, s.data.length())
}

///|
/// The guards must not change valid slicing: negative single index, descending
/// range and strided range keep their previous results.
test "slice: valid specs keep their values" {
  let m = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [2, 3])
  let last = @ndarray.get_slice([[-1], []], m)
  @test.assert_eq([1, 3], last.shape)
  @test.assert_eq(4.0, last.data[0])
  let down = @ndarray.get_slice([[], [2, 0]], m)
  @test.assert_eq([2, 3], down.shape)
  @test.assert_eq(3.0, down.data[0])
  @test.assert_eq(1.0, down.data[2])
  let stride = @ndarray.get_slice([[], [0, 2, 2]], m)
  @test.assert_eq([2, 2], stride.shape)
  @test.assert_eq(3.0, stride.data[1])
  let whole = @ndarray.get_slice(
    [[0, -1]],
    @ndarray.of_array([1.0, 2.0, 3.0], [3]),
  )
  @test.assert_eq([3], whole.shape)
  @test.assert_eq(3.0, whole.data[2])
  let rev = @ndarray.get_slice(
    [[-1, 0]],
    @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [4]),
  )
  @test.assert_eq([4], rev.shape)
  @test.assert_eq(4.0, rev.data[0])
  @test.assert_eq(1.0, rev.data[3])
}
