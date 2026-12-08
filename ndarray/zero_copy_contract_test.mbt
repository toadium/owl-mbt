///|
/// 0.3.32 regression suite: 零长数组在「拷贝循环」里不再崩溃。
///
/// `transpose`（3 维及以上）、`pad`、广播二元算子的循环体都无条件先执行一次，
/// 空源数组上会写入 `data[0]` 或读取 `x.data[0]`，native 下是 `PanicError`，
/// 整个测试进程中止。2 维 `transpose` 因为走专门的双层 for 快路径侥幸没事，
/// 这也解释了为什么只有 3 维才暴露。
test "transpose of an empty array keeps shape and stays empty" {
  let y = @ndarray.transpose(@ndarray.zeros([0, 2, 3]))
  @test.assert_eq(3, y.shape.length())
  @test.assert_eq(3, y.shape[0])
  @test.assert_eq(2, y.shape[1])
  @test.assert_eq(0, y.shape[2])
  @test.assert_eq(0, y.data.length())
  // A zero in the middle axis behaves the same.
  let z = @ndarray.transpose(@ndarray.zeros([2, 0, 3]))
  @test.assert_eq(3, z.shape[0])
  @test.assert_eq(0, z.shape[1])
  @test.assert_eq(2, z.shape[2])
  @test.assert_eq(0, z.data.length())
  // Permuted axes still agree with the requested permutation.
  let p = @ndarray.transpose(@ndarray.zeros([0, 2, 3]), axis=[1, 0, 2])
  @test.assert_eq(2, p.shape[0])
  @test.assert_eq(0, p.shape[1])
  @test.assert_eq(3, p.shape[2])
  // Non-empty 3-D transpose is unchanged.
  let src = @ndarray.of_array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], [
    2, 2, 2,
  ])
  let t = @ndarray.transpose(src)
  @test.assert_eq(2, t.shape[0])
  @test.assert_eq(1.0, @ndarray.get(t, [0, 0, 0]))
  @test.assert_eq(5.0, @ndarray.get(t, [0, 0, 1]))
}

///|
test "pad of an empty source is all fill value" {
  let y = @ndarray.pad(@ndarray.zeros([0]), [[1, 1]], v=-1.0)
  @test.assert_eq(1, y.shape.length())
  @test.assert_eq(2, y.shape[0])
  @test.assert_eq(2, y.data.length())
  @test.assert_eq(-1.0, y.data[0])
  @test.assert_eq(-1.0, y.data[1])
  // 2-D empty leading dimension.
  let m = @ndarray.pad(@ndarray.zeros([0, 2]), [[1, 1], [0, 0]], v=3.0)
  @test.assert_eq(2, m.shape[0])
  @test.assert_eq(2, m.shape[1])
  @test.assert_eq(3.0, @ndarray.get(m, [0, 0]))
  @test.assert_eq(3.0, @ndarray.get(m, [1, 1]))
  // Non-empty padding is unchanged: only the head pad is written with v.
  let p = @ndarray.pad(@ndarray.of_array([1.0, 2.0], [2]), [[1, 0]], v=9.0)
  @test.assert_eq(3, p.shape[0])
  @test.assert_eq(9.0, p.data[0])
  @test.assert_eq(1.0, p.data[1])
  @test.assert_eq(2.0, p.data[2])
}

///|
test "broadcast with a zero-sized result returns an empty array" {
  let a = @ndarray.add(@ndarray.zeros([0, 3]), @ndarray.zeros([3]))
  @test.assert_eq(2, a.shape.length())
  @test.assert_eq(0, a.shape[0])
  @test.assert_eq(3, a.shape[1])
  @test.assert_eq(0, a.data.length())
  let m = @ndarray.mul(@ndarray.zeros([2, 0]), @ndarray.ones([0]))
  @test.assert_eq(2, m.shape[0])
  @test.assert_eq(0, m.shape[1])
  @test.assert_eq(0, m.data.length())
  // Same-shape empties take the fast path.
  let s = @ndarray.sub(@ndarray.zeros([0, 3]), @ndarray.zeros([0, 3]))
  @test.assert_eq(0, s.data.length())
  // Non-empty broadcasting is unchanged.
  let b = @ndarray.add(
    @ndarray.of_array([1.0, 2.0], [1, 2]),
    @ndarray.ones([2, 2]),
  )
  @test.assert_eq(2.0, @ndarray.get(b, [0, 0]))
  @test.assert_eq(3.0, @ndarray.get(b, [1, 1]))
}
