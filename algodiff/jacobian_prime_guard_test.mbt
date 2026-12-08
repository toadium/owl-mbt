///|
/// `jacobian_prime` documents `[1, n] -> [1, m]` shapes. The old code fell back
/// to `m = n = 1` for 1-D points, then built a `[1, 1]` basis vector and died
/// inside `jacobianv` with a dimension-mismatch error that pointed at the wrong
/// thing. 1-D input is now rejected up front with a message that says how to
/// wrap it.
test "ad: jacobian_prime rejects 1-D points with a clear message" {
  let x = @algodiff.pack_arr(@ndarray.of_array([1.0, 2.0, 3.0], [3]))
  try
    @algodiff.jacobian_prime(
      fn(v : @algodiff.T) raise { @algodiff.mul_scalar(v, 2.0) },
      x,
    )
  catch {
    @core.OwlError::InvalidArgument(msg) =>
      assert_true(msg.contains("jacobian_prime"))
    _ => fail("expected InvalidArgument for a 1-D point")
  } noraise {
    _ => fail("expected raise for a 1-D point")
  }
  // The documented 2-D form still works and keeps the (outputs x inputs) shape.
  let row = @algodiff.pack_arr(@ndarray.of_array([1.0, 2.0], [1, 2]))
  let (_, j) = @algodiff.jacobian_prime(
    fn(v : @algodiff.T) raise { @algodiff.mul_scalar(v, 3.0) },
    row,
  )
  let jm = @algodiff.unpack_arr(j)
  @test.assert_eq([2, 2], jm.shape)
  @test.assert_eq(3.0, jm.data[0])
  @test.assert_eq(0.0, jm.data[1])
  @test.assert_eq(0.0, jm.data[2])
  @test.assert_eq(3.0, jm.data[3])
}
