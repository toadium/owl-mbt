///|
/// Scalar-fallback tests for the array operators (0.3.11): `transpose`,
/// `reshape`, `flatten` and `get_slice` must pass a plain scalar through
/// unchanged, while `concatenate` must reject scalar inputs instead of silently
/// returning the first one.

///|
fn _ad_raises(f : () -> Unit raise) -> Bool {
  try {
    f()
    false
  } catch {
    _ => true
  }
}

///|
test "array operators pass scalars through" {
  let s = @algodiff.pack_flt(2.5)
  @test.assert_eq(2.5, @algodiff.unpack_flt(@algodiff.transpose(s)))
  @test.assert_eq(2.5, @algodiff.unpack_flt(@algodiff.reshape(s, [2, 2])))
  @test.assert_eq(2.5, @algodiff.unpack_flt(@algodiff.flatten(s)))
  @test.assert_eq(2.5, @algodiff.unpack_flt(@algodiff.get_slice([], s)))
}

///|
test "concatenate rejects scalars" {
  let a = @algodiff.pack_flt(1.0)
  let b = @algodiff.pack_flt(2.0)
  @test.assert_eq(
    true,
    _ad_raises(fn() raise { @algodiff.concatenate([a, b]) |> ignore }),
  )
  // A single element is returned as-is regardless of kind.
  @test.assert_eq(1.0, @algodiff.unpack_flt(@algodiff.concatenate([a])))
}
