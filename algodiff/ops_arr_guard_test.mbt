///|
/// Guards for array-level AD combinators (0.3.13): mixed-type inputs must be
/// rejected instead of silently producing a partial primal.

///|
fn _arr_raises(f : () -> Unit raise) -> Bool {
  try {
    f()
    false
  } catch {
    _ => true
  }
}

///|
test "concatenate rejects a scalar tail behind an array head" {
  let a = @algodiff.pack_arr(@ndarray.of_array([1.0, 2.0], [2]))
  @test.assert_eq(
    true,
    _arr_raises(() => {
      ignore(@algodiff.concatenate([a, @algodiff.pack_flt(1.0)]))
    }),
  )
}

///|
test "softmax on a scalar returns one" {
  @test.assert_eq(
    1.0,
    @algodiff.unpack_flt(@algodiff.softmax(@algodiff.pack_flt(2.0))),
  )
}
