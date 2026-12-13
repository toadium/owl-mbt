///|
/// BLAS 子集（axpy / gemv / gemm）的正确性与形状契约：结果对拍手算值，
/// 形状不符一律抛 `InvalidArgument`，零长度维度按 0 处理而不是 panic。

///|
fn _bl_raises_invalid(f : () -> Unit raise) -> Bool {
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
fn _bl_same(a : @ndarray.Ndarray, b : @ndarray.Ndarray) -> Bool {
  if a.data.length() != b.data.length() {
    return false
  }
  for i in 0..<a.data.length() {
    if a.data[i] != b.data[i] {
      return false
    }
  }
  true
}

///|
test "axpy scales and adds" {
  let x = @ndarray.of_array([1.0, 2.0], [2])
  let y = @ndarray.of_array([10.0, 20.0], [2])
  @test.assert_eq(
    true,
    _bl_same(@linalg.axpy(2.0, x, y), @ndarray.of_array([12.0, 24.0], [2])),
  )
  // alpha = 0 时就是 y 的拷贝
  @test.assert_eq(true, _bl_same(@linalg.axpy(0.0, x, y), y))
}

///|
test "axpy rejects non-1-D and mismatched lengths" {
  let v = @ndarray.of_array([1.0, 2.0], [2])
  @test.assert_eq(
    true,
    _bl_raises_invalid(fn() raise {
      @linalg.axpy(1.0, @ndarray.ones([2, 1]), v) |> ignore
    }),
  )
  @test.assert_eq(
    true,
    _bl_raises_invalid(fn() raise {
      @linalg.axpy(1.0, v, @ndarray.ones([3])) |> ignore
    }),
  )
}

///|
test "gemv matches the hand product" {
  let a = @ndarray.of_arrays([[1.0, 2.0, 3.0], [4.0, 5.0, 6.0]])
  let x = @ndarray.of_array([1.0, -1.0, 2.0], [3])
  @test.assert_eq(
    true,
    _bl_same(@linalg.gemv(a, x), @ndarray.of_array([5.0, 11.0], [2])),
  )
}

///|
test "gemv guards and zero-length inner dimension" {
  let a = @ndarray.of_arrays([[1.0, 2.0], [3.0, 4.0]])
  @test.assert_eq(
    true,
    _bl_raises_invalid(fn() raise {
      @linalg.gemv(@ndarray.ones([2]), @ndarray.ones([2])) |> ignore
    }),
  )
  @test.assert_eq(
    true,
    _bl_raises_invalid(fn() raise {
      @linalg.gemv(a, @ndarray.ones([3])) |> ignore
    }),
  )
  // 2 × 0 乘长度 0 的向量：每行都是空和
  let empty_cols = @ndarray.of_array([], [2, 0])
  let y = @linalg.gemv(empty_cols, @ndarray.of_array([], [0]))
  @test.assert_eq(true, _bl_same(y, @ndarray.of_array([0.0, 0.0], [2])))
}

///|
test "gemm matches the hand product" {
  let a = @ndarray.of_arrays([[1.0, 2.0, 3.0], [4.0, 5.0, 6.0]])
  let b = @ndarray.of_arrays([[1.0, 0.0], [0.0, 1.0], [1.0, 1.0]])
  @test.assert_eq(
    true,
    _bl_same(@linalg.gemm(a, b), @ndarray.of_arrays([[4.0, 5.0], [10.0, 11.0]])),
  )
}

///|
test "gemm guards, zero inner dimension and zero rows" {
  let a = @ndarray.of_arrays([[1.0, 2.0], [3.0, 4.0]])
  @test.assert_eq(
    true,
    _bl_raises_invalid(fn() raise {
      @linalg.gemm(@ndarray.ones([2]), a) |> ignore
    }),
  )
  @test.assert_eq(
    true,
    _bl_raises_invalid(fn() raise {
      @linalg.gemm(a, @ndarray.of_arrays([[1.0, 2.0]])) |> ignore
    }),
  )
  // 2 × 0 乘 0 × 3：结果是 2 × 3 的全零
  let c = @linalg.gemm(
    @ndarray.of_array([], [2, 0]),
    @ndarray.of_array([], [0, 3]),
  )
  @test.assert_eq(2, c.shape[0])
  @test.assert_eq(3, c.shape[1])
  @test.assert_eq(true, _bl_same(c, @ndarray.zeros([2, 3])))
  // 0 × 2 乘 2 × 0：结果 0 × 0
  let e = @linalg.gemm(
    @ndarray.of_array([], [0, 2]),
    @ndarray.of_array([], [2, 0]),
  )
  @test.assert_eq(0, e.data.length())
}
