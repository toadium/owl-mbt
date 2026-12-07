///|
/// Edge behaviour of the `ndarray` extras (0.3.9): the in-place copy helpers
/// must reject shape mismatches instead of writing past the buffer, `pad` must
/// normalise every accepted padding spelling identically, and `to_string` must
/// cover 0-D / n-D arrays, truncation and the special double formats.

///|
fn _ex_raises_invalid(f : () -> Unit raise) -> Bool {
  try {
    f()
    false
  } catch {
    @core.OwlError::InvalidArgument(_) => true
    _ => false
  } noraise {
    _ => false
  }
}

///|
test "copy_ rejects size mismatch" {
  let out = @ndarray.zeros([2, 3])
  @test.assert_eq(
    true,
    _ex_raises_invalid(fn() raise {
      @ndarray.copy_(out, @ndarray.zeros([2, 2]))
    }),
  )
  // The matching case still copies element by element.
  let dst = @ndarray.zeros([2, 2])
  @ndarray.copy_(dst, @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2]))
  @test.assert_eq(4.0, dst.data[3])
}

///|
test "copy_row_to and copy_col_to validate length and write through" {
  let mat = @ndarray.zeros([2, 3])
  @ndarray.copy_row_to(@ndarray.of_array([7.0, 8.0, 9.0], [3]), mat, 1)
  @test.assert_eq(7.0, mat.data[3])
  @test.assert_eq(9.0, mat.data[5])
  @test.assert_eq(
    true,
    _ex_raises_invalid(fn() raise {
      @ndarray.copy_row_to(@ndarray.of_array([1.0, 2.0], [2]), mat, 0)
    }),
  )
  // An out-of-range target index must be rejected, not written past the buffer.
  @test.assert_eq(
    true,
    _ex_raises_invalid(fn() raise {
      @ndarray.copy_row_to(@ndarray.of_array([1.0, 2.0, 3.0], [3]), mat, 5)
    }),
  )
  @test.assert_eq(
    true,
    _ex_raises_invalid(fn() raise {
      @ndarray.copy_row_to(@ndarray.of_array([1.0, 2.0, 3.0], [3]), mat, -1)
    }),
  )
  let mat2 = @ndarray.zeros([3, 2])
  @ndarray.copy_col_to(@ndarray.of_array([1.0, 2.0, 3.0], [3]), mat2, 1)
  @test.assert_eq(1.0, mat2.data[1])
  @test.assert_eq(3.0, mat2.data[5])
  @test.assert_eq(
    true,
    _ex_raises_invalid(fn() raise {
      @ndarray.copy_col_to(@ndarray.of_array([1.0, 2.0], [2]), mat2, 0)
    }),
  )
  @test.assert_eq(
    true,
    _ex_raises_invalid(fn() raise {
      @ndarray.copy_col_to(@ndarray.of_array([1.0, 2.0, 3.0], [3]), mat2, 2)
    }),
  )
}

///|
test "pad normalises every padding spelling" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2])
  // Explicit [before, after] on both dimensions.
  let p = @ndarray.pad(x, [[1, 1], [0, 1]], v=9.0)
  @test.assert_eq([4, 3], p.shape)
  @test.assert_eq(9.0, p.data[0])
  @test.assert_eq(1.0, p.data[3])
  @test.assert_eq(2.0, p.data[4])
  @test.assert_eq(9.0, p.data[5])
  // A dimension missing from `padding` is left alone.
  let q = @ndarray.pad(x, [[1, 1]])
  @test.assert_eq([4, 2], q.shape)
  @test.assert_eq(1.0, q.data[2])
  // An empty pair means "no padding along this dimension".
  let r = @ndarray.pad(x, [[], [1, 1]], v=9.0)
  @test.assert_eq([2, 4], r.shape)
  @test.assert_eq(9.0, r.data[0])
  @test.assert_eq(1.0, r.data[1])
  @test.assert_eq(2.0, r.data[2])
  // A single value pads symmetrically.
  let s = @ndarray.pad(x, [[1], [0, 0]])
  @test.assert_eq([4, 2], s.shape)
  @test.assert_eq(3.0, s.data[4])
  @test.assert_eq(4.0, s.data[5])
}

///|
test "to_string covers 0-D, n-D and truncation" {
  // 0-D prints as a bare number.
  @test.assert_eq("3.5", @ndarray.to_string(@ndarray.of_array([3.5], [])))
  // n-D falls back to a flat listing in index order.
  @test.assert_eq(
    "[0; 1.; 2.; 3.; 4.; 5.; 6.; 7.]",
    @ndarray.to_string(@ndarray.sequential([2, 2, 2])),
  )
  // 1-D truncation keeps the marker so the ellipsis is never mistaken for data.
  @test.assert_eq(
    "[1.; 2.; ... ]",
    @ndarray.to_string(
      @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0], [5]),
      max_col=2,
    ),
  )
  // 2-D truncation on both axes.
  @test.assert_eq(
    "[[1.; ... ]; ... ]",
    @ndarray.to_string(
      @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0], [3, 3]),
      max_row=1,
      max_col=1,
    ),
  )
}

///|
test "to_string formats special doubles" {
  @test.assert_eq(
    "[nan]",
    @ndarray.to_string(@ndarray.of_array([@double.not_a_number], [1])),
  )
  @test.assert_eq(
    "[inf]",
    @ndarray.to_string(@ndarray.of_array([@double.infinity], [1])),
  )
  @test.assert_eq(
    "[-inf]",
    @ndarray.to_string(@ndarray.of_array([@double.neg_infinity], [1])),
  )
  // An integer-valued double keeps a trailing dot so it still reads as a float.
  @test.assert_eq("[2.]", @ndarray.to_string(@ndarray.of_array([2.0], [1])))
  // Scientific notation is passed through without an extra dot.
  let big = 1.0e300
  @test.assert_eq(
    "[" + big.to_string() + "]",
    @ndarray.to_string(@ndarray.of_array([big], [1])),
  )
}
