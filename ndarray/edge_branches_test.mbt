///|
/// Edge branches across ndarray (0.3.13): empty reductions, reshape inference
/// guards, empty concatenate/stack, broadcast fallback in `fma`, comparison
/// early exits, elementwise `dawsn`, empty 1-D `softmax`, and the `conv3d`
/// kernel-rank guard.

///|
fn _eb_raises(f : () -> Unit raise) -> Bool {
  try {
    f()
    false
  } catch {
    _ => true
  }
}

///|
test "reductions reject empty arrays" {
  let e = @ndarray.of_array([], [0])
  @test.assert_eq(true, _eb_raises(fn() raise { @ndarray.min_(e) |> ignore }))
  @test.assert_eq(true, _eb_raises(fn() raise { @ndarray.max_(e) |> ignore }))
  @test.assert_eq(true, _eb_raises(fn() raise { @ndarray.mean_(e) |> ignore }))
}

///|
test "reshape rejects uninferable and negative dimensions" {
  let x = @ndarray.ones([2, 3])
  // 6 elements cannot fill [-1, 4].
  @test.assert_eq(
    true,
    _eb_raises(fn() raise { @ndarray.reshape(x, [-1, 4]) |> ignore }),
  )
  // Two unknown dimensions.
  @test.assert_eq(
    true,
    _eb_raises(fn() raise { @ndarray.reshape(x, [-1, -1]) |> ignore }),
  )
  // Explicit negative dimension.
  @test.assert_eq(
    true,
    _eb_raises(fn() raise { @ndarray.reshape(x, [-2]) |> ignore }),
  )
  // Inferable case still works.
  @test.assert_eq([3, 2], @ndarray.reshape(x, [3, -1]).shape)
}

///|
test "concatenate and stack reject empty lists" {
  @test.assert_eq(
    true,
    _eb_raises(fn() raise { @ndarray.concatenate([]) |> ignore }),
  )
  @test.assert_eq(true, _eb_raises(fn() raise { @ndarray.stack([]) |> ignore }))
}

///|
test "fma falls back to broadcast when shapes differ" {
  let x = @ndarray.ones([2, 2])
  let y = @ndarray.of_array([2.0, 3.0], [2])
  let z = @ndarray.of_array([1.0, 1.0], [2])
  let r = @ndarray.fma(x, y, z)
  @test.assert_eq([2, 2], r.shape)
  for i in 0..<r.data.length() {
    @test.assert_eq(
      true,
      (r.data[i] - (if i % 2 == 0 { 3.0 } else { 4.0 })).abs() < 1.0e-15,
    )
  }
}

///|
test "add_inplace rejects shape mismatch" {
  let a = @ndarray.ones([2, 2])
  let b = @ndarray.ones([4])
  @test.assert_eq(
    true,
    _eb_raises(fn() raise { @ndarray.add_inplace(a, b) |> ignore }),
  )
}

///|
test "equal rejects rank and shape differences" {
  let a = @ndarray.ones([2])
  let b = @ndarray.ones([1, 2])
  @test.assert_eq(false, @ndarray.equal(a, b))
  let c = @ndarray.ones([2, 3])
  let d = @ndarray.ones([3, 2])
  @test.assert_eq(false, @ndarray.equal(c, d))
  @test.assert_eq(true, @ndarray.not_equal(c, d))
  @test.assert_eq(true, @ndarray.equal(c, c))
}

///|
test "greater_equal and less_equal report violations" {
  let a = @ndarray.of_array([1.0, 2.0], [2])
  let b = @ndarray.of_array([2.0, 2.0], [2])
  @test.assert_eq(false, @ndarray.greater_equal(a, b))
  @test.assert_eq(true, @ndarray.greater_equal(b, a))
  @test.assert_eq(false, @ndarray.less_equal(b, a))
  @test.assert_eq(true, @ndarray.less_equal(a, b))
}

///|
test "dawsn is applied elementwise" {
  let x = @ndarray.of_array([0.0, 1.0], [2])
  let r = @ndarray.dawsn(x)
  @test.assert_eq([2], r.shape)
  @test.assert_eq(true, r.data[0].abs() < 1.0e-15)
  @test.assert_eq(true, (r.data[1] - 0.5380795069127684).abs() < 1.0e-12)
}

///|
test "softmax of an empty 1-D array is empty" {
  let e = @ndarray.of_array([], [0])
  let r = @ndarray.softmax(e)
  @test.assert_eq([0], r.shape)
  @test.assert_eq(0, r.data.length())
}

///|
test "conv3d rejects a kernel with the wrong rank" {
  let input = @ndarray.zeros([1, 2, 2, 2, 1])
  let kernel = @ndarray.zeros([2, 2, 2, 1])
  @test.assert_eq(
    true,
    _eb_raises(fn() raise {
      @ndarray.conv3d(input, kernel, [1, 1, 1]) |> ignore
    }),
  )
}
