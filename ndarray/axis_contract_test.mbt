///|
/// 轴契约：`sum_slices` / `log_sum_exp` / `softmax` 三个入口此前的轴处理各不相同——
/// `sum_slices` 直接把轴号索引进 shape（越界即 PanicError）、`log_sum_exp` 把任意负数轴
/// 当作「整个数组归约」（默认参数正是 -1，于是默认行为就是全局）、`softmax` 把任意负数轴
/// 折成最后一维。本文件把这些行为逐个钉死。
fn _ac_raises_invalid(f : () -> Unit raise) -> Bool {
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
test "log_sum_exp default reduces the whole array" {
  let x = @ndarray.of_array([0.0, 0.0, 0.0, 0.0], [2, 2])
  let r = @ndarray.log_sum_exp(x)
  @test.assert_eq([1], r.shape)
  @test.assert_eq(true, (r.data[0] - 1.3862943611198906).abs() < 1.0e-12)
}

///|
test "log_sum_exp explicit negative axis reduces that axis only" {
  let x = @ndarray.of_array([0.0, 0.0, 0.0, 0.0], [2, 2])
  let last = @ndarray.log_sum_exp(x, axis=Some(-1), keep_dims=false)
  @test.assert_eq([2], last.shape)
  @test.assert_eq(true, (last.data[0] - 0.6931471805599453).abs() < 1.0e-12)
  @test.assert_eq(true, (last.data[1] - 0.6931471805599453).abs() < 1.0e-12)
  // -2 必须等价于 0，而不是最后一维
  let neg2 = @ndarray.log_sum_exp(x, axis=Some(-2), keep_dims=false)
  let zero = @ndarray.log_sum_exp(x, axis=Some(0), keep_dims=false)
  @test.assert_eq([2], neg2.shape)
  for i in 0..<2 {
    @test.assert_eq(true, (neg2.data[i] - zero.data[i]).abs() < 1.0e-12)
  }
}

///|
test "log_sum_exp rejects out-of-range axes" {
  let x = @ndarray.of_array([0.0, 0.0, 0.0, 0.0], [2, 2])
  @test.assert_eq(
    true,
    _ac_raises_invalid(fn() raise {
      @ndarray.log_sum_exp(x, axis=Some(2)) |> ignore
    }),
  )
  @test.assert_eq(
    true,
    _ac_raises_invalid(fn() raise {
      @ndarray.log_sum_exp(x, axis=Some(-3)) |> ignore
    }),
  )
}

///|
test "softmax honors negative axes and rejects out-of-range axes" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0, 4.0], [2, 2])
  let by_col = @ndarray.softmax(x, axis=-2)
  let by_axis0 = @ndarray.softmax(x, axis=0)
  for i in 0..<4 {
    @test.assert_eq(true, (by_col.data[i] - by_axis0.data[i]).abs() < 1.0e-12)
  }
  // 列归一化：每列之和为 1（行归一化时列和一般不是 1）
  @test.assert_eq(true, (by_col.data[0] + by_col.data[2] - 1.0).abs() < 1.0e-12)
  @test.assert_eq(true, (by_col.data[1] + by_col.data[3] - 1.0).abs() < 1.0e-12)
  @test.assert_eq(
    true,
    _ac_raises_invalid(fn() raise { @ndarray.softmax(x, axis=2) |> ignore }),
  )
  @test.assert_eq(
    true,
    _ac_raises_invalid(fn() raise { @ndarray.softmax(x, axis=-3) |> ignore }),
  )
}

///|
test "sum_slices honors negative axes and rejects out-of-range axes" {
  let x = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0], [2, 3])
  // axis=-1：折叠全部前导维，形状 []，元素为总和 21
  let last = @ndarray.sum_slices(x, axis=-1)
  @test.assert_eq([], last.shape)
  @test.assert_eq(1, last.data.length())
  @test.assert_eq(21.0, last.data[0])
  // axis=-2 等价于 axis=0：保留末维，结果为列和
  let first = @ndarray.sum_slices(x, axis=-2)
  @test.assert_eq([3], first.shape)
  @test.assert_eq(5.0, first.data[0])
  @test.assert_eq(7.0, first.data[1])
  @test.assert_eq(9.0, first.data[2])
  // 越界轴此前是 shape 索引越界 → native PanicError（try/catch 接不住）
  @test.assert_eq(
    true,
    _ac_raises_invalid(fn() raise { @ndarray.sum_slices(x, axis=2) |> ignore }),
  )
  @test.assert_eq(
    true,
    _ac_raises_invalid(fn() raise { @ndarray.sum_slices(x, axis=-3) |> ignore }),
  )
}

///|
test "sum_slices on a zero-length leading block sums to zero instead of aborting" {
  let empty = @ndarray.zeros([0, 3])
  let r = @ndarray.sum_slices(empty, axis=0)
  @test.assert_eq([3], r.shape)
  @test.assert_eq(3, r.data.length())
  for i in 0..<3 {
    @test.assert_eq(0.0, r.data[i])
  }
}
