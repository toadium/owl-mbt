///|
/// 不完全 Beta 的黄金值回归。基准值由 mpmath 40 位精度计算，容差 1e-13。

///|
fn _binc_close(a : Double, b : Double) -> Bool {
  (a - b).abs() < 1.0e-13
}

///|
test "incomplete beta matches mpmath golden values" {
  // 前向支：x < (a+1)/(a+b+2)
  assert_true(_binc_close(beta_inc(2.5, 3.5, 0.4), 0.486904191526117355))
  // 对称变换支：x > 阈值，走 1 - I_{1-x}(b,a)
  assert_true(_binc_close(beta_inc(2.5, 3.5, 0.85), 0.991575308658862914))
  // 互补性
  assert_true(
    _binc_close(beta_inc(2.5, 3.5, 0.4) + beta_inc(3.5, 2.5, 0.6), 1.0),
  )
  // 端点
  assert_true(_binc_close(beta_inc(2.5, 3.5, 0.0), 0.0))
  assert_true(_binc_close(beta_inc(2.5, 3.5, 1.0), 1.0))
}

///|
test "incomplete beta unregularized scales by beta" {
  assert_true(
    _binc_close(
      beta_lower(2.5, 3.5, 0.4),
      beta_inc(2.5, 3.5, 0.4) * beta(2.5, 3.5),
    ),
  )
}

///|
test "incomplete beta inverse round-trips" {
  let p = 0.9
  assert_true(_binc_close(beta_inc(2.5, 3.5, beta_inc_inv(2.5, 3.5, p)), p))
  let q = 0.03
  assert_true(_binc_close(beta_inc(0.8, 4.2, beta_inc_inv(0.8, 4.2, q)), q))
  assert_true(_binc_close(beta_inc_inv(2.5, 3.5, 0.0), 0.0))
  assert_true(_binc_close(beta_inc_inv(2.5, 3.5, 1.0), 1.0))
}

///|
test "incomplete beta rejects bad parameters" {
  let fns : Array[() -> Unit raise] = [
    fn() raise { beta_inc(0.0, 1.0, 0.5) |> ignore },
    fn() raise { beta_inc(1.0, 0.0, 0.5) |> ignore },
    fn() raise { beta_inc(1.0, 1.0, -0.1) |> ignore },
    fn() raise { beta_inc(1.0, 1.0, 1.1) |> ignore },
    fn() raise { beta_lower(0.0, 1.0, 0.5) |> ignore },
    fn() raise { beta_inc_inv(1.0, -1.0, 0.5) |> ignore },
    fn() raise { beta_inc_inv(1.0, 1.0, 1.5) |> ignore },
    fn() raise { _betacf(1.0, 1.0, 0.5, 0) |> ignore },
  ]
  for f in fns {
    let mut raised = false
    f() catch {
      _ => raised = true
    }
    assert_true(raised)
  }
}
