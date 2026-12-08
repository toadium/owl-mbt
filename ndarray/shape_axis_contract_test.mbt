///|
/// 0.3.30 regression suite: the shape-manipulation axis contract.
///
/// `squeeze`, `expand`, `concatenate` and `stack` used to disagree with the
/// reductions about what a negative axis means, silently ignored out-of-range
/// axes, dropped non-unit dimensions without reshaping the data, and read past
/// empty buffers. Each assertion below pins one of those behaviours.
test "shape axis: squeeze normalizes negative axes" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0], [1, 3])
  let y = @ndarray.squeeze(x, axis=[-2])
  @test.assert_eq(1, y.shape.length())
  @test.assert_eq(3, y.shape[0])
  @test.assert_eq(3.0, @ndarray.get(y, [2]))
  // Duplicated axes are idempotent, not a second drop.
  let z = @ndarray.squeeze(x, axis=[0, 0])
  @test.assert_eq([3], y.shape)
  @test.assert_eq(1, z.shape.length())
}

///|
test "shape axis: squeeze rejects out-of-range and non-unit axes" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [2, 3])
  // axis == rank
  try ignore(@ndarray.squeeze(x, axis=[2])) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect("squeeze rejected axis 2", content="squeeze rejected axis 2")
    _ => fail("expected InvalidArgument for squeeze axis 2")
  } noraise {
    _ => fail("expected raise for squeeze axis 2")
  }
  // negative axis below -rank
  try ignore(@ndarray.squeeze(x, axis=[-3])) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect("squeeze rejected axis -3", content="squeeze rejected axis -3")
    _ => fail("expected InvalidArgument for squeeze axis -3")
  } noraise {
    _ => fail("expected raise for squeeze axis -3")
  }
  // A non-unit axis must raise: dropping it would leave shape [3] over 6 values.
  try ignore(@ndarray.squeeze(x, axis=[0])) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect(
        "squeeze rejected axis 0 of length 2",
        content="squeeze rejected axis 0 of length 2",
      )
    _ => fail("expected InvalidArgument for non-unit axis")
  } noraise {
    _ => fail("expected raise for non-unit axis")
  }
}

///|
test "shape axis: expand inserts at d instead of always at the head" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [2, 3])
  let mid = @ndarray.expand(x, 1)
  @test.assert_eq([2, 1, 3], mid.shape)
  @test.assert_eq(6.0, @ndarray.get(mid, [1, 0, 2]))
  let head = @ndarray.expand(x, 0)
  @test.assert_eq([1, 2, 3], head.shape)
  let tail = @ndarray.expand(x, 2)
  @test.assert_eq([2, 3, 1], tail.shape)
  // axis == rank is the append position, so -1 aliases it.
  @test.assert_eq([2, 3, 1], @ndarray.expand(x, -1).shape)
  // hi=true keeps the historical tail shorthand and overrides d.
  @test.assert_eq([2, 3, 1], @ndarray.expand(x, 0, hi=true).shape)
  // axis == rank + 1 is out of range.
  try ignore(@ndarray.expand(x, 3)) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect("expand rejected d=3", content="expand rejected d=3")
    _ => fail("expected InvalidArgument for expand d=3")
  } noraise {
    _ => fail("expected raise for expand d=3")
  }
}

///|
test "shape axis: concatenate accepts negative axes" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [2, 3])
  let b = @ndarray.ones([2, 3])
  let c1 = @ndarray.concatenate([a, b], axis=-1)
  @test.assert_eq([2, 6], c1.shape)
  @test.assert_eq(1.0, @ndarray.get(c1, [0, 3]))
  @test.assert_eq(6.0, @ndarray.get(c1, [1, 2]))
  let c0 = @ndarray.concatenate([a, b], axis=-2)
  @test.assert_eq([4, 3], c0.shape)
  @test.assert_eq(1.0, @ndarray.get(c0, [2, 0]))
  try ignore(@ndarray.concatenate([a, b], axis=2)) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect(
        "concatenate rejected axis 2",
        content="concatenate rejected axis 2",
      )
    _ => fail("expected InvalidArgument for concatenate axis 2")
  } noraise {
    _ => fail("expected raise for concatenate axis 2")
  }
}

///|
test "shape axis: concatenate and stack tolerate zero-length inputs" {
  // Concatenating along axis 0 with an empty leading block.
  let empty_rows = @ndarray.zeros([0, 3])
  let rows = @ndarray.ones([2, 3])
  let c0 = @ndarray.concatenate([empty_rows, rows], axis=0)
  @test.assert_eq([2, 3], c0.shape)
  @test.assert_eq(1.0, @ndarray.get(c0, [1, 2]))
  // Concatenating along axis 1 with an empty column block: no phantom offset.
  let empty_cols = @ndarray.zeros([2, 0])
  let c1 = @ndarray.concatenate([empty_cols, rows], axis=1)
  @test.assert_eq([2, 3], c1.shape)
  @test.assert_eq(1.0, @ndarray.get(c1, [0, 0]))
  // All inputs empty: result stays empty instead of panicking.
  let all_empty = @ndarray.concatenate([empty_rows, empty_rows], axis=0)
  @test.assert_eq([0, 3], all_empty.shape)
  // Stacking empty arrays yields a zero-element array with the inserted axis.
  let st = @ndarray.stack([empty_rows, empty_rows], axis=0)
  @test.assert_eq([2, 0, 3], st.shape)
  @test.assert_eq(0, st.data.length())
}

///|
test "shape axis: stack supports negative insertion positions" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [2, 3])
  let b = @ndarray.zeros([2, 3])
  let last = @ndarray.stack([a, b], axis=-1)
  @test.assert_eq([2, 3, 2], last.shape)
  @test.assert_eq(3.0, @ndarray.get(last, [0, 2, 0]))
  @test.assert_eq(0.0, @ndarray.get(last, [0, 2, 1]))
  let first = @ndarray.stack([a, b], axis=-3)
  @test.assert_eq([2, 2, 3], first.shape)
  try ignore(@ndarray.stack([a, b], axis=3)) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect("stack rejected axis 3", content="stack rejected axis 3")
    _ => fail("expected InvalidArgument for stack axis 3")
  } noraise {
    _ => fail("expected raise for stack axis 3")
  }
}
