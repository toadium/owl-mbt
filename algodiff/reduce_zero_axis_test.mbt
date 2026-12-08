///|
/// The AD wrapper forwards to the same code path: the forward value is empty and
/// the adjoint (which repeats the cotangent by the reduced length, i.e. by zero)
/// must stay empty instead of crashing.
test "reduce: algodiff.sum over a zero-length axis" {
  let a = @algodiff.pack_arr(@ndarray.zeros([0, 3]))
  let s = @algodiff.sum(a, axis=Some(0))
  let sv = @algodiff.unpack_arr(s)
  @test.assert_eq([1, 3], sv.shape)
  @test.assert_eq(0.0, sv.data[0])
  let x = @algodiff.make_reverse(a, @algodiff.tag())
  let y = @algodiff.sum(x, axis=Some(0))
  @test.assert_eq(2, @algodiff.shape(y).length())
  @algodiff.reverse_reset(y)
  @algodiff.reverse_push(@algodiff.pack_arr(@ndarray.zeros([1, 3])), y)
  let gx = @algodiff.unpack_arr(@algodiff.adjval(x))
  // The cotangent is repeated by the reduced length (0), so the gradient keeps
  // the primal shape [0, 3] and holds no elements.
  @test.assert_eq([0, 3], gx.shape)
  @test.assert_eq(0, gx.data.length())
}
