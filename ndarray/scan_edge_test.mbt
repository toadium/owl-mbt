///|
fn _list(a : FixedArray[Double]) -> Array[Double] {
  let out = []
  for i in 0..<a.length() {
    out.push(a[i])
  }
  out
}

/// Cumulative scan edge tests (0.3.11): `scani` / `scan` used to be a no-op —
/// the inner loop bound `sz[ax] - stride` was always 0, so the output was just a
/// copy of the input. These tests pin the real semantics: each lane along the
/// axis is scanned independently, and the index argument counts 1..n-1 along
/// that axis.

///|
test "scan accumulates along 1-D" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [4])
  let out = @ndarray.scan(fn(acc, v) { acc + v }, a)
  @test.assert_eq([1.0, 3.0, 6.0, 10.0], _list(out.data))
  @test.assert_eq([4], out.shape)
}

///|
test "scan accumulates along axis 0 of a matrix" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2])
  // Down the columns: row 1 += row 0.
  let out = @ndarray.scan(fn(acc, v) { acc + v }, a, axis=0)
  @test.assert_eq([1.0, 2.0, 4.0, 6.0], _list(out.data))
}

///|
test "scan accumulates along the last axis of a matrix" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2])
  let out = @ndarray.scan(fn(acc, v) { acc + v }, a)
  @test.assert_eq([1.0, 3.0, 3.0, 7.0], _list(out.data))
  let explicit = @ndarray.scan(fn(acc, v) { acc + v }, a, axis=1)
  @test.assert_eq(_list(out.data), _list(explicit.data))
}

///|
test "scan accumulates along a middle axis of a 3-D array" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], [2, 2, 2])
  let out = @ndarray.scan(fn(acc, v) { acc + v }, a, axis=1)
  @test.assert_eq([1.0, 2.0, 4.0, 6.0, 5.0, 6.0, 12.0, 14.0], _list(out.data))
}

///|
test "scani passes the 1-based axis coordinate" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0], [3])
  let out = @ndarray.scani(fn(i, acc, v) { acc + v * i.to_double() }, a)
  // 1, 1 + 2*1, 3 + 3*2
  @test.assert_eq([1.0, 3.0, 9.0], _list(out.data))
}

///|
test "scan leaves a length-1 axis untouched" {
  let a = @ndarray.of_array([1.0, 2.0, 3.0], [3, 1])
  let out = @ndarray.scan(fn(acc, v) { acc + v }, a, axis=1)
  @test.assert_eq([1.0, 2.0, 3.0], _list(out.data))
}
