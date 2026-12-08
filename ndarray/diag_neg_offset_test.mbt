///|
/// `diag` 的负偏移长度计算有两条分支：`rows + kv < cols`（宽矩阵）与 `cols`（高矩阵）。
/// 此前只有宽矩阵被测（2×5，k=-1 命中第一条），高矩阵的第二条从未执行。
/// 若把高矩阵也按 `rows + kv` 取长度，会读到越界元素或漏掉尾部对角元。
test "diag_negative_offset_on_tall_matrix_uses_column_count" {
  // 5×2，k=-1：对角元为 (1,0)=3、(2,1)=4，长度受列数约束为 2
  let tall = @ndarray.of_array(
    [1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0],
    [5, 2],
  )
  let d1 = @ndarray.diag(tall, k=-1)
  @test.assert_eq([2], d1.shape)
  @test.assert_eq(3.0, d1.data[0])
  @test.assert_eq(6.0, d1.data[1])
  // 5×2，k=-3：rows + kv = 2 恰好等于列数，长度 2，元素 (3,0)=7、(4,1)=10
  let d3 = @ndarray.diag(tall, k=-3)
  @test.assert_eq([2], d3.shape)
  @test.assert_eq(7.0, d3.data[0])
  @test.assert_eq(10.0, d3.data[1])
  // 与宽矩阵对照：2×5，k=-1 走另一分支，长度 1
  let wide = @ndarray.of_array(
    [1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0],
    [2, 5],
  )
  @test.assert_eq([1], @ndarray.diag(wide, k=-1).shape)
}
