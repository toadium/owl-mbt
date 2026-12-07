///|
/// AD entry-point guards (0.3.13): `grad` rejects a non-scalar output, and the
/// two Jacobian-vector products reject mismatched shapes.

///|
fn _ag_raises(f : () -> Unit raise) -> Bool {
  try {
    f()
    false
  } catch {
    _ => true
  }
}

///|
test "grad rejects an array-valued output" {
  let x = @algodiff.pack_flt(1.0)
  @test.assert_eq(
    true,
    _ag_raises(fn() raise {
      @algodiff.grad(fn(_) { @algodiff.pack_arr(@ndarray.ones([2])) }, x)
      |> ignore
    }),
  )
}

///|
test "jacobianv rejects a mismatched tangent" {
  let x = @algodiff.pack_arr(@ndarray.of_array([1.0, 2.0], [2]))
  let v = @algodiff.pack_arr(@ndarray.of_array([1.0, 2.0, 3.0], [3]))
  @test.assert_eq(
    true,
    _ag_raises(fn() raise { @algodiff.jacobianv_prime(a => a, x, v) |> ignore }),
  )
  // Matching shapes still work.
  let (p, jv) = @algodiff.jacobianv_prime(a => a, x, x)
  @test.assert_eq([2], @algodiff.unpack_arr(p).shape)
  @test.assert_eq([2], @algodiff.unpack_arr(jv).shape)
}

///|
test "jacobianTv rejects a mismatched output vector" {
  let x = @algodiff.pack_arr(@ndarray.of_array([1.0, 2.0], [2]))
  let v = @algodiff.pack_arr(@ndarray.of_array([1.0, 2.0, 3.0], [3]))
  @test.assert_eq(
    true,
    _ag_raises(fn() raise { @algodiff.jacobianTv_prime(a => a, x, v) |> ignore }),
  )
  let (p, jtv) = @algodiff.jacobianTv_prime(a => a, x, x)
  @test.assert_eq([2], @algodiff.unpack_arr(p).shape)
  @test.assert_eq([2], @algodiff.unpack_arr(jtv).shape)
}
