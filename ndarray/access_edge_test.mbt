///|
fn _list2(a : FixedArray[Double]) -> Array[Double] {
  let out = []
  for i in 0..<a.length() {
    out.push(a[i])
  }
  out
}

/// Indexing / dot edge tests (0.3.11): the 3-D `get` / `set` fallback through
/// `calc_strides` + `flat_index`, the rank-mismatch and out-of-range guards, and
/// the `matrix @ vector` / unsupported-rank branches of `dot`.

///|
fn _na_raises(f : () -> Unit raise) -> Bool {
  try {
    f()
    false
  } catch {
    _ => true
  }
}

///|
test "get and set walk the 3-D strided path" {
  let a = @ndarray.zeros([2, 3, 4])
  @ndarray.set(a, [1, 2, 3], 7.5)
  @test.assert_eq(7.5, @ndarray.get(a, [1, 2, 3]))
  // Neighbours stay zero: 1*12 + 2*4 + 3 = 23.
  @test.assert_eq(0.0, @ndarray.get(a, [1, 2, 2]))
  @test.assert_eq(0.0, @ndarray.get(a, [0, 2, 3]))
}

///|
test "get and set reject mismatched ranks" {
  let a = @ndarray.zeros([2, 3, 4])
  @test.assert_eq(
    true,
    _na_raises(fn() raise { @ndarray.get(a, [1, 2]) |> ignore }),
  )
  @test.assert_eq(true, _na_raises(fn() raise { @ndarray.set(a, [1], 0.0) }))
}

///|
test "get and set reject out-of-range indices" {
  let a = @ndarray.zeros([2, 3, 4])
  @test.assert_eq(
    true,
    _na_raises(fn() raise { @ndarray.get(a, [2, 0, 0]) |> ignore }),
  )
  @test.assert_eq(
    true,
    _na_raises(fn() raise { @ndarray.get(a, [0, 0, -1]) |> ignore }),
  )
  @test.assert_eq(
    true,
    _na_raises(fn() raise { @ndarray.set(a, [0, 3, 0], 1.0) }),
  )
  let v = @ndarray.of_array([1.0, 2.0], [2])
  @test.assert_eq(
    true,
    _na_raises(fn() raise { @ndarray.get(v, [2]) |> ignore }),
  )
}

///|
test "dot matrix x vector" {
  let m = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2])
  let v = @ndarray.of_array([1.0, 1.0], [2])
  let r = @ndarray.dot(m, v)
  @test.assert_eq([2], r.shape)
  @test.assert_eq([3.0, 7.0], _list2(r.data))
}

///|
test "dot rejects unsupported ranks" {
  let v = @ndarray.of_array([1.0, 2.0], [2])
  let m = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2])
  let cube = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], [
    2, 2, 2,
  ])
  // vector @ rank-3
  @test.assert_eq(
    true,
    _na_raises(fn() raise { @ndarray.dot(v, cube) |> ignore }),
  )
  // matrix @ rank-3
  @test.assert_eq(
    true,
    _na_raises(fn() raise { @ndarray.dot(m, cube) |> ignore }),
  )
  // rank-3 @ anything
  @test.assert_eq(
    true,
    _na_raises(fn() raise { @ndarray.dot(cube, v) |> ignore }),
  )
}
