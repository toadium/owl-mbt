///|
/// `one_hot` used to drop out-of-range indices on the floor: the row silently
/// stayed all zeros, so a mislabelled class produced a "valid" encoding that
/// trained to nothing. These tests pin the guard contract.
test "one_hot: rejects out-of-range indices" {
  try @ndarray.one_hot(3, @ndarray.of_array([3.0], [1])) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect(
        "one_hot rejected high index",
        content="one_hot rejected high index",
      )
    _ => fail("expected InvalidArgument for index == depth")
  } noraise {
    _ => fail("expected raise for index == depth")
  }
  try @ndarray.one_hot(3, @ndarray.of_array([-1.0], [1])) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect(
        "one_hot rejected negative index",
        content="one_hot rejected negative index",
      )
    _ => fail("expected InvalidArgument for negative index")
  } noraise {
    _ => fail("expected raise for negative index")
  }
}

///|
/// Rank and depth guards, plus the empty-input corner that must stay legal.
test "one_hot: rejects non-1-D input and negative depth" {
  try @ndarray.one_hot(3, @ndarray.of_array([0.0, 1.0], [2, 1])) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect("one_hot rejected rank 2", content="one_hot rejected rank 2")
    _ => fail("expected InvalidArgument for rank 2")
  } noraise {
    _ => fail("expected raise for rank 2")
  }
  try @ndarray.one_hot(-1, @ndarray.of_array([0.0], [1])) catch {
    @core.OwlError::InvalidArgument(_) =>
      inspect("one_hot rejected depth -1", content="one_hot rejected depth -1")
    _ => fail("expected InvalidArgument for negative depth")
  } noraise {
    _ => fail("expected raise for negative depth")
  }
  let empty = @ndarray.one_hot(2, @ndarray.zeros([0]))
  @test.assert_eq([0, 2], empty.shape)
  @test.assert_eq(0, empty.data.length())
}
