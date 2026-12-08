///|
/// `_min_scalar` 的上钳位分支（`v > s` 时取 s）此前从未执行：
/// 所有激活用例的输入都很小，ReLU6 / HardSigmoid 的饱和区没被触碰。
/// 若把钳位写成 `if v < s { s } else { v }`，旧用例仍然全绿。
fn _cn_clamp_value(y : @algodiff.T) -> Double {
  match y {
    F(v) => v
    _ => -12345.0
  }
}

///|
test "relu6_saturates_above_six" {
  @test.assert_eq(
    6.0,
    _cn_clamp_value(
      @neural.run_activation(@algodiff.pack_flt(10.0), @neural.act_relu6()),
    ),
  )
  @test.assert_eq(
    6.0,
    _cn_clamp_value(
      @neural.run_activation(@algodiff.pack_flt(6.0), @neural.act_relu6()),
    ),
  )
  @test.assert_eq(
    2.5,
    _cn_clamp_value(
      @neural.run_activation(@algodiff.pack_flt(2.5), @neural.act_relu6()),
    ),
  )
  @test.assert_eq(
    0.0,
    _cn_clamp_value(
      @neural.run_activation(@algodiff.pack_flt(-3.0), @neural.act_relu6()),
    ),
  )
}

///|
test "hard_sigmoid_saturates_outside_unit_interval" {
  // 0.2x + 0.5 在 x = 10 处为 2.5，必须被压到 1.0；x = −10 处为 −1.5，ReLU 归零
  @test.assert_eq(
    1.0,
    _cn_clamp_value(
      @neural.run_activation(
        @algodiff.pack_flt(10.0),
        @neural.act_hard_sigmoid(),
      ),
    ),
  )
  @test.assert_eq(
    0.0,
    _cn_clamp_value(
      @neural.run_activation(
        @algodiff.pack_flt(-10.0),
        @neural.act_hard_sigmoid(),
      ),
    ),
  )
  let mid = _cn_clamp_value(
    @neural.run_activation(@algodiff.pack_flt(0.0), @neural.act_hard_sigmoid()),
  )
  @test.assert_eq(true, (mid - 0.5).abs() < 1.0e-12)
}
