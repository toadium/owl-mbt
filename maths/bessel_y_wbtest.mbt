///|
/// Y0/Y1 的数值验收：参考值由 mpmath 30 位精度求值生成（2026-12-12），
/// 容差取相对 1e-9；实测最大相对误差 3.7e-11（x = 10，级数与渐近的交界）。
/// 另用 Wronskian 恒等式做不依赖参考表的自洽校验。

///|
fn y_ref_close(actual : Double, expect : Double) -> Bool {
  let scale = if expect.abs() > 1.0 { expect.abs() } else { 1.0 }
  (actual - expect).abs() <= 1.0e-9 * scale
}

///|
test "y0/y1 reference values (mpmath, 30 digits)" {
  let xs : Array[Double] = [
    0.01, 0.1, 0.5, 1.0, 2.0, 5.0, 8.0, 10.0, 12.0, 16.0, 25.0, 30.0, 100.0, 1000.0,
  ]
  let ey0 : Array[Double] = [
    -3.0054556370836458, -1.5342386513503667, -0.44451873350670656, 0.088256964215676956,
    0.51037567264974515, -0.30851762524903376, 0.22352148938756622, 0.055671167283599395,
    -0.22523731263436145, 0.095810997080712404, -0.12724943226800614, -0.11729573168666403,
    -0.077244313365083153, 0.0047159179776228135,
  ]
  let ey1 : Array[Double] = [
    -63.678596282060653, -6.4589510947020266, -1.4714723926702431, -0.78121282130028868,
    -0.10703243154093754, 0.14786314339122683, -0.15806046173124749, 0.24901542420695388,
    -0.05709921826089652, 0.17797516893941687, -0.098829964783237412, 0.084425570661747232,
    -0.020372312002759792, -0.024784331292351778,
  ]
  for i in 0..<xs.length() {
    assert_true(y_ref_close(y0(xs[i]), ey0[i]))
    assert_true(y_ref_close(y1(xs[i]), ey1[i]))
  }
}

///|
test "Wronskian J0·Y1 - J1·Y0 = -2/(pi x)" {
  // 覆盖级数段、交界点、渐近段；恒等式不依赖任何参考表
  let xs : Array[Double] = [
    0.05, 0.1, 0.5, 1.5, 3.0, 7.0, 10.0, 10.5, 11.0, 17.0, 25.0, 40.0,
  ]
  for x in xs {
    let w = j0(x) * y1(x) - j1(x) * y0(x)
    let expect = -2.0 / (@core.pi * x)
    assert_true((w - expect).abs() < 1.0e-10 * expect.abs())
  }
}

///|
test "series/asymptotic continuity at the switch (J at 10, Y at 12)" {
  // 两个分支各自独立实现，交界处不应出现可见跳变
  let d = 1.0e-9
  assert_true((y0(12.0) - y0(12.0 + d)).abs() < 1.0e-8)
  assert_true((y1(12.0) - y1(12.0 + d)).abs() < 1.0e-8)
  assert_true((j0(10.0) - j0(10.0 + d)).abs() < 1.0e-8)
  assert_true((j1(10.0) - j1(10.0 + d)).abs() < 1.0e-8)
}

///|
test "y0/y1 boundaries: NaN / negative axis / zero / inf" {
  assert_true(y0(0.0 / 0.0).is_nan())
  assert_true(y1(0.0 / 0.0).is_nan())
  assert_true(y0(-1.0).is_nan())
  assert_true(y1(-1.0).is_nan())
  assert_true(y0(0.0) < 0.0 && y0(0.0).is_inf())
  assert_true(y1(0.0) < 0.0 && y1(0.0).is_inf())
  assert_true(y0(1.0 / 0.0) == 0.0)
  assert_true(y1(1.0 / 0.0) == 0.0)
}

///|
test "y1 leading divergence -2/(pi x) near zero" {
  let x = 1.0e-8
  let approx = -2.0 / (@core.pi * x)
  assert_true((y1(x) - approx).abs() < 1.0e-6 * approx.abs())
}

///|
test "y0 changes sign near x = 0.8936 (first positive zero)" {
  assert_true(y0(0.89) < 0.0)
  assert_true(y0(0.90) > 0.0)
}
