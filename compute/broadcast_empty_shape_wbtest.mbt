///|
/// `_infer_shape_broadcast` 对「某个输入完全没有 shape 条目」的兜底：
/// `input_shapes[0].length() == 0` 与 `input_shapes[1].length() == 0` 都要返回 `[None]`。
/// 这两条在整份测试里从未执行——所有广播用例的输入至少带一个 shape 槽位，
/// 因此「输入缺形状」时会不会读到 `[0]` 越界，一直没有被验证。
test "broadcast_infer_handles_empty_shape_lists" {
  // 左侧输入无 shape 槽位（必须给足两个输入，否则先命中「输入不足 2」的早退）
  @test.assert_eq([None], infer_shape(Op::Add, [[], [Some([2, 3])]]))
  // 右侧输入无 shape 槽位
  @test.assert_eq([None], infer_shape(Op::Add, [[Some([2, 3])], []]))
  // 两侧都空
  @test.assert_eq([None], infer_shape(Op::Add, [[], []]))
  // 两侧都有，回归正常路径
  @test.assert_eq(
    [Some([2, 3])],
    infer_shape(Op::Add, [[Some([2, 3])], [Some([2, 3])]]),
  )
  // 输入个数不足 2 的早退分支
  @test.assert_eq([None], infer_shape(Op::Add, [[Some([2, 3])]]))
}
