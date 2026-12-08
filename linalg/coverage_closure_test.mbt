///|
/// Coverage closure for the shape-dependent arms in `linalg`. Each of these
/// branches only runs for one side of the tall/square/wide split, so the
/// existing tests (which used a single orientation) never reached them.
test "linalg: is_triu / is_tril reach the tall-matrix arm" {
  // Tall [3, 2]: the inner bound is `n` (the else arm) once `i >= n`.
  let tall = @ndarray.of_array([1.0, 0.0, 0.0, 1.0, 1.0, 0.0], [3, 2])
  assert_false(@linalg.is_triu(tall))
  let lower = @ndarray.of_array([1.0, 0.0, 0.0, 1.0, 0.0, 0.0], [3, 2])
  assert_true(@linalg.is_tril(lower))
  // Wide [2, 3] keeps the `i` bound, which is the arm already covered.
  let wide = @ndarray.of_array([1.0, 0.0, 0.0, 0.0, 1.0, 0.0], [2, 3])
  assert_true(@linalg.is_triu(wide))
}

///|
/// `trace` picks `min(m, n)`; the square/tall side (`m >= n`) was never taken.
test "linalg: trace of a square and a tall matrix" {
  let square = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2])
  assert_eq(5.0, @linalg.trace(square))
  let tall = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [3, 2])
  assert_eq(5.0, @linalg.trace(tall))
  let wide = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [2, 3])
  assert_eq(6.0, @linalg.trace(wide))
}

///|
/// `rank`'s default tolerance scales by `max(m, n)`; both sides of that choice
/// and both sides of `min(m, n)` need a fixture.
test "linalg: rank of square and wide matrices with the default tolerance" {
  let square = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2])
  assert_eq(2, @linalg.rank(square))
  let wide = @ndarray.of_array([1.0, 2.0, 3.0, 2.0, 4.0, 6.0], [2, 3])
  assert_eq(1, @linalg.rank(wide))
  let tall = @ndarray.of_array([1.0, 2.0, 2.0, 4.0, 3.0, 6.0], [3, 2])
  assert_eq(1, @linalg.rank(tall))
}
