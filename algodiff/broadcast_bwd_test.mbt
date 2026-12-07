///|
/// Backward pass for broadcast operations (0.3.13). `squeeze_broadcast` used to
/// raise `InvalidArgument` when the broadcast *added* leading dimensions
/// (`[2] -> [2, 2]`), so `grad` of such an expression failed even though the
/// forward pass was valid. It must sum the leading axes away instead.

///|
test "grad of a broadcast to a higher rank sums the leading axes" {
  let a = @algodiff.pack_arr(@ndarray.ones([2, 2]))
  let x = @algodiff.pack_arr(@ndarray.of_array([1.0, 2.0], [2]))
  let g = @algodiff.grad(v => @algodiff.sum_(@algodiff.add(a, v)), x)
  let arr = @algodiff.unpack_arr(g)
  @test.assert_eq([2], arr.shape)
  @test.assert_eq(2.0, arr.data[0])
  @test.assert_eq(2.0, arr.data[1])
}

///|
test "leading-axis reduction does not confuse rows with columns" {
  // Non-uniform weights: column sums are [4, 6], row sums would be [3, 7].
  let a = @algodiff.pack_arr(@ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2]))
  let x = @algodiff.pack_arr(@ndarray.ones([2]))
  let g = @algodiff.grad(v => @algodiff.sum_(@algodiff.mul(a, v)), x)
  let arr = @algodiff.unpack_arr(g)
  @test.assert_eq([2], arr.shape)
  @test.assert_eq(4.0, arr.data[0])
  @test.assert_eq(6.0, arr.data[1])
}

///|
test "grad of a stretched axis sums that axis" {
  let a = @algodiff.pack_arr(@ndarray.ones([2, 3]))
  let x = @algodiff.pack_arr(@ndarray.ones([1, 3]))
  let g = @algodiff.grad(v => @algodiff.sum_(@algodiff.add(a, v)), x)
  let arr = @algodiff.unpack_arr(g)
  @test.assert_eq([1, 3], arr.shape)
  for i in 0..<3 {
    @test.assert_eq(2.0, arr.data[i])
  }
}

///|
test "grad of a scalar broadcast still sums everything" {
  let a = @algodiff.pack_arr(@ndarray.ones([2, 2]))
  let g = @algodiff.grad(
    v => @algodiff.sum_(@algodiff.add(a, v)),
    @algodiff.pack_flt(0.0),
  )
  @test.assert_eq(4.0, @algodiff.unpack_flt(g))
}

///|
test "grad of broadcast subtraction keeps the sign" {
  let a = @algodiff.pack_arr(@ndarray.ones([2, 2]))
  let x = @algodiff.pack_arr(@ndarray.ones([2]))
  let g = @algodiff.grad(v => @algodiff.sum_(@algodiff.sub(a, v)), x)
  let arr = @algodiff.unpack_arr(g)
  @test.assert_eq(-2.0, arr.data[0])
  @test.assert_eq(-2.0, arr.data[1])
}
