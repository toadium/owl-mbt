///|
/// Gamma 的 reflection 符号项：Γ(x) 在 (−k−1,−k) 内的符号为 (−1)^(k+1)。
/// 此前只有 x = −0.5（n 为偶数）被测试，`sgn = +1` 的分支从未执行；
/// 若奇偶判断写反，Γ(−1.5)、Γ(−2.5) 会整体变号而旧用例仍全绿。
test "gamma_negative_half_integers_alternate_sign" {
  // Γ(−1.5) = 4/3 · √π
  let g15 = @maths.gamma(-1.5)
  @test.assert_eq(
    true,
    (g15 - 4.0 / 3.0 * @core.sqrtpi).abs() / @core.sqrtpi < 1.0e-13,
  )
  @test.assert_eq(true, g15 > 0.0)
  // Γ(−2.5) = −8/15 · √π
  let g25 = @maths.gamma(-2.5)
  @test.assert_eq(
    true,
    (g25 + 8.0 / 15.0 * @core.sqrtpi).abs() / @core.sqrtpi < 1.0e-13,
  )
  @test.assert_eq(true, g25 < 0.0)
  // Γ(−3.5) = 16/105 · √π
  let g35 = @maths.gamma(-3.5)
  @test.assert_eq(
    true,
    (g35 - 16.0 / 105.0 * @core.sqrtpi).abs() / @core.sqrtpi < 1.0e-13,
  )
  @test.assert_eq(true, g35 > 0.0)
}

///|
/// 递推自洽：Γ(x+1) = x·Γ(x) 在负半轴同样成立，跨过整数极点两侧都验一次。
test "gamma_recurrence_holds_on_negative_half_axis" {
  for x in [-0.5, -1.5, -2.5, -3.5, -4.5] {
    let lhs = @maths.gamma(x + 1.0)
    let rhs = x * @maths.gamma(x)
    @test.assert_eq(true, (lhs - rhs).abs() < 1.0e-12)
  }
}
